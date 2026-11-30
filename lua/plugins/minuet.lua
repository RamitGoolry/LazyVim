return {
  "milanglacier/minuet-ai.nvim",
  event = "InsertEnter",
  opts = {
    provider = "openai_fim_compatible",
    provider_options = {
      openai_fim_compatible = {
        api_key = "DEEPSEEK_API_KEY", -- name of the env var, not the key itself
        name = "deepseek",
        optional = { max_tokens = 256, top_p = 0.9 },
      },
    },
    virtualtext = {
      auto_trigger_ft = { "*" },
      keymap = {
        accept = "<S-Tab>",
        accept_word = "<C-j>",
        dismiss = "<C-]>",
      },
    },
  },
}
