@echo off
chcp 936 >nul
cd /d "%~dp0"
start "" powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "播放器\启动.ps1" -Game "汉化版\Zombie Trapper 2 - 汉化版.swf" -Save "存档\二代"
