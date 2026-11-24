@echo off
chcp 936 >nul
cd /d "%~dp0"
start "" powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "播放器\启动.ps1" -Game "原版\Zombie Trapper 2 - 原版英文.swf" -Save "存档\二代-原版"
