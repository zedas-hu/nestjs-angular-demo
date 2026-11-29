<#
.SYNOPSIS
Prepares the demo for local runs and Docker Compose: backend/.env and the SQLite database.

.DESCRIPTION
- Creates backend/.env from backend/.env.example when it is missing, and sets SESSION_SECRET to a random 64-character hex string. A valid existing secret (at least 32 characters) is kept unless -Force is given. Other lines are preserved.
- Copies database/seed/chinook.db to database/data/chinook.db when the data file is missing. An existing database is kept unless -ResetDatabase is given.

.PARAMETER Force
Regenerates SESSION_SECRET even if a valid one is already set. Existing login sessions become invalid.

.PARAMETER ResetDatabase
Replaces database/data/chinook.db with the seed copy and removes SQLite WAL, SHM and journal files. Local data changes are lost. Stop the backend first.

.PARAMETER RootDir
Repository root. Defaults to the folder containing this script.
#>
[CmdletBinding()]
param(
    [switch]$Force,
    [switch]$ResetDatabase,
    [string]$RootDir = $PSScriptRoot
)

$ErrorActionPreference = 'Stop'
$minSecretLength = 32

function Initialize-EnvFile {
    param([string]$RootDir, [switch]$Force)

    $examplePath = Join-Path $RootDir 'backend\.env.example'
    $envPath = Join-Path $RootDir 'backend\.env'

    if (-not (Test-Path -LiteralPath $examplePath -PathType Leaf)) {
        throw "Template not found: $examplePath"
    }

    $source = if (Test-Path -LiteralPath $envPath) { $envPath } else { $examplePath }
    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.AddRange([string[]]@(Get-Content -LiteralPath $source))

    $secretIndex = -1
    $currentSecret = ''
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match '^\s*SESSION_SECRET\s*=\s*(.*?)\s*$') {
            $secretIndex = $i
            $currentSecret = $Matches[1]
            break
        }
    }

    $changed = $false
    if ($currentSecret.Length -ge $minSecretLength -and -not $Force) {
        Write-Host 'SESSION_SECRET is already set, keeping it (use -Force to regenerate).'
    } else {
        $bytes = New-Object byte[] 32
        [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
        $entry = 'SESSION_SECRET=' + (-join ($bytes | ForEach-Object { $_.ToString('x2') }))
        if ($secretIndex -ge 0) {
            $lines[$secretIndex] = $entry
        } else {
            $lines.Add($entry)
        }
        $changed = $true
        Write-Host 'SESSION_SECRET generated.'
    }

    if ($source -eq $examplePath -or $changed) {
        # UTF-8 without BOM, so dotenv parsing of the first key is not affected.
        [System.IO.File]::WriteAllLines($envPath, $lines, [System.Text.UTF8Encoding]::new($false))
        Write-Host "Written: $envPath"
    } else {
        Write-Host "No changes needed: $envPath"
    }
}

function Initialize-Database {
    param([string]$RootDir, [switch]$Reset)

    $seedDatabase = Join-Path $RootDir 'database\seed\chinook.db'
    $dataDirectory = Join-Path $RootDir 'database\data'
    $database = Join-Path $dataDirectory 'chinook.db'

    if (-not (Test-Path -LiteralPath $seedDatabase -PathType Leaf)) {
        throw "Seed database not found: $seedDatabase"
    }
    if ((Get-Item -LiteralPath $seedDatabase).Length -eq 0) {
        throw "Seed database is empty: $seedDatabase"
    }

    New-Item -ItemType Directory -Path $dataDirectory -Force | Out-Null

    if ((Test-Path -LiteralPath $database) -and -not $Reset) {
        Write-Host "Database already exists, keeping it (use -ResetDatabase to restore the seed): $database"
        return
    }

    Write-Host 'Restoring the SQLite database from the seed file. Make sure the backend is stopped.'

    $databaseFiles = @(
        $database
        ('{0}-wal' -f $database)
        ('{0}-shm' -f $database)
        ('{0}-journal' -f $database)
    )
    foreach ($file in $databaseFiles) {
        if (Test-Path -LiteralPath $file) {
            Remove-Item -LiteralPath $file -Force
        }
    }

    Copy-Item -LiteralPath $seedDatabase -Destination $database
    Write-Host "Database restored to: $database"
}

Initialize-EnvFile -RootDir $RootDir -Force:$Force
Initialize-Database -RootDir $RootDir -Reset:$ResetDatabase
