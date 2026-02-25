@echo off
title DevArch - Manual GC Trigger [Jakchai.ti]
cls

echo ======================================================
echo    JAVA MEMORY CLEANER (CMD MODE)
echo ======================================================
echo.

:: รับค่า PID จากผู้ใช้
set /p pid="Enter Target PID: "

echo.
echo [%time%] Triggering Garbage Collection for PID: %pid%...
echo ------------------------------------------------------

:: สั่งงาน jcmd โดยตรง (ใช้ Path ที่ระบบมีอยู่แล้ว)
jcmd %pid% GC.run
java MemoryCleaner

echo ------------------------------------------------------
echo [%time%] Done. Check Task Manager for RAM release.
echo.
pause