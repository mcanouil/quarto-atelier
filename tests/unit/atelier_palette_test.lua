--- Unit tests of the Atelier palette glue: the Sass copy of the preset
--- colours, the Sass map of the common tokens, and the tokens of each preset.
---
--- @license MIT
--- @copyright 2026 Mickaël Canouil
--- @author Mickaël Canouil

local helpers = require('helpers')
local equal = helpers.equal
local presets = helpers.loader.common('presets')

local here = debug.getinfo(1, 'S').source:match('^@(.*[/\\])') or './'
local extension = here .. '../../_extensions/atelier/'
local palette = dofile(extension .. 'palette.lua')

local cases = {}

--- Answer the text of a file of the extension.
--- @param path string Path under `_extensions/atelier/`
--- @return string
local function read(path)
  local file = assert(io.open(extension .. path, 'r'))
  local text = file:read('a')
  file:close()
  return text
end

--- Answer the Sass assignments of one block of `html/presets.scss`, by
--- variable. A value that follows the brand primary colour gives its preset
--- colour.
--- @param block string Sass source
--- @return table<string, string>
local function assignments(block)
  local values = {}
  for name, value in block:gmatch('%$([%w-]+):%s*(#%x+)%s*!default') do
    values[name] = value
  end
  for name, value in block:gmatch('%$([%w-]+):%s*if%(%$_atelier%-brand%-primary, %$primary, (#%x+)%)%s*!default') do
    values[name] = value
  end
  return values
end

--- Answer the Sass source of the branch of a preset and a scheme.
--- @param sass string Text of `html/presets.scss`
--- @param preset string
--- @param scheme 'light'|'dark'
--- @return string
local function branch(sass, preset, scheme)
  local start = assert(sass:find('@if $atelier-preset == ' .. preset .. ' {', 1, true), preset .. ' branch')
  local block = sass:sub(start):match('^(.-\n})\n')
  local split = block:find('} @else {', 1, true)
  if split == nil then
    return block
  end
  return scheme == 'dark' and block:sub(1, split) or block:sub(split)
end

cases['atelier-presets-scss-matches-preset-files'] = function()
  local sass = read('html/presets.scss')
  for _, preset in ipairs({ 'quarto', 'terminal' }) do
    local data = presets.read(preset, helpers.ctx())
    for _, scheme in ipairs({ 'light', 'dark' }) do
      local values = assignments(branch(sass, preset, scheme))
      local shared = assignments(branch(sass, preset, 'light'))
      local colours = data.scheme == 'dark' and data.dark or data[scheme]
      for token, name in pairs(palette.PRESET_VARIABLES) do
        if colours[token] ~= nil then
          equal(values[name], colours[token], preset .. ' ' .. scheme .. ' $' .. name .. ' (' .. token .. ')')
        end
      end
      for name, token in pairs(palette.PRESET_EXTRA[preset] or {}) do
        equal(values[name] or shared[name], colours[token], preset .. ' ' .. scheme .. ' $' .. name .. ' (' .. token .. ')')
      end
    end
  end
end

cases['atelier-presets-scss-matches-soft-alpha'] = function()
  local sass = read('html/presets.scss')
  for _, preset in ipairs({ 'quarto', 'terminal' }) do
    local block = branch(sass, preset, 'light') .. branch(sass, preset, 'dark')
    local value = block:match('%$atelier%-chrome%-accent%-soft%-alpha:%s*([%d.]+)%s*!default')
    equal(tonumber(value), palette.PRESET_SOFT_ALPHA[preset], preset .. ' $atelier-chrome-accent-soft-alpha')
  end
end

cases['atelier-theme-maps-kit-names'] = function()
  local sass = read('html/theme.scss')
  for name, token in pairs(palette.KIT_NAMES) do
    equal(sass:find('--atelier-' .. name .. ': var(--kit-' .. token .. ', ', 1, true) ~= nil, true,
      '--atelier-' .. name .. ' maps to --kit-' .. token)
  end
end

cases['atelier-kit-names-are-tokens'] = function()
  local known = {}
  for _, token in ipairs(helpers.loader.common('palette').TOKENS) do
    known[token] = true
  end
  for name, token in pairs(palette.KIT_NAMES) do
    equal(known[token], true, name .. ' maps to a kit token')
  end
end

cases['atelier-preset-tokens-from-files'] = function()
  local kit = helpers.loader.common('palette')
  for _, preset in ipairs({ 'quarto', 'terminal' }) do
    local data = presets.read(preset, helpers.ctx())
    for _, scheme in ipairs({ 'light', 'dark' }) do
      local painted = data.scheme == 'dark' and 'dark' or scheme
      local tokens = kit.resolve({ preset = preset }, painted, {}, {}, helpers.ctx())
      local atelier = palette.resolve({ scheme = painted, preset = preset, variables = {}, kit = tokens })
      for name, token in pairs(palette.KIT_NAMES) do
        equal(palette.hex(atelier[name], atelier.bg), tokens[token], preset .. ' ' .. scheme .. ' ' .. name)
      end
    end
  end
end

return cases
