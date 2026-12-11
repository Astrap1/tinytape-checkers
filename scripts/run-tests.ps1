$ErrorActionPreference = 'Stop'
$taskRoot = Split-Path $PSScriptRoot -Parent
Push-Location $taskRoot
try {
    # Avoid Windows error-dialog popups if a portable tool is incomplete.
    if (-not ('TinyTapeRuntimeErrorMode' -as [type])) {
        Add-Type -TypeDefinition 'using System.Runtime.InteropServices; public static class TinyTapeRuntimeErrorMode { [DllImport("kernel32.dll")] public static extern uint SetErrorMode(uint mode); }'
    }
    $taskPreviousMode = [TinyTapeRuntimeErrorMode]::SetErrorMode(0x8003)
    $taskIverilog = Join-Path $taskRoot '.tools/ucrt64/bin/iverilog.exe'
    $taskVvp = Join-Path $taskRoot '.tools/ucrt64/bin/vvp.exe'
    if (-not (Test-Path -LiteralPath $taskIverilog)) {
        $taskIverilog = (Get-Command iverilog -ErrorAction Stop).Source
        $taskVvp = (Get-Command vvp -ErrorAction Stop).Source
    }
    New-Item -ItemType Directory -Path build -Force | Out-Null
    & $taskIverilog -g2012 -Wall -s checkers_tb -o build/checkers.vvp src/project.v src/hvsync_generator.v test/checkers_tb.v
    if ($LASTEXITCODE -ne 0) { throw 'Verilog compilation failed' }
    & $taskVvp build/checkers.vvp
    if ($LASTEXITCODE -ne 0) { throw 'RTL simulation failed' }
} finally {
    if ($null -ne $taskPreviousMode) { [TinyTapeRuntimeErrorMode]::SetErrorMode($taskPreviousMode) | Out-Null }
    Pop-Location
}
