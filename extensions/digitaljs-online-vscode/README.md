# DigitalJS Online (webview)

A tiny VS Code extension that opens [DigitalJS Online](https://digitaljs.tilk.eu)
in a tab next to your code. Right-click any `.v` / `.sv` file → **Open in
DigitalJS Online**: the file is copied to the clipboard and the DigitalJS page
opens beside the editor.

Then, inside the DigitalJS tab:

1. Click in its code editor, select all, and paste (**Ctrl+A**, **Ctrl+V**).
2. Choose **Server side** synthesis (Yosys runs on the DigitalJS server).
3. Click **Synthesize and simulate!** — you get an interactive, clickable circuit.

> Needs an internet connection; your source is sent to digitaljs.tilk.eu for
> synthesis. For offline RTL schematics use `make schematic` (Vivado).

## Build and install

Requires Node.js (for `npx`).

```powershell
cd extensions\digitaljs-online-vscode
npx @vscode/vsce package          # produces digitaljs-online-vscode-0.1.0.vsix
code --install-extension digitaljs-online-vscode-0.1.0.vsix
```

Reload VS Code. The command is also available from the Command Palette as
**DigitalJS: Open in DigitalJS Online**.

## Uninstall

```powershell
code --uninstall-extension local.digitaljs-online-vscode
```

## Files

| File | Purpose |
|------|---------|
| `package.json` | Manifest: command `digitaljsOnline.open`, editor/explorer context menus for `.v`/`.sv` |
| `extension.js` | Copies the file to the clipboard and opens a webview with an iframe of digitaljs.tilk.eu (scaled to 85%) |
| `.vscodeignore` | Keeps the packaged `.vsix` small |
