# Search for the RAR file
Write-Host "=== Searching for RAR files ==="

# Check E: root
Get-ChildItem -Path "E:\" -Filter "*.rar" -Force -ErrorAction SilentlyContinue | ForEach-Object {
    Write-Host ("FOUND E: root: {0} - {1:N2} MB ({2:N2} GB)" -f $_.FullName, ($_.Length/1MB), ($_.Length/1GB))
}

# Check project folder
Get-ChildItem -Path "E:\gitaguide_project" -Filter "*.rar" -Force -ErrorAction SilentlyContinue | ForEach-Object {
    Write-Host ("FOUND project: {0} - {1:N2} MB ({2:N2} GB)" -f $_.FullName, ($_.Length/1MB), ($_.Length/1GB))
}

# Check user home
Get-ChildItem -Path "$env:USERPROFILE" -Filter "*.rar" -Force -ErrorAction SilentlyContinue | ForEach-Object {
    Write-Host ("FOUND home: {0} - {1:N2} MB ({2:N2} GB)" -f $_.FullName, ($_.Length/1MB), ($_.Length/1GB))
}

# Check current dir
Write-Host "`nCurrent directory: $(Get-Location)"
Get-ChildItem -Filter "*.rar" -Force -ErrorAction SilentlyContinue | ForEach-Object {
    Write-Host ("FOUND CWD: {0} - {1:N2} MB ({2:N2} GB)" -f $_.FullName, ($_.Length/1MB), ($_.Length/1GB))
}

# Check Desktop
Get-ChildItem -Path "$env:USERPROFILE\Desktop" -Filter "*.rar" -Force -ErrorAction SilentlyContinue | ForEach-Object {
    Write-Host ("FOUND Desktop: {0} - {1:N2} MB ({2:N2} GB)" -f $_.FullName, ($_.Length/1MB), ($_.Length/1GB))
}

# Broad search
Write-Host "`n=== Broad search for recently created RAR files ==="
Get-ChildItem -Path "E:\" -Filter "*.rar" -Recurse -Force -ErrorAction SilentlyContinue | Where-Object { $_.CreationTime -gt (Get-Date).AddHours(-1) } | ForEach-Object {
    Write-Host ("FOUND: {0} - {1:N2} MB ({2:N2} GB)" -f $_.FullName, ($_.Length/1MB), ($_.Length/1GB))
}
