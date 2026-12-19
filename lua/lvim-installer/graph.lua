-- lvim-installer.graph: the dependency graph as text.
--
-- `lvim-pkg` answers the graph (`plugin_graph()`); this only draws it, as the lines of a read-only viewer.
-- Pure: nothing here opens a window or reads the editor, so it is tested on plain tables.
--
---@module "lvim-installer.graph"

local M = {}

---@alias LvimInstallerGraph { nodes: table<string, { requires: string[], required_by: string[] }>, order: string[], cycles: string[][] }

--- Draw `name`'s neighbours along `edge` ("requires" or "required_by") as a tree, indented under `prefix`.
--- A plugin met again on the way down (a cycle) is marked and not followed.
---@param graph LvimInstallerGraph
---@param name string
---@param edge "requires"|"required_by"
---@param prefix string
---@param path table<string, boolean>  the plugins on the way down to here
---@param out string[]
local function branch(graph, name, edge, prefix, path, out)
    local kids = graph.nodes[name][edge]
    for i, kid in ipairs(kids) do
        local last = i == #kids
        local again = path[kid]
        out[#out + 1] = prefix .. (last and "└─ " or "├─ ") .. kid .. (again and "  ↺ cycle" or "")
        if not again then
            path[kid] = true
            branch(graph, kid, edge, prefix .. (last and "   " or "│  "), path, out)
            path[kid] = nil
        end
    end
end

--- The lines for one plugin: what it needs (the whole chain down) and what needs it (the whole chain up).
---@param graph LvimInstallerGraph
---@param name string
---@return string[]
function M.plugin(graph, name)
    local node = graph.nodes[name]
    if not node then
        return { name, "", "not a registered plugin" }
    end
    local out = { name, "" }
    for _, section in ipairs({ { "requires", "Requires" }, { "required_by", "Required by" } }) do
        local edge, title = section[1], section[2]
        out[#out + 1] = title .. (#node[edge] == 0 and "  —  nothing" or "")
        if #node[edge] > 0 then
            branch(graph, name, edge, "", { [name] = true }, out)
        end
        out[#out + 1] = ""
    end
    out[#out] = nil
    return out
end

--- The lines for the whole set: every dependency chain from the plugins nothing requires, the load order
--- of the plugins that take part in one, and the cycles. Plugins with no dependency either way are counted,
--- not listed.
---@param graph LvimInstallerGraph
---@return string[]
function M.all(graph)
    local linked, alone = {}, 0
    for name, node in pairs(graph.nodes) do
        if #node.requires > 0 or #node.required_by > 0 then
            linked[#linked + 1] = name
        else
            alone = alone + 1
        end
    end
    table.sort(linked)
    local out = {}
    if #linked == 0 then
        out[1] = "No plugin depends on another."
    else
        out[#out + 1] = "Dependency chains"
        for _, name in ipairs(linked) do
            if #graph.nodes[name].required_by == 0 then
                out[#out + 1] = name
                branch(graph, name, "requires", "", { [name] = true }, out)
            end
        end
        out[#out + 1] = ""
        out[#out + 1] = "Load order  (a plugin comes after everything it requires)"
        local n = 0
        local is_linked = {}
        for _, name in ipairs(linked) do
            is_linked[name] = true
        end
        for _, name in ipairs(graph.order) do
            if is_linked[name] then
                n = n + 1
                out[#out + 1] = string.format("%3d  %s", n, name)
            end
        end
    end
    if #graph.cycles > 0 then
        out[#out + 1] = ""
        out[#out + 1] = "Cycles"
        for _, c in ipairs(graph.cycles) do
            out[#out + 1] = "  " .. table.concat(c, " → ")
        end
    end
    out[#out + 1] = ""
    out[#out + 1] = string.format("%d plugins with no dependency either way", alone)
    return out
end

-- How many depth colours there are (LvimInstallerTreeDepth1..N); deeper levels start over.
local DEPTHS = 6

--- The highlight group of a nesting depth: the plugin asked about / a chain root is 1, what it needs 2, ….
---@param depth integer
---@return string
local function depth_group(depth)
    return "LvimInstallerTreeDepth" .. ((depth - 1) % DEPTHS + 1)
end

--- The highlights of the lines `M.plugin` / `M.all` draw, as `{ line, col_start, col_end, group }` (0-based,
--- bytes — what `lvim-ui.info` takes). Every nesting level has its own colour, and the guide lines
--- (`│ ├─ └─`) take the colour of the level they lead to; section titles, load-order numbers, cycles and the
--- closing count have their own.
---@param lines string[]
---@return table[]
function M.highlights(lines)
    local out = {}
    local function add(row, c0, c1, group)
        if c1 > c0 then
            out[#out + 1] = { line = row, col_start = c0, col_end = c1, group = group }
        end
    end
    local titles = { Requires = true, ["Required by"] = true, ["Dependency chains"] = true, Cycles = true }
    for i, line in ipairs(lines) do
        local row = i - 1
        local prefix = line:match("^([│ ]*[├└]─ )")
        local num, rest = line:match("^(%s*%d+)  (.+)$")
        if prefix then
            -- Each level is three characters wide; walk them to colour the guides one level at a time.
            local depth, col = 0, 0
            local chars = vim.fn.split(prefix, "\\zs")
            for k = 1, #chars, 3 do
                local width = #chars[k] + #chars[k + 1] + #chars[k + 2]
                depth = depth + 1
                add(row, col, col + width, depth_group(depth + 1))
                col = col + width
            end
            local name = line:sub(#prefix + 1)
            local cycle = name:find("  ↺ cycle", 1, true)
            add(row, #prefix, cycle and cycle - 1 + #prefix or #line, depth_group(depth + 1))
            if cycle then
                add(row, #prefix + cycle - 1, #line, "LvimInstallerOutdated")
            end
        elseif num then
            add(row, 0, #num, "LvimInstallerDetail")
            add(row, #num + 2, #line, depth_group(1))
        elseif titles[line] or line:match("^Required by  ") or line:match("^Load order") then
            add(row, 0, #line, "LvimInstallerSection")
        elseif line:match("^  .+ → ") then
            add(row, 0, #line, "LvimInstallerOutdated")
        elseif line:match("^%d+ plugins") or line:match("^No plugin") or line:match("^not a registered") then
            add(row, 0, #line, "LvimInstallerDetail")
        elseif line ~= "" then
            add(row, 0, #line, depth_group(1))
        end
    end
    return out
end

--- Open the viewer.
---@param name? string  one plugin; nil = the whole set
---@return nil
function M.show(name)
    local graph = require("lvim-pkg").plugin_graph()
    local lines = name and M.plugin(graph, name) or M.all(graph)
    require("lvim-ui").info(lines, {
        title = name and ("Dependencies · " .. name) or "Dependencies",
        highlights = M.highlights(lines),
    })
end

return M
