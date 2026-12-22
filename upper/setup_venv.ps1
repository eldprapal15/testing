Set-Location $PSScriptRoot
python -m venv venv
if ($LASTEXITCODE -ne 0) { Write-Host "Could not create the venv."; exit 1 }
.\venv\Scripts\python.exe -m pip install -r requirements.txt
if ($LASTEXITCODE -ne 0) { Write-Host "Install failed."; exit 1 }
Write-Host "Setup complete."