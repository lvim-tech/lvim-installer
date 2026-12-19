-- lvim-installer: the live configuration table.
-- Holds the defaults; setup() merges user overrides into it in place, so every
-- require("lvim-installer.config") reader sees the effective values.
--
---@module "lvim-installer.config"

---@class LvimInstallerConfig
---@field title        string  The Package Manager panel's border-title text
---@field title_pos    "left"|"center"|"right"  Border-title alignment — every layout the same (default "center")
---@field popup_global table   Passed verbatim to lvim-ui.new()
---@field prompt       table   Unified prompt appearance (title_icon, snooze_ms, width)
---@field progress     table   Progress channel appearance (name, icon, spinner, header_hl)
---@field update_concurrency integer  Plugins updated at once during "Update all"
---@field check_on_open boolean  Check every tab for updates, in the background, on the panel's first open in a session
---@field bootstrap    LvimInstallerBootstrapConfig  The first-start install panel (close delay, build wait)
---@field ensure_installed string[]  Mason tools to install silently at setup (allowlist)
---@field browser     table   The Package Manager panel: `layout` = "area"|"float"|"bottom", `keys` = its row-action keys + the `g?` cheatsheet
---@field dock        LvimInstallerDockConfig  Dock integration (namespaced like lvim-dependencies' `config.dock`)
---@field tab_icons   table<string,string>  Browser tab-bar icons keyed by tab id (Nerd Font glyphs)
---@field action_icons table<string,string>  Inline action-row icons keyed by action label (Nerd Font glyphs)
---@field field_icons  table<string,string>  Inline detail-row icons keyed by field name (Nerd Font glyphs)

---@class LvimInstallerBootstrapConfig
---@field close_delay   integer  ms the finished first-start panel stays on screen
---@field build_timeout integer  ms the build phase waits for a build hook to report back
---@field build_hint    string   line shown under the build header while a build is running

---@class LvimInstallerDockConfig
---@field dock_stack boolean true = the browser is a managed dock-STACK consumer; false = geometry-only standalone
---@field force      table   Per-layout ANCHORED geometry overrides `{ float, area, bottom }` deep-merged over the central dock geometry

---@type LvimInstallerConfig
return {
    -- Mason tools (LSP / DAP / linter / formatter) to install silently at setup.
    ensure_installed = {},
    -- The Package Manager panel's border-title: its TEXT and alignment ("left" | "center" | "right").
    -- Layout-independent — float / area / bottom all render it the same (centered by default, like the
    -- other lvim-tech panels). The child confirm dialogs and the install prompt keep their own titles.
    title = "Package Manager",
    title_pos = "center",
    -- The Package Manager browser (the tabbed panel) — HOW it opens:
    --   "float"  — a centred modal window. DEFAULT.
    --   "area"   — the cmdline / minibuffer dock shared by the fzf pickers + LvimLsp nav (grows cmdheight,
    --              chrome/heirline above; the toolbars are C-j/C-k header sectors).
    --   "bottom" — a bottom dock floating over the last rows.
    -- Only `layout` lives here — the browser holds NO size of its own. The slot geometry of each layout
    -- (float width/height, area / bottom height) is the SINGLE central authority `lvim-utils.config.dock.geometry`,
    -- edited live from control-center's "Utils" panel; the browser resolves its slot via `lvim-utils.dock.slot`.
    browser = {
        layout = "float",
        -- The browser's own row-action keys (each is bound in BOTH cases, so the shortcut never depends on
        -- Shift) and the cheatsheet chord. The `g?` help window is built from THIS table, so a rebind shows
        -- up in it, and the footer legend carries a `help` chip.
        keys = {
            help = "g?", -- the set-wide cheatsheet chord (the panel owns the `g` prefix — see lvim-ui)
            reinstall = "r",
            install = "i",
            update = "u",
            delete = "d",
            browse = "b",
            graph = "t", -- the plugin's dependency tree (what it requires, what requires it)
            restore = "s", -- put the plugin back on the revision the active snapshot pins
        },
    },
    -- Dock integration, namespaced under `dock` (matching lvim-dependencies' `config.dock.*`).
    dock = {
        -- true = the browser is a full dock-STACK consumer (managed: cyclable <Leader>n/p/x/m, :LvimDock,
        -- one-visible-per-layout, no overlap with other docked UIs); false = geometry-only (the central dock.slot
        -- still sizes it + draws the backdrop, but it opens STANDALONE and is NOT registered in the stack).
        dock_stack = true,
        -- Per-plugin per-layout ANCHORED geometry overrides, deep-merged per field OVER the global
        -- `lvim-utils.config.dock.geometry.<layout>`; an empty {} = inherit the global unchanged. Each layout may
        -- carry: height, height_auto, backdrop = { enabled, mode, dim = { amount }, darken = { amount } }, auto_hide,
        -- keep_focus. FLOAT ALSO: width, width_auto. area/bottom are ALWAYS full-width — NO width/width_auto (ignored
        -- if set). Applies in BOTH dock_stack modes (even standalone forces its own size / backdrop).
        force = { float = {}, area = {}, bottom = {} },
    },
    -- Browser tab-bar icons, keyed by tab id. Nerd Font glyphs (verified single-width) — override any to taste.
    tab_icons = {
        plugin = "󰏖",
        parser = "󰙅",
        LSP = "󰒋",
        DAP = "󰃤",
        Linter = "󰍉",
        Formatter = "󰉣",
        Runtime = "󰜎",
        Compiler = "󰛦",
        snapshot = "󰄄",
    },
    -- Per-action icons for the browser's inline action rows (keyed by action label). Real Nerd glyphs.
    action_icons = { Update = "󰑐", Remove = "󰆴", ["Open source URL"] = "󰏌" },
    -- Per-field icons for the browser's inline detail rows (keyed by field name). Real Nerd glyphs.
    field_icons = {
        Status = "󰑐",
        State = "󰋼",
        ["Load time"] = "󰅐",
        Reason = "󰉁",
        Source = "󰘬",
        Path = "󰉋",
        Version = "󰓹",
        Priority = "󰅃",
        Outdated = "󰑐",
        Triggers = "󰉁",
        Deps = "󰌹",
        ["Required by"] = "󰌹",
        -- Mason package fields
        Installed = "󰓹",
        Latest = "󰚰",
        Purl = "󰏖",
        Description = "󰈙",
        Homepage = "󰏌",
        Languages = "󰗊",
        Categories = "󰓻",
        Executables = "󰆍",
        Pinned = "󰐃",
        Tracking = "󰊢",
    },
    prompt = {
        title_icon = "󰏗 ",
        snooze_ms = 5 * 60 * 1000,
        width = 0.9, -- fraction of the screen wide for BOTH prompt popups (the install offer + the "skipped" decline)
    },
    -- How many plugins to update at once during "Update all" (vim.pack has no
    -- concurrency option, so updates run in sequential batches of this size).
    update_concurrency = 4,
    -- On the panel's first open in a session, refresh the catalogues and run the update checks for every tab in
    -- the background, so "Outdated" means something without pressing "Check for updates" first.
    check_on_open = true,
    -- The FIRST-START install panel (the one the host loader drives through
    -- `lvim-installer.bootstrap.install`) — not the browser.
    bootstrap = {
        -- How long the finished panel stays on screen before it clears.
        close_delay = 4000,
        -- The build phase is ASYNC: a build hook reports through a callback, so the panel waits for
        -- it instead of counting a spawn as a success. This is the hard ceiling on that wait — a
        -- safety net, not an expected duration. A hook still silent after it is reported as timed
        -- out and the start continues; the build keeps running and the self-healing sweep picks up
        -- whatever it left unfinished.
        build_timeout = 10 * 60 * 1000,
        -- Shown under the build header while a native build is running, because that wait is the
        -- one part of a first start that looks like a hang.
        build_hint = "compiling native code — this runs once",
    },
    progress = {
        id = "lvim-installer",
        name = "Installer",
        icon = "󰏗",
        header_hl = "LvimNotifyHeaderInfo",
        spinner = { "\u{f0a9e}", "\u{f0a9f}", "\u{f0aa0}", "\u{f0aa1}", "\u{f0aa2}", "\u{f0aa3}", "\u{f0aa4}", "\u{f0aa5}" },
        icon_ok = "󰄬",
        icon_error = "󰅖",
        done_ttl = 4000,
    },
    popup_global = {
        -- Passed verbatim to lvim-ui.new() as per-open DEFAULTS. Only lvim-installer-SPECIFIC values live
        -- here — sizing caps (max_width/max_height), max_items, close_keys, position and markview all come from
        -- the SHARED lvim-utils `config.ui` defaults (the presenters read them), so nothing is duplicated or can
        -- drift. (An earlier `height = "auto"` here — the OLD string size model — reached ui.tabs as
        -- `{ fixed = "auto" }` and crashed `axis_size`; the popups auto-fit their content instead.)
        -- No `width` either: the small child popups (Delete/Reinstall/… confirm menus) AUTO-FIT their content.
        -- The BROWSER takes its slot from the central `lvim-utils.config.dock.geometry` and the install/decline
        -- prompts force their own size, so nothing here needs a shared fixed width (a leftover 0.8 only forced
        -- the confirm menus too wide).
        filetype = "lvim-installer-ui",

        icons = {
            bool_on = "󰄬",
            bool_off = "󰍴",
            select = "󰘮",
            number = "󰎠",
            string = "󰬴",
            action = " ",
            spacer = " ",
            expand_closed = " ",
            expand_open = " ",
            multi_selected = "󰄬",
            multi_empty = "󰍴",
            current = "󰅂",
        },

        labels = {
            navigate = "navigate",
            confirm = "confirm",
            cancel = "cancel",
            close = "close",
            toggle = "toggle",
            cycle = "cycle",
            edit = "edit",
            execute = "execute",
            tabs = "tabs",
        },

        keys = {
            down = "j",
            up = "k",
            confirm = "<CR>",
            cancel = "<Esc>",
            close = "q",
            tabs = { next = "l", prev = "h" },
            select = { confirm = "<CR>", cancel = "<Esc>" },
            multiselect = { toggle = "<Space>", confirm = "<CR>", cancel = "<Esc>" },
            list = { next_option = "<Tab>", prev_option = "<BS>" },
            back = "u",
        },

        highlights = {},
    },
}
