return {
  "milanglacier/minuet-ai.nvim",
  event = "InsertEnter",
  opts = {
    provider = "openai_compatible",
    request_timeout = 2.5,
    throttle = 1500, -- raise to cut cost / rate limits
    debounce = 600,
    provider_options = {
      openai_compatible = {
        api_key = "OPENROUTER_API_KEY", -- name of the env var, not the key itself
        end_point = "https://openrouter.ai/api/v1/chat/completions",
        model = "deepseek/deepseek-v4-flash",
        name = "Openrouter",
        optional = {
          max_tokens = 56,
          top_p = 0.9,
          provider = { sort = "throughput" },
          reasoning_effort = "none", -- no thinking, so the first token arrives fast
        },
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
