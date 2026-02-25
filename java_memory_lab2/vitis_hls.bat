@echo off
set PATH=C:\Windows\System32;%PATH%
rem set PATH=C:\Windows\System32;C:\Windows;C:\Windows\System32\Wbem;%PATH%

rem #
rem # COPYRIGHT NOTICE
rem # Copyright 1986-2022 Xilinx, Inc. All Rights Reserved. 
rem # Copyright 2022-2023 Advanced Micro Devices, Inc. All Rights Reserved. 
rem # 

set MY_ROOT_DIR=%~dp0

if [%1] == [-ide] ( goto VITIS_IDE )

setlocal enabledelayedexpansion
rem ๒set PATH=%MY_ROOT_DIR%;%MY_ROOT_DIR%..\tps\win64\msys64\usr\bin;!PATH!
rem ๒set PATH=%MY_ROOT_DIR%;%MY_ROOT_DIR%..\tps\win64\msys64\mingw64\bin;!PATH!
set PATH=%MY_ROOT_DIR%;%MY_ROOT_DIR%..\tps\win64\msys64\usr\bin;%PATH%
set PATH=%MY_ROOT_DIR%;%MY_ROOT_DIR%..\tps\win64\msys64\mingw64\bin;%PATH%

rem # Setup default environmental variables
call %MY_ROOT_DIR%setupEnv.bat

set RDI_USE_JDK11=True
set RDI_PROG=%~n0
set HLS_ORIG_ARGS=%*
rem # Setup HLS variables
call %~dp0hlsArgs.bat %*

rem # Launch the loader
set HLS_TMP_CMD=call "%RDI_BINROOT%/loader.bat" -exec %RDI_PROG% %ALL_HLS_ARGS%
if [%HLS_TERSE_OUTPUT%]==[1] (
   if [%HLS_LOG_FILTERS%]==[] set HLS_LOG_FILTERS=INFO: [HLS 200-1510];INFO: [HLS 200-1465];INFO: [HLS 200-111];INFO: [Common 17-206];Sourcing Tcl script;ERROR:
   if [%HLS_START_FILTERS%]==[] set HLS_START_FILTERS=** Copyright
   if [%HLS_NEEDLOG%]==[1] (
      %HLS_INTERPRETER% /c %HLS_TMP_CMD% 2>&1 | "%RDI_BINROOT%/loader.bat" -exec hls_tee -start ";!HLS_START_FILTERS!;" -filter ";!HLS_LOG_FILTERS!;" -log !HLS_LOG! 
   ) else (
      %HLS_INTERPRETER% /c %HLS_TMP_CMD% 2>&1 | "%RDI_BINROOT%/loader.bat" -exec hls_tee -start ";!HLS_START_FILTERS!;" -filter ";!HLS_LOG_FILTERS!;"
   )
) else if [%HLS_NEEDLOG%]==[1] (
   %HLS_INTERPRETER% /c %HLS_TMP_CMD% 2>&1 | tee.exe %HLS_LOG%
) else (
   %HLS_INTERPRETER% /c %HLS_TMP_CMD%
)

endlocal

if exist .hls.failed (
   del .hls.failed
   exit /b 1
) else (
   exit /b 0
)
goto EOF

:VITIS_IDE
setlocal enabledelayedexpansion
if not defined XILINX_VITIS (
   echo ERROR: Must set XILINX_VITIS to run IDE
   exit /b 1
) else if not exist %XILINX_VITIS%\bin (
   echo ERROR: XILINX_VITIS\bin does not exist: %XILINX_VITIS%\bin
   exit /b 1
)
if defined HDI_APPROOT (
   set hls_root=%HDI_APPROOT%
) else (
   set hls_root=%MY_ROOT_DIR%..
)

set RDI_APPROOT=
set HDI_APPROOT=
set _RDI_SETENV_RUN=

rem # Initialize Vitis environment
if exist %XILINX_VITIS%\settings64.bat (
  set PATH=C:\Windows\System32;%PATH%
  rem set PATH=
  echo Running: %XILINX_VITIS%\settings64.bat
  call %XILINX_VITIS%\settings64.bat
) 

rem # Ensure original HLS install location is used
if exist %hls_root% (
   set XILINX_HLS=%hls_root%
   set PATH=%XILINX_HLS%\bin;!PATH!
)

echo Running: %XILINX_VITIS%\bin\vitis.bat %XILINX_HLS_IDE_ARGS%
%XILINX_VITIS%\bin\vitis.bat %XILINX_HLS_IDE_ARGS%
endlocal
