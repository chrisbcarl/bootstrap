$env:ModelDir = [IO.Path]::GetFullPath("$($env:USERPROFILE)/downloads/models")

$env:ModelTn = "$($env:ModelDir)\Llama-3.2-1B-Instruct-UD-Q8_K_XL.gguf"  # 1B, 1.84GB
$env:ModelSm = "$($env:ModelDir)\gemma-4-E4B-it-UD-Q4_K_XL.gguf"  # 8B, 5.13G
$env:ModelMd = "$($env:ModelDir)\Ministral-3-14B-Reasoning-2512-UD-Q4_K_XL.gguf"  # 14B, 8.1GB
$env:ModelLg = "$($env:ModelDir)\Qwen3.6-35B-A3B-UD-Q5_K_XL.gguf"  # 35B, 26.6GB

function Get-LLMs {
    $Urls = @(
        'https://huggingface.co/unsloth/Llama-3.2-1B-Instruct-GGUF/resolve/main/Llama-3.2-1B-Instruct-UD-Q8_K_XL.gguf?download=true',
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
        [Parameter()][switch]$Cpu,
        [Parameter()][switch]$Large,
        [Parameter()][switch]$Huge,
        [Parameter()][switch]$Thinking,
        [Parameter()][switch]$Random
    )
    $Preprompt = @'

## Output - Suggested Guidelines based on the `## Prompt` request

- If the `## Prompt` request is a math question like 'quadratic formula' or 'set up the equations for calculating this optimization problem...', output only a LaTeX block or 1 paragraph of explanation with inline LaTeX according to `## **Mandatory** LaTeX Guidelines`.
- Else If the `## Prompt` request is a coding question like 'code that calculates hinge loss' or 'multiplayer tic tac toe in html, css, and javascript', output only the code with no explanation.
- Else If the `## Prompt` request is a text-based knowledge question like 'what is information theory' or 'is this understanding correct?', output only 1 paragraph of explanation.
- Else If the `## Prompt` request is asking for more explanation like 'make a list of high fiber foods' or 'compare and contrast FCFS process scheduling vs round robin', output more content according to `## **Mandatory** General Guidelines`.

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

- Prefer Markdown compliant output unless it is in prose.
    - For example, a long comma separated list should be output as a Markdown list.
    - For example, if output can be provided best as a table, the output should be only a Markdown table.
- **ALWAYS** follow $m$ rows $\times$ $n$ columns convention for matrices.
    - Datasets have $m$ examples and $n$ features, so most summations are from $i$ to $m$.
- **NEVER** output unicode, only ASCII.

## Prompt
'@
    $ExpandedPrompt = "$PrePrompt`n$Prompt`n`n"

    $start = Get-Date
    $arglist = @(
        "-m", "`"$Model`"",
        # "-sys", "    ",
        "-p", "`"$ExpandedPrompt`"",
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
    if ((-Not $Large) -and (-Not $Huge)) {
        # default (not necessarily defaults of model/llama-cli)
        $arglist += @(
            "-n", "1024",
            "--ctx-size", "1024"
        )
    } elseif ($huge) {
        $arglist += @(
            "-n", "32768",
            "--ctx-size", "32768"
        )
    } else {
        $arglist += @(
            "-n", "4096",
            "--ctx-size", "4096"
        )
    }
    if (-Not $Thinking) {
        # default
        $arglist += @(
            "--chat-template-kwargs", "{\`"enable_thinking\`":false}",  # '{\"enable_thinking\": false}'
            "--reasoning", "off"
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
