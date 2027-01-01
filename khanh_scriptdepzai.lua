-- Luau | executor-side (Roblox) | The Strongest Battlegrounds, PlaceId 10449761463 | remote shapes from RemoteSpy_10449761463_20261230_111211.lua
-- Keys: RightShift = show/hide menu, F = farm on/off (rebindable in DB below)

local env = (getgenv and getgenv()) or _G
if env.__TSB_FARM then
	pcall(env.__TSB_FARM.destroy)
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")

local lp = Players.LocalPlayer

-- ============================ key gate ============================
-- Ported from the author's eveda_menu script (same worker). Runs before anything else; closing it aborts the script.
-- Server contract as written in that script (its own comment says it is NOT verified):
--   GET <KEY_API>/verify?key=..&hwid=..  ->  JSON { ok = true/false, reason = "..." }
local gate_passed = true
do
	local KEY_API = "https://getkey-khanhscript.lecongly206.workers.dev" -- no trailing slash
	local KEY_FILE = "KhanhScript_key.txt"
	-- admin key copied from the eveda script: skips the server and the HWID check.
	-- It is readable by anyone who opens this file; set it to nil to disable.
	local ADMIN_KEY = "khanhdepzaivip"
	local KEY_IMAGE = "rbxassetid://135592383092587"
	local CHECK_TIMEOUT = 12 -- seconds to wait for the server
	local GETKEY_URL = KEY_API .. "/getkey"
	local ENABLED = true

	local function get_hwid()
		local ok, id = pcall(function()
			if gethwid then
				return gethwid()
			end
			return game:GetService("RbxAnalyticsService"):GetClientId()
		end)
		if ok and type(id) == "string" and #id >= 8 then
			return (id:gsub("[^%w%-_%.]", ""))
		end
		return nil
	end

	-- GET that does not block the game: prefer the executor's request()
	local function http_get(url)
		local req = (syn and syn.request) or http_request or request or (http and http.request) or (fluxus and fluxus.request)
		if req then
			local ok, res = pcall(req, { Url = url, Method = "GET" })
			if ok and type(res) == "table" and type(res.Body) == "string" and res.Body ~= "" then
				return res.Body
			end
		end
		local ok, body = pcall(function()
			return game:HttpGetAsync(url)
		end)
		if ok and type(body) == "string" and body ~= "" then
			return body
		end
		ok, body = pcall(function()
			return game:HttpGet(url)
		end)
		if ok and type(body) == "string" and body ~= "" then
			return body
		end
		return nil
	end

	local function check_key(key, hwid)
		local url = KEY_API .. "/verify?key=" .. HttpService:UrlEncode(key) .. "&hwid=" .. HttpService:UrlEncode(hwid)
		local body = http_get(url)
		if not body then
			return false, "không kết nối được server"
		end
		local ok2, data = pcall(function()
			return HttpService:JSONDecode(body)
		end)
		if not ok2 or type(data) ~= "table" then
			return false, "phản hồi lỗi"
		end
		return data.ok == true, data.reason
	end

	local function run_key_gate()
		local result -- nil while waiting, then true / false

		if env.__KS_KEYGUI then
			pcall(function()
				env.__KS_KEYGUI:Destroy()
			end)
		end

		local parent
		do
			local ok, h = pcall(function()
				return (gethui and gethui()) or game:GetService("CoreGui")
			end)
			parent = ok and h or lp:WaitForChild("PlayerGui")
		end

		local WHITE = Color3.new(1, 1, 1)
		local DARK = Color3.fromRGB(16, 12, 30)
		local CARD = Color3.fromRGB(32, 32, 36)
		local C_NEUTRAL = Color3.fromRGB(235, 235, 240)
		local C_ERR = Color3.fromRGB(255, 120, 120)
		local C_OK = Color3.fromRGB(110, 255, 140)
		local RAINBOW = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 70, 70)),
			ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 190, 50)),
			ColorSequenceKeypoint.new(0.33, Color3.fromRGB(120, 255, 90)),
			ColorSequenceKeypoint.new(0.50, Color3.fromRGB(60, 230, 255)),
			ColorSequenceKeypoint.new(0.67, Color3.fromRGB(90, 110, 255)),
			ColorSequenceKeypoint.new(0.83, Color3.fromRGB(220, 90, 255)),
			ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 70, 70)),
		})

		local function mk(class, props, par)
			local i = Instance.new(class)
			for k, v in pairs(props) do
				local okp = pcall(function()
					i[k] = v
				end)
				if not okp then
					warn("[KS key] bỏ qua thuộc tính không hợp lệ: " .. class .. "." .. tostring(k))
				end
			end
			i.Parent = par
			return i
		end
		local function corner(par, r)
			return mk("UICorner", { CornerRadius = r }, par)
		end

		local g = mk("ScreenGui", {
			Name = HttpService:GenerateGUID(false),
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			DisplayOrder = 1000,
		}, parent)
		env.__KS_KEYGUI = g

		local root = mk("Frame", {
			Size = UDim2.fromOffset(320, 236),
			Position = UDim2.new(0.5, -160, 0.5, -118),
			BackgroundTransparency = 1,
		}, g)
		local win = mk("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			Image = KEY_IMAGE,
			ScaleType = Enum.ScaleType.Crop,
			BackgroundColor3 = DARK,
			ClipsDescendants = true,
		}, root)
		corner(win, UDim.new(0, 26))
		local stroke = mk("UIStroke", { Color = WHITE, Thickness = 3 }, win)
		local grad = mk("UIGradient", { Color = RAINBOW }, stroke)
		local ov = mk("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = DARK,
			BackgroundTransparency = 0.3,
			BorderSizePixel = 0,
		}, win)
		corner(ov, UDim.new(0, 26))

		local header = mk("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1 }, ov)
		mk("TextLabel", {
			Size = UDim2.new(1, -60, 1, 0),
			Position = UDim2.fromOffset(16, 0),
			BackgroundTransparency = 1,
			Text = "NHẬP KEY",
			TextColor3 = WHITE,
			Font = Enum.Font.GothamBlack,
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, header)
		local close = mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0.5, 0),
			Size = UDim2.fromOffset(26, 26),
			BackgroundColor3 = CARD,
			Text = "X",
			TextColor3 = WHITE,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
		}, header)
		corner(close, UDim.new(1, 0))

		local box = mk("TextBox", {
			Size = UDim2.new(1, -32, 0, 38),
			Position = UDim2.fromOffset(16, 50),
			BackgroundColor3 = CARD,
			TextColor3 = WHITE,
			PlaceholderText = "Dán key vào đây",
			PlaceholderColor3 = Color3.fromRGB(150, 150, 160),
			Text = "",
			ClearTextOnFocus = false,
			Font = Enum.Font.Gotham,
			TextSize = 12,
		}, ov)
		corner(box, UDim.new(1, 0))
		mk("UIStroke", { Color = Color3.fromRGB(200, 200, 206), Thickness = 1, Transparency = 0.5 }, box)

		local hwid = get_hwid()
		local status = mk("TextLabel", {
			Size = UDim2.new(1, -32, 0, 64),
			Position = UDim2.fromOffset(16, 98),
			BackgroundTransparency = 1,
			Text = hwid and "Bấm \"Sao chép link\" để lấy link, vượt link xong dán key vào ô trên." or "Executor không hỗ trợ lấy HWID.",
			TextColor3 = hwid and C_NEUTRAL or C_ERR,
			Font = Enum.Font.Gotham,
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		}, ov)
		local linkbox = mk("TextBox", {
			Size = UDim2.new(1, -32, 0, 28),
			Position = UDim2.fromOffset(16, 138),
			BackgroundColor3 = CARD,
			TextColor3 = WHITE,
			Text = GETKEY_URL,
			TextEditable = false,
			ClearTextOnFocus = false,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			Visible = false,
		}, ov)
		corner(linkbox, UDim.new(1, 0))
		local function set_status(text, color)
			status.Text = text
			status.TextColor3 = color or C_NEUTRAL
		end

		local function btn(text, xs, xo, bg, fg)
			local b = mk("TextButton", {
				Size = UDim2.new(0.5, -22, 0, 40),
				Position = UDim2.new(xs, xo, 0, 178),
				BackgroundColor3 = bg,
				Text = text,
				TextColor3 = fg,
				Font = Enum.Font.GothamBold,
				TextSize = 13,
				AutoButtonColor = true,
			}, ov)
			corner(b, UDim.new(1, 0))
			mk("UIStroke", { Color = Color3.fromRGB(200, 200, 206), Thickness = 1, Transparency = 0.5 }, b)
			return b
		end
		local copyb = btn("Sao chép link", 0, 16, CARD, WHITE)
		local okb = btn("Xác nhận key", 0.5, 6, Color3.fromRGB(235, 235, 238), DARK)

		-- rotating rainbow border
		local hb = RunService.Heartbeat:Connect(function()
			grad.Rotation = (os.clock() * 60) % 360
		end)

		-- drag by the title bar
		local dragging, dstart, dorig = false, nil, nil
		local function is_press(i)
			return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
		end
		header.InputBegan:Connect(function(i)
			if is_press(i) then
				dragging, dstart, dorig = true, i.Position, root.Position
			end
		end)
		local c1 = UserInputService.InputChanged:Connect(function(i)
			if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				local d = i.Position - dstart
				root.Position = UDim2.new(dorig.X.Scale, dorig.X.Offset + d.X, dorig.Y.Scale, dorig.Y.Offset + d.Y)
			end
		end)
		local c2 = UserInputService.InputEnded:Connect(function(i)
			if dragging and is_press(i) then
				dragging = false
			end
		end)
		g.Destroying:Connect(function()
			hb:Disconnect()
			c1:Disconnect()
			c2:Disconnect()
		end)

		-- submit: HTTP and file writes run outside the button thread
		local busy, done, token = false, false, 0
		local function submit(key)
			if busy or done then
				return
			end
			local is_admin = (ADMIN_KEY ~= nil and key == ADMIN_KEY)
			if not hwid and not is_admin then
				return
			end
			if key == "" then
				set_status("Hãy dán key vào ô trước.", C_ERR)
				return
			end
			busy = true
			token = token + 1
			local my = token
			okb.Text = "Đang kiểm tra..."
			set_status("Đang kiểm tra key...", C_NEUTRAL)

			-- anti-hang: if the server does not answer in CHECK_TIMEOUT, report and re-enable the button
			task.delay(CHECK_TIMEOUT, function()
				if busy and token == my then
					token = token + 1
					busy = false
					okb.Text = "Xác nhận key"
					set_status("Hết thời gian chờ server, thử lại nhé.", C_ERR)
				end
			end)

			task.spawn(function()
				local ok, valid, reason
				if is_admin then
					ok, valid = true, true
				else
					ok, valid, reason = pcall(check_key, key, hwid)
				end
				if token ~= my then
					return -- timed out already, ignore the late answer
				end
				token = token + 1
				if not ok or not valid then
					busy = false
					okb.Text = "Xác nhận key"
					set_status("Key không hợp lệ: " .. tostring(ok and reason or valid), C_ERR)
					return
				end
				done = true
				if writefile then
					pcall(writefile, KEY_FILE, key)
				end
				set_status(is_admin and "Key admin, đang tải script..." or "Key hợp lệ, đang tải script...", C_OK)
				task.wait(0.15)
				pcall(function()
					g:Destroy()
				end)
				env.__KS_KEYGUI = nil
				result = true
			end)
		end

		copyb.Activated:Connect(function()
			local clip = setclipboard or toclipboard or (Clipboard and Clipboard.set)
			if clip and pcall(clip, GETKEY_URL) then
				linkbox.Visible = false
				set_status("Đã sao chép link, dán vào trình duyệt để lấy key.", C_OK)
			else
				linkbox.Visible = true
				set_status("Executor không có clipboard, giữ ngón tay lên link bên dưới để chép:", C_NEUTRAL)
			end
		end)
		okb.Activated:Connect(function()
			submit((box.Text:gsub("%s", "")))
		end)
		close.Activated:Connect(function()
			if not done then
				result = false
			end
		end)

		-- key saved last time: checked automatically
		if isfile and readfile then
			local ok, saved = pcall(function()
				return isfile(KEY_FILE) and readfile(KEY_FILE) or nil
			end)
			if ok and type(saved) == "string" and saved ~= "" then
				box.Text = saved
				task.spawn(submit, (saved:gsub("%s", "")))
			end
		end

		while result == nil do
			task.wait(0.1)
		end
		pcall(function()
			g:Destroy()
		end)
		env.__KS_KEYGUI = nil
		return result
	end

	if ENABLED then
		gate_passed = run_key_gate()
	end
