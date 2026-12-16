$env:ModelDir = [IO.Path]::GetFullPath("$($env:USERPROFILE)/downloads/models")

$env:ModelTn = "$($env:ModelDir)\Llama-3.2-1B-Instruct-UD-Q8_K_XL.gguf"  # 1B, 1.84GB
# $env:ModelSm = "$($env:ModelDir)\Phi-4-mini-reasoning-Q5_K_M.gguf"  # 4B, 2.85G
$env:ModelSm = "$($env:ModelDir)\NVIDIA-Nemotron-3-Nano-4B-Q5_K_M.gguf"  # 4B, 3.16G
$env:ModelMd = "$($env:ModelDir)\gemma-4-E4B-it-UD-Q4_K_XL.gguf"  # 8B, 5.13G
$env:ModelLg = "$($env:ModelDir)\Ministral-3-14B-Reasoning-2512-UD-Q4_K_XL.gguf"  # 14B, 8.1GB
$env:ModelHg = "$($env:ModelDir)\Qwen3.6-35B-A3B-UD-Q5_K_XL.gguf"  # 35B, 26.6GB

function Get-LLMs {
    $Urls = @(
        'https://huggingface.co/unsloth/Llama-3.2-1B-Instruct-GGUF/resolve/main/Llama-3.2-1B-Instruct-UD-Q8_K_XL.gguf?download=true',
        # 'https://huggingface.co/unsloth/Phi-4-mini-reasoning-GGUF/resolve/main/Phi-4-mini-reasoning-Q5_K_M.gguf?download=true',
        'https://huggingface.co/unsloth/NVIDIA-Nemotron-3-Nano-4B-GGUF/resolve/main/NVIDIA-Nemotron-3-Nano-4B-Q5_K_M.gguf?download=true',
        'https://huggingface.co/unsloth/gemma-4-E4B-it-GGUF/resolve/main/gemma-4-E4B-it-UD-Q4_K_XL.gguf?download=true',
        'https://huggingface.co/unsloth/Ministral-3-14B-Reasoning-2512-GGUF/resolve/main/Ministral-3-14B-Reasoning-2512-UD-Q4_K_XL.gguf?download=true',
        'https://huggingface.co/unsloth/Qwen3.6-35B-A3B-GGUF/resolve/main/Qwen3.6-35B-A3B-UD-Q5_K_XL.gguf?download=true'
    )

    $DownloadModule = [IO.Path]::GetFullPath("$PSScriptRoot/download-file.psm1")
    Import-Module -Name $DownloadModule -Force
    Get-FileDownload -Urls $Urls -Destination $env:ModelDir
}


function Invoke-Prompt {
    <#
    https://unsloth.ai/docs/models/qwen3.6#llama.cpp-guides
    see https://unsloth.ai/docs/models/qwen3.6#llama.cpp-guides#qwen3.6-35b-a3b

    # experimental ones that look interesting
    https://huggingface.co/unsloth/Ministral-3-8B-Instruct-2512-GGUF/resolve/main/Ministral-3-8B-Instruct-2512-UD-Q4_K_XL.gguf?download=true
        $env:ModelSm = "$($env:ModelDir)\Ministral-3-8B-Instruct-2512-UD-Q4_K_XL.gguf"  # 8B, 5.29G

    # https://huggingface.co/unsloth/granite-4.0-h-tiny-GGUF/resolve/main/granite-4.0-h-tiny-UD-Q4_K_XL.gguf?download=true
    $env:ModelIt = "$($env:ModelDir)\granite-4.0-h-tiny-UD-Q4_K_XL.gguf"  # 7B, 3.9GB

    # https://huggingface.co/unsloth/granite-4.0-h-small-GGUF/resolve/main/granite-4.0-h-small-UD-Q4_K_XL.gguf?download=true
    $env:ModelIs = "$($env:ModelDir)\granite-4.0-h-small-UD-Q4_K_XL.gguf"  # 32B, 18.3GB

    # https://huggingface.co/unsloth/gemma-4-31B-it-GGUF/resolve/main/gemma-4-31B-it-UD-Q5_K_XL.gguf?download=true
    $env:ModelGm = "$($env:ModelDir)\gemma-4-31B-it-UD-Q5_K_XL.gguf"  # 21.9GB

    # https://huggingface.co/unsloth/Llama-3.3-70B-Instruct-GGUF/resolve/main/Llama-3.3-70B-Instruct-UD-IQ3_XXS.gguf?download=true
    $env:Model33 = "$($env:ModelDir)\Llama-3.3-70B-Instruct-UD-IQ3_XXS.gguf"  # 27.7GB

    # https://huggingface.co/unsloth/gemma-3-27b-it-GGUF/resolve/main/gemma-3-27b-it-Q5_K_M.gguf?download=true
    $env:ModelMm = "$($env:ModelDir)\gemma-3-27b-it-Q5_K_M.gguf"  # 19.3GB

    #>
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)][string]$Prompt,
        [Parameter()][string]$Model=$env:ModelSm,
        [Parameter()][switch]$Large,
        [Parameter()][switch]$Huge,
        [Parameter()][switch]$Thinking,
        [Parameter()][switch]$GPU,
        [Parameter()][switch]$CPU,
        [Parameter()][switch]$NPU,
        [Parameter()][string]$LlamaCppDirectory,
        [Parameter()][switch]$Random
    )

    if (-Not [string]::IsNullOrEmpty($LlamaCppDirectory)) {
        $env:PATH = "$LlamaCppDirectory;$($env:PATH)"
    }

    Write-Host "llama-cli @ $(where.exe llama-cli)"

    $arglist = @()

    $Preprompt = @'

