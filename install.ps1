$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$base = "https://github.com/baothien-clound/setup/releases/latest/download"
$dir  = "$env:TEMP\autosetup"
New-Item $dir -ItemType Directory -Force | Out-Null

function Get-F($n) {
  $o = "$dir\$n"
  Invoke-WebRequest "$base/$n" -OutFile $o -UseBasicParsing
  return $o
}

# Cài app .exe
$apps = @(
  @{ f='7z.exe';          a='/S' },
  @{ f='winrar.exe';      a='/S' },
  @{ f='chrome.exe';      a='/silent /install' },
  @{ f='brave.exe';       a='/silent /install' },
  @{ f='foxit.exe';       a='/VERYSILENT /NORESTART' },
  @{ f='ultraviewer.exe'; a='/VERYSILENT /NORESTART' },
  @{ f='zalo.exe';        a='/S' },
  @{ f='hibit.exe';       a='/VERYSILENT /NORESTART' }
)
foreach ($x in $apps) {
  Write-Host ">> Cai $($x.f)" -ForegroundColor Cyan
  $p = Get-F $x.f
  Start-Process $p $x.a -Wait
}

# UniKey (portable)
Write-Host ">> UniKey" -ForegroundColor Cyan
$z = Get-F 'unikey.zip'
Expand-Archive $z 'C:\Program Files\UniKey' -Force

# Font
Write-Host ">> Font" -ForegroundColor Cyan
$z = Get-F 'fonts.zip'
Expand-Archive $z "$dir\Fonts" -Force
Get-ChildItem "$dir\Fonts" -Recurse -Include *.ttf,*.otf | ForEach-Object {
  Copy-Item $_.FullName 'C:\Windows\Fonts\' -Force
  New-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts' -Name $_.BaseName -Value $_.Name -PropertyType String -Force | Out-Null
}

# Office 365 (để cuối cùng)
Write-Host ">> Office 365" -ForegroundColor Cyan
$o = Get-F 'officesetup.exe'
Start-Process $o -Wait

Remove-Item $dir -Recurse -Force -ErrorAction SilentlyContinue
Write-Host "XONG!" -ForegroundColor Green
