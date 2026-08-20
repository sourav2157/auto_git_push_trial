@echo off
setlocal EnableDelayedExpansion
title Git Master Command Generator & Reference Guide
color 0B
cd /d "%~dp0"

:: ==========================================
:: 1. AUTO-DETECT SYSTEM PARAMETERS
:: ==========================================
cls
echo ==============================================================================
echo                      GIT MASTER COMMAND & REFERENCE GUIDE                     
echo ==============================================================================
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
echo Host Machine      : %SYS_DEVICE%
echo MAC Address       : %SYS_MAC%
echo Timestamp         : %SYS_DATE% %SYS_TIME%
echo.

:: ==========================================
:: 2. REPOSITORY & BRANCH PROMPTS
:: ==========================================
:GET_URL
echo ------------------------------------------------------------------------------
echo Acceptable Formats:
echo   - HTTPS    : https://github.com/sourav2157/auto_git_push_trial.git
echo   - CLI/User : sourav2157/auto_git_push_trial
echo.
set "RAW_INPUT="
set /p "RAW_INPUT=Enter Repository URL or GitHub Handle: "

if "%RAW_INPUT%"=="" (
    echo [ERROR] Repository URL cannot be empty.
    goto GET_URL
)

:: Auto-Sanitize CLI syntax if pasted
set "CLEAN_URL=%RAW_INPUT%"
set "CLEAN_URL=%CLEAN_URL:gh repo clone =%"
set "CLEAN_URL=%CLEAN_URL:git clone =%"

echo %CLEAN_URL% | findstr /i "http:// https:// git@" >nul
if !ERRORLEVEL! neq 0 (
    set "TARGET_URL=https://github.com/%CLEAN_URL%.git"
) else (
    set "TARGET_URL=%CLEAN_URL%"
)

echo.
set "TARGET_BRANCH="
set /p "TARGET_BRANCH=Enter Branch Name (Press ENTER for 'master'): "
if "%TARGET_BRANCH%"=="" set "TARGET_BRANCH=master"

echo.
set "CUSTOM_MSG="
set /p "CUSTOM_MSG=Enter Commit Note (Press ENTER for 'Code Update'): "
if "%CUSTOM_MSG%"=="" set "CUSTOM_MSG=Code Update"

set "FINAL_MSG=%CUSTOM_MSG% - %SYS_DATE% %SYS_TIME% - User: %SYS_USER% - Host: %SYS_DEVICE% - MAC: %SYS_MAC%"

