# Lab 7 — CLI dojo
Pair: <Baimagambet Alikhan> · Started: 11:31 · Finished: 11:35

Machine: Windows 10 Pro (DESKTOP-R8K54MI), Command Prompt (`cmd.exe`), working folder `C:\dojo`.

| # | Challenge | Command | Time |
|---|-----------|---------|------|
| 1 | Print the current folder | `cd` | 11:31 |
| 2 | Create `C:\dojo\a\b\c` in one command | `mkdir C:\dojo\a\b\c` | 11:32 |
| 3 | Today's date into `info.txt` | `date /t > C:\dojo\info.txt` | 11:32 |
| 4 | Append computer name, print file | `hostname >> C:\dojo\info.txt` then `type C:\dojo\info.txt` | 11:32 |
| 5 | Home folder and computer name from variables | `echo %USERPROFILE% %COMPUTERNAME%` | 11:32 |
| 6 | `.exe` in System32 starting with "net" | `dir /b C:\Windows\System32\net*.exe` | 11:32 |
| 7 | Count `.dll` in System32 (result: 3499) | `dir /b C:\Windows\System32\*.dll \| find /c /v ""` | 11:32 |
| 8 | Only IPv4 and default gateway lines | `ipconfig \| findstr "IPv4 Gateway"` | 11:32 |
| 9 | MAC address | `getmac` | 11:32 |
| 10 | Ping the gateway twice | `ping -n 2 192.168.0.1` | 11:32 |
| 11 | IP of ubuntu.com and which DNS answered | `nslookup ubuntu.com` (server 192.168.0.1) | 11:32 |
| 12 | Route to 8.8.8.8 without name lookups | `tracert -d 8.8.8.8` (12 hops) | 11:32 |
| 13 | PID listening on port 135 (PID 1184) | `netstat -ano \| findstr :135` | 11:32 |
| 14 | PID to program name (svchost.exe) | `tasklist /fi "PID eq 1184"` | 11:32 |
| 15 | Start Notepad, end it from CLI | `start notepad` then `taskkill /im notepad.exe` | 11:32 |
| 16 | Every svchost.exe with its services | `tasklist /svc /fi "imagename eq svchost.exe"` | 11:32 |
| 17 | Files in `C:\Windows\Logs` changed in last 7 days | `forfiles /p C:\Windows\Logs /s /d +11/17/2026 /c "cmd /c echo @fdate @ftime @path"` | 11:32 |
| 18 | Last boot time, one line | `systeminfo \| findstr /c:"System Boot Time"` → `11/3/2026, 8:11:12 PM` | 11:32 |
| 19 | Mirror `C:\dojo` → `C:\dojo-copy`, skip `*.txt`, log | `robocopy C:\dojo C:\dojo-copy /mir /xf *.txt /log:%USERPROFILE%\dojo-robocopy.log` | 11:32 |
| 20 | Check protected system files, no repair (Administrator) | `sfc /verifyonly` | 11:35 |

Solved: 20 of 20.

**Challenge 20 result:** "Windows Resource Protection did not find any integrity violations." — `/verifyonly` scanned every protected system file and compared it with the stored reference copy without repairing anything. No file was missing, changed or corrupted, so there is nothing to fix (`sfc /scannow` is not needed).

## Read the help
- 17: `forfiles /?` — the switch is `/d`. `/d -7` selects files modified **7 or more days ago** (the opposite of what is needed); `/d +MM/DD/YYYY` selects files modified **on or after** that date, so `/d +11/17/2026` gives the last 7 days. `/s` recurses into subfolders, `/c` runs a command for each file (`@fdate`, `@ftime`, `@path`).
- 19: `robocopy /?` — `/mir` (mirror a tree = `/e` + `/purge`), `/xf *.txt` (exclude files matching the pattern), `/log:file` (write status to a log file, overwrite).

## Five hardest
`evidence/output-for-five-hardest.txt` — output of challenges 7, 13 + 14, 17, 19 (each with a `===` header, made with `>>`).

## What did not work the first time
- 10: the first gateway in `ipconfig` was `26.0.0.1` (a VPN adapter) — `ping -n 2 26.0.0.1` timed out. The real LAN gateway is `192.168.0.1`, which replied 2/2.
- 15: `timeout /t 2` as a pause failed with "Input redirection is not supported"; Notepad was ended with `taskkill /im notepad.exe` (SUCCESS, PID 3080).
- 17: `forfiles ... /d -7` listed old folders (2019, August, October) — `-` means "older than". Fixed after reading `forfiles /?`: `/d +11/17/2026`. Some folders (HomeGroup, MeasuredBoot, SystemRestore, Telephony) give "Access is denied" from a normal window.
- 19: `/log:C:\dojo-robocopy.log` → `ERROR 5 Access is denied` (writing to the root of C: needs Administrator). Log moved to `%USERPROFILE%`.
- 20: `sfc /verifyonly` → "You must be an administrator running a console session". Re-run in the Run as administrator window — worked.


