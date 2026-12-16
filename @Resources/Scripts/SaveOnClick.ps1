# drrewnote: saves the open input box when the user clicks outside it.
#
# InputText throws the typed text away when its box loses focus and has no option
# to submit instead. So the box is opened with FocusDismiss=0, which keeps it open,
# and this script presses Enter in it when the user clicks elsewhere in the note or
# moves to another window. Without this script the box still works, with Enter and
# Esc only.
#
# Started by the Watcher measure in Note.inc when a box opens. It stays a few
# seconds after the box closes so that the next one is covered at once, then exits.

param(
	[Parameter(Mandatory = $true)][string]$SkinFile,
	[Parameter(Mandatory = $true)][string]$Config,
	[Parameter(Mandatory = $true)][string]$Rainmeter
)

$ErrorActionPreference = 'Stop'

Add-Type -TypeDefinition @'
using System;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;

public static class SaveOnClick
{
	const int LingerMs = 10000;   // how long to wait for another box
	const int GraceMs = 200;      // time a new box gets to become the active window
	const uint GW_OWNER = 4;
	const uint WM_KEYDOWN = 0x0100;

	delegate bool EnumProc(IntPtr window, IntPtr param);

	[StructLayout(LayoutKind.Sequential)]
	struct Point { public int X, Y; }

	[StructLayout(LayoutKind.Sequential)]
	struct Rect
	{
		public int Left, Top, Right, Bottom;
		public bool Contains(Point p) { return p.X >= Left && p.X < Right && p.Y >= Top && p.Y < Bottom; }
	}

	[DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindow(string cls, string title);
	[DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr window, StringBuilder text, int size);
	[DllImport("user32.dll")] static extern bool EnumWindows(EnumProc proc, IntPtr param);
	[DllImport("user32.dll")] static extern bool EnumChildWindows(IntPtr window, EnumProc proc, IntPtr param);
	[DllImport("user32.dll")] static extern IntPtr GetWindow(IntPtr window, uint relation);
	[DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr window, out Rect rect);
	[DllImport("user32.dll")] static extern bool IsWindow(IntPtr window);
	[DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr window);
	[DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
	[DllImport("user32.dll")] static extern IntPtr WindowFromPoint(Point point);
	[DllImport("user32.dll")] static extern bool GetCursorPos(out Point point);
	[DllImport("user32.dll")] static extern short GetAsyncKeyState(int key);
	[DllImport("user32.dll")] static extern bool PostMessage(IntPtr window, uint message, IntPtr wParam, IntPtr lParam);
	[DllImport("user32.dll")] static extern bool SetProcessDPIAware();

	static string ClassOf(IntPtr window)
	{
		var text = new StringBuilder(256);
		GetClassName(window, text, text.Capacity);
		return text.ToString();
	}

	// The text field inside a box. Its class is "Edit" or "WindowsForms10.EDIT...",
	// depending on the Rainmeter version.
	static IntPtr FindEdit(IntPtr box)
	{
		IntPtr found = IntPtr.Zero;
		EnumChildWindows(box, (child, param) =>
		{
			if (ClassOf(child).IndexOf("edit", StringComparison.OrdinalIgnoreCase) < 0) return true;
			found = child;
			return false;
		}, IntPtr.Zero);
		return found;
	}

	// The box is a window of its own, owned by the note's window.
	static IntPtr FindBox(IntPtr skin)
	{
		IntPtr found = IntPtr.Zero;
		EnumWindows((window, param) =>
		{
			if (GetWindow(window, GW_OWNER) != skin || !IsWindowVisible(window)) return true;
			if (FindEdit(window) == IntPtr.Zero) return true;
			found = window;
			return false;
		}, IntPtr.Zero);
		return found;
	}

	// True when a mouse button went down since the last call, even if it is up again.
	static bool MousePressed()
	{
		bool pressed = false;
		for (int key = 1; key <= 4; key++)
		{
			if (key == 3) continue;   // VK_CANCEL, not a mouse button
			if ((GetAsyncKeyState(key) & 1) != 0) pressed = true;
		}
		return pressed;
	}

	static bool MouseHeld()
	{
		return GetAsyncKeyState(1) < 0 || GetAsyncKeyState(2) < 0 || GetAsyncKeyState(4) < 0;
	}

	// The note is disabled while the box is open, so a click on it does not move the
	// focus and has to be looked for. Menus of the text field can cover the note.
	static bool ClickedNote(IntPtr skin, IntPtr box)
	{
		Point point;
		Rect skinRect, boxRect;
		if (!GetCursorPos(out point) || !GetWindowRect(skin, out skinRect) || !GetWindowRect(box, out boxRect)) return false;
		return skinRect.Contains(point) && !boxRect.Contains(point) && WindowFromPoint(point) == skin;
	}

	// Tells the note that the coming Enter is a click outside, so it does not reopen
	// the box for another line.
	static void AnnounceClick(string config, string rainmeter)
	{
		var info = new ProcessStartInfo(rainmeter, "!CommandMeasure Script ClickAway() \"" + config + "\"");
		info.UseShellExecute = false;
		using (var process = Process.Start(info)) process.WaitForExit(1000);
	}

	// Returns once the box is closed, by the user or by this script.
	static void Watch(IntPtr skin, IntPtr box, string config, string rainmeter)
	{
		var age = Stopwatch.StartNew();
		bool wasActive = false;
		int away = 0;
		MousePressed();   // forget the click that opened the box

		while (IsWindow(box) && IsWindowVisible(box))
		{
			IntPtr active = GetForegroundWindow();
			if (active == box) wasActive = true;

			// No active window at all is a passing state, such as the lock screen.
			bool left = active != box && active != IntPtr.Zero && (wasActive || age.ElapsedMilliseconds > GraceMs);
			away = left ? away + 1 : 0;

			bool clickedNote = MousePressed() && ClickedNote(skin, box);
			if (away >= 2 || clickedNote)
			{
				// Saving enables the note again and can move its lines. Wait for the button to be
				// released, or the same click would also press whatever is under it by then.
				while (clickedNote && MouseHeld() && IsWindow(box)) Thread.Sleep(15);

				AnnounceClick(config, rainmeter);
				PostMessage(FindEdit(box), WM_KEYDOWN, (IntPtr)0x0D, (IntPtr)0x001C0001);

				var closing = Stopwatch.StartNew();
				while (IsWindow(box) && IsWindowVisible(box) && closing.ElapsedMilliseconds < 1000) Thread.Sleep(15);
				return;
			}
			Thread.Sleep(15);
		}
	}

	public static void Run(string skinFile, string config, string rainmeter)
	{
		SetProcessDPIAware();
		var idle = Stopwatch.StartNew();

		while (idle.ElapsedMilliseconds < LingerMs)
		{
			IntPtr skin = FindWindow("RainmeterMeterWindow", skinFile);
			if (skin == IntPtr.Zero) return;

			IntPtr box = FindBox(skin);
			if (box != IntPtr.Zero)
			{
				Watch(skin, box, config, rainmeter);
				idle.Restart();
			}
			Thread.Sleep(30);
		}
	}
}
'@

[SaveOnClick]::Run($SkinFile, $Config, $Rainmeter)
