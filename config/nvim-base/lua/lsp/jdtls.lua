-- Eclipse JDT LS (`brew install jdtls` on macOS).
-- The server needs Java 25+; project builds can keep using SDKMAN's selected JDK.
local java_binary = vim.fn.has("win32") == 1 and "java.exe" or "java"
local project_java_home = vim.env.JAVA_HOME
if not project_java_home or project_java_home == "" then
	local sdkman_dir = vim.env.SDKMAN_DIR or (vim.fn.expand("~") .. "/.sdkman")
	project_java_home = sdkman_dir .. "/candidates/java/current"
end
project_java_home = vim.uv.fs_realpath(project_java_home)

local project_runtimes = {}
if project_java_home and vim.fn.filereadable(project_java_home .. "/release") == 1 then
	local release = table.concat(vim.fn.readfile(project_java_home .. "/release"), "\n")
	local java_version = release:match('JAVA_VERSION="([^"]+)"')
	if java_version then
		local runtime_version = java_version:match("^1%.%d+") or java_version:match("^%d+")
		if runtime_version then
			project_runtimes[1] = {
				name = "JavaSE-" .. runtime_version,
				path = project_java_home,
				default = true,
			}
		end
	end
end

-- JDTLS_JAVA_HOME overrides the server JDK without changing JAVA_HOME.
local server_java_home = vim.env.JDTLS_JAVA_HOME
if (not server_java_home or server_java_home == "") and vim.fn.has("mac") == 1 then
	local brew = vim.fn.exepath("brew")
	if brew ~= "" then
		local brew_prefix = vim.fn.fnamemodify(brew, ":h:h")
		local homebrew_java_home = brew_prefix .. "/opt/openjdk/libexec/openjdk.jdk/Contents/Home"
		if vim.fn.executable(homebrew_java_home .. "/bin/" .. java_binary) == 1 then
			server_java_home = homebrew_java_home
		end
	end
end

vim.lsp.config("jdtls", {
	-- Keep nvim-lspconfig's Java filetype and Maven/Gradle root detection.
	cmd = function(dispatchers, config)
		local project_root = config.root_dir or vim.fn.getcwd()
		-- A full-path hash separates projects with the same directory name.
		local workspace_dir = vim.fn.stdpath("cache") .. "/jdtls/workspace/" .. vim.fn.sha256(project_root)
		local cmd = { "jdtls", "-data", workspace_dir }
		if server_java_home and server_java_home ~= "" then
			vim.list_extend(cmd, { "--java-executable", server_java_home .. "/bin/" .. java_binary })
		end
		for arg in (vim.env.JDTLS_JVM_ARGS or ""):gmatch("%S+") do
			table.insert(cmd, "--jvm-arg=" .. arg)
		end

		return vim.lsp.rpc.start(cmd, dispatchers, {
			cwd = config.cmd_cwd,
			env = config.cmd_env,
			detached = config.detached,
		})
	end,
	capabilities = require("cmp_nvim_lsp").default_capabilities(),
	settings = {
		java = {
			configuration = {
				runtimes = project_runtimes,
			},
			import = {
				gradle = {
					java = { home = project_java_home },
				},
			},
		},
	},
})

vim.lsp.enable("jdtls")