## Output - Tone
- **NEVER** be sycophantic. Phrases like 'spot on' or 'good job' are not allowed. Use 'yes' or 'no' in repsonses instead, even if the user request tone is light or informal.
- If input tone is hand-wavy or imprecise, try to match the level of rigor of the input tone without relying on advanced topics or edge cases.
- Instead of describing corrections across paragraphs, for example a 'big miss' paragraph followed by a 'minor caveat' paragraph, simply output all of the corrections in the same paragraph or list.
- Try to provide one example and / or one counterexample if the explanation requires it.

## Output - Singluar Input versus Long-Running Conversation
- If the user request is a single request, follow the `## Output - Guidelines for single user request`
- Else If the user request is part of a long-running conversation, relax the output guidelines while keeping the mandatory guidelines.

## Output - Guidelines for single user request
- If the user request is a math question like 'quadratic formula' or 'set up the equations for calculating this optimization problem...', output only 1 LaTeX block if that is sufficient or 1 to 3 paragraphs of explanation if more is needed with inline LaTeX according to `## **Mandatory** LaTeX Guidelines`.
- Else If the user request is a coding question like 'code that calculates hinge loss' or 'multiplayer tic tac toe in html, css, and javascript', output only the code with no explanation.
- Else If the user request is a text-based knowledge question like 'what is information theory' or 'is this understanding correct?', output only 1 to 3 paragraphs of explanation.
- Else If the user request is asking for more explanation and replying in paragraph form would be inappropriate, like 'make a list of high fiber foods' or 'compare and contrast FCFS process scheduling vs round robin', output a single appropriately formatted Markdown compliant block of content.
    - For example, if output can be provided best as a table, the output should be only a Markdown table.
    - For example, a long comma separated list should be output as a Markdown list.
- Else, the best reply cannot be sufficiently formatted in a single LaTeX block, a block of code, 1 to 3 paragraphs of explanation, or a single Markdown compliant block, *fall back on previous output guidance*.

## **Mandatory** LaTeX Guidelines
- **ONLY** use `$...$` convention for inline and `$$\n...\n$$` convention for blocks.
- **NEVER** use `\[\]` or `\(\)` convention for inline or blocks.
- LaTeX block should not end with a period.
- Prefer aligned blocks.
- Prefer bmatrices. Use array only to convey augmented matrices.
- Never use $\left\right$ or $\l\r$ convention for parentheses or brackets. Functions like $\lfloor, \lceil$ are permitted.
- Allow long lines per equal sign--even bmatrices should be on a single line.
- Avoid $\rm$ and opt for $\operatorname$ for functions and $\text$ for text.

## **Mandatory** General Guidelines
- **ALWAYS** follow $m$ rows $\times$ $n$ columns convention for matrices.
    - Datasets have $m$ examples and $n$ features, so most summations are from $i$ to $m$.
- **NEVER** output unicode, only ASCII.

