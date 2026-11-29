local M = {}

-- {{{ STATE
local State = {}
State.__index = State

function State.new()
    local instance = { registry = {}, config = nil }

    return setmetatable(instance, State)
end

function State:compute_order()
end

function State:prep()
    for comp, _ in pairs(self.config) do
        local def = self:get_component(comp)
        if def.prep then def.prep() end
    end
end

function State:init()
    for comp, _ in pairs(self.config) do
        local def = self:get_component(comp)
        if def.init then def.init() end
    end
end
function State:list_components()
    local components = {}
    for comp, _ in pairs(self.config) do
        components[#components+1] = comp
    end
    return components
end

function State:get_component(component_name)
    return self.registry[component_name]
end

function State:add_packages()
    local packages = {}

    for comp, _ in pairs(self.config) do
        local def = self:get_component(comp)
        for _, pack in ipairs(def.packages or {}) do
            packages[#packages+1] = pack
        end
    end

    vim.pack.add(packages)
end
-- }}}

-- {{{ REFERENCE
local Ref = {}
Ref.__index = Ref

function Ref.new(name)
    assert(type(name) == "string")
    return setmetatable({
        name = name,
    }, Ref)
end
-- }}}

-- {{{ COMPONENT
local Component = {}
Component.__index = Component

function Component.new(spec)
    local name = spec[1] or spec.name
    assert("string" == type(name), "Name must be a defined string")

    spec[1] = name
    spec.name = name

    local instance = {
        name = name,
        prep = spec.prep,
        init = spec.init,
        packages = spec.packages,
        _loaded = false,
        _instance = nil,
    }

    return setmetatable(instance, Component)
end

function Component:load()
    local repository = self.spec.repository
    if not repository then
        -- vim.notify('could not load aspect') 
        return
    end

    vim.pack.add({
        repository
    })

    local main = self.spec.main

    if main then
        local options = self.spec.options or {}
        local instance = require(main)
        self._instance = instance.setup(options)
    end

    local setup = self.spec.setup

    if setup then
        setup(self._instance)
    end


    self._loaded = true

    return self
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
end

function M.system (config)
    -- TODO: validate config shape
    state.config = config
    state:compute_order()
    state:prep()
    state:add_packages()
    state:init()
end
-- }}}

return M
