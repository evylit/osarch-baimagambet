$out = Join-Path $HOME 'lab09-powershell-help\evidence'
Start-Transcript -Path (Join-Path $out 'help-session.txt') -Append | Out-Null
function Step([string]$c) { Write-Host ''; Write-Host "PS> $c"; try { Invoke-Expression $c 2>&1 | Out-String -Width 160 | Write-Host } catch { Write-Host "ERROR: $($_.Exception.Message)" } }
function Q([string]$t) { Write-Host ''; Write-Host "######## $t" }
Q 'Q7 again - count'
Step 'Get-Command -Noun Item | Measure-Object'
Step 'Get-Command -Noun Item | Where-Object CommandType -eq Cmdlet | Measure-Object'
Q 'Q10 again - the #StartupType name is not a .NET type'
Step 'Get-Help Get-Service -Full | Out-String -Stream | Select-String -Pattern OUTPUTS -Context 0,6'
Step '(Get-Service -Name Spooler).GetType().FullName'
Q 'Q15 again - policy without the Bypass that started this script'
Step "& (Join-Path `$PSHOME 'pwsh.exe') -NoProfile -Command 'Get-ExecutionPolicy'"
Step 'Get-Help Set-ExecutionPolicy -Examples | Out-String -Stream | Select-String -Pattern CurrentUser'
Stop-Transcript | Out-Null
