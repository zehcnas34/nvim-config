-- spec: a small clojure.spec-style validation library.
--
--   local s = require('zehcnas34.spec')
--
--   s.def('lsp/server', s.string)
--   s.def('lsp/opts', s.keys {
--       req = { servers = s.coll_of('lsp/server') },
--       opt = { excluded = s.map_of(s.string, s.boolean) },
--   })
--
--   s.valid('lsp/opts', opts)        --> boolean
--   s.explain_data('lsp/opts', opts) --> nil | { { path, pred, val, via, spec?, reason? }, ... }
--   s.explain('lsp/opts', opts)      --> nil | "servers[2]: expected lsp/server, got 42"
--   s.assert('lsp/opts', opts)       --> opts, or raises with the explain message
--
-- Anywhere a spec is expected you can pass a Spec, a registered name, or a
-- plain predicate function.

local M = {}

local registry = {}

local Spec = {}
Spec.__index = Spec
Spec.__tostring = function(self) return self.desc end

local function is_spec(v) return getmetatable(v) == Spec end

--- Create a spec from a description and a checker.
--- check(value, ctx, path, via) appends problems to ctx.problems.
local function new(desc, check)
    return setmetatable({ desc = desc, check = check }, Spec)
end

local function resolve(spec)
    if is_spec(spec) then return spec end
    if type(spec) == 'string' then
        local found = registry[spec]
        if not found then error(string.format("spec: '%s' is not defined", spec), 3) end
        return found
    end
    if type(spec) == 'function' then return M.pred('<fn>', spec) end
    error('spec: expected a spec, a spec name or a predicate, got ' .. type(spec), 3)
end

