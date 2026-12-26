# Lab 9 - help-system scavenger hunt. Every command below is printed, then run.
$ErrorActionPreference = 'Continue'
$out = Join-Path $HOME 'lab09-powershell-help\evidence'
New-Item -ItemType Directory -Force $out | Out-Null
Start-Transcript -Path (Join-Path $out 'help-session.txt') -Force | Out-Null
function Step([string]$c) {
    Write-Host ''
    Write-Host "PS> $c"
    try { Invoke-Expression $c 2>&1 | Out-String -Width 160 | Write-Host }
    catch { Write-Host "ERROR: $($_.Exception.Message)" }
}
function Q([string]$t) { Write-Host ''; Write-Host "######## $t" }
Step '$PSVersionTable.PSVersion'
Step 'Get-Help Get-Process -Examples | Select-Object -First 1 | Out-String | Measure-Object -Line'

Q 'Q1 stop a service'
Step 'Get-Command -Verb Stop'
Step 'Get-Help Stop-Service -Examples'
Step 'Get-Help Stop-Service -Parameter NoWait'
Step 'Get-Help Stop-Service -Parameter Force'

Q 'Q2 list a folder'
Step 'Get-Alias dir'
Step 'Get-Command -Noun ChildItem'
Step 'Get-Help Get-ChildItem -Parameter Recurse'
Step 'Get-Help Get-ChildItem -Parameter Depth'

Q 'Q3 hidden files'
Step 'Get-Help Get-ChildItem -Parameter Hidden'
Step 'Get-Help Get-ChildItem -Parameter Force'
Step 'Get-Help Get-ChildItem -Parameter Attributes'

Q 'Q4 newest events'
Step 'Get-Help Get-WinEvent -Parameter LogName'
Step 'Get-Help Get-WinEvent -Parameter MaxEvents'
Step 'Get-Help Get-WinEvent -Parameter Oldest'
Step 'Get-WinEvent -LogName System -MaxEvents 20'

Q 'Q5 wildcards in -Name'
Step 'Get-Help Get-Process -Parameter Name'
Step 'Get-Process -Name svc*'

Q 'Q6 gci'
Step 'Get-Alias gci'
Step 'Get-Alias -Definition Get-ChildItem'

Q 'Q7 noun Item'
Step 'Get-Command -Noun Item'
Step '(Get-Command -Noun Item -CommandType Cmdlet).Count'

Q 'Q8 approved verbs'
Step 'Get-Command *verb*'
Step 'Get-Help Get-Verb'
Step 'Get-Verb -Verb New, Create'
Step 'Get-Verb -Group Common'

Q 'Q9 process memory'
Step 'Get-Process -Id $PID | Get-Member -Name *memory*'
Step 'Get-Process -Id $PID | Get-Member -MemberType AliasProperty'
Step 'Get-Process -Id $PID | Get-Member -Name *Working*, *Paged*, *Private*'

Q 'Q10 Get-Service type'
Step 'Get-Service | Get-Member -MemberType Property'

Q 'Q11 comparison operators'
Step 'Get-Help about_*operator*'
Step 'Get-Help about_Comparison_Operators | Select-String -Pattern ''-ceq'', ''case-sensitive'' -SimpleMatch'
Step '''Abc'' -ceq ''abc'''
Step '''Abc'' -eq ''abc'''

Q 'Q12 TCP port 443'
Step 'Get-Command *connection*'
Step 'Get-Help Test-Connection -Parameter TcpPort'
Step 'Test-Connection example.com -TcpPort 443'
Step 'Get-Help Test-NetConnection -Parameter Port'
Step 'Test-NetConnection example.com -Port 443'

Q 'Q13 -WhatIf'
Step 'Get-Help Stop-Service -Parameter WhatIf'
Step 'Get-Help about_*Common*'
Step 'Get-Help about_CommonParameters | Select-String -Pattern ''-WhatIf'' -Context 0,8 -SimpleMatch'
Step 'Stop-Service -Name Spooler -WhatIf'

Q 'Q14 CSV export'
Step 'Get-Command *csv*'
Step 'Get-Help Export-Csv -Parameter NoClobber'
Step 'Get-Help Export-Csv -Parameter Force'

Q 'Q15 execution policy'
Step 'Get-ExecutionPolicy'
Step 'Get-ExecutionPolicy -List'
Step 'Get-Command *ExecutionPolicy*'
Step 'Get-Help Set-ExecutionPolicy -Parameter Scope'

Stop-Transcript | Out-Null
'LAB9-DONE'
