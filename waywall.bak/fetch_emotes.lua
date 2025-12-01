local waywall = require("waywall")
local json = require("dkjson")

local M = {
	instances = {},
}

------------------------------------------------------------
-- Utility: Write binary data
------------------------------------------------------------
local function write_raw_data(filename, data)
	local file = io.open(filename, "wb")
	if not file then
		error("Failed to open file: " .. filename)
	end
	file:write(data)
	file:close()
end

------------------------------------------------------------
-- 7TV Emotes
------------------------------------------------------------
function M.FetchSevenTV(id)
	print("Fetching 7TV emotes for set ID: " .. id)

	local atlas_path = "/home/arsoniv/.config/waywall/atlas_7tv.raw"
	local json_path = "/home/arsoniv/.config/waywall/emoteset_7tv.json"

	local state = {
		atlas = waywall.atlas(2048),
		emote_set = {},
		pending_emotes = {},
		http_clients = {},
		current_x = 0,
		current_y = 0,
		max_row_height = 0,
		clen = 0,
		target_len = 0,
	}

	local function export_data()
		local atlas_data = state.atlas:get_dump()
		write_raw_data(atlas_path, atlas_data)
		local file = io.open(json_path, "w")
		file:write(json.encode(state.emote_set, { indent = true }))
		file:close()
		print(string.format("Exported %d 7TV emotes to %s", state.clen, json_path))
	end

	local function add_emote(data, url, name, width, height)
		if state.current_x + width > 2048 then
			state.current_x = 0
			state.current_y = state.current_y + state.max_row_height
			state.max_row_height = 0
		end
		if state.current_y + height > 2048 then
			print("VERY BAD: Atlas full, restarting at top")
			state.current_x, state.current_y, state.max_row_height = 0, 0, 0
		end

		state.atlas:insert_raw(data, state.current_x, state.current_y)
		state.emote_set[name] = {
			x = state.current_x,
			y = state.current_y,
			w = width,
			h = height,
		}

		state.current_x = state.current_x + width
		state.max_row_height = math.max(state.max_row_height, height)
		state.clen = state.clen + 1

		print(string.format("Added 7TV emote: %s [%d/%d]", name, state.clen, state.target_len))
		if state.clen >= state.target_len then
			export_data()
		end
	end

	state.http_clients = {
		waywall.http_client_create(function(data, url)
			local em = state.pending_emotes[url]
			if em then
				add_emote(data, url, em.name, em.width, em.height)
			end
		end),
	}

	local list_client = waywall.http_client_create(function(data)
		local ok, decoded = pcall(json.decode, data)
		if not ok or not decoded.emotes then
			print("Failed to decode 7TV JSON:", decoded)
			return
		end

		local emotes = {}
		for _, e in ipairs(decoded.emotes) do
			local file = e.data.host.files[1]
			local url = e.data.animated and ("https://cdn.7tv.app/emote/%s/1x_static.png"):format(e.id)
				or ("https://cdn.7tv.app/emote/%s/1x.png"):format(e.id)
			table.insert(emotes, {
				url = url,
				name = e.name,
				width = file.width or 32,
				height = file.height or 32,
			})
		end

		state.target_len = #emotes
		print("Found " .. state.target_len .. " 7TV emotes")

		for _, e in ipairs(emotes) do
			state.pending_emotes[e.url] = { name = e.name, width = e.width, height = e.height }
			state.http_clients[1]:get(e.url)
		end
	end)

	list_client:get("http://7tv.io/v3/emote-sets/" .. id)
	M.instances["7tv_" .. id] = state
end

------------------------------------------------------------
-- Twitch Emotes (Global + Channel Combined)
------------------------------------------------------------
function M.FetchTwitch(broadcaster_id, auth_token, client_id)
	print("Fetching Twitch global + channel emotes for broadcaster ID: " .. broadcaster_id)

	local headers = {
		"Authorization: Bearer " .. auth_token,
		"Client-Id: " .. client_id,
	}

	local atlas_path = "/home/arsoniv/.config/waywall/atlas_twitch.raw"
	local json_path = "/home/arsoniv/.config/waywall/emoteset_twitch.json"

	local state = {
		atlas = waywall.atlas(2048),
		emote_set = {},
		pending_emotes = {},
		http_clients = {},
		current_x = 0,
		current_y = 0,
		max_row_height = 0,
		clen = 0,
		target_len = 0,
	}

	local function export_data()
		local atlas_data = state.atlas:get_dump()
		write_raw_data(atlas_path, atlas_data)
		local file = io.open(json_path, "w")
		file:write(json.encode(state.emote_set, { indent = true }))
		file:close()
		print(string.format("Exported %d Twitch emotes to %s", state.clen, json_path))
	end

	local function add_emote(data, url, name, width, height)
		if state.current_x + width > 2048 then
			state.current_x = 0
			state.current_y = state.current_y + state.max_row_height
			state.max_row_height = 0
		end
		if state.current_y + height > 2048 then
			print("Atlas full, restarting at top")
			state.current_x, state.current_y, state.max_row_height = 0, 0, 0
		end

		state.atlas:insert_raw(data, state.current_x, state.current_y)
		state.emote_set[name] = {
			x = state.current_x,
			y = state.current_y,
			w = width,
			h = height,
		}

		state.current_x = state.current_x + width
		state.max_row_height = math.max(state.max_row_height, height)
		state.clen = state.clen + 1

		print(string.format("Added Twitch emote: %s [%d/%d]", name, state.clen, state.target_len))
		if state.clen >= state.target_len then
			export_data()
		end
	end

	local function parse_twitch(data)
		local emotes = {}
		for _, e in ipairs(data.data or {}) do
			table.insert(emotes, {
				name = e.name,
				url = e.images.url_2x,
				width = 56,
				height = 56,
			})
		end
		return emotes
	end

	state.http_clients = {
		waywall.http_client_create(function(data, url)
			local em = state.pending_emotes[url]
			if em then
				add_emote(data, url, em.name, em.width, em.height)
			end
		end),
	}

	local urls = {
		"https://api.twitch.tv/helix/chat/emotes/global",
		"https://api.twitch.tv/helix/chat/emotes?broadcaster_id=" .. broadcaster_id,
	}

	local all_emotes = {}
	local received = 0

	local function handle_response(data)
		received = received + 1
		local ok, decoded = pcall(json.decode, data)
		if not ok then
			print("Failed to decode Twitch JSON:", decoded)
			return
		end

		local emotes = parse_twitch(decoded)
		for _, e in ipairs(emotes) do
			table.insert(all_emotes, e)
		end

		-- when both global and channel requests are done
		if received == #urls then
			state.target_len = #all_emotes
			print("Found total " .. state.target_len .. " Twitch emotes")

			for _, e in ipairs(all_emotes) do
				state.pending_emotes[e.url] = { name = e.name, width = e.width, height = e.height }
				state.http_clients[1]:get(e.url)
			end
		end
	end

	for _, url in ipairs(urls) do
		local client = waywall.http_client_create(handle_response)
		client:get(url, unpack(headers))
	end

	M.instances["twitch_" .. broadcaster_id] = state
end

return M
