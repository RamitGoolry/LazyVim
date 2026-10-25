return {
  {
    name = "neotest-vitest-local",
    dir = vim.fn.stdpath("config") .. "/lua/plugins/neotest-vitest",
  },
  -- {
  --   name = "neotest-hurl",
  --   dir = "/home/ramit/projects/neotest-hurl",
  -- },
  {
    "nvim-neotest/neotest",
    dependencies = {
      "nvim-neotest/nvim-nio",
      "nvim-lua/plenary.nvim",
      "antoinemadec/FixCursorHold.nvim",
      "nvim-treesitter/nvim-treesitter",
      "nvim-neotest/neotest-python",
      "nvim-neotest/neotest-plenary",
      "neotest-vitest-local",
      "neotest-hurl",
      "RamitGoolry/neotest-hurl",
      "rouge8/neotest-rust",
    },
    opts = function(_, opts)
      local neotest_python = require("neotest-python")
      local neotest_vitest = require("neotest-vitest")
      local neotest_hurl = require("neotest-hurl")
      local neotest_plenary = require("neotest-plenary")
      local neotest_rust = require("neotest-rust")

      opts.quickfix = {
        open = false,
      }

      opts.adapters = {
        neotest_python({
          dap = { justMyCode = false },
          runner = "pytest",
          python = function()
            return vim.fn.exepath("python3")
          end,
        }),
        neotest_vitest({
          filter_dir = function(name)
            return name ~= "node_modules"
          end,
        }),
        neotest_hurl(),
        neotest_plenary,
        neotest_rust({
          -- extra args passed to `cargo nextest run`
          args = { "--no-capture" },
        }),
      }

      return opts
    end,
  },
}
