# Install Sysmon on the lab Windows endpoint. Run from an elevated PowerShell.
# Sysmon64.exe is downloaded from Microsoft and is not stored in git.
#   https://download.sysinternals.com/files/Sysmon.zip

$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
Start-Transcript -Path (Join-Path $here "install-sysmon.log") -Force | Out-Null
$exe = Join-Path $here "Sysmon64.exe"
$config = Join-Path $here "sysmon-lab.xml"

if (-not (Test-Path $exe)) {
    throw "Sysmon64.exe is not next to this script. Unzip Microsoft's Sysmon.zip into this folder."
}
if (-not (Test-Path $config)) {
    throw "sysmon-lab.xml is missing."
}

& $exe -accepteula -i $config
Get-Service Sysmon64 | Format-List Name, Status, StartType
Write-Host "Recent Sysmon events:"
Get-WinEvent -LogName "Microsoft-Windows-Sysmon/Operational" -MaxEvents 5 |
    Select-Object TimeCreated, Id
