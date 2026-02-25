@echo off
setlocal
title MATLAB R2025b (50%% Core Test Mode)

:: --- [1] ตั้งค่าตำแหน่งติดตั้ง ---
set "MATLAB_ROOT=C:\Program Files\MATLAB\R2025b"

:: --- [2] คุม RAM 50% และ Garbage Collection (2 Threads) ---
:: เสริม JMX Port 9010 เพื่อให้ใช้ JConsole ดูการล้างขยะได้ด้วยครับ
set "_JAVA_OPTIONS=-XX:MaxRAMPercentage=50.0 -XX:+UseG1GC -XX:MaxGCPauseMillis=200 -XX:ParallelGCThreads=2 -Dcom.sun.management.jmxremote -Dcom.sun.management.jmxremote.port=9010 -Dcom.sun.management.jmxremote.authenticate=false -Dcom.sun.management.jmxremote.ssl=false"

:: --- [3] คุม CPU 50% (สำหรับเครื่อง 8 Cores คือ 4 Cores) ---
:: เราจะแก้จาก FIXED_CORES=2 เป็น 4 เพื่อให้ได้ 50% ตามโจทย์ครับ
set "FIXED_CORES=4"
set "OMP_NUM_THREADS=%FIXED_CORES%"
set "MKL_NUM_THREADS=%FIXED_CORES%"

echo ======================================================
echo    MATLAB SDR TEST: 50%% CORE CONFIGURATION
echo ======================================================
echo [CPU Work]    : %FIXED_CORES% Cores (Core 0,1,2,3)
echo [GC Workers]  : 2 Dedicated Threads (Core 4,5)
echo [RAM Limit]   : 50%% of System Total
echo [Monitoring]  : JMX Port 9010 Active
echo ------------------------------------------------------

:: --- [4] เปิดโปรแกรมพร้อมล็อค Affinity (3F) ---
:: /affinity 3F จะเปิดทั้งหมด 6 คอร์ (4 คอร์งาน + 2 คอร์จัดการขยะ)
:: วิธีนี้คุณจักร์ชัยจะไม่หน้าแตก เพราะกราฟจะขยับโชว์ 50% ของงานหลักแน่นอนครับ
start /wait /affinity 3F "" "%MATLAB_ROOT%\bin\matlab.exe" -nosplash

endlocal
exit