# drrewnote: follows the mouse while the corner of a note is dragged.
#
# Rainmeter only reports where the mouse is when a button goes down or up, not in between.
# This script watches it while the button is held and tells the note, which sizes itself.
#
# Started by the Resizer measure in Note.inc when the mouse is over the corner, so that it is
# ready before the button goes down. It exits a few seconds after the mouse was last there.

param(
	[Parameter(Mandatory = $true)][string]$SkinFile,
	[Parameter(Mandatory = $true)][string]$Config
)

$ErrorActionPreference = 'Stop'

Add-Type -TypeDefinition @'
using System;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Threading;

public static class ResizeNote
{
	const int LingerMs = 5000;    // how long to wait for another drag
	const int Corner = 16;        // size of the Grip meter
	const uint WM_COPYDATA = 0x004A;
	const uint SMTO_ABORTIFHUNG = 2;

	[StructLayout(LayoutKind.Sequential)]
	struct Point { public int X, Y; }

	[StructLayout(LayoutKind.Sequential)]
	struct Rect { public int Left, Top, Right, Bottom; }

	[StructLayout(LayoutKind.Sequential)]
	struct CopyData { public IntPtr Data; public int Size; public IntPtr Text; }

	[DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindow(string cls, string title);
	[DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr window, out Rect rect);
	[DllImport("user32.dll")] static extern bool GetCursorPos(out Point point);
	[DllImport("user32.dll")] static extern short GetAsyncKeyState(int key);
	[DllImport("user32.dll")] static extern int GetSystemMetrics(int index);
	[DllImport("user32.dll")] static extern bool SetProcessDPIAware();
	[DllImport("user32.dll", CharSet = CharSet.Unicode)]
	static extern IntPtr SendMessageTimeout(IntPtr window, uint message, IntPtr wParam, ref CopyData data, uint flags, uint timeout, out IntPtr result);

	// The left button, or the right one when the buttons are swapped in Windows.
	static bool Held()
	{
		return GetAsyncKeyState(GetSystemMetrics(23) != 0 ? 2 : 1) < 0;
	}

	static bool OverCorner(IntPtr skin, Point point)
	{
		Rect rect;
		if (!GetWindowRect(skin, out rect)) return false;
		return point.X >= rect.Right - Corner && point.X < rect.Right && point.Y >= rect.Bottom - Corner && point.Y < rect.Bottom;
	}

	// Rainmeter's own way to take a bang from another program. Starting Rainmeter.exe for each
	// one, as SaveOnClick.ps1 does, is too slow to follow the mouse.
	static void Tell(string call, string config)
	{
		IntPtr rainmeter = FindWindow("DummyRainWClass", null);
		if (rainmeter == IntPtr.Zero) return;

		string bang = "!CommandMeasure Script \"" + call + "\" \"" + config + "\"";
		IntPtr text = Marshal.StringToHGlobalUni(bang);
		try
		{
			var data = new CopyData { Data = (IntPtr)1, Size = (bang.Length + 1) * 2, Text = text };
			IntPtr result;
			SendMessageTimeout(rainmeter, WM_COPYDATA, IntPtr.Zero, ref data, SMTO_ABORTIFHUNG, 1000, out result);
		}
		finally { Marshal.FreeHGlobal(text); }
	}

	static void Follow(string config)
	{
		Point last = new Point { X = int.MinValue, Y = int.MinValue };
		bool held;
		do
		{
			held = Held();
			Point point;
			if (GetCursorPos(out point) && (point.X != last.X || point.Y != last.Y))
			{
				Tell("Resize(" + point.X + "," + point.Y + ")", config);
				last = point;
			}
			if (held) Thread.Sleep(15);
		} while (held);
		Tell("EndResize()", config);
	}

	public static void Run(string skinFile, string config)
	{
		SetProcessDPIAware();

		// The button may have gone down, or even up again, before this script was ready.
		if (Held()) Follow(config);
		else Tell("EndResize()", config);

		var idle = Stopwatch.StartNew();
		bool wasHeld = false;
		while (idle.ElapsedMilliseconds < LingerMs)
		{
			IntPtr skin = FindWindow("RainmeterMeterWindow", skinFile);
			if (skin == IntPtr.Zero) return;

			Point point;
			bool held = Held();
			if (GetCursorPos(out point) && OverCorner(skin, point))
			{
				idle.Restart();
				if (held && !wasHeld)
				{
					Follow(config);
					held = false;
				}
			}
			wasHeld = held;
			Thread.Sleep(10);
		}
	}
}
'@

[ResizeNote]::Run($SkinFile, $Config)
