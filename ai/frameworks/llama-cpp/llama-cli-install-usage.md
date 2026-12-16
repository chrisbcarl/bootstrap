# Install
- [repo](https://github.com/ggml-org/llama.cpp)

```powershell
# install WITHOUT admin privileges
winget install llama.cpp --accept-source-agreements --accept-package-agreements
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
llama-cli -h

winget upgrade llama.cpp --accept-source-agreements --accept-package-agreements
```

```bash
apt-get update
apt-get install pciutils build-essential cmake curl libcurl4-openssl-dev -y
git clone https://github.com/ggml-org/llama.cpp
cmake llama.cpp -B llama.cpp/build \
    -DBUILD_SHARED_LIBS=OFF -DGGML_CUDA=ON
cmake --build llama.cpp/build --config Release -j --clean-first --target llama-cli llama-mtmd-cli llama-server llama-gguf-split
cp llama.cpp/build/bin/llama-* llama.cpp
```

## Build w/ Cuda
- resources I used:
    - windows
        - https://help.visokio.com/support/solutions/articles/42000115649-how-to-run-local-llms-on-windows-with-nvidia-llama-cpp-cuda-
            - reminder about CUDA 12.8
        - https://aleksandarhaber.com/how-to-compile-and-build-the-gpu-version-of-llama-cpp-from-source-and-run-llm-models-on-gpu/
            - some alternate ideas
        - https://github.com/py-sandy/llama.cpp-windows-builder
            - bulk of logic and flow, theirs uses a checking system
        - OpenVino for NPU: https://medium.com/openvino-toolkit/openvino-lands-in-llama-cpp-run-gguf-models-on-intel-cpu-gpu-and-npu-d6fca1d633e8
    - linux
        - https://ecorbari.medium.com/running-local-llms-on-ubuntu-with-nvidia-gpu-using-llama-cpp-2ec2e010c040


### Install OpenVino
- https://docs.openvino.ai/2026/get-started/install-openvino/install-openvino-archive-windows.html
    - main
        - https://storage.openvinotoolkit.org/repositories/openvino/packages?sort_by=NEW2OLD
        - https://storage.openvinotoolkit.org/repositories/openvino/packages/2026.5.1/windows/
    - backup
        - https://www.intel.com/content/www/us/en/download/753640/intel-distribution-of-openvino-toolkit.html
        - https://github.com/openvinotoolkit/openvino/releases
- https://github.com/ggml-org/llama.cpp/blob/master/docs/backend/OPENVINO.md
```bash

git clone https://github.com/microsoft/vcpkg.git
call vcpkg\bootstrap-vcpkg.bat
vcpkg\vcpkg.exe install curl:x64-windows  # optional: if you already have curl, good
.\vcpkg\vcpkg install opencl

# download/extract
curl -L https://storage.openvinotoolkit.org/repositories/openvino/packages/2026.5.1/windows/openvino_toolkit_windows_2026.5.1.23908.ab249a03430_x86_64.zip --output openvino_2026.5.1.zip
tar -xf openvino_2026.5.1.zip
ren openvino_toolkit_windows_2026.5.1.23908.ab249a03430_x86_64 openvino_2026.5.1

mkdir "C:\Intel\OpenVino-2026.5.1"
move openvino_2026.5.1 "C:\Intel\OpenVino-2026.5.1"
cd "C:\Intel\OpenVino-2026.5.1"

python -m pip install -r .\python\requirements.txt  # optional
```


### Windows
- open powershell
```powershell
winget source update --accept-package-agreements --accept-source-agreements
winget install Ninja-build.Ninja  # may be optional

# overall sourced from https://github.com/py-sandy/llama.cpp-windows-builder
# install CUDA sdk 12.8.0 (13 is bricked in some ways)
winget install --id Nvidia.CUDA --version "12.8.0" --accept-package-agreements --accept-source-agreements

# download source for build tools / bootstrappers
mkdir build
mkdir repos
cd repos
git clone https://github.com/microsoft/vcpkg.git
:: get some windows build tools
".\vcpkg\bootstrap-vcpkg.bat"
.\vcpkg\vcpkg.exe install curl:x64-windows  # optional: if you already have curl, good
.\vcpkg\vcpkg install opencl:x64-windows

:: Optional: integrate vcpkg with Visual Studio and CMake
.\vcpkg\vcpkg integrate install

git clone https://github.com/ggml-org/llama.cpp.git
```
- launch CMD
```batch

:: install these common things first
cd ./repos
ai\frameworks\llama-cpp\llama-cli-install-common.cmd

:: CUDA specific quirks, ONLY CUDA
ai\frameworks\llama-cpp\llama-cli-install-cuda.cmd

:: OpenVino specific quirks, ONLY OpenVino
ai\frameworks\llama-cpp\llama-cli-install-openvino.cmd


```
- exit to get back to powershell
```powershell
New-Item /bin -ErrorAction SilentlyContinue
Copy-Item "./build/bin/*" -Destination "/bin/"

# dump openvino dlls into bin as well
Copy-Item "C:\Intel\OpenVino-2026.5.1\runtime\bin\intel64\Release\*" -Destination "C:\bin\" -Force
Copy-Item "C:\Intel\OpenVino-2026.5.1\runtime\3rdparty\tbb\bin\*.dll" -Destination "C:\bin\" -Force
Copy-Item "C:\Users\chris\repos\vcpkg\installed\x64-windows\bin\*.dll" -Destination "C:\bin\" -Force


# reminder to add this new llama-cli to the PATH

# remove WITHOUT admin privileges
winget remove llama.cpp --accept-source-agreements
```


# WARNING: confirm that GPU shows up, NPU option
```batch
set GGML_OPENVINO_DEVICE=NPU

llama-cli --list-devices
```

## llama-cli
- [2-core CPU + 8GB DDR2](https://github.com/ggml-org/llama.cpp/discussions/21136) / [gist](https://gist.github.com/0ut0flin3/a64a97d31eb3d0e9261f54206c3bacf3)
```bash
llama-cli \
    -m path/to/your-model.gguf      \
    -t 8                            \  # physical cores
    --n-gpu-layers 0                \  # layers offloaded to GPU
    -n 256                          \  # number of tokens to generate
    --ctx-size 4096                 \ # default 512?
    -p "Your prompt here"           \

# other args to keep in mind
--reasoning off `
--chat-template-kwargs '{\"enable_thinking\": false}' `  # WARNING: MUST USE THIS ESCAPE
--single-turn `
--simple-io `
```


## llama-server
- [chat-app](http://localhost:8080)
- [chat-api](http://localhost:8080/v1/chat/completions)


```powershell
llama-server `
    -m downloads/models/Llama-3.2-1B-Instruct-UD-Q8_K_XL.gguf `
    --port 8080
```

```bash
curl -s --request POST \
    --url http://localhost:8080/completion \
    --header "Content-Type: application/json" \
    --data '{"prompt": "Building a website can be done in 10 simple steps:","n_predict": 128}' \
    | python3 -m json.tool
```

## Multi-Modal (images, audio etc)
- WARNING: as of 2026-04-21, the only way to use multi-modal is llama-server
```bash
llama-server.exe `
    -m "downloads/models/gemma-4-31B-it-UD-Q5_K_XL.gguf" `
    --mmproj "Downloads/models/mmproj/mmproj-F16_gemma-4-31B-it-GGUF.gguf"
```
- if [model](https://huggingface.co/unsloth/gemma-4-31B-it-GGUF/resolve/main/gemma-4-31B-it-UD-Q5_K_XL.gguf?download=true), then [mmproj](https://huggingface.co/unsloth/gemma-4-31B-it-GGUF/resolve/main/mmproj-F16.gguf?download=true) and I just renamed it
- documentation
    - https://github.com/ggml-org/llama.cpp/blob/master/docs/multimodal.md
    - https://github.com/ggml-org/llama.cpp/blob/master/tools/mtmd/README.md
