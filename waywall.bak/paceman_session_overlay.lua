-- paceman overlay
local waywall = require("waywall")
local json = require("dkjson")

local function ms_to_min_sec(ms)
	if not ms then
		return "0:00"
	end
	local total_seconds = math.floor(ms / 1000)
	local minutes = math.floor(total_seconds / 60)
	local seconds = total_seconds % 60
	return string.format("%d:%02d", minutes, seconds)
end

local function new_paceman(username, x_stats, y_stats, size_stats)
	local PACEMAN = {}

	PACEMAN.username = username
	PACEMAN.x_stats = x_stats or 25
	PACEMAN.y_stats = y_stats or 1060
	PACEMAN.size_stats = size_stats or 25
	PACEMAN.update_interval = 20000

	PACEMAN.stats_data = nil
	PACEMAN.stats_text = nil
	PACEMAN.last_request_time = 0
	PACEMAN.http_client = nil
	PACEMAN.has_connected = false

	local function draw_stats()
		if PACEMAN.stats_text then
			PACEMAN.stats_text:close()
			PACEMAN.stats_text = nil
		end

		if PACEMAN.stats_data then
			local display_string = tostring(PACEMAN.stats_data.count)
				.. "\n"
				.. tostring(PACEMAN.stats_data.rnph)
				.. "\n"
				.. ms_to_min_sec(PACEMAN.stats_data.avg)
				.. "\n"
				.. PACEMAN.stats_data.rpe

			local state = waywall.state()
			if state.screen == "wall" then
				PACEMAN.stats_text = waywall.text("<#FFFFFFFF>" .. display_string, {
					x = PACEMAN.x_stats,
					y = PACEMAN.y_stats,
					size = PACEMAN.size_stats,
					shader = "cool",
				})
			end
		end
	end

	local function http_callback(response_string, url)
		print("HTTP Response from: " .. url)
		print(response_string)

		if url:find("getNPH") then
			PACEMAN.stats_data = json.decode(response_string, 1, nil)
			draw_stats()
		end
	end

	local function make_requests()
		if not PACEMAN.http_client then
			return
		end

		local stats_url =
			string.format("https://paceman.gg/stats/api/getNPH/?name=%s&hours=2&hoursBetween=2", PACEMAN.username)

		PACEMAN.http_client:get(stats_url)
	end

	local function state_callback()
		draw_stats()

		local state = waywall.state()
		if state.screen == "wall" then
			local now = waywall.current_time()
			if now > PACEMAN.last_request_time + PACEMAN.update_interval then
				make_requests()
				PACEMAN.last_request_time = now
			end
		end
	end

	function PACEMAN:open()
		if not self.has_connected then
			print("Starting Paceman overlay for " .. self.username)

			self.http_client = waywall.http_client_create(http_callback)

			waywall.listen("state", state_callback)

			make_requests()

			self.has_connected = true
		end
	end

	function PACEMAN:close()
		if self.stats_text then
			self.stats_text:close()
			self.stats_text = nil
		end
		if self.http_client then
			self.http_client:close()
			self.http_client = nil
		end
	end

	function PACEMAN:set_update_interval(ms)
		self.update_interval = ms
	end

	return PACEMAN
end

return new_paceman
