-- PowerShell Editor Services LSP (Windows only for now)
--
-- The server is not published to the PowerShell Gallery. Extract
-- PowerShellEditorServices.zip from
-- https://github.com/PowerShell/PowerShellEditorServices/releases into
-- %LOCALAPPDATA%\PowerShellEditorServices (so that
-- ...\PowerShellEditorServices\PowerShellEditorServices\Start-EditorServices.ps1
-- exists), or set POWERSHELL_ES_BUNDLE_PATH to another extracted root.
-- A module already on $env:PSModulePath is used as a last resort.
--
-- Resolution is deferred to the first PowerShell buffer so startup does not
-- pay for spawning a shell, and a missing server warns once instead of
-- erroring on every buffer.
if vim.fn.has("win32") == 0 then
	return
end

local module = "PowerShellEditorServices"
local script = "Start-EditorServices.ps1"

local function find_start_script(shell)
	local function bundle_script(bundle_path)
		return ("%s/%s/%s"):format(bundle_path:gsub("\\", "/"), module, script)
	end

	local env_bundle = vim.env.POWERSHELL_ES_BUNDLE_PATH
	if env_bundle and env_bundle ~= "" then
		local path = bundle_script(env_bundle)
		if vim.uv.fs_stat(path) then
			return path
		end
		return nil, ("%s not found (from POWERSHELL_ES_BUNDLE_PATH)"):format(path)
	end

	local local_appdata = vim.env.LOCALAPPDATA
	if local_appdata and local_appdata ~= "" then
		local path = bundle_script(local_appdata .. "/" .. module)
		if vim.uv.fs_stat(path) then
			return path
		end
	end

	local out = vim.fn.system({
		shell, "-NoLogo", "-NoProfile", "-Command",
		("(Get-Module -ListAvailable -Name %s | Sort-Object Version -Descending | Select-Object -First 1).ModuleBase")
			:format(module),
	})
	local base = vim.v.shell_error == 0 and vim.trim(out or ""):gsub("\\", "/") or ""
	if base ~= "" and vim.uv.fs_stat(base .. "/" .. script) then
		return base .. "/" .. script
	end
	return nil, ("%s not found; extract the GitHub release zip into %%LOCALAPPDATA%%\\%s"):format(module, module)
end

local group = vim.api.nvim_create_augroup("dotfiles-powershell-es", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
	group = group,
	pattern = "ps1",
	once = true,
	callback = function()
		local shell = vim.fn.executable("pwsh") == 1 and "pwsh" or "powershell"
		local start_script, err = find_start_script(shell)
		if not start_script then
			vim.notify(("[powershell_es] %s; LSP disabled"):format(err), vim.log.levels.WARN)
			return
		end

		local cache = vim.fn.stdpath("cache"):gsub("\\", "/")
		local command = table.concat({
			("& '%s'"):format(start_script),
			("-LogPath '%s/powershell_es.log'"):format(cache),
			("-SessionDetailsPath '%s/powershell_es.session.json'"):format(cache),
			"-FeatureFlags @() -AdditionalModules @()",
			"-HostName nvim -HostProfileId 0 -HostVersion 1.0.0",
			"-Stdio -LogLevel Information",
		}, " ")

		vim.lsp.config("powershell_es", {
			-- Bypass so Windows PowerShell's default Restricted policy does not
			-- block Start-EditorServices.ps1 (scoped to this process only).
			cmd = { shell, "-NoLogo", "-NoProfile", "-ExecutionPolicy", "Bypass", "-Command", command },
			capabilities = require("cmp_nvim_lsp").default_capabilities(),
		})
		-- Enabling after startup re-fires FileType for already loaded buffers,
		-- so the current buffer attaches immediately.
		vim.lsp.enable("powershell_es")
	end,
})
