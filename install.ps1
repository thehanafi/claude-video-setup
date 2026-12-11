# =============================================================================
#  Claude Video Workshop - one-command setup for Windows 10/11
#
#  Run in PowerShell (not as Administrator):
#    irm https://raw.githubusercontent.com/thehanafi/claude-video-setup/main/install.ps1 | iex
#
#  Installs: Git (with Git LFS and Git Bash), Node.js 22+, FFmpeg, Python 3,
#  yt-dlp, Claude Code, Hyperframes (+ its Chrome), the Hyperframes and
#  Remotion skills for Claude, and the workshop folder in your home folder.
#  Safe to run again: anything already installed is skipped.
# =============================================================================

$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'

$RepoSlug    = 'thehanafi/claude-video-setup'
$RepoUrl     = "https://github.com/$RepoSlug.git"
$WorkshopDir = Join-Path $HOME 'claude-video-workshop'
$LogFile     = Join-Path $HOME 'claude-video-workshop-install.log'
$MinNode     = 22
$script:Failed = @()

try { Start-Transcript -Path $LogFile -Force | Out-Null } catch {}

function Step($t) { Write-Host ""; Write-Host "==> $t" -ForegroundColor Cyan }
function Ok($t)   { Write-Host "  [OK] $t" -ForegroundColor Green }
function Warn($t) { Write-Host "  [!]  $t" -ForegroundColor Yellow }
function Fail($t) { Write-Host "  [X]  $t" -ForegroundColor Red; $script:Failed += $t }

function Refresh-Path {
  $machine = [Environment]::GetEnvironmentVariable('Path', 'Machine')
  $user    = [Environment]::GetEnvironmentVariable('Path', 'User')
  $env:Path = "$machine;$user;$HOME\.local\bin"
}

# True if a real command exists (ignores the fake "python" that opens the Microsoft Store).
function Have($name) {
  $c = Get-Command $name -ErrorAction SilentlyContinue | Select-Object -First 1
  if (-not $c) { return $false }
  if ($c.Source -and $c.Source -like '*\WindowsApps\*' -and $name -like 'python*') { return $false }
  return $true
}

function Node-Major {
  try { return [int]((& node -v) -replace '^v(\d+).*', '$1') } catch { return 0 }
}

function Winget-Get($id, $label, $cmd) {
  if (Have $cmd) { Ok "$label already installed"; return }
  Write-Host "  Installing $label... (click Yes if Windows asks for permission)"
  winget install --id $id -e --source winget --silent --accept-source-agreements --accept-package-agreements | Out-Host
  Refresh-Path
  if (Have $cmd) { Ok "$label installed" } else { Fail "$label did not install (try: winget install --id $id -e)" }
}

# ---------------------------------------------------------------- welcome ---
Write-Host ""
Write-Host "  Claude Video Workshop setup" -ForegroundColor White
Write-Host "  This takes about 10-20 minutes. Keep this window open until it says DONE."
Write-Host "  Log: $LogFile"

$build = [Environment]::OSVersion.Version.Build
if ($build -lt 17763) {
  Fail "This Windows version is too old for Claude Code (needs Windows 10 version 1809 or newer)."
}

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
  Write-Host ""
  Write-Host "  'winget' is missing. Open the Microsoft Store, search for 'App Installer'," -ForegroundColor Yellow
  Write-Host "  click Install or Update, then run this command again." -ForegroundColor Yellow
  try { Stop-Transcript | Out-Null } catch {}
  return
}

Refresh-Path

# ---------------------------------------------------------------- tools -----
Step "Git (includes Git LFS and Git Bash, which Claude uses for commands)"
Winget-Get 'Git.Git' 'Git' 'git'
if (Have 'git') { & git lfs install --skip-repo 2>$null | Out-Null }

Step "Node.js $MinNode+"
if ((Have 'node') -and ((Node-Major) -ge $MinNode)) {
  Ok "Node.js $(& node -v) already installed"
} else {
  if (Have 'node') { Warn "Node.js $(& node -v) is too old; installing the current LTS" }
  winget install --id OpenJS.NodeJS.LTS -e --source winget --silent --accept-source-agreements --accept-package-agreements | Out-Host
  if ((Have 'node') -and ((Node-Major) -lt $MinNode)) {
    winget upgrade --id OpenJS.NodeJS.LTS -e --source winget --silent --accept-source-agreements --accept-package-agreements | Out-Host
  }
  Refresh-Path
  if ((Have 'node') -and ((Node-Major) -ge $MinNode)) { Ok "Node.js $(& node -v) installed" }
  else { Fail "Node.js $MinNode+ did not install (try: winget install OpenJS.NodeJS.LTS)" }
}

Step "FFmpeg (video engine)"
Winget-Get 'Gyan.FFmpeg' 'FFmpeg' 'ffmpeg'

