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
# Optional
code --install-extension teros-technology.teroshdl
```

`tools\setup_env.ps1` runs the required and recommended ones for you (add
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

### DigitalJS Online panel (in this repo)

An interactive, clickable schematic of the current file in a VS Code tab. It isn't
on the Marketplace; you build it from [`extensions/digitaljs-online-vscode`](../extensions/digitaljs-online-vscode).

Needs **Node.js** (LTS), which adds `C:\Program Files\nodejs` to PATH:

```powershell
winget install OpenJS.NodeJS.LTS
# reopen the terminal, then:
cd extensions\digitaljs-online-vscode
npx --yes @vscode/vsce package          # -> digitaljs-online-vscode-0.1.0.vsix
code --install-extension .\digitaljs-online-vscode-0.1.0.vsix
```

Use it: right-click a `.v`/`.sv` file (in the editor or the Explorer) →
**Open in DigitalJS Online**, or run **DigitalJS: Open in DigitalJS Online** from
the Command Palette. The file is copied to the clipboard; paste it into the panel
and click **Synthesize**.

To remove it: `code --uninstall-extension local.digitaljs-online-vscode`.

---

## Supporting tools (not extensions)

| Tool | Install | Why |
|---|---|---|
| AMD Vivado (2025.2 tested) | AMD installer, see [SETUP.md §1](SETUP.md#1-install-amd-vivado) | `xvlog`/`xelab`/`xsim`/`vivado` |
| GNU Make | `winget install ezwinports.make` | Runs the Makefiles |
| VS Code | <https://code.visualstudio.com>, with **Add to PATH** ticked | Editor plus the `code` CLI |
| Git for Windows | `winget install Git.Git` | Version control. **Don't** add `Git\usr\bin` to PATH. |
| Python 3 | `winget install Python.Python.3.13` | TerosHDL only |
| Node.js LTS | `winget install OpenJS.NodeJS.LTS` | Building the DigitalJS `.vsix` only |

---

## Extensions you **don't** need

- **Vivado's own VS Code integration / "Xilinx" extensions**: not used. The
  Makefile calls the tools directly.
- **A second Verilog linter** (Verible, Verilator, slang-based ones): fine to try,
  but switch off mshr-h's linter or TerosHDL's linter so only one runs.
- **WaveTrace**: it works, but the free tier limits the signal count. Surfer and
  VaporView are free with no limit.
