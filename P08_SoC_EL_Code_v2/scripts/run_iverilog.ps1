$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$buildDir = Join-Path $projectRoot 'build'
$rtl = Join-Path $projectRoot 'rtl/soc_ip_secure_wrapper.sv'
$tb = Join-Path $projectRoot 'tb/tb_soc_ip_secure_wrapper.sv'

if (-not (Get-Command iverilog -ErrorAction SilentlyContinue)) {
    throw 'iverilog was not found. Install Icarus Verilog and add it to PATH.'
}
if (-not (Get-Command vvp -ErrorAction SilentlyContinue)) {
    throw 'vvp was not found. Install Icarus Verilog and add it to PATH.'
}

New-Item -ItemType Directory -Force -Path $buildDir | Out-Null
$image = Join-Path $buildDir 'soc_security_tb.vvp'
$compileLog = Join-Path $buildDir 'compile.log'
$simulationLog = Join-Path $buildDir 'simulation.log'
$compileOut = Join-Path $buildDir 'compile.stdout.tmp'
$compileErr = Join-Path $buildDir 'compile.stderr.tmp'
$simulationOut = Join-Path $buildDir 'simulation.stdout.tmp'
$simulationErr = Join-Path $buildDir 'simulation.stderr.tmp'

$iverilogPath = (Get-Command iverilog).Source
$compileArgs = '-g2012 -DNO_SVA -s tb_soc_ip_secure_wrapper -o "' + $image + '" "' + $rtl + '" "' + $tb + '"'
$compile = Start-Process -FilePath $iverilogPath -ArgumentList $compileArgs -NoNewWindow -Wait -PassThru -RedirectStandardOutput $compileOut -RedirectStandardError $compileErr
$compileExitCode = $compile.ExitCode
$newline = [Environment]::NewLine
$compileText = "Tool: $iverilogPath" + $newline + "Arguments: $compileArgs" + $newline + "Exit code: $compileExitCode" + $newline +
    (Get-Content -LiteralPath $compileOut -Raw -ErrorAction SilentlyContinue) +
    (Get-Content -LiteralPath $compileErr -Raw -ErrorAction SilentlyContinue)
Set-Content -LiteralPath $compileLog -Value $compileText -NoNewline
if ($compileExitCode -ne 0) {
    throw "iverilog failed with exit code $compileExitCode; see $compileLog"
}

$vvpPath = (Get-Command vvp).Source
$simulationArgs = '"' + $image + '"'
$simulation = Start-Process -FilePath $vvpPath -ArgumentList $simulationArgs -NoNewWindow -Wait -PassThru -RedirectStandardOutput $simulationOut -RedirectStandardError $simulationErr
$simulationExitCode = $simulation.ExitCode
$simulationText = "Tool: $vvpPath" + $newline + "Arguments: $simulationArgs" + $newline + "Exit code: $simulationExitCode" + $newline +
    (Get-Content -LiteralPath $simulationOut -Raw -ErrorAction SilentlyContinue) +
    (Get-Content -LiteralPath $simulationErr -Raw -ErrorAction SilentlyContinue)
Set-Content -LiteralPath $simulationLog -Value $simulationText -NoNewline
if ($simulationExitCode -ne 0) {
    throw "simulation failed with exit code $simulationExitCode; see $simulationLog"
}
Write-Host "Compile log: $compileLog"
Write-Host "Simulation log: $simulationLog"
