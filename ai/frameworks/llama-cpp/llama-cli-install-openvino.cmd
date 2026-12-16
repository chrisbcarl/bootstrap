IF EXIST "vcpkg" (
  set "VCPKG=%cd%\vcpkg"
) ELSE (
  echo "vcpkg not exist!"
  echo "git clone https://github.com/microsoft/vcpkg.git"
  exit /b 1
)

IF EXIST "llama.cpp" (
  set "LLAMA_CPP=%cd%\llama.cpp"
) ELSE (
  echo "llama.cpp not exist!"
  echo "git clone https://github.com/ggml-org/llama.cpp.git"
  exit /b 1
)

:: download Visual Studio Community, find the installer
:: returns where the best vctools location is, use that location below
set "VSWHERE=C:\Program Files (x86)\Microsoft Visual Studio\Installer\vswhere.exe"

if exist "%VSWHERE%" (
    echo found VSWHERE
) else (
    echo vswhere.exe not exist!
    echo Install Visual Studio!
    exit /b 1
)

set "VS_PATH="
for /f "usebackq tokens=*" %%i in (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do (
    set "VS_PATH=%%i"
)

if not defined VS_PATH (
    echo ERROR: Visual Studio C++ Build Tools not found.
    exit /b 1
)

call "%VS_PATH%\VC\Auxiliary\Build\vcvars64.bat"

:: figure out where cmake and ninja exe are
where cmake
where ninja

set "PATH=C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin;C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja;%PATH%"
echo %PATH%

:: openvino once extracted
IF EXIST "C:\Intel\OpenVino-2026.5.1\setupvars.bat" (
  echo "found openvino at C:\Intel\OpenVino-2026.5.1\setupvars.bat"
) ELSE (
  echo "openvino not exist!"
  echo "zip and extract https://storage.openvinotoolkit.org/repositories/openvino/packages?sort_by=NEW2OLD"
  exit /b 1
)
call "C:\Intel\OpenVino-2026.5.1\setupvars.bat"

rmdir /s /q .\build

cmake -S .\llama.cpp -B .\build ^
    -G Ninja ^
    -DCMAKE_BUILD_TYPE=Release ^
    -DGGML_OPENVINO=ON ^
    -DGGML_CUDA=OFF ^
    -DCMAKE_TOOLCHAIN_FILE="%VCPKG%\scripts\buildsystems\vcpkg.cmake" ^
    -DOpenCL_INCLUDE_DIR="%VCPKG%\installed\x64-windows\include" ^
    -DOpenCL_LIBRARY="%VCPKG%\installed\x64-windows\lib\OpenCL.lib" ^
    -DVCPKG_TARGET_TRIPLET=x64-windows ^
    -DVCPKG_APPLOCAL_DEPS=OFF ^
    -DCMAKE_CXX_FLAGS="/W0"

if %ERRORLEVEL% neq 0 (
    set "ERRLEVEL=%ERRORLEVEL%"
    echo "FAILED: cmake llama.cpp -B .\build plan"
    exit /b %ERRLEVEL%
)

cmake --build .\build -j %NUMBER_OF_PROCESSORS%

if %ERRORLEVEL% neq 0 (
    set "ERRLEVEL=%ERRORLEVEL%"
    echo "FAILED: cmake .\build compile"
    exit /b %ERRLEVEL%
)

.\build\bin\llama-cli --list-devices
if %ERRORLEVEL% neq 0 (
    set "ERRLEVEL=%ERRORLEVEL%"
    echo "FAILED: llama-cli --list-devices"
    exit /b %ERRLEVEL%
)

xcopy ".\build\bin\*" "\bin\" /s /e /h /y

:: dump openvino dlls into bin as well
xcopy "C:\Intel\OpenVino-2026.5.1\runtime\bin\intel64\Release\*" "\bin\" /s /e /h /y
xcopy "C:\Intel\OpenVino-2026.5.1\runtime\3rdparty\tbb\bin\*.dll" "\bin\" /s /e /h /y
xcopy "%VCPKG%\installed\x64-windows\bin\*.dll" "\bin\" /s /e /h /y

where llama-cli
echo "llama-cli at \bin\llama-cli"
