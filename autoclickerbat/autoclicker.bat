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
'@

function Test-Key($code) { ([Win32.Input]::GetAsyncKeyState($code) -band 0x8000) -ne 0 }

$interval = 0.0
do {
    $text = Read-Host "Seconds between clicks (e.g. 0.5)"
    $ok = [double]::TryParse($text, [Globalization.NumberStyles]::Float,
        [Globalization.CultureInfo]::InvariantCulture, [ref]$interval)
} until ($ok -and $interval -ge 0.01 -and $interval -le 86400)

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
        [Win32.Input]::mouse_event(0x02, 0, 0, 0, [UIntPtr]::Zero)  # left down
        [Win32.Input]::mouse_event(0x04, 0, 0, 0, [UIntPtr]::Zero)  # left up
        $timer.Restart()
    }
    Start-Sleep -Milliseconds 10
}