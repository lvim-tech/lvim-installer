-- The dependency graph drawn as text.

local graph = require("lvim-installer.graph")

describe("lvim-installer: the dependency graph as text")

local g = {
    nodes = {
        app = { requires = { "base", "ui" }, required_by = {} },
        ui = { requires = { "base" }, required_by = { "app" } },
        base = { requires = {}, required_by = { "app", "ui" } },
        alone = { requires = {}, required_by = {} },
    },
    order = { "alone", "base", "ui", "app" },
    cycles = {},
}

it("draws what a plugin needs and what needs it, down the whole chain", function()
    eq({
        "ui",
        "",
        "Requires",
        "└─ base",
        "",
        "Required by",
        "└─ app",
    }, graph.plugin(g, "ui"))
    local app = graph.plugin(g, "app")
    eq({ "app", "", "Requires", "├─ base", "└─ ui", "   └─ base", "", "Required by  —  nothing" }, app)
end)

it("says so for a plugin it does not know", function()
    eq({ "nope", "", "not a registered plugin" }, graph.plugin(g, "nope"))
end)

it("draws the whole set: chains from the roots, the load order, a count of the unlinked", function()
    eq({
        "Dependency chains",
        "app",
        "├─ base",
        "└─ ui",
        "   └─ base",
        "",
        "Load order  (a plugin comes after everything it requires)",
        "  1  base",
        "  2  ui",
        "  3  app",
        "",
        "1 plugins with no dependency either way",
    }, graph.all(g))
end)

it("marks a cycle and does not follow it, and lists it", function()
    local c = {
        nodes = {
            a = { requires = { "b" }, required_by = { "b" } },
            b = { requires = { "a" }, required_by = { "a" } },
        },
        order = { "b", "a" },
        cycles = { { "a", "b", "a" } },
    }
    eq({ "a", "", "Requires", "└─ b", "   └─ a  ↺ cycle", "", "Required by", "└─ b", "   └─ a  ↺ cycle" }, graph.plugin(c, "a"))
    local all = graph.all(c)
    eq("Cycles", all[#all - 3])
    eq("  a → b → a", all[#all - 2])
end)

it("colours each nesting level, and the guide lines with the level they lead to", function()
    local lines = graph.plugin(g, "app")
    local hl = graph.highlights(lines)
    local by_row = {}
    for _, h in ipairs(hl) do
        by_row[h.line] = by_row[h.line] or {}
        table.insert(by_row[h.line], h)
    end
    -- "app" is level 1, the title is a section, "├─ base" is level 2 (guide and name), "   └─ base" level 3
    eq("LvimInstallerTreeDepth1", by_row[0][1].group)
    eq("LvimInstallerSection", by_row[2][1].group)
    eq("LvimInstallerTreeDepth2", by_row[3][1].group)
    eq("LvimInstallerTreeDepth2", by_row[3][2].group)
    eq(0, by_row[3][1].col_start)
    eq("LvimInstallerTreeDepth2", by_row[5][1].group, "the guide of the first level")
    eq("LvimInstallerTreeDepth3", by_row[5][2].group, "the guide of the second level")
    eq("LvimInstallerTreeDepth3", by_row[5][3].group, "the name")
end)
