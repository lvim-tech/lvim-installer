-- lvim-installer: shared lvim-ui instance.
-- Lazily created on first access so lvim-ui is not required at load time.
--
---@module "lvim-installer.ui"

local config = require("lvim-installer.config")

local _instance = nil

--- Returns the shared lvim-ui instance (created once via .new()).
---@return table
local function get()
    if _instance then
        return _instance
    end
    _instance = require("lvim-ui").new(config.popup_global)
    return _instance
end

--- Invalidate the cached instance so the next get() rebuilds it.
---@return nil
local function reset()
    _instance = nil
end

return { get = get, reset = reset }
