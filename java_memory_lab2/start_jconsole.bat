@echo off
setlocal

:: --- [1] ส่วนการตามหา JConsole (อัปเดตใหม่) ---
echo [Searching] Looking for JConsole...

:: ลองหาจาก Path ของ Vitis (ที่เครื่องคอนโดน่าจะมี)
set "JCONSOLE_PATH="
for /f "delims=" %%i in ('dir /b /s "C:\Xilinx\jconsole.exe" 2^>nul') do set "JCONSOLE_PATH=%%i"

:: ถ้ายังไม่เจอ ให้ลองหาใน Program Files
if "%JCONSOLE_PATH%"=="" (
    for /f "delims=" %%i in ('dir /b /s "C:\Program Files\jconsole.exe" 2^>nul') do set "JCONSOLE_PATH=%%i"
)

if "%JCONSOLE_PATH%"=="" (
    echo [Warning] JConsole not found. Only MATLAB will start.
) else (
    echo [Found] JConsole located at: "%JCONSOLE_PATH%"
    :: รัน JConsole แสตนด์บายไว้ที่ Port 9010
    start "" "%JCONSOLE_PATH%" localhost:9010
)

:: --- [2] ส่วนรัน MATLAB (สูตรเดิมที่คุยกัน) ---
set "_JAVA_OPTIONS=-XX:MaxRAMPercentage=50.0 -XX:+UseG1GC -XX:MaxGCPauseMillis=200 -Dcom.sun.management.jmxremote -Dcom.sun.management.jmxremote.port=9010 -Dcom.sun.management.jmxremote.authenticate=false -Dcom.sun.management.jmxremote.ssl=false"

set "FIXED_CORES=2"
set "OMP_NUM_THREADS=%FIXED_CORES%"
set "MKL_NUM_THREADS=%FIXED_CORES%"

echo [Action] Starting MATLAB R2025b (2 Cores)...
start /wait /affinity 3 "" "C:\Program Files\MATLAB\R2025b\bin\matlab.exe" -nosplash

endlocal
exit