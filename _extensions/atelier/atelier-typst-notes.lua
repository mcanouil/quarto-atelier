--- Atelier - Typst Notes Filter
--- @module "atelier-typst-notes"
--- @license MIT
--- @copyright 2026 Mickaël Canouil
--- @author Mickaël Canouil
--- @brief Mark the blocks that margin notes sit beside in Typst.
--- @description A Typst page has no note column, so a margin note sits
--- beside the block that holds it or follows it. The filter runs at `pre-ast`,
--- where the document is plain Pandoc and a figure still shows its
--- attributes. It writes no Typst: it wraps blocks in plain divs, which
--- `atelier-typst-margins.lua` turns into calls of `typst/local-layout.typ`
--- after Quarto has written its `note` calls.
---
--- - `.atelier-beside`: a paragraph and its notes, with the block margin
---   content before it in a first `.atelier-beside-note` div.
--- - `.atelier-margin-block`: block margin content with no paragraph after it.
--- - `.atelier-notes-flush`: after a block whose inside the filter does not
---   change, such as a table, so its inline notes show after it.
---
--- An inline note is a `.column-margin` or `.aside` span, a footnote under
--- `reference-location: margin`, or a citation under
--- `citation-location: margin`.
--- Remove when: never. The local layout is Atelier design.

local MARGIN_CLASSES = { 'column-margin', 'aside' }

--- The identifier prefixes of Quarto's cross-reference types: floats,
--- callouts, theorems, proofs, equations and sections. `crossref.custom`
--- adds the keys of the custom types of a document.
local CROSSREF_PREFIXES = {
  'fig', 'tbl', 'lst', 'nte', 'wrn', 'cau', 'tip', 'imp', 'prf', 'rem', 'sol',
  'thm', 'lem', 'cor', 'prp', 'cnj', 'def', 'exm', 'exr', 'alg', 'eq', 'sec',
}

--- @type table<string, boolean>
local crossref_prefixes = {}

--- @type { references: boolean, citations: boolean }
local margin = { references = false, citations = false }

--- @param class string
--- @param blocks pandoc.Blocks|pandoc.Block[]
--- @return pandoc.Div
local function mark(class, blocks)
  return pandoc.Div(blocks, pandoc.Attr('', { class }))
end

--- @param el pandoc.Div|pandoc.Span|pandoc.Image
--- @return boolean
local function in_margin(el)
  for _, class in ipairs(MARGIN_CLASSES) do
    if el.classes:includes(class) then
      return true
    end
  end
  return false
end

--- Whether a block is an image alone, as a paragraph or a figure.
--- @param block pandoc.Block
--- @return boolean
local function lone_image(block)
  if block.t == 'Para' then
    return #block.content == 1 and block.content[1].t == 'Image'
  end
  return block.t == 'Figure'
end

--- @param block pandoc.Block|nil
--- @return boolean
local function margin_block(block)
  return block ~= nil and block.t == 'Div' and in_margin(block)
end

--- Whether an identifier names a cross-reference target.
--- @param identifier string
--- @return boolean
local function is_crossref(identifier)
  local prefix = identifier:match('^(%a+)%-')
  return prefix ~= nil and crossref_prefixes[prefix] == true
end

--- Whether a citation is a citation and not a cross-reference, which is a
--- `Cite` too at `pre-ast`.
--- @param cite pandoc.Cite
--- @return boolean
local function cites_a_source(cite)
  for _, citation in ipairs(cite.citations) do
    if not is_crossref(citation.id) then
      return true
    end
  end
  return false
end

--- Whether a block holds an inline note. The body of a footnote is not read:
--- a note in it shows in the footnote.
--- @param block pandoc.Block
--- @return boolean
local function holds_inline_note(block)
  local found = false
  local bare = block:walk({
    Note = function()
      found = found or margin.references
      return {}
    end,
  })
  bare:walk({
    Span = function(span)
      found = found or in_margin(span)
    end,
    Cite = function(cite)
      found = found or (margin.citations and cites_a_source(cite))
    end,
  })
  return found
end

--- Whether the filter keeps the inside of a div as it is: a cross-reference
--- target, such as a float, whose caption must stay its caption.
--- @param div pandoc.Div
--- @return boolean
local function is_float(div)
  return is_crossref(div.identifier)
end

