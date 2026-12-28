<#
.SYNOPSIS
    Automated Windows verification flow: (optional MATLAB) -> (optional QuestaSim) -> Python golden check.

.PARAMETER RunMatlab
    Re-run the MATLAB golden reference script to regenerate tb/vectors/*.hex before simulation.

.PARAMETER MatlabScript
    MATLAB script inside ./matlab to execute when -RunMatlab is specified (default: ref_using_encode.m).

.PARAMETER WithCoverage
    Run sim/coverage.do instead of sim/run.do, copy cov_report.txt to reports/, and include coverage totals in the report.

.PARAMETER SkipSim
    Skip QuestaSim and run only verify_rtl.py against the existing sim/rtl_top_dump.hex and sim/sim.log.

.EXAMPLE
    .\scripts\run_verify.ps1
    # Reuses existing tb/vectors/*.hex, runs QuestaSim (run.do), and compares against MATLAB results.

.EXAMPLE
    .\scripts\run_verify.ps1 -RunMatlab -WithCoverage
    # Full flow including MATLAB vector regeneration and code/FSM/SVA coverage.

.EXAMPLE
    .\scripts\run_verify.ps1 -SkipSim
    # Re-runs only verify_rtl.py against the latest simulation outputs.
#>
[CmdletBinding()]
param(
    [switch]$RunMatlab,
    [string]$MatlabScript = "ref_using_encode.m",
    [switch]$WithCoverage,
    [switch]$SkipSim
)

$ErrorActionPreference = "Stop"

# Resolve paths relative to repo root (parent of scripts/)
$RootDir        = Split-Path -Parent $PSScriptRoot
$MatDir         = Join-Path $RootDir "matlab"
$SimDir         = Join-Path $RootDir "sim"
$VecDir         = Join-Path $RootDir "tb\vectors"
$RepDir         = Join-Path $RootDir "reports"
$ScrDir         = Join-Path $RootDir "scripts"
$TranscriptFile = Join-Path $RepDir "verify_transcript.log"

function Assert-ToolAvailable {
    param([string]$Name)
    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        throw "Required tool '$Name' was not found on PATH."
    }
}

function Write-Banner {
    param(
        [string]$Message,
        [string]$Color = "Cyan"
    )
    Write-Host $Message -ForegroundColor $Color
    Add-Content -Path $TranscriptFile -Value $Message -Encoding UTF8
}

function Invoke-Logged {
    param(
        [Parameter(Mandatory)][scriptblock]$Command
    )
    # Temporarily relax ErrorActionPreference so native stderr lines don't abort in PS 5.1.
    # Write directly to host + UTF-8 transcript so only the integer exit code is returned.
    $prevEAP = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        & $Command 2>&1 | ForEach-Object {
            $line = $_.ToString()
            Write-Host $line
            Add-Content -Path $TranscriptFile -Value $line -Encoding UTF8
        }
        $exitCode = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prevEAP
    }
    return [int]$exitCode
}

# Ensure output directories exist
foreach ($dir in @($SimDir, $VecDir, $RepDir)) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
}

# Initialize fresh transcript with run metadata
$RunTimestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$HeaderLines = @(
    "==========================================================",
    " AUTOMATED VERIFICATION TRANSCRIPT",
    " Timestamp    : $RunTimestamp",
    " RunMatlab    : $($RunMatlab.IsPresent) (Script: $MatlabScript)",
    " SkipSim      : $($SkipSim.IsPresent)",
    " WithCoverage : $($WithCoverage.IsPresent)",
    "=========================================================="
)
Set-Content -Path $TranscriptFile -Value $HeaderLines -Encoding UTF8
$HeaderLines | ForEach-Object { Write-Host $_ -ForegroundColor Cyan }

# Check required tools up front
if ($RunMatlab) { Assert-ToolAvailable "matlab" }
if (-not $SkipSim) { Assert-ToolAvailable "vsim" }
$PythonCmd = if (Get-Command "python3" -ErrorAction SilentlyContinue) { "python3" }
             elseif (Get-Command "python" -ErrorAction SilentlyContinue) { "python" }
             else { throw "Neither 'python3' nor 'python' was found on PATH." }

# -------------------------------------------------------------------------
# Step 1: MATLAB golden vector generation (optional)
# -------------------------------------------------------------------------
if ($RunMatlab) {
    $MatPath = Join-Path $MatDir $MatlabScript
    if (-not (Test-Path $MatPath)) {
        throw "MATLAB script not found: $MatPath"
    }

    Write-Banner ""
    Write-Banner "=========================================================="
    Write-Banner "[1/3] Running MATLAB golden model: $MatlabScript"
    Write-Banner "=========================================================="

    Get-ChildItem -Path $VecDir -Filter "*.hex" -ErrorAction SilentlyContinue | Remove-Item -Force

    Push-Location $MatDir
    try {
        $escapedScript = $MatlabScript.Replace("'", "''")
        $matExit = Invoke-Logged { & matlab -batch "run('$escapedScript')" }
        if ($matExit -ne 0) {
            throw "MATLAB failed with exit code $matExit."
        }
    } finally {
        Pop-Location
    }
} else {
    Write-Banner ""
    Write-Banner "==========================================================" "Yellow"
    Write-Banner "[1/3] Skipping MATLAB (reusing existing tb/vectors/*.hex)" "Yellow"
    Write-Banner "==========================================================" "Yellow"
}

# Verify required golden vector files exist before continuing
$requiredHex = @("tx_golden.hex", "err_masks_1b_2b.hex", "top_scenarios.hex")
foreach ($f in $requiredHex) {
    $p = Join-Path $VecDir $f
    if (-not (Test-Path $p)) {
        throw "Missing golden vector file: $p. Re-run with -RunMatlab to generate it."
    }
}

# -------------------------------------------------------------------------
# Step 2: QuestaSim headless simulation (optional with -SkipSim)
# -------------------------------------------------------------------------
$DumpFile = Join-Path $SimDir "rtl_top_dump.hex"
$LogFile  = Join-Path $SimDir "sim.log"
$CovDst   = Join-Path $RepDir "cov_report.txt"

if ($SkipSim) {
    Write-Banner ""
    Write-Banner "==========================================================" "Yellow"
    Write-Banner "[2/3] Skipping QuestaSim (reusing existing sim outputs)" "Yellow"
    Write-Banner "==========================================================" "Yellow"

    foreach ($p in @($DumpFile, $LogFile)) {
        if (-not (Test-Path $p)) {
            throw "Missing simulation artifact for -SkipSim: $p. Re-run without -SkipSim."
        }
    }
} else {
    $DoScript = if ($WithCoverage) { "coverage.do" } else { "run.do" }
    $DoPath   = Join-Path $SimDir $DoScript
    if (-not (Test-Path $DoPath)) {
        throw "QuestaSim script not found: $DoPath"
    }

    # Remove stale artifacts so an aborted simulation can never pass on old outputs
    $staleFiles = @($DumpFile, $LogFile)
    if ($WithCoverage) {
        $staleFiles += (Join-Path $SimDir "cov_report.txt")
        $staleFiles += (Join-Path $SimDir "cov.ucdb")
    }
    foreach ($sf in $staleFiles) {
        if (Test-Path $sf) {
            Remove-Item -Path $sf -Force
        }
    }

    Write-Banner ""
    Write-Banner "=========================================================="
    Write-Banner "[2/3] Running QuestaSim ($DoScript)"
    Write-Banner "=========================================================="

    Push-Location $SimDir
    try {
        $simExit = Invoke-Logged { & vsim -c -do "do $DoScript; quit -f" }
        if ($simExit -ne 0) {
            throw "QuestaSim failed with exit code $simExit."
        }
    } finally {
        Pop-Location
    }

    if ($WithCoverage) {
        $CovSrc = Join-Path $SimDir "cov_report.txt"
        if (Test-Path $CovSrc) {
            Copy-Item -Path $CovSrc -Destination $CovDst -Force
            Write-Banner "Copied coverage report -> reports\cov_report.txt" "Gray"
        } else {
            throw "Coverage mode enabled, but expected coverage report was not created: $CovSrc"
        }
    }
}

# -------------------------------------------------------------------------
# Step 3: Compare RTL dump & sim.log against MATLAB golden .hex files
# -------------------------------------------------------------------------
Write-Banner ""
Write-Banner "=========================================================="
Write-Banner "[3/3] Verifying RTL outputs against MATLAB golden vectors"
Write-Banner "=========================================================="

$VerifyPy   = Join-Path $ScrDir "verify_rtl.py"
$TxGolden   = Join-Path $VecDir "tx_golden.hex"
$Expected   = Join-Path $VecDir "top_scenarios.hex"
$ReportFile = Join-Path $RepDir "matlab_rtl_check.txt"

$verifyArgs = @(
    $VerifyPy,
    "--tx-golden", $TxGolden,
    "--expected",  $Expected,
    "--dump",      $DumpFile,
    "--log",       $LogFile,
    "--report",    $ReportFile
)
if ($WithCoverage) {
    $verifyArgs += @("--cov-report", $CovDst)
}

$pyExit = Invoke-Logged { & $PythonCmd @verifyArgs }

if ($pyExit -ne 0) {
    Write-Banner ""
    Write-Banner "==========================================================" "Red"
    Write-Banner " AUTOMATED MATLAB <-> RTL VERIFY: FAILED" "Red"
    Write-Banner " Report     : $ReportFile" "Red"
    Write-Banner " Transcript : $TranscriptFile" "Red"
    Write-Banner "==========================================================" "Red"
    exit $pyExit
}

Write-Banner ""
Write-Banner "==========================================================" "Green"
Write-Banner " AUTOMATED MATLAB <-> RTL VERIFY: PASSED" "Green"
Write-Banner " Report     : $ReportFile" "Green"
Write-Banner " Transcript : $TranscriptFile" "Green"
Write-Banner "==========================================================" "Green"
exit 0