:: ==========================================
:: 3. PRINT COMMAND GUIDE & USE CASES
:: ==========================================
cls
echo ==============================================================================
echo               PART 1: STANDARD WORKFLOW (INIT -> PULL -> PUSH)                
echo ==============================================================================
echo.
echo   cd "%cd%"
echo     - USE: Sets your terminal path directly into the working directory.
echo.
echo   git init
echo     - USE: Initializes an empty Git repository in your current directory.
echo.
echo   git remote set-url origin %TARGET_URL% 2^>nul ^|^| git remote add origin %TARGET_URL%
echo     - USE: Links folder to remote (safely handles if origin already exists).
echo.
echo   git pull origin %TARGET_BRANCH% --allow-unrelated-histories
echo     - USE: Downloads remote files first and merges them safely into your folder.
echo.
echo   git add .
echo     - USE: Stages all local additions, modifications, and deletions.
echo.
echo   git status -s
echo     - USE: Displays a compact summary of staged (green) and unstaged (red) files.
echo.
echo   git commit -m "%FINAL_MSG%"
echo     - USE: Saves snapshot with custom note and auto-captured hardware metadata.
echo.
echo   git branch -M %TARGET_BRANCH%
echo     - USE: Ensures the primary branch name is correctly set.
echo.
echo   git push -u origin %TARGET_BRANCH%
echo     - USE: Uploads local commits to the remote server and establishes tracking.
echo.
echo ------------------------------------------------------------------------------
echo [FULL UNIVERSAL ONE-LINER (PASTE AND PRESS ENTER IN GIT BASH / CMD / PS)]
echo cd "%cd%" ^&^& git init ^&^& (git remote set-url origin %TARGET_URL% 2^>nul ^|^| git remote add origin %TARGET_URL%) ^&^& git pull origin %TARGET_BRANCH% --allow-unrelated-histories ^&^& git add . ^&^& git commit -m "%FINAL_MSG%" ^&^& git branch -M %TARGET_BRANCH% ^&^& git push -u origin %TARGET_BRANCH%
echo.
echo ==============================================================================
echo               PART 2: SETUP & DOWNLOAD OPERATIONS                             
echo ==============================================================================
echo.
echo   git clone %TARGET_URL%
echo     - USE: Downloads an entire remote repository into a new local directory.
echo.
echo   git remote -v
echo     - USE: Lists all remote URLs currently configured for fetching and pushing.
echo.
echo   git remote set-url origin %TARGET_URL%
echo     - USE: Updates the target link when remote origin already exists.
echo.
echo   git fetch origin
echo     - USE: Downloads remote branch metadata without altering local files.
echo.
echo   git checkout origin/%TARGET_BRANCH% -- ^<file-path^>
echo     - USE: Downloads/overwrites a single file directly from the remote repository.
echo.
echo ==============================================================================
echo               PART 3: GRANULAR STAGING & INDEX CONTROL                        
echo ==============================================================================
echo.
echo   git add ^<file-path^>
echo     - USE: Stages only a specific file instead of everything.
echo   git add src/
echo     - USE: Stages only files within a targeted folder.
echo   git add -u
echo     - USE: Stages modifications and deletions only (ignores new untracked files).
echo   git add -p
echo     - USE: Opens interactive patch mode to review and stage changes chunk-by-chunk.
echo   git restore --staged .
echo     - USE: Unstages all files while leaving your local code changes intact.
echo   git restore --staged ^<file-path^>
echo     - USE: Removes a single file from the staging area.
echo   git rm --cached ^<file-path^>
echo     - USE: Stops tracking a file in Git without deleting it from your local disk.
echo.
echo ==============================================================================
echo               PART 4: BRANCHING & MERGING                                     
echo ==============================================================================
echo.
echo   git branch -a
echo     - USE: Lists all local and remote tracking branches.
echo   git checkout -b feature/new-branch
echo     - USE: Creates a new branch and immediately switches to it.
echo   git checkout %TARGET_BRANCH%
echo     - USE: Switches the active working tree to an existing branch.
echo   git merge feature/new-branch
echo     - USE: Merges changes from the target branch into your active branch.
echo   git branch -d feature/new-branch
echo     - USE: Safely deletes a merged local branch.
echo   git push origin --delete feature/new-branch
echo     - USE: Deletes a branch directly from the remote repository.
echo.
echo ==============================================================================
echo               PART 5: TEMPORARY WORKSPACE MANAGEMENT (STASH)                  
echo ==============================================================================
echo.
echo   git stash push -m "WIP before pull"
echo     - USE: Saves modified, uncommitted work to a temporary stack.
echo   git stash list
echo     - USE: Lists all stashed work states.
echo   git stash pop
echo     - USE: Reapplies the most recent stash and removes it from the stack.
echo   git stash drop
echo     - USE: Discards the most recent stash without applying it.
echo.
echo ==============================================================================
echo               PART 6: INSPECTION, HISTORY & DIFFS                             
echo ==============================================================================
echo.
echo   git log --oneline -n 10
echo     - USE: Displays the last 10 commits as single-line summaries with short hashes.
echo   git log --graph --oneline --decorate
echo     - USE: Visualizes the commit branch and merge history.
echo   git diff
echo     - USE: Shows unstaged line-by-line differences in your working directory.
echo   git diff --staged
echo     - USE: Compares staged changes against your last commit snapshot.
echo   git show HEAD
echo     - USE: Inspects detailed file modifications introduced by the latest commit.
echo.
echo ==============================================================================
echo               PART 7: EMERGENCY RECOVERY & OVERWRITE                          
echo ==============================================================================
echo.
echo   git push -u origin %TARGET_BRANCH% --force
echo     - USE: Overwrites the remote repository branch with your local history.
echo   git fetch origin ^^^&^^^& git reset --hard origin/%TARGET_BRANCH%
echo     - USE: Completely wipes local files and forces them to match the remote server.
echo   git reset --soft HEAD~1
echo     - USE: Undoes the last commit while keeping all changes staged in the index.
echo   git reset --hard HEAD~1
echo     - USE: Permanently deletes the last commit and discards all associated changes.
echo   git restore ^<file-path^>
echo     - USE: Discards uncommitted modifications in a specific local file.
echo   git clean -fd
echo     - USE: Permanently removes all untracked files and folders from your workspace.
echo.
echo ==============================================================================
pause