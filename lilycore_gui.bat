@echo off
rem Lanceur double-clic / glisser-deposer de l'interface Lilycore.
rem Usage : double-cliquer, ou glisser des fichiers .ly / dossiers sur ce .bat.
setlocal
set "ICIL=%~dp0"

where pythonw >nul 2>nul
if not errorlevel 1 (
    start "" pythonw "%ICIL%interface_paroles.py" %*
    goto :fin
)

where python >nul 2>nul
if not errorlevel 1 (
    start "" python "%ICIL%interface_paroles.py" %*
    goto :fin
)

echo Python (pythonw/python) est introuvable dans le PATH.
echo Installez Python 3.13 ou ajoutez-le au PATH.
pause

:fin
endlocal
