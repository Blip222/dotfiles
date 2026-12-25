return {
  'neovim/nvim-lspconfig',
  dependencies = {
    { 'mason-org/mason.nvim', opts = {} },
    'mason-org/mason-lspconfig.nvim',
    'WhoIsSethDaniel/mason-tool-installer.nvim',
    { 'j-hui/fidget.nvim', opts = { notification = { window = { winblend = 0 } } } },
    'hrsh7th/cmp-nvim-lsp',
  },
  config = function()
    local capabilities = require('cmp_nvim_lsp').default_capabilities()

    local servers = {
      lua_ls = {
        settings = {
          Lua = {
            completion = { callSnippet = 'Replace' },
            runtime = { version = 'LuaJIT' },
            workspace = {
              checkThirdParty = false,
              library = vim.api.nvim_get_runtime_file('', true),
            },
            diagnostics = { globals = { 'vim' }, disable = { 'missing-fields' } },
            format = { enable = false },
          },
        },
      },
      ruff = {},
      pylsp = {
        settings = {
          pylsp = {
            plugins = {
              pyflakes = { enabled = false },
              pycodestyle = { enabled = false },
              autopep8 = { enabled = false },
              yapf = { enabled = false },
              mccabe = { enabled = false },
              pylsp_mypy = { enabled = false },
              pylsp_black = { enabled = false },
              pylsp_isort = { enabled = false },
            },
          },
        },
      },
qmlls = {
    cmd = {
        '/usr/bin/qmlls6',
        '-I',
        '/usr/lib/qt6/qml',
    },
    on_attach = function(client, bufnr)
        client.server_capabilities.semanticTokensProvider = nil
    end,
},
      jdtls = {},
      bashls = {},
      ts_ls = {},
      jsonls = {},
      sqlls = {},
      terraformls = {},
      yamlls = {},
      dockerls = {},
      docker_compose_language_service = {},
      html = { filetypes = { 'html', 'twig', 'hbs' } },
    }

    -- Install LSP servers using LSP names; install other tools using Mason package names.
local mason_servers = vim.tbl_keys(servers)
 
mason_servers = vim.tbl_filter(function(server)
  return server ~= 'qmlls'
end, mason_servers)
 
require('mason-lspconfig').setup({
  ensure_installed = mason_servers,
  automatic_enable = false,
})
    require('mason-tool-installer').setup({
      ensure_installed = { 'stylua', 'shellcheck', 'shfmt', 'prettier', 'eslint_d' },
    })

    for server, config in pairs(servers) do
      config.capabilities = vim.tbl_deep_extend('force', {}, capabilities, config.capabilities or {})
      vim.lsp.config(server, config)
      vim.lsp.enable(server)
    end

    local group = vim.api.nvim_create_augroup('UserLspAttach', { clear = true })
    vim.api.nvim_create_autocmd('LspAttach', {
      group = group,
      callback = function(event)
        local buf = event.buf
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        local function map(keys, action, description)
          vim.keymap.set('n', keys, action, { buffer = buf, desc = 'LSP: ' .. description })
        end
        local telescope = require('telescope.builtin')
        map('gd', telescope.lsp_definitions, 'Goto Definition')
        map('gr', telescope.lsp_references, 'Goto References')
        map('gI', telescope.lsp_implementations, 'Goto Implementation')
        map('<leader>D', telescope.lsp_type_definitions, 'Type Definition')
        map('<leader>ds', telescope.lsp_document_symbols, 'Document Symbols')
        map('<leader>ws', telescope.lsp_dynamic_workspace_symbols, 'Workspace Symbols')
        map('<leader>rn', vim.lsp.buf.rename, 'Rename')
        map('<leader>ca', vim.lsp.buf.code_action, 'Code Action')
        map('K', vim.lsp.buf.hover, 'Hover Documentation')
        map('gD', vim.lsp.buf.declaration, 'Goto Declaration')
        map('<leader>wa', vim.lsp.buf.add_workspace_folder, 'Add Workspace Folder')
        map('<leader>wr', vim.lsp.buf.remove_workspace_folder, 'Remove Workspace Folder')
        map('<leader>wl', function()
          print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
        end, 'List Workspace Folders')

        if not client then return end
        local methods = vim.lsp.protocol.Methods
        if client:supports_method(methods.textDocument_documentHighlight) then
          local highlights = vim.api.nvim_create_augroup('UserLspHighlight_' .. buf, { clear = true })
          vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
            group = highlights, buffer = buf, callback = vim.lsp.buf.document_highlight,
          })
          vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
            group = highlights, buffer = buf, callback = vim.lsp.buf.clear_references,
          })
          vim.api.nvim_create_autocmd('LspDetach', {
            group = highlights, buffer = buf,
            callback = function()
              vim.lsp.buf.clear_references()
              vim.schedule(function()
                pcall(vim.api.nvim_clear_autocmds, { group = highlights, buffer = buf })
              end)
            end,
          })
        end
        if client:supports_method(methods.textDocument_inlayHint) then
          map('<leader>th', function()
            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = buf }), { bufnr = buf })
          end, 'Toggle Inlay Hints')
        end
      end,
    })
  end,
}
