@echo off
:: แถม: เคลียร์ค่าตัวแปร Java ที่อาจค้างจากระบบเดิม
set JAVA_TOOL_OPTIONS=

:: --- Java Memory & GC Tuning by Ajarn James ---
:: กำหนดค่า RAM เริ่มต้น (Xms) และสูงสุด (Xmx) ให้เหมาะสมกับ RAM 16GB ของคุณจักร์ชัย
:: set _JAVA_OPTIONS=-Xms2g -Xmx8g -XX:+UseG1GC -XX:+ParallelRefProcEnabled -XX:MaxGCPauseMillis=200 -XX:+UnlockExperimentalVMOptions -XX:+AlwaysPreTouch

:: ปรับค่า Heap ใหม่ให้เหมาะสม (ใช้ประมาณ 60-70% ของ RAM ที่ว่างอยู่)
:: set _JAVA_OPTIONS=-Xms10g -Xmx10g -XX:+UseG1GC -XX:MaxGCPauseMillis=100 -XX:+ParallelRefProcEnabled -XX:+ExplicitGCInvokesConcurrent

:: สั่งให้ Java ใช้ CPU 4 คอร์ (หรือตามจำนวนคอร์ที่มี) มาช่วยกันกวาด RAM
set _JAVA_OPTIONS=-Xms10g -Xmx11g -XX:+UseG1GC -XX:ParallelGCThreads=4 -XX:ConcGCThreads=2

set PATH=C:\Windows\System32;%PATH%
echo [DEBUG BY JAKCHAI] ---------------------------------
echo [DEBUG] Current PATH inside script is:
echo %PATH%
echo [DEBUG BY JAKCHAI] ---------------------------------
rem #
rem # COPYRIGHT NOTICE
rem # Copyright 1986-2018 Xilinx, Inc. All Rights Reserved.
rem #
set RDI_EXIT=

setlocal enableextensions enabledelayedexpansion

rem # RDI_ARGS_FUNCTION must be cleared here, otherwise child
rem # planAhead processes will inherit the parent's args.
set RDI_ARGS_FUNCTION=

if not defined _RDI_SETENV_RUN (
  call "%~dp0/setupEnv.bat"
)
if defined _RDI_SETENV_RUN (
  set _RDI_SETENV_RUN=
)

set _RDI_DONT_SET_XILINX_AS_PATH=True
set XIL_NO_OVERRIDE=0
set XIL_SUPPRESS_OVERRIDE_WARNINGS=1
set RDI_NO_JRE=1
set RDI_USE_JDK11=1

if defined RDI_EXIT (
  goto :EOF
)

set RDI_OS_ARCH=64
set RDI_OPT_EXT=.o

rem #
rem # If True check for the existence of RDI_PROG prior to calling into
rem # rdiArgs.bat
rem #
set RDI_CHECK_PROG=True

if exist "%RDI_INSTALLROOT%/Vivado/%RDI_INSTALLVER%" (
  set XILINX_VIVADO=%RDI_INSTALLROOT%/Vivado/%RDI_INSTALLVER%
  set RDI_DEPENDENCY=XILINX_HLS
)

if defined VITIS_SDK (
  set XILINX_VITIS=%VITIS_SDK%
) else (
  set XILINX_VITIS=%RDI_INSTALLROOT%/Vitis/%RDI_INSTALLVER%
)

set XILINX_VITIS=%RDI_APPROOT%


set XILINX_VITIS_VERSION=UnknownVersion
if exist "%RDI_BINROOT%/unwrapped/win64.o/prodversion.exe" (
    for /F "delims=" %%i in ('%RDI_BINROOT%/loader.bat -exec prodversion Vitis') do set XILINX_VITIS_VERSION=%%i
)
if exist "%RDI_APPROOT%/data/version.bat" (
  call "%RDI_APPROOT%/data/version.bat"
)

if exist "%RDI_INSTALLROOT%/Vitis/%RDI_INSTALLVER%" (
     SET XILINX_VITIS=%RDI_INSTALLROOT%/Vitis/%RDI_INSTALLVER%
	
)

if exist "%RDI_INSTALLROOT%/Vivado/%RDI_INSTALLVER%" (
  set PATH=%XILINX_VIVADO_HLS%/bin;!PATH!
  set PATH=%XILINX_VIVADO%/bin;!PATH!
)

if exist "%RDI_INSTALLROOT%/Vitis_HLS/%RDI_INSTALLVER%" (	
  set XILINX_HLS=%RDI_INSTALLROOT%\Vitis_HLS\%RDI_INSTALLVER%
  set PATH=%RDI_INSTALLROOT%\Vitis_HLS\%RDI_INSTALLVER%\bin;!PATH!
  set PATH=%RDI_INSTALLROOT%\Vitis_HLS\%RDI_INSTALLVER%\lib\win64.o;!PATH!
)

set PATH=%XILINX_VITIS%/bin;!PATH!
set PATH=%XILINX_VITIS%/tps/win64/libxslt/bin;!PATH!
set PATH=%XILINX_VITIS%/lib/win64.o;!PATH!

