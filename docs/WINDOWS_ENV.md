# Windows environment variables

Every `PATH` entry and environment variable this setup relies on: what each one
is for, whether you need it, and how to set and check it.

You can set them by hand (below) or run the script that does it for you:

```powershell
# from the repo root, in a normal (non-admin) PowerShell
powershell -ExecutionPolicy Bypass -File .\tools\setup_env.ps1
# different Vivado install?
powershell -ExecutionPolicy Bypass -File .\tools\setup_env.ps1 -VivadoRoot "D:\Xilinx\2025.2\Vivado"
```

All changes go into **User** variables, so you don't need administrator rights.

---

## 1. Summary table

### `PATH` entries

| # | Folder to add | Needed for | Required? |
|---|---|---|---|
| 1 | `C:\AMDDesignTools\2025.2\Vivado\bin` | `xvlog`, `xelab`, `xsim`, `vivado` (every `make` target), and the xvlog linter in VS Code | **Required** |
| 2 | Folder that holds `make.exe` (see [§3](#3-gnu-make)) | `make` | **Required** |
| 3 | `%LOCALAPPDATA%\Programs\Microsoft VS Code\bin` | `code` CLI, used by `make wave` / `make simwave` and `code --install-extension` | **Required** (the VS Code installer usually adds it) |
| 4 | Python, e.g. `%LOCALAPPDATA%\Programs\Python\Python313` and its `Scripts` subfolder | TerosHDL (VUnit, edalize) | Optional, only for TerosHDL |
| 5 | `C:\Program Files\nodejs` | `npx @vscode/vsce package`, which builds the DigitalJS `.vsix` | Optional, only to build that extension (the Node.js installer adds it) |

### Variables

| Variable | Value (default install) | Used by | Required? |
|---|---|---|---|
| `XILINX_VIVADO` | `C:\AMDDesignTools\2025.2\Vivado` | SV/UVM Makefile finds UVM at `%XILINX_VIVADO%\data\system_verilog\uvm-1.2` | Recommended. The Makefile falls back to working it out from `where vivado`. |
| `VIVADO_PART` | e.g. `xc7a35tcpg236-1` | `scripts/schematic.tcl`: target part for `make schematic` | Optional. The default is `xc7a100tcsg324-1`. |

### Folders that must **not** be on `PATH`

| Folder | Why |
|---|---|
| `C:\Program Files\Git\usr\bin` | Holds `sh.exe`. If GNU Make finds it, Make runs recipes in `sh` instead of `cmd.exe`, and `rd`, `del`, `for /f` and `2>nul` all break. |
| `C:\msys64\usr\bin` | Same problem. |
| `C:\cygwin64\bin` | Same problem. |

`C:\Program Files\Git\cmd` (Git's default entry) is fine; it contains only `git.exe`.

> If you can't remove a Unix `bin` folder (some other tool needs it), pass the
> shell on the command line instead: `make SHELL=cmd.exe <target>`.

Make-level variables such as `TOP`, `RTL_TOP`, `UVM`, `UVM_TEST`,
`UVM_VERBOSITY` and `UVM_VERSION` are passed on the command line
(`make sim UVM=1 UVM_TEST=my_test`), **not** set as Windows environment
variables. See the [README](../README.md#makefile-reference) and [UVM.md](UVM.md).

---

## 2. Setting variables

### Option A: the GUI

1. Press **Win**, type *environment variables*, and open **Edit the system environment variables**.
2. Click **Environment Variables…**.
3. **PATH entries:** under *User variables for &lt;you&gt;*, select **Path** → **Edit…** →
   **New**, paste the folder, then click **OK**. Repeat for each folder.
   Use **Move Up** if an older Vivado or `make` is already listed: the first match wins.
4. **New variables:** under *User variables*, click **New…**, then enter
   *Variable name* `XILINX_VIVADO` and *Variable value* `C:\AMDDesignTools\2025.2\Vivado`.
5. **Unwanted entries:** check both *User* and *System* `Path` for the folders listed in
   [Folders that must not be on PATH](#folders-that-must-not-be-on-path) and remove them.
   You need admin rights to edit *System* variables.
6. Click **OK** on every dialog.
7. **Close and reopen** every terminal **and every VS Code window**, because processes
   only read the environment when they start. VS Code's integrated terminal
   inherits from VS Code itself, so restart the whole app.

### Option B: PowerShell (no admin)

```powershell
$vivado = 'C:\AMDDesignTools\2025.2\Vivado'

# Plain variables
[Environment]::SetEnvironmentVariable('XILINX_VIVADO', $vivado, 'User')
# [Environment]::SetEnvironmentVariable('VIVADO_PART', 'xc7a35tcpg236-1', 'User')   # optional

# Append a folder to the *User* PATH (only if it isn't already there)
function Add-UserPath([string]$dir) {
    $cur = [Environment]::GetEnvironmentVariable('Path', 'User')
    $parts = @($cur -split ';' | Where-Object { $_ })
    if ($parts -notcontains $dir) {
        [Environment]::SetEnvironmentVariable('Path', (($parts + $dir) -join ';'), 'User')
        "added  $dir"
    } else { "exists $dir" }
}
Add-UserPath "$vivado\bin"
Add-UserPath "$env:LOCALAPPDATA\Programs\Microsoft VS Code\bin"
```

> **Don't use `setx PATH "%PATH%;..."`.** `setx` cuts the value off at
> 1024 characters, and `%PATH%` expands to *User + System* combined, which copies
> the System entries into your User PATH. Use the `[Environment]` method above
> or the GUI.

### Refresh the current PowerShell session

New values only reach processes started afterwards. To pick them up in the
window you're already using:

```powershell
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' +
            [Environment]::GetEnvironmentVariable('Path','User')
$env:XILINX_VIVADO = [Environment]::GetEnvironmentVariable('XILINX_VIVADO','User')
```

---

## 3. GNU Make

Where `make.exe` ends up depends on how you installed it:

| Install method | Where `make.exe` lives | PATH handled? |
|---|---|---|
| `winget install ezwinports.make` | `%LOCALAPPDATA%\Microsoft\WinGet\Links\make.exe` (a link) | Yes. winget adds `...\WinGet\Links` to the User PATH. Open a new terminal after installing. |
| `choco install make` | `C:\ProgramData\chocolatey\bin\make.exe` | Yes. Chocolatey's `bin` is already on the System PATH. |
| MSYS2 (`pacman -S make`) | `C:\msys64\usr\bin\make.exe` | **No, and don't add that folder**, because it also contains `sh.exe`. Use winget or choco instead, or copy just `make.exe` and its `msys-*.dll` files into a folder of their own. |

Check:

```powershell
where.exe make
make --version        # GNU Make 4.x
```

---

## 4. Verify everything

Run this in a **new** PowerShell window:

```powershell
"--- PATH tools ---"
foreach ($t in 'xvlog','xelab','xsim','vivado','make','code') {
    $p = (Get-Command $t -ErrorAction SilentlyContinue).Source
    '{0,-7} {1}' -f $t, ($(if ($p) { $p } else { 'NOT FOUND' }))
}
"--- variables ---"
"XILINX_VIVADO = $env:XILINX_VIVADO"
"VIVADO_PART   = $(if ($env:VIVADO_PART) { $env:VIVADO_PART } else { '(not set, default xc7a100tcsg324-1)' })"
"UVM library   = $(Test-Path "$env:XILINX_VIVADO\data\system_verilog\uvm-1.2")"
"--- must be empty (sh.exe would break make) ---"
where.exe sh 2>$null
```

What you should see:

- `xvlog`, `xelab`, `xsim` and `vivado` all resolve to `...\Vivado\bin\*.bat`;
- `make` and `code` resolve;
- `UVM library = True`;
- nothing is printed under the last heading.

`tools\setup_env.ps1 -CheckOnly` runs the same checks.

---

## 5. Common mistakes

| Symptom | Cause |
|---|---|
| `'xvlog' is not recognized` in VS Code, but it works in a fresh PowerShell | VS Code was open when you changed PATH. Quit VS Code completely (all windows) and start it again. |
| `make clean` prints `rd: command not found` or `/s: No such file or directory` | `sh.exe` is on PATH. See [§1](#folders-that-must-not-be-on-path). |
| `Could not resolve XILINX_VIVADO` with `UVM=1` | `XILINX_VIVADO` isn't set **and** `vivado` isn't on PATH. Set either one. |
| The wrong Vivado version runs | An older `...\Vivado\20xx.x\bin` sits earlier in PATH (often in *System*). Move yours up or remove the old one. |
| `code` is not found | VS Code was installed without "Add to PATH". Add `%LOCALAPPDATA%\Programs\Microsoft VS Code\bin` (user install) or `C:\Program Files\Microsoft VS Code\bin` (system install). |

More fixes: [TROUBLESHOOTING.md](TROUBLESHOOTING.md).
