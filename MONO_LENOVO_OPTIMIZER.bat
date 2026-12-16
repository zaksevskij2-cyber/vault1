@echo off
setlocal EnableExtensions
chcp 65001 >nul
title MONO//LENOVO - Gaming and Performance
color 0B

set "BACKUP=%ProgramData%\MONO-LENOVO-Backup"
set "SYS=%SystemDrive%"

net session >nul 2>&1
if not "%errorlevel%"=="0" (
    echo.
    echo Запусти файл от имени администратора.
    pause
    exit /b 1
)

:MENU
cls
echo ============================================================
echo                  MONO//LENOVO
echo             GAMING ^& PERFORMANCE
echo ============================================================
echo  Профиль: Pentium 4415U ^| 8 GB RAM ^| HDD ^| GeForce 940MX
echo.
echo  [1] Применить безопасные настройки Windows
echo  [2] Очистить временные файлы пользователя и Windows
echo  [3] Оптимизировать HDD (дефрагментация)
echo  [4] Открыть настройки автозагрузки
echo  [5] Проверить системные файлы Windows
echo  [6] Восстановить настройки реестра из резервной копии
echo  [7] Выход
echo.
choice /c 1234567 /n /m "Выбери действие: "
if errorlevel 7 exit /b 0
if errorlevel 6 goto RESTORE
if errorlevel 5 goto REPAIR
if errorlevel 4 goto STARTUP
if errorlevel 3 goto DEFRAG
if errorlevel 2 goto CLEAN
if errorlevel 1 goto APPLY

:BACKUP_KEYS
if not exist "%BACKUP%" mkdir "%BACKUP%"
reg export "HKCU\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" "%BACKUP%\AdvertisingInfo.reg" /y >nul 2>&1
reg export "HKCU\Software\Microsoft\Windows\CurrentVersion\Privacy" "%BACKUP%\Privacy.reg" /y >nul 2>&1
reg export "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" "%BACKUP%\VisualEffects.reg" /y >nul 2>&1
reg export "HKCU\System\GameConfigStore" "%BACKUP%\GameConfigStore.reg" /y >nul 2>&1
reg export "HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR" "%BACKUP%\GameDVR.reg" /y >nul 2>&1
exit /b

:APPLY
cls
echo Создание точки восстановления (если защита системы включена)...
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { Checkpoint-Computer -Description 'Before MONO LENOVO' -RestorePointType 'MODIFY_SETTINGS' -ErrorAction Stop; Write-Host 'Точка восстановления создана.' } catch { Write-Host 'Точка недоступна или уже создавалась недавно; продолжаю.' }"
call :BACKUP_KEYS

echo.
echo Применение настроек конфиденциальности и интерфейса...
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" /v Enabled /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Privacy" /v TailoredExperiencesWithDiagnosticDataEnabled /t REG_DWORD /d 0 /f >nul

echo Отключение записи игровых клипов в фоне...
reg add "HKCU\System\GameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR" /v AppCaptureEnabled /t REG_DWORD /d 0 /f >nul

echo Уменьшение визуальных эффектов...
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v VisualFXSetting /t REG_DWORD /d 2 /f >nul

echo.
echo Готово. Перезагрузи компьютер.
echo Примечание: запись игровых клипов Xbox Game Bar отключена.
echo Защитник, Windows Update, драйверы и файл подкачки не изменялись.
pause
goto MENU

:CLEAN
cls
echo Очистка временных файлов текущего пользователя...
if exist "%TEMP%" (
  del /f /s /q "%TEMP%\*" >nul 2>&1
  for /d %%D in ("%TEMP%\*") do rd /s /q "%%D" >nul 2>&1
)
echo Очистка временных файлов Windows...
if exist "%WINDIR%\Temp" (
  del /f /s /q "%WINDIR%\Temp\*" >nul 2>&1
  for /d %%D in ("%WINDIR%\Temp\*") do rd /s /q "%%D" >nul 2>&1
)
echo.
echo Очистка завершена. Занятые системой файлы будут пропущены.
echo Для очистки старых обновлений и системных файлов запусти cleanmgr.
pause
goto MENU

:DEFRAG
cls
echo ВНИМАНИЕ: оптимизация HDD может занять продолжительное время.
echo Подключи ноутбук к зарядному устройству и не выключай его.
choice /c YN /n /m "Начать оптимизацию системного диска %SYS%? [Y/N] "
if errorlevel 2 goto MENU
defrag %SYS% /O /U /V
echo.
echo Оптимизация диска завершена (если Windows сообщила об успехе).
pause
goto MENU

:STARTUP
start "" taskmgr.exe
echo Открой вкладку "Автозагрузка" и отключай только знакомые программы,
echo которые не нужны сразу после включения. Не отключай драйверы,
echo тачпад, звук и защитное ПО.
pause
goto MENU

:REPAIR
cls
echo Проверка системных файлов. Это может занять некоторое время.
sfc /scannow
echo.
echo Проверка завершена.
pause
goto MENU

:RESTORE
cls
if not exist "%BACKUP%" (
  echo Резервная копия не найдена: %BACKUP%
  echo Если настройки не менялись этим скриптом, восстанавливать нечего.
  pause
  goto MENU
)
echo Восстановление ранее экспортированных параметров реестра...
for %%F in ("%BACKUP%\*.reg") do (
  if exist "%%~fF" reg import "%%~fF" >nul 2>&1
)
echo.
echo Импортированы доступные резервные копии.
echo Перезагрузи компьютер. Отсутствовавшие до настройки разделы
echo реестра не могли быть сохранены и автоматически не восстанавливаются.
pause
goto MENU
