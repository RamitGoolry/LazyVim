local Config = require("sidekick.config")
local Util = require("sidekick.util")

-- Attach-only backend for agents running in other panes of Neovim's own Rex
-- window (a Rex "window" is a tab in the app). Rex calls a pane a block.
---@class sidekick.cli.muxer.Rex: sidekick.cli.Session
---@field rex_block string block id of the agent's pane
---@field rex_pid integer pid of the agent process
local M = {}
M.__index = M
M.priority = 10
M.external = true

---@param args string[]
---@param opts? vim.SystemOpts|{notify?:boolean}
local function rex(args, opts)
  local _, stdout = Util.exec(vim.list_extend({ "rex" }, args), vim.tbl_extend("force", { notify = false }, opts or {}))
  return stdout
end

---@param args string[]
local function rex_json(args)
  local ok, ret = pcall(vim.json.decode, rex(args) or "")
  return ok and type(ret) == "table" and ret or nil
end

function M:init()
  self.external = true
  self.priority = 10
end

function M:start()
  Util.warn("Rex support is attach-only: start the agent in a Rex pane next to Neovim first.")
end

-- Attaching only remembers the pane as the target; nothing opens in Neovim.
function M:attach() end

function M:is_running()
  return self.rex_pid ~= nil and vim.api.nvim_get_proc(self.rex_pid) ~= nil
end

---@return sidekick.cli.session.State[]
function M.sessions()
  local me = vim.env.REX_BLOCK
  local whoami = me and rex_json({ "whoami", "--json" })
  local window = whoami and whoami.window_id
  local list = window and rex_json({ "block", "ls", "-w", window, "--json" })
  if not list then
    return {}
  end

  local Procs = require("sidekick.cli.procs")
  local procs = Procs.new()
  local tools = Config.tools()
  local ret = {} ---@type sidekick.cli.session.State[]
  for _, block in ipairs(list.blocks or {}) do
    local id = block.block_id
    local info = id ~= me and rex_json({ "block", "call", "process", "-b", id })
    local child = info and info.child
    if child and child.pid then
      procs:walk(child.pid, function(proc)
        for _, tool in pairs(tools) do
          if tool:is_proc(proc) then
            ret[#ret + 1] = {
              id = "rex " .. id,
              cwd = proc.cwd or child.cwd,
              tool = tool,
              external = true,
              rex_block = id,
              rex_pid = proc.pid,
              mux_session = block.label,
              pids = Procs.pids(child.pid),
            }
            return true
          end
        end
      end)
    end
  end
  return ret
end

---@param text string
function M:send(text)
  -- Paste multi-line text so the agent doesn't submit at the first newline.
  local modes = rex_json({ "block", "call", "modes", "-b", self.rex_block })
  for _, mode in ipairs(modes and modes.modes or {}) do
    if mode.name == "bracketed_paste" and mode.set then
      text = "\27[200~" .. text .. "\27[201~"
      break
    end
  end
  local function send()
    rex({ "send", "-b", self.rex_block }, { stdin = text, notify = true })
  end
  if self.tool.mux_focus then
    rex({ "send", "-b", self.rex_block }, { stdin = "\27[I" }) -- focus-in, for tools that ignore input when unfocused
    vim.defer_fn(send, 50)
  else
    send()
  end
end

function M:submit()
  rex({ "send-key", "-b", self.rex_block, "enter" }, { notify = true })
end

function M:dump()
  local out = rex({ "capture", "-b", self.rex_block, "--trim", "--format=vt" })
  if not out then
    return
  end
  local lines = vim.split(out, "\n", { plain = true })
  local n = Config.cli.mux.dump or 2000
  return table.concat(vim.list_slice(lines, math.max(1, #lines - n + 1)), "\n")
end

-- Seconds each pid has been running, from ps's [[dd-]hh:]mm:ss elapsed time.
---@param pids integer[]
---@return table<integer, integer>
local function ages(pids)
  local lines = Util.exec({ "ps", "-o", "pid=,etime=", "-p", table.concat(pids, ",") }, { notify = false })
  local ret = {} ---@type table<integer, integer>
  for _, line in ipairs(lines or {}) do
    local pid, etime = line:match("^%s*(%d+)%s+(%S+)")
    if pid then
      local days, rest = etime:match("^(%d+)-(.*)$")
      local secs = 0
      for part in (rest or etime):gmatch("%d+") do
        secs = secs * 60 + tonumber(part)
      end
      ret[tonumber(pid)] = secs + (tonumber(days) or 0) * 86400
    end
  end
  return ret
end

-- Attach to the oldest agent next to Neovim, unless one is attached already.
function M.auto_attach()
  local State = require("sidekick.cli.state")
  if #State.get({ attached = true }) > 0 then
    return
  end
  local found = vim.tbl_filter(function(state)
    return state.session and state.session.backend == "rex"
  end, State.get({ started = true, external = true }))
  if #found > 1 then
    local age = ages(vim.tbl_map(function(s)
      return s.session.rex_pid
    end, found))
    table.sort(found, function(a, b)
      return (age[a.session.rex_pid] or 0) > (age[b.session.rex_pid] or 0)
    end)
  end
  if found[1] then
    State.attach(found[1])
  end
end

return M
