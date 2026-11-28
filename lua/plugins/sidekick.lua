return {
  "folke/sidekick.nvim",
  dir = vim.fn.stdpath("config") .. "/vendor/sidekick.nvim",
  init = function()
    if vim.env.REX_BLOCK then
      -- In Rex, attach to an agent running in another pane of this window.
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        once = true,
        callback = function()
          require("lazy").load({ plugins = { "sidekick.nvim" } })
          require("sidekick.cli.session.rex").auto_attach()
        end,
      })
    end
  end,
  opts = {
    nes = { enabled = false },
  },
}