Step "Python 3"
if (Have 'python') {
  Ok "Python 3 already installed"
} else {
  Write-Host "  Installing Python 3..."
  winget install --id Python.Python.3.12 -e --source winget --silent --accept-source-agreements --accept-package-agreements `
    --override '/quiet InstallAllUsers=0 PrependPath=1 Include_launcher=1' | Out-Host
  Refresh-Path
  if (Have 'python') { Ok "Python 3 installed" } else { Fail "Python 3 did not install (try: winget install Python.Python.3.12)" }
}

Step "yt-dlp (video downloader)"
Winget-Get 'yt-dlp.yt-dlp' 'yt-dlp' 'yt-dlp'

Step "Claude Code"
if (Have 'claude') {
  Ok "Claude Code already installed"
} else {
  & powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://claude.ai/install.ps1 | iex" | Out-Host
  $bin = Join-Path $HOME '.local\bin'
  $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
  if ($userPath -notlike "*$bin*") {
    [Environment]::SetEnvironmentVariable('Path', "$userPath;$bin", 'User')
  }
  Refresh-Path
  if (Have 'claude') { Ok "Claude Code installed" }
  else { Fail "Claude Code did not install (see https://code.claude.com/docs/en/troubleshoot-install)" }
}

# Use npm.cmd / npx.cmd: PowerShell often blocks the npm.ps1 versions.
if ((Have 'npm.cmd') -and ((Node-Major) -ge $MinNode)) {
  Step "Hyperframes (HTML-to-video renderer)"
  & npm.cmd install -g hyperframes@latest | Out-Host
  Refresh-Path
  if (Have 'hyperframes.cmd') {
    Ok "Hyperframes installed"
    Write-Host "  Downloading the Chrome that Hyperframes renders with..."
    & hyperframes.cmd browser ensure | Out-Host
    if ($LASTEXITCODE -eq 0) { Ok "Render browser ready" } else { Warn "Chrome download failed; it will retry on the first render" }
  } else {
    Fail "Hyperframes did not install (try: npm.cmd install -g hyperframes)"
  }

  Step "Video skills for Claude (Hyperframes + Remotion)"
  & npx.cmd -y skills@latest add heygen-com/hyperframes -g -a claude-code -s '*' -y | Out-Host
  if ($LASTEXITCODE -eq 0) { Ok "Hyperframes skills added" } else { Fail "Hyperframes skills did not install (try: npx.cmd skills add heygen-com/hyperframes)" }
  & npx.cmd -y skills@latest add remotion-dev/skills -g -a claude-code -s '*' -y | Out-Host
  if ($LASTEXITCODE -eq 0) { Ok "Remotion skills added" } else { Fail "Remotion skills did not install (try: npx.cmd skills add remotion-dev/skills)" }
} else {
  Fail "Skipping Hyperframes and skills because Node.js $MinNode+ is missing"
}

Step "Workshop folder"
if (Test-Path (Join-Path $WorkshopDir '.git')) {
  & git -C $WorkshopDir pull --ff-only | Out-Host
  if ($LASTEXITCODE -eq 0) { Ok "Workshop folder updated: $WorkshopDir" } else { Warn "Could not update $WorkshopDir (your own files are untouched)" }
} elseif (Test-Path $WorkshopDir) {
  Warn "$WorkshopDir already exists and is not from this repo; leaving it alone"
} elseif (Have 'git') {
  & git clone --depth 1 $RepoUrl $WorkshopDir | Out-Host
  if ($LASTEXITCODE -eq 0) { Ok "Workshop folder created: $WorkshopDir" } else { Fail "Could not download the workshop folder" }
} else {
  Fail "Could not download the workshop folder because Git is missing"
}

Step "Final check"
$check = Join-Path $WorkshopDir 'check.ps1'
if (Test-Path $check) { & powershell -NoProfile -ExecutionPolicy Bypass -File $check }

Write-Host ""
if ($script:Failed.Count -eq 0) {
  Write-Host "  DONE - everything is installed." -ForegroundColor Green
} else {
  Write-Host "  Finished, but these steps had problems:" -ForegroundColor Yellow
  $script:Failed | ForEach-Object { Write-Host "   - $_" -ForegroundColor Yellow }
  Write-Host "  Run the same command again, or show this window to the trainer."
  Write-Host "  Log file: $LogFile"
}
Write-Host ""
Write-Host "Next: close this window, open a NEW PowerShell window, then type:" -ForegroundColor White
Write-Host ""
Write-Host "    cd ~\claude-video-workshop"
Write-Host "    claude"
Write-Host ""
Write-Host "The first time, Claude asks you to log in with your Claude account (Pro plan or higher)."
try { Stop-Transcript | Out-Null } catch {}