end
if not gate_passed then
	return
end

-- ============================ DB: values taken from the log ============================
-- source: RemoteSpy_10449761463_20261230_111211.lua (181 calls, one session, default 4 base moves only)
local DB = {
	place_id = 10449761463, -- log header
	save_file = "KhanhScript_TSB.json", -- settings file (executor workspace folder)
	settings_ver = 7, -- bump when a default changes and old save files must be migrated
	live_folder = "Live", -- workspace.Live.<PlayerName>.Communicate
	remote_name = "Communicate", -- RemoteEvent, one table argument
	goal = {
		click = "LeftClick", -- {Goal, Tick=1, MousePos=CFrame}  (+Mobile=true in the mobile-style clicks)
		release = "LeftClickRelease", -- {Goal, Tick=1}                  (+Mobile=true)
		move_start = "Console Move", -- {Goal, IsAutoActivate=true, Tool=<Tool>}
		move_end = "Auto Use End", -- {Goal, Tool=<Tool>}
		dash = "KeyPress", -- {Goal, Dash=Enum.KeyCode.W, Tick=1, MousePos=CFrame}  (ONE sample in the log)
		key_press = "KeyPress", -- ultimate: {Key=Enum.KeyCode.G, MoveDirection=Vector3.new(0,0,0), Goal, Tick=1}  (log 162028 +270.86s, ONE sample)
	},
	tick = 1, -- every Tick in the log is 1
	ult_key = Enum.KeyCode.G, -- from the KeyPress sample above
	punch_tool = "Normal Punch", -- tool name seen in the log
	-- log: click->release hold was 0.01-0.22s (0.06 on the first clicks); we randomize inside this range
	hold_min = 0.02,
	hold_max = 0.10,
	move_hold = 0.07, -- log: Console Move -> Auto Use End ~0.07s
	-- UNCALIBRATED: not in the log
	default_m1_interval = 0.11, -- log mobile-style spam showed 0.05-0.36s between clicks
	default_move_interval = 0.9,
	menu_key = Enum.KeyCode.RightShift,
	farm_key = Enum.KeyCode.F,
}

-- ============================ state ============================
local S = {
	farm = false,
	fly_speed = 140, -- studs/s
	behind = 3.5, -- studs behind target (target faces -Z)
	height = 0,
	attack_range = 12,
	max_range = 600,
	m1 = true,
	m1_mode = "Gói click", -- or "Tool Normal Punch"
	m1_interval = DB.default_m1_interval,
	moves = true, -- auto-use the character's tools
	move_cd = 0.3, -- seconds before the SAME move is tried again (uncalibrated)
	move_gap = 0.03, -- pause between two different moves (uncalibrated)
	move_on = {}, -- [tool name] = bool, filled from the Backpack
	skip_friends = true,
	skip_forcefield = true,
	noclip = true,
	stabilize = true,
	mobile_flag = true, -- bật mặc định
	stuck_timeout = 8,
	blacklist_time = 15,
	-- target stickiness
	lock_target = true, -- keep the same target until it dies / leaves
	dead_confirm = 0.4, -- seconds a target must stay at 0 HP before we treat it as dead and move on
	anti_afk = true,
	lose_grace = 3, -- seconds a target may be "missing" (respawning, ragdoll reload) before we drop it
	auto_skip_stuck = false, -- old behaviour: skip a target whose HP does not change
	-- M1 range
	m1_range = "Cận chiến", -- "Cận chiến" | "Đánh xa" | "Đánh rồi lùi"
	far_dist = 20, -- studs from the target in Far / Hit & run modes
	far_height = 0,
	-- aim redirect
	aim_lock = true, -- camera + body face the (predicted) target
	lead = 0.08, -- seconds of target-velocity prediction
	-- dodge
	dodge = true,
	dodge_method = "Cả hai", -- "Bước né" | "Gói dash" | "Cả hai"
	dodge_range = 22,
	dodge_facing_only = true,
	dodge_dist = 9,
	dodge_height = 3,
	dodge_time = 0.4,
	dodge_cd = 0.8,
	dash_cd = 2.0,
	learn = false,
	-- orbit around a stationary target
	orbit = true,
	still_time = 1.5, -- seconds the target must stay still before we start orbiting
	still_speed = 1.5, -- studs/s below which the target counts as "still" (uncalibrated)
	orbit_radius = 5, -- studs
	orbit_speed = 2.5, -- radians/s
	orbit_move_cd = 0.1, -- seconds before the same move is retried while orbiting (move spam)
	orbit_always = false, -- orbit the target the whole fight, not only when it stands still
	dodge_snap = true, -- on a dodge, jump to the dodge position at once instead of flying there
	-- ultimate (nộ)
	ult_auto = true,
	ult_key = "G", -- KeyCode name sent in the KeyPress packet (log sample: G)
	ult_interval = 1, -- seconds between key presses while farming
}

