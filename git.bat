@echo off
title Git Push Step-by-Step Manager & Command Center
color 0A

:: Save script file name to exclude later
set "SCRIPT_NAME=%~nx0"
cd /d "%~dp0"

:: ==========================================
:: 1. AUTO-FETCH SYSTEM & HARDWARE METADATA
:: ==========================================
cls
echo ================================================================
echo                   GIT AUTOMATION WIZARD & TOOLKIT                
echo ================================================================
echo.

set "SYS_USER=%USERNAME%"
set "SYS_DEVICE=%COMPUTERNAME%"
set "SYS_DATE=%date%"
set "SYS_TIME=%time:~0,8%"

:: Auto-detect MAC Address
set "SYS_MAC=N/A"
for /f "usebackq delims=" %%A in (`powershell -NoProfile -Command "(Get-NetAdapter | Where-Object { $_.Status -eq 'Up' } | Select-Object -First 1).MacAddress" 2^>nul`) do (
    set "SYS_MAC=%%A"
)
if "%SYS_MAC%"=="" set "SYS_MAC=N/A"

echo Working Directory : %cd%
echo Detected User     : %SYS_USER%
echo Machine / Device  : %SYS_DEVICE%
echo MAC Address       : %SYS_MAC%
echo Timestamp         : %SYS_DATE% %SYS_TIME%
echo.

:: ==========================================
:: 2. REPOSITORY & BRANCH PROMPTS
:: ==========================================
:GET_REMOTE
echo ----------------------------------------------------------------
echo [STAGE 1/3] Remote Git URL
echo Examples:
echo   https://github.com/your-username/your-repository.git
echo   https://git.company.com/team/project-name.git
echo.
set "TARGET_URL="
set /p "TARGET_URL=Enter repository URL: "

if "%TARGET_URL%"=="" (
    echo.
    echo [ERROR] Repository URL cannot be empty. Please enter a valid link.
    echo.
    goto GET_REMOTE
)

echo Remote URL set to: %TARGET_URL%
echo.

:GET_BRANCH
echo ----------------------------------------------------------------
echo [STAGE 2/3] Branch Selection
set /p "TARGET_BRANCH=Enter branch name (Press ENTER for 'master'): "
if "%TARGET_BRANCH%"=="" set "TARGET_BRANCH=master"
echo Branch set to: %TARGET_BRANCH%
echo.

:GET_MSG
echo ----------------------------------------------------------------
echo [STAGE 3/3] Commit Message
set /p "CUSTOM_MSG=Enter commit message (Press ENTER for 'Code Update'): "
if "%CUSTOM_MSG%"=="" set "CUSTOM_MSG=Code Update"

set "FINAL_MSG=%CUSTOM_MSG% - %SYS_DATE% %SYS_TIME% - User: %SYS_USER% - Host: %SYS_DEVICE% - MAC: %SYS_MAC%"

echo.
echo Final Commit Tag:
echo "%FINAL_MSG%"
echo.

echo ================================================================
echo Setup complete. Options at each step: [Y]es / [N]o / [C]ustom CMD
echo ================================================================
pause

:: ==========================================
:: STEP 1: GIT INIT
:: ==========================================
:STEP_INIT
cls
echo [STEP 1] Git Initialization
echo Forward Command : git init
echo Undo / Reverse  : rmdir /s /q .git
echo.
set "RUN_INIT="
set /p "RUN_INIT=Initialize Git in current directory? (Y/N/C): "
if /i "%RUN_INIT%"=="C" (
    call :RUN_CUSTOM_CMD
    goto STEP_INIT
)
if /i "%RUN_INIT%"=="Y" (
    git init
) else (
    echo [SKIPPED] git init
)
echo.

:: ==========================================
:: STEP 2: GIT REMOTE CONFIGURATION
:: ==========================================
:STEP_REMOTE
echo ----------------------------------------------------------------
echo [STEP 2] Configure Remote URL
echo Forward Command : git remote add origin %TARGET_URL%
echo Undo / Reverse  : git remote remove origin
echo.
set "RUN_REMOTE="
set /p "RUN_REMOTE=Set remote origin to target URL? (Y/N/C): "
if /i "%RUN_REMOTE%"=="C" (
    call :RUN_CUSTOM_CMD
    goto STEP_REMOTE
)
if /i "%RUN_REMOTE%"=="Y" (
    git remote remove origin >nul 2>&1
    git remote add origin %TARGET_URL%
    echo Remote configured successfully.
) else (
    echo [SKIPPED] remote setup
)
echo.

:: ==========================================
:: STEP 3: GIT ADD & FILE LIST DISPLAY
:: ==========================================
:STEP_ADD
echo ----------------------------------------------------------------
echo [STEP 3] Stage All Files (Auto-excluding script)
echo Forward Command : git add .
echo Undo / Reverse  : git restore --staged .  (or git reset)
echo.
set "RUN_ADD="
set /p "RUN_ADD=Stage all modified/new files? (Y/N/C): "
if /i "%RUN_ADD%"=="C" (
    call :RUN_CUSTOM_CMD
    goto STEP_ADD
)
if /i not "%RUN_ADD%"=="Y" (
    echo [SKIPPED] git add
    goto STEP_COMMIT
)

:: Append to gitignore safely
if not exist ".gitignore" (
    echo %SCRIPT_NAME%> .gitignore
) else (
    findstr /i "%SCRIPT_NAME%" .gitignore >nul 2>&1 || echo %SCRIPT_NAME%>> .gitignore
)

