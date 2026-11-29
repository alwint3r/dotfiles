# PowerShell LSP Setup (Windows)

`nvim-base` uses [PowerShell Editor Services](https://github.com/PowerShell/PowerShellEditorServices)
(`powershell_es`) for `.ps1` / `.psm1` / `.psd1` files. It is only set up on
Windows; other platforms skip it. The config lives in
`config/nvim-base/lua/lsp/powershell_es.lua`.

## Install on a new machine

The server is **not** on winget or the PowerShell Gallery (`Install-Module`
finds nothing). Use the GitHub release zip.

In PowerShell:

```powershell
$dest = "$env:LOCALAPPDATA\PowerShellEditorServices"
$zip  = "$env:TEMP\PowerShellEditorServices.zip"
Invoke-WebRequest https://github.com/PowerShell/PowerShellEditorServices/releases/latest/download/PowerShellEditorServices.zip -OutFile $zip
Expand-Archive $zip -DestinationPath $dest -Force
Remove-Item $zip
```

Check that this file exists:

    %LOCALAPPDATA%\PowerShellEditorServices\PowerShellEditorServices\Start-EditorServices.ps1

That's it. No environment variables or Neovim changes needed.

To upgrade, run the same script again (`-Force` overwrites the old files).

## How the server is found

When the first PowerShell buffer opens (not at startup), the config looks in:

1. `$env:POWERSHELL_ES_BUNDLE_PATH`, if set. Point it at the extracted root
   (the folder *containing* `PowerShellEditorServices\`) if you want the
   server somewhere other than the default.
2. `%LOCALAPPDATA%\PowerShellEditorServices`, the default location.
3. A `PowerShellEditorServices` module found through `Get-Module -ListAvailable`.

If nothing is found, you get a single warning and the LSP stays off for the
session. Restart Neovim after installing.

## Which shell runs the server

- `pwsh` (PowerShell 7) if it's on `PATH`, otherwise `powershell.exe`
  (Windows PowerShell 5.1). Both work.
- The server starts with `-ExecutionPolicy Bypass` (this process only), so the
  default `Restricted` policy doesn't block `Start-EditorServices.ps1`. No need
  to change the machine's execution policy.
- `-NoProfile` is used, so your PowerShell profile can't break the LSP handshake.

## Verify

Open a `.ps1` file and run `:checkhealth vim.lsp`, or `:lua =vim.lsp.get_clients({ bufnr = 0 })`.
You should see `powershell_es`. `K` on a function name should show hover info,
and unused variables should show up as diagnostics.

## Troubleshooting

- Server log: `powershell_es.log` in `stdpath('cache')`
  (`:lua =vim.fn.stdpath('cache')`).
- Neovim LSP log: `:lua vim.cmd.edit(vim.lsp.log.get_filename())`.
- "not found" warning even though it's installed: check the nested
  `PowerShellEditorServices\PowerShellEditorServices\` layout above. The zip
  should be extracted *into* `%LOCALAPPDATA%\PowerShellEditorServices`, not
  replace it.
