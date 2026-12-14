@echo off
cd /D %~dp0

rem Builds the extension in Release; the folder the store publishes lands in out\store.
dotnet build ..\project\main\DirectCladdingOperationExtension.csproj -c Release -p:EncyStoreFolder=true
set EXIT_CODE=%ERRORLEVEL%

pause

EXIT /B %EXIT_CODE%
