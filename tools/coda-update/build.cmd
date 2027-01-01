@echo off
setlocal
if "%~1"=="" (
  echo Usage: build.cmd OUTPUT_DIRECTORY
  exit /b 1
)
set "out=%~f1"
set "csc=%SystemRoot%\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if not exist "%csc%" exit /b 1
if not exist "%out%\" mkdir "%out%" || exit /b 1
set "flags=/nologo /optimize+ /target:exe /platform:x64 /debug- /warnaserror+ /r:System.Security.dll /r:System.IO.Compression.dll /r:System.Web.Extensions.dll"
pushd "%~dp0" || exit /b 1
"%csc%" %flags% "/out:%out%\CodaUpdate.exe" /resource:ReleaseKey.xml,ReleaseKey.xml Updater.cs || exit /b 1
"%csc%" %flags% "/out:%out%\ReleaseSigner.exe" ReleaseSigner.cs || exit /b 1
"%csc%" %flags% "/out:%out%\UpdateTests.exe" /define:UPDATE_TESTS /main:UpdateTests Updater.cs UpdateTests.cs || exit /b 1
popd
"%out%\UpdateTests.exe"
exit /b %errorlevel%
