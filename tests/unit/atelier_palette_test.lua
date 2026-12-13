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
--- variable.
--- @param block string Sass source
--- @return table<string, string>
local function assignments(block)
  local values = {}
  for name, value in block:gmatch('%$([%w-]+):%s*(#%x+)%s*!default') do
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

cases['atelier-chrome-reads-brand-colour-variables'] = function()
  local schemes = {
    light = { dark = '#1f4e79', ember = '#fdf8f4' },
    dark = { dark = '#1c1c1e', ember = '#f2842f' },
  }
  local brand = {}
  for scheme, colours in pairs(schemes) do
    brand[scheme] = {
      data = {
        color = { dark = colours.dark, palette = { ember = colours.ember } },
        defaults = { bootstrap = { defaults = {
          ['atelier-chrome-bg'] = '$dark',
          ['atelier-chrome-fg'] = '$brand-ember',
          ['atelier-chrome-accent'] = '$brand-ember',
        } } },
      },
      processedData = { color = { dark = colours.dark, ember = colours.ember } },
    }
  end
  local saved, saved_quarto = _G.param, _G.quarto
  local warnings = {}
  _G.quarto = { log = { warning = function(message) warnings[#warnings + 1] = message end } }
  _G.param = function(name)
    if name == 'brand' then
      return brand
    end
    return nil
  end
  local ok, err = pcall(function()
    for scheme, colours in pairs(schemes) do
      local tokens = palette.kit(scheme)
      equal(tokens.chrome, colours.dark, scheme .. ' chrome from $dark')
      equal(tokens['chrome-fg'], colours.ember, scheme .. ' chrome-fg from $brand-ember')
      equal(tokens['chrome-accent'], colours.ember, scheme .. ' chrome-accent from $brand-ember')
    end
    equal(#warnings, 0, 'no warning for a brand colour variable: ' .. table.concat(warnings, ' | '))
  end)
  _G.param, _G.quarto = saved, saved_quarto
  assert(ok, err)
end

cases['atelier-preset-chrome-accent-reads-brand'] = function()
  local saved, saved_quarto = _G.param, _G.quarto
  _G.quarto = { log = { warning = function() end } }
  local ok, err = pcall(function()
    for _, case in ipairs({
      { 'quarto', 'atelier-chrome-accent' },
      { 'terminal', 'atelier-chrome-accent' },
      { 'quarto', 'atelier-chrome-dark-accent' },
    }) do
      local preset, variable = case[1], case[2]
      local mode = {
        data = { color = {}, defaults = { bootstrap = { defaults = {
          ['atelier-preset'] = preset,
          [variable] = '#ffee99',
        } } } },
        processedData = { color = {} },
      }
      _G.param = function(name)
        if name == 'brand' then
          return { light = mode, dark = mode }
        end
        return nil
      end
      for _, scheme in ipairs({ 'light', 'dark' }) do
        equal(palette.kit(scheme)['chrome-accent'], '#ffee99', preset .. ' ' .. scheme .. ' ' .. variable)
      end
    end
  end)
  _G.param, _G.quarto = saved, saved_quarto
  assert(ok, err)
end

cases['atelier-unknown-brand-colour-name-warns'] = function()
  local saved, saved_quarto = _G.param, _G.quarto
  local warnings = {}
  _G.quarto = { log = { warning = function(message) warnings[#warnings + 1] = message end } }
  local mode = {
    data = { color = {}, defaults = { bootstrap = { defaults = {
      ['atelier-chrome-bg'] = '$nowhere',
      ['atelier-chrome-fg'] = '$brand-elsewhere',
    } } } },
    processedData = { color = {} },
  }
  _G.param = function(name)
    if name == 'brand' then
      return { light = mode, dark = mode }
    end
    return nil
  end
  local ok, err = pcall(function()
    palette.kit('light')
    local text = table.concat(warnings, ' | ')
    helpers.contains(text, 'no brand colour named "nowhere"', 'warning names the missing brand colour')
    helpers.contains(text, 'no palette colour named "elsewhere"', 'warning names the missing palette colour')
    helpers.contains(text, 'under `color.palette`', 'warning points at the palette')
  end)
  _G.param, _G.quarto = saved, saved_quarto
  assert(ok, err)
end

cases['atelier-default-pinned-chrome-accent-reaches-decks'] = function()
  local saved, saved_quarto = _G.param, _G.quarto
  _G.quarto = { log = { warning = function() end } }
  local defaults = { ['atelier-chrome'] = 'dark', ['atelier-chrome-dark-accent'] = '#ffee99' }
  local mode = { data = { color = {}, defaults = { bootstrap = { defaults = defaults } } }, processedData = { color = {} } }
  _G.param = function(name)
    if name == 'brand' then
      return { light = mode, dark = mode }
    end
    return nil
  end
  local ok, err = pcall(function()
    for _, scheme in ipairs({ 'light', 'dark' }) do
      local t = palette.resolve({ scheme = scheme, variables = defaults })
      equal(palette.kit(scheme)['chrome-accent'], palette.hex(t['navbar-accent'], t.bg), scheme .. ' pinned chrome accent')
    end
  end)
  _G.param, _G.quarto = saved, saved_quarto
  assert(ok, err)
end

return cases
