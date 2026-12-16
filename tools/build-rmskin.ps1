<#
.SYNOPSIS
Builds dist\drrewnote_<version>.rmskin, the Rainmeter installer package.

.DESCRIPTION
Rainmeter's own Skin Packager takes every file in the skin folder that is not
hidden, which here would include your notes in @Resources\Data. This script
packages only the files git tracks under @Resources and Notes, so personal
notes, the README and the docs never end up in the package.

A .rmskin is a zip with RMSKIN.ini at its root, the skin under
Skins\<name>\, and a 16-byte footer after the zip: the zip size as a 64-bit
little-endian integer, a flags byte, and "RMSKIN" followed by a zero byte.

The package is built with MergeSkins=1: installing over an existing copy
replaces the skin's files and leaves everything else, including the notes in
@Resources\Data, where it is. Without it the installer moves the whole
existing folder to Skins\@Backup first.

The version comes from [Metadata] in @Resources\Note.inc.

.EXAMPLE
powershell -File tools\build-rmskin.ps1
#>
[CmdletBinding()]
param(
	# Folder the skin is installed to under Rainmeter's Skins folder.
	[string]$SkinName = 'drrewnote',
	[string]$Author = 'Andre Haliim',
	[string]$MinimumRainmeter = '4.5.0.0',
	[string]$OutputDir
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$FooterSize = 16
$FooterKey = 'RMSKIN'

$root = Split-Path -Parent $PSScriptRoot
if (-not $OutputDir) { $OutputDir = Join-Path $root 'dist' }

function Add-PackageEntry {
	param(
		[System.IO.Compression.ZipArchive]$Zip,
		[string]$Name,
		[byte[]]$Bytes,
		[datetime]$Time
	)

	$entry = $Zip.CreateEntry($Name, [System.IO.Compression.CompressionLevel]::Optimal)
	$entry.LastWriteTime = [DateTimeOffset]$Time
	$stream = $entry.Open()
	try {
		$stream.Write($Bytes, 0, $Bytes.Length)
	}
	finally {
		$stream.Dispose()
	}
}

# ------------------------------------------------------------------- inputs

$version = $null
foreach ($line in Get-Content -LiteralPath (Join-Path $root '@Resources\Note.inc')) {
	if ($line -match '^\s*Version\s*=\s*(\S.*?)\s*$') {
		$version = $Matches[1]
		break
	}
}
if (-not $version) { throw 'No Version= line found in @Resources\Note.inc.' }

$tracked = @(& git -C $root -c core.quotepath=off ls-files -- '@Resources' 'Notes')
if ($LASTEXITCODE -ne 0) { throw 'git ls-files failed.' }
if ($tracked.Count -eq 0) { throw 'git tracks no files under @Resources or Notes.' }

# Notes are personal. Only the .gitkeep placeholders may come from Data; they
# make the installer create Data and Data\Deleted, which the script needs.
$personal = @($tracked | Where-Object {
	$_ -like '@Resources/Data/*' -and (Split-Path -Leaf $_) -ne '.gitkeep'
})
if ($personal.Count -gt 0) {
	throw "Refusing to package files from @Resources\Data: $($personal -join ', ')"
}

$dirty = @(& git -C $root status --porcelain -- '@Resources' 'Notes')
if ($dirty.Count -gt 0) {
	Write-Warning ('There are uncommitted changes under @Resources or Notes. The package ' +
		'is built from the files on disk, and untracked files are left out.')
}

# ------------------------------------------------------------------ package

$iniText = (@(
	'[rmskin]'
	"Name=$SkinName"
	"Author=$Author"
	"Version=$version"
	'LoadType=Skin'
	"Load=$SkinName\Notes\Note01\Note.ini"
	'MergeSkins=1'
	"MinimumRainmeter=$MinimumRainmeter"
) -join "`r`n") + "`r`n"

# UTF-16 LE with a BOM, the encoding Rainmeter writes its own .ini files in.
$unicode = [System.Text.Encoding]::Unicode
$iniBytes = [byte[]]($unicode.GetPreamble() + $unicode.GetBytes($iniText))

New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null
$target = Join-Path $OutputDir "${SkinName}_$version.rmskin"

$file = [System.IO.File]::Open($target, [System.IO.FileMode]::Create, [System.IO.FileAccess]::ReadWrite)
try {
	$zip = New-Object System.IO.Compression.ZipArchive(
		$file, [System.IO.Compression.ZipArchiveMode]::Create, $true)
	try {
		Add-PackageEntry -Zip $zip -Name 'RMSKIN.ini' -Bytes $iniBytes -Time (Get-Date)

		foreach ($path in $tracked) {
			$source = Join-Path $root ($path -replace '/', '\')
			if (-not (Test-Path -LiteralPath $source -PathType Leaf)) {
				throw "Tracked file is missing on disk: $path"
			}

			# Entry names use forward slashes, as the zip format requires.
			Add-PackageEntry -Zip $zip -Name "Skins/$SkinName/$path" `
				-Bytes ([System.IO.File]::ReadAllBytes($source)) `
				-Time (Get-Item -LiteralPath $source).LastWriteTime
		}
	}
	finally {
		$zip.Dispose()
	}

	$zipSize = $file.Seek(0, [System.IO.SeekOrigin]::End)
	$footer = [byte[]]([System.BitConverter]::GetBytes([int64]$zipSize) + [byte]0 +
		[System.Text.Encoding]::ASCII.GetBytes($FooterKey) + [byte]0)
	$file.Write($footer, 0, $footer.Length)
}
finally {
	$file.Dispose()
}

# ------------------------------------------------------------------- verify

# Read the package back the way the installer does: footer first, then the zip.
$bytes = [System.IO.File]::ReadAllBytes($target)
$zipSize = $bytes.Length - $FooterSize
if ($zipSize -le 0) { throw 'The package is too small to hold a footer.' }

$key = [System.Text.Encoding]::ASCII.GetString($bytes, $zipSize + 9, $FooterKey.Length)
if ([System.BitConverter]::ToInt64($bytes, $zipSize) -ne $zipSize -or
	$bytes[$zipSize + 8] -ne 0 -or $key -ne $FooterKey -or $bytes[$bytes.Length - 1] -ne 0) {
	throw 'The footer of the package is wrong.'
}

$memory = New-Object System.IO.MemoryStream($bytes, 0, $zipSize, $false)
try {
	$check = New-Object System.IO.Compression.ZipArchive(
		$memory, [System.IO.Compression.ZipArchiveMode]::Read)
	try {
		$names = @($check.Entries | ForEach-Object { $_.FullName })
	}
	finally {
		$check.Dispose()
	}
}
finally {
	$memory.Dispose()
}

$expected = @('RMSKIN.ini') + @($tracked | ForEach-Object { "Skins/$SkinName/$_" })
$difference = @(Compare-Object -ReferenceObject $expected -DifferenceObject $names -CaseSensitive)
if ($difference.Count -gt 0) {
	throw "The package does not hold the expected files: $(($difference | ForEach-Object { $_.InputObject }) -join ', ')"
}

Write-Host "Built $target"
Write-Host "  version $version, $($names.Count) files, $($bytes.Length) bytes"
