<#
.SYNOPSIS
    One-time Windows setup for the VS Code + Vivado xsim HDL environment.

.DESCRIPTION
    - Adds Vivado\bin (and the VS Code bin folder, if found) to the *User* PATH
    - Sets XILINX_VIVADO (and optionally VIVADO_PART) as *User* variables
    - Warns about sh.exe on PATH (it breaks the cmd.exe-based Makefiles)
    - Installs the VS Code extensions (mshr-h, Surfer, VaporView, DigitalJS Schematic Viewer;
      optional TerosHDL)
    - Prints a verification report

    It is safe to run more than once: existing entries are left alone.
    No administrator rights needed, because only User variables are changed.

.PARAMETER VivadoRoot
    Vivado install folder (the one that contains bin\ and data\).

.PARAMETER VivadoPart
    Optional default FPGA part for `make schematic` (sets VIVADO_PART).

.PARAMETER WithTerosHDL
    Also install the TerosHDL extension and its Python packages (vunit-hdl, edalize).

.PARAMETER SkipExtensions
    Don't install VS Code extensions.

.PARAMETER CheckOnly
    Change nothing; just print the verification report.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\tools\setup_env.ps1

.EXAMPLE
    .\tools\setup_env.ps1 -VivadoRoot "D:\Xilinx\2025.2\Vivado" -VivadoPart xc7a35tcpg236-1 -WithTerosHDL
#>
[CmdletBinding()]
param(
    [string]$VivadoRoot = 'C:\AMDDesignTools\2025.2\Vivado',
    [string]$VivadoPart,
    [switch]$WithTerosHDL,
    [switch]$SkipExtensions,
    [switch]$CheckOnly
)

$ErrorActionPreference = 'Stop'

function Write-Ok($m)   { Write-Host "  [ OK ] $m" -ForegroundColor Green }
function Write-Warn($m) { Write-Host "  [WARN] $m" -ForegroundColor Yellow }
function Write-Bad($m)  { Write-Host "  [FAIL] $m" -ForegroundColor Red }
function Write-Step($m) { Write-Host "`n== $m ==" -ForegroundColor Cyan }

