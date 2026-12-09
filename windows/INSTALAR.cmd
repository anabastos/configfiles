@echo off
chcp 65001 >nul
title Instalador configfiles
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0instalar.ps1" %*
pause
