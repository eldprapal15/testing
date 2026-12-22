<# :
@echo off
set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "Invoke-Expression (Get-Content -LiteralPath $env:SELF -Raw)"
pause
exit /b
#>

Add-Type -Namespace Win32 -Name Input -MemberDefinition @'
[DllImport("user32.dll")] public static extern short GetAsyncKeyState(int key);
[DllImport("user32.dll")] public static extern void mouse_event(uint flags, uint dx, uint dy, uint data, UIntPtr extra);
[DllImport("user32.dll")] public static extern void keybd_event(byte key, byte scan, uint flags, UIntPtr extra);
[DllImport("user32.dll")] public static extern uint MapVirtualKey(uint code, uint mapType);
'@

function Test-Key($code) { ([Win32.Input]::GetAsyncKeyState($code) -band 0x8000) -ne 0 }

$interval = 0.0
do {
    $text = Read-Host "Seconds between clicks (e.g. 0.5)"
    $ok = [double]::TryParse($text, [Globalization.NumberStyles]::Float,
        [Globalization.CultureInfo]::InvariantCulture, [ref]$interval)
} until ($ok -and $interval -ge 0.01 -and $interval -le 86400)

Write-Host "1. Left click"
Write-Host "2. Double left click"
Write-Host "3. Right click"
Write-Host "4. Specific key"
do { $choice = (Read-Host "Choose 1-4").Trim() } until (@("1","2","3","4") -contains $choice)

$key = 0
if ($choice -eq "4") {
    Write-Host "Press the key to repeat (not 1 or Esc)..."
    while ([Console]::KeyAvailable) { $null = [Console]::ReadKey($true) }
    do { $key = [int][Console]::ReadKey($true).Key } until ($key -ne 0x31 -and $key -ne 0x1B)
    Write-Host "Selected key: $([ConsoleKey]$key)"
}

function Send-Mouse($down, $up) {
    [Win32.Input]::mouse_event($down, 0, 0, 0, [UIntPtr]::Zero)
    [Win32.Input]::mouse_event($up, 0, 0, 0, [UIntPtr]::Zero)
}

function Send-Key($code) {
    $scan = [byte][Win32.Input]::MapVirtualKey($code, 0)
    $ext = 0
    if ((33..40 + 45, 46) -contains $code) { $ext = 1 }  # arrows, Home, Delete etc.
    [Win32.Input]::keybd_event($code, $scan, $ext, [UIntPtr]::Zero)
    Start-Sleep -Milliseconds 20
    [Win32.Input]::keybd_event($code, $scan, ($ext -bor 2), [UIntPtr]::Zero)
}

Write-Host "1 = start/stop, Esc = quit"
$clicking = $false
$wasDown = $false
$timer = [Diagnostics.Stopwatch]::StartNew()

while (-not (Test-Key 0x1B)) {
    $isDown = Test-Key 0x31
    if ($isDown -and -not $wasDown) {
        $clicking = -not $clicking
        if ($clicking) { Write-Host "Clicking..." } else { Write-Host "Stopped." }
    }
    $wasDown = $isDown

    if ($clicking -and $timer.Elapsed.TotalSeconds -ge $interval) {
        switch ($choice) {
            "1" { Send-Mouse 0x02 0x04 }
            "2" { Send-Mouse 0x02 0x04; Send-Mouse 0x02 0x04 }
            "3" { Send-Mouse 0x08 0x10 }
            "4" { Send-Key $key }
        }
        $timer.Restart()
    }
    Start-Sleep -Milliseconds 10
}