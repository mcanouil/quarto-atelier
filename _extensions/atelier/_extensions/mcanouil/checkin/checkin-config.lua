--- @module "checkin-config"
--- @license MIT
--- @copyright 2026 Mickaël Canouil
--- @author Mickaël Canouil
---
--- Reads and checks the options under `extensions.checkin`. No side effects.

local M = {}

local BASES = { "legitimate-interests", "consent", "contract", "public-task" }

--- @param value any A resolved option
--- @return string|nil The text, or nil when the value is absent or empty
local function text(value)
	if value == nil then
		return nil
	end
	local result = pandoc.utils.stringify(value)
	if result == "" then
		return nil
	end
	return result
end

--- @param value any
--- @return boolean Whether the value holds an `owner-secret` key, at any depth
local function has_owner_secret(value)
	if type(value) ~= "table" and type(value) ~= "userdata" then
		return false
	end
	for key, item in pairs(value) do
		if key == "owner-secret" or has_owner_secret(item) then
			return true
		end
	end
	return false
end

--- @param relay string
--- @return boolean Whether the address is HTTPS, or HTTP on this computer
local function is_safe_address(relay)
	return relay:match("^https://[^/]") ~= nil
		or relay == "http://localhost"
		or relay:match("^http://localhost/") ~= nil
		or relay:match("^http://localhost:%d+$") ~= nil
		or relay:match("^http://localhost:%d+/") ~= nil
end

--- Build the configuration that the browser code receives.
--- @param options table The `extensions.checkin` options, with the defaults of `_schema.yml`
--- @return table CheckinConfig, without `root`, `standalone` and `text`
function M.read(options)
	local relay = text(options.relay)
	local privacy = options.privacy or {}
	return {
		relay = relay and (relay:gsub("/+$", "")),
		expiresAfter = tonumber(text(options["expires-after"])),
		privacy = {
			controller = text(privacy.controller),
			contact = text(privacy.contact),
			legalBasis = text(privacy["legal-basis"]),
			interests = text(privacy.interests),
			dpo = text(privacy.dpo),
			policyUrl = text(privacy["policy-url"]),
		},
	}
end

--- List every reason to stop the render.
--- Without a relay the extension is off, so only a secret stops the render.
--- @param cfg table The result of `read`
--- @param written any The `extensions.checkin` block as the document has it
--- @return string[]
function M.problems(cfg, written)
	local found = {}
	local function add(message)
		found[#found + 1] = message
	end

	if has_owner_secret(written) then
		add("No secret goes in YAML: remove `owner-secret` from `extensions.checkin`.")
	end
	if not cfg.relay then
		return found
	end

	if not is_safe_address(cfg.relay) then
		add("`extensions.checkin.relay` must use HTTPS. Only `http://localhost` can use HTTP.")
	end

	local privacy = cfg.privacy
	if privacy.policyUrl and not privacy.policyUrl:match("^https://[^/]") then
		add("`extensions.checkin.privacy.policy-url` must start with `https://`, not `" .. privacy.policyUrl .. "`.")
	end
	if not privacy.controller then
		add("Set `extensions.checkin.privacy.controller`: who is responsible for the data.")
	end
	if not privacy.contact then
		add("Set `extensions.checkin.privacy.contact`: whom to ask about the data.")
	end
	if not pandoc.List(BASES):includes(privacy.legalBasis) then
		add("Set `extensions.checkin.privacy.legal-basis` to one of `" .. table.concat(BASES, "`, `") .. "`.")
	end
	if privacy.legalBasis == "legitimate-interests" and not privacy.interests then
		add("Set `extensions.checkin.privacy.interests`: the interests that `legitimate-interests` relies on.")
	end

	if math.type(cfg.expiresAfter) ~= "integer" or cfg.expiresAfter < 1 or cfg.expiresAfter > 168 then
		add("`extensions.checkin.expires-after` must be a whole number of hours from 1 to 168.")
	end

	return found
end

return M