local gen = 0
local conns = {}
local function track(c)
	conns[#conns + 1] = c
	return c
end

local dbg = {
	m1 = 0, moves = 0, dodges = 0, dashes = 0, ult_sent = 0,
	m1_state = "tắt", moves_state = "tắt", ult_state = "tắt", err = "", drop = "chưa có",
}

-- ============================ saved settings (load) ============================
local can_fs = type(isfile) == "function" and type(readfile) == "function" and type(writefile) == "function"
local save_paused = false
local saved = {}
if can_fs then
	local ok, data = pcall(function()
		if isfile(DB.save_file) then
			return HttpService:JSONDecode(readfile(DB.save_file))
		end
	end)
	if ok and type(data) == "table" then
		saved = data
	end
end
if type(saved.S) == "table" then
	for k, v in pairs(saved.S) do
		if k ~= "farm" and k ~= "learn" then
			if k == "move_on" and type(v) == "table" then
				for n, b in pairs(v) do
					if type(b) == "boolean" then
						S.move_on[n] = b
					end
				end
			elseif S[k] ~= nil and type(v) ~= "table" and type(S[k]) == type(v) then
				S[k] = v
			end
		end
	end
end

-- ============================ helpers ============================
local function alive(plr)
	local c = plr and plr.Character
	if not c then
		return
	end
	local h = c:FindFirstChildOfClass("Humanoid")
	local r = c:FindFirstChild("HumanoidRootPart")
	if not h or not r or h.Health <= 0 then
		return
	end
	return c, h, r
end

local function get_remote()
	local live = Workspace:FindFirstChild(DB.live_folder)
	local holder = live and live:FindFirstChild(lp.Name)
	local remote = holder and holder:FindFirstChild(DB.remote_name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	local c = lp.Character
	remote = c and c:FindFirstChild(DB.remote_name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
end

local function find_tool(name)
	local bp = lp:FindFirstChildOfClass("Backpack")
	local t = bp and bp:FindFirstChild(name)
	if t and t:IsA("Tool") then
		return t
	end
	local c = lp.Character
	t = c and c:FindFirstChild(name)
	if t and t:IsA("Tool") then
		return t
	end
end

local function list_tool_names()
	local names, seen = {}, {}
	local function scan(parent)
		if not parent then
			return
		end
		for _, t in ipairs(parent:GetChildren()) do
			if t:IsA("Tool") and not seen[t.Name] then
				seen[t.Name] = true
				names[#names + 1] = t.Name
			end
		end
	end
	scan(lp:FindFirstChildOfClass("Backpack"))
	scan(lp.Character)
	table.sort(names)
	return names
end

-- one-time migrations: older save files hold the old defaults
do
	local ver = tonumber(saved.ver) or 1
	if ver < 2 then
		S.dodge = true -- v2: auto dodge on by default
	end
	if ver < 3 then
		S.still_time = 1.5 -- v3: orbit after 1.5s
		S.lose_grace = 3 -- v3: longer patience before giving up on a target
	end
	if ver < 4 then
		-- v4: fastest attack cadence (the slider minimums) and a 1s auto-ultimate
		S.m1_interval = 0.05
		S.move_cd = 0.3
		S.move_gap = 0.03
		S.orbit_move_cd = 0.1
		S.ult_interval = 1
	end
	if ver < 5 then
		S.m1_interval = 0.11 -- v5: attack speed (M1 interval) 0.11s
	end
	if ver < 6 then
		S.dodge_cd = 0.5 -- v6: react to back-to-back attacks faster
	end
	if ver < 7 then
		S.orbit_always = false -- v7: orbit only when the target stands still (toggle in the Xoay tab)
	end
end

-- cached list of enabled tools: rebuilt only when the Backpack changes or a toggle changes
local mv = { list = {}, ready = {}, order = {}, dirty = true }
local function mv_rebuild()
	mv.dirty = false
	local seen = {}
	local function scan(parent)
		if not parent then
			return
		end
		for _, t in ipairs(parent:GetChildren()) do
			if t:IsA("Tool") then
				seen[t.Name] = t
			end
		end
	end
	scan(lp:FindFirstChildOfClass("Backpack"))
	scan(lp.Character)
	local order, have = {}, {}
	for _, n in ipairs(mv.order) do
		if seen[n] then
			order[#order + 1] = n
			have[n] = true
		end
	end
	local fresh = {}
	for n in pairs(seen) do
		if not have[n] then
			fresh[#fresh + 1] = n
		end
	end
	table.sort(fresh)
	for _, n in ipairs(fresh) do
		order[#order + 1] = n
	end
	mv.order = order
	local list = {}
	for _, n in ipairs(order) do
		if S.move_on[n] == nil then
			S.move_on[n] = true
		end
		if S.move_on[n] then
			list[#list + 1] = { name = n, tool = seen[n] }
		end
	end
	mv.list = list
end

-- friend status is a web call that yields: cache it, never call it from a per-frame path
local friend_cache = {}
local function fetch_friend(plr)
	if plr == lp or friend_cache[plr.UserId] ~= nil then
		return
	end
	friend_cache[plr.UserId] = false -- unknown counts as "not a friend" until the call returns
	task.spawn(function()
		local ok, res = pcall(function()
			return lp:IsFriendsWith(plr.UserId)
		end)
		if ok then
			friend_cache[plr.UserId] = res and true or false
		end
	end)
end
for _, p in ipairs(Players:GetPlayers()) do
	fetch_friend(p)
end
track(Players.PlayerAdded:Connect(fetch_friend))

-- ============================ packets (shapes from the log) ============================
local function cam_cf()
	local cam = Workspace.CurrentCamera
	return cam and cam.CFrame or CFrame.new()
end

local function aim_cframe(target_pos)
	-- log: MousePos looks like the camera CFrame (position + look direction).
	-- ASSUMPTION: the server uses its direction, so we aim camera position -> target.
	local from = cam_cf().Position
	if (target_pos - from).Magnitude < 0.01 then
		return cam_cf()
	end
	return CFrame.lookAt(from, target_pos)
end

local function predict(tr)
	local v = tr.AssemblyLinearVelocity
	local m = v.Magnitude
	if m ~= m then
		v = Vector3.zero
	elseif m > 150 then
		v = v.Unit * 150
	end
	return tr.Position + v * S.lead
end

local function send_click(remote, aim_pos)
	local click = { Goal = DB.goal.click, Tick = DB.tick, MousePos = aim_cframe(aim_pos) }
	local rel = { Goal = DB.goal.release, Tick = DB.tick }
	if S.mobile_flag then
		click.Mobile = true
		rel.Mobile = true
	end
	remote:FireServer(click)
	task.wait(DB.hold_min + math.random() * (DB.hold_max - DB.hold_min))
	remote:FireServer(rel)
end

local function send_move(remote, tool)
	remote:FireServer({ Goal = DB.goal.move_start, IsAutoActivate = true, Tool = tool })
	task.wait(DB.move_hold)
	remote:FireServer({ Goal = DB.goal.move_end, Tool = tool })
end

local function do_m1(remote, aim_pos)
	if S.m1_mode == "Tool Normal Punch" then
		local tool = find_tool(DB.punch_tool)
		if tool then
			send_move(remote, tool)
			dbg.m1 = dbg.m1 + 1
			return
		end
	end
	send_click(remote, aim_pos)
	dbg.m1 = dbg.m1 + 1
end

-- ============================ target selection ============================
local target = nil
local target_hp, target_hp_t = 0, 0
local target_missing_since = nil
local last_repick = 0
local blacklist = {}

-- "ok" | "dead" | "missing" (no character / no root yet)
local function target_state(plr)
	local c = plr.Character
	if not c then
		return "missing"
	end
	local h = c:FindFirstChildOfClass("Humanoid")
	local r = c:FindFirstChild("HumanoidRootPart")
	if not h or not r then
		return "missing"
	end
	if h.Health <= 0 then
		return "dead"
	end
	return "ok"
end

-- filters used only when CHOOSING a target; a target we already hold is not re-filtered every frame
local function can_pick(plr)
	if not plr or plr == lp or not plr.Parent then
		return false
	end
	local until_t = blacklist[plr]
	if until_t and until_t > os.clock() then
		return false
	end
	local c, _, r = alive(plr)
	if not c then
		return false
	end
	if S.skip_forcefield and c:FindFirstChildOfClass("ForceField") then
		return false
	end
	if S.skip_friends and friend_cache[plr.UserId] then
		return false
	end
	local _, _, my_r = alive(lp)
	if my_r and (r.Position - my_r.Position).Magnitude > S.max_range then
		return false
	end
	return true
end

local function pick_target()
	local _, _, my_r = alive(lp)
	if not my_r then
		return
	end
	local best, best_d
	for _, plr in ipairs(Players:GetPlayers()) do
		if can_pick(plr) then
			local _, _, r = alive(plr)
			local d = (r.Position - my_r.Position).Magnitude
			if not best_d or d < best_d then
				best, best_d = plr, d
			end
		end
	end
	return best
end

local function set_target(plr)
	target = plr
	target_missing_since = nil
	if plr then
		local _, h = alive(plr)
		target_hp = h and h.Health or 0
		target_hp_t = os.clock()
	end
end

local hr = { snap_until = 0 }

local dodge = { t_end = 0, offset = Vector3.zero, last = 0, last_dash = 0, sign = 1, snap = false }
local orbit = { active = false, target = nil, last_pos = Vector3.zero, still_since = 0, angle = 0 }

local function eff_range()
	local r = S.attack_range
	if S.m1_range ~= "Cận chiến" then
		r = math.max(r, S.far_dist + 3)
	end
	if orbit.active then
		r = math.max(r, S.orbit_radius + 3)
	end
	return r
end

-- where we hover relative to the target: returns (studs behind, studs above)
local function slot()
	if S.m1_range == "Cận chiến" then
		return S.behind, S.height
	end
	if S.m1_range == "Đánh rồi lùi" and os.clock() < hr.snap_until then
		return S.behind, S.height
	end
	return S.far_dist, S.far_height
end

local function in_attack_range()
	local _, _, my_r = alive(lp)
	local _, _, tr = alive(target)
	if not my_r or not tr then
		return false
	end
	return (tr.Position - my_r.Position).Magnitude <= eff_range()
end

local function drop_target(reason)
	dbg.drop = string.format("%s (%s)", target and target.Name or "?", reason)
	set_target(nil)
end

-- ============================ dodge ============================
-- The log only has OUR outgoing remotes, so there is no data about incoming attacks.
-- Detection is a heuristic: a nearby player starts a new non-looping Action-priority animation.
-- Use "Learn" + "Bỏ qua animation vừa ghi" to filter animations that are not attacks.
local ACTION = {
	[Enum.AnimationPriority.Action] = true,
	[Enum.AnimationPriority.Action2] = true,
	[Enum.AnimationPriority.Action3] = true,
	[Enum.AnimationPriority.Action4] = true,
}
local seen_tracks = setmetatable({}, { __mode = "k" })
local ignore_anim = {}
if type(saved.ignore) == "table" then
	for _, id in ipairs(saved.ignore) do
		if type(id) == "string" then
			ignore_anim[id] = true
		end
	end
end
local learn_lines = {}
local last_learn_id = nil
local learn_cb = function(_) end
-- (dodge state table is declared above eff_range)

local animator_of = setmetatable({}, { __mode = "k" }) -- [character] = Animator or Humanoid
local EMPTY = {}
local function playing_tracks(char)
	local a = animator_of[char]
	if not a or not a.Parent then
		local h = char:FindFirstChildOfClass("Humanoid")
		if not h then
			return EMPTY
		end
		a = h:FindFirstChildOfClass("Animator") or h
		animator_of[char] = a
	end
	local ok, tracks = pcall(a.GetPlayingAnimationTracks, a)
	return ok and tracks or EMPTY
end

local function facing_me(atk_root, my_root)
	local to_me = my_root.Position - atk_root.Position
	to_me = Vector3.new(to_me.X, 0, to_me.Z)
	if to_me.Magnitude < 0.1 then
		return true
	end
	local look = atk_root.CFrame.LookVector
	look = Vector3.new(look.X, 0, look.Z)
	if look.Magnitude < 0.01 then
		return true
	end
	return look.Unit:Dot(to_me.Unit) > 0.2
end

local function scan_threats()
	local _, _, my_r = alive(lp)
	if not my_r then
		return
	end
	local now_playing = {}
	local hit_root
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= lp then
			local c, _, r = alive(plr)
			if c and (r.Position - my_r.Position).Magnitude <= S.dodge_range then
				for _, tr in ipairs(playing_tracks(c)) do
					now_playing[tr] = true
					if not seen_tracks[tr] then
						seen_tracks[tr] = true
						if ACTION[tr.Priority] and not tr.Looped and tr.TimePosition < 0.3 then
							local id = (tr.Animation and tr.Animation.AnimationId) or "?"
							if S.learn then
								last_learn_id = id
								table.insert(learn_lines, 1, string.format("%s  %s  %s", plr.Name, tostring(tr.Priority):gsub("Enum.AnimationPriority.", ""), id))
								while #learn_lines > 8 do
									table.remove(learn_lines)
								end
								learn_cb(table.concat(learn_lines, "\n"))
							end
							if not ignore_anim[id] and (not S.dodge_facing_only or facing_me(r, my_r)) and not hit_root then
								hit_root = r
							end
						end
					end
				end
			end
		end
	end
	for tr in pairs(seen_tracks) do
		if not now_playing[tr] then
			seen_tracks[tr] = nil
		end
	end
	return hit_root
end

local function do_dodge(atk_root)
	local now = os.clock()
	if now - dodge.last < S.dodge_cd then
		return
	end
	local _, _, my_r = alive(lp)
	if not my_r then
		return
	end
	dodge.last = now
	dbg.dodges = dbg.dodges + 1

	local away = my_r.Position - atk_root.Position
	away = Vector3.new(away.X, 0, away.Z)
	if away.Magnitude < 0.1 then
		local l = atk_root.CFrame.LookVector
		away = Vector3.new(l.X, 0, l.Z)
	end
	if away.Magnitude < 0.01 then
		away = Vector3.new(0, 0, 1)
	end
	away = away.Unit
	dodge.sign = -dodge.sign
	-- Y up, right-handed: perpendicular to the attacker->me line, in the XZ plane
	local side = Vector3.new(-away.Z, 0, away.X) * dodge.sign

	local m = S.dodge_method
	if (m == "Bước né" or m == "Cả hai") and S.farm then
		dodge.offset = side * S.dodge_dist + Vector3.new(0, S.dodge_height, 0)
		dodge.t_end = now + S.dodge_time
		dodge.snap = S.dodge_snap
	end
	if (m == "Gói dash" or m == "Cả hai") and now - dodge.last_dash >= S.dash_cd then
		local remote = get_remote()
		if remote then
			dodge.last_dash = now
			local key = (side:Dot(my_r.CFrame.RightVector) >= 0) and Enum.KeyCode.D or Enum.KeyCode.A
			remote:FireServer({ Goal = DB.goal.dash, Dash = key, Tick = DB.tick, MousePos = cam_cf() })
			dbg.dashes = dbg.dashes + 1
		end
	end
end

-- ============================ farm: fly / noclip ============================
local changed_parts = {}
local function apply_noclip(char)
	if not char then
		return
	end
	for _, p in ipairs(char:GetDescendants()) do
		if p:IsA("BasePart") and p.CanCollide then
			changed_parts[p] = true
			p.CanCollide = false
		end
	end
end

local function restore_char()
	for p in pairs(changed_parts) do
		if p.Parent then
			p.CanCollide = true
		end
	end
	changed_parts = {}
	local _, h, r = alive(lp)
	if h and S.stabilize then
		h.PlatformStand = false
	end
	if r then
		r.AssemblyLinearVelocity = Vector3.zero
		r.AssemblyAngularVelocity = Vector3.zero
	end
end

local status_cb = function(_) end
local debug_cb = function() end
local frame_i, status_acc, scan_acc = 0, 0, 0

local function hb_step(dt)
	scan_acc = scan_acc + dt
	if (S.dodge or S.learn) and scan_acc >= 0.05 then -- 20 Hz is enough to catch a fresh animation
		scan_acc = 0
		local ok, atk = pcall(scan_threats)
		if not ok then
			dbg.err = "scan: " .. tostring(atk)
		elseif atk and S.dodge then
			local ok2, e2 = pcall(do_dodge, atk)
			if not ok2 then
				dbg.err = "dodge: " .. tostring(e2)
			end
		end
	end

	if not S.farm then
		return
	end
	local my_c, my_h, my_r = alive(lp)
	if not my_r then
		return
	end

	-- sticky target: dropped only when dead / gone / missing longer than the grace time,
	-- never because someone else is closer or got a ForceField
	if target then
		local st = target.Parent and target_state(target) or "gone"
		local now_t = os.clock()
		if st == "ok" then
			target_missing_since = nil
		elseif st == "gone" then
			drop_target("đã thoát game")
		else
			-- "dead" or "missing": wait first, so a 0-HP glitch or a character reload does not make us
			-- walk away from a target that is not really finished
			target_missing_since = target_missing_since or now_t
			local wait_s = (st == "dead") and S.dead_confirm or S.lose_grace
			if now_t - target_missing_since > wait_s then
				drop_target(st == "dead" and "đã chết" or ("mất nhân vật quá " .. S.lose_grace .. "s"))
			end
		end
	end
	if not S.lock_target and target and os.clock() - last_repick > 0.5 then
		last_repick = os.clock()
		local better = pick_target()
		if better and better ~= target then
			set_target(better)
		end
	end
	if not target then
		set_target(pick_target())
	end

	local tc, th, tr = alive(target)
	if tc then
		if th.Health ~= target_hp then
			target_hp = th.Health
			target_hp_t = os.clock()
		elseif S.auto_skip_stuck and os.clock() - target_hp_t > S.stuck_timeout then
			blacklist[target] = os.clock() + S.blacklist_time
			set_target(nil)
			return
		end

		if S.noclip then
			frame_i = frame_i + 1
			if frame_i % 15 == 1 then
				apply_noclip(my_c)
			end
		end
		if S.stabilize and not my_h.PlatformStand then
			my_h.PlatformStand = true
		end

		-- stationary detection: target still for still_time -> orbit around it
		local t_now = os.clock()
		if orbit.target ~= target then
			orbit.target = target
			orbit.last_pos = tr.Position
			orbit.still_since = t_now
			orbit.active = false
		end
		local moved = (tr.Position - orbit.last_pos).Magnitude / math.max(dt, 1e-3)
		orbit.last_pos = tr.Position
		if moved > S.still_speed then
			orbit.still_since = t_now
		end
		local was_orbiting = orbit.active
		orbit.active = S.orbit and (S.orbit_always or (t_now - orbit.still_since >= S.still_time))
		if orbit.active and not was_orbiting then
			-- start the circle from where we already are (no jump)
			local mp, tp = my_r.Position, tr.Position
			orbit.angle = math.atan2(mp.Z - tp.Z, mp.X - tp.X)
		end

		-- Roblox: Y up, right-handed. Target faces -Z, so "behind" is +Z in its local space.
		local pred = predict(tr)
		local base = CFrame.new(pred) * (tr.CFrame - tr.CFrame.Position)
		local desired
		if orbit.active then
			-- circle in the XZ plane with the target at the centre; we keep facing it (look_at below)
			orbit.angle = orbit.angle + S.orbit_speed * dt
			local tp = pred
			desired = Vector3.new(
				tp.X + math.cos(orbit.angle) * S.orbit_radius,
				tp.Y + S.height,
				tp.Z + math.sin(orbit.angle) * S.orbit_radius
			)
		else
			local back, up = slot()
			desired = base:PointToWorldSpace(Vector3.new(0, up, back))
		end
		local dodging = os.clock() < dodge.t_end
		if dodging then
			desired = desired + dodge.offset
		end
		local speed = dodging and math.max(S.fly_speed, 260) or S.fly_speed

		local cur = my_r.Position
		local delta = desired - cur
		local step = speed * dt
		local dodge_snap = dodge.snap
		dodge.snap = false
		local snapping = dodge_snap or (S.m1_range == "Đánh rồi lùi" and not orbit.active and os.clock() < hr.snap_until)
		local new_pos = (snapping or delta.Magnitude <= step) and desired or (cur + delta.Unit * step)

		local look_at = Vector3.new(pred.X, new_pos.Y, pred.Z)
		if (look_at - new_pos).Magnitude > 0.05 then
			my_r.CFrame = CFrame.lookAt(new_pos, look_at)
		else
			my_r.CFrame = CFrame.new(new_pos)
		end
		my_r.AssemblyLinearVelocity = Vector3.zero
		my_r.AssemblyAngularVelocity = Vector3.zero
	end

	status_acc = status_acc + dt
	if status_acc > 0.25 then
		status_acc = 0
		if tc then
			status_cb(string.format("%s | %.0f HP | %.0f stud%s", target.Name, th.Health, (tr.Position - my_r.Position).Magnitude, orbit.active and " | đang xoay" or ""))
		else
			status_cb("Đang farm | đang tìm người chơi...")
		end
		debug_cb()
	end
end

-- measures how much time OUR per-frame code takes vs the slowest frame: tells script cost from game/network hitches
local perf = { acc = 0, n = 0, max_cost = 0, max_dt = 0, t = 0, avg_ms = 0, cost_ms = 0, dt_ms = 0 }
track(RunService.Heartbeat:Connect(function(dt)
	local t0 = os.clock()
	hb_step(dt)
	local cost = os.clock() - t0
	perf.acc = perf.acc + cost
	perf.n = perf.n + 1
	if cost > perf.max_cost then
		perf.max_cost = cost
	end
	if dt > perf.max_dt then
		perf.max_dt = dt
	end
	perf.t = perf.t + dt
	if perf.t >= 5 then
		perf.avg_ms = perf.acc / perf.n * 1000
		perf.cost_ms = perf.max_cost * 1000
		perf.dt_ms = perf.max_dt * 1000
		perf.acc, perf.n, perf.max_cost, perf.max_dt, perf.t = 0, 0, 0, 0, 0
	end
end))

-- aim redirect: lock the camera on the predicted target after the default camera update
local AIM_STEP = "TSB_AimLock"
pcall(function()
	RunService:UnbindFromRenderStep(AIM_STEP)
end)
RunService:BindToRenderStep(AIM_STEP, Enum.RenderPriority.Camera.Value + 1, function()
	if not (S.farm and S.aim_lock and target) then
		return
	end
	local _, _, tr = alive(target)
	local cam = Workspace.CurrentCamera
	if not tr or not cam then
		return
	end
	local p = predict(tr)
	if (p - cam.CFrame.Position).Magnitude > 0.5 then
		cam.CFrame = CFrame.lookAt(cam.CFrame.Position, p)
	end
end)

-- ============================ ultimate (nộ) ============================
-- Packet: log 162028 +270.86s (ONE sample) {Key=Enum.KeyCode.G, MoveDirection=Vector3.new(0,0,0), Goal="KeyPress", Tick=1}.
local ult = { last = 0 }

local function trim(str)
	return (tostring(str):gsub("^%s+", ""):gsub("%s+$", ""))
end

local function ult_keycode()
	local ok, kc = pcall(function()
		return Enum.KeyCode[S.ult_key]
	end)
	if ok and kc then
		return kc
	end
	return DB.ult_key
end

local function send_ult(remote)
	remote:FireServer({ Key = ult_keycode(), MoveDirection = Vector3.zero, Goal = DB.goal.key_press, Tick = DB.tick })
	dbg.ult_sent = dbg.ult_sent + 1
end

-- ============================ attack loops ============================
local function start_loops()
	local my_gen = gen
	-- M1
	task.spawn(function()
		while gen == my_gen do
			local remote
			if not S.farm or not S.m1 then
				dbg.m1_state = "tắt"
			elseif not target then
				dbg.m1_state = "chưa có mục tiêu"
			elseif not in_attack_range() then
				dbg.m1_state = "ngoài tầm đánh"
			else
				remote = get_remote()
				dbg.m1_state = remote and "đang đánh" or "không thấy remote Communicate"
			end
			if remote then
				if S.m1_range == "Đánh rồi lùi" then
					-- jump into melee slot for the click, then drift back out
					hr.snap_until = os.clock() + 0.05 + DB.hold_max + 0.08
					task.wait(0.05)
				end
				local _, _, tr = alive(target)
				if tr then
					local ok, err = pcall(do_m1, remote, predict(tr))
					if not ok then
						dbg.err = "m1: " .. tostring(err)
					end
				end
				task.wait(S.m1_interval)
			else
				task.wait(0.05)
			end
		end
	end)
	-- moves: every enabled tool has its own ready-time, so they fire back to back and again as soon as
	-- move_cd has passed. The tool list is cached (rebuilt on Backpack/toggle changes) -> no per-loop scans.
	task.spawn(function()
		while gen == my_gen do
			local remote
			if not S.farm or not S.moves then
				dbg.moves_state = "tắt"
			elseif not target then
				dbg.moves_state = "chưa có mục tiêu"
			elseif not in_attack_range() then
				dbg.moves_state = "ngoài tầm đánh"
			else
				remote = get_remote()
				dbg.moves_state = remote and "đang dùng chiêu" or "không thấy remote Communicate"
			end
			if remote then
				if mv.dirty then
					mv_rebuild()
				end
				local now = os.clock()
				local fired = false
				for _, m in ipairs(mv.list) do
					if m.tool.Parent and (mv.ready[m.name] or 0) <= now then
						mv.ready[m.name] = now + (orbit.active and S.orbit_move_cd or S.move_cd)
						local ok, err = pcall(send_move, remote, m.tool)
						if ok then
							dbg.moves = dbg.moves + 1
						else
							dbg.err = "move: " .. tostring(err)
						end
						fired = true
						break
					end
				end
				if fired then
					task.wait(orbit.active and math.min(S.move_gap, 0.05) or S.move_gap)
				else
					if #mv.list == 0 then
						dbg.moves_state = "không có chiêu nào được bật"
					end
					task.wait(0.05)
				end
			else
				task.wait(0.1)
			end
		end
	end)
	-- ultimate (nộ): press the key every ult_interval seconds while farming
	task.spawn(function()
		while gen == my_gen do
			task.wait(0.2)
			if not S.ult_auto then
				dbg.ult_state = "tắt"
			elseif not S.farm or not target then
				dbg.ult_state = "chờ farm / mục tiêu"
			else
				local remote = get_remote()
				if not remote then
					dbg.ult_state = "không thấy remote Communicate"
				else
					local now = os.clock()
					dbg.ult_state = string.format("bấm %s mỗi %g s", S.ult_key, S.ult_interval)
					if now - ult.last >= S.ult_interval then
						ult.last = now
						local ok, err = pcall(send_ult, remote)
						if not ok then
							dbg.err = "nộ: " .. tostring(err)
						end
					end
				end
			end
		end
	end)
end

-- ============================ anti-AFK ============================
local okvu, VirtualUser = pcall(game.GetService, game, "VirtualUser")
local function anti_afk_ping()
	if not okvu or not VirtualUser then
		return
	end
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new(0, 0))
	end)
end
track(lp.Idled:Connect(function()
	if S.anti_afk then
		anti_afk_ping()
	end
end))
do
	local my_gen = gen
	task.spawn(function()
		while gen == my_gen do
			task.wait(120)
			if gen == my_gen and S.anti_afk then
				anti_afk_ping()
			end
		end
	end)
end

local function set_farm(on)
	if S.farm == on then
		return
	end
	S.farm = on
	orbit.active = false
	orbit.target = nil
	set_target(nil)
	if on then
		status_cb("Đang farm | đang tìm người chơi...")
	else
		local remote = get_remote()
		if remote then
			pcall(function()
				remote:FireServer({ Goal = DB.goal.release, Tick = DB.tick })
			end)
		end
		restore_char()
		status_cb("Đã tắt farm")
	end
end

track(lp.CharacterAdded:Connect(function()
	changed_parts = {}
	mv.dirty = true -- the target is kept: after we respawn we go back to the same player
end))

-- ============================ anti-lag ============================
local Boost = {
	on = false,
	token = 0,
	saved = setmetatable({}, { __mode = "k" }),
	opts = { fx = true, map = true, lighting = true },
	conn = nil,
	quality = nil,
	fps_unlocked = false,
}

if type(saved.boost) == "table" and type(saved.boost.opts) == "table" then
	for k, v in pairs(saved.boost.opts) do
		if Boost.opts[k] ~= nil and type(v) == "boolean" then
			Boost.opts[k] = v
		end
	end
end

local function bset(inst, prop, value)
	pcall(function()
		local t = Boost.saved[inst]
		if not t then
			t = {}
			Boost.saved[inst] = t
		end
		if t[prop] == nil then
			t[prop] = inst[prop]
		end
		inst[prop] = value
	end)
end

local function in_character(inst)
	local m = inst:FindFirstAncestorOfClass("Model")
	return m ~= nil and m:FindFirstChildOfClass("Humanoid") ~= nil
end

local function reduce(inst)
	if Boost.opts.fx then
		if
			inst:IsA("ParticleEmitter")
			or inst:IsA("Trail")
			or inst:IsA("Beam")
			or inst:IsA("Smoke")
			or inst:IsA("Fire")
			or inst:IsA("Sparkles")
			or inst:IsA("PointLight")
			or inst:IsA("SpotLight")
			or inst:IsA("SurfaceLight")
		then
			bset(inst, "Enabled", false)
			return
		end
	end
	if Boost.opts.map then
		if inst:IsA("Decal") or inst:IsA("Texture") then
			if not in_character(inst) then
				bset(inst, "Transparency", 1)
			end
		elseif inst:IsA("BasePart") then
			if not in_character(inst) then
				bset(inst, "Material", Enum.Material.SmoothPlastic)
				bset(inst, "CastShadow", false)
				bset(inst, "Reflectance", 0)
			end
		end
	end
end

local function boost_restore()
	Boost.token = Boost.token + 1
	if Boost.conn then
		Boost.conn:Disconnect()
		Boost.conn = nil
	end
	for inst, props in pairs(Boost.saved) do
		for prop, value in pairs(props) do
			pcall(function()
				inst[prop] = value
			end)
		end
	end
	Boost.saved = setmetatable({}, { __mode = "k" })
	if Boost.quality ~= nil then
		pcall(function()
			settings().Rendering.QualityLevel = Boost.quality
		end)
		Boost.quality = nil
	end
end

local function boost_apply()
	Boost.token = Boost.token + 1
	local tok = Boost.token

	if Boost.opts.lighting then
		bset(Lighting, "GlobalShadows", false)
		for _, e in ipairs(Lighting:GetChildren()) do
			if e:IsA("PostEffect") then
				bset(e, "Enabled", false)
			end
		end
		pcall(function()
			Boost.quality = Boost.quality or settings().Rendering.QualityLevel
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
		end)
		local terrain = Workspace:FindFirstChildOfClass("Terrain")
		if terrain then
			bset(terrain, "WaterWaveSize", 0)
			bset(terrain, "WaterWaveSpeed", 0)
			bset(terrain, "WaterReflectance", 0)
			bset(terrain, "Decoration", false)
		end
	end

	Boost.conn = Workspace.DescendantAdded:Connect(function(d)
		if Boost.on then
			reduce(d)
		end
	end)

	task.spawn(function()
		local n = 0
		for _, d in ipairs(Workspace:GetDescendants()) do
			if Boost.token ~= tok then
				return
			end
			reduce(d)
			n = n + 1
			if n % 400 == 0 then
				task.wait()
			end
		end
	end)
end

local function set_boost(on)
	if Boost.on == on then
		return
	end
	Boost.on = on
	if on then
		boost_apply()
	else
		boost_restore()
	end
end

local function boost_refresh()
	if Boost.on then
		boost_restore()
		boost_apply()
	end
end

local function set_fps_unlock(on)
	if not setfpscap then
		return false
	end
	Boost.fps_unlocked = on
	pcall(setfpscap, on and 240 or 60) -- 60 = assumed default cap, not read from the game
	return true
end

-- ============================ UI ============================
local SCRIPT_VERSION = "v2"
local BG_IMAGE = "rbxassetid://123720224072919" -- background of the menu and of the round button

local T = {
	bg = Color3.fromRGB(16, 16, 22),
	panel = Color3.fromRGB(24, 24, 33),
	row = Color3.fromRGB(32, 32, 44),
	accent = Color3.fromRGB(128, 92, 255),
	accent2 = Color3.fromRGB(70, 160, 255),
	text = Color3.fromRGB(236, 236, 244),
	sub = Color3.fromRGB(148, 148, 166),
	off = Color3.fromRGB(58, 58, 74),
}

local function mk(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do
		o[k] = v
	end
	if parent then
		o.Parent = parent
	end
	return o
end

local function corner(o, r)
	return mk("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o)
end

local function tween(o, t, props)
	local tw = TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local gui_parent
do
	local ok, h = pcall(function()
		return gethui and gethui()
	end)
	if ok and h then
		gui_parent = h
	else
		local ok2, cg = pcall(function()
			return game:GetService("CoreGui")
		end)
		gui_parent = (ok2 and cg) or lp:WaitForChild("PlayerGui")
	end
end

local gui = mk("ScreenGui", {
	Name = "TSB_Farm_" .. tostring(math.random(1000, 9999)),
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	IgnoreGuiInset = true,
}, gui_parent)
if syn and syn.protect_gui then
	pcall(syn.protect_gui, gui)
end

local win = mk("CanvasGroup", {
	Size = UDim2.fromOffset(560, 390),
	Position = UDim2.new(0.5, -280, 0.5, -195),
	BackgroundColor3 = T.bg,
	GroupTransparency = 1,
	Active = true,
}, gui)
corner(win, 14)
mk("UIStroke", { Color = T.accent, Transparency = 0.55, Thickness = 1.2 }, win)
local win_scale = mk("UIScale", { Scale = 0.92 }, win)
mk("ImageLabel", {
	Name = "Background",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Image = BG_IMAGE,
	ScaleType = Enum.ScaleType.Crop,
	ImageTransparency = 0.45,
	ZIndex = 0,
}, win)

local header = mk("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = T.panel, BackgroundTransparency = 0.3 }, win)
mk("UIGradient", {
	Color = ColorSequence.new(T.accent, T.accent2),
	Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.82), NumberSequenceKeypoint.new(1, 0.95) }),
	Rotation = 20,
}, header)
mk("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(16, 0),
	Size = UDim2.new(0, 150, 1, 0),
	Font = Enum.Font.GothamBold,
	TextSize = 16,
	TextColor3 = T.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Khánh Script",
}, header)
local ver_badge = mk("TextLabel", {
	BackgroundColor3 = T.accent,
	Position = UDim2.fromOffset(150, 12),
	Size = UDim2.fromOffset(32, 20),
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	TextColor3 = T.text,
	Text = SCRIPT_VERSION,
}, header)
corner(ver_badge, 6)
local status = mk("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 190, 0, 0),
	Size = UDim2.new(1, -300, 1, 0),
	Font = Enum.Font.Gotham,
	TextSize = 12,
	TextColor3 = T.sub,
	TextXAlignment = Enum.TextXAlignment.Right,
	TextTruncate = Enum.TextTruncate.AtEnd,
	Text = "Chờ",
}, header)
status_cb = function(text)
	status.Text = text
end

local min_btn = mk("TextButton", {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -78, 0.5, 0),
	Size = UDim2.fromOffset(28, 28),
	BackgroundColor3 = T.row,
	Font = Enum.Font.GothamBold,
	TextSize = 16,
	TextColor3 = T.text,
	Text = "-",
	AutoButtonColor = false,
}, header)
corner(min_btn, 8)
local search_btn = mk("TextButton", {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -44, 0.5, 0),
	Size = UDim2.fromOffset(28, 28),
	BackgroundColor3 = T.row,
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	TextColor3 = T.text,
	Text = "Q",
	AutoButtonColor = false,
}, header)
corner(search_btn, 8)
local close_btn = mk("TextButton", {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -10, 0.5, 0),
	Size = UDim2.fromOffset(28, 28),
	BackgroundColor3 = T.row,
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	TextColor3 = T.text,
	Text = "X",
	AutoButtonColor = false,
}, header)
corner(close_btn, 8)

local side = mk("Frame", {
	Position = UDim2.fromOffset(0, 44),
	Size = UDim2.new(0, 120, 1, -44),
	BackgroundColor3 = T.panel,
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
}, win)
mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, side)
mk("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, side)

local search_row = mk("Frame", {
	Position = UDim2.fromOffset(120, 44),
	Size = UDim2.new(1, -120, 0, 0),
	BackgroundColor3 = T.panel,
	ClipsDescendants = true,
	Visible = false,
}, win)
local search_box = mk("TextBox", {
	Position = UDim2.fromOffset(10, 6),
	Size = UDim2.new(1, -20, 0, 26),
	BackgroundColor3 = T.row,
	Font = Enum.Font.Gotham,
	TextSize = 12,
	TextColor3 = T.text,
	PlaceholderText = "Tìm trong tab này...",
	PlaceholderColor3 = T.sub,
	Text = "",
	ClearTextOnFocus = false,
	TextXAlignment = Enum.TextXAlignment.Left,
}, search_row)
corner(search_box, 6)
mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, search_box)

