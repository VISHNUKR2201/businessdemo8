# Image Conversion Script - JPG to WebP
# This script converts JPG images to WebP format using PowerShell and .NET

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Image Converter: JPG to WebP" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Set the images directory
$imagesDir = "c:\Users\ASUS\OneDrive\Desktop\business\images"

# List of images to convert (only the ones used in the website)
$imagesToConvert = @("4.jpg", "5.jpg", "12.jpg", "13.jpg", "14.jpg", "15.jpg")

Write-Host "Images directory: $imagesDir" -ForegroundColor Yellow
Write-Host "Images to convert: $($imagesToConvert.Count)" -ForegroundColor Yellow
Write-Host ""

# Check if directory exists
if (-not (Test-Path $imagesDir)) {
    Write-Host "ERROR: Images directory not found!" -ForegroundColor Red
    exit 1
}

# Load required assemblies for image processing
Add-Type -AssemblyName System.Drawing

$convertedCount = 0
$errorCount = 0

foreach ($imageFile in $imagesToConvert) {
    $sourcePath = Join-Path $imagesDir $imageFile
    $targetPath = Join-Path $imagesDir ($imageFile -replace '\.jpg$', '.webp')
    
    Write-Host "Processing: $imageFile" -ForegroundColor White
    
    if (-not (Test-Path $sourcePath)) {
        Write-Host "  [SKIP] Source file not found" -ForegroundColor Yellow
        $errorCount++
        continue
    }
    
    if (Test-Path $targetPath) {
        Write-Host "  [EXISTS] WebP file already exists, skipping..." -ForegroundColor Yellow
        continue
    }
    
    try {
        # Note: PowerShell's System.Drawing doesn't natively support WebP
        # We'll use a workaround with ImageMagick if available, or provide instructions
        
        # Check if ImageMagick is installed
        $magickPath = Get-Command "magick" -ErrorAction SilentlyContinue
        
        if ($magickPath) {
            # Use ImageMagick to convert
            Write-Host "  [CONVERTING] Using ImageMagick..." -ForegroundColor Cyan
            & magick convert "$sourcePath" -quality 85 "$targetPath"
            
            if ($LASTEXITCODE -eq 0) {
                Write-Host "  [SUCCESS] Converted to WebP" -ForegroundColor Green
                $convertedCount++
            } else {
                Write-Host "  [ERROR] Conversion failed" -ForegroundColor Red
                $errorCount++
            }
        } else {
            Write-Host "  [INFO] ImageMagick not found" -ForegroundColor Yellow
            Write-Host "  [ACTION REQUIRED] Please convert manually or install ImageMagick" -ForegroundColor Yellow
            $errorCount++
        }
    }
    catch {
        Write-Host "  [ERROR] $($_.Exception.Message)" -ForegroundColor Red
        $errorCount++
    }
    
    Write-Host ""
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Conversion Summary:" -ForegroundColor Cyan
Write-Host "  Converted: $convertedCount" -ForegroundColor Green
Write-Host "  Errors/Skipped: $errorCount" -ForegroundColor $(if ($errorCount -gt 0) { "Yellow" } else { "Green" })
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

if ($errorCount -gt 0 -and -not (Get-Command "magick" -ErrorAction SilentlyContinue)) {
    Write-Host "ImageMagick is not installed. To install it:" -ForegroundColor Yellow
    Write-Host "1. Download from: https://imagemagick.org/script/download.php#windows" -ForegroundColor White
    Write-Host "2. Or use Chocolatey: choco install imagemagick" -ForegroundColor White
    Write-Host "3. Or use winget: winget install ImageMagick.ImageMagick" -ForegroundColor White
    Write-Host ""
    Write-Host "Alternatively, you can use an online converter:" -ForegroundColor Yellow
    Write-Host "- https://cloudconvert.com/jpg-to-webp" -ForegroundColor White
    Write-Host "- https://convertio.co/jpg-webp/" -ForegroundColor White
    Write-Host ""
}

Write-Host "Press any key to exit..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
