@echo off
setlocal
cd /d "%~dp0"
where flutter >nul 2>&1
if errorlevel 1 (
  echo Flutter is not on PATH. Run this script from a Flutter-enabled terminal,
  echo or follow the manual alternative in README.md.
  pause
  exit /b 1
)
set "DEST=%~dp0..\bssms_ready"
if exist "%DEST%" (
  echo The bssms_ready folder already exists. Rename it before running this again.
  pause
  exit /b 1
)
echo Creating the Android and Windows runners using your installed Flutter SDK...
call flutter create --platforms=android,windows --org com.baseerah --project-name bssms --no-pub "%DEST%"
if errorlevel 1 goto failed
echo Copying the BSSMS source, assets and tests...
xcopy "%~dp0lib\*" "%DEST%\lib\" /E /I /Y >nul
if errorlevel 1 goto failed
xcopy "%~dp0assets\*" "%DEST%\assets\" /E /I /Y >nul
if errorlevel 1 goto failed
xcopy "%~dp0test\*" "%DEST%\test\" /E /I /Y >nul
if errorlevel 1 goto failed
for %%F in (pubspec.yaml analysis_options.yaml README.md FLUTTER_LICENSE.txt) do (
  copy /Y "%~dp0%%F" "%DEST%\%%F" >nul
  if errorlevel 1 goto failed
)
cd /d "%DEST%"
call flutter pub get
if errorlevel 1 goto failed
echo.
echo SUCCESS. Open this folder in Android Studio:
echo %DEST%
echo Select Windows or the Android emulator, then press Run.
pause
exit /b 0
:failed
echo.
echo Setup did not finish. See the error above and send it to ChatGPT if needed.
pause
exit /b 1
