@echo off
cd /d "%USERPROFILE%\lab09-powershell-help"
set F=evidence\cmd-equivalents.txt
echo.>> %F%
echo ===== sc stop /? (the loop above skipped every command with /? in it) ===== >> %F%
sc stop /? >> %F% 2>&1
echo.>> %F%
echo ===== net stop /? ===== >> %F%
net stop /? >> %F% 2>&1
echo.>> %F%
echo ===== dir /? ===== >> %F%
dir /? >> %F% 2>&1
echo.>> %F%
echo ===== attrib /? ===== >> %F%
attrib /? >> %F% 2>&1
echo MORE-DONE
