# Search for 7z in common locations
Write-Host "=== Searching for 7z.exe on the system ==="
$searchPaths = @(
    "C:\Program Files\7-Zip\7z.exe",
    "C:\Program Files (x86)\7-Zip\7z.exe",
    "${env:LOCALAPPDATA}\Programs\7-Zip\7z.exe",
    "${env:USERPROFILE}\7-Zip\7z.exe",
    "${env:USERPROFILE}\Downloads\7z*.exe"
)

foreach ($path in $searchPaths) {
    if (Test-Path $path) {
        Write-Host "FOUND: $path"
    }
}

# Also search in PATH-like locations
Write-Host "`nSearching via Get-Command..."
try {
    $found = Get-Command "7z" -ErrorAction Stop
    Write-Host "Found via Get-Command: $($found.Source)"
} catch {
    Write-Host "Not found via Get-Command"
}

# Search broader
Write-Host "`nSearching C: and E: for 7z.exe..."
$found = Get-ChildItem -Path "C:\Program Files*" -Filter "7z.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 3
if ($found) {
    foreach ($f in $found) { Write-Host "FOUND: $($f.FullName)" }
} else {
    Write-Host "Not found in Program Files"
}

# Check if WinRAR is available
Write-Host "`n=== Checking for WinRAR ==="
$rarPaths = @(
    "C:\Program Files\WinRAR\WinRAR.exe",
    "C:\Program Files\WinRAR\Rar.exe",
    "C:\Program Files (x86)\WinRAR\WinRAR.exe"
)
foreach ($path in $rarPaths) {
    if (Test-Path $path) {
        Write-Host "FOUND WinRAR: $path"
    }
}

# Check disk space for output
Write-Host "`n=== Available Disk Space ==="
Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Used -gt 0 } | ForEach-Object {
    Write-Host ("{0}: Free: {1:N2} GB, Used: {2:N2} GB" -f $_.Name, ($_.Free/1GB), ($_.Used/1GB))
}
