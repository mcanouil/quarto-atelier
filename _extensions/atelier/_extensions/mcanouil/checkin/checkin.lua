--- @module "checkin"
--- @license MIT
--- @copyright 2026 Mickaël Canouil
--- @author Mickaël Canouil
---
--- Checks the options of an HTML page and hands them to the browser code.

local EXTENSION_NAME = "checkin"

--- @param path string A Lua file, relative to this one
--- @return table
local function load_module(path)
	return require((quarto.utils.resolve_path(path):gsub("%.lua$", "")))
end

local config = load_module("checkin-config.lua")
local log = load_module("_vendor/quarto-lua-modules/logging.lua")
local schema = load_module("_vendor/quarto-wizard/schema.lua")
local check = load_module("_vendor/quarto-lua-modules/schema-check.lua")

--- Warns about unknown options and wrong types.
local checker = check.new(schema, EXTENSION_NAME)

--- The text of the panel that has a `trainer-` key.
--- Any other `trainer-` key goes only to a page with the page of the trainer.
local PANEL_TRAINER_TEXT = {
	["trainer-column-change"] = true,
	["trainer-not-shared"] = true,
	["trainer-of"] = true,
	["trainer-quiet"] = true,
}

--- Read the interface text: English, then the language of the document,
--- then the `language` keys of the project, the folder and the document.
--- @param meta table Document metadata
--- @param trainer boolean Whether the page has the page of the trainer
--- @return table<string, string> Keys without the `checkin-` prefix
local function interface_text(meta, trainer)
	local lang = meta.lang and pandoc.utils.stringify(meta.lang) or "en"
	local names = { "_language.yml", "_language-" .. (lang:match("^%a+") or "en"):lower() .. ".yml" }
	local sources = {}
	for _, name in ipairs(names) do
		local file = io.open(quarto.utils.resolve_path(name), "r")
		if file then
			sources[#sources + 1] = pandoc.read("---\n" .. file:read("a") .. "\n---\n", "markdown").meta
			file:close()
		end
	end
	sources[#sources + 1] = quarto.doc.language

	local result = {}
	for _, source in ipairs(sources) do
		for key, value in pairs(source) do
			local short = key:match("^checkin%-(.+)$")
			if short and (trainer or PANEL_TRAINER_TEXT[short] or not short:match("^trainer%-")) then
				result[short] = pandoc.utils.stringify(value)
			end
		end
	end
	return result
end

--- @return string The relative path from the page to the site root, ending in `/`
local function site_root()
	local offset = quarto.project.offset
	if offset == nil or offset == "" then
		return "./"
	end
	return (offset:gsub("/*$", "/"))
end

--- Quarto gives the folder of a single document as the project directory, and the
--- same offset as for a home page. Only a project has a configuration file.
--- @return boolean Whether the document is not part of a project
local function is_standalone()
	for _, name in ipairs({ "_quarto.yml", "_quarto.yaml" }) do
		local file = io.open(pandoc.path.join({ quarto.project.directory or ".", name }), "r")
		if file then
			file:close()
			return false
		end
	end
	return true
end

--- @param inlines pandoc.Inlines The text of one item
--- @return pandoc.Inlines The text as the label of a checkbox
local function checkbox(inlines)
	local hash = pandoc.utils.sha1(pandoc.utils.stringify(inlines))
	local label = pandoc.Inlines({
		pandoc.RawInline("html", '<label><input type="checkbox" data-checkin-item="' .. hash .. '">'),
	})
	label:extend(inlines)
	label:insert(pandoc.RawInline("html", "</label>"))
	return label
end

--- @param list pandoc.BulletList|pandoc.OrderedList
--- @return pandoc.BulletList|pandoc.OrderedList
local function tickable(list)
	for _, item in ipairs(list.content) do
		local first = item[1]
		if first and (first.t == "Plain" or first.t == "Para") then
			first.content = checkbox(first.content)
		end
	end
	return list
end

--- @param div pandoc.Div
--- @return pandoc.Div|nil
local function check_list(div)
	if not div.classes:includes("checkin-list") then
		return nil
	end
	return div:walk({ BulletList = tickable, OrderedList = tickable })
end

--- @param div pandoc.Div
--- @return boolean Whether the page of the trainer goes here
local function is_trainer(div)
	return div.classes:includes("checkin-trainer")
end

--- @return boolean Whether the output is an HTML page, and not slides
local function is_page()
	if not quarto.doc.is_format("html:js") then
		return false
	end
	for _, slides in ipairs({ "revealjs", "slidy", "slideous", "s5", "dzslides" }) do
		if quarto.doc.is_format(slides) then
			return false
		end
	end
	return true
end

--- @param doc pandoc.Pandoc
--- @return boolean Whether the document has the page of the trainer
local function has_trainer(doc)
	local found = false
	doc:walk({
		Div = function(div)
			found = found or is_trainer(div)
		end,
	})
	return found
end

--- Checks the options and adds the browser code to the page.
--- @param meta table Document metadata
--- @param trainer boolean Whether the page has the page of the trainer
--- @return boolean Whether the page got the browser code
local function setup(meta, trainer)
	if not is_page() then
		return false
	end

	local _, resolved = checker:options(meta)
	local cfg = config.read(resolved and resolved.merged or {})
	local problems = config.problems(cfg, meta.extensions and meta.extensions[EXTENSION_NAME])
	if #problems > 0 then
		for _, problem in ipairs(problems) do
			log.log_error(EXTENSION_NAME, problem)
		end
		-- Quarto 1 logs an error raised in a filter and still writes the page.
		os.exit(1)
	end
	if not cfg.relay then
		return false
	end

	cfg.root = site_root()
	-- Absent in a project, so that its pages hold no new key.
	cfg.standalone = is_standalone() or nil
	cfg.text = interface_text(meta, trainer)
	-- `<` is escaped so that no value can close the script element.
	local json = quarto.json.encode(cfg):gsub("<", "\\u003c")
	quarto.doc.include_text("in-header", '<script type="application/json" id="checkin-config">' .. json .. "</script>")
	quarto.doc.add_html_dependency({
		name = EXTENSION_NAME,
		scripts = { "checkin.js" },
		stylesheets = { "checkin.css" },
	})
	return true
end

--- @param doc pandoc.Pandoc
--- @return pandoc.Pandoc
local function run(doc)
	local trainer = has_trainer(doc)
	if not setup(doc.meta, trainer) then
		-- Nothing can fill the page of the trainer here.
		return doc:walk({
			Div = function(div)
				return is_trainer(div) and {} or nil
			end,
		})
	end
	local result = doc:walk({ Div = check_list })
	if trainer then
		quarto.doc.add_html_dependency({
			name = "checkin-trainer",
			scripts = { "checkin-trainer.js" },
			-- The page that the links open. The script of the trainer page finds it in its own folder.
			-- Its source is not named `.html`, because many repositories tell Git to ignore such files.
			resources = {
				{ name = "checkin-open.html", path = "checkin-open.template" },
				{ name = "checkin-open.js", path = "checkin-open.js" },
			},
		})
	end
	return result
end

return { { Pandoc = run } }
