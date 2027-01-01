$ErrorActionPreference = 'Stop'

$SkillName = 'easygame'
$LegacySkillName = 'ai-minigame-publisher'
$Repo = if ($env:REPO) { $env:REPO } else { 'chloemflowers/easygame' }
$Branch = if ($env:BRANCH) { $env:BRANCH } else { 'main' }
$Proxy = if ($env:GITHUB_PROXY) { $env:GITHUB_PROXY.TrimEnd('/') + '/' } else { '' }

$LocalSource = $null
if ($PSScriptRoot) {
    $Candidate = Join-Path $PSScriptRoot ".agents\skills\$SkillName"
    if (Test-Path (Join-Path $Candidate 'SKILL.md')) {
        $LocalSource = $Candidate
    }
}

$TempDir = $null
try {
    if ($LocalSource) {
        $SourceDir = $LocalSource
    } else {
        $TempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("ai-minigame-pub-install-" + [guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Force -Path $TempDir | Out-Null
        $ZipFile = Join-Path $TempDir 'repo.zip'
        $RawUrl = "https://github.com/$Repo/archive/refs/heads/$Branch.zip"
        $DownloadUrl = "$Proxy$RawUrl"

        $Downloaded = $false
        try {
            Write-Host "Downloading $DownloadUrl ..."
            Invoke-WebRequest -Uri $DownloadUrl -OutFile $ZipFile -UseBasicParsing -TimeoutSec 30
            Expand-Archive -Path $ZipFile -DestinationPath $TempDir -Force
            $Downloaded = $true
        } catch {
            Write-Warning "ZIP download failed ($($_.Exception.Message)). Trying git clone fallback..."
            $GitBin = Get-Command git -ErrorAction SilentlyContinue
            if ($GitBin) {
                $CloneDir = Join-Path $TempDir 'cloned'
                $CloneUrl = "${Proxy}https://github.com/$Repo.git"
                & $GitBin.Source clone --depth 1 --branch $Branch $CloneUrl $CloneDir
                if ($LASTEXITCODE -eq 0) {
                    $Downloaded = $true
                }
            }
        }

        if (-not $Downloaded) {
            throw "Download failed. If GitHub is slow in your network, retry with `$env:GITHUB_PROXY='https://ghfast.top/' or clone the repo manually and run .\install.ps1."
        }

        $Found = Get-ChildItem -Path $TempDir -Directory | ForEach-Object {
            Join-Path $_.FullName ".agents\skills\$SkillName"
        } | Where-Object { Test-Path (Join-Path $_ 'SKILL.md') } | Select-Object -First 1
        if (-not $Found) {
            throw "Failed to locate .agents/skills/$SkillName inside downloaded package."
        }
        $SourceDir = $Found
    }

    $Targets = @(Join-Path $env:USERPROFILE '.agents\skills')
    if (Test-Path (Join-Path $env:USERPROFILE '.claude')) {
        $Targets += (Join-Path $env:USERPROFILE '.claude\skills')
    }

    foreach ($Base in $Targets) {
        New-Item -ItemType Directory -Force -Path $Base | Out-Null
        $LegacyDest = Join-Path $Base $LegacySkillName
        if (Test-Path $LegacyDest) {
            Remove-Item -Recurse -Force $LegacyDest
            Write-Host "[Migrated] Removed legacy '$LegacySkillName' -> upgraded to '$SkillName'"
        }
        $Dest = Join-Path $Base $SkillName
        if (Test-Path $Dest) {
            Remove-Item -Recurse -Force $Dest
        }
        Copy-Item -Recurse -Force $SourceDir $Dest
        Write-Host "[OK] Installed '$SkillName' -> $Dest"
    }

    $MainScript = Join-Path (Join-Path $Targets[0] $SkillName) 'scripts\publish.mjs'
    $DefaultWs = Join-Path $env:USERPROFILE 'easygame-workspace'

    Write-Host ""
    Write-Host "Done! EasyGame (formerly ai-minigame-publisher) is installed."
    Write-Host "  Workspace : $DefaultWs"
    Write-Host "  Manual run: node `"$MainScript`" studio --workspace `"$DefaultWs`""

    $SkipLaunch = ($env:NO_OPEN_STUDIO -eq '1') -or ($env:CI -eq 'true')
    if (-not $SkipLaunch) {
        $NodeBin = Get-Command node -ErrorAction SilentlyContinue
        if ($NodeBin) {
            $AlreadyUp = $false
            try {
                $Ping = Invoke-WebRequest -Uri 'http://127.0.0.1:4173/api/state' -UseBasicParsing -TimeoutSec 2
                if ($Ping.StatusCode -eq 200) { $AlreadyUp = $true }
            } catch {}

            if ($AlreadyUp) {
                Write-Host "[OK] EasyGame Studio is already running -> opening http://127.0.0.1:4173 ..."
                Start-Process 'http://127.0.0.1:4173'
            } else {
                New-Item -ItemType Directory -Force -Path $DefaultWs | Out-Null
                Write-Host "[OK] Launching EasyGame Visual Studio in background (set `$env:NO_OPEN_STUDIO='1' to skip)..."
                Start-Process -FilePath $NodeBin.Source -ArgumentList @($MainScript, 'studio', '--workspace', $DefaultWs)
            }
        } else {
            Write-Host "[TIP] Node.js 18+ not found. Install Node.js from https://nodejs.org/ then double-click start-studio.bat."
        }
    }
} finally {
    if ($TempDir -and (Test-Path $TempDir)) {
        Remove-Item -Recurse -Force $TempDir
    }
}
