local waywall = require("waywall")
local helpers = require("waywall.helpers")
--local chat = require("chat")
local priv = require("priv")
--local emote_downloader = require("fetch_emotes")
local statsoverlay = require("paceman_session_overlay")

local read_file = function(name)
	local file = io.open("/home/arsoniv/.config/waywall/" .. name, "r")
	local data = file:read("*a")
	file:close()

	return data
end

local config = {
	input = {
		layout = "",
		repeat_rate = 50,
		repeat_delay = 200,

		sensitivity = 1,
		confine_pointer = false,
	},
	theme = {
		background = "#22222222",
		ninb_anchor = "bottomleft",
		ninb_opacity = 0.7,
		font_path = "/usr/share/fonts/TTF/JetBrainsMonoNerdFont-SemiBold.ttf",
		font_size = 25,
	},
	shaders = {
		["cool"] = {
			fragment = read_file("rainbow.frag"),
		},
		["bg"] = {
			fragment = read_file("bg.frag"),
		},
	},
	experimental = {
		jit = true,
		tearing = false,
		debug = false,
	},
}

--measureing
helpers.res_mirror({
	src = { x = 144, y = 7902, w = 30, h = 580 },
	dst = { x = 0, y = 315, w = 800, h = 450 },
}, 320, 16384)
helpers.res_image("/home/arsoniv/mcsr/overlay.png", {
	dst = { x = 0, y = 315, w = 800, h = 450 },
}, 320, 16384)

--thin e counter
helpers.res_mirror({
	src = { x = 12, y = 36, w = 38, h = 11 },
	dst = { x = 525, y = 160, w = 220, h = 70 },
	color_key = {
		input = "#dddddd",
		output = "#282828",
	},
}, 380, 900)

-- tall pie numbers
helpers.res_mirror({
	src = { x = 227, y = 16163, w = 35, h = 42 },
	dst = { x = 1130, y = 650, w = 240, h = 252 },
	color_key = {
		input = "#e96d4d",
		output = "#282828",
	},
}, 320, 16384)
helpers.res_mirror({
	src = { x = 227, y = 16163, w = 35, h = 42 },
	dst = { x = 1130, y = 650, w = 240, h = 252 },
	color_key = {
		input = "#45cb65",
		output = "#484848",
	},
}, 320, 16384)

-- thin pie numbers
helpers.res_mirror({
	src = { x = 280, y = 679, w = 40, h = 42 },
	dst = { x = 1150, y = 650, w = 240, h = 252 },
	color_key = {
		input = "#e96d4d",
		output = "#282828",
	},
}, 380, 900)
helpers.res_mirror({
	src = { x = 280, y = 679, w = 40, h = 42 },
	dst = { x = 1150, y = 650, w = 240, h = 252 },
	color_key = {
		input = "#45cb65",
		output = "#484848",
	},
}, 380, 900)

local resolutions = {
	thin = helpers.toggle_res(380, 900),
	tall = helpers.toggle_res(320, 16384),
	wide = helpers.toggle_res(1920, 300),
}

--ninbot
local noNinB = true
local exec_ninb = function()
	if noNinB then
		waywall.exec("java -jar /home/arsoniv/mcsr/Ninjabrain-Bot-1.5.1.jar")
		noNinB = false
	end
end

--paceman
local noPm = true
local exec_pm = function()
	if noPm then
		waywall.exec("java -jar /home/arsoniv/mcsr/paceman-tracker-0.7.1.jar --nogui")
		noNinB = false
	end
end

-- dpi change for eye throws
local eyeMode = false
local toggleEye = function()
	if eyeMode then
		resolutions.tall()
		waywall.exec("razer-cli --dpi 3200")
		eyeMode = false
	else
		resolutions.tall()
		waywall.exec("razer-cli --dpi 200")
		eyeMode = true
	end
end

--local nin_bot_overlay = require("nin_bot")
--local chat1 = chat("nyachloe", 10, 10, 17)
local pacemanStatsOverlay = statsoverlay("arsoniv", 1740, 1070, 38, 25)

BG = nil

config.actions = {
	["*-f2"] = function()
		waywall.exec("razer-cli --dpi 3200")
		resolutions.thin()
		eyeMode = false
	end,
	["*-f1"] = toggleEye,
	["*-y"] = function()
		waywall.exec("razer-cli --dpi 3200")
		resolutions.wide()
		eyeMode = false
	end,
	["shift-1"] = function()
		waywall.exec("razer-cli --dpi 3200")
		resolutions.tall()
		eyeMode = false
	end,

	["*-n"] = helpers.toggle_floating,
	["ctrl-n"] = exec_ninb,
	["ctrl-m"] = function()
		exec_pm()
		pacemanStatsOverlay:open()
	end,

	--[[
	["*-slash"] = function()
		if BG ~= nil then
			BG:close()
			BG = nil
		end
		BG = waywall.image("/home/arsoniv/mcsr/bg.png", {
			dst = {
				x = 0,
				y = 0,
				w = 1920,
				h = 1200,
			},

			depth = -1,
			shader = "bg",
		})
	end,

	["ctrl-p"] = function()
		waywall.text("meow meow, i'm a kitty, every day i do silly kitty things like ranked (scary)", {
			x = 20,
			y = 40,
			size = 32,
			shader = "cool",
		})
	end,

	["ctrl-k"] = function()
		chat1:open()
	end,
	["ctrl-m"] = function()
		chat1:send("meow im a ranked gleeb born in 1528 while doing a femboyDancy playing ranked a lot")
	end,
	["ctrl-alt-l"] = function()
		emote_downloader.FetchTwitch("174616422", priv.twitch_oauth, priv.twitch_client)
		emote_downloader.FetchSevenTV("01K5JRCYEH0YCV255WGKD5AAB2")
	end,
	]]
}

return config
