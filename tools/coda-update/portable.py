"""Build release launchers. Python is only needed when preparing a distribution."""

from hashlib import sha256

# Keep this check before pushd or starting the engine. Even if updates have
# been disabled, recover a pending transaction before starting the game.
GUARD = r"""
if exist "%~dp0.coda-updates\pending.zip" goto checkPreview
if exist "%~dp0.coda-updates\lock" goto checkPreview
if not exist "%~dp0.coda-updates\enabled" goto launchPreview
:checkPreview
if not exist "%~dp0CodaUpdate.exe" goto stopPreview
"%~dp0CodaUpdate.exe" --startup
if errorlevel 2 goto stopPreview
if exist "%~dp0.coda-updates\pending.zip" goto stopPreview
goto launchPreview
:stopPreview
echo Close other launches and run CodaUpdate.exe --startup before playing.
exit /b 2
:launchPreview
"""

ENGINE = r"""@echo off
setlocal
if "%~1"=="" goto usage
if not exist "%~f1\scripts\stratagus.lua" goto usage
set "game=%~f1"
pushd "%game%" || exit /b 1
"%~dp0stratagus.exe" -d "%game%" -u "%~dp0profile"
set "result=%errorlevel%"
popd
exit /b %result%
:usage
echo Drag a compatible game data folder onto this launcher.
echo It should contain scripts\stratagus.lua.
pause
exit /b 1
"""


def launcher(contents):
    text = contents.decode("ascii").replace("\r\n", "\n")
    if text.count("pushd ") != 1 or "checkPreview" in text:
        raise ValueError("Expected one original launch command")
    return text.replace("pushd ", GUARD.strip() + "\npushd ").replace("\n", "\r\n").encode("ascii")


def prepare(files, repo, number, helper):
    """Add the v1 portable controls to a file-to-bytes map before zipping."""
    if repo == "stratagus":
        files["Play Stratagus.cmd"] = ENGINE.encode("ascii")
    elif repo != "wargus":
        raise ValueError(repo)
    for name in list(files):
        if name.startswith("Play ") and name.endswith(".cmd"):
            files[name] = launcher(files[name])
    files["CodaUpdate.exe"] = helper
    files["Manage Updates.cmd"] = b'@echo off\r\n"%~dp0CodaUpdate.exe"\r\nexit /b %errorlevel%\r\n'
    files["RELEASE.txt"] = f"CodaPreview/1 {repo} {number}\n".encode("ascii")
    if "MANIFEST.sha256" in files:
        raise ValueError("Generate the manifest only once")
    files["MANIFEST.sha256"] = "".join(
        f"{sha256(data).hexdigest()}  {name}\n" for name, data in sorted(files.items())
    ).encode("utf-8")
