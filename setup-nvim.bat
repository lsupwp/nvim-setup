@echo off
setlocal enabledelayedexpansion
REM ============================================================
REM setup-nvim.bat - bootstrap this Neovim config on Windows.
REM
REM Run from the cloned repo folder (cmd or double-click):
REM   setup-nvim.bat
REM
REM It will:
REM   1. Install Neovim, Git and Node.js via winget (if missing).
REM   2. Back up an existing config to %LOCALAPPDATA%\nvim.bak.<timestamp>.
REM   3. Copy the config into %LOCALAPPDATA%\nvim.
REM   4. Install pynvim + the `neovim` npm package.
REM   5. Run headless Neovim to install plugins + language servers.
REM
REM Options:
REM   setup-nvim.bat --skip-deps       skip winget installs
REM   setup-nvim.bat --skip-install    only copy the config
REM ============================================================

set "REPO_DIR=%~dp0"

set "SKIP_DEPS=0"
set "SKIP_INSTALL=0"

:parse_args
if "%~1"=="" goto args_done
if /i "%~1"=="--skip-deps" set "SKIP_DEPS=1"
if /i "%~1"=="--skip-install" set "SKIP_INSTALL=1"
if not "%~1"=="--skip-deps" if not "%~1"=="--skip-install" (
    echo Unknown option: %~1
    exit /b 1
)
shift
goto parse_args
:args_done

REM Native Windows: nvim reads config from %LOCALAPPDATA%\nvim
if defined LOCALAPPDATA (
    set "NVIM_DIR=%LOCALAPPDATA%\nvim"
) else (
    set "NVIM_DIR=%USERPROFILE%\.config\nvim"
)

for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd-HHmmss"') do set "TS=%%i"

echo.
echo == Config repo : %REPO_DIR%
echo == Target dir  : %NVIM_DIR%
echo.

REM ------------------------------------------------------------
REM 1. System dependencies via winget
REM ------------------------------------------------------------
:install_deps
if "%SKIP_DEPS%"=="1" goto install_deps_done
where winget >nul 2>nul
if errorlevel 1 (
    echo !! winget not found - install Neovim, Git and Node.js manually,
    echo    then re-run with --skip-deps
    goto install_deps_done
)
echo == Installing Neovim, Git and Node.js via winget
winget install -e --id Neovim.Neovim --accept-package-agreements --accept-source-agreements
winget install -e --id Git.Git --accept-package-agreements --accept-source-agreements
winget install -e --id OpenJS.NodeJS.LTS --accept-package-agreements --accept-source-agreements
:install_deps_done

REM ------------------------------------------------------------
REM 2. Back up existing config and copy the new one
REM ------------------------------------------------------------
:copy_config
if /i "%REPO_DIR%"=="%NVIM_DIR%\" (
    echo == Config already in place, nothing to copy
    goto copy_config_done
)
if exist "%NVIM_DIR%" (
    echo == Backing up existing config to %NVIM_DIR%.bak.%TS%
    ren "%NVIM_DIR%" "nvim.bak.%TS%"
)
echo == Copying config to %NVIM_DIR%
mkdir "%NVIM_DIR%" 2>nul
robocopy "%REPO_DIR%" "%NVIM_DIR%" /E /NFL /NDL /NJH /NJS /NP
if errorlevel 8 (
    echo !! Copy failed
    exit /b 1
)
:copy_config_done

if "%SKIP_INSTALL%"=="1" goto done

REM ------------------------------------------------------------
REM 3. LSP providers
REM ------------------------------------------------------------
where python >nul 2>nul
if not errorlevel 1 (
    echo == Installing pynvim (Python provider)
    python -m pip install --user pynvim
    if errorlevel 1 echo !! pynvim install failed (can ignore unless you use Python plugins)
)
where npm >nul 2>nul
if not errorlevel 1 (
    echo == Installing 'neovim' npm package (Node provider)
    npm install -g neovim
    if errorlevel 1 echo !! npm install failed (can ignore unless you use Node plugins)
)

REM ------------------------------------------------------------
REM 4. Install plugins + language servers via headless Neovim
REM ------------------------------------------------------------
where nvim >nul 2>nul
if errorlevel 1 (
    echo !! nvim not found - install it first, then run: nvim --headless "+qa"
    exit /b 1
)
echo == Installing plugins with lazy.nvim (first run downloads them)
nvim --headless "+qa"
echo == Installing language servers via Mason
nvim --headless "+MasonInstall html-lsp css-lsp typescript-language-server pyright intelephense dockerfile-language-server" +qa

:done
echo.
echo == Setup complete. Run 'nvim' to start.
endlocal
exit /b 0
