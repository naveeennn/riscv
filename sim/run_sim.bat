@echo off
REM ---------------------------------------------------------------------
REM Run the self-checking testbenches with the Vivado simulator (xsim).
REM Usage (from a terminal where Vivado's bin folder is on PATH, or after
REM running <Vivado>\settings64.bat):
REM     sim\run_sim.bat              runs both testbenches
REM     sim\run_sim.bat tb_hazards   runs one testbench
REM ---------------------------------------------------------------------
setlocal
set ROOT=%~dp0..
set WORK=%~dp0work
if not exist "%WORK%" mkdir "%WORK%"
pushd "%WORK%"

REM xvlog does not expand wildcards, so build the file list here
set SRCS=
for %%F in ("%ROOT%\rtl\*.sv" "%ROOT%\tb\*.sv") do call set SRCS=%%SRCS%% "%%~fF"
call xvlog -sv %SRCS% || goto fail

if "%~1"=="" (
    set TBS=tb_basic tb_hazards
) else (
    set TBS=%~1
)

for %%T in (%TBS%) do (
    echo.
    echo ================= %%T =================
    call xelab %%T -s %%T_snap -debug off || goto fail
    call xsim %%T_snap -R || goto fail
)

popd
exit /b 0

:fail
popd
echo Simulation failed.
exit /b 1
