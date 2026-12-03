
@echo off
setlocal EnableExtensions
title Nettoyage Microsoft Defender
color 0B

echo ==========================================
echo       NETTOYAGE MICROSOFT DEFENDER
echo ==========================================
echo.

:: Verification administrateur
net session >nul 2>&1
if not "%errorlevel%"=="0" (
    echo ERREUR : lancez ce fichier en administrateur.
    pause
    exit /b 1
)

:: Creation d'un dossier de sauvegarde
set "BACKUP=%ProgramData%\Defender-Backup\%DATE:~-4%-%DATE:~3,2%-%DATE:~0,2%_%TIME:~0,2%-%TIME:~3,2%-%TIME:~6,2%"
set "BACKUP=%BACKUP: =0%"
mkdir "%BACKUP%" 2>nul

echo [1/4] Sauvegarde des exclusions...

reg.exe export "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Exclusions" "%BACKUP%\Exclusions-Policies.reg" /y >nul 2>&1
reg.exe export "HKLM\SOFTWARE\Microsoft\Windows Defender\Exclusions" "%BACKUP%\Exclusions-Locales.reg" /y >nul 2>&1

if exist "%BACKUP%\Exclusions-Policies.reg" (
    echo Sauvegarde Policies OK
)

if exist "%BACKUP%\Exclusions-Locales.reg" (
    echo Sauvegarde locales OK
)

:: Script PowerShell integre au BAT
echo.
echo [2/4] Suppression des exclusions strategiques...

powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ^
"$ErrorActionPreference='Stop';" ^
"$policy='HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender\Exclusions';" ^
"if(Test-Path $policy){Remove-Item -Path $policy -Recurse -Force -ErrorAction Stop; Write-Host 'Exclusions strategiques supprimees.' -ForegroundColor Green}else{Write-Host 'Aucune exclusion strategique.' -ForegroundColor Yellow};" ^
"try {Get-MpPreference -ErrorAction Stop | Format-List * | Out-File '%BACKUP%\Configuration-Defender.txt' -Encoding UTF8} catch {Write-Host 'Sauvegarde de configuration impossible.' -ForegroundColor Yellow; exit 1};" ^
"$p=Get-MpPreference -ErrorAction Stop;" ^
"$types=@('ExclusionPath','ExclusionProcess','ExclusionExtension','ExclusionIpAddress');" ^
"foreach($type in $types){" ^
"$values=@($p.$type | Where-Object {$null -ne $_ -and \"$_\".Trim() -ne ''});" ^
"if($values.Count -gt 0){" ^
"try {$params=@{}; $params[$type]=$values; Remove-MpPreference @params -ErrorAction Stop; Write-Host \"$type : $($values.Count) suppression(s) demandee(s).\" -ForegroundColor Green}" ^
"catch {Write-Host \"ERREUR $type : $($_.Exception.Message)\" -ForegroundColor Red}" ^
"}else{Write-Host \"$type : aucune exclusion.\" -ForegroundColor Yellow}" ^
"};" ^
"Write-Host ''; Write-Host 'Verification finale :' -ForegroundColor Cyan;" ^
"$p=Get-MpPreference -ErrorAction Stop;" ^
"$remaining=0;" ^
"foreach($type in $types){$values=@($p.$type); if($values.Count -gt 0){$remaining+=$values.Count; Write-Host \"$type : $($values.Count) restante(s)\" -ForegroundColor Red; $values | ForEach-Object {Write-Host \" - $_\"}}else{Write-Host \"$type : aucune exclusion\" -ForegroundColor Green}};" ^
"if(Test-Path $policy){Write-Host 'ATTENTION : la cle Policies est reapparue.' -ForegroundColor Red; $remaining++};" ^
"if($remaining -eq 0){Write-Host 'Toutes les exclusions gerees ont ete supprimees.' -ForegroundColor Green}else{Write-Host \"$remaining element(s) restent a verifier.\" -ForegroundColor Yellow}"

if errorlevel 1 (
    echo.
    echo Une erreur est survenue pendant le nettoyage.
) else (
    echo.
    echo Nettoyage termine.
)

echo.
echo Sauvegarde : %BACKUP%
echo.
pause
