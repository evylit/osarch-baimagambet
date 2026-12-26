# Lab 9 — The help-system scavenger hunt

Name: Baimagambet Alikhan · Pair: *Worked alone :(**
Machine: `lab002-windows`, Windows 10 32-bit (build 10240), PowerShell 7.7.0 (x86 zip), CMD
Date: 21 December 2026. The VM clock was wrong and shows 18 December in the outputs.

**How this was done.** The help commands were run with assistance, not typed by me. This is listed in the declaration table of the root README. Each command was put into a script ([scripts/](scripts/)) that prints the command and then its output, so [evidence/help-session.txt](evidence/help-session.txt) shows every command next to what it returned. Only the built-in help was used: no web search and no Microsoft Learn.

## What I did

1. PowerShell 7.7.0 was installed on the VM earlier, and the help was updated with `Update-Help -UICulture en-US -ErrorAction SilentlyContinue`. Check: `Get-Help Get-Process -Examples` returns numbered examples (204 lines), so the full help is there.
2. Ran all fifteen questions in PowerShell 7 with a transcript: [scripts/lab9-help.ps1](scripts/lab9-help.ps1), then a second pass for Q7, Q10 and Q15: [scripts/lab9-more.ps1](scripts/lab9-more.ps1).
3. Did Q1, Q2 and Q3 again in `cmd.exe`, using only CMD's own help: [scripts/lab9-cmd.bat](scripts/lab9-cmd.bat) and [scripts/lab9-cmdextra.bat](scripts/lab9-cmdextra.bat). The output is in [evidence/cmd-equivalents.txt](evidence/cmd-equivalents.txt).

## Result — fifteen questions

### Q1 — stop a service

> Which cmdlet stops a service, and which of its parameters stops it even when other services depend on it?

**Answer:** `Stop-Service`, with `Force`. The help says: "Forces the cmdlet to stop a service even if that service has dependent services."

**Path:** `Get-Command -Verb Stop` → `Get-Help Stop-Service -Examples` → `Get-Help Stop-Service -Parameter NoWait` → `Get-Help Stop-Service -Parameter Force`

**Note:** `-NoWait` was a dead end. It sounded like "don't wait for the others", but its help only says "uses the no wait option".

### Q2 — list a folder

> Which cmdlet lists the contents of a folder, and which parameter makes it go into every subfolder?

**Answer:** `Get-ChildItem`, with `-Recurse`: "Gets the items in the specified locations and in all child items of the locations." `-Depth` limits how deep `-Recurse` goes.

**Path:** `Get-Alias dir` → `Get-Command -Noun ChildItem` → `Get-Help Get-ChildItem -Parameter Recurse` → `Get-Help Get-ChildItem -Parameter Depth`

### Q3 — hidden files

> That same cmdlet does not show hidden files by default. Which parameter shows them? Is there more than one way?

**Answer:** Yes, there are three ways:
- `-Force` shows hidden items together with the normal ones.
- `-Hidden` shows only hidden items.
- `-Attributes Hidden` (or `H`) does the same as `-Hidden` and can be combined with other attributes.

The `-Hidden` help says it directly: "By default, `Get-ChildItem` doesn't display hidden items. Use the **Force** parameter to get hidden items."

**Path:** `Get-Help Get-ChildItem -Parameter Hidden` → `Get-Help Get-ChildItem -Parameter Force` → `Get-Help Get-ChildItem -Parameter Attributes`

### Q4 — newest events

> Write the command that shows the 20 newest events from the System log with `Get-WinEvent`.

**Answer:**

```powershell
Get-WinEvent -LogName System -MaxEvents 20
```

No sorting is needed. The help for `-Oldest` says "By default, events are returned in newest-first order." The command ran and returned 20 events, newest first.

**Path:** `Get-Help Get-WinEvent -Parameter LogName` → `Get-Help Get-WinEvent -Parameter MaxEvents` → `Get-Help Get-WinEvent -Parameter Oldest` → `Get-WinEvent -LogName System -MaxEvents 20`

### Q5 — wildcards in -Name

> Does the `-Name` parameter of `Get-Process` accept wildcards such as `svc*`? Quote the line of help that tells you.

**Answer:** Yes. The line is `Accept wildcard characters?  true`. The description also says "use wildcard characters". `Get-Process -Name svc*` returned 14 `svchost` processes.

**Path:** `Get-Help Get-Process -Parameter Name` → `Get-Process -Name svc*`

### Q6 — gci

> What is `gci`? Name every other alias of the same command on your machine.

**Answer:** `gci` is an alias of `Get-ChildItem`. The other aliases on this machine are `dir` and `ls`.

**Path:** `Get-Alias gci` → `Get-Alias -Definition Get-ChildItem`

### Q7 — noun Item

> List every cmdlet whose noun is `Item`. How many are there?

**Answer:** There are 9: `Clear-Item`, `Copy-Item`, `Get-Item`, `Invoke-Item`, `Move-Item`, `New-Item`, `Remove-Item`, `Rename-Item`, `Set-Item`. All 9 are cmdlets.

**Path:** `Get-Command -Noun Item` → `(Get-Command -Noun Item -CommandType Cmdlet).Count` (error) → `Get-Command -Noun Item | Measure-Object` → `Get-Command -Noun Item | Where-Object CommandType -eq Cmdlet | Measure-Object`

**Note:** dead end. `-Noun` and `-CommandType` cannot be used together: "Parameter set cannot be resolved using the specified named parameters." Filtering with `Where-Object` instead gave the same count, 9.

### Q8 — approved verbs

> You are writing a command that creates a new user. Should its verb be `Create` or `New`? Which command shows the list of approved verbs?

**Answer:** `New`. `Get-Verb` shows the approved verbs ("Gets approved PowerShell verbs."). Asking for both verbs, `Get-Verb -Verb New, Create`, returns only `New`, "Creates a resource". `Create` is not approved.

**Path:** `Get-Command *verb*` → `Get-Help Get-Verb` → `Get-Verb -Verb New, Create` → `Get-Verb -Group Common`

### Q9 — process memory

> Which properties of a process object hold its memory use? Name at least three.

**Answer:** These all hold memory use:
- `WorkingSet64` (alias `WS`)
- `PagedMemorySize64` (alias `PM`)
- `PrivateMemorySize64`
- `VirtualMemorySize64` (alias `VM`)
- `NonpagedSystemMemorySize64` (alias `NPM`)
- the `Peak...` versions, such as `PeakWorkingSet64`

**Path:** `Get-Process -Id $PID | Get-Member -Name *memory*` → `Get-Process -Id $PID | Get-Member -MemberType AliasProperty` → `Get-Process -Id $PID | Get-Member -Name *Working*, *Paged*, *Private*`

**Note:** `*memory*` alone misses the working set, the number Task Manager shows. The aliases from the second step point to it: `WS = WorkingSet64`.

### Q10 — Get-Service type

> What is the full type name of the objects that `Get-Service` returns?

**Answer:** `System.ServiceProcess.ServiceController`

**Path:** `Get-Service | Get-Member -MemberType Property` → `Get-Help Get-Service -Full | Out-String -Stream | Select-String -Pattern OUTPUTS -Context 0,6` → `(Get-Service -Name Spooler).GetType().FullName`

**Note:** almost a wrong answer. In PowerShell 7, `Get-Member` prints `TypeName: System.Service.ServiceController#StartupType`. That is a name PowerShell adds for formatting, not the .NET type. The OUTPUTS section of the full help and `GetType()` both give `System.ServiceProcess.ServiceController`.

### Q11 — comparison operators

> Which `about_` topic explains comparison operators, and which operator compares two strings case-sensitively for equality?

**Answer:** `about_Comparison_Operators`. The operator is `-ceq`: "-ceq is the case-sensitive version of -eq". Test: `'Abc' -ceq 'abc'` gives `False`, while `'Abc' -eq 'abc'` gives `True`.

**Path:** `Get-Help about_*operator*` → `Get-Help about_Comparison_Operators | Select-String -Pattern '-ceq', 'case-sensitive' -SimpleMatch` → `'Abc' -ceq 'abc'` → `'Abc' -eq 'abc'`

**Note:** `Select-String` did not filter anything and printed the whole topic, because `Get-Help` returns an object, not lines of text. The answer is in the "Common features" section. `Out-String -Stream` first fixes this (used in Q10).

### Q12 — TCP port 443

> Find a cmdlet that tells you whether a computer answers on TCP port 443. Write the command for example.com.

**Answer:**

```powershell
Test-Connection example.com -TcpPort 443
```

It returned `True`. The help says: "The cmdlet returns `$true` if a connection is made."

**Path:** `Get-Command *connection*` → `Get-Help Test-Connection -Parameter TcpPort` → `Test-Connection example.com -TcpPort 443` → `Get-Help Test-NetConnection -Parameter Port` → `Test-NetConnection example.com -Port 443`

**Note:** dead end. `Test-NetConnection` is in the list, but in PowerShell 7 on this VM it does not load: "Windows PowerShell 5.1 is required to load modules using Windows PowerShell…", and build 10240 has 5.0. It does not even show its help.

### Q13 — -WhatIf

> What does `-WhatIf` do? Which `about_` topic explains it once, for every command that has it?

**Answer:** It shows what the command would do without doing it: "Shows what would happen if the cmdlet runs. The cmdlet is not run." The topic is `about_CommonParameters`, which lists it under "Risk management parameters" with the alias `wi`.

Test: `Stop-Service -Name Spooler -WhatIf` printed `What if: Performing the operation "Stop-Service" on target "…(Spooler)"`, and the service kept running.

**Path:** `Get-Help Stop-Service -Parameter WhatIf` → `Get-Help about_*Common*` → `Get-Help about_CommonParameters | Select-String -Pattern '-WhatIf' -Context 0,8 -SimpleMatch` → `Stop-Service -Name Spooler -WhatIf`

**Note:** `Get-Help about_*Common*` matched only one topic, so it printed the whole topic at once.

### Q14 — CSV export

> Which cmdlet writes objects to a CSV file, and which parameter stops it from overwriting a file that already exists?

**Answer:** `Export-Csv`, with `-NoClobber`: "Use this parameter so that `Export-Csv` does not overwrite an existing file."

**Path:** `Get-Command *csv*` → `Get-Help Export-Csv -Parameter NoClobber` → `Get-Help Export-Csv -Parameter Force`

**Note:** `-Force` does the opposite. It lets `Export-Csv` overwrite read-only files.

### Q15 — execution policy

> What is the execution policy on your machine right now? Which cmdlet changes it, and which parameter value changes it only for your user?

**Answer:** The machine's policy is `RemoteSigned`, in scope `LocalMachine`. `Set-ExecutionPolicy` changes it, and `-Scope CurrentUser` changes it only for your user, for example `Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser`.

**Path:** `Get-ExecutionPolicy` → `Get-ExecutionPolicy -List` → `Get-Command *ExecutionPolicy*` → `Get-Help Set-ExecutionPolicy -Parameter Scope` → `pwsh -NoProfile -Command Get-ExecutionPolicy` → `Get-Help Set-ExecutionPolicy -Examples | Out-String -Stream | Select-String CurrentUser`

**Note:** dead end. `Get-ExecutionPolicy` said `Bypass`. That came from `-ExecutionPolicy Bypass`, which started the script and only applies to that process (`Process  Bypass` in `-List`). A new `pwsh` started from inside it still said `Bypass`, because it inherits the setting. `-List` shows the real machine setting.

## Three of them in CMD

The output of every help command below is in [evidence/cmd-equivalents.txt](evidence/cmd-equivalents.txt).

### CMD 1 — Q1, stop a service

**Command:** `sc stop Spooler` or `net stop Spooler`

**Help I read:**
- `help` lists only the built-in commands. `sc` and `net` are not in it.
- `help sc` prints `ERROR: Unrecognized command`, and then shows sc's own usage anyway. That usage has the line `stop------------Sends a STOP request to a service.`
- `sc stop /?` does not show help at all. It treats `/?` as a service name: `[SC] OpenService FAILED 123`.
- `net help stop` explains dependent services: "Also, some services are dependent on others. Stopping one service can stop others."

**What I could not find:** a "force" option. Neither `sc` nor `net stop` documents one, so CMD has no equivalent of `Stop-Service -Force` in its help. The service was not stopped; `sc query Spooler` shows `RUNNING`.

### CMD 2 — Q2, every subfolder

**Command:** `dir /s` (ran `dir /s /b C:\Windows\Web`)

**Help I read:** `help` → `help dir`: "/S  Displays files in specified directory and all subdirectories."

**What I could not find:** a depth limit like `-Depth`. `dir` either recurses fully or not at all.

### CMD 3 — Q3, hidden files

**Command:** `dir /a:h` (ran `dir /a:h /b %USERPROFILE%`)

**Help I read:** `help dir`: "/A  Displays files with specified attributes", then `H  Hidden files` in the attribute table. Also `attrib /?`, which shows and changes the `H` attribute but does not list folders.

**What I could not find:** a separate "show hidden together with normal files" switch like `-Force`, described in its own words. Two odd results: `dir /?` redirected to a file wrote nothing while `help dir` worked, and Cyrillic folder names came out as `???` in the file.

## Which help system was harder, and why

CMD's help was harder. It is not one system: `help` covers only the built-in commands, while `sc` and `net` each have their own help with different rules. `help sc` answers "Unrecognized command" and then prints the usage anyway, `sc stop /?` treats `/?` as a service name and fails with error 123, and the same help for `dir` worked through `help dir` but wrote nothing when `dir /?` was redirected. PowerShell finds a command by its parts even when you don't know the name: `Get-Command -Verb Stop` found `Stop-Service` straight away. Every parameter page has the same shape, with lines like `Accept wildcard characters?  true` that answer Q5 word for word. CMD has no way to ask what a command returns: it is only text. PowerShell's `Get-Member` showed the memory properties for Q9 and the object type for Q10. Q10 also showed that PowerShell's own display can mislead: the `TypeName` line in `Get-Member` was not the real .NET type. The clearest example is Q1: PowerShell's help states directly that `-Force` stops a service that has dependents, while CMD's help only warns that stopping one service "can stop others" and offers no switch at all.

## What did not work the first time

- **The CMD loop skipped every help command with `/?`.** `for %%C in ("sc /?" …)` treats `?` as a wildcard, so `sc /?`, `sc stop /?` and `attrib /?` were silently skipped. They were run again one by one.
- **`Select-String` on `Get-Help` output printed whole topics** (Q11, Q13), because the help is one object, not lines. `Out-String -Stream` first fixes it.
- **`Test-NetConnection` and its help do not load in PowerShell 7 on this VM.** They need Windows PowerShell 5.1, and build 10240 has 5.0. `Test-Connection -TcpPort` was used instead.
- **`Get-Command -Noun Item -CommandType Cmdlet` is not allowed**, because the two parameters belong to different parameter sets.
- **`Get-ExecutionPolicy` returned `Bypass`**, which came from the way the script was started, not from the machine.
- **The VM clock was wrong.** The outputs show 18 December, while the work was done on 21 December.
- **The first transcript, from 7 December,** ([evidence/help-session-2026-12-07.txt](evidence/help-session-2026-12-07.txt)) only has its header. No questions were answered in it.

## Evidence

- [evidence/help-session.txt](evidence/help-session.txt): PowerShell 7 transcript with every command and its output, for all fifteen questions and the second pass.
- [evidence/cmd-equivalents.txt](evidence/cmd-equivalents.txt): CMD help (`help`, `help sc`, `net help stop`, `help dir`, `sc stop /?`, `net stop /?`, `attrib /?`) and the three commands that were run.
- [evidence/help-session-2026-12-07.txt](evidence/help-session-2026-12-07.txt): the first transcript, header only.
- [scripts/](scripts/): the scripts that ran the commands above.
