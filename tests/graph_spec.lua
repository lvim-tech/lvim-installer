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
