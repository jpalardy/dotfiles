-------------------------------------------------
-- slime
-------------------------------------------------

vim.g.slime_target = "tmux"
vim.g.slime_default_config = { socket_name = "default", target_pane = "{last}" }
vim.g.slime_dont_ask_default = 1

local function send_keys(text)
  local config = vim.b.slime_config
  vim.fn["slime#targets#tmux#send_keys"](config, text)
end
vim.keymap.set("n", "<c-c><c-l>", function() send_keys("C-l") end)
vim.keymap.set("n", "<c-c><c-u>", function() send_keys("C-u") end)
vim.keymap.set("n", "<c-c>q", function() send_keys("q") end)

-- cell
-- vim.g.slime_cell_delimiter = "%%"
-- vim.keymap.set("n", "<c-c>d", "<Plug>SlimeSendCell")

-------------------------------------------------
-- fugitive
-------------------------------------------------

vim.keymap.set("n", "\\d", ":Gvdiffsplit<CR>")

-------------------------------------------------
-- telescope
-------------------------------------------------

require("telescope").setup({
  defaults = {
    sorting_strategy = "ascending",
    layout_strategy = "vertical",
    layout_config = {
      prompt_position = "top",
    },
    mappings = {
      i = {
        ["<ESC>"] = "close",
      },
    },
  },
})

vim.keymap.set("n", "<space>f", ":Telescope find_files<CR>")
vim.keymap.set("n", "<space>/", ":Telescope live_grep<CR>")
vim.keymap.set("v", "<space>/", 'y:Telescope live_grep<CR><C-R>"')
vim.keymap.set("n", "<space>s", ":Telescope lsp_references<CR>")

vim.keymap.set("n", "<space>b", ":Telescope buffers<CR>")
vim.keymap.set("n", "<space>q", ":Telescope quickfix<CR>")
vim.keymap.set("n", "<space>g", ":Telescope git_status<CR>")
vim.keymap.set("n", "<space>d", ":Telescope diagnostics<CR>")

-- meta-pick
vim.keymap.set("n", "<space>t", ":Telescope builtin<CR>")
vim.keymap.set("n", "<space>'", ":Telescope resume<CR>")

-- open telescope bindings (_THIS_ file)
vim.keymap.set("n", "<space>?", function()
  local path = vim.fn.stdpath("config") .. "/lua/plugins.lua"
  vim.cmd("vsplit | view +44 " .. vim.fn.fnameescape(path))
  vim.cmd("normal! zt")
end)

-------------------------------------------------
-- lspconfig
-------------------------------------------------

-- https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#lsp-configs
do
  local elixir_ls_path = function()
    local executables = { "language_server.sh", "elixir-ls" }
    for _, exec in ipairs(executables) do
      if vim.fn.executable(exec) == 1 then
        return exec
      end
    end
    return executables[1]
  end
  vim.lsp.config("elixirls", {
    cmd = { elixir_ls_path() },
  })
end
vim.lsp.enable("elixirls")
vim.lsp.enable("zls")
vim.lsp.enable("gopls")
vim.lsp.enable("ts_ls")
vim.lsp.enable("elmls")
vim.lsp.enable("rust_analyzer")
vim.lsp.enable("r_language_server")
vim.lsp.enable("lua_ls")
vim.lsp.enable("roc_ls")

vim.opt.complete = ".,w,b,o"
vim.opt.autocomplete = true
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, ev.buf)
    end
    vim.notify(client.name .. " attached to buffer " .. ev.buf)
  end,
})
-- fix interference w/ telescope
vim.api.nvim_create_autocmd("FileType", {
  pattern = "TelescopePrompt",
  callback = function(args)
    vim.bo[args.buf].autocomplete = false
  end,
})
vim.diagnostic.config({ virtual_text = true, severity_sort = true })

-- border: urgh... works but so manual
local orig_util_open_floating_preview = vim.lsp.util.open_floating_preview
function vim.lsp.util.open_floating_preview(contents, syntax, opts, ...)
  opts = opts or {}
  opts.border = opts.border or "single"
  return orig_util_open_floating_preview(contents, syntax, opts, ...)
end

-- border LspInfo
require("lspconfig.ui.windows").default_options.border = "single"

-------------------------------------------------
-- conform
-------------------------------------------------

