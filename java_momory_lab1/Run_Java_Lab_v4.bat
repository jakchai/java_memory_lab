@echo off

echo Starting Java Application (DevArch Balanced Mode)...
:: 1. ขยาย -Xms เป็น 1g เพื่อให้มีฐานที่ดินที่มั่นคงตอนเริ่ม
:: 2. ใช้ G1GC และตั้ง Ratio ให้กว้างขึ้นเล็กน้อย (Max=30) เพื่อให้ขยาย Heap ง่ายขึ้น
java -Xms1g -Xmx4g ^
     -XX:+UseG1GC ^
     -XX:MinHeapFreeRatio=10 ^
     -XX:MaxHeapFreeRatio=30 ^
     -Dcom.sun.management.jmxremote ^
     -Dcom.sun.management.jmxremote.port=9010 ^
     -Dcom.sun.management.jmxremote.local.only=false ^
     -Dcom.sun.management.jmxremote.authenticate=false ^
     -Dcom.sun.management.jmxremote.ssl=false ^
     MemoryHog
pause