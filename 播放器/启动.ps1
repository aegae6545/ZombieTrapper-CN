param(
    [Parameter(Mandatory = $true)][string]$Game,
    [Parameter(Mandatory = $true)][string]$Save
)
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$exe  = Join-Path $PSScriptRoot 'ruffle.exe'
$cfg  = Join-Path $root '存档\配置'
$swf  = Join-Path $root $Game
$sav  = Join-Path $root $Save

Add-Type -AssemblyName System.Windows.Forms

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public class HiDpi {
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern int GetSystemMetrics(int i);
  [DllImport("user32.dll")] public static extern bool MoveWindow(IntPtr h, int x, int y, int w, int hh, bool repaint);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
}
'@

# 先声明本进程 DPI 感知，才能读到物理像素尺寸
[void][HiDpi]::SetProcessDPIAware()
if (-not (Test-Path $swf)) {
    [void][System.Windows.Forms.MessageBox]::Show("找不到游戏文件：`n$swf", '启动失败')
    exit 1
}
$wa = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea

# 让 ruffle 也变成 DPI 感知，画面按物理像素渲染（不然被系统放大 1.25 倍发虚）
$env:__COMPAT_LAYER = 'HIGHDPIAWARE'

# 窗口外框 = 屏幕工作区：先减去边框/标题栏估值，启动后再精确对齐
$frameW = 18
$frameH = 47
$w = $wa.Width  - $frameW
$h = $wa.Height - $frameH

# 画面按舞台(4:3)等比放大、左右留黑边；--force-scale 阻止游戏自己改回 NO_SCALE
$a = @(
    '--no-gui', '--scale', 'show-all', '--force-scale',
    '--save-directory', ('"' + $sav + '"'), '--config', ('"' + $cfg + '"'),
    '--width', $w, '--height', $h,
    ('"' + $swf + '"')
)
$p = Start-Process -FilePath $exe -ArgumentList $a -PassThru
Start-Sleep -Milliseconds 1500
$p.Refresh()
$hwnd = $p.MainWindowHandle
if ($hwnd -and $hwnd -ne [IntPtr]::Zero) {
    [HiDpi]::MoveWindow($hwnd, $wa.X, $wa.Y, $wa.Width, $wa.Height, $true) | Out-Null
    [HiDpi]::SetForegroundWindow($hwnd) | Out-Null
}
