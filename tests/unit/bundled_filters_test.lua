--- Unit tests of the bundled filters: each filter that an embedded tool
--- contributes runs through a wrapper in `bundled/`, a format names that
--- wrapper, and each format runs it at the `at:` position of the tool manifest.
--- An update of the embedded tools can add or move a filter, and without this
--- test the formats would skip it with no message.
---
--- The filters that the formats skip on purpose come from
--- `bundled_filters_skipped.lua`, so this file is the same in each repository
--- that bundles the tools.
---
--- @license MIT
--- @copyright 2026 Mickaël Canouil
--- @author Mickaël Canouil

local helpers = require('helpers')
local equal = helpers.equal

local here = debug.getinfo(1, 'S').source:match('^@(.*[/\\])') or './'
local skipped = dofile(here .. 'bundled_filters_skipped.lua')

local cases = {}

--- Answer the text of a file, or nil when it does not exist.
--- @param path string
--- @return string|nil
local function read(path)
  local file = io.open(path, 'r')
  if not file then
    return nil
  end
  local text = file:read('a')
  file:close()
  return text
end

--- Answer the metadata of a YAML file.
--- @param path string
--- @return table
local function yaml_file(path)
  local text = assert(read(path), path .. ': cannot open the file')
  return pandoc.read('---\n' .. text .. '\n---\n', 'markdown').meta
end

