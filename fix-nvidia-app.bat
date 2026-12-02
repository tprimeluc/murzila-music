@echo off
chcp 65001 >nul
net session >nul 2>&1
if %errorlevel% neq 0 (
  echo Запрос прав администратора...
  powershell -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)

echo Остановка Windows Update на время установки...
net stop wuauserv >nul 2>&1
net stop UsoSvc >nul 2>&1

echo Запуск установщика NVIDIA App 11.0.9.585...
start /wait "" "C:\Users\timoh\Downloads\NVIDIA_app_v11.0.9.585_x64.exe"

echo Возврат служб Windows Update...
net start wuauserv >nul 2>&1
net start UsoSvc >nul 2>&1
echo Готово.
pause