set NOSPLASH=false
set VITISNEW=true

set args=%*
set arr.length=0

for %%I in (%args%) do (
    set val=%%I
    set arr[!arr.length!]=!val:"=!
    if not %%I == -classic (
        if not %%I == --classic (
        set args_for_classic=!args_for_classic! !val:"=!
    )
    )
    
    if not %%I == -s (
        if not %%I == --source (
        set args_for_source=!args_for_source! !val:"=!
    )
    )
    
    set /a arr.length=!arr.length! + 1
)

set /a arr.Ubound=%arr.length% - 1
for /L %%I in (0, 1, %arr.Ubound%) do (

    if !arr[%%I]! == -nosplash (
      set NOSPLASH=true
      @REM GOTO:doneProcessing
    ) else (
      if !arr[%%I]! == -classic (
       set VITISNEW=false
       goto doneProcessing
      ) else (
        if !arr[%%I]! == --classic (
         set VITISNEW=false
         goto doneProcessing
        ) else (
          if !arr[%%I]! == -i (
           set INTERACTIVE=true
            goto doneProcessing
          ) else (
            if !arr[%%I]! == --interactive (
             set INTERACTIVE=true
             goto doneProcessing
            ) else (
              if !arr[%%I]! == -s (
               set SOURCE=true
               call set /a n=%%I+1
               goto SOURCEFILE
              ) else (
                if !arr[%%I]! == --source (
                  set SOURCE=true
                  call set /a n=%%I+1
                  goto SOURCEFILE	   
                ) else (
                  if !arr[%%I]! == -w (
                   set WORKSPACE=true
                   call set /a dirIndex=%%I+1
                   goto WORKSPACEDIR
                  ) else (
                    if !arr[%%I]! == --workspace (
                     set WORKSPACE=true
                     call set /a dirIndex=%%I+1
                     goto WORKSPACEDIR
                    ) else (
                      if !arr[%%I]! == -h (
                       goto HELP
                      ) else (
                        if !arr[%%I]! == --help (
                         goto HELP
                        ) else (
                          if !arr[%%I]! == -new (
                           echo "Error: -new option is not supported by vitis."
                           echo "The default IDE is the new Unified Vitis IDE."
                           exit /b 1
			   ) else (
			     echo.
                             echo Error: Unsupported option !arr[%%I]!
                             echo Please provide a valid option to continue.
                             echo.
                             goto HELP
                           )
                        )
                      )
                    )
                  )
                )
              )
            )
          )
        )
      )
    )
  )
)

:SOURCEFILE
set sourceFile=!arr[%n%]!
for %%A in ("!sourceFile!") do (
    set "sourceWithoutExtension=%%~nA"
)

:WORKSPACEDIR
set workspaceDir=!arr[%dirIndex%]!

:doneProcessing
if [!NOSPLASH!] == [true] (
 GOTO:launch
)

echo.
echo ****** Xilinx Vitis Development Environment
echo %XILINX_VITIS_VERSION%


echo|set /p="****** " || cmd /c "exit /b 0"
rem # Need to pass args, in particular -dbg, otherwise the executable might not be found
rem # sdsbuildinfo itself ignores all arguments, so extra arguments should be safe.
call %RDI_BINROOT%/buildinfo.bat %*
echo     ** Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
echo     ** Copyright 2022-2024 Advanced Micro Devices, Inc. All Rights Reserved.
echo.
rem # echo Loading Vitis plugins ...

if exist "%XILINX_VITIS%/.vitis_embedded" (
  set VITIS_EMBEDDED_INSTALL=true
  if [!VITISNEW!] == [false] (
  echo Error: -classic option is not supported as classic Vitis IDE is not included in the Vitis embedded installer.
  echo If you wish to run the classic Vitis IDE, please download the AMD Unified Installer and perform a full installation.
  exit /b 1
  )
  set VITISNEW=true
)

:launch
if [!VITISNEW!] == [false] (
   set RDI_PROG=%~n0
   call "%RDI_BINROOT%/loader.bat" -exec rdi_vitis %args_for_classic%
   goto :EOF
)

@REM Unified Vitis Env settings
set JAVA_HOME=%XILINX_VITIS%\tps\win64\jre11.0.16_1
set PATH=%JAVA_HOME%\bin;!PATH!
set PATH=%XILINX_VITIS%\win64\tools\clang\bin;!PATH!
set PATH=%XILINX_VITIS%\tps\win64\cmake-3.24.2\bin;%PATH%
set PATH=%XILINX_VITIS%\tps\win64\git-2.16.2\bin;!PATH!

@REM unset RDI_DEPENDENCY variable
set RDI_DEPENDENCY=

@REM Lopper Evnironment
set PATH=%XILINX_VITIS%\tps\win64\python-3.8.3;%PATH%
set PYTHONPATH=%PYTHONPATH%;%XILINX_VITIS%\cli;%XILINX_VITIS%\cli\python-packages\win64;%XILINX_VITIS%\cli\python-packages\site-packages;%XILINX_VITIS%\cli\proto;%XILINX_VITIS%\scripts\python_pkg;

