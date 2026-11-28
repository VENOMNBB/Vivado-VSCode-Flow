# Folder structure

There are two layouts to understand:

1. **This repository**: where the templates, examples, docs and tools live.
2. **A project**: the folder you actually work in (created from a template),
   and the rules the Makefile expects it to follow.

---

## 1. Repository layout

```
Vivado-VSCode-Flow/
│
├── README.md                       Overview, quick start, Makefile reference
├── LICENSE                         MIT
├── .gitignore                      Ignores xsim/Vivado build output, waveforms, *.vsix
│
├── docs/
│   ├── SETUP.md                    Step-by-step setup (start here)
│   ├── WINDOWS_ENV.md              Every PATH entry and environment variable
│   ├── EXTENSIONS.md               Every VS Code extension and supporting tool
│   ├── FOLDER_STRUCTURE.md         This file
│   ├── UVM.md                      SystemVerilog + UVM flow
│   ├── TEROSHDL.md                 Optional TerosHDL setup and quirks
│   └── TROUBLESHOOTING.md          Errors and fixes
│
├── templates/                      Copy one of these to start a project
│   ├── verilog/                    Plain Verilog (.v; .sv also compiles)
│   │   ├── Makefile
│   │   ├── .vscode/
│   │   │   ├── settings.json
│   │   │   ├── tasks.json
│   │   │   └── extensions.json
│   │   ├── scripts/schematic.tcl
│   │   ├── src/.gitkeep
│   │   └── sim/.gitkeep
│   │
│   └── systemverilog-uvm/          SystemVerilog, optional UVM 1.2 (make sim UVM=1)
│       └── (same layout as verilog/)
│
├── examples/                       Ready-to-run projects built from the templates
│   ├── full_adder/                 Verilog: RTL + exhaustive self-checking TB
│   │   ├── Makefile, .vscode/, scripts/    (copied from templates/verilog)
│   │   ├── src/full_adder.v
│   │   ├── sim/full_adder_tb.v
│   │   └── README.md
│   └── uvm_counter/                SystemVerilog + UVM: 4-bit counter
│       ├── Makefile, .vscode/, scripts/    (copied from templates/systemverilog-uvm)
│       ├── src/counter.sv
│       ├── sim/counter_tb.sv
│       └── README.md
│
├── tools/
│   ├── setup_env.ps1               One-time Windows setup: PATH, variables, extensions, checks
│   └── new_project.ps1             Creates a new project from a template
│
└── extensions/
    └── digitaljs-online-vscode/    Small VS Code extension: DigitalJS Online in a side tab
        ├── package.json            Manifest (command: digitaljsOnline.open)
        ├── extension.js            Webview + "copy file to clipboard" logic
        ├── README.md
        ├── LICENSE
        └── .vscodeignore           Files left out of the .vsix
```

### What each top-level folder is for

