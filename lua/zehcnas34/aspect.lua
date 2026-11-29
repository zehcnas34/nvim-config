-- aspect: a tiny integrant-style component system for neovim config.
--
--   aspect.describe {
--       'name',
--       packages = { 'https://github.com/...' }, -- installed before any init
--       prep = function(opts) end,              -- runs before packages are added
--       init = function(opts) return value end, -- opts has refs resolved
--       halt = function(value, opts) end,       -- teardown, reverse order
--       spec = 'name/opts',                     -- zehcnas34.spec, checked before prep
--   }
--
--   aspect.system {
--       config = {},
--       themes = { colorscheme = 'modus' },
--       navigation = { theme = aspect.ref 'themes' }, -- navigation inits after themes
--   }
--
-- Only components named in the system config run. A component whose init
-- fails is reported, and every component that depends on it is skipped.

local M = {}

-- {{{ REFERENCE
local Ref = {}
Ref.__index = Ref
Ref.__tostring = function(self) return 'aspect.ref(' .. self.name .. ')' end

function Ref.new(name)
    assert(type(name) == 'string', 'aspect.ref expects a component name')
    return setmetatable({ name = name }, Ref)
end

local function is_ref(v)
    return getmetatable(v) == Ref
end

-- Collect the names of every ref nested anywhere inside `value`.
local function collect_refs(value, out, seen)
    out, seen = out or {}, seen or {}
    if is_ref(value) then
        out[value.name] = true
    elseif type(value) == 'table' and not seen[value] then
        seen[value] = true
        for _, v in pairs(value) do collect_refs(v, out, seen) end
    end
    return out
end

-- Return a copy of `value` with every ref replaced by `lookup(name)`.
local function resolve_refs(value, lookup)
    if is_ref(value) then
        return lookup(value.name)
    elseif type(value) == 'table' and getmetatable(value) == nil then
        local copy = {}
        for k, v in pairs(value) do copy[k] = resolve_refs(v, lookup) end
        return copy
    end
    return value
end
-- }}}

-- {{{ COMPONENT
local Component = {}
Component.__index = Component

function Component.new(spec)
    local name = spec[1] or spec.name
    assert(type(name) == 'string', 'component name must be a string')
    return setmetatable({
        name = name,
        packages = spec.packages or {},
        prep = spec.prep,
        init = spec.init,
        halt = spec.halt,
        spec = spec.spec, -- zehcnas34.spec for this component's opts
    }, Component)
end
-- }}}

