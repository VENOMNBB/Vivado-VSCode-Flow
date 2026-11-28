# TerosHDL (optional)

[TerosHDL](https://terostechnology.github.io/terosHDLdoc/) adds documentation
generation, a state-machine viewer, a module hierarchy view, dependency graphs and
templates. It is **not required** by the Makefile flow; it's an extra layer on top.

## Install

1. Install the extension: `code --install-extension teros-technology.teroshdl`
2. TerosHDL needs Python with a few packages. With the Windows `py` launcher
   (Python 3.13 shown, any recent 3.x works):
   ```powershell
   py -3.13 -m pip install vunit-hdl edalize
   ```
3. In TerosHDL's configuration (**TerosHDL** icon in the activity bar →
   **Open configuration**):
   - **General → Python3 path**: the full path to that `python.exe`
     (find it with `py -3.13 -c "import sys; print(sys.executable)"`).
   - **Linter → Verilog / SystemVerilog**: choose `xvlog`, or leave it off if you
     already lint with the mshr-h extension. Don't run two linters on the same file;
     you'll get duplicate squiggles.
4. Reload the window. In the TerosHDL panel, **Check dependencies** should show green ticks
   for Python, VUnit and Edalize.

## Recommended use alongside this repo

| Use TerosHDL for | Keep using the Makefile for |
|---|---|
| State-machine diagrams of `always` blocks | Compiling, simulating, running UVM |
| Auto-generated module documentation (Markdown/HTML) | Waveforms (`make simwave`) |
| Hierarchy / dependency view | RTL schematic (`make schematic`) |
| Instantiation templates (copy a module as an instance) | |

## Known issue: "Vivado not found" when simulating from TerosHDL

TerosHDL's xsim/Vivado runner searches `PATH` for an executable named `Vivado`, but on
Windows the launcher is `vivado.bat`. So even with Vivado correctly on `PATH`,
running a simulation **from inside TerosHDL** may report that Vivado was not found.

This is an upstream TerosHDL bug, not a problem with your install. Workarounds:

- **Run simulations with `make` (this repo's flow).** That's the main reason this repo
  exists. TerosHDL's other features are unaffected.
- If you still want TerosHDL to drive the simulator, point its tool path setting at the
  Vivado `bin` folder explicitly, and check the TerosHDL issue tracker for a fix in newer
  releases.

## Other gotchas

- **`ModuleNotFoundError: vunit` / `edalize`**: the packages went into a different
  Python from the one TerosHDL uses. Re-run the `pip install` with the exact
  interpreter set in *Python3 path*.
- **Schematic viewer fails on latches or some SystemVerilog**: TerosHDL's built-in
  schematic uses a Yosys build that rejects some constructs. Use `make schematic`
  (Vivado) or [DigitalJS Schematic Viewer](https://marketplace.visualstudio.com/items?itemName=VENOMNBB.digitaljs-schematic-viewer) with *Server Side* synthesis instead.
