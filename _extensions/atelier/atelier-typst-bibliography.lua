--- Atelier - Typst Bibliography Filter
--- @module "atelier-typst-bibliography"
--- @license MIT
--- @copyright 2026 Mickaël Canouil
--- @author Mickaël Canouil
--- @brief Place the Typst bibliography, or leave it out.
--- @description A document with a bibliography and no citation, counting
--- `nocite` and the citations of workshop answers, gets no bibliography. A
--- document with a `#refs` div gets the bibliography in that div, under the
--- heading of the author, and the heading starts back matter, with no
--- divider. With no `#refs` div, the bibliography stays where Quarto puts it.

local atelier = require(quarto.utils.resolve_path('kit.lua'):gsub('%.lua$', ''))
local escape = atelier.loader.common('escape')

--- Answer the text of a metadata value that Quarto stores as raw Typst, as
--- the Typst template writes it.
--- @param value pandoc.MetaValue
--- @return string
local function raw_text(value)
  if pandoc.utils.type(value) == 'Inlines' then
    value = value:walk({
      RawInline = function(raw)
        return pandoc.Str(raw.text)
      end,
    })
  end
  return pandoc.utils.stringify(value)
end

--- Answer the Typst call of the bibliography, with no title.
--- @param meta pandoc.Meta
--- @return string
local function bibliography_call(meta)
  local entries = meta.bibliography
  if pandoc.utils.type(entries) ~= 'List' then
    entries = { entries }
  end
  local paths = {}
  for _, entry in ipairs(entries) do
    paths[#paths + 1] = escape.typst_string(raw_text(entry)) .. ','
  end
  local call = '#bibliography((' .. table.concat(paths, ' ') .. '), title: none'
  local style = meta.csl or meta.bibliographystyle
  if style ~= nil then
    call = call .. ', style: ' .. escape.typst_string(raw_text(style))
  end
  return call .. ')'
end

--- Answer whether the document cites a reference, in its blocks or in its
--- metadata, such as `nocite`.
--- @param doc pandoc.Pandoc
--- @return boolean
local function cites(doc)
  local found = false
  doc:walk({
    Cite = function()
      found = true
    end,
  })
  return found
end

--- Put the bibliography in the first top-level `#refs` div, and mark the
--- level-1 heading just before the div as back matter.
--- @param blocks pandoc.Blocks
--- @param call string The Typst call of the bibliography
--- @return pandoc.Blocks|nil The blocks, or nil with no top-level `#refs` div
local function place(blocks, call)
  for index, block in ipairs(blocks) do
    if block.t == 'Div' and block.identifier == 'refs' then
      block.content = pandoc.Blocks({ pandoc.RawBlock('typst', call) })
      local heading = index - 1
      while heading > 0 and blocks[heading].t == 'RawBlock' do
        heading = heading - 1
      end
      if heading > 0 and blocks[heading].t == 'Header' and blocks[heading].level == 1 then
        blocks:insert(heading, pandoc.RawBlock('typst', '#kit-back-matter-next.update(true)'))
      end
      return blocks
    end
  end
  return nil
end

--- @param doc pandoc.Pandoc
--- @return pandoc.Pandoc|nil
local function bibliography(doc)
  if doc.meta.bibliography == nil or doc.meta['suppress-bibliography'] then
    return nil
  end
  if not cites(doc) then
    doc.meta['suppress-bibliography'] = true
    return doc
  end
  -- Quarto writes the Typst bibliography after the body and ignores a `#refs`
  -- div, so the bibliography goes in the div and Quarto's copy is hidden.
  -- Upstream: https://github.com/quarto-dev/quarto-cli/issues/8710
  -- Remove when: the minimum Quarto version includes the fix.
  local blocks = place(doc.blocks, bibliography_call(doc.meta))
  if blocks == nil then
    return nil
  end
  doc.blocks = blocks
  doc.meta['suppress-bibliography'] = true
  return doc
end

return {
  { Pandoc = bibliography },
}