@REM Env variable support to disable license check
set IDE_SKIP_SERVER_LICENSE=1
set CMAKE_OBJECT_PATH_MAX=4096

set RDI_DATADIR=%RDI_APPROOT%/data
set RDI_SHARED_DATA=%RDI_INSTALLROOT%/SharedData

if "!RDI_INSTALLVER!" == "aietools" (
set RDI_SHARED_DATA=!RDI_INSTALLROOT!/../SharedData/!RDI_INSTALLVER!/data
if not exist "!RDI_SHARED_DATA!" (
  echo
  rem #echo "ERROR: Sharedata path not found for !RDI_INSTALLVER!"
  rem #echo "ERROR: Path Searched: !RDI_SHARED_DATA!"
  echo
)
) else (
set RDI_SHARED_DATA=!RDI_INSTALLROOT!/SharedData/!RDI_INSTALLVER!/data
if exist "!RDI_SHARED_DATA!" (
  set RDI_SHARED_DATA=!RDI_SHARED_DATA!
) else (
  if exist "!RDI_INSTALLROOT!/../SharedData/data" (
	set RDI_SHARED_DATA=!RDI_INSTALLROOT!/../SharedData/data
  ) else (
	echo
	rem #echo "ERROR: Sharedata path not found for !RDI_INSTALLVER!"
	rem #echo "ERROR: Path Searched: !RDI_SHARED_DATA!"
	echo
  )
)
)

if exist "!RDI_SHARED_DATA!" (
set RDI_DATADIR=!RDI_SHARED_DATA!;!RDI_DATADIR!
)

set PATH=%RDI_APPROOT%\bin;%RDI_APPROOT%\gnu\microblaze\nt\bin;%RDI_APPROOT%\gnu\arm\nt\bin;%RDI_APPROOT%\gnu\microblaze\linux_toolchain\nt64_be\bin;%RDI_APPROOT%\gnu\microblaze\linux_toolchain\nt64_le\bin;%RDI_APPROOT%\gnu\aarch32\nt\gcc-arm-linux-gnueabi\bin;%RDI_APPROOT%\gnu\aarch32\nt\gcc-arm-none-eabi\bin;%RDI_APPROOT%\gnu\aarch64\nt\aarch64-linux\bin;%RDI_APPROOT%\gnu\aarch64\nt\aarch64-none\bin;%RDI_APPROOT%\gnu\armr5\nt\gcc-arm-none-eabi\bin;%RDI_APPROOT%\gnu\riscv\nt\riscv64-unknown-elf\bin;!PATH!

if [!INTERACTIVE!] == [true] (
   python.exe %XILINX_VITIS%/cli/vitis/vitisngshell.py
) else (
    if [!SOURCE!] == [true] (
      FOR /F "tokens=* delims=, " %%x in (%XILINX_VITIS%/cli/vitis/_predefined_classes.txt) DO (
      set list=%%x
      for %%a in (!list!) do (
        if ^'!sourceWithoutExtension!^' == %%a (
          echo Error: The file name ^'!sourceWithoutExtension!^.py^' conflicts with Vitis pre-defined module names. 
          echo Using this file name may cause unexpected behavior. Please change the file name.
          echo For full list of pre-defined module name please refer %XILINX_VITIS%/cli/vitis/_predefined_classes.txt
          exit /b 1
        )
      )
)
      python.exe %args_for_source%
    ) else (
     
      if defined VITIS_IDE_USER_TOOLCHAIN ( 
        set PATH=%VITIS_IDE_USER_TOOLCHAIN%;!PATH!
      )
      if [!WORKSPACE!] == [true] (
        if not exist %workspaceDir%\NUL (
        mkdir %workspaceDir%
        )
        %XILINX_VITIS%/ide/electron-app/win64/vitisng-ide.exe --no-sandbox --log-level=debug !workspaceDir!	  
      ) else (
        @REM Invoke Unified Vitis IDE
        %XILINX_VITIS%/ide/electron-app/win64/vitisng-ide.exe --no-sandbox --log-level=debug
      )
   )
)
goto :EOF
:HELP
   echo.
   echo Syntax: vitis [-classic ^|-w ^| -i ^| -s ^| -h ]
   echo.
   echo Options:
   echo   Launches New Vitis IDE (default option).
   echo   -classic/--classic (not supported for Vitis embedded installer)
   echo          Launches classic Vitis IDE.
   echo   -w/--workspace ^<workspace_location^>
   echo          Launches Vitis IDE with the given workspace location.
   echo              Usage: $ vitis -w ^<workspace_location^>
   echo   -i/--interactive
   echo          Launches Vitis python interactive shell.
   echo   -s/--source ^<python_script^>
   echo          Runs the given python script.
   echo              Usage: $ vitis -s ^<python_script^>
   echo   -h/--help
   echo          Display help message.


