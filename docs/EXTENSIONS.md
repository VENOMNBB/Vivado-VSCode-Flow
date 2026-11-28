# VS Code extensions and supporting tools

Everything you need to install, grouped into **required**, **recommended** and
**optional**, with the settings each one needs.

## TL;DR: install everything in one go

```powershell
# Required
code --install-extension mshr-h.veriloghdl
# Waveform viewer (install at least one)
code --install-extension surfer-project.surfer
code --install-extension lramseyer.vaporview
# Interactive schematic + simulation
code --install-extension VENOMNBB.digitaljs-schematic-viewer
# Optional
code --install-extension teros-technology.teroshdl
```

`tools\setup_env.ps1` installs the required and recommended ones for you (add
`-WithTerosHDL` for the optional one).

Each template's `.vscode/extensions.json` also lists them, so when you open a
project folder VS Code shows a **"Do you want to install the recommended
extensions?"** prompt. You can also run **Extensions: Show Recommended
Extensions** from the Command Palette.

---

## Required

### Verilog-HDL/SystemVerilog/Bluespec SystemVerilog (mshr-h)

| | |
|---|---|
| ID | `mshr-h.veriloghdl` |
| Marketplace | <https://marketplace.visualstudio.com/items?itemName=mshr-h.veriloghdl> |
| Gives you | Syntax highlighting for `.v`/`.sv`/`.svh`, snippets, module outline, and **linting with Vivado's `xvlog`** |
| Needs | `xvlog` on `PATH` (see [WINDOWS_ENV.md](WINDOWS_ENV.md)) |

The template's `.vscode/settings.json` already turns the linter on:

```json
"verilog.linting.linter": "xvlog",
"verilog.linting.xvlog.arguments": "",
"files.associations": {"*.v": "verilog"}
```

You don't need to configure anything else. The extension passes `-sv` to
`xvlog` by itself for files it recognises as SystemVerilog. The SV/UVM
template also sets `"verilog.linting.xvlog.arguments": "--sv"` and maps
`*.sv` / `*.svh` to `systemverilog`.

> **Check:** open a `.v` file and type a deliberate syntax error, such as a
> missing `;`, then save. A red squiggle should appear within a second or two.
> If nothing happens, `xvlog` isn't reachable from VS Code: restart VS Code after
> setting PATH.

---

## Recommended: waveform viewer (pick one or both)

`make simwave` and `make wave` run `code wave.vcd`, so VS Code opens the waveform
in whichever extension is registered for `.vcd`.

| Extension | ID | Notes |
|---|---|---|
| **Surfer** | `surfer-project.surfer` | Fast, handles large VCD/FST files, and has a scope/signal tree. Marketplace: <https://marketplace.visualstudio.com/items?itemName=surfer-project.surfer> |
| **VaporView** | `lramseyer.vaporview` | Lightweight, fits the VS Code look, with drag-and-drop signals. Marketplace: <https://marketplace.visualstudio.com/items?itemName=lramseyer.vaporview> |

**If both are installed**, pick the default once: right-click any `.vcd` file in the
Explorer → **Open With…** → choose one → **Configure default editor for '*.vcd'…**.
That writes a `workbench.editorAssociations` entry to your user settings, using
the correct view-type ID for whichever extension version you have.

---

## Recommended: schematic viewer

### DigitalJS Schematic Viewer

| | |
|---|---|
| ID | `VENOMNBB.digitaljs-schematic-viewer` |
| Marketplace | <https://marketplace.visualstudio.com/items?itemName=VENOMNBB.digitaljs-schematic-viewer> |
| Gives you | Yosys synthesis of the current `.v`/`.sv` file, shown as an interactive circuit you can simulate: input toggles, clock stepping, and a waveform monitor |
| Needs | Nothing on PATH. Internet for *Server Side* synthesis and for the rendering libraries; the *WebAssembly* mode synthesises locally (it downloads Yosys, about 50 MB, the first time) |

```powershell
code --install-extension VENOMNBB.digitaljs-schematic-viewer
```

Use it:

- **Quick:** with a `.v`/`.sv` file open, click the DigitalJS icon at the top right of the editor
  to synthesise with default settings (WebAssembly).
- **With options:** click the DigitalJS icon in the Activity Bar, right-click the file →
  **Open in DigitalJS**, or run **DigitalJS: Open in DigitalJS** from the Command Palette.
  Set the options, then click **Synthesize Circuit**.

It complements `make schematic`: Vivado shows the elaborated RTL netlist, while DigitalJS
lets you click inputs and watch the circuit respond. If WebAssembly synthesis fails on a
design (latches, for example), switch to *Server Side* or use `make schematic`.

---

## Optional

### TerosHDL

| | |
|---|---|
| ID | `teros-technology.teroshdl` |
| Gives you | State-machine diagrams, module documentation, hierarchy and dependency views, instantiation templates |
| Needs | Python 3 with `vunit-hdl` and `edalize` |

```powershell
code --install-extension teros-technology.teroshdl
py -3.13 -m pip install vunit-hdl edalize
py -3.13 -c "import sys; print(sys.executable)"   # paste this into TerosHDL → General → Python3 path
```

Settings that matter:

- **Linter:** set TerosHDL's Verilog/SV linter to **xvlog** or **none**. With
  mshr-h *and* TerosHDL both linting, every error shows up twice.
- **Simulation:** keep using `make`. TerosHDL looks for `Vivado` on PATH but
  Windows only has `vivado.bat`, so it reports *"Vivado not found"*.

Full details: [TEROSHDL.md](TEROSHDL.md).

---

## Supporting tools (not extensions)

| Tool | Install | Why |
|---|---|---|
| AMD Vivado (2025.2 tested) | AMD installer, see [SETUP.md §1](SETUP.md#1-install-amd-vivado) | `xvlog`/`xelab`/`xsim`/`vivado` |
| GNU Make | `winget install ezwinports.make` | Runs the Makefiles |
| VS Code | <https://code.visualstudio.com>, with **Add to PATH** ticked | Editor plus the `code` CLI |
| Git for Windows | `winget install Git.Git` | Version control. **Don't** add `Git\usr\bin` to PATH. |
| Python 3 | `winget install Python.Python.3.13` | TerosHDL only |

---

## Extensions you **don't** need

- **Vivado's own VS Code integration / "Xilinx" extensions**: not used. The
  Makefile calls the tools directly.
- **A second Verilog linter** (Verible, Verilator, slang-based ones): fine to try,
  but switch off mshr-h's linter or TerosHDL's linter so only one runs.
- **WaveTrace**: it works, but the free tier limits the signal count. Surfer and
  VaporView are free with no limit.
