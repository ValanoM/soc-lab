# Run in PowerShell as Administrator on End user1.
# If paste from Ubuntu fails, copy THIS file from the host share:
#   \\VBOXSVR\soclab\install-wazuh-agent.ps1
#
# Match -Version to Ubuntu:  dpkg -l wazuh-manager

param(
    [string]$Manager = "192.168.56.10",
    [string]$AgentName = "enduser1",
    [string]$Version = "4.14.1"
)

$ErrorActionPreference = "Stop"
$msi = Join-Path $env:TEMP "wazuh-agent.msi"
$url = "https://packages.wazuh.com/4.x/windows/wazuh-agent-$Version-1.msi"

Write-Host "Downloading $url"
Invoke-WebRequest -Uri $url -OutFile $msi

Write-Host "Installing agent -> $Manager as $AgentName"
$args = "/i `"$msi`" /q WAZUH_MANAGER=`"$Manager`" WAZUH_REGISTRATION_SERVER=`"$Manager`" WAZUH_AGENT_NAME=`"$AgentName`""
Start-Process -FilePath "msiexec.exe" -ArgumentList $args -Wait

Start-Service -Name "WazuhSvc" -ErrorAction SilentlyContinue
if (-not (Get-Service -Name "WazuhSvc" -ErrorAction SilentlyContinue)) {
    net start Wazuh
}

Get-Service *wazuh* | Format-Table Name, Status
Write-Host "Done. In Wazuh, Agents should show $AgentName as Active."
