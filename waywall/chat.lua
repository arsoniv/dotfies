local pc_user = "arsoniv"

--chat overlay
local waywall = require("waywall")
local priv = require("priv")
local utf8 = require("utf8")
local json = require("dkjson")

local INVISIBLE_CHARS = {
	[0x200B] = true, -- ZERO WIDTH SPACE
	[0x200C] = true, -- ZERO WIDTH NON-JOINER
	[0x200D] = true, -- ZERO WIDTH JOINER
	[0x034F] = true, -- COMBINING GRAPHEME JOINER
	[0xFE0F] = true, -- VARIATION SELECTOR
}

local function strip_invisible(s)
	local t = {}
	for _, c in utf8.codes(s) do
		if not INVISIBLE_CHARS[c] then
			table.insert(t, utf8.char(c))
		end
	end
	return table.concat(t)
end

local function read_raw_data(filename)
	local file = io.open(filename, "rb")
	if not file then
		error("Failed to open file: " .. filename)
	end
	local data = file:read("*a")
	file:close()
	return data
end

local function read_json(filename)
	local file = io.open(filename, "r")
	if not file then
		error("Failed to open file: " .. filename)
	end
	local content = file:read("*a")
	file:close()
	return json.decode(content)
end

local seventv_atlas_filename = "/home/" .. pc_user .. "/.config/waywall/atlas_7tv.raw"
local seventv_json_filename = "/home/" .. pc_user .. "/.config/waywall/emoteset_7tv.json"

local twitch_atlas_filename = "/home/" .. pc_user .. "/.config/waywall/atlas_twitch.raw"
local twitch_json_filename = "/home/" .. pc_user .. "/.config/waywall/emoteset_twitch.json"