--- Answer the names in a directory, sorted, without hidden entries.
--- @param dir string
--- @return string[]
local function entries(dir)
  local names = {}
  for _, name in ipairs(pandoc.system.list_directory(dir)) do
    if not name:match('^%.') then
      names[#names + 1] = name
    end
  end
  table.sort(names)
  return names
end

--- Answer the path and the position of one entry of a `filters:` list.
--- A filter with no `at:` runs at the default position, written `default`.
--- @param entry any
--- @return string path
--- @return string at
local function filter_entry(entry)
  if pandoc.utils.type(entry) == 'table' and entry.path ~= nil then
    local at = entry.at and pandoc.utils.stringify(entry.at) or 'default'
    return pandoc.utils.stringify(entry.path), at
  end
  return pandoc.utils.stringify(entry), 'default'
end

--- Answer the problems of an extension directory, sorted.
--- @param ext_dir string Directory that holds `_extension.yml` and `bundled/`
--- @param skip table<string, string> Filters to skip, as `<tool>/<file>`
--- @return string[]
local function problems(ext_dir, skip)
  local found = {}

  local wrapper_of = {}
  for _, name in ipairs(entries(ext_dir .. '/bundled')) do
    if name:match('%.lua$') then
      local wrapper = 'bundled/' .. name
      local text = read(ext_dir .. '/' .. wrapper) or ''
      for target in text:gmatch("'%.%./_extensions/mcanouil/([%w%-]+/[%w%-%.]+%.lua)'") do
        wrapper_of[target] = wrapper
      end
    end
  end

  local positions_of = {}
  local formats = yaml_file(ext_dir .. '/_extension.yml').contributes.formats or {}
  for format, config in pairs(formats) do
    for _, entry in ipairs(config.filters or {}) do
      local path, at = filter_entry(entry)
      positions_of[path] = positions_of[path] or {}
      positions_of[path][format] = at
    end
  end

  local tools_dir = ext_dir .. '/_extensions/mcanouil'
  for _, tool in ipairs(entries(tools_dir)) do
    local manifest_path = tools_dir .. '/' .. tool .. '/_extension.yml'
    local contributes = read(manifest_path) and yaml_file(manifest_path).contributes or {}
    for _, entry in ipairs(contributes.filters or {}) do
      local path, at = filter_entry(entry)
      local target = tool .. '/' .. path
      local wrapper = wrapper_of[target]
      if skip[target] then
        goto next_filter
      end
      if not wrapper then
        found[#found + 1] = target .. ': no wrapper in bundled/ runs this filter'
      elseif not positions_of[wrapper] then
        found[#found + 1] = target .. ': no format names ' .. wrapper
      else
        for format, format_at in pairs(positions_of[wrapper]) do
          if format_at ~= at then
            found[#found + 1] = target
              .. ': the '
              .. format
              .. ' format runs '
              .. wrapper
              .. ' at '
              .. format_at
              .. ', but the tool asks for '
              .. at
          end
        end
      end
      ::next_filter::
    end
  end

  table.sort(found)
  return found
end

--- Answer the only extension directory under `_extensions/` of the repository.
--- @return string
local function extension_dir()
  local root = here .. '../../_extensions/'
  local names = entries(root)
  assert(#names == 1, root .. ': expected one extension directory, found ' .. #names)
  return root .. names[1]
end

--- Write a file, with its directories.
--- @param path string
--- @param text string
local function write(path, text)
  pandoc.system.make_directory(pandoc.path.directory(path), true)
  local file = assert(io.open(path, 'w'))
  file:write(text)
  file:close()
end

--- Write a small extension with one wrapper and two tools, and answer the
--- problems that `problems` finds in it.
--- @param manifest string Text of the `_extension.yml` of the extension
--- @param skip table<string, string>
--- @return string[]
local function fixture_problems(manifest, skip)
  return pandoc.system.with_temporary_directory('bundled-filters', function(dir)
    write(dir .. '/_extension.yml', manifest)
    write(dir .. '/bundled/alpha.lua', "load('../_extensions/mcanouil/alpha/alpha.lua')\n")
    write(
      dir .. '/_extensions/mcanouil/alpha/_extension.yml',
      'contributes:\n  filters:\n    - path: alpha.lua\n      at: post-quarto\n'
    )
    write(dir .. '/_extensions/mcanouil/beta/_extension.yml', 'contributes:\n  filters:\n    - beta.lua\n')
    write(dir .. '/_extensions/mcanouil/gamma/_extension.yml', 'contributes:\n  shortcodes:\n    - gamma.lua\n')
    return problems(dir, skip)
  end)
end

--- Answer an extension manifest whose common filters hold one entry.
--- @param alpha_entry string The YAML lines of the entry
--- @return string
local function manifest_with(alpha_entry)
  return 'contributes:\n  formats:\n    common:\n      filters:\n' .. alpha_entry .. '    html:\n      toc: true\n'
end

local ALPHA_RIGHT = '        - path: bundled/alpha.lua\n          at: post-quarto\n'

cases['bundled-filters-run'] = function()
  local found = problems(extension_dir(), skipped)
  if #found > 0 then
    error('bundled filter problems:\n' .. table.concat(found, '\n'), 0)
  end
end

cases['bundled-filters-flags-a-filter-with-no-wrapper'] = function()
  local found = fixture_problems(manifest_with(ALPHA_RIGHT), {})
  equal(table.concat(found, '\n'), 'beta/beta.lua: no wrapper in bundled/ runs this filter', 'problems')
end

cases['bundled-filters-skips-a-listed-filter'] = function()
  local found = fixture_problems(manifest_with(ALPHA_RIGHT), { ['beta/beta.lua'] = 'test' })
  equal(#found, 0, 'problems with beta skipped:\n' .. table.concat(found, '\n'))
end

cases['bundled-filters-flags-a-wrapper-no-format-names'] = function()
  local found = fixture_problems(manifest_with('        - other.lua\n'), { ['beta/beta.lua'] = 'test' })
  equal(table.concat(found, '\n'), 'alpha/alpha.lua: no format names bundled/alpha.lua', 'problems')
end

cases['bundled-filters-flags-a-wrong-position'] = function()
  local found = fixture_problems(manifest_with('        - bundled/alpha.lua\n'), { ['beta/beta.lua'] = 'test' })
  equal(
    table.concat(found, '\n'),
    'alpha/alpha.lua: the common format runs bundled/alpha.lua at default, but the tool asks for post-quarto',
    'problems'
  )
end

return cases
