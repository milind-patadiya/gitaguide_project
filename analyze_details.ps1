# Check for duplicate files in build that are copies of assets
Write-Host "=== MP3 files in assets/audio ==="
$assetMp3s = Get-ChildItem -Path 'e:\gitaguide_project\assets\audio' -Filter '*.mp3' -Force
Write-Host ("Count: {0}, Total: {1:N2} MB" -f $assetMp3s.Count, (($assetMp3s | Measure-Object -Property Length -Sum).Sum / 1MB))

Write-Host "`n=== MP3 files in build/flutter_assets ==="
$buildAssetMp3s = Get-ChildItem -Path 'e:\gitaguide_project\build\flutter_assets' -Recurse -Filter '*.mp3' -Force -ErrorAction SilentlyContinue
if ($buildAssetMp3s) {
    Write-Host ("Count: {0}, Total: {1:N2} MB" -f $buildAssetMp3s.Count, (($buildAssetMp3s | Measure-Object -Property Length -Sum).Sum / 1MB))
} else {
    Write-Host "No MP3s found in build/flutter_assets"
}

Write-Host "`n=== MP3 files elsewhere in build ==="
$allBuildMp3s = Get-ChildItem -Path 'e:\gitaguide_project\build' -Recurse -Filter '*.mp3' -Force -ErrorAction SilentlyContinue
if ($allBuildMp3s) {
    Write-Host ("Count: {0}, Total: {1:N2} MB" -f $allBuildMp3s.Count, (($allBuildMp3s | Measure-Object -Property Length -Sum).Sum / 1MB))
    # Show where they are
    $allBuildMp3s | Group-Object DirectoryName | ForEach-Object {
        $dirSize = ($_.Group | Measure-Object -Property Length -Sum).Sum
        Write-Host ("  {0}: {1} files, {2:N2} MB" -f $_.Name.Replace('e:\gitaguide_project\',''), $_.Count, ($dirSize / 1MB))
    }
}

Write-Host "`n=== Duplicate .so files ==="
$soFiles = Get-ChildItem -Path 'e:\gitaguide_project\build' -Recurse -Filter '*.so' -Force -ErrorAction SilentlyContinue
$soGroups = $soFiles | Group-Object Name
$duplicateSos = $soGroups | Where-Object { $_.Count -gt 1 }
$duplicateWaste = 0
foreach ($group in $duplicateSos) {
    $sizes = $group.Group | ForEach-Object { $_.Length }
    $uniqueSize = $sizes | Select-Object -First 1
    $wastedBytes = ($sizes | Measure-Object -Sum).Sum - $uniqueSize
    $duplicateWaste += $wastedBytes
}
Write-Host ("Total .so files: {0}" -f $soFiles.Count)
Write-Host ("Duplicate .so groups: {0}" -f $duplicateSos.Count)
Write-Host ("Space wasted by .so duplicates: {0:N2} MB" -f ($duplicateWaste / 1MB))

Write-Host "`n=== Checking winget/choco availability ==="
$has7z = $false
try {
    $7zPath = Get-Command 7z -ErrorAction SilentlyContinue
    if ($7zPath) { $has7z = $true; Write-Host "7z found at: $($7zPath.Source)" }
} catch {}

try {
    $wingetVersion = winget --version 2>$null
    Write-Host "winget available: $wingetVersion"
} catch {
    Write-Host "winget not available"
}

try {
    $chocoVersion = choco --version 2>$null
    Write-Host "choco available: $chocoVersion"
} catch {
    Write-Host "choco not available"
}

# Check if dotnet is available for compression
Write-Host "`n=== .NET Compression Capabilities ==="
Write-Host "PowerShell version: $($PSVersionTable.PSVersion)"
Write-Host "Checking System.IO.Compression availability..."
try {
    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    Write-Host "System.IO.Compression available - can use Optimal compression"
} catch {
    Write-Host "System.IO.Compression NOT available"
}