local content = mk("Frame", {
	Position = UDim2.fromOffset(120, 44),
	Size = UDim2.new(1, -120, 1, -44),
	BackgroundTransparency = 1,
}, win)

local search_open = false
local function set_search_open(open)
	search_open = open
	search_row.Visible = open
	tween(search_row, 0.15, { Size = UDim2.new(1, -120, 0, open and 38 or 0) })
	tween(content, 0.15, { Position = UDim2.fromOffset(120, open and 82 or 44), Size = UDim2.new(1, -120, 1, open and -82 or -44) })
	if open then
		search_box:CaptureFocus()
	end
end
search_btn.MouseButton1Click:Connect(function()
	set_search_open(not search_open)
end)

local function apply_search(page)
	local q = string.lower(search_box.Text or "")
	for _, d in ipairs(page:GetDescendants()) do
		local sk = d:GetAttribute("sk")
		if sk then
			d.Visible = (q == "") or string.find(sk, q, 1, true) ~= nil
		end
	end
end

local pages, tab_btns = {}, {}

local function select_tab(name)
	for n, p in pairs(pages) do
		local sel = (n == name)
		p.Visible = sel
		tween(tab_btns[n], 0.18, { BackgroundTransparency = sel and 0 or 1, TextColor3 = sel and T.text or T.sub })
		if sel then
			apply_search(p)
		end
	end
