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
REM   2. Install the JetBrains Mono Nerd Font (needed for the file-tree icons).
REM   3. Back up an existing config to %LOCALAPPDATA%\nvim.bak.<timestamp>.
REM   4. Copy the config into %LOCALAPPDATA%\nvim.
REM   5. Install pynvim + the `neovim` npm package.
REM   6. Run headless Neovim to install plugins + language servers.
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

REM ------------------------------------------------------------
REM 1b. JetBrains Mono Nerd Font (needed for the file-tree icons)
REM     Installed per-user (no admin rights needed): fonts go into
REM     %LOCALAPPDATA%\Microsoft\Windows\Fonts and are registered in HKCU.
REM ------------------------------------------------------------
where curl >nul 2>nul
if errorlevel 1 (
    echo !! curl not found - skipping font install
    goto install_deps_done
)
where tar >nul 2>nul
if errorlevel 1 (
    echo !! tar not found - skipping font install
    goto install_deps_done
)
reg query "HKCU\Software\Microsoft\Windows NT\CurrentVersion\Fonts" | findstr /i "JetBrainsMono" >nul 2>nul
if not errorlevel 1 (
    echo == JetBrains Mono Nerd Font already installed, skipping
    goto install_deps_done
)
echo == Downloading JetBrains Mono Nerd Font
curl -L -o "%TEMP%\JetBrainsMono.tar.xz" https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz
if exist "%TEMP%\JetBrainsMono" rmdir /S /Q "%TEMP%\JetBrainsMono"
mkdir "%TEMP%\JetBrainsMono"
tar -xf "%TEMP%\JetBrainsMono.tar.xz" -C "%TEMP%\JetBrainsMono"
echo == Installing font for the current user
powershell -NoProfile -ExecutionPolicy Bypass -Command "$fontDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'; New-Item -ItemType Directory -Force -Path $fontDir | Out-Null; New-Item -Path 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts' -Force | Out-Null; Get-ChildItem (Join-Path $env:TEMP 'JetBrainsMono') -Filter '*.ttf' | ForEach-Object { $dest = Join-Path $fontDir $_.Name; Copy-Item $_.FullName -Destination $dest -Force; New-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts' -Name $_.BaseName -PropertyType String -Value $dest -Force | Out-Null }"
del "%TEMP%\JetBrainsMono.tar.xz"
rmdir /S /Q "%TEMP%\JetBrainsMono"
echo == Font installed - restart your terminal so Neovim picks it up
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
