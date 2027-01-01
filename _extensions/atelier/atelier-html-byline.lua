--- Atelier - HTML Title Block Authors Filter
--- @module "atelier-html-byline"
--- @license MIT
--- @copyright 2026 Mickaël Canouil
--- @author Mickaël Canouil
--- @brief Put the authors in the title block of an HTML page.
--- @description Adds the authors of `_vendor/quarto-kit/authors.lua` to the
--- `kit-title-block` metadata that `atelier-html-parts.lua` writes, each photo
--- as a file next to the page. It also says whether the title names a region
--- of a website page.
--- It runs after the Quarto filters, because Quarto 2 gives `by-author`,
--- `labels` and the title of a book page only from there.

local atelier = require(quarto.utils.resolve_path('kit.lua'):gsub('%.lua$', ''))
local ctx = atelier.ctx
local template = atelier.loader.common('template')
local data_uri = atelier.loader.common('data-uri')
local authors = atelier.loader.common('authors')
local str = atelier.loader.vendor('string')

--- Answer the author display, with each photo as a file next to the page,
--- under the author label of the page (`Instructors` on a workshop page), or
--- nil when the page has no author.
--- @param meta pandoc.Meta
--- @return string|nil HTML
local function authors_html(meta)
  local list = atelier.with_places(authors.collect(meta, ctx))
  if #list == 0 then
    return nil
  end
  for _, author in ipairs(list) do
    local path = atelier.photo_path(author)
    if path ~= nil then
      quarto.doc.add_resource(data_uri.from_document(path))
    end
    author.photo = path
  end
  local heading = str.to_string(meta.labels and meta.labels.authors) or ''
  return '<div class="kit-meta-group" role="group" aria-labelledby="kit-meta-authors">'
    .. '<div class="quarto-title-meta-heading" id="kit-meta-authors">' .. str.escape_html(heading) .. '</div>'
    .. authors.html(list, { photos = true, marks = true, grouped = true }, ctx) .. '</div>'
end

--- Add the authors to the title block, and say whether the title names a
--- region of a website page. Quarto 2 gives `by-author`, `labels` and the
--- title of a book page from `post-quarto` only.
--- @param meta pandoc.Meta
--- @return pandoc.Meta|nil
local function on_meta(meta)
  local block = meta['kit-title-block']
  if block == nil then
    return nil
  end
  block.region = meta.title ~= nil and atelier.in_site(meta)
  local byline = authors_html(meta)
  if byline ~= nil then
    block.authors = template.block(byline)
  end
  meta['kit-title-block'] = block
  return meta
end

return {
  { Meta = ctx.guard(on_meta) },
}