local place

--- @param items pandoc.List<pandoc.Blocks>
--- @return pandoc.List<pandoc.Blocks>
local function place_items(items)
  for index, item in ipairs(items) do
    items[index] = place(item)
  end
  return items
end

--- Move the margin spans of a heading, and its footnotes under margin
--- references, out of the heading, so that they show once, under it.
--- @param header pandoc.Header
--- @return pandoc.Header, pandoc.Blocks
local function heading_notes(header)
  local moved = pandoc.Blocks({})
  header = header:walk({
    Span = function(span)
      if in_margin(span) then
        moved:insert(pandoc.Para(span.content))
        return {}
      end
    end,
    Note = function(note)
      if margin.references then
        moved:extend(note.content)
        return {}
      end
    end,
  })
  return header, moved
end

--- Answer a block with the marks inside it, and whether its inline notes
--- need a flush mark after it.
--- @param block pandoc.Block
--- @return pandoc.Block, boolean
local function place_inside(block)
  if block.t == 'Div' and not is_float(block) or block.t == 'BlockQuote' then
    block.content = place(block.content)
    return block, false
  end
  if block.t == 'BulletList' or block.t == 'OrderedList' then
    block.content = place_items(block.content)
    return block, false
  end
  if block.t == 'DefinitionList' then
    local flush = false
    for _, item in ipairs(block.content) do
      flush = flush or holds_inline_note(pandoc.Plain(item[1]))
      item[2] = place_items(item[2])
    end
    return block, flush
  end
  return block, holds_inline_note(block)
end

--- @param blocks pandoc.Blocks
--- @return pandoc.Blocks
place = function(blocks)
  local out = pandoc.Blocks({})
  local index = 1
  while index <= #blocks do
    local block = blocks[index]
    if margin_block(block) then
      local run = pandoc.Blocks({ block })
      while margin_block(blocks[index + 1]) do
        index = index + 1
        run:insert(blocks[index])
      end
      local following = blocks[index + 1]
      if following ~= nil and following.t == 'Para' and not lone_image(following) then
        out:insert(mark('atelier-beside', { mark('atelier-beside-note', run), following }))
        index = index + 1
      else
        out:insert(mark('atelier-margin-block', run))
      end
    elseif (block.t == 'Para' or block.t == 'Plain') and not lone_image(block) and holds_inline_note(block) then
      out:insert(mark('atelier-beside', { block }))
    elseif block.t == 'Header' then
      local header, moved = heading_notes(block)
      out:insert(header)
      if #moved > 0 then
        out:insert(mark('atelier-margin-block', moved))
      end
      if holds_inline_note(header) then
        out:insert(mark('atelier-notes-flush', {}))
      end
    else
      local placed, flush = place_inside(block)
      out:insert(placed)
      if flush then
        out:insert(mark('atelier-notes-flush', {}))
      end
    end
    index = index + 1
  end
  return out
end

--- Read the location options that Quarto does not give filters.
-- Quarto has no Lua API for `reference-location` and `citation-location`, so
-- this reads them from Quarto's internal `param`, as `palette.lua` does for
-- the brand. Without `param`, margin references and citations are not
-- marked, and show as an aside at the end of the document.
-- Upstream: none filed.
-- Remove when: Quarto gives filters the values of `reference-location` and `citation-location`.
local function read_locations()
  if type(_G.param) ~= 'function' then
    return
  end
  margin.references = _G.param('reference-location', 'document') == 'margin'
  margin.citations = _G.param('citation-location', 'document') == 'margin'
end

--- @param doc pandoc.Pandoc
--- @return pandoc.Pandoc
local function mark_notes(doc)
  read_locations()
  for _, prefix in ipairs(CROSSREF_PREFIXES) do
    crossref_prefixes[prefix] = true
  end
  local crossref = doc.meta.crossref
  if type(crossref) == 'table' and type(crossref.custom) == 'table' then
    for _, custom in ipairs(crossref.custom) do
      if type(custom) == 'table' and custom.key ~= nil then
        crossref_prefixes[pandoc.utils.stringify(custom.key)] = true
      end
    end
  end
  if margin.references then
    doc.meta['atelier-margin-references'] = true
  end
  doc.blocks = place(doc.blocks)
  return doc
end

return {
  { Pandoc = mark_notes },
}
