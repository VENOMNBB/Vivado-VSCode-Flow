<#
.SYNOPSIS
    Scaffold a new Verilog or SystemVerilog/UVM project from this repo's templates.

.DESCRIPTION
    Copies templates/verilog (default) or templates/systemverilog-uvm into a new
    folder, including the hidden .vscode/ folder and scripts/schematic.tcl.
    Afterwards add your RTL to src/ and your testbench to sim/ (file name =
    module name) and run `make sim`.

.PARAMETER Name
    Name of the new project folder.

.PARAMETER Template
    verilog (default) or sv.

.PARAMETER Destination
    Parent folder for the new project. Defaults to the current directory.

.EXAMPLE
    .\tools\new_project.ps1 -Name my_alu

.EXAMPLE
    .\tools\new_project.ps1 -Name my_fifo -Template sv -Destination D:\Projects

.NOTES
    If script execution is blocked, run once per session:
        Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Name,

    [ValidateSet('verilog', 'sv')]
    [string]$Template = 'verilog',

    [string]$Destination = (Get-Location).Path
)

$ErrorActionPreference = 'Stop'

$repoRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
$templateDir = switch ($Template) {
    'verilog' { Join-Path $repoRoot 'templates\verilog' }
    'sv'      { Join-Path $repoRoot 'templates\systemverilog-uvm' }
}

if (-not (Test-Path $templateDir)) {
    throw "Template folder not found: $templateDir"
}

$target = Join-Path $Destination $Name
if (Test-Path $target) {
    throw "Destination already exists: $target"
}

New-Item -ItemType Directory -Path $target | Out-Null

# -Force is required so the hidden .vscode folder is included
Get-ChildItem -Path $templateDir -Force | ForEach-Object {
    Copy-Item -Path $_.FullName -Destination $target -Recurse -Force
}

# Remove placeholder files that only exist so git keeps the empty folders
Get-ChildItem -Path $target -Recurse -Force -Filter '.gitkeep' | Remove-Item -Force

Write-Host ""
Write-Host "Created $Template project: $target" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:"
Write-Host "  1. code `"$target`""
if ($Template -eq 'sv') {
    Write-Host "  2. Put your RTL in src\<module>.sv and your testbench in sim\<tb_module>.sv"
    Write-Host "  3. make sim            (plain SV)   or   make sim UVM=1   (UVM)"
} else {
    Write-Host "  2. Put your RTL in src\<module>.v and your testbench in sim\<tb_module>.v"
    Write-Host "  3. make simwave"
}
Write-Host ""
