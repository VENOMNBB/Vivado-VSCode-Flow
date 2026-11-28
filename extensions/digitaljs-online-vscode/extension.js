// DigitalJS Online (webview) — minimal VS Code extension
// Opens https://digitaljs.tilk.eu in a webview tab and copies the active
// Verilog/SystemVerilog source to the clipboard so it can be pasted into the
// DigitalJS editor and synthesized ("Server side" synthesis).

const vscode = require('vscode');
const path = require('path');

const DIGITALJS_URL = 'https://digitaljs.tilk.eu';
let panel;

/** @param {vscode.ExtensionContext} context */
function activate(context) {
  context.subscriptions.push(
    vscode.commands.registerCommand('digitaljsOnline.open', async (uri) => {
      // Resolve the file: explorer right-click passes a Uri, editor uses activeTextEditor
      let text;
      let name;
      try {
        if (uri instanceof vscode.Uri) {
          const bytes = await vscode.workspace.fs.readFile(uri);
          text = Buffer.from(bytes).toString('utf8');
          name = path.basename(uri.fsPath);
        } else if (vscode.window.activeTextEditor) {
          const doc = vscode.window.activeTextEditor.document;
          text = doc.getText();
          name = path.basename(doc.fileName);
        }
      } catch (err) {
        vscode.window.showErrorMessage(`DigitalJS: could not read file — ${err.message}`);
        return;
      }

      if (text) {
        await vscode.env.clipboard.writeText(text);
      }

      if (panel) {
        panel.reveal(vscode.ViewColumn.Beside);
      } else {
        panel = vscode.window.createWebviewPanel(
          'digitaljsOnline',
          'DigitalJS',
          vscode.ViewColumn.Beside,
          { enableScripts: true, retainContextWhenHidden: true }
        );
        panel.webview.html = getHtml();
        panel.onDidDispose(() => { panel = undefined; }, null, context.subscriptions);
      }

      if (text) {
        vscode.window.showInformationMessage(
          `DigitalJS: "${name}" copied. Paste it into the editor pane (Ctrl+V), choose "Server side" and click Synthesize.`
        );
      } else {
        vscode.window.showInformationMessage('DigitalJS opened. Open a .v or .sv file to copy it automatically.');
      }
    })
  );
}

function getHtml() {
  return /* html */ `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta http-equiv="Content-Security-Policy"
        content="default-src 'none'; frame-src ${DIGITALJS_URL} https://*.tilk.eu; style-src 'unsafe-inline';">
  <style>
    html, body { margin: 0; padding: 0; height: 100%; overflow: hidden; background: #fff; }
    /* Render the site at 85% so the editor, schematic and toolbar all fit */
    iframe {
      border: 0;
      width: calc(100% / 0.85);
      height: calc(100% / 0.85);
      transform: scale(0.85);
      transform-origin: 0 0;
    }
  </style>
</head>
<body>
  <iframe src="${DIGITALJS_URL}" allow="clipboard-read; clipboard-write"></iframe>
</body>
</html>`;
}

function deactivate() {}

module.exports = { activate, deactivate };