local function new_chat(channel, x, y, size)
	local CHAT = {}

	CHAT.username = channel
	CHAT.token = "oauth:" .. priv.twitch_oauth
	CHAT.channel = channel
	CHAT.ip = "irc.chat.twitch.tv"
	CHAT.port = 6667

	CHAT.messages = {}
	CHAT.chat_text = nil
	CHAT.is_drawing = false
	CHAT.chat_x = x
	CHAT.chat_y = y
	CHAT.chat_rows = 15
	CHAT.text_height = 16
	CHAT.max_cols = 100
	CHAT.has_joined = false
	CHAT.irc_client = nil
	CHAT.google_http_client = nil
	CHAT.message_lifespan = 3000
	CHAT.size = size
	CHAT.self_id = 0

	CHAT.emote_set_twitch = {}
	CHAT.emote_atlas_twitch = nil
	CHAT.emote_set_seventv = {}
	CHAT.emote_atlas_seventv = nil

	CHAT.emote_images = {}
	CHAT.ls = 15 -- line gaps
	CHAT.emote_h = 16

	local function draw_chat()
		if CHAT.is_drawing then
			return
		end

		CHAT.is_drawing = true

		if CHAT.chat_text ~= nil then
			CHAT.chat_text:close()
			CHAT.chat_text = nil
		end

		for _, v in ipairs(CHAT.emote_images) do
			v:close()
		end
		CHAT.emote_images = {}

		local text_buf = ""
		local current_line = 0

		for i = 1, #CHAT.messages do
			local message = CHAT.messages[i]
			local s = string.sub(message.text, 1, CHAT.max_cols)

			local body = ""
			local message_prefix = "<" .. message.color .. "FF>" .. message.user .. "<#FFFFFFFF>: "

			for word in s:gmatch("%S+") do
				word = strip_invisible(word)

				-- Check Twitch emotes first
				local emote = CHAT.emote_set_twitch[word]
				local emote_atlas = CHAT.emote_atlas_twitch

				-- If not found in Twitch, check 7TV
				if not emote then
					emote = CHAT.emote_set_seventv[word]
					emote_atlas = CHAT.emote_atlas_seventv
				end

				if emote and emote_atlas then
					local text_before_emote = text_buf .. message_prefix .. body
					local advance = waywall.text_advance(text_before_emote, CHAT.size)

					local emote_h = 32
					local aspect = emote.w / emote.h
					local emote_w = emote_h * aspect

					body = body .. "<+" .. emote_w .. "> "

					local line_height = CHAT.size + CHAT.ls
					local line_top = CHAT.chat_y + current_line * line_height - CHAT.size / 2
					local emote_y = line_top - (CHAT.emote_h - CHAT.size - CHAT.ls / 2) / 2

					local new_image = waywall.image_a({
						src = { x = emote.x, y = emote.y, w = emote.w, h = emote.h },
						dst = {
							x = advance.x + CHAT.chat_x,
							y = emote_y,
							w = emote_w,
							h = emote_h,
						},
						atlas = emote_atlas,
					})

					table.insert(CHAT.emote_images, new_image)
				else
					body = body .. word .. " "
				end
			end

			text_buf = text_buf .. message_prefix .. body .. "\n"
			current_line = current_line + 1
		end

		CHAT.chat_text = waywall.text(text_buf, {
			x = CHAT.chat_x,
			y = CHAT.chat_y + CHAT.size,
			size = CHAT.size,
			ls = CHAT.ls,
		})
		print(text_buf)

		CHAT.is_drawing = false
	end

	function CHAT:send(msg)
		if self.irc_client then
			local new_id = CHAT.self_id + 1
			CHAT.self_id = new_id
			print("Sending message: " .. msg)
			self.irc_client:send("PRIVMSG #" .. self.channel .. " :" .. msg .. "\r\n")
			table.insert(CHAT.messages, {
				user = CHAT.username,
				text = strip_invisible(msg),
				color = "#FFFFFF",
				id = CHAT.self_id,
			})

			if #CHAT.messages > CHAT.chat_rows then
				while #CHAT.messages > CHAT.chat_rows do
					table.remove(CHAT.messages, 1)
				end
			end

			draw_chat()

			if CHAT.message_lifespan then
				waywall.sleep(CHAT.message_lifespan)

				for i = #CHAT.messages, 1, -1 do
					if CHAT.messages[i].id == new_id then
						table.remove(CHAT.messages, i)
						break
					end
				end
				draw_chat()
			end
		else
			print("Client not connected yet!")
		end
	end

	local function irc_callback(line)
		print(line)
		local user = line:match("display%-name=([^;]+)")
		local msg = line:match("PRIVMSG #[^ ]+ :(.+)$")
		local color = line:match("color=([^;]+)")
		local id = line:match("id=([^;]+)")

		if color == nil then
			color = "#FFFFFF"
		end

		if line:find("CLEARCHAT") then
			local msg_id = line:match("target%-msg%-id=([^; ]+)")
			local user = line:match("CLEARCHAT #[^ ]+ :([^ ]+)")

			if msg_id then
				for i = #CHAT.messages, 1, -1 do
					if CHAT.messages[i].id == msg_id then
						table.remove(CHAT.messages, i)
						break
					end
				end
			elseif user then
				for i = #CHAT.messages, 1, -1 do
					if CHAT.messages[i].user == user then
						table.remove(CHAT.messages, i)
					end
				end
			end

			draw_chat()
		elseif line:find("USERNOTICE") then
			local msg_id = line:match("msg%-id=([^;]+)")
			table.insert(CHAT.messages, {
				user = msg_id .. " from",
				text = user,
				color = "#FFFFFF",
				id = id,
			})

			if #CHAT.messages > CHAT.chat_rows then
				while #CHAT.messages > CHAT.chat_rows do
					table.remove(CHAT.messages, 1)
				end
			end

			draw_chat()

			if CHAT.message_lifespan then
				waywall.sleep(CHAT.message_lifespan)

				for i = #CHAT.messages, 1, -1 do
					if CHAT.messages[i].id == id then
						table.remove(CHAT.messages, i)
						break
					end
				end
				draw_chat()
			end
			return
		elseif line:find("CLEARMSG") then
			local msg_id = line:match("target%-msg%-id=([^; ]+)")

			if msg_id then
				for i = #CHAT.messages, 1, -1 do
					if CHAT.messages[i].id == msg_id then
						table.remove(CHAT.messages, i)
						break
					end
				end
				draw_chat()
			end
			return
		elseif user and msg then
			print("inserting message with id: " .. id)
			table.insert(CHAT.messages, {
				user = user,
				text = msg,
				color = color,
				id = id,
			})

			if #CHAT.messages > CHAT.chat_rows then
				while #CHAT.messages > CHAT.chat_rows do
					table.remove(CHAT.messages, 1)
				end
			end

			draw_chat()

			if CHAT.message_lifespan then
				waywall.sleep(CHAT.message_lifespan)

				for i = #CHAT.messages, 1, -1 do
					if CHAT.messages[i].id == id then
						table.remove(CHAT.messages, i)
						break
					end
				end
				draw_chat()
			end
		end
	end

	function CHAT:open()
		if not self.has_connected then
			print("Starting Chat...")

			-- Load Twitch emotes
			print("Loading Twitch emote atlas from: " .. twitch_atlas_filename)
			print("Loading Twitch emote set from: " .. twitch_json_filename)

			CHAT.emote_set_twitch = read_json(twitch_json_filename)

			local twitch_atlas_data = read_raw_data(twitch_atlas_filename)
			CHAT.emote_atlas_twitch = waywall.atlas(0, twitch_atlas_data)

			local twitch_emote_count = 0
			for _ in pairs(CHAT.emote_set_twitch) do
				twitch_emote_count = twitch_emote_count + 1
			end
			print("Loaded Twitch emote atlas and " .. tostring(twitch_emote_count) .. " emotes")

			-- Load 7TV emotes
			print("Loading 7TV emote atlas from: " .. seventv_atlas_filename)
			print("Loading 7TV emote set from: " .. seventv_json_filename)

			CHAT.emote_set_seventv = read_json(seventv_json_filename)

			local seventv_atlas_data = read_raw_data(seventv_atlas_filename)
			CHAT.emote_atlas_seventv = waywall.atlas(0, seventv_atlas_data)

			local seventv_emote_count = 0
			for _ in pairs(CHAT.emote_set_seventv) do
				seventv_emote_count = seventv_emote_count + 1
			end
			print("Loaded 7TV emote atlas and " .. tostring(seventv_emote_count) .. " emotes")

			-- create irc client
			self.irc_client = waywall.irc_client_create(self.ip, self.port, self.username, self.token, irc_callback)

			-- sleep to allow irc client to connect
			waywall.sleep(3000)

			-- cap request for more info and join channel
			self.irc_client:send("CAP REQ :twitch.tv/tags twitch.tv/commands\r\n")
			self.irc_client:send("JOIN #" .. self.channel .. "\r\n")
		end
	end

	return CHAT
end

return new_chat
