# Vivado-VSCode-Flow

**VS Code + Vivado xsim environment for Verilog & SystemVerilog (Windows)**

A lightweight, Makefile-driven setup for writing, linting, simulating and
viewing Verilog / SystemVerilog (including UVM) designs inside **VS Code**,
using the free simulator that ships with **AMD Vivado** (`xvlog` / `xelab` / `xsim`).

No Vivado project files, no GUI clicking: drop your RTL into `src/`, your
testbench into `sim/`, press **Ctrl+Shift+B**, and the waveform opens in VS Code.

```
make sim        # compile + elaborate + run
make simwave    # ...and open the waveform in VS Code
make schematic  # RTL schematic in Vivado
make clean
```

---

## What's in this repo

| Path | What it is |
|---|---|
| [`templates/verilog/`](templates/verilog) | Project template for plain Verilog (`.v`, mixed `.sv` allowed) |
| [`templates/systemverilog-uvm/`](templates/systemverilog-uvm) | Project template for SystemVerilog with optional **UVM 1.2** (`make sim UVM=1`) |
| [`examples/full_adder/`](examples/full_adder) | Minimal Verilog example (RTL + self-checking TB + VCD dump) |
| [`examples/uvm_counter/`](examples/uvm_counter) | Minimal SystemVerilog + UVM example |
| [`tools/setup_env.ps1`](tools/setup_env.ps1) | One-time Windows setup: PATH, `XILINX_VIVADO`, VS Code extensions, and checks |
| [`tools/new_project.ps1`](tools/new_project.ps1) | PowerShell script that scaffolds a new project from a template |
| [`docs/SETUP.md`](docs/SETUP.md) | **Step-by-step environment setup** (start here) |
| [`docs/WINDOWS_ENV.md`](docs/WINDOWS_ENV.md) | Every Windows `PATH` entry and environment variable, how to set and verify them |
| [`docs/EXTENSIONS.md`](docs/EXTENSIONS.md) | Every VS Code extension (required / recommended / optional) and supporting tool |
| [`docs/FOLDER_STRUCTURE.md`](docs/FOLDER_STRUCTURE.md) | Repo layout, project layout rules, generated files |
| [`docs/UVM.md`](docs/UVM.md) | Using the UVM flow |
| [`docs/TEROSHDL.md`](docs/TEROSHDL.md) | Optional TerosHDL setup and its known quirks |
| [`docs/TROUBLESHOOTING.md`](docs/TROUBLESHOOTING.md) | Every error hit while building this, and the fix |

Each template contains:

```
<project>/
├── Makefile               # the whole flow
├── .vscode/
│   ├── settings.json      # xvlog linting, file associations, tab rules
│   ├── tasks.json         # Ctrl+Shift+B -> make simwave
│   └── extensions.json    # recommended VS Code extensions
├── scripts/
│   └── schematic.tcl      # used by `make schematic`
├── src/                   # RTL  (one module per file, file name = module name)
└── sim/                   # testbench(es)
```

Rules (file name = module name, one file per folder for auto-detection, what
`make clean` deletes) are in **[docs/FOLDER_STRUCTURE.md](docs/FOLDER_STRUCTURE.md)**.

---

## Quick start

1. Follow **[docs/SETUP.md](docs/SETUP.md)** once (install Vivado, GNU Make and VS Code), then let the
   script set the environment variables and install the extensions:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\tools\setup_env.ps1
   ```
   Details: [WINDOWS_ENV.md](docs/WINDOWS_ENV.md) · [EXTENSIONS.md](docs/EXTENSIONS.md)
2. Create a project:
   ```powershell
   .\tools\new_project.ps1 -Name my_alu                  # Verilog template
   .\tools\new_project.ps1 -Name my_fifo -Template sv    # SystemVerilog/UVM template
   ```
   …or just copy a folder from `templates/`.
3. Put `my_alu.v` in `src/` and `my_alu_tb.v` in `sim/`. In the testbench:
   ```verilog
   initial begin
       $dumpfile("wave.vcd");
       $dumpvars(0, my_alu_tb);
   end
   ```
4. Open the folder in VS Code and press **Ctrl+Shift+B** (runs `make simwave`).

## Makefile reference

| Target | Action |
|---|---|
| `make` / `make all` / `make sim` | `xvlog` → `xelab` → `xsim --runall` |
| `make simwave` | `sim`, then open the newest `.vcd` in VS Code |
| `make compile` / `elaborate` / `run` | individual steps |
| `make wave` | open the newest `.vcd` in the current folder |
| `make schematic` | elaborate RTL in Vivado (`synth_design -rtl`) and show the schematic |
| `make clean` | delete `xsim.dir`, `.Xil`, logs, `.vcd`, etc. |

| Variable | Default | Meaning |
|---|---|---|
| `TOP` | auto (single file in `sim/`) | testbench top module |
| `RTL_TOP` | auto (single file in `src/`) | design top, used by `schematic` |
| `UVM` *(SV template)* | `0` | `1` = link Vivado's precompiled UVM |
| `UVM_TEST` *(SV template)* | empty | passed as `+UVM_TESTNAME=` |
| `UVM_VERBOSITY` *(SV template)* | `UVM_MEDIUM` | passed as `+UVM_VERBOSITY=` |
| `UVM_VERSION` *(SV template)* | `uvm-1.2` | folder under `Vivado/data/system_verilog/` |
| `VIVADO_PART` *(env var)* | `xc7a100tcsg324-1` | FPGA part for `make schematic` |

Auto-detection needs exactly one file in `sim/` (and `src/` for the
schematic) **and the file name must equal the module name**. With more files:

```
make sim TOP=alu_tb
make schematic RTL_TOP=alu_top
```

## Tested with

- Windows 11, AMD Vivado 2025.2 (`C:\AMDDesignTools\2025.2\Vivado`)
- GNU Make 4.x (via winget / MSYS2 / Chocolatey)
- VS Code with *Verilog-HDL/SystemVerilog/Bluespec SystemVerilog* (mshr-h) and *Surfer* / *VaporView*

The Makefiles use `cmd.exe` commands (`rd`, `del`, `for /f`, `where`) and are
Windows-only as written.

## Companion extension

For an interactive, simulatable circuit diagram of any `.v`/`.sv` file right inside VS Code, install
**[DigitalJS Schematic Viewer](https://marketplace.visualstudio.com/items?itemName=VENOMNBB.digitaljs-schematic-viewer)** (`VENOMNBB.digitaljs-schematic-viewer`):

```powershell
code --install-extension VENOMNBB.digitaljs-schematic-viewer
```

It's listed in every template's `.vscode/extensions.json`, and `tools\setup_env.ps1` installs it.
See [docs/EXTENSIONS.md](docs/EXTENSIONS.md#digitaljs-schematic-viewer).

## License

[MIT](LICENSE) © VENOMNBB
