# Environment setup (Windows + Vivado + VS Code)

This guide takes a clean Windows machine to a working **edit → lint → simulate →
waveform → schematic** loop for Verilog and SystemVerilog inside VS Code.
Do it once; every new project afterwards is just a copied template.

Paths below assume Vivado **2025.2** installed at `C:\AMDDesignTools\2025.2\Vivado`.
Change them to match your install (older installs often live under `C:\Xilinx\Vivado\<ver>`).

---

## 1. Install AMD Vivado

1. Download the **AMD Unified Installer** for Windows from the AMD/Xilinx download page.
2. Choose **Vivado** → **Vivado ML Standard** (free). Standard is enough: it includes
   the `xvlog` / `xelab` / `xsim` simulator and synthesis for Artix-7.
3. In the device list you only need the families you target (e.g. *7 Series* for Artix-7).
   Deselecting the rest saves many GB.
4. Finish the install and start Vivado once to confirm it opens.

## 2. Put Vivado on `PATH`

> **Shortcut:** `powershell -ExecutionPolicy Bypass -File .\tools\setup_env.ps1` does steps 2–5
> for you (PATH, `XILINX_VIVADO`, `make` via winget, extensions) and then checks everything.
> The full list of variables, with GUI and PowerShell instructions, is in
> **[WINDOWS_ENV.md](WINDOWS_ENV.md)**.

The Makefiles call `xvlog`, `xelab`, `xsim` and `vivado` directly, so their folder
must be on `PATH`.

1. Press **Win**, type *environment variables*, open **Edit the system environment variables** → **Environment Variables…**
2. Under *User variables* select **Path** → **Edit** → **New** and add:
   ```
   C:\AMDDesignTools\2025.2\Vivado\bin
   ```
3. *(Recommended for UVM)* Under *User variables* click **New**:
   - Variable name: `XILINX_VIVADO`
   - Variable value: `C:\AMDDesignTools\2025.2\Vivado`

   The SV/UVM Makefile can work this out from `PATH` by itself, but setting it
   explicitly avoids surprises.
4. Click OK on every dialog, then **close and reopen** every terminal and VS Code window
   (they only read `PATH` at start-up).

Check in a new PowerShell window:

```powershell
where.exe xvlog
where.exe vivado
xvlog --version
```

You should see paths ending in `\Vivado\bin\xvlog.bat` and `\Vivado\bin\vivado.bat`.

Optional: set `VIVADO_PART` (for example `xc7a35tcpg236-1`) as a User variable to change the
part `make schematic` uses. See [WINDOWS_ENV.md](WINDOWS_ENV.md#variables).

## 3. Install GNU Make

Windows has no `make` built in. Any of these works; pick one:

```powershell
winget install ezwinports.make          # simplest
# or
choco install make                      # if you use Chocolatey
# or install MSYS2 and add C:\msys64\usr\bin to PATH (see note below)
```

Reopen the terminal and check:

```powershell
make --version
```

> **Important: Make must use `cmd.exe`, not a Unix shell.**
> The Makefiles use Windows commands (`rd`, `del`, `for /f`, `where`, `2>nul`).
> GNU Make on Windows switches to `sh.exe` if it finds one on `PATH`
> (for example `C:\Program Files\Git\usr\bin` or `C:\msys64\usr\bin`), and then
> `make clean` and `make wave` fail. Keep those folders off `PATH`
> (Git's default `Git\cmd` entry is fine), or run `make SHELL=cmd.exe ...`.
> Where each install method puts `make.exe`: [WINDOWS_ENV.md §3](WINDOWS_ENV.md#3-gnu-make).

## 4. Install VS Code and its command-line launcher

1. Install **VS Code** from <https://code.visualstudio.com>. During setup leave
   **"Add to PATH"** ticked.
2. Check in a new terminal:
   ```powershell
   code --version
   ```
   `make wave` uses `code <file>.vcd` to open the waveform, so this must work.
   If it doesn't, add `%LOCALAPPDATA%\Programs\Microsoft VS Code\bin` to your User `PATH`
   ([WINDOWS_ENV.md](WINDOWS_ENV.md#path-entries)).

## 5. Install the VS Code extensions

Full list with settings, the optional ones and how to build the DigitalJS `.vsix`:
**[EXTENSIONS.md](EXTENSIONS.md)**. Every template also has a `.vscode/extensions.json`,
so VS Code offers to install these when you open a project.

Open the Extensions view (**Ctrl+Shift+X**) and install:

| Extension | ID | Purpose |
|---|---|---|
| **Verilog-HDL/SystemVerilog/Bluespec SystemVerilog** (mshr-h) | `mshr-h.veriloghdl` | Syntax highlighting, snippets, and **linting through `xvlog`** |
| **Surfer** | `surfer-project.surfer` | Waveform viewer inside VS Code (opens `.vcd`) |
| *or* **VaporView** | `lramseyer.vaporview` | Alternative waveform viewer, same job |

Or from a terminal:

```powershell
code --install-extension mshr-h.veriloghdl
code --install-extension surfer-project.surfer
code --install-extension lramseyer.vaporview
```

Optional extras:

- **TerosHDL** (`teros-technology.teroshdl`): documentation, state-machine viewer
  and more. It needs extra Python packages; see [TEROSHDL.md](TEROSHDL.md).
- **DigitalJS Online panel** (this repo, [`extensions/digitaljs-online-vscode`](../extensions/digitaljs-online-vscode)):
  interactive, clickable circuit diagrams in a VS Code side panel.

If both Surfer and VaporView are installed, right-click a `.vcd` → **Open With…** →
pick one → **Configure default editor for '*.vcd'**.

## 6. Understand the per-project VS Code config

Every template ships a `.vscode/` folder. You don't need to edit it, but here's what it does.

**`settings.json` (Verilog template)**

```json
{
  "verilog.linting.linter": "xvlog",
  "verilog.linting.xvlog.arguments": "",
  "files.associations": {"*.v": "verilog"},
  "editor.tabSize": 4,
  "editor.insertSpaces": true,
  "[makefile]": {
    "editor.insertSpaces": false
  }
}
```

**`settings.json` (SystemVerilog/UVM template)**: identical except that it
passes `--sv` to the linter and maps `*.sv` / `*.svh` to `systemverilog`.

- `verilog.linting.linter: xvlog` makes the mshr-h extension run Vivado's own parser
  on every save, so you see the same errors the simulator would give you, underlined in the editor.
- `[makefile] insertSpaces: false` matters: **Make recipes must start with a real Tab.**
  With this setting VS Code keeps tabs in the Makefile while using 4 spaces in HDL files.

**`tasks.json`** defines four tasks. Run them with **Terminal → Run Task…**,
or press **Ctrl+Shift+B** for the default one:

| Task | Command | Notes |
|---|---|---|
| **Simulate + Wave** | `make simwave` | default build task (**Ctrl+Shift+B**) |
| Simulate Only | `make sim` | |
| Compile Only | `make compile` | quick syntax check of all files |
| Clean | `make clean` | |

**`extensions.json`** lists the recommended extensions (mshr-h, Surfer, VaporView). When you open
the folder, VS Code asks whether to install any that are missing.

## 7. Create your first project

> Where files must go, and why, is explained in **[FOLDER_STRUCTURE.md](FOLDER_STRUCTURE.md)**.

From the root of this repo:

```powershell
.\tools\new_project.ps1 -Name full_adder -Destination C:\hdl
```

> If PowerShell refuses to run the script, allow local scripts once:
> `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`

Or copy `templates\verilog` to a new folder manually. Then:

1. Create `src\full_adder.v`. **The file name must equal the module name.**
2. Create `sim\full_adder_tb.v` containing a testbench module `full_adder_tb` with:
   ```verilog
   initial begin
       $dumpfile("wave.vcd");
       $dumpvars(0, full_adder_tb);
   end
   ```
   (Or copy both from [`examples/full_adder`](../examples/full_adder).)
3. **File → Open Folder…** → the project folder.
4. Press **Ctrl+Shift+B**.

What happens:

```
xvlog  src/full_adder.v sim/full_adder_tb.v      # compile into library "work"
xelab  --debug typical --snapshot full_adder_tb_snap work.full_adder_tb
xsim   full_adder_tb_snap --runall -nolog        # writes wave.vcd
code   wave.vcd                                  # opens in Surfer / VaporView
```

The output goes to the terminal panel, and the waveform opens in a new editor tab.

## 8. View the RTL schematic

```powershell
make schematic
```

This opens the Vivado GUI, reads every file in `src/`, runs RTL elaboration
(`synth_design -rtl -flatten_hierarchy none`) and shows the schematic, with the
hierarchy preserved. It needs exactly one file in `src/`, or `RTL_TOP=<module>`.

The default part is `xc7a100tcsg324-1` (Artix-7 100T, Nexys A7 / Arty A7-100).
For another board, set `VIVADO_PART` before running:

```powershell
$env:VIVADO_PART = "xc7a35tcpg236-1"   # e.g. Basys 3
make schematic
```

## 9. Day-to-day workflow

| You want to… | Do |
|---|---|
| Check syntax while typing | just save, and xvlog lint errors are underlined |
| Simulate and see waves | **Ctrl+Shift+B** |
| Simulate without opening waves | Run Task → *Simulate Only* |
| Pick a testbench when `sim/` has several | `make simwave TOP=alu_tb` |
| See the synthesized structure | `make schematic` |
| Start fresh | `make clean` |
| Use UVM | see [UVM.md](UVM.md) |

> ⚠ `make clean` deletes `*.txt`, `*.xml` and `*.log` **in the project root**.
> Don't keep notes as `.txt` files next to the Makefile.

If anything fails, see [TROUBLESHOOTING.md](TROUBLESHOOTING.md).