end
search_box:GetPropertyChangedSignal("Text"):Connect(function()
	for _, p in pairs(pages) do
		if p.Visible then
			apply_search(p)
		end
	end
end)

local function new_page(name, order)
	local page = mk("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = T.accent,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false,
	}, content)
	mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, page)
	mk("UIPadding", {
		PaddingTop = UDim.new(0, 10),
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 10),
	}, page)
	pages[name] = page

	local b = mk("TextButton", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = T.row,
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextColor3 = T.sub,
		Text = name,
		AutoButtonColor = false,
		LayoutOrder = order,
	}, side)
	corner(b, 8)
	tab_btns[name] = b
	b.MouseButton1Click:Connect(function()
		select_tab(name)
	end)
	return page
end

local function add_label(page, text)
	return mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = T.accent2,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
	}, page)
end

local function add_note(page, text, height)
	return mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, height or 32),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = T.sub,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = text,
	}, page)
end

local function add_toggle(page, text, get, set)
	local row = mk("TextButton", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = T.row,
		Text = "",
		AutoButtonColor = false,
	}, page)
	corner(row, 8)
	mk("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -70, 1, 0),
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextColor3 = T.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
	}, row)
	local track_f = mk("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(40, 20),
		BackgroundColor3 = T.off,
	}, row)
	corner(track_f, 10)
	local knob = mk("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 2, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = T.text,
	}, track_f)
	corner(knob, 8)
	row:SetAttribute("sk", string.lower(text))

	local function render(animate)
		local on = get()
		local pos = on and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
		local col = on and T.accent or T.off
		if animate then
			tween(knob, 0.18, { Position = pos })
			tween(track_f, 0.18, { BackgroundColor3 = col })
		else
			knob.Position = pos
			track_f.BackgroundColor3 = col
		end
	end
	render(false)
	row.MouseButton1Click:Connect(function()
		set(not get())
		render(true)
	end)
	return { render = render }
