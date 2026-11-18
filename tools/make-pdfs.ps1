# Rebuilds the two resume PDF files from resume/index.html.
# Run this after every change to the resume page:
#     powershell -ExecutionPolicy Bypass -File tools\make-pdfs.ps1
# It needs Google Chrome or Microsoft Edge, and an internet connection (the page loads its fonts from Google Fonts).

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$page = Join-Path $repo 'resume\index.html'

$browser = @(
  "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
  "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $browser) { throw 'Google Chrome or Microsoft Edge was not found.' }

$profileDir = Join-Path $env:TEMP 'resume-pdf-browser-profile'
$pageUrl = 'file:///' + ($page -replace '\\', '/')

foreach ($lang in 'en', 'ko') {
  $pdf = Join-Path $repo ("resume\Coleman_Seung_Pil_Resume_{0}.pdf" -f $lang.ToUpper())
  if (Test-Path $pdf) { Remove-Item $pdf }
  $arguments = @(
    '--headless=new', '--disable-gpu', '--no-pdf-header-footer',
    '--virtual-time-budget=15000',
    "--user-data-dir=$profileDir",
    "--print-to-pdf=$pdf",
    "$pageUrl`?lang=$lang"
  )
  Start-Process -FilePath $browser -ArgumentList $arguments -Wait -WindowStyle Hidden
  if (-not (Test-Path $pdf)) { throw "The PDF was not created: $pdf" }
  Write-Output ("Created {0} ({1:N0} bytes)" -f $pdf, (Get-Item $pdf).Length)
}
