#Requires -Version 7
# Samples the Oxygen main-window title bar via PrintWindow and prints average RGB.
Add-Type -AssemblyName System.Drawing
Add-Type -Namespace W -Name P -MemberDefinition @'
[DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr hwnd, IntPtr hdc, uint flags);
'@
$proc = Get-Process oxygen27.1 | Select-Object -First 1
$h = $proc.MainWindowHandle
$bmp = New-Object System.Drawing.Bitmap 400, 40
$g = [System.Drawing.Graphics]::FromImage($bmp)
$hdc = $g.GetHdc()
[void][W.P]::PrintWindow($h, $hdc, 2)
$g.ReleaseHdc($hdc); $g.Dispose()
$r = $gg = $bb = 0; $n = 0
for ($x = 250; $x -lt 350; $x += 2) { for ($y = 2; $y -lt 9; $y++) { $p = $bmp.GetPixel($x, $y); $r += $p.R; $gg += $p.G; $bb += $p.B; $n++ } }
"titlebar avg RGB = $([int]($r/$n)),$([int]($gg/$n)),$([int]($bb/$n)) over $n px"
$bmp.Save("$env:TEMP\oxygen-titlebar-check.png")