-- {{{ STATE
local State = {}
State.__index = State

function State.new()
    return setmetatable({
        registry = {}, -- name -> Component
        config = {},   -- name -> opts (unresolved)
        order = {},    -- names in dependency order
        values = {},   -- name -> init result
        status = {},   -- name -> 'running' | 'failed' | 'skipped' | 'halted'
    }, State)
end

local function report(msg)
    vim.schedule(function() vim.notify('aspect: ' .. msg, vim.log.levels.ERROR) end)
end

-- Topologically sort the configured components. Ties are broken by name so
-- the order is stable between startups.
function State:compute_order()
    local deps = {}
    for name, opts in pairs(self.config) do
        if not self.registry[name] then
            error(string.format("aspect: component '%s' is configured but never described", name))
        end
        deps[name] = collect_refs(opts)
        for dep in pairs(deps[name]) do
            if self.config[dep] == nil then
                error(string.format("aspect: '%s' refers to '%s', which is not in the system", name, dep))
            end
        end
    end

    local names = vim.tbl_keys(self.config)
    table.sort(names)

    local order, mark = {}, {}
    local function visit(name, path)
        if mark[name] == 'done' then return end
        if mark[name] == 'visiting' then
            error('aspect: dependency cycle: ' .. table.concat(path, ' -> ') .. ' -> ' .. name)
        end
        mark[name] = 'visiting'
        path[#path + 1] = name
        local ds = vim.tbl_keys(deps[name])
        table.sort(ds)
        for _, d in ipairs(ds) do visit(d, path) end
        path[#path] = nil
        mark[name] = 'done'
        order[#order + 1] = name
    end
    for _, name in ipairs(names) do visit(name, {}) end

    self.order = order
    self.deps = deps
end

-- Check every component's opts against its spec before anything runs.
-- Refs are not resolved yet, so they are let through here.
function State:validate()
    local spec = require('zehcnas34.spec')
    for _, name in ipairs(self.order) do
        local def = self.registry[name]
        if def.spec then
            local msg = spec.explain(def.spec, self.config[name], { skip = is_ref, root = name })
            if msg then
                self.status[name] = 'invalid'
                report('invalid opts:\n' .. msg)
            end
        end
    end
end

function State:prep()
    for _, name in ipairs(self.order) do
        local def = self.registry[name]
        if def.prep and self.status[name] ~= 'invalid' then
            local ok, err = pcall(def.prep, self.config[name])
            if not ok then report(name .. ' prep failed: ' .. tostring(err)) end
        end
    end
end

function State:add_packages()
    local packages, seen = {}, {}
    for _, name in ipairs(self.order) do
        local packs = self.status[name] == 'invalid' and {} or self.registry[name].packages
        for _, pack in ipairs(packs) do
            local src = type(pack) == 'table' and pack.src or pack
            if not seen[src] then
                seen[src] = true
                packages[#packages + 1] = pack
            end
        end
    end
    if #packages > 0 then vim.pack.add(packages) end
end

function State:init_one(name)
    if self.status[name] == 'invalid' then return end
    for dep in pairs(self.deps[name]) do
        if self.status[dep] ~= 'running' then
            self.status[name] = 'skipped'
            report(string.format("%s skipped: dependency '%s' is %s", name, dep, self.status[dep] or 'missing'))
            return
        end
    end

    local def = self.registry[name]
    local opts = resolve_refs(self.config[name], function(dep) return self.values[dep] end)
    if def.init then
        local ok, result = pcall(def.init, opts)
        if not ok then
            self.status[name] = 'failed'
            report(name .. ' init failed: ' .. tostring(result))
            return
        end
        self.values[name] = result
    end
    -- a component with no init still counts as running, its value is `true`
    if self.values[name] == nil then self.values[name] = true end
    self.status[name] = 'running'
end

function State:init()
    for _, name in ipairs(self.order) do self:init_one(name) end
end

function State:halt()
    for i = #self.order, 1, -1 do
        local name = self.order[i]
        local def = self.registry[name]
        if self.status[name] == 'running' and def.halt then
            local ok, err = pcall(def.halt, self.values[name], self.config[name])
            if not ok then report(name .. ' halt failed: ' .. tostring(err)) end
        end
        self.status[name] = 'halted'
        self.values[name] = nil
    end
end
-- }}}

-- {{{ API
local state = State.new()

function M.ref(name)
    return Ref.new(name)
end

function M.describe(spec)
    local component = Component.new(spec)
    state.registry[component.name] = component
    return component
end

--- Start a system. `config` maps component name -> opts; a value of `false`
--- leaves that component out, which makes conditional components easy.
function M.system(config)
    assert(type(config) == 'table', 'aspect.system expects a table')
    local active = {}
    for name, opts in pairs(config) do
        if opts ~= false then active[name] = opts == true and {} or opts end
    end
    state.config = active
    state.values, state.status = {}, {}
    state:compute_order()
    state:validate()
    state:prep()
    state:add_packages()
    state:init()
    return state.values
end

--- The init result of a running component.
function M.get(name)
    return state.values[name]
end

function M.halt()
    state:halt()
end

--- Inspect the running system: order and status of each component.
function M.status()
    local out = {}
    for _, name in ipairs(state.order) do
        out[#out + 1] = { name = name, status = state.status[name], deps = vim.tbl_keys(state.deps[name] or {}) }
    end
    return out
end

vim.api.nvim_create_user_command('AspectStatus', function()
    local lines = {}
    for _, c in ipairs(M.status()) do
        local deps = #c.deps > 0 and (' <- ' .. table.concat(c.deps, ', ')) or ''
        lines[#lines + 1] = string.format('%-12s %s%s', c.name, c.status or '?', deps)
    end
    vim.notify(table.concat(lines, '\n'))
end, { desc = 'Show aspect component status' })
-- }}}

return M
