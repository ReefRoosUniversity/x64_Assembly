@echo off
REM     Build script for NASM assembly tutorials.
REM     Usage: build.bat [debug|release|clean] <project_name> [msvc|clang] [exe|dll] <additional_linker_arguments>
REM     e.g. build.bat debug main                    will build main.asm in debug mode
REM     e.g. build.bat release goodbye_nothing clang        will build goodbye_nothing.asm in release mode using clang
REM     e.g. build.bat release goodbye_nothing clang dll    will build goodbye_nothing.asm in release mode using clang as a dynamic link libray instead of an executable
REM     MUST BE USED IN NATIVE X64 DEV CONSOLE
echo Build script started executing at %time% ...
REM Process command line arguments. Default is to build in release configuration.
set BuildType=%1
if "%BuildType%"=="" (set BuildType=release)

set ProjectName=%2
if "%ProjectName%"=="" (set ProjectName=main)

set Compiler=%3
if "%Compiler%"=="" (set Compiler=msvc)

set BuildExt=%4
if "%BuildExt%"=="" (set BuildExt=exe)

set AdditionalLinkerFlags=%5

echo Building %ProjectName% in %BuildType% configuration using %Compiler% ...

if "%Compiler%"=="msvc" (
    if not defined DevEnvDir (
        call "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat"
    )
)

set BuildDir=%~dp0build

if "%BuildType%"=="clean" (
    setlocal EnableDelayedExpansion
    echo Cleaning build from directory: %BuildDir%. Files will be deleted^^!
    echo Continue ^(Y/N^)^?
    set /p ConfirmCleanBuild=
    if "!ConfirmCleanBuild!"=="Y" (
        echo Removing files in %BuildDir%...
        del /s /q %BuildDir%\*.*
    )
    goto end
)

echo Building in directory: %BuildDir% ...

if not exist %BuildDir% mkdir %BuildDir%
pushd %BuildDir%

set EntryPoint="%~dp0src\%ProjectName%.asm"

set IntermediateObj=%BuildDir%\%ProjectName%.obj
set OutBin=%~dp0%ProjectName%.%BuildExt%

set CommonCompilerFlags=-f win64 -I%~dp0 -l "%BuildDir%\%ProjectName%.lst"

if "%Compiler%"=="msvc" (
   set DebugCompilerFlags=-gcv8
) else (
   set DebugCompilerFlags=-g
)
REM For VS2015 onwards, need ``legacy_stdio_definitions.lib`` since printf is now inlined
REM Additionally, we link against both ``ucrt.lib`` and ``msvcrt.lib`` since some
REM of the C stdlib functions like ``malloc`` and ``rand`` are in the latter
REM ``Shell32.lib`` is for ``CommandLineToArgvW`` to parse cmdline args
if "%BuildExt%"=="exe" (
    set BinLinkerFlagsMSVC=/subsystem:console /entry:_start 
    set BinLinkerFlagsClang=-subsystem:console -entry:_start
) else (
    set BinLinkerFlagsMSVC=/dll
    set BinLinkerFlagsClang=-dll

)
set libraries=user32.lib gdi32.lib OpenGL32.lib vcruntime.lib %~dp0linking/lib/GLFW/glfw3.lib 
set CommonLinkerFlagsMSVC=/machine:x64 %BinLinkerFlagsMSVC% /defaultlib:ucrt.lib /defaultlib:legacy_stdio_definitions.lib /defaultlib:Kernel32.lib /defaultlib:Shell32.lib %libraries% /nologo /incremental:no
set DebugLinkerFlagsMSVC=/opt:noref /debug /pdb:"%BuildDir%\%ProjectName%.pdb" 
set ReleaseLinkerFlagsMSVC=/opt:ref


set CommonLinkerFlagsClang=-v -fuse-ld=lld-link -Wl,-machine:x64,-incremental:no,%BinLinkerFlagsClang%,%AdditionalLinkerFlags%
REM TODO: Adding ``-g`` causes linker error in lld-link. Something about the record needing to be aligned to 4 bytes.
set DebugLinkerFlagsClang=-O0
set ReleaseLinkerFlagsClang=-O3

if "%BuildType%"=="debug" (
    set CompileCommand=E:/Programming\Assembly_x64\nasm.exe %CommonCompilerFlags% %DebugCompilerFlags% -o "%IntermediateObj%" %EntryPoint%

    if "%Compiler%"=="msvc" (
        set LinkCommand=link "%IntermediateObj%" %CommonLinkerFlagsMSVC% %DebugLinkerFlagsMSVC% %AdditionalLinkerFlags% /out:"%OutBin%"
    ) else (
        set LinkCommand=clang %DebugLinkerFlagsClang% %CommonLinkerFlagsClang% -o "%OutBin%" "%IntermediateObj%"
    )
) else (
    set CompileCommand=E:/Assembly_x64\nasm.exe %CommonCompilerFlags% -o "%IntermediateObj%" %EntryPoint%

    if "%Compiler%"=="msvc" (
        set LinkCommand=link "%IntermediateObj%" %CommonLinkerFlagsMSVC%  %ReleaseLinkerFlagsMSVC% %AdditionalLinkerFlags% /out:"%OutBin%"
    ) else (
        set LinkCommand=clang %ReleaseLinkerFlagsClang% %CommonLinkerFlagsClang% -o "%OutBin%" "%IntermediateObj%"
    )
)

echo.
echo Compiling (command follows below)...
echo %CompileCommand%

%CompileCommand%

if %errorlevel% neq 0 goto error

echo.
echo Linking (command follows below)...
echo %LinkCommand% [33m
%LinkCommand%
echo [0m

if %errorlevel% neq 0 goto error
if %errorlevel% == 0 goto success

:error
echo.
echo [31m***************************************
echo *      !!! An error occurred!!!       *
echo ***************************************[0m
goto end


:success
echo.
echo [32m***************************************
echo *    Build completed successfully!    *
echo ***************************************[0m
rem echo Output:
Rem %~dp0%ProjectName%.%BuildExt%
if "%BuildType%"=="debuga" (
    rem debugging
    gdb %~dp0%ProjectName%.%BuildExt% -ex run -ex q -ex y

)


goto end


:end
echo.
echo Build script finished execution at [35m%time%[0m.

%~dp0%ProjectName%.%BuildExt%

popd
exit /b %errorlevel%