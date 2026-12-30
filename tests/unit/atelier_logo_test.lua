--- Unit tests of the website lookup of `logo.lua` on Quarto 2, which gives the
--- project maps to a filter in the document metadata only.
---
--- @license MIT
--- @copyright 2026 Mickaël Canouil
--- @author Mickaël Canouil

local helpers = require('helpers')
local equal = helpers.equal

local here = debug.getinfo(1, 'S').source:match('^@(.*[/\\])') or './'
local extension = here .. '../../_extensions/atelier/'

local cases = {}

--- Run a function with a new copy of `logo.lua`, as Quarto 2 loads it.
--- @param fn fun(logo: table)
local function with_logo(fn)
  local saved = _G.quarto
  _G.quarto = {
    version = '0.48.0',
    utils = { resolve_path = function(path) return extension .. path end },
  }
  package.loaded[extension .. 'kit'] = dofile(extension .. 'kit.lua')
  local ok, err = pcall(function() fn(dofile(extension .. 'logo.lua')) end)
  package.loaded[extension .. 'kit'] = nil
  _G.quarto = saved
  if not ok then
    error(err, 0)
  end
end

--- Parse YAML text into Pandoc metadata.
--- @param text string
--- @return table
local function parse(text)
  return pandoc.read('---\n' .. text .. '\n---\n', 'markdown').meta
end

cases['atelier-logo-website-from-metadata'] = function()
  with_logo(function(logo)
    local meta = parse('website:\n  title: My site')
    equal(logo.in_website(meta), true, 'in_website')
    equal(logo.site_title(meta), 'My site', 'site_title')
  end)
end

cases['atelier-logo-site-logos-from-metadata'] = function()
  with_logo(function(logo)
    local meta = parse('website:\n  navbar:\n    logo: a.png\n    logo-alt: Nav\n  sidebar:\n    - logo: b.png\n      logo-alt: Side')
    local logos = logo.site_logos(meta)
    equal(#logos, 2, 'number of logos')
    equal(logos[1].light, 'a.png', 'navbar logo')
    equal(logos[1].alt, 'Nav', 'navbar alt')
    equal(logos[2].light, 'b.png', 'sidebar logo')
    equal(logos[2].alt, 'Side', 'sidebar alt')
  end)
end

cases['atelier-logo-no-website'] = function()
  with_logo(function(logo)
    local meta = parse('title: A page')
    equal(logo.in_website(meta), false, 'in_website')
    equal(logo.site_title(meta), nil, 'site_title')
    equal(#logo.site_logos(meta), 0, 'number of logos')
  end)
end

return cases
