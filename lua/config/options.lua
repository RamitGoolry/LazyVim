vim.g.mapleader = ";"
vim.g.maplocalleader = ";"

vim.opt.autoread = true
vim.opt.swapfile = false

-- Over SSH, yank to the local machine's clipboard via OSC 52 (terminal escape sequence).
if vim.env.SSH_TTY or vim.env.SSH_CONNECTION then
  vim.opt.clipboard = "unnamedplus" -- LazyVim leaves this empty over SSH
  local osc52 = require("vim.ui.clipboard.osc52")
  -- shortcut: paste reads Neovim's own register, not the Mac clipboard (OSC 52 reads are blocked by most terminals); use Cmd+V for Mac content.
  local function paste() return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") } end
  vim.g.clipboard = {
    name = "OSC 52",
    copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
    paste = { ["+"] = paste, ["*"] = paste },
  }
end
