@echo off
setlocal

set ABI=x86_64

set ANDROID_NDK=R:\Programms\Android\Sdk\ndk\28.2.13676358
set CMAKE_BIN=R:\Programms\Android\Sdk\cmake\3.22.1\bin
set CMAKE=%CMAKE_BIN%\cmake.exe
set TOOL_CHAIN=%ANDROID_NDK%\build\cmake\android.toolchain.cmake

set PATH=%PATH%;%CMAKE_BIN%

mkdir %ABI% 2>nul
cd %ABI%

"%CMAKE%" ..\..\spdlog -G Ninja ^
-DCMAKE_SYSTEM_NAME=Android ^
-DANDROID_PLATFORM=android-21 ^
-DANDROID_ABI=%ABI% ^
-DANDROID_NDK=%ANDROID_NDK% ^
-DCMAKE_TOOLCHAIN_FILE=%TOOL_CHAIN% ^
-DSPDLOG_BUILD_SHARED=OFF ^
-DSPDLOG_BUILD_EXAMPLE=OFF ^
-DSPDLOG_BUILD_TESTS=OFF

if errorlevel 1 (
    echo CMAKE CONFIGURE FAILED
    pause
    exit /b 1
)

"%CMAKE%" --build . --target spdlog --verbose

if errorlevel 1 (
    echo BUILD FAILED
    pause
    exit /b 1
)

echo ===== SEARCHING OUTPUT =====
dir /s /b libspdlog*.a
pause