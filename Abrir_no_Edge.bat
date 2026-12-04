@echo off
setlocal
cd /d "%~dp0"
if exist "D:\flutter_windows_3.50.0-stable\flutter\bin\flutter.bat" set "PATH=D:\flutter_windows_3.50.0-stable\flutter\bin;%PATH%"
if exist D:\ (
  if not exist D:\Temp mkdir D:\Temp
  if not exist D:\PubCache mkdir D:\PubCache
  if exist D:\Temp set "TEMP=D:\Temp"
  if exist D:\Temp set "TMP=D:\Temp"
  if exist D:\PubCache set "PUB_CACHE=D:\PubCache"
)
call flutter pub get
if errorlevel 1 goto falha
call flutter run -d edge --web-port=7357
if not errorlevel 1 exit /b 0
:falha
pause
exit /b 1
