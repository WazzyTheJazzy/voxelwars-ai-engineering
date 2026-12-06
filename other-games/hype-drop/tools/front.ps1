param([string]$Title = "music game")
# front.ps1 - restore and front a Studio window by title (HYPE DROP copy of T-Interactive/tools/studio-front2.ps1 with a -Title parameter;
# -Title defaults to "music game", the start of the HYPE DROP place window title; pass -Title if the place gets another name):
# workaround so Windows' foreground lock lets SetForegroundWindow succeed. No keystroke reaches Studio:
# the ALT press and release happen before the window is fronted.
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class FrontWin2 {
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int n);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
    [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
    [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
}
"@
$p = Get-Process -Name RobloxStudioBeta -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 -and $_.MainWindowTitle -like "*$Title*" } | Select-Object -First 1
if (-not $p) { Write-Output "no Studio window matching $Title"; exit 1 }
$h = $p.MainWindowHandle
$wasIconic = [FrontWin2]::IsIconic($h)
[void][FrontWin2]::ShowWindow($h, 9)
Start-Sleep -Milliseconds 300
[void][FrontWin2]::ShowWindow($h, 3)
[FrontWin2]::keybd_event(0x12, 0, 0, [UIntPtr]::Zero)
[FrontWin2]::keybd_event(0x12, 0, 2, [UIntPtr]::Zero)
$ok = [FrontWin2]::SetForegroundWindow($h)
[void][FrontWin2]::BringWindowToTop($h)
Write-Output ("front2 " + $p.Id + " wasIconic=" + $wasIconic + " nowIconic=" + [FrontWin2]::IsIconic($h) + " foreground=" + $ok)