end

local function add_cycle(page, text, options, get, set)
	local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = T.row }, page)
	corner(row, 8)
	row:SetAttribute("sk", string.lower(text))
	mk("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -170, 1, 0),
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextColor3 = T.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
	}, row)
	local btn = mk("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(150, 24),
		BackgroundColor3 = T.accent,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = T.text,
		Text = get(),
		AutoButtonColor = false,
	}, row)
	corner(btn, 6)
	btn.MouseButton1Click:Connect(function()
		local idx = 1
		for i, o in ipairs(options) do
			if o == get() then
				idx = i
			end
		end
		idx = (idx % #options) + 1
		set(options[idx])
		btn.Text = options[idx]
	end)
end

local function add_textbox(page, text, get, set, placeholder)
	local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 58), BackgroundColor3 = T.row }, page)
	corner(row, 8)
	row:SetAttribute("sk", string.lower(text))
	mk("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 4),
		Size = UDim2.new(1, -24, 0, 18),
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextColor3 = T.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
	}, row)
	local box = mk("TextBox", {
		Position = UDim2.fromOffset(12, 26),
		Size = UDim2.new(1, -24, 0, 26),
		BackgroundColor3 = T.off,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = T.text,
		PlaceholderText = placeholder or "",
		PlaceholderColor3 = T.sub,
		Text = get(),
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, row)
	corner(box, 6)
	mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, box)
	box.FocusLost:Connect(function()
		set(box.Text)
	end)
	return box
end

local function fmt(v)
	return string.format("%g", math.floor(v * 1000 + 0.5) / 1000)
end

local function add_slider(page, text, min, max, step, get, set, suffix)
	local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = T.row }, page)
	corner(row, 8)
	row:SetAttribute("sk", string.lower(text))
	mk("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 4),
		Size = UDim2.new(1, -90, 0, 20),
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextColor3 = T.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
	}, row)
	local val = mk("TextLabel", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 4),
		Size = UDim2.fromOffset(80, 20),
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = T.accent2,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = "",
	}, row)
	local minus_b = mk("TextButton", {
		Position = UDim2.fromOffset(12, 26),
		Size = UDim2.fromOffset(22, 22),
		BackgroundColor3 = T.off,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = T.text,
		Text = "-",
		AutoButtonColor = false,
	}, row)
	corner(minus_b, 6)
	local plus_b = mk("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 26),
		Size = UDim2.fromOffset(22, 22),
		BackgroundColor3 = T.off,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = T.text,
		Text = "+",
		AutoButtonColor = false,
	}, row)
	corner(plus_b, 6)
	local hit = mk("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(40, 26),
		Size = UDim2.new(1, -80, 0, 22),
	}, row)
	local bar = mk("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 6),
		BackgroundColor3 = T.off,
	}, hit)

	corner(bar, 3)
	local fill = mk("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = T.accent }, bar)
	corner(fill, 3)
	mk("UIGradient", { Color = ColorSequence.new(T.accent, T.accent2) }, fill)

	local function render(v)
		fill.Size = UDim2.fromScale(math.clamp((v - min) / (max - min), 0, 1), 1)
		val.Text = fmt(v) .. (suffix or "")
	end
	render(get())

	local dragging = false
	local function from_x(x)
		local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		local v = min + a * (max - min)
		v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
		set(v)
		render(v)
	end
	local function nudge(dir)
		local v = math.clamp(get() + dir * step, min, max)
		set(v)
		render(v)
	end
	minus_b.MouseButton1Click:Connect(function()
		nudge(-1)
	end)
	plus_b.MouseButton1Click:Connect(function()
		nudge(1)
	end)
	local function is_press(i)
		return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
	end
	hit.InputBegan:Connect(function(i)
		if is_press(i) then
			dragging = true
			from_x(i.Position.X)
		end
	end)
	track(UserInputService.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			from_x(i.Position.X)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(i)
		if is_press(i) then
			dragging = false
		end
	end))
end

local function add_button(page, text, fn)
	local b = mk("TextButton", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = T.accent,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextColor3 = T.text,
		Text = text,
		AutoButtonColor = false,
	}, page)
	corner(b, 8)
	b:SetAttribute("sk", string.lower(text))
	mk("UIGradient", { Color = ColorSequence.new(T.accent, T.accent2), Rotation = 10 }, b)
	b.MouseEnter:Connect(function()
		tween(b, 0.15, { Size = UDim2.new(1, 0, 0, 36) })
	end)
	b.MouseLeave:Connect(function()
		tween(b, 0.15, { Size = UDim2.new(1, 0, 0, 34) })
	end)
	b.MouseButton1Click:Connect(fn)
	return b
end

