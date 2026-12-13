# Lab 8 — Bandit 0–12, and your first bash script

Name: Baimagambet Alikhan

Every level starts with the same connection: `ssh -p 2220 banditN@bandit.labs.overthewire.org`.
The password for the next level is in the place each command below points to. **Passwords are not published here.**

## Levels 0–12

| Level | Command that got the password | Reasoning |
|------:|-------------------------------|-----------|
| 0 → 1 | `cat readme` | The home folder contains only one readable file, `readme`, and it states the password directly. |
| 1 → 2 | `cat ./-` | A bare `-` is read by `cat` as "standard input", so the file has to be given with a path (`./-`) to be treated as a filename. |
| 2 → 3 | `cat -- "--spaces in this filename--"` | The name has spaces (needs quotes) and starts with `--` (looks like an option), so `--` ends option parsing before the name. |
| 3 → 4 | `ls -la inhere` then `cat inhere/...Hiding-From-You` | Names starting with a dot are hidden from plain `ls`; `-a` shows them. |
| 4 → 5 | `file inhere/./-*` then `cat inhere/-file07` | `file` reports the content type of each file; only `-file07` is "ASCII text", the rest are binary data. |
| 5 → 6 | `find inhere -type f -size 1033c ! -executable` | The level gives three properties (readable, 1033 bytes, not executable) and `find` can filter on exactly those; `c` means bytes. Only `inhere/maybehere07/.file2` matches. |
| 6 → 7 | `find / -type f -user bandit7 -group bandit6 -size 33c 2>/dev/null` | The file can be anywhere on the server, so search from `/` by owner, group and size; `2>/dev/null` hides the "Permission denied" noise. Result: `/var/lib/dpkg/info/bandit7.password`. |
| 7 → 8 | `grep -w millionth data.txt` | The password is on the line next to the word "millionth", and `grep` prints only that line out of thousands. |
| 8 → 9 | `sort data.txt \| uniq -u` | `uniq` only compares neighbouring lines, so the file has to be sorted first; `-u` keeps the single line that occurs once. |
| 9 → 10 | `strings data.txt \| grep "=="` | The file is mostly binary; `strings` extracts the readable parts, and the password follows a run of `=` characters. |
| 10 → 11 | `base64 -d data.txt` | The content is only `A–Z a–z 0–9 + / =`, which is Base64, so decoding it gives readable text. |
| 11 → 12 | `tr 'A-Za-z' 'N-ZA-Mn-za-m' < data.txt` | Every letter is rotated by 13 positions (ROT13); `tr` maps each letter back by 13. |
| 12 → 13 | `d=$(mktemp -d); cd "$d"; xxd -r ~/data.txt f`, then repeat `file f` and decompress by type | `data.txt` is a hexdump of a file compressed many times. `xxd -r` restores the binary, and `file` tells which tool to use at each layer. Here there were 8 layers before the ASCII text: gzip → bzip2 → gzip → tar → tar → bzip2 → tar → gzip. The work is done in a `mktemp -d` folder because the home folder is not writable. |

## Commands I kept retyping

1. `ssh -p 2220 banditN@bandit.labs.overthewire.org`: once per level, with only the number changing.
2. `cat` / `ls -la`: to look at the home folder and read the result.
3. `file`: to work out what a file actually is (levels 4, 9, 12).

The connection command is the one worth scripting because only the level number changes, so it is the script's argument.

## The script — `scripts/bandit.sh`

```bash
./scripts/bandit.sh 5                     # interactive shell as bandit5
./scripts/bandit.sh 12 'file data.txt'    # run one command as bandit12
```

- It takes the level number as its first argument. Any further arguments are passed to `ssh` as a remote command.
- With no argument it prints an error and usage and exits with code 1.
- With an argument that is not a whole number (`five`, `-3`, `5a`) it exits with code 2.
- `05` is normalised to `5` (`$((10#$level))`).
- It does not store passwords: `ssh` asks for the password itself.
- `set -euo pipefail` stops the script on the first error, on an unset variable or on a failed pipe.

Made executable with `chmod +x scripts/bandit.sh` and run against two levels, 5 and 12.

## Evidence

| File | What it shows |
|------|---------------|
| `evidence/script-run-level-5.txt` | the script connecting as `bandit5` and finding the level 5 file |
| `evidence/script-run-level-12.txt` | the second level: `bandit12`, the hexdump in `data.txt` |
| `evidence/script-run-no-argument.txt` | the refusals: no argument, `five`, `-3`, `5a` |
| `evidence/shellcheck-clean.txt` | `shellcheck scripts/bandit.sh` with ShellCheck 0.11.0, no findings, exit 0 |

## What did not work the first time

- Level 5: `cat` on `.file2` shows the password followed by about 1000 spaces (the file is exactly 1033 bytes), so the spaces have to be ignored.
- Level 6: without `2>/dev/null` the real result is buried in hundreds of "Permission denied" lines.
- Level 12: `xxd -r` in the home folder fails because the home folder is not writable, so the work has to happen in a `mktemp -d` folder. `gunzip` also refuses a file without the `.gz` extension, so each layer was renamed before decompressing.
- Script: the first run against a level waited at "Are you sure you want to continue connecting (yes/no)?" until the server's host key was saved to `~/.ssh/known_hosts`.
