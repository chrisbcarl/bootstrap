:: run from ./repos

git clone https://github.com/microsoft/vcpkg.git
git -C .\vcpkg pull --prune

:: get some windows build tools
".\vcpkg\bootstrap-vcpkg.bat"
.\vcpkg\vcpkg install opencl:x64-windows

:: Optional: integrate vcpkg with Visual Studio and CMake
.\vcpkg\vcpkg integrate install

git clone https://github.com/ggml-org/llama.cpp.git
git -C .\llama.cpp pull --prune
git -C .\llama.cpp fetch --all --tags
git -C .\llama.cpp checkout -b v1.1.1 tags/v1.1.1
