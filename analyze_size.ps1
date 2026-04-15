# Analyze top-level directory sizes
Write-Host "=== TOP-LEVEL DIRECTORY SIZES ==="
Get-ChildItem -Directory -Force | ForEach-Object {
    $dirSize = (Get-ChildItem $_.FullName -Recurse -Force -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
    if ($null -eq $dirSize) { $dirSize = 0 }
    [PSCustomObject]@{
        Name   = $_.Name
        SizeMB = [math]::Round($dirSize / 1MB, 2)
    }
} | Sort-Object SizeMB -Descending | Format-Table -AutoSize

Write-Host "`n=== FILE SIZES BY EXTENSION ==="
Get-ChildItem -Recurse -Force -File -ErrorAction SilentlyContinue | Group-Object Extension | ForEach-Object {
    $totalSize = ($_.Group | Measure-Object -Property Length -Sum).Sum
    [PSCustomObject]@{
        Extension = $_.Name
        Count     = $_.Count
        SizeMB    = [math]::Round($totalSize / 1MB, 2)
    }
} | Sort-Object SizeMB -Descending | Select-Object -First 20 | Format-Table -AutoSize

Write-Host "`n=== LARGEST 30 FILES ==="
Get-ChildItem -Recurse -Force -File -ErrorAction SilentlyContinue | Sort-Object Length -Descending | Select-Object -First 30 @{Name='SizeMB';Expression={[math]::Round($_.Length/1MB,2)}}, FullName | Format-Table -AutoSize

Write-Host "`n=== TOTAL PROJECT SIZE ==="
$totalSize = (Get-ChildItem -Recurse -Force -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
Write-Host ("Total: {0:N2} MB ({1:N2} GB)" -f ($totalSize/1MB), ($totalSize/1GB))
