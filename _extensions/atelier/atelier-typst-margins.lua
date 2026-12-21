--- Atelier - Typst Margins Filter
--- @module "atelier-typst-margins"
--- @license MIT
--- @copyright 2026 Mickaël Canouil
--- @author Mickaël Canouil
--- @brief Keep the margins of the document when it has margin content.
--- @description A `.column-margin` block, a margin reference or a margin
--- citation makes Quarto write `margin-geometry`, and the Typst template then
--- lays the page out with the marginalia package: an inner column on the left,
--- margins of its own on the right, and 1.25in at the top and bottom. This
--- filter keeps the left margin and the top and bottom margins of the document
--- (`margin.left`, `margin.x`, `margin.top`, `margin.bottom`, `margin.y`), so
--- the page adds only the note column of Quarto on the right. It runs after
--- the layout filters of Quarto, which write `margin-geometry`. It also
--- writes `atelier-frame`, the left and right document margins, so the
--- template keeps the header and the footer on them and not on the narrower
--- text area. A page without margin content has no `margin-geometry` and is
--- not touched.

local DEFAULT_SIDE = '20mm'

--- Answer a margin value as a string, or the Atelier side margin when unset.
--- @param value any|nil
--- @return string
local function side(value)
  if value == nil then
    return DEFAULT_SIDE
  end
  return pandoc.utils.stringify(value)
end

--- @param meta pandoc.Meta
--- @return pandoc.Meta
local function write_frame(meta)
  if meta['margin-geometry'] == nil then
    return meta
  end
  local margin = type(meta.margin) == 'table' and meta.margin or {}
  meta['atelier-frame'] = pandoc.MetaMap({
    left = side(margin.left or margin.x),
    right = side(margin.right or margin.x),
  })
  return meta
end

-- Quarto ignores `margin.y` and gives a one-sided page an inner column when the
-- document has margin content, so this filter writes the margins back.
-- Upstream: https://github.com/quarto-dev/quarto-cli/issues/15400 (margin.y ignored)
-- Upstream: https://github.com/quarto-dev/quarto-cli/issues/14573 (margin.x mapped to the inner column)
-- Remove when: the minimum Quarto version includes both fixes.

--- @param meta pandoc.Meta
--- @return pandoc.Meta
local function keep_margins(meta)
  local geometry = meta['margin-geometry']
  local margin = meta.margin
  if geometry == nil or type(margin) ~= 'table' then
    return meta
  end
  local left = margin.left or margin.x
  if left ~= nil then
    geometry.inner = { far = pandoc.utils.stringify(left), width = '0pt', separation = '0pt' }
  end
  margin.top = margin.top or margin.y
  margin.bottom = margin.bottom or margin.y
  return meta
end

return {
  { Meta = write_frame },
  { Meta = keep_margins },
}