function Add-UserPath([string]$dir) {
    $cur   = [Environment]::GetEnvironmentVariable('Path', 'User')
    $parts = @($cur -split ';' | Where-Object { $_ -ne '' })
    $norm  = $parts | ForEach-Object { $_.TrimEnd('\').ToLowerInvariant() }
    if ($norm -contains $dir.TrimEnd('\').ToLowerInvariant()) {
        Write-Ok "PATH already has $dir"
    } else {
        [Environment]::SetEnvironmentVariable('Path', (($parts + $dir) -join ';'), 'User')
        Write-Ok "PATH += $dir"
    }
}

function Set-UserVar([string]$name, [string]$value) {
    $cur = [Environment]::GetEnvironmentVariable($name, 'User')
    if ($cur -eq $value) { Write-Ok "$name already = $value" }
    else {
        [Environment]::SetEnvironmentVariable($name, $value, 'User')
        $msg = "$name = $value"
        if ($cur) { $msg += "  (was: $cur)" }
        Write-Ok $msg
    }
}

function Update-SessionEnv {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
                [Environment]::GetEnvironmentVariable('Path', 'User')
    foreach ($v in 'XILINX_VIVADO', 'VIVADO_PART') {
        $val = [Environment]::GetEnvironmentVariable($v, 'User')
        if ($val) { Set-Item "env:$v" $val }
    }
}

# --------------------------------------------------------------------------
if (-not $CheckOnly) {

    Write-Step 'Vivado'
    $vivBin = Join-Path $VivadoRoot 'bin'
    if (-not (Test-Path (Join-Path $vivBin 'xvlog.bat'))) {
        Write-Bad "xvlog.bat not found in $vivBin"
        Write-Host '         Pass the right folder:  -VivadoRoot "<...>\Vivado"' -ForegroundColor Yellow
        exit 1
    }
    Add-UserPath $vivBin
    Set-UserVar 'XILINX_VIVADO' $VivadoRoot
    if ($VivadoPart) { Set-UserVar 'VIVADO_PART' $VivadoPart }

    Write-Step 'VS Code CLI'
    $codeBins = @(
        "$env:LOCALAPPDATA\Programs\Microsoft VS Code\bin",
        "$env:ProgramFiles\Microsoft VS Code\bin"
    ) | Where-Object { Test-Path (Join-Path $_ 'code.cmd') }
    if ($codeBins) { Add-UserPath $codeBins[0] }
    else { Write-Warn 'VS Code not found in the default locations; install it with "Add to PATH" ticked.' }

    Write-Step 'GNU Make'
    if (Get-Command make -ErrorAction SilentlyContinue) {
        Write-Ok 'make found'
    } elseif (Get-Command winget -ErrorAction SilentlyContinue) {
        Write-Host '  make not found, installing with winget (ezwinports.make)...'
        winget install --id ezwinports.make -e --accept-source-agreements --accept-package-agreements
    } else {
        Write-Warn 'make not found and winget unavailable. Install GNU Make manually (see docs/WINDOWS_ENV.md).'
    }

    Update-SessionEnv

    if (-not $SkipExtensions) {
        Write-Step 'VS Code extensions'
        if (Get-Command code -ErrorAction SilentlyContinue) {
            $exts = @('mshr-h.veriloghdl', 'surfer-project.surfer', 'lramseyer.vaporview',
                      'VENOMNBB.digitaljs-schematic-viewer')
            if ($WithTerosHDL) { $exts += 'teros-technology.teroshdl' }
            $installed = @(code --list-extensions) | ForEach-Object { $_.ToLowerInvariant() }
            foreach ($e in $exts) {
                if ($installed -contains $e.ToLowerInvariant()) { Write-Ok "$e already installed" }
                else { code --install-extension $e --force | Out-Null; Write-Ok "installed $e" }
            }
        } else {
            Write-Warn "'code' not on PATH yet; reopen PowerShell and re-run, or install the extensions manually."
        }

        if ($WithTerosHDL) {
            Write-Step 'TerosHDL Python packages'
            if (Get-Command py -ErrorAction SilentlyContinue) {
                py -3 -m pip install --upgrade vunit-hdl edalize
                $pyExe = (py -3 -c "import sys; print(sys.executable)")
                Write-Ok "Set TerosHDL -> General -> Python3 path to: $pyExe"
            } else {
                Write-Warn "Python launcher 'py' not found. Install Python 3 (winget install Python.Python.3.13)."
            }
        }
    }
}

# --------------------------------------------------------------------------
Write-Step 'Verification'
Update-SessionEnv
$allOk = $true
foreach ($t in 'xvlog', 'xelab', 'xsim', 'vivado', 'make', 'code') {
    $cmd = Get-Command $t -ErrorAction SilentlyContinue
    if ($cmd) { Write-Ok ('{0,-7} {1}' -f $t, $cmd.Source) }
    else      { Write-Bad "$t not found on PATH"; $allOk = $false }
}

if ($env:XILINX_VIVADO) {
    $uvm = Join-Path $env:XILINX_VIVADO 'data\system_verilog\uvm-1.2'
    if (Test-Path $uvm) { Write-Ok "XILINX_VIVADO = $env:XILINX_VIVADO (UVM 1.2 found)" }
    else { Write-Warn "XILINX_VIVADO = $env:XILINX_VIVADO but $uvm is missing" }
} else {
    Write-Warn 'XILINX_VIVADO not set (the SV Makefile will try to derive it from `where vivado`)'
}

if ($env:VIVADO_PART) { Write-Ok "VIVADO_PART = $env:VIVADO_PART" }
else { Write-Ok 'VIVADO_PART not set (make schematic uses xc7a100tcsg324-1)' }

$sh = Get-Command sh -ErrorAction SilentlyContinue
if ($sh) {
    Write-Bad "sh.exe on PATH: $($sh.Source)"
    Write-Host '         GNU Make will use it and the cmd.exe recipes (rd/del/for /f) will fail.' -ForegroundColor Yellow
    Write-Host '         Remove that folder from PATH, or run make with SHELL=cmd.exe' -ForegroundColor Yellow
    $allOk = $false
} else {
    Write-Ok 'no sh.exe on PATH'
}

Write-Host ''
if ($allOk) {
    Write-Host 'All good. Close and reopen VS Code and all terminals so they pick up the new environment.' -ForegroundColor Green
} else {
    Write-Host 'Some checks failed; see docs/WINDOWS_ENV.md. Reopen the terminal first if you just installed something.' -ForegroundColor Yellow
}