git add .
echo.
echo ================================================================
echo STAGED FILES READY FOR COMMIT:
echo ================================================================
git status --short
echo ================================================================
echo.

:: ==========================================
:: STEP 4: GIT COMMIT
:: ==========================================
:STEP_COMMIT
echo ----------------------------------------------------------------
echo [STEP 4] Commit Changes
echo Forward Command : git commit -m "%FINAL_MSG%"
echo Undo / Reverse  : git reset --soft HEAD~1
echo.
set "RUN_COMMIT="
set /p "RUN_COMMIT=Commit staged files? (Y/N/C): "
if /i "%RUN_COMMIT%"=="C" (
    call :RUN_CUSTOM_CMD
    goto STEP_COMMIT
)
if /i "%RUN_COMMIT%"=="Y" (
    git commit -m "%FINAL_MSG%"
) else (
    echo [SKIPPED] git commit
)
echo.

:: ==========================================
:: STEP 5: SET BRANCH NAME
:: ==========================================
:STEP_BRANCH
echo ----------------------------------------------------------------
echo [STEP 5] Set Branch Name
echo Forward Command : git branch -M %TARGET_BRANCH%
echo Undo / Reverse  : git branch -m %TARGET_BRANCH% old-name
echo.
set "RUN_BRANCH="
set /p "RUN_BRANCH=Rename/set active branch to '%TARGET_BRANCH%'? (Y/N/C): "
if /i "%RUN_BRANCH%"=="C" (
    call :RUN_CUSTOM_CMD
    goto STEP_BRANCH
)
if /i "%RUN_BRANCH%"=="Y" (
    git branch -M %TARGET_BRANCH%
) else (
    echo [SKIPPED] branch configuration
)
echo.

:: ==========================================
:: STEP 6: GIT PUSH
:: ==========================================
:STEP_PUSH
echo ----------------------------------------------------------------
echo [STEP 6] Push to Remote Server
echo Forward Command : git push -u origin %TARGET_BRANCH%
echo Undo / Reverse  : git push origin --delete %TARGET_BRANCH%
echo.
set "RUN_PUSH="
set /p "RUN_PUSH=Execute git push to origin/%TARGET_BRANCH%? (Y/N/C): "
if /i "%RUN_PUSH%"=="C" (
    call :RUN_CUSTOM_CMD
    goto STEP_PUSH
)
if /i "%RUN_PUSH%"=="Y" (
    echo.
    echo [*] Pushing changes... (Enter credentials if prompted)
    echo.
    git push -u origin %TARGET_BRANCH%
    
    echo.
    if errorlevel 1 (
        echo ================================================================
        echo                       PUSH FAILED                               
        echo If rejected: Use option 'C' to pull remote changes or force push.
        echo ================================================================
    ) else (
        echo ================================================================
        echo                     PUSH SUCCESSFUL                             
        echo ================================================================
    )
) else (
    echo [SKIPPED] git push
)

echo.
pause
exit /b

:: ==========================================
:: HELPER: CUSTOM COMMAND CONSOLE & CHEAT SHEET
:: ==========================================
:RUN_CUSTOM_CMD
cls
echo ==============================================================================
echo                          CUSTOM COMMAND CONSOLE                               
echo ==============================================================================
echo  USEFUL GIT COMMAND REFERENCE:
echo.
echo  [DOWNLOAD / COPY FROM SERVER TO LOCAL]
echo    git pull origin %TARGET_BRANCH%               : Pull and merge remote changes
echo    git pull origin %TARGET_BRANCH% --allow-unrelated-histories : Merge unrelated repos
echo    git checkout origin/%TARGET_BRANCH% -- ^<file^> : Copy a single file from server
echo.
echo  [OVERWRITE / FORCE ACTIONS]
echo    git push -u origin %TARGET_BRANCH% --force    : Force push (overwrites remote)
echo    git fetch origin ^&^& git reset --hard origin/%TARGET_BRANCH% : Force overwrite local
echo.
echo  [BRANCH MANAGEMENT]
echo    git branch -a                             : List all local and remote branches
echo    git checkout -b new-branch-name           : Create and switch to a new branch
echo    git checkout branch-name                  : Switch to an existing branch
echo.
echo  [TEMPORARY WORK / STASH]
echo    git stash                                 : Save local modifications without committing
echo    git stash pop                             : Restore previously stashed modifications
echo    git stash list                            : List all stashed changes
echo.
echo  [CLEANUP ^& INSPECTION]
echo    git status                                : Check current file states
echo    git remote -v                             : Show configured remote repository URLs
echo    git log --oneline -n 5                    : View last 5 commits
echo    git diff                                  : View unstaged modifications
echo    git clean -fd                             : Remove all untracked files and folders
echo.
echo  [UNDO ACTIONS]
echo    git restore --staged .                    : Unstage all staged files
echo    git restore ^<file^>                        : Discard local modifications to a file
echo    git reset --soft HEAD~1                   : Undo last commit (keeps your work)
echo.
echo  Type any command below, or type 'exit' / press ENTER to resume wizard.
echo ==============================================================================
echo.

:CMD_LOOP
set "USER_INPUT="
set /p "USER_INPUT=%cd%> "
if "%USER_INPUT%"=="" goto CMD_EXIT
if /i "%USER_INPUT%"=="exit" goto CMD_EXIT

echo.
cmd /c "%USER_INPUT%"
echo.
goto CMD_LOOP

:CMD_EXIT
echo.
echo [*] Returning to wizard step...
timeout /t 1 >nul
exit /b