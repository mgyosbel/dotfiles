-- Interactive Python: iron.nvim REPL and molten-nvim for Jupyter kernels.
-- molten needs `pynvim` and `jupyter_client` in Neovim's Python host, and
-- `ipykernel` in each project venv; run :UpdateRemotePlugins after installing.
-- Create the host with:
--   python3 -m venv ~/.local/share/nvim/python-host
--   ~/.local/share/nvim/python-host/bin/pip install pynvim jupyter_client
local host = vim.fn.stdpath("data") .. "/python-host/bin/python"
if vim.fn.executable(host) == 1 then
  vim.g.python3_host_prog = host
end

return {
  {
    "Vigemus/iron.nvim",
    cmd = { "IronRepl", "IronRestart", "IronFocus", "IronHide" },
    keys = {
      { "<leader>rs", "<cmd>IronRepl<cr>", desc = "Start REPL", ft = "python" },
      { "<leader>rR", "<cmd>IronRestart<cr>", desc = "Restart REPL", ft = "python" },
      { "<leader>rh", "<cmd>IronHide<cr>", desc = "Hide REPL", ft = "python" },
      {
        "<leader>rr",
        function()
          require("iron.core").send_line()
        end,
        desc = "Send Line to REPL",
        ft = "python",
      },
      {
        "<leader>rr",
        function()
          require("iron.core").visual_send()
        end,
        mode = "v",
        desc = "Send Selection to REPL",
        ft = "python",
      },
      {
        "<leader>rf",
        function()
          require("iron.core").send_file()
        end,
        desc = "Send File to REPL",
        ft = "python",
      },
      {
        "<leader>rq",
        function()
          require("iron.core").close_repl()
        end,
        desc = "Quit REPL",
        ft = "python",
      },
    },
    config = function()
      local iron = require("iron.core")
      local view = require("iron.view")
      local python = require("iron.fts.python")
      iron.setup({
        config = {
          scratch_repl = true,
          repl_definition = {
            python = vim.fn.executable("ipython") == 1 and python.ipython or python.python3,
          },
          repl_open_cmd = view.split.vertical.botright(0.4),
        },
        highlight = { italic = true },
        ignore_blank_lines = true,
      })
    end,
  },
  {
    "folke/which-key.nvim",
    optional = true,
    opts = {
      spec = {
        { "<leader>j", group = "jupyter" },
      },
    },
  },
  {
    "benlubas/molten-nvim",
    version = "^1.0.0",
    build = ":UpdateRemotePlugins",
    ft = { "python", "markdown" },
    init = function()
      vim.g.molten_image_provider = "none"
      vim.g.molten_output_win_max_height = 20
      vim.g.molten_auto_open_output = false
      vim.g.molten_virt_text_output = true
      vim.g.molten_wrap_output = true
    end,
    keys = {
      { "<leader>ji", "<cmd>MoltenInit<cr>", desc = "Init Kernel" },
      { "<leader>je", "<cmd>MoltenEvaluateOperator<cr>", desc = "Evaluate Operator" },
      { "<leader>jl", "<cmd>MoltenEvaluateLine<cr>", desc = "Evaluate Line" },
      { "<leader>jc", "<cmd>MoltenReevaluateCell<cr>", desc = "Re-evaluate Cell" },
      { "<leader>jv", ":<C-u>MoltenEvaluateVisual<cr>gv", mode = "v", desc = "Evaluate Selection" },
      { "<leader>jo", "<cmd>noautocmd MoltenEnterOutput<cr>", desc = "Show Output" },
      { "<leader>jh", "<cmd>MoltenHideOutput<cr>", desc = "Hide Output" },
      { "<leader>jd", "<cmd>MoltenDelete<cr>", desc = "Delete Cell" },
    },
  },
}
