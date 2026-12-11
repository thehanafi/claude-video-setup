# Checks that everything the workshop needs is installed.
# Run: powershell -ExecutionPolicy Bypass -File .\check.ps1
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
            [Environment]::GetEnvironmentVariable('Path', 'User') + ";$HOME\.local\bin"
$script:missing = 0

function Check($label, $cmd, $verArgs, $fix) {
  $c = Get-Command $cmd -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($c -and -not ($cmd -eq 'python' -and $c.Source -like '*\WindowsApps\*')) {
    $v = (& $cmd $verArgs 2>&1 | Select-Object -First 1) -as [string]
    if ($v.Length -gt 60) { $v = $v.Substring(0, 60) }
    Write-Host ("  [OK] {0,-14} {1}" -f $label, $v) -ForegroundColor Green
  } else {
    Write-Host ("  [X]  {0,-14} missing - {1}" -f $label, $fix) -ForegroundColor Red
    $script:missing++
  }
}

Write-Host "Workshop setup check" -ForegroundColor White
Check 'Claude Code' 'claude'          '--version' 're-run the install command'
Check 'Git'         'git'             '--version' 're-run the install command'
Check 'Node.js'     'node'            '-v'        're-run the install command'
Check 'FFmpeg'      'ffmpeg'          '-version'  're-run the install command'
Check 'FFprobe'     'ffprobe'         '-version'  'comes with FFmpeg'
Check 'Python 3'    'python'          '--version' 're-run the install command'
Check 'yt-dlp'      'yt-dlp'          '--version' 're-run the install command'
Check 'Hyperframes' 'hyperframes.cmd' '--version' 'npm.cmd install -g hyperframes'

if (Get-Command node -ErrorAction SilentlyContinue) {
  $major = [int]((& node -v) -replace '^v(\d+).*', '$1')
  if ($major -lt 22) {
    Write-Host "  [X]  Node.js is v$major; Hyperframes needs v22 or newer" -ForegroundColor Red
    $script:missing++
  }
}

foreach ($s in @('hyperframes', 'remotion-best-practices')) {
  $label = 'skill: ' + ($s -split '-')[0]
  if (Test-Path (Join-Path $HOME ".claude\skills\$s")) {
    Write-Host ("  [OK] {0,-14} installed" -f $label) -ForegroundColor Green
  } else {
    Write-Host ("  [X]  {0,-14} missing - re-run the install command" -f $label) -ForegroundColor Red
    $script:missing++
  }
}

if ($script:missing -eq 0) { Write-Host "  All set." -ForegroundColor Green }
else { Write-Host "  $($script:missing) item(s) missing." -ForegroundColor Red }
