# Vendored sidekick.nvim

- Upstream: https://github.com/folke/sidekick.nvim
- Base commit: `3d80a47` (2026-09-08, "fix(terminal): set leftcol=0 on focus")

## Local changes

- `lua/sidekick/cli/session/rex.lua`: attach-only Rex backend, with `auto_attach()` to the oldest agent in Neovim's Rex window.
- `lua/sidekick/cli/session/init.lua`: registers the Rex backend when `REX_BLOCK` is set.

## Taking upstream changes

```sh
git clone https://github.com/folke/sidekick.nvim /tmp/sidekick-upstream
git -C /tmp/sidekick-upstream diff 3d80a47 origin/main
```

Apply what you want here, then update the base commit above.
