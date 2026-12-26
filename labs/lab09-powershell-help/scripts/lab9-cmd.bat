@echo off
cd /d "%USERPROFILE%\lab09-powershell-help"
set F=evidence\cmd-equivalents.txt
echo Lab 9 - three questions in CMD, help only > %F%
for %%C in ("help" "help sc" "sc /?" "sc stop /?" "net help stop" "help dir" "attrib /?") do (
  echo.>> %F%
  echo ===== %%~C ===== >> %F%
  %%~C >> %F% 2>&1
)
echo.>> %F%
echo ===== Q2 run: dir /s /b C:\Windows\Web ===== >> %F%
dir /s /b C:\Windows\Web >> %F% 2>&1
echo.>> %F%
echo ===== Q3 run: dir /a:h /b %USERPROFILE% ===== >> %F%
dir /a:h /b "%USERPROFILE%" >> %F% 2>&1
echo.>> %F%
echo ===== Q1 run: sc query Spooler (not stopped) ===== >> %F%
sc query Spooler >> %F% 2>&1
echo CMD-DONE