| Folder | You edit it? | Purpose |
|---|---|---|
| `templates/` | Rarely. Only to change defaults for **future** projects. | The source of truth. `new_project.ps1` copies from here. |
| `examples/` | No. Run them to check your setup. | Show that the flow works end to end. Copies of the templates plus a design. |
| `docs/` | No | Documentation |
| `tools/` | No | PowerShell helpers |
| `extensions/` | Only to change the extension | Source of the DigitalJS panel; build it into a `.vsix` (see [EXTENSIONS.md](EXTENSIONS.md#digitaljs-online-panel-in-this-repo)) |

> The two templates' `Makefile`, `settings.json`, `tasks.json` and
> `schematic.tcl` are the exact files used day to day. The examples contain
> identical copies, so if you change a template, copy the change into the
> examples too (or just re-create them).

---

## 2. Project layout (what the Makefile expects)

Create one with:

```powershell
.\tools\new_project.ps1 -Name my_alu                                     # Verilog
.\tools\new_project.ps1 -Name my_fifo -Template sv -Destination D:\HDL   # SystemVerilog / UVM
```

or by copying a `templates/` folder (including the hidden `.vscode`). Either way, you get:

```
my_alu/                    <- open THIS folder in VS Code (File → Open Folder…)
├── Makefile               <- the whole flow; run make from this folder
├── .vscode/
│   ├── settings.json      <- xvlog linting, file associations, tab rules
│   ├── tasks.json         <- Ctrl+Shift+B -> make simwave
│   └── extensions.json    <- "install recommended extensions" prompt
├── scripts/
│   └── schematic.tcl      <- called by make schematic
├── src/                   <- RTL (design) files
│   └── my_alu.v
└── sim/                   <- testbench files
    └── my_alu_tb.v
```

Open the **project folder itself** in VS Code, not the repo root or a parent
folder. `.vscode/` settings and tasks only apply to the folder that is open,
and `make` has to run in the folder that contains the `Makefile`.

### The rules

| # | Rule | Why |
|---|---|---|
| 1 | Design files go in `src/`, testbench files in `sim/` | The Makefile only looks in those two folders (`SRC_DIR := src`, `SIM_DIR := sim`). |
| 2 | Only `*.v` and `*.sv` directly inside `src/` and `sim/` are compiled | `$(wildcard src/*.v) $(wildcard src/*.sv)`: no subfolders, no `.svh`. |
| 3 | **File name = module name** (`my_alu.v` contains `module my_alu`) | `TOP` and `RTL_TOP` are taken from the file name. |
| 4 | Exactly **one** file in `sim/` for `TOP` auto-detection; exactly **one** file in `src/` for `RTL_TOP` auto-detection (used by `make schematic`) | With 0 or 2+ files, pass `TOP=` / `RTL_TOP=` yourself. |
| 5 | The testbench dumps `wave.vcd` into the project folder (`$dumpfile("wave.vcd")`) | `make wave` opens the newest `*.vcd` in the **current folder**. |
| 6 | Folder and file names without spaces | Paths go unquoted to `xvlog` and `vivado`. |

Compile order: xvlog receives `src/*.v src/*.sv sim/*.v sim/*.sv` in that order.
If a SystemVerilog package must compile before the files that `import` it, name
it so it sorts first, or `` `include `` it (see [UVM.md](UVM.md#project-layout-for-uvm)).

### Growing beyond one file

**Several RTL modules:** put them all in `src/` and name the top for the schematic:

```
src/
├── alu_top.v
├── adder.v
└── shifter.v
sim/
└── alu_top_tb.v
```

```powershell
make simwave                      # TOP auto-detected (one file in sim/)
make schematic RTL_TOP=alu_top    # 3 files in src/, so name the top
```

**Several testbenches:** keep them all in `sim/` and pick one per run:

```powershell
make sim TOP=adder_tb
make sim TOP=alu_top_tb
```

Note that every file in `sim/` is still compiled, so each testbench must compile
on its own.

**UVM class files (`.svh`):** put them in a subfolder such as `sim/uvm/`, which isn't
globbed, and `` `include `` them from the single top `.sv` in `sim/`. Full
example in [UVM.md](UVM.md#project-layout-for-uvm).

**Include files for RTL (`` `include "defs.vh" ``):** keep `.vh`/`.svh` headers
next to the file that includes them (in `src/`). They aren't compiled on their own.

**Constraints, IP, block designs:** out of scope. This flow is for simulation
and RTL schematics only. Put an `.xdc` in a `constraints/` folder if you like;
the Makefile ignores it.

---

## 3. Files generated by a run

Everything below is created **in the project folder** by `make`, removed by
`make clean`, and listed in `.gitignore`:

| Created by | Files / folders | What it is |
|---|---|---|
| `xvlog` (compile) | `xsim.dir/work/`, `xvlog.log`, `xvlog.pb` | Compiled design library and log |
| `xelab` (elaborate) | `xsim.dir/<TOP>_snap/`, `xelab.log`, `xelab.pb` | Simulation snapshot |
| `xsim` (run) | `wave.vcd` (from your `$dumpfile`), `*.jou`, `*.wdb`, `webtalk*` | Waveform and journal files |
| `vivado` (schematic) | `.Xil/`, `vivado*.jou`, `vivado*.log` | Vivado scratch files |

`make clean` runs:

```
rd /s /q xsim.dir
rd /s /q .Xil
del /q *.log *.jou *.pb *.wdb *.xml *.vcd *.str *.txt
```

> ⚠ `make clean` deletes **every `*.txt` and `*.xml` in the project folder**.
> Don't keep notes or test-vector files there. Put them in a subfolder, such as
> `sim/vectors/` or `docs/`.

---

## 4. Putting your projects under Git

A common layout is one repo holding many projects, with the shared `.gitignore`
at the root:

```
my-hdl-work/
├── .gitignore             <- copy from this repo
├── lab1_full_adder/       <- each one created with new_project.ps1
├── lab2_alu/
└── thesis_core/
```

Open each project folder in VS Code on its own (or add several to a multi-root
workspace with **File → Add Folder to Workspace…**). Every folder keeps its own
`.vscode/` settings and Ctrl+Shift+B task.