-- https://github.com/stevearc/conform.nvim?tab=readme-ov-file#formatters
require("conform").setup({
  log_level = vim.log.levels.INFO,
  formatters_by_ft = {
    elixir = { "mix" },
    lua = { "stylua" },
    json = { "fixjson" },
    zig = { "zigfmt" },
    html = { "prettier_html" },
    css = { "prettier" },
    graphql = { "prettier" },
    javascript = { "prettier" },
    typescript = { "prettier", lsp_format = "fallback" },
    r = { "air", lsp_format = "never" },
    roc = { "roc", lsp_format = "never" },
    ["*"] = { "trim_whitespace", "squeeze_blank_lines" },
  },
  formatters = {
    prettier_html = {
      inherit = "prettier",
      args = { "--stdin-filepath", "$FILENAME", "--print-width", "300" },
    },
    squeeze_blank_lines = {
      ---@diagnostic disable-next-line: unused-local
      format = function(self, ctx, lines, callback)
        local out_lines = {}
        for _, line in ipairs(lines) do
          if line ~= "" or out_lines[#out_lines] ~= "" then
            table.insert(out_lines, line)
          end
        end
        callback(nil, out_lines)
      end,
    },
  },
  default_format_opts = {
    lsp_format = "prefer",
  },
  format_after_save = function(bufnr)
    if vim.b[bufnr].disable_autoformat then
      return
    end
    return {}
  end,
})

vim.api.nvim_create_user_command("ToggleAutoformat", function()
  vim.b.disable_autoformat = not vim.b.disable_autoformat
  print("autoformat: " .. tostring(not vim.b.disable_autoformat))
end, {})

vim.keymap.set("n", ",f", function()
  require("conform").format({ async = true })
end)

vim.keymap.set("n", "<ESC>?", ":ConformInfo<CR>")

vim.keymap.set("n", "<f3>", function()
  local new_state = not vim.diagnostic.is_enabled()
  vim.diagnostic.enable(new_state)
  print("diagnostic: " .. tostring(new_state))
end)

-------------------------------------------------
-- nvim-lint
-------------------------------------------------

-- https://github.com/mfussenegger/nvim-lint#available-linters
require("lint").linters_by_ft = {
  awk = { "gawk" },
  fish = { "fish" },
  json = { "jsonlint" },
  lua = { "luac" },
  sh = { "shellcheck" },
  yaml = { "yamllint" },
}

vim.api.nvim_create_autocmd({ "BufWritePost", "FileType" }, {
  callback = function()
    require("lint").try_lint()
  end,
})

-- custom: gawk
require("lint").linters.gawk.args = { "-f-", "-Lno-ext" }

-- custom: .moe
require("lint").linters.moelint = {
  name = "moelint",
  cmd = "moelint",
  ignore_exitcode = true, -- set this to true if the linter exits with a code != 0 and that's considered normal.
  parser = require("lint.parser").from_errorformat("%f:%l:%c:%m", {
    source = "moelint",
    severity = vim.diagnostic.severity.WARN,
  }),
}
require("lint").linters_by_ft.moe = { "moelint" }

-- custom: .deck
require("lint").linters.decklint = {
  name = "decklint",
  cmd = "decklint",
  ignore_exitcode = true, -- set this to true if the linter exits with a code != 0 and that's considered normal.
  parser = require("lint.parser").from_errorformat("%f:%l:%c:%m", {
    source = "decklint",
    severity = vim.diagnostic.severity.WARN,
  }),
}
require("lint").linters_by_ft.deck = { "decklint" }

-------------------------------------------------
-- age
-------------------------------------------------

-- default to ENV vars...
require("age_secret").setup({})

-------------------------------------------------
-- mini.snippets
-------------------------------------------------

local gen_loader = require('mini.snippets').gen_loader
require('mini.snippets').setup({
  snippets = {
    gen_loader.from_file('~/.config/nvim/snippets/global.lua'),
    function(_) -- arg is context
      return {
        { prefix = 'td', body = os.date('%F') },
        { prefix = 'yd', body = os.date('%F', os.time() - 86400) },
        { prefix = 'ts', body = os.date('%s') },
      }
    end,
    gen_loader.from_lang(),
  },
  mappings = { expand = '<Tab>' },
})
