-- Python on top of the LazyVim lang.python extra (enabled in lazyvim.json).
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        basedpyright = {
          settings = {
            basedpyright = {
              -- Ruff owns import organization and lint diagnostics.
              disableOrganizeImports = true,
              analysis = {
                typeCheckingMode = "standard",
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,
                diagnosticMode = "openFilesOnly",
              },
            },
          },
        },
      },
    },
  },
  {
    "mason-org/mason.nvim",
    opts = { ensure_installed = { "basedpyright", "ruff", "mypy", "debugpy" } },
  },
  {
    "linux-cultist/venv-selector.nvim",
    opts = {
      options = {
        notify_user_on_venv_activation = true,
        -- Reactivate the last venv chosen for a project when reopening it.
        enable_cached_venvs = true,
        cached_venv_automatic_activation = true,
      },
      search = {
        project_venvs = {
          command = "fd '/bin/python$' $CWD --full-path --color never -HI -a -L --max-depth 4 -E /proc",
        },
      },
    },
  },
  {
    "mfussenegger/nvim-dap",
    optional = true,
    opts = function()
      local dap = require("dap")
      dap.configurations.python = dap.configurations.python or {}
      table.insert(dap.configurations.python, {
        type = "python",
        request = "launch",
        name = "pytest: current file",
        module = "pytest",
        args = { "${file}", "-q" },
        console = "integratedTerminal",
        justMyCode = false,
      })
    end,
  },
}
