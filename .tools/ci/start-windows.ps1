# Starts the real program on the runner's desktop, takes a picture, then covers the desktop with a window.
param([string]$Program, [string]$Out)
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force $Out | Out-Null
$Out = (Resolve-Path $Out).Path
$env:SLOWLIGHT_HOME = "$Out\home"
Add-Type -AssemblyName System.Windows.Forms, System.Drawing

function Save-Picture($name) {
  $area = [System.Windows.Forms.SystemInformation]::VirtualScreen
  $picture = New-Object System.Drawing.Bitmap $area.Width, $area.Height
  $graphics = [System.Drawing.Graphics]::FromImage($picture)
  $graphics.CopyFromScreen($area.Location, [System.Drawing.Point]::Empty, $area.Size)
  $picture.Save("$Out\$name.png")
}

if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { Start-Process explorer; Start-Sleep 5 }
(New-Object -ComObject Shell.Application).MinimizeAll()
[Environment]::OSVersion.Version.ToString()
& $Program screens
$run = 'run', '--wallpaper', 'contours', '--fps', '8', '--scale', '0.5', '--for', '40', '--verbose', '--report', "$Out\windows.json"
$slowlight = Start-Process $Program $run -PassThru -NoNewWindow -RedirectStandardError "$Out\windows.log"
$null = $slowlight.Handle
Start-Sleep 12
Save-Picture 'windows-desktop'
$slowlight.Refresh()
"memory {0:N0} MB, processor {1:N1} s" -f ($slowlight.WorkingSet64 / 1MB), $slowlight.TotalProcessorTime.TotalSeconds
$cover = Start-Process powershell -PassThru -ArgumentList '-NoProfile', '-Command', "Add-Type -AssemblyName System.Windows.Forms; `$f = New-Object System.Windows.Forms.Form; `$f.WindowState = 'Maximized'; `$t = New-Object System.Windows.Forms.Timer; `$t.Interval = 12000; `$t.add_Tick({ `$f.Close() }); `$t.Start(); `$f.ShowDialog()"
Start-Sleep 7
Save-Picture 'windows-covered'
$slowlight.WaitForExit()
Get-Content "$Out\windows.log", "$Out\windows.json"
if ($slowlight.ExitCode -ne 0) { throw "slowlight ended with $($slowlight.ExitCode)" }
