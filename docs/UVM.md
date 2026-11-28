# UVM with Vivado xsim

The `templates/systemverilog-uvm` Makefile can link the **precompiled UVM 1.2
library that ships with Vivado**. You don't need to download or compile UVM separately.

UVM is **off by default**. Turn it on per command with `UVM=1`:

```powershell
make sim UVM=1
make simwave UVM=1 UVM_TEST=counter_test
make run UVM=1 UVM_TEST=counter_test UVM_VERBOSITY=UVM_HIGH   # re-run without recompiling
```

## What `UVM=1` changes

| Stage | Without UVM | With `UVM=1` |
|---|---|---|
| `xvlog` | `-sv` | `-sv -i "<Vivado>/data/system_verilog/uvm-1.2/src"`, so that `` `include "uvm_macros.svh" `` resolves |
| `xelab` | `--debug typical --snapshot <TOP>_snap` | … plus `-L uvm` (link the precompiled library) |
| `xsim` | `--runall -nolog` | … plus `--testplusarg UVM_TESTNAME=<UVM_TEST>` (only if `UVM_TEST` is given) and `--testplusarg UVM_VERBOSITY=<UVM_VERBOSITY>` |

Variables:

| Variable | Default | Meaning |
|---|---|---|
| `UVM` | `0` | `1` enables everything above |
| `UVM_TEST` | *(empty)* | Test class name. If empty, whatever `run_test("...")` names in your testbench is used |
| `UVM_VERBOSITY` | `UVM_MEDIUM` | `UVM_NONE` / `LOW` / `MEDIUM` / `HIGH` / `FULL` / `DEBUG` |
| `UVM_VERSION` | `uvm-1.2` | Folder name under `Vivado/data/system_verilog/` |
| `XILINX_VIVADO` | from the environment, or derived from `where vivado` | Vivado install root |

## Locating Vivado (`XILINX_VIVADO`)

The Makefile needs the Vivado install root to build the include path. In order:

1. If the `XILINX_VIVADO` environment variable is set, it is used. It is set if you
   added it in [SETUP step 2](SETUP.md#2-put-vivado-on-path), or ran
   `C:\AMDDesignTools\2025.2\Vivado\settings64.bat` in that terminal.
2. Otherwise the Makefile runs `where vivado` and strips `\bin\vivado.bat` from the result.
3. If both fail, `make` stops with:
   `Could not resolve XILINX_VIVADO. Run Vivado's settings64.bat first, or pass XILINX_VIVADO=<path> ...`

Override it for one run:

```powershell
make sim UVM=1 XILINX_VIVADO=C:/AMDDesignTools/2025.2/Vivado
```

Check that the include folder exists (the name differs between Vivado releases):

```powershell
dir C:\AMDDesignTools\2025.2\Vivado\data\system_verilog
```

If you see `uvm_1.2` (underscore) instead of `uvm-1.2`, pass `UVM_VERSION=uvm_1.2`.

## Project layout for UVM

The Makefile compiles **every `.v` and `.sv` file in `sim/`**, but it does **not**
glob `.svh`. Auto-detection of `TOP` only works when `sim/` contains exactly one file.
Two layouts work well:

**A. One top file that `include`s the class files (recommended)**

```
sim/
├── counter_tb.sv          <- the only .sv in sim/: module counter_tb
└── uvm/                   <- not globbed by the Makefile
    ├── counter_if.svh
    ├── counter_seq_item.svh
    ├── counter_driver.svh
    ├── counter_monitor.svh
    ├── counter_env.svh
    └── counter_test.svh
```

```systemverilog
// sim/counter_tb.sv
`include "uvm_macros.svh"
import uvm_pkg::*;

`include "uvm/counter_seq_item.svh"
`include "uvm/counter_driver.svh"
// ...
module counter_tb;
  // ...
  initial run_test("counter_test");
endmodule
```

xvlog resolves `` `include `` relative to the file that contains it, so `TOP` is
auto-detected as `counter_tb`.

**B. Several `.sv` files in `sim/`**

Packages, interfaces and the top module are all `.sv` files. This works, but auto-detection
gives up, so always pass `TOP`:

```powershell
make sim UVM=1 TOP=counter_tb
```

xvlog compiles files in the order `make` lists them (alphabetical within `src/`, then
`sim/`). If a package must be compiled before the files that import it, name it so it sorts
first (e.g. `a_counter_pkg.sv`), or use layout A.

## Example

[`examples/uvm_counter`](../examples/uvm_counter) is a complete, single-file UVM
testbench (sequence item → sequence → driver → monitor → scoreboard → env → test)
for a 4-bit counter:

```powershell
cd examples\uvm_counter
make sim UVM=1
make simwave UVM=1 UVM_VERBOSITY=UVM_HIGH
```

## Waveforms with UVM

`$dumpfile` / `$dumpvars` still work in the top module, but they only record
module-level signals (DUT ports, interface signals), not class objects.
That is usually what you want to see. For transaction-level debugging, use
`` `uvm_info `` with `UVM_VERBOSITY=UVM_HIGH`.
