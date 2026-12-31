# Opens the real window and its icon on the runner's desktop, takes a picture and measures both.
param([string]$Programs, [string]$Out)
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force $Out | Out-Null
$Out = (Resolve-Path $Out).Path
$env:SLOWLIGHT_HOME = "$Out\home-window"
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
(New-Object -ComObject Shell.Application).MinimizeAll()
$program = (Resolve-Path "$Programs\slowlight-window.exe").Path
$tray = Start-Process $program 'tray' -PassThru
Start-Sleep 4
if ($tray.HasExited) { throw "the icon ended with $($tray.ExitCode)" }
$window = Start-Process $program 'window' -PassThru
Start-Sleep 14
$area = [System.Windows.Forms.SystemInformation]::VirtualScreen
$picture = New-Object System.Drawing.Bitmap $area.Width, $area.Height
[System.Drawing.Graphics]::FromImage($picture).CopyFromScreen($area.Location, [System.Drawing.Point]::Empty, $area.Size)
$picture.Save("$Out\window-Windows.png")
if ($window.HasExited) { throw "the window ended with $($window.ExitCode)" }
function Cost($name, $process) {
  $process.Refresh()
  "{0}: {1:N0} KB, processor {2:N2} s" -f $name, ($process.WorkingSet64 / 1KB), $process.TotalProcessorTime.TotalSeconds
}
$lines = @((Cost 'window open' $window), (Cost 'icon' $tray))
Start-Sleep 30
$lines += (Cost 'window, 30 s later, untouched' $window), (Cost 'icon, 30 s later' $tray)
$lines | Tee-Object "$Out\window-cost-Windows.txt"
$null = $window.CloseMainWindow()
if (-not $window.WaitForExit(8000)) { throw 'the window did not close' }
if ($tray.HasExited) { throw 'the icon went away with the window' }
Stop-Process -Id $tray.Id
