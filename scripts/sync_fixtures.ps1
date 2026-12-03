#!/usr/bin/env pwsh
<#
.SYNOPSIS
Sync fixtures from /contract/fixtures to /mobile/assets/fixtures

.DESCRIPTION
Copies all JSON fixture files from the root contract/fixtures directory
to the mobile app's assets/fixtures directory for Flutter bundling.
Also verifies that the two directories are in sync.

.EXAMPLE
.\scripts\sync_fixtures.ps1
# Syncs fixtures and verifies they match

.NOTES
Run this after updating fixtures in /contract/fixtures/
#>

param(
    [switch]$VerifyOnly = $false,
    [switch]$Force = $false
)

$sourceDir = "$PSScriptRoot/../contract/fixtures"
$targetDir = "$PSScriptRoot/../mobile/assets/fixtures"

Write-Host "Syncing fixtures..." -ForegroundColor Cyan
Write-Host "Source: $sourceDir" -ForegroundColor Gray
Write-Host "Target: $targetDir" -ForegroundColor Gray

if (-not (Test-Path $sourceDir)) {
    Write-Error "Source directory not found: $sourceDir"
    exit 1
}

if (-not (Test-Path $targetDir)) {
    Write-Host "Creating target directory: $targetDir" -ForegroundColor Yellow
    New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
}

$sourceFiles = Get-ChildItem -Path $sourceDir -Filter "*.json" | Sort-Object Name
$targetFiles = Get-ChildItem -Path $targetDir -Filter "*.json" | Sort-Object Name

$mismatch = $false
$copied = 0
$updated = 0

foreach ($sourceFile in $sourceFiles) {
    $targetFile = Join-Path $targetDir $sourceFile.Name
    
    if (Test-Path $targetFile) {
        $sourceHash = Get-FileHash -Path $sourceFile.FullName -Algorithm SHA256
        $targetHash = Get-FileHash -Path $targetFile -Algorithm SHA256
        
        if ($sourceHash.Hash -ne $targetHash.Hash) {
            if ($VerifyOnly) {
                Write-Warning "MISMATCH: $($sourceFile.Name) differs between source and target"
                $mismatch = $true
            } else {
                Copy-Item -Path $sourceFile.FullName -Destination $targetFile -Force
                Write-Host "UPDATED: $($sourceFile.Name)" -ForegroundColor Yellow
                $updated++
            }
        }
    } else {
        if ($VerifyOnly) {
            Write-Warning "MISSING: $($sourceFile.Name) not found in target"
            $mismatch = $true
        } else {
            Copy-Item -Path $sourceFile.FullName -Destination $targetFile -Force
            Write-Host "COPIED: $($sourceFile.Name)" -ForegroundColor Green
            $copied++
        }
    }
}

# Check for extra files in target
foreach ($targetFile in $targetFiles) {
    $sourceFile = Join-Path $sourceDir $targetFile.Name
    if (-not (Test-Path $sourceFile)) {
        Write-Warning "EXTRA: $($targetFile.Name) exists in target but not in source"
        if (-not $VerifyOnly -and $Force) {
            Remove-Item -Path $targetFile.FullName -Force
            Write-Host "REMOVED: $($targetFile.Name)" -ForegroundColor Red
        }
        $mismatch = $true
    }
}

Write-Host "`nSummary:" -ForegroundColor Cyan
if ($VerifyOnly) {
    if ($mismatch) {
        Write-Host "  FAILED: Fixtures are out of sync" -ForegroundColor Red
        Write-Host "  Run without -VerifyOnly to sync" -ForegroundColor Gray
        exit 1
    } else {
        Write-Host "  OK: Fixtures are in sync" -ForegroundColor Green
        exit 0
    }
} else {
    Write-Host "  Copied: $copied" -ForegroundColor Green
    Write-Host "  Updated: $updated" -ForegroundColor Yellow
    if ($mismatch) {
        Write-Host "  Note: Some files still differ (run with -Force to remove extras)" -ForegroundColor Yellow
    } else {
        Write-Host "  OK: All fixtures synced" -ForegroundColor Green
    }
    exit 0
}