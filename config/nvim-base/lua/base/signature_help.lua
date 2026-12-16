local api = vim.api
local method = 'textDocument/signatureHelp'
local group = api.nvim_create_augroup('DotfilesSignatureHelp', { clear = true })
local namespace = api.nvim_create_namespace('DotfilesSignatureHelp')
-- InsertLeavePre also runs when Ctrl+C ends Insert mode.
local close_events = { 'InsertLeavePre', 'BufLeave', 'LspDetach' }

return function(bufnr)
	local filter = { bufnr = bufnr, method = method }
	if not vim.lsp.get_clients(filter)[1] then return end
	-- Several language servers can attach to the same buffer.
	if #api.nvim_get_autocmds({ group = group, buffer = bufnr }) > 0 then return end

	local preview
	local last_cursor
	local generation = 0

	local function close()
		if preview and api.nvim_win_is_valid(preview.win) then
			api.nvim_win_close(preview.win, true)
		end
		preview = nil
	end

	local function show(result, triggers)
		local signature = result.signatures[(result.activeSignature or 0) + 1] or result.signatures[1]
		local row = api.nvim_win_get_cursor(0)[1]

		-- Keep the window still when only the active parameter changes.
		local same_preview = preview and preview.label == signature.label and preview.row == row
		if not same_preview or not api.nvim_win_is_valid(preview.win) then
			local lines = vim.split(signature.label, '\n', { trimempty = true })
			local buf, win = vim.lsp.util.open_floating_preview(lines, nil, {
				anchor_bias = 'above',
				focusable = false,
				close_events = close_events,
				max_height = 3,
				border = 'none',
			})
			preview = { buf = buf, win = win, label = signature.label, row = row }
		end

		-- Neovim resolves both string and offset labels. Its range includes
		-- the opening Markdown fence, which the compact preview omits.
		local filetype = vim.bo[bufnr].filetype
		local _, range = vim.lsp.util.convert_signature_help_to_markdown_lines(result, filetype, triggers)
		api.nvim_buf_clear_namespace(preview.buf, namespace, 0, -1)
		if range then
			vim.hl.range(preview.buf, namespace, 'LspSignatureActiveParameter',
				{ range[1] - 1, range[2] }, { range[3] - 1, range[4] })
			-- Scroll long signatures to the active parameter.
			api.nvim_win_set_cursor(preview.win, { range[1], range[2] })
		end
	end

	local function request_signature(version)
		-- Discard delayed requests and replies after a newer refresh or reset.
		local function stale()
			return version ~= generation or api.nvim_get_current_buf() ~= bufnr
		end
		if stale() then return end

		local client = vim.lsp.get_clients(filter)[1]
		if not client then return end

		local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
		client:request(method, params, function(err, result)
			if stale() then return end
			if err or not result or not result.signatures or not result.signatures[1] then
				close()
				return
			end
			local triggers = vim.tbl_get(client.server_capabilities, 'signatureHelpProvider', 'triggerCharacters')
			show(result, triggers)
		end, bufnr)
	end

	local function refresh()
		local row, col = unpack(api.nvim_win_get_cursor(0))
		local tick = api.nvim_buf_get_changedtick(bufnr)
		local previous = last_cursor
		last_cursor = { row = row, col = col, tick = tick }

		-- Ordinary typing stays on the same parameter. Recheck on delimiters,
		-- deletion, cursor navigation and entering an existing call.
		if previous and previous.row == row then
			if previous.tick == tick and previous.col == col then return end
			if previous.tick ~= tick and previous.col < col then
				local inserted = api.nvim_get_current_line():sub(previous.col + 1, col)
				if not inserted:find('[(),]') then return end
			end
		end

		generation = generation + 1
		local version = generation
		vim.defer_fn(function() request_signature(version) end, 50)
	end

	local function reset()
		generation = generation + 1
		last_cursor = nil
		close()
	end

	api.nvim_create_autocmd({ 'InsertEnter', 'CursorMovedI', 'TextChangedI', 'TextChangedP' }, {
		group = group, buffer = bufnr, callback = refresh,
	})
	api.nvim_create_autocmd(close_events, {
		group = group, buffer = bufnr, callback = reset,
	})
	vim.keymap.set('i', '<C-b>', function()
		reset()
		vim.lsp.buf.signature_help({
			anchor_bias = 'above',
			focusable = false,
			close_events = { 'CursorMovedI', 'InsertCharPre', 'InsertLeavePre', 'BufLeave' },
		})
	end, { buffer = bufnr, desc = 'Show signature with documentation' })
end
