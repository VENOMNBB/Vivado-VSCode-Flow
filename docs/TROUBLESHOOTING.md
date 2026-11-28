# Troubleshooting

These are the errors I hit while putting this environment together, each with its fix.
Look up the symptom you see.

---

## Make / shell

### `make clean` or `make wave` fails with `rd: not found`, `/f was unexpected`, or similar

**Cause:** GNU Make on Windows uses `sh.exe` when one is on `PATH` (Git for Windows,
MSYS2 and Cygwin all ship one). The `clean` and `wave` recipes use `cmd.exe` syntax
(`rd`, `del`, `for /f`).

**Fix:** force cmd as the shell:

```powershell
make clean SHELL=cmd.exe
```

You can also take Git's `usr\bin` out of your `PATH`, or install the `ezwinports.make`
build, which defaults to cmd when there is no `sh.exe`.

### `Makefile:NN: *** missing separator.  Stop.`

**Cause:** a recipe line starts with spaces when it needs a **tab**. This usually
happens after you edit the Makefile in an editor that turns tabs into spaces.

**Fix:** the bundled `.vscode/settings.json` already sets `"[makefile]": { "editor.insertSpaces": false }`.
To repair a damaged file in VS Code, open the command palette and run
*Convert Indentation to Tabs*.

### `'make' is not recognized`

Make isn't on `PATH`. See [SETUP.md §3](SETUP.md#3-install-gnu-make). Open a new terminal after you install it.

### `make clean` deleted my notes!

`clean` runs `del /q *.txt` in the project root, along with the simulator outputs.
**Don't keep `.txt` files in the project root.** Put them in a `docs/` subfolder, or
take `*.txt` out of the `clean` recipe in your own copy.

---

## xvlog / xelab / xsim

### `'xvlog' is not recognized` / `'vivado' is not recognized`

`Vivado\bin` isn't on `PATH`. Add `C:\AMDDesignTools\2025.2\Vivado\bin` (or your own
install path), then open a **new** terminal and check with `where.exe xvlog`.

### `ERROR: [XSIM 43-3225] Cannot find design unit work.<name>` / `work.X not found`

**Cause:** the **file name doesn't match the module name**. Auto-detection takes
`TOP` from the testbench *file* name, but xelab looks for a *module* with that name.

**Fix:** rename the file or the module so they match (`sim/alu_tb.v` must contain `module alu_tb`).
You can also pass `TOP=` explicitly.

### `TOP not set and could not be auto-detected (0 or 2+ files in sim/)`

There are zero files in `sim/`, or more than one. Pass `TOP=` yourself:

```powershell
make sim TOP=alu_tb
```

The same goes for `RTL_TOP=` with `make schematic` when `src/` holds several files.

### xvlog: unknown option `--work`

xvlog doesn't have a `--work` option. Everything compiles into the default `work`
library, and the Makefile points xelab at `work.$(TOP)`. If you're writing your own
Makefile, don't add `--work`.

### xsim: unknown option `--nolog`

The flag takes one dash: **`-nolog`**. The Makefiles already use the correct form.

### Syntax errors on a `.sv` file in the **universal (Verilog)** template

The Verilog template calls xvlog with no `-sv`, so SystemVerilog constructs (`logic`,
`always_ff`, `interface`, …) are rejected. Use the
[`systemverilog-uvm`](../templates/systemverilog-uvm) template (it always passes `-sv`),
or add `-sv` to `XVLOG_FLAGS` in your copy.

### Making a dependency of `sim` broke `make sim`

Keep `check-rtl-top` **off** the `sim` dependency list. Simulation only needs `TOP`.
Once `check-rtl-top` is on that list, a project with a testbench and several RTL files
can't simulate without `RTL_TOP=`. Only `schematic` needs it.

---

## UVM (`make sim UVM=1`)

### `Could not resolve XILINX_VIVADO`

The Makefile reads `XILINX_VIVADO` from the environment. If it isn't set, the Makefile
derives it from `where vivado`, and this error means both lookups failed. Do one of
the following:

- Set it permanently: `setx XILINX_VIVADO C:\AMDDesignTools\2025.2\Vivado`, then open a new terminal.
- Run `call C:\AMDDesignTools\2025.2\Vivado\settings64.bat` in that terminal.
- Pass it on the command line: `make sim UVM=1 XILINX_VIVADO=C:/AMDDesignTools/2025.2/Vivado`.

### `` `include "uvm_macros.svh" `` not found

Check the UVM source folder name in your Vivado install:

```powershell
dir "$env:XILINX_VIVADO\data\system_verilog"
```

The Makefile defaults to `uvm-1.2`. If your install names it `uvm_1.2`, pass the version explicitly:

```powershell
make sim UVM=1 UVM_VERSION=uvm_1.2
```

### `uvm_pkg` is not declared (xvlog, at compile time)

The Makefile links the precompiled UVM library at **elaboration** (`xelab -L uvm`).
On some Vivado versions xvlog also needs the library at **compile** time to resolve
`import uvm_pkg::*;`. If you see this error, add `-L uvm` to the xvlog flags in your copy:

```make
ifeq ($(UVM),1)
  XVLOG_FLAGS += -i "$(UVM_INC)" -L uvm
```

### Several UVM files in `sim/` → `TOP not set`

Auto-detection needs exactly one `.v`/`.sv` file in `sim/`. You have two options:

- **Recommended:** keep a single `sim/<name>_tb.sv` and `` `include `` the class files,
  named `*.svh` so the Makefile doesn't glob them. Layout A in [UVM.md](UVM.md) shows this.
- Keep several `.sv` files and pass `TOP=<tb_module>`. Watch the compile order (see Layout B in UVM.md).

### `UVM_FATAL ... Requested test from command line +UVM_TESTNAME=... not found`

The name passed to `UVM_TEST=` doesn't match any class registered with
`` `uvm_component_utils ``. Fix the spelling, or leave `UVM_TEST` empty so that
`run_test("...")` in the testbench chooses the test.

---

## Waveforms

### `make wave` prints nothing, or says "No .vcd file found"

- The testbench has to write a VCD:
  ```verilog
  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, my_tb);
  end
  ```
- The simulation has to finish (`$finish`) so the VCD gets flushed.

### `make wave` → `'code' is not recognized`

The VS Code `code` CLI isn't on `PATH`. Run the VS Code installer again and tick
*Add to PATH*, or open the command palette and run
*Shell Command: Install 'code' command in PATH*. Then open a new terminal.

### Background programs block the terminal

To launch a GUI from a cmd recipe without waiting for it, use `start "" program args`.
Don't use `&`, which in cmd means "run the next command", not "background".

---

## Schematics

### `make schematic` opens Vivado but shows no schematic / `synth_design` fails

- `RTL_TOP` has to name the top **module** (file name = module name).
- The default part is `xc7a100tcsg324-1`. To use another one, set it first:
  `set VIVADO_PART=xc7a35tcpg236-1` (cmd) or `$env:VIVADO_PART="xc7a35tcpg236-1"` (PowerShell).
- Fix any syntax errors first. `make compile` reports them faster than Vivado does.

### DigitalJS / Yosys WASM fails on a design with latches

The in-browser (WASM) Yosys build in DigitalJS can't handle some constructs, latches
in particular. In the DigitalJS panel, choose **"Server side"** synthesis, or use
`make schematic` (Vivado) for that design.

---

## TerosHDL

See [TEROSHDL.md](TEROSHDL.md). Short version:

- **"Vivado not found"** even though Vivado is on `PATH`. This is an upstream bug:
  TerosHDL looks for an executable named `Vivado` rather than `vivado.bat`. Use the
  Makefile flow for simulation, and treat TerosHDL as optional.
- **Python errors / missing modules:** `py -3.13 -m pip install vunit-hdl edalize`, then
  set TerosHDL's Python path to that interpreter.

---

## Building the DigitalJS extension (`vsce package`)

| Warning | Fix |
| --- | --- |
| `A 'repository' field is missing from the 'package.json' manifest file` | Add `"repository": { "type": "git", "url": "..." }` (already present) |
| `LICENSE not found` | Add a `LICENSE` file next to `package.json` (already present) |
| `This extension consists of N files... consider .vscodeignore` | Add a `.vscodeignore` (already present) |
