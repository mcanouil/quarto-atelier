--- Atelier - Chapter Header Filter
--- @module "atelier-chapter-header"
--- @license MIT
--- @copyright 2026 Mickaël Canouil
--- @author Mickaël Canouil
--- @brief Wire the common "In this chapter" list into the HTML pages of a book.
--- @description In an HTML book with `chapter-contents` on, the title block of
--- each chapter or appendix page lists the sections of the page, under the
--- `kit-in-this-chapter` label, through `common/lua/chapter-header.lua`.
--- Runs after the Quarto filters, when the headings carry their numbers.
---
--- Options under `extensions.atelier`:
--- - `chapter-contents`: `true` or `false` (default).
--- - `chapter-toc-depth`: heading levels under the chapter to list, 2 by default.

local atelier = require(quarto.utils.resolve_path('kit.lua'):gsub('%.lua$', ''))

local ctx = atelier.ctx
local chapter_header = atelier.loader.common('chapter-header')
local chapters = atelier.loader.common('chapters')
local meta_mod = atelier.loader.vendor('metadata')
local str = atelier.loader.vendor('string')

--- Answer whether the page is a chapter of a Quarto book. A filter does not
--- get `book` in the document metadata, so it also comes from the project
--- metadata.
--- @param meta pandoc.Meta
--- @return boolean
local function in_book(meta)
  if meta.book ~= nil then
    return true
  end
  local project = meta_mod.get_project_metadata()
  return project ~= nil and project.book ~= nil
end

--- Put the list of the sections of a book page in its title block.
--- @param doc pandoc.Pandoc
--- @return pandoc.Pandoc|nil
local function on_pandoc(doc)
  if not quarto.doc.is_format('html') or quarto.doc.is_format('revealjs') then
    return nil
  end
  local meta = doc.meta
  local block = meta['kit-title-block']
  if block == nil or not in_book(meta) then
    return nil
  end
  local options = meta.extensions and meta.extensions.atelier or {}
  if options['chapter-contents'] ~= true then
    return nil
  end
  local depth = chapters.toc_depth({
    ['chapter-toc-depth'] = options['chapter-toc-depth'] ~= nil and str.stringify(options['chapter-toc-depth']) or nil,
  }, ctx)
  local page = chapter_header.book(doc.blocks, depth, ctx)
  if page == nil or page.html == nil then
    return nil
  end
  block.contents = pandoc.MetaBlocks({ pandoc.RawBlock('html', page.html) })
  meta['kit-title-block'] = block
  doc.meta = meta
  return doc
end

return {
  { Pandoc = ctx.guard(on_pandoc) },
}
