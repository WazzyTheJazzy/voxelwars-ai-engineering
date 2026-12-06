param([string]$Title = "music game",[Parameter(Mandatory=$true)][string]$OutPath)
# capture.ps1 - save a Studio 3D viewport as a PNG (HYPE DROP copy of T-Interactive/tools/capture-studio.ps1 with a -Title parameter).
# Usage: & T-Interactive/games/drop/tools/capture.ps1 -OutPath <file.png> [-Title "<window title prefix>"]  (-Title defaults to "music game", the HYPE DROP place window title)
# Uses PrintWindow (PW_RENDERFULLCONTENT) so it reads Studio's own frame even when another window covers it;
# a CopyFromScreen version captured the covering window instead (cycle 8). Throws on a blank (one-colour) frame
# and on a minimized window (cycle 18).
# The viewport crop assumes the maximized default Studio layout (Explorer/Properties right, Toolbox left).
Add-Type -AssemblyName System.Drawing
if (-not ("W4" -as [type])) {
Add-Type @"
using System; using System.Runtime.InteropServices;
public struct RECT4 { public int L, T, R, B; }
public static class W4 {
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT4 r);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint flags);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
}
"@
}
[void][W4]::SetProcessDPIAware()
$p = Get-Process RobloxStudioBeta | Where-Object { $_.MainWindowTitle -like "$Title*" } | Select-Object -First 1
if (-not $p) { throw "Studio window '$Title' not found" }
$r = New-Object RECT4; [void][W4]::GetWindowRect($p.MainWindowHandle, [ref]$r)
$w = $r.R - $r.L; $h = $r.B - $r.T
# a minimized window reports a ~160x28 rect at -32000 and PrintWindow returns a title-bar strip (cycle 18)
if ($w -lt 800 -or $h -lt 600) { throw "Studio window '$Title' is minimized or too small (${w}x${h}); restore it and capture again" }
$full = New-Object System.Drawing.Bitmap $w, $h
$g = [System.Drawing.Graphics]::FromImage($full); $hdc = $g.GetHdc()
$ok = [W4]::PrintWindow($p.MainWindowHandle, $hdc, 2)
$g.ReleaseHdc($hdc); $g.Dispose()
if (-not $ok) { $full.Dispose(); throw "PrintWindow failed" }
$x0 = [int]($w * 294 / 2576); $y0 = [int]($h * 174 / 1408); $x1 = [int]($w * 1946 / 2576); $y1 = [int]($h * 1327 / 1408)
$crop = $full.Clone((New-Object System.Drawing.Rectangle $x0, $y0, ($x1 - $x0), ($y1 - $y0)), $full.PixelFormat)
$full.Dispose()
# blank check: sample a 16x12 grid; refuse when >= 95% of samples are the same colour (within 8)
$first = $crop.GetPixel([int]($crop.Width / 2), [int]($crop.Height / 2)); $same = 0; $n = 0
for ($i = 0; $i -lt 16; $i++) { for ($j = 0; $j -lt 12; $j++) {
  $c = $crop.GetPixel([int](($i + 0.5) * $crop.Width / 16), [int](($j + 0.5) * $crop.Height / 12)); $n++
  if ([Math]::Abs($c.R - $first.R) -le 8 -and [Math]::Abs($c.G - $first.G) -le 8 -and [Math]::Abs($c.B - $first.B) -le 8) { $same++ } } }
if ($same / $n -ge 0.95) { $crop.Dispose(); throw "capture looks blank ($same of $n samples one colour); Studio may not be rendering" }
$crop.Save($OutPath, [System.Drawing.Imaging.ImageFormat]::Png); $crop.Dispose()
"saved $OutPath ($($x1-$x0)x$($y1-$y0), PrintWindow)"