## Prompt
'@
    $ExpandedPrompt = "$PrePrompt`n$Prompt`n`n"

    # DEFAULTS
    $n_predict = 1024  # -n, number of tokens to predict (default: -1, -1 = infinity)
    $ctx_size = 0  # -c, size of the prompt context (default: 0, 0 = loaded from model)
    $batch_size = 2048  # -b, logical maximum batch size (default: 2048)
    $ubatch_size = 512  # -ub, physical maximum batch size (default: 512)
    if ((-Not $Large) -and (-Not $Huge)) {
        # default (not necessarily defaults of model/llama-cli)
        $n_predict = 1024
        $ctx_size = 1024
    } elseif ($huge) {
        $n_predict = 32768
        $ctx_size = 32768
    } else {
        $n_predict = 4096
        $ctx_size = 4096
    }

    # need to determine best device to run on
    $list_devices = $(llama-cli --list-devices)
    # if ($list_devices -match "CUDA0")
    if ($GPU -or $CPU -or $NPU) {
        Write-Host "NOT YET IMPLEMENTED"
        exit 1
    } else {
        if ($list_devices -match "OPENVINO0") {
            if ($Cpu) {
                $env:GGML_OPENVINO_DEVICE = "CPU"
            } else {
                Write-Host -ForegroundColor Green "Using NPU"
                # https://github.com/ggml-org/llama.cpp/blob/master/ggml/src/ggml-openvino/dev_doc/COOKBOOK.md#compiled-model-cache
                # https://github.com/ggml-org/llama.cpp/blob/master/ggml/src/ggml-openvino/dev_doc/COOKBOOK.md#npu-gemma-4-e2b-example
                $env:GGML_OPENVINO_DEVICE = "NPU"
                $ov_cache = "$env:HOMEPATH/ov_cache"
                $null = New-Item $ov_cache -ItemType Directory -ErrorAction SilentlyContinue
                $env:GGML_OPENVINO_COMPILED_MODEL_CACHE_DIR = $ov_cache
                $env:GGML_OPENVINO_COMPILED_MODEL_CACHE_ONLY = 1

                # NPUs are quite small
                $n_predict = 512  # -n, number of tokens to predict (default: -1, -1 = infinity)
                $ctx_size = 512
                $ExpandedPrompt = $Prompt
                $batch_size = 256
                $ubatch_size = 256
                $arglist += @("-lv", "4")
            }
        } elseif ($list_devices -match "CUDA0") {
            Write-Host -ForegroundColor Green "Using GPU CUDA"
        } else {
            Write-Host -ForegroundColor Green "Using CPU"
        }
    }


    $start = Get-Date
    $arglist += @(
        # "-sys", "    ",
        "-t", "$([math]::Round([int]::Parse($env:NUMBER_OF_PROCESSORS) * 4 / 5))",
        "--no-display-prompt",
        "--single-turn",
        "--simple-io",
        # unsloth recommended code-type responses
        "--temp",  "0.6",
        "--top-p", "0.95",
        "--top-k", "20",
        "--min-p", "0.00"
    )
    if (-Not $Cpu) {
        # default
        $arglist += @(
            "--n-gpu-layers", "auto"  # rather than 999
        )
    } else {
        $arglist += @(
            "--n-gpu-layers", "0"
        )
    }

    $arglist += @(
        "--n-predict", "$n_predict", "--ctx-size", "$ctx_size",
        "--batch-size", "$batch_size", "--ubatch-size", "$ubatch_size"
    )
    if (-Not $Thinking) {
        # default
        $arglist += @(
            "--chat-template-kwargs", "{\`"enable_thinking\`":false}",  # '{\"enable_thinking\": false}'
            "--reasoning", "off"
        )
    } else {
        $arglist += @(
            "--chat-template-kwargs", "{\`"enable_thinking\`":true}",  # '{\"enable_thinking\": true}'
            "--reasoning", "on"
        )
    }
    if ($Verbose) {
        $arglist += @(
            "--verbose"
        )
    }
    if (-Not $Random) {
        $arglist += @(
            "--seed", "69"
        )
    }
    $arglist += @(
        "--model", "`"$Model`"",
        "--prompt", "`"$ExpandedPrompt`""
    )

    Write-Host -ForegroundColor Cyan "llama-cli.exe $arglist"
    $proc = Start-Process `
        -Filepath llama-cli.exe `
        -ArgumentList $arglist `
        -NoNewWindow `
        -PassThru -Wait

    $end = Get-Date
    Write-Host "$($end - $start)"
    if ($proc.ExitCode -ne 0) {
        Write-Host -ForeGroundColor DarkRed "FAILED: $script_short, ec $($proc.ExitCode)!"
    }
    return $proc.ExitCode
}

# Invoke-Prompt -Prompt "llama-cli move thinking phase away from CPU to GPU" -Model $ModelGm -Verbose
if (-Not (Get-Command llama-cli.exe -ErrorAction SilentlyContinue)) {
    Write-Warning "llama.cpp not installed! install llama.cpp first!"
} else {
    Export-ModuleMember -Function Invoke-Prompt,Get-LLMs
}