local function extend(path, key)
    local out = { unpack(path) }
    out[#out + 1] = key
    return out
end

local function problem(ctx, path, pred, val, via, reason)
    ctx.problems[#ctx.problems + 1] = { path = path, pred = pred, val = val, via = via, reason = reason }
end

-- Run a (possibly named) spec, tracking the names we pass through.
local function run(spec, val, ctx, path, via)
    if ctx.skip and ctx.skip(val) then return end
    local s = resolve(spec)
    if type(spec) == 'string' then via = extend(via, { name = spec, depth = #path }) end
    s.check(val, ctx, path, via)
end

-- {{{ registry
--- Register `spec` under `name`. Returns the spec.
function M.def(name, spec)
    assert(type(name) == 'string', 'spec.def expects a name')
    local s = resolve(spec)
    -- named specs report their name, so wrap to keep the original desc intact
    registry[name] = new(name, s.check)
    return registry[name]
end

function M.get(name) return registry[name] end
-- }}}

-- {{{ predicates
function M.pred(desc, f)
    return new(desc, function(val, ctx, path, via)
        local ok, res = pcall(f, val)
        if not ok or not res then problem(ctx, path, desc, val, via) end
    end)
end

local function type_pred(t) return M.pred(t, function(v) return type(v) == t end) end

M.any     = M.pred('any', function() return true end)
M.string  = type_pred('string')
M.number  = type_pred('number')
M.boolean = type_pred('boolean')
M.table   = type_pred('table')
M.fn      = type_pred('function')
M.integer = M.pred('integer', function(v) return type(v) == 'number' and v % 1 == 0 end)
M.list    = M.pred('list', function(v) return type(v) == 'table' and vim.islist(v) end)
-- }}}

-- {{{ combinators
--- Every spec must hold. Stops at the first failure, like s/and.
function M.and_(...)
    local specs = { ... }
    local descs = vim.tbl_map(function(s) return tostring(type(s) == 'string' and s or resolve(s)) end, specs)
    return new('and(' .. table.concat(descs, ', ') .. ')', function(val, ctx, path, via)
        for _, s in ipairs(specs) do
            local before = #ctx.problems
            run(s, val, ctx, path, via)
            if #ctx.problems > before then return end
        end
    end)
end

--- Tagged alternatives: s.or_ { 'name', s.string, 'names', s.coll_of(s.string) }
function M.or_(alts)
    assert(#alts % 2 == 0, 'spec.or_ expects tag/spec pairs')
    local tags = {}
    for i = 1, #alts, 2 do tags[#tags + 1] = alts[i] end
    return new('or(' .. table.concat(tags, ' | ') .. ')', function(val, ctx, path, via)
        local all = {}
        for i = 1, #alts, 2 do
            local sub = { problems = {}, skip = ctx.skip }
            run(alts[i + 1], val, sub, extend(path, alts[i]), via)
            if #sub.problems == 0 then return end
            vim.list_extend(all, sub.problems)
        end
        vim.list_extend(ctx.problems, all)
    end)
end

function M.nilable(spec)
    return new('nilable(' .. tostring(type(spec) == 'string' and spec or resolve(spec)) .. ')',
        function(val, ctx, path, via)
            if val ~= nil then run(spec, val, ctx, path, via) end
        end)
end

function M.enum(...)
    local values, set = { ... }, {}
    for _, v in ipairs(values) do set[v] = true end
    local shown = vim.tbl_map(vim.inspect, values)
    return M.pred('one of ' .. table.concat(shown, ', '), function(v) return set[v] == true end)
end

--- A list whose items all conform. opts: { min = n, max = n }
function M.coll_of(spec, opts)
    opts = opts or {}
    local desc = 'coll_of(' .. tostring(type(spec) == 'string' and spec or resolve(spec)) .. ')'
    return new(desc, function(val, ctx, path, via)
        if type(val) ~= 'table' or not vim.islist(val) then
            return problem(ctx, path, 'list', val, via)
        end
        if opts.min and #val < opts.min then
            problem(ctx, path, desc, val, via, string.format('needs at least %d item(s)', opts.min))
        end
        if opts.max and #val > opts.max then
            problem(ctx, path, desc, val, via, string.format('allows at most %d item(s)', opts.max))
        end
        for i, item in ipairs(val) do run(spec, item, ctx, extend(path, i), via) end
    end)
end

--- A table whose keys and values all conform.
function M.map_of(kspec, vspec)
    local desc = string.format('map_of(%s, %s)', tostring(kspec), tostring(vspec))
    return new(desc, function(val, ctx, path, via)
        if type(val) ~= 'table' then return problem(ctx, path, 'table', val, via) end
        for k, v in pairs(val) do
            run(kspec, k, ctx, extend(path, k), via)
            run(vspec, v, ctx, extend(path, k), via)
        end
    end)
end

--- A table with required and optional keys, each with its own spec.
--- closed = true also rejects keys that are not listed (catches typos).
function M.keys(opts)
    local req, opt = opts.req or {}, opts.opt or {}
    return new('keys', function(val, ctx, path, via)
        if type(val) ~= 'table' then return problem(ctx, path, 'table', val, via) end
        local names = vim.tbl_keys(req)
        table.sort(names)
        for _, k in ipairs(names) do
            if val[k] == nil then
                problem(ctx, path, 'keys', val, via, string.format("missing required key '%s'", k))
            else
                run(req[k], val[k], ctx, extend(path, k), via)
            end
        end
        for k, s in pairs(opt) do
            if val[k] ~= nil then run(s, val[k], ctx, extend(path, k), via) end
        end
        if opts.closed then
            for k in pairs(val) do
                if req[k] == nil and opt[k] == nil then
                    problem(ctx, extend(path, k), 'keys', val[k], via, string.format("unknown key '%s'", tostring(k)))
                end
            end
        end
    end)
end
-- }}}

-- {{{ checking
--- opts.skip(value) -> true lets a value through unchecked (e.g. unresolved refs).
function M.explain_data(spec, val, opts)
    local ctx = { problems = {}, skip = opts and opts.skip }
    run(spec, val, ctx, {}, {})
    if #ctx.problems == 0 then return nil end
    for _, p in ipairs(ctx.problems) do
        -- the innermost named spec that was applied to this exact value
        for i = #p.via, 1, -1 do
            if p.via[i].depth == #p.path then p.spec = p.via[i].name break end
        end
        p.via = vim.tbl_map(function(v) return v.name end, p.via)
    end
    return ctx.problems
end

function M.valid(spec, val, opts)
    return M.explain_data(spec, val, opts) == nil
end

--- Render a path like `servers[2].name`.
function M.path_str(path, root)
    local out = root or ''
    for _, k in ipairs(path) do
        if type(k) == 'number' then
            out = out .. '[' .. k .. ']'
        else
            out = out .. (out == '' and '' or '.') .. tostring(k)
        end
    end
    return out
end

local function show(v)
    local s = vim.inspect(v, { newline = ' ', indent = '' })
    return #s > 60 and s:sub(1, 57) .. '...' or s
end

function M.explain(spec, val, opts)
    local problems = M.explain_data(spec, val, opts)
    if not problems then return nil end
    local root = opts and opts.root or nil
    local lines = {}
    for _, p in ipairs(problems) do
        local where = M.path_str(p.path, root)
        where = where == '' and '' or where .. ': '
        if p.reason then
            lines[#lines + 1] = where .. p.reason
        else
            local expected = p.pred
            if p.spec and p.spec ~= p.pred then expected = p.spec .. ' (' .. p.pred .. ')' end
            lines[#lines + 1] = string.format('%sexpected %s, got %s', where, expected, show(p.val))
        end
    end
    return table.concat(lines, '\n')
end

function M.assert(spec, val, opts)
    local msg = M.explain(spec, val, opts)
    if msg then error('spec failed:\n' .. msg, 2) end
    return val
end
-- }}}

return M
