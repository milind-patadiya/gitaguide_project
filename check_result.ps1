$file = Get-Item "E:\gitaguide_project_compressed.rar"
$sizeMB = [math]::Round($file.Length / 1MB, 2)
$sizeGB = [math]::Round($file.Length / 1GB, 2)
Write-Host "=== COMPRESSION RESULTS ==="
Write-Host ("Archive: {0}" -f $file.FullName)
Write-Host ("Size: {0:N2} MB ({1:N2} GB)" -f $sizeMB, $sizeGB)
Write-Host ""

# Compare with original
$originalSize = 2443.87  # MB from our earlier analysis
$compressionRatio = [math]::Round(($sizeMB / $originalSize) * 100, 1)
$savedMB = [math]::Round($originalSize - $sizeMB, 2)

Write-Host "=== COMPARISON ==="
Write-Host ("Original folder size: {0:N2} MB ({1:N2} GB)" -f $originalSize, ($originalSize/1024))
Write-Host ("Compressed archive:   {0:N2} MB ({1:N2} GB)" -f $sizeMB, $sizeGB)
Write-Host ("Space saved:          {0:N2} MB" -f $savedMB)
Write-Host ("Compression ratio:    {0}%" -f $compressionRatio)
Write-Host ""

if ($sizeMB -le 1024) {
    Write-Host "SUCCESS! Archive is under 1 GB!" -ForegroundColor Green
} else {
    Write-Host "Archive is still over 1 GB. Additional optimization needed." -ForegroundColor Yellow
}
