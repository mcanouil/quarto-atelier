--- Atelier - Kit
--- @module "kit"
--- @license MIT
--- @copyright 2026 Mickaël Canouil
--- @author Mickaël Canouil
--- @brief Reach the common modules and the context of Atelier.
--- @description Loads the common loader once and builds the one context of
--- Atelier: every message reads `[atelier] ...`, `ctx.stop` stops the render,
--- and `ctx.label` answers a label in the document language. A label that the
--- `language` metadata sets wins, so a document can replace a `kit-*` label
--- as it replaces a Quarto label; the other `kit-*` labels come from
--- `common/labels/`, and the `atelier-*` labels from the `language` files of
--- the format.

--- @type string Directory of the extension, with a trailing separator.
local HERE = debug.getinfo(1, 'S').source:match('^@(.*[/\\])') or './'

local loader = dofile(HERE .. 'common/lua/loader.lua')

local M = { loader = loader, dir = HERE }

--- @type KitLabels|nil Common labels of the document language, read on first use.
local common_labels = nil

--- Answer the common labels of the document language. The language is read
--- on first use, inside a filter function, where `quarto.metadata` holds it.
--- @return KitLabels
local function labels()
  if common_labels == nil then
    local lang = quarto.metadata.get('lang')
    common_labels = loader.common('labels').load(
      { HERE .. 'common/labels' },
      lang ~= nil and pandoc.utils.stringify(lang) or nil
    )
  end
  return common_labels
end

--- @type KitContext The context of Atelier.
M.ctx = loader.common('context').new({
  name = 'atelier',
  labels = {
    get = function(key)
      local value = (quarto.doc.language or {})[key]
      if type(value) == 'string' then
        return value
      end
      return labels().get(key)
    end,
    all = function()
      return labels().all()
    end,
  },
})

--- Answer the closing model of a page from `extensions.atelier.closing`:
--- `true`, or a map with `title`, `text` or `file`, `links`, `copyright` and
--- `licence`.
--- @param meta table Document metadata
--- @param settings table Settings that the format adds, such as `authors` and `shown`
--- @return KitClosing|nil Nil when the page sets no closing
function M.closing(meta, settings)
  local options = meta.extensions and meta.extensions.atelier
  local value = options and options.closing
  if value == nil or value == false then
    return nil
  end
  if value ~= true and pandoc.utils.type(value) ~= 'table' then
    return loader.common('closing').model(meta, value, M.ctx)
  end
  local merged = {}
  for key, item in pairs(value ~= true and value or {}) do
    merged[key] = item
  end
  for key, item in pairs(settings) do
    merged[key] = item
  end
  return loader.common('closing').model(meta, merged, M.ctx)
end

--- Answer the visible text of the marks of an author, in display order:
--- corresponding, equal contribution, deceased.
--- @param author KitAuthor
--- @return string[]
function M.author_marks(author)
  local marks = {}
  for _, mark in ipairs(loader.common('authors').MARKS) do
    if author.marks[mark] then
      marks[#marks + 1] = M.ctx.label('kit-author-' .. mark)
    end
  end
  return marks
end

--- Answer the photo file of an author relative to the folder of the
--- document, as an HTML page and a Typst document read it, or nil when the
--- author has no photo that can be shown.
--- @param author KitAuthor
--- @return string|nil
function M.photo_path(author)
  if author.photo_path == nil then
    return nil
  end
  if quarto.doc.input_file == nil or not pandoc.path.is_absolute(author.photo_path) then
    return author.photo_path
  end
  return pandoc.path.make_relative(author.photo_path, pandoc.path.directory(quarto.doc.input_file), true)
end

--- Answer the images of a logo as HTML. A logo with one image for both
--- schemes gives one image with the `atelier-logo` class, which no scheme
--- hides; a logo with two images gives the light and the dark image, each
--- with the class of its scheme.
--- @param resolved KitLogo Logo from `logo.resolve`
--- @param classes { light: string, dark: string } Class of the image of each scheme
--- @return string HTML
function M.logo_html(resolved, classes)
  local logo = loader.common('logo')
  if resolved.light == resolved.dark then
    return logo.images_html(resolved, 'atelier-logo')
  end
  return logo.images_html(resolved, classes)
end

return M
