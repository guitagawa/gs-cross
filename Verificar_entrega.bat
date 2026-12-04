@echo off
setlocal
cd /d "%~dp0"
if exist "D:\flutter_windows_3.50.0-stable\flutter\bin\flutter.bat" set "PATH=D:\flutter_windows_3.50.0-stable\flutter\bin;%PATH%"
if exist D:\Temp set "TEMP=D:\Temp"
if exist D:\Temp set "TMP=D:\Temp"
if exist D:\PubCache set "PUB_CACHE=D:\PubCache"
call flutter pub get || goto falha
call flutter test || goto falha
call flutter test --update-goldens tool/galeria_test.dart || goto falha
echo Testes concluidos. Imagens salvas em docs\telas.
pause
exit /b 0
:falha
echo Falha na verificacao. Confira a mensagem acima.
pause
exit /b 1