local function grid2(page)
	local grid = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, page)
	mk("UIGridLayout", {
		CellSize = UDim2.new(0.487, 0, 0, 36),
		CellPadding = UDim2.new(0.026, 0, 0, 6),
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, grid)
	return grid
end

-- ---------- Farm tab ----------
local p_farm = new_page("Farm", 1)
add_label(p_farm, "Tự động farm người chơi")
local g_farm_a = grid2(p_farm)
local farm_toggle = add_toggle(g_farm_a, "Tự động farm (phím F)", function()
	return S.farm
end, function(v)
	set_farm(v)
end)
add_toggle(g_farm_a, "Spam M1", function()
	return S.m1
end, function(v)
	S.m1 = v
end)
add_cycle(p_farm, "Kiểu M1", { "Gói click", "Tool Normal Punch" }, function()
	return S.m1_mode
end, function(v)
	S.m1_mode = v
end)
add_cycle(p_farm, "Tầm M1", { "Cận chiến", "Đánh xa", "Đánh rồi lùi" }, function()
	return S.m1_range
end, function(v)
	S.m1_range = v
end)
local g_farm_b = grid2(p_farm)
add_toggle(g_farm_b, "Khóa mục tiêu (không đổi người)", function()
	return S.lock_target
end, function(v)
	S.lock_target = v
end)
add_toggle(g_farm_b, "Tự dùng chiêu (tất cả tool)", function()
	return S.moves
end, function(v)
	S.moves = v
end)
add_toggle(g_farm_b, "Tự nhắm chiêu (camera + thân)", function()
	return S.aim_lock
end, function(v)
	S.aim_lock = v
end)
add_toggle(g_farm_b, "Xuyên tường khi bay", function()
	return S.noclip
end, function(v)
	S.noclip = v
	if not v then
		restore_char()
	end
end)
add_toggle(g_farm_b, "Ổn định (PlatformStand)", function()
	return S.stabilize
end, function(v)
	S.stabilize = v
	if not v then
		local _, h = alive(lp)
		if h then
			h.PlatformStand = false
		end
	end
end)
add_toggle(g_farm_b, "Chống AFK (không bị kick)", function()
	return S.anti_afk
end, function(v)
	S.anti_afk = v
end)
add_toggle(g_farm_b, "Bỏ qua bạn bè", function()
	return S.skip_friends
end, function(v)
	S.skip_friends = v
end)
add_toggle(g_farm_b, "Bỏ qua người có ForceField", function()
	return S.skip_forcefield
end, function(v)
	S.skip_forcefield = v
end)
add_toggle(g_farm_b, "Cờ Mobile trong gói M1", function()
	return S.mobile_flag
end, function(v)
	S.mobile_flag = v
end)

add_label(p_farm, "Di chuyển")
add_slider(p_farm, "Tốc độ bay", 20, 400, 5, function()
	return S.fly_speed
end, function(v)
	S.fly_speed = v
end, " stud/s")
add_slider(p_farm, "Khoảng cách sau lưng mục tiêu", 1, 12, 0.5, function()
	return S.behind
end, function(v)
	S.behind = v
end, " stud")
add_slider(p_farm, "Độ cao lệch", -5, 10, 0.5, function()
	return S.height
end, function(v)
	S.height = v
end, " stud")
add_slider(p_farm, "Khoảng cách M1 xa", 6, 60, 1, function()
	return S.far_dist
end, function(v)
	S.far_dist = v
end, " stud")
add_slider(p_farm, "Độ cao M1 xa", -5, 20, 0.5, function()
	return S.far_height
end, function(v)
	S.far_height = v
end, " stud")
add_slider(p_farm, "Khoảng cách mục tiêu tối đa", 50, 2000, 50, function()
	return S.max_range
end, function(v)
	S.max_range = v
end, " stud")

add_label(p_farm, "Tấn công")
add_slider(p_farm, "Dự đoán hướng nhắm", 0, 0.4, 0.01, function()
	return S.lead
end, function(v)
	S.lead = v
end, " s")
add_slider(p_farm, "Tầm tấn công", 4, 40, 1, function()
	return S.attack_range
end, function(v)
	S.attack_range = v
end, " stud")
add_slider(p_farm, "Nhịp M1", 0.05, 0.6, 0.01, function()
	return S.m1_interval
end, function(v)
	S.m1_interval = v
end, " s")
add_slider(p_farm, "Hồi mỗi chiêu (thử lại)", 0.3, 10, 0.1, function()
	return S.move_cd
end, function(v)
	S.move_cd = v
end, " s")
add_slider(p_farm, "Cách nhau giữa các chiêu", 0.03, 0.5, 0.01, function()
	return S.move_gap
end, function(v)
	S.move_gap = v
end, " s")
add_slider(p_farm, "Chờ khi mất mục tiêu", 0.5, 8, 0.5, function()
	return S.lose_grace
end, function(v)
	S.lose_grace = v
end, " s")
add_slider(p_farm, "Chờ xác nhận địch đã chết", 0.1, 3, 0.1, function()
	return S.dead_confirm
end, function(v)
	S.dead_confirm = v
end, " s")
add_toggle(p_farm, "Tự bỏ mục tiêu bị kẹt", function()
	return S.auto_skip_stuck
end, function(v)
	S.auto_skip_stuck = v
end)
add_slider(p_farm, "Bỏ mục tiêu kẹt sau", 3, 30, 1, function()
	return S.stuck_timeout
end, function(v)
	S.stuck_timeout = v
end, " s")
add_note(p_farm, "Khoảng cách, nhịp và dự đoán là giá trị mặc định chưa chỉnh - tự điều chỉnh trong game.", 44)

-- ---------- Moves tab ----------
local p_moves = new_page("Chiêu", 2)
add_label(p_moves, "Chiêu tìm thấy trên nhân vật")
local move_holder = mk("Frame", {
	Size = UDim2.new(1, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
}, p_moves)
mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, move_holder)

local function rebuild_moves()
	mv.dirty = true
	for _, c in ipairs(move_holder:GetChildren()) do
		if not c:IsA("UIListLayout") then
			c:Destroy()
		end
	end
	local names = list_tool_names()
	if #names == 0 then
		add_note(move_holder, "Chưa thấy tool nào (vào trận rồi bấm Làm mới).", 32)
		return
	end
	for _, n in ipairs(names) do
		if S.move_on[n] == nil then
			S.move_on[n] = true
		end
		add_toggle(move_holder, n, function()
			return S.move_on[n]
		end, function(v)
			S.move_on[n] = v
			mv.dirty = true
		end)
	end
end

add_button(p_moves, "Làm mới danh sách", rebuild_moves)
add_button(p_moves, "Bật tất cả", function()
	for _, n in ipairs(list_tool_names()) do
		S.move_on[n] = true
	end
	rebuild_moves()
end)
add_button(p_moves, "Tắt tất cả", function()
	for _, n in ipairs(list_tool_names()) do
		S.move_on[n] = false
	end
	rebuild_moves()
end)
add_note(
	p_moves,
	"Danh sách đọc từ Backpack nên đổi theo nhân vật bạn chơi. Log chỉ ghi được 4 chiêu cơ bản (Normal Punch, Consecutive Punches, Shove, Uppercut); tool khác dùng cùng kiểu gói tin với Tool=<tool đó> - chưa kiểm chứng. Tắt chiêu ultimate ở đây nếu muốn để dành.",
	120
)
rebuild_moves()

local bp_conns = {}
local refresh_pending = false
local function schedule_move_refresh()
	if refresh_pending then
		return
	end
	refresh_pending = true
	local my_gen = gen
	task.delay(0.5, function()
		refresh_pending = false
		if gen == my_gen then
			rebuild_moves()
		end
	end)
end
local function hook_backpack()
	for _, c in ipairs(bp_conns) do
		pcall(function()
			c:Disconnect()
		end)
	end
	bp_conns = {}
	local bp = lp:FindFirstChildOfClass("Backpack")
	if bp then
		bp_conns[#bp_conns + 1] = bp.ChildAdded:Connect(schedule_move_refresh)
		bp_conns[#bp_conns + 1] = bp.ChildRemoved:Connect(schedule_move_refresh)
	end
end
hook_backpack()
track(lp.CharacterAdded:Connect(function()
	task.wait(1) -- a new Backpack is created on every spawn
	hook_backpack()
	rebuild_moves()
end))

-- ---------- Dodge tab ----------
local p_dodge = new_page("Né chiêu", 3)
add_label(p_dodge, "Tự né chiêu")
add_toggle(p_dodge, "Tự né đòn đánh tới", function()
	return S.dodge
end, function(v)
	S.dodge = v
end)
add_toggle(p_dodge, "Né tức thì (dịch chuyển ngay)", function()
	return S.dodge_snap
end, function(v)
	S.dodge_snap = v
end)
add_cycle(p_dodge, "Kiểu né", { "Bước né", "Gói dash", "Cả hai" }, function()
	return S.dodge_method
end, function(v)
	S.dodge_method = v
end)
add_toggle(p_dodge, "Chỉ khi đối thủ quay mặt về mình", function()
	return S.dodge_facing_only
end, function(v)
	S.dodge_facing_only = v
end)
add_slider(p_dodge, "Tầm phát hiện", 8, 60, 1, function()
	return S.dodge_range
end, function(v)
	S.dodge_range = v
end, " stud")
add_slider(p_dodge, "Khoảng cách bước né", 3, 20, 0.5, function()
	return S.dodge_dist
end, function(v)
	S.dodge_dist = v
end, " stud")
add_slider(p_dodge, "Độ cao bước né", 0, 10, 0.5, function()
	return S.dodge_height
end, function(v)
	S.dodge_height = v
end, " stud")
add_slider(p_dodge, "Thời gian bước né", 0.1, 1, 0.05, function()
	return S.dodge_time
end, function(v)
	S.dodge_time = v
end, " s")
add_slider(p_dodge, "Thời gian tối thiểu giữa 2 lần né", 0.2, 3, 0.1, function()
	return S.dodge_cd
end, function(v)
	S.dodge_cd = v
end, " s")
add_slider(p_dodge, "Hồi chiêu gói dash", 0.5, 6, 0.1, function()
	return S.dash_cd
end, function(v)
	S.dash_cd = v
end, " s")
add_label(p_dodge, "Học (hiệu chỉnh)")
add_toggle(p_dodge, "Chế độ học (ghi animation của địch)", function()
	return S.learn
end, function(v)
	S.learn = v
end)
local learn_label = add_note(p_dodge, "Bật chế độ học và để địch đánh gần bạn.", 110)
learn_cb = function(text)
	learn_label.Text = text
end
add_button(p_dodge, "Bỏ qua animation vừa ghi", function()
	if last_learn_id then
		ignore_anim[last_learn_id] = true
		learn_label.Text = "Đã bỏ qua: " .. last_learn_id
	end
end)
add_button(p_dodge, "Xóa danh sách bỏ qua", function()
	ignore_anim = {}
	learn_label.Text = "Đã xóa danh sách bỏ qua."
end)
add_note(
	p_dodge,
	"Cách phát hiện chỉ là đoán: người chơi trong tầm vừa bắt đầu một animation hành động không lặp. Log không có dữ liệu đòn đánh tới, nên hãy dùng chế độ học và bỏ qua các animation không phải đòn đánh. Gói dash chép đúng 1 mẫu KeyPress trong log (chưa tái tạo bước 'delete bv') - thử nghiệm.",
	130
)

-- ---------- Xoay tab ----------
local p_orbit = new_page("Xoay", 4)
add_label(p_orbit, "Xoay quanh địch đứng yên")
add_toggle(p_orbit, "Xoay quanh địch khi đứng yên", function()
	return S.orbit
end, function(v)
	S.orbit = v
end)
add_toggle(p_orbit, "Luôn xoay khi đánh (không cần địch đứng yên)", function()
	return S.orbit_always
end, function(v)
	S.orbit_always = v
end)
add_slider(p_orbit, "Đứng yên bao lâu thì xoay", 0.5, 6, 0.5, function()
	return S.still_time
end, function(v)
	S.still_time = v
end, " s")
add_slider(p_orbit, "Ngưỡng coi là đứng yên", 0.5, 8, 0.5, function()
	return S.still_speed
end, function(v)
	S.still_speed = v
end, " stud/s")
add_slider(p_orbit, "Bán kính xoay", 2, 20, 0.5, function()
	return S.orbit_radius
end, function(v)
	S.orbit_radius = v
end, " stud")
add_slider(p_orbit, "Tốc độ xoay", 0.5, 8, 0.25, function()
	return S.orbit_speed
end, function(v)
	S.orbit_speed = v
end, " rad/s")
add_slider(p_orbit, "Hồi chiêu khi xoay (spam)", 0.1, 3, 0.05, function()
	return S.orbit_move_cd
end, function(v)
	S.orbit_move_cd = v
end, " s")
add_note(
	p_orbit,
	"Bật 'Luôn xoay khi đánh' thì bạn bay vòng quanh địch suốt trận, luôn quay mặt vào tâm và spam chiêu nhanh. Tắt đi thì chỉ xoay khi địch đứng yên đủ lâu. Cần bật 'Tự dùng chiêu' ở tab Farm. Mọi số ở đây là giá trị chưa chỉnh.",
	84
)

-- ---------- Nộ tab ----------
local p_ult = new_page("Nộ", 5)
add_label(p_ult, "Tự bật nộ")
add_toggle(p_ult, "Tự bật nộ khi đang farm", function()
	return S.ult_auto
end, function(v)
	S.ult_auto = v
end)
local ult_box
ult_box = add_textbox(p_ult, "Phím bật nộ (tên KeyCode, vd: G)", function()
	return S.ult_key
end, function(v)
	local name = trim(v)
	if #name == 1 then
		name = name:upper()
	end
	local ok, kc = pcall(function()
		return Enum.KeyCode[name]
	end)
	if ok and kc then
		S.ult_key = name
	else
		status_cb("Tên phím không hợp lệ: " .. name)
	end
	ult_box.Text = S.ult_key
end, "G")
add_slider(p_ult, "Chu kỳ bấm", 1, 30, 0.5, function()
	return S.ult_interval
end, function(v)
	S.ult_interval = v
end, " s")
add_note(
	p_ult,
	"Gói tin chép từ log (1 mẫu: Key=G, MoveDirection=0, Goal=KeyPress). Script bấm phím theo chu kỳ khi đang farm; bấm lúc nộ chưa đầy có bị bỏ qua hay không thì chưa kiểm chứng.",
	84
)

-- ---------- Anti-lag tab ----------
local p_boost = new_page("Chống lag", 6)
add_label(p_boost, "Tăng FPS")
local boost_toggle = add_toggle(p_boost, "Chống lag (công tắc chính)", function()
	return Boost.on
end, function(v)
	set_boost(v)
end)
add_toggle(p_boost, "Tắt hiệu ứng hạt / vệt / đèn", function()
	return Boost.opts.fx
end, function(v)
	Boost.opts.fx = v
	boost_refresh()
end)
add_toggle(p_boost, "Đơn giản hóa map (vật liệu, bóng, decal)", function()
	return Boost.opts.map
end, function(v)
	Boost.opts.map = v
	boost_refresh()
end)
add_toggle(p_boost, "Ánh sáng, nước, chất lượng đồ họa", function()
	return Boost.opts.lighting
end, function(v)
	Boost.opts.lighting = v
	boost_refresh()
end)
local fps_toggle = add_toggle(p_boost, "Mở khóa giới hạn FPS (240)", function()
	return Boost.fps_unlocked
end, function(v)
	if not set_fps_unlock(v) then
		status_cb("Executor không có setfpscap")
	end
end)
add_note(p_boost, "Tắt đi sẽ khôi phục mọi thứ script đã đổi. Hiệu ứng giao tranh mới sinh ra cũng bị tắt khi đang bật.", 58)

-- ---------- Info tab ----------
local p_info = new_page("Thông tin", 7)
add_label(p_info, "Gỡ lỗi trực tiếp")
local debug_label = add_note(p_info, "...", 178)
debug_cb = function()
	debug_label.Text = string.format(
		"M1: %s (đã gửi %d)\nChiêu: %s (đã gửi %d)\nNộ: %s (đã bật %d lần)\nSố lần né: %d  |  Gói dash: %d\nBỏ mục tiêu gần nhất: %s\nHiệu năng: khung chậm nhất %.0f ms | script TB %.2f ms (cao nhất %.2f)\nLỗi gần nhất: %s",
		dbg.m1_state,
		dbg.m1,
		dbg.moves_state,
		dbg.moves,
		dbg.ult_state,
		dbg.ult_sent,
		dbg.dodges,
		dbg.dashes,
		dbg.drop,
		perf.dt_ms,
		perf.avg_ms,
		perf.cost_ms,
		dbg.err == "" and "không có" or dbg.err
	)
end
add_label(p_info, "Tự kiểm tra")
local info_text = add_note(p_info, "Bấm Chạy kiểm tra.", 126)
add_button(p_info, "Chạy kiểm tra", function()
	local lines = {}
	lines[#lines + 1] = (game.PlaceId == DB.place_id) and "PlaceId: khớp với log"
		or ("PlaceId: " .. game.PlaceId .. " (log là " .. DB.place_id .. ")")
	lines[#lines + 1] = get_remote() and "Remote Communicate: có" or "Remote Communicate: KHÔNG thấy"
	lines[#lines + 1] = "Tool trên nhân vật: " .. #list_tool_names()
	lines[#lines + 1] = "Người chơi khác: " .. math.max(#Players:GetPlayers() - 1, 0)
	lines[#lines + 1] = "setfpscap: " .. (setfpscap and "có" or "không")
	lines[#lines + 1] = "Lưu cài đặt: " .. (can_fs and ("có (" .. DB.save_file .. ")") or "không (executor thiếu writefile/readfile)")
	info_text.Text = table.concat(lines, "\n")
end)
add_button(p_info, "Xóa cài đặt đã lưu", function()
	save_paused = true
	if can_fs and type(delfile) == "function" then
		pcall(function()
			if isfile(DB.save_file) then
				delfile(DB.save_file)
			end
		end)
	end
	info_text.Text = "Đã xóa file cài đặt. Chạy lại script để về mặc định."
end)
add_note(
	p_info,
	"Cài đặt tự lưu mỗi vài giây khi có thay đổi và được nạp lại lần chạy sau.",
	32
)
add_note(
	p_info,
	"M1 không trúng? Xem dòng M1 ở trên: số 'đã gửi' tăng mà không mất máu = server đang từ chối gói tin (thử đổi kiểu M1 / cờ Mobile); kẹt ở 'ngoài tầm đánh' hoặc 'chưa có mục tiêu' = lỗi vị trí.",
	90
)

-- ============================ window behaviour ============================
select_tab("Farm")

local menu_open = false
local minimized = false
local full_size = UDim2.fromOffset(560, 390)
min_btn.MouseButton1Click:Connect(function()
	minimized = not minimized
	side.Visible = not minimized
	content.Visible = not minimized
	search_row.Visible = not minimized and search_open
	tween(win, 0.18, { Size = minimized and UDim2.fromOffset(560, 44) or full_size })
	min_btn.Text = minimized and "+" or "-"
end)
local function set_menu(open)
	menu_open = open
	if open then
		win.Visible = true
		tween(win, 0.28, { GroupTransparency = 0 })
		tween(win_scale, 0.28, { Scale = 1 })
	else
		local tw = tween(win, 0.2, { GroupTransparency = 1 })
		tween(win_scale, 0.2, { Scale = 0.92 })
		tw.Completed:Connect(function()
			if not menu_open then
				win.Visible = false
			end
		end)
	end
end

do
	local dragging, start_in, start_pos
	header.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, start_in, start_pos = true, i.Position, win.Position
		end
	end)
	track(UserInputService.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - start_in
			win.Position = UDim2.new(start_pos.X.Scale, start_pos.X.Offset + d.X, start_pos.Y.Scale, start_pos.Y.Offset + d.Y)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
end

close_btn.MouseButton1Click:Connect(function()
	set_menu(false)
end)

local fab = mk("ImageButton", {
	Position = UDim2.new(0, 12, 0.5, -20),
	Size = UDim2.fromOffset(40, 40),
	BackgroundColor3 = T.bg,
	Image = BG_IMAGE,
	ScaleType = Enum.ScaleType.Crop,
	AutoButtonColor = false,
}, gui)
corner(fab, 20)
mk("UIStroke", { Color = T.accent, Thickness = 1.5, Transparency = 0.3 }, fab)
fab.MouseButton1Click:Connect(function()
	set_menu(not menu_open)
end)

track(UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == DB.menu_key then
		set_menu(not menu_open)
	elseif input.KeyCode == DB.farm_key then
		set_farm(not S.farm)
		farm_toggle.render(true)
	end
end))

-- ============================ lifecycle ============================
-- ============================ saved settings (save) ============================
local last_saved = ""
local function snapshot()
	local out = { ver = DB.settings_ver, S = {}, boost = { on = Boost.on, fps = Boost.fps_unlocked, opts = {} }, ignore = {} }
	for k, v in pairs(S) do
		if k ~= "farm" and k ~= "learn" then
			local t = type(v)
			if t == "number" or t == "boolean" or t == "string" then
				out.S[k] = v
			elseif k == "move_on" then
				local m = {}
				for n, b in pairs(v) do
					m[n] = b and true or false
				end
				out.S[k] = m
			end
		end
	end
	for k, v in pairs(Boost.opts) do
		out.boost.opts[k] = v
	end
	for id in pairs(ignore_anim) do
		out.ignore[#out.ignore + 1] = id
	end
	return out
end

local function save_settings(force)
	if not can_fs or save_paused then
		return
	end
	local ok, json = pcall(function()
		return HttpService:JSONEncode(snapshot())
	end)
	if not ok or (json == last_saved and not force) then
		return
	end
	if pcall(writefile, DB.save_file, json) then
		last_saved = json
	end
end

local function destroy()
	pcall(save_settings, true) -- before anything is switched off below
	gen = gen + 1
	S.farm = false
	S.dodge = false
	S.learn = false
	pcall(function()
		RunService:UnbindFromRenderStep(AIM_STEP)
	end)
	pcall(restore_char)
	pcall(boost_restore)
	for _, c in ipairs(conns) do
		pcall(function()
			c:Disconnect()
		end)
	end
	conns = {}
	for _, c in ipairs(bp_conns) do
		pcall(function()
			c:Disconnect()
		end)
	end
	bp_conns = {}
	pcall(function()
		gui:Destroy()
	end)
	env.__TSB_FARM = nil
end
env.__TSB_FARM = { destroy = destroy }

start_loops()
set_menu(true)

-- restore what was running last time (farm itself never auto-starts)
if type(saved.boost) == "table" then
	if saved.boost.on == true then
		set_boost(true)
		boost_toggle.render(false)
	end
	if saved.boost.fps == true and set_fps_unlock(true) then
		fps_toggle.render(false)
	end
end

do
	local my_gen = gen
	task.spawn(function()
		while gen == my_gen do
			task.wait(3)
			if gen == my_gen then
				pcall(save_settings, false)
			end
		end
	end)
end

if game.PlaceId ~= DB.place_id then
	status_cb("PlaceId khác log (" .. DB.place_id .. ") - chạy kiểm tra ở tab Thông tin")
elseif not get_remote() then
	status_cb("Chưa thấy remote Communicate - vào trận rồi chạy kiểm tra ở tab Thông tin")
else
	status_cb("Sẵn sàng")
end
