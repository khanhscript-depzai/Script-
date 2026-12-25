--[[
  Khanh Script  -  Toilet Tower Defense (PlaceId tran 14082129854, lobby 13775256536)

  Tab Auto   : Lobby (chon cho + Auto join, THU NGHIEM) / Game (Auto skip, Auto choi lai, so tran) / chan doan bam nut.
  Tab Macro  : ten, Record (het tran tu tat + luu JSON), Play, nap file.
  Tab Summon : hoc nut Summon bang cach tu bam 1 lan, Auto Summon.
  Tab UI     : do trong suot, loc ping, thong tin executor, go script.
  Giao dien: thanh ben trai, o Search loc muc trong tab, nut "<" an/hien thanh ben, "-" thu nho
  (bam nut tron co anh de mo lai), keo goc phai duoi de doi kich thuoc.

  Gia dinh (CHUA kiem chung trong game): xem ghi chu trong ban giao. Auto join chi doan theo
  ProximityPrompt / Seat co ten giong join, queue, lobby, elevator, portal, seat...
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local lp = Players.LocalPlayer

local env = (getgenv and getgenv()) or _G
if env.__EVEDA_TTD and env.__EVEDA_TTD.unload then
	pcall(env.__EVEDA_TTD.unload)
end
if env.__EVEDA_KS and env.__EVEDA_KS.unload then
	pcall(env.__EVEDA_KS.unload)
end
if env.__EVEDA_TTD2 and env.__EVEDA_TTD2.unload then
	pcall(env.__EVEDA_TTD2.unload)
end

local VIM
pcall(function()
	VIM = game:GetService("VirtualInputManager")
end)

---------------------------------------------------------------- config / state
local CFG = {
	image_id = "rbxassetid://135592383092587",
	folder = "Eveda_TTD",
	vote_path = { "VotingUI", "VoteFrame" },
	skipframe_path = { "Match", "MatchInfo", "TopText", "SkipWave" },
	skip_path = { "Match", "MatchInfo", "TopText", "SkipWave", "SkipButton", "SkipWave" },
	finish_path = { "FinishUI", "MatchFinish" },
	again_path = { "FinishUI", "MatchFinish", "MatchFinishFrame", "EndOptions", "PlayAgain", "ButtonFrame", "PlayAgainButton" },
	wave_root = { "Match", "MatchInfo", "TopText" },
	max_actions = 5000,
}
local TEMPLATE_PATH = CFG.folder .. "/summon_template.json"

local METHODS = {
	"conn Activated",
	"conn Click",
	"conn Down/Up",
	"firesignal",
	"VIM chuột (inset)",
	"VIM chuột (không inset)",
	"VIM chạm",
	"Select + Enter",
}

local S = {
	alive = true,
	-- farm
	autoskip = false,
	autoagain = false,
	rounds_target = 0,
	rounds_done = 0,
	click_mode = 0, -- 0 = Auto, 1..#METHODS = khoa
	skip_good = nil,
	again_good = nil,
	skip_rot = 0,
	again_rot = 0,
	skip_busy = false,
	again_busy = false,
	skip_n = 0,
	again_n = 0,
	skip_info = "-",
	again_info = "-",
	skip_next = 0,
	again_next = 0,
	-- macro
	name = "macro1",
	play = false,
	filter_ping = true,
	replaying = false,
	replay_token = 0,
	replay_i = 0,
	replay_fail = 0,
	-- random / summon
	learn = false,
	template = nil,
	autosummon = false,
	summon_delay = 1,
	summon_target = 0,
	summon_count = 0,
	-- match
	in_round = false,
	match_t0 = nil,
	vote_was = false,
	fin_was = false,
	sv_was = false,
	first = true,
	wave = nil,
	-- ui
	dim = 0.3,
	msg = "Sẵn sàng.",
}

local rec = { on = false, t0 = nil, dropped = 0 }
local macro = { actions = {} }
local painters = {}

local conns = {}
local function track(c)
	conns[#conns + 1] = c
	return c
end

local function new(class, props, parent)
	local i = Instance.new(class)
	for k, v in pairs(props) do
		i[k] = v
	end
	if parent then
		i.Parent = parent
	end
	return i
end

local function say(t)
	S.msg = t
end

local function PG()
	return lp:FindFirstChildOfClass("PlayerGui")
end

local function getp(root, path)
	local c = root
	for _, n in ipairs(path) do
		c = c and c:FindFirstChild(n)
	end
	return c
end

local function is_visible(g)
	if not g or not g.Parent then
		return false
	end
	local c = g
	while c and not c:IsA("PlayerGui") do
		if c:IsA("GuiObject") and not c.Visible then
			return false
		end
		if c:IsA("ScreenGui") and not c.Enabled then
			return false
		end
		c = c.Parent
	end
	return c ~= nil
end

local function trunc(s, n)
	local o = utf8.offset(s, n + 1)
	if o then
		return s:sub(1, o - 1) .. "…"
	end
	return s
end

local function resolve_image(id)
	local n = tonumber(tostring(id):match("%d+"))
	local fallback = "rbxassetid://" .. tostring(n)
	local ok, res = pcall(function()
		local objs = game:GetObjects("rbxassetid://" .. tostring(n))
		local o = objs and objs[1]
		if o and (o:IsA("Decal") or o:IsA("Texture")) then
			return o.Texture
		elseif o and o:IsA("ImageLabel") then
			return o.Image
		end
	end)
	if ok and type(res) == "string" and res ~= "" then
		return res
	end
	return fallback
end
local IMAGE = resolve_image(CFG.image_id)

---------------------------------------------------------------- base64
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64MAP = {}
for i = 1, 64 do
	B64MAP[B64:sub(i, i)] = i - 1
end

local function b64e(s)
	local out = {}
	for i = 1, #s, 3 do
		local a, b, c = s:byte(i, i + 2)
		local n = a * 65536 + (b or 0) * 256 + (c or 0)
		local c1 = math.floor(n / 262144) % 64 + 1
		local c2 = math.floor(n / 4096) % 64 + 1
		local c3 = math.floor(n / 64) % 64 + 1
		local c4 = n % 64 + 1
		out[#out + 1] = B64:sub(c1, c1) .. B64:sub(c2, c2)
			.. (b and B64:sub(c3, c3) or "=") .. (c and B64:sub(c4, c4) or "=")
	end
	return table.concat(out)
end

local function b64d(s)
	local out = {}
	for i = 1, #s, 4 do
		local a, b = B64MAP[s:sub(i, i)], B64MAP[s:sub(i + 1, i + 1)]
		local c, d = B64MAP[s:sub(i + 2, i + 2)], B64MAP[s:sub(i + 3, i + 3)]
		local n = (a or 0) * 262144 + (b or 0) * 4096 + (c or 0) * 64 + (d or 0)
		local bytes = string.char(math.floor(n / 65536) % 256)
		if c then
			bytes = bytes .. string.char(math.floor(n / 256) % 256)
		end
		if d then
			bytes = bytes .. string.char(n % 256)
		end
		out[#out + 1] = bytes
	end
	return table.concat(out)
end

---------------------------------------------------------------- (de)serialize remote args
local function inst_path(v)
	local p = {}
	local c = v
	while c and c ~= game do
		table.insert(p, 1, c.Name)
		c = c.Parent
	end
	if c ~= game then
		return nil
	end
	return p
end

local function ser(v, depth)
	depth = depth or 0
	local t = typeof(v)
	if v == nil then
		return { t = "nil" }
	elseif t == "boolean" then
		return { t = "b", v = v }
	elseif t == "number" then
		if v ~= v or v == math.huge or v == -math.huge then
			return { t = "n", s = tostring(v) }
		end
		return { t = "n", v = v }
	elseif t == "string" then
		if utf8.len(v) then
			return { t = "s", v = v }
		end
		return { t = "bin", b = b64e(v) }
	elseif t == "Vector3" then
		return { t = "v3", v = { v.X, v.Y, v.Z } }
	elseif t == "Vector2" then
		return { t = "v2", v = { v.X, v.Y } }
	elseif t == "CFrame" then
		return { t = "cf", v = { v:GetComponents() } }
	elseif t == "Color3" then
		return { t = "c3", v = { v.R, v.G, v.B } }
	elseif t == "EnumItem" then
		return { t = "enum", e = tostring(v.EnumType), n = v.Name }
	elseif t == "buffer" then
		return { t = "buf", b = b64e(buffer.tostring(v)) }
	elseif t == "Instance" then
		if v == lp then
			return { t = "lp" }
		end
		local p = inst_path(v)
		if not p then
			error("instance ngoai game")
		end
		return { t = "inst", p = p }
	elseif t == "table" then
		if depth > 6 then
			error("table qua sau")
		end
		local n = #v
		local count = 0
		for _ in pairs(v) do
			count = count + 1
		end
		local a, h = {}, {}
		if count == n then
			for i = 1, n do
				a[i] = ser(v[i], depth + 1)
			end
		else
			for k, val in pairs(v) do
				h[#h + 1] = { ser(k, depth + 1), ser(val, depth + 1) }
			end
		end
		return { t = "tbl", a = a, h = h }
	end
	error("kieu chua ho tro: " .. t)
end

local function de(x)
	local t = x.t
	if t == "nil" then
		return nil
	elseif t == "b" or t == "s" then
		return x.v
	elseif t == "n" then
		if x.s then
			if x.s == "inf" then
				return math.huge
			elseif x.s == "-inf" then
				return -math.huge
			end
			return 0 / 0
		end
		return x.v
	elseif t == "bin" then
		return b64d(x.b)
	elseif t == "v3" then
		return Vector3.new(x.v[1], x.v[2], x.v[3])
	elseif t == "v2" then
		return Vector2.new(x.v[1], x.v[2])
	elseif t == "cf" then
		return CFrame.new(table.unpack(x.v))
	elseif t == "c3" then
		return Color3.new(x.v[1], x.v[2], x.v[3])
	elseif t == "enum" then
		return Enum[x.e][x.n]
	elseif t == "buf" then
		return buffer.fromstring(b64d(x.b))
	elseif t == "lp" then
		return lp
	elseif t == "inst" then
		local c = game
		for _, n in ipairs(x.p) do
			c = c and c:FindFirstChild(n)
		end
		if not c then
			error("khong thay instance: " .. table.concat(x.p, "."))
		end
		return c
	elseif t == "tbl" then
		local r = {}
		for i, e in ipairs(x.a or {}) do
			r[i] = de(e)
		end
		for _, kv in ipairs(x.h or {}) do
			r[de(kv[1])] = de(kv[2])
		end
		return r
	end
	error("tag la: " .. tostring(t))
end

local function desc_val(x, depth)
	local t = x.t
	if t == "s" then
		return '"' .. trunc(x.v, 24) .. '"'
	elseif t == "bin" then
		return "<bin>"
	elseif t == "n" then
		return tostring(x.v or x.s)
	elseif t == "b" then
		return tostring(x.v)
	elseif t == "tbl" then
		if depth > 2 then
			return "{…}"
		end
		local parts = {}
		for i, e in ipairs(x.a or {}) do
			if i > 4 then
				parts[#parts + 1] = "…"
				break
			end
			parts[#parts + 1] = desc_val(e, depth + 1)
		end
		if x.h and #x.h > 0 then
			parts[#parts + 1] = "[+" .. tostring(#x.h) .. " khoá]"
		end
		return "{" .. table.concat(parts, ", ") .. "}"
	end
	return "<" .. tostring(t) .. ">"
end

local function desc_call(c)
	local parts = {}
	for i, x in ipairs(c.args) do
		parts[i] = desc_val(x, 0)
	end
	return trunc(c.remote[#c.remote] .. " " .. c.kind .. "(" .. table.concat(parts, ", ") .. ")", 140)
end

local function read_wave()
	local pg = PG()
	local root = pg and getp(pg, CFG.wave_root)
	if not root then
		return nil
	end
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("TextLabel") and d.Visible then
			local w = string.lower(d.Text):match("wave%D*(%d+)")
			if w then
				return tonumber(w)
			end
		end
	end
	return nil
end

---------------------------------------------------------------- files
local function ensure_folder()
	pcall(function()
		if makefolder and isfolder and not isfolder(CFG.folder) then
			makefolder(CFG.folder)
		end
	end)
end

local function sanitize(n)
	n = tostring(n or ""):gsub("[^%w_%-%.]", "_")
	if n == "" then
		n = "macro"
	end
	return n
end

local function save_template()
	if not (writefile and S.template) then
		return
	end
	ensure_folder()
	pcall(function()
		writefile(TEMPLATE_PATH, HttpService:JSONEncode({ format = "eveda-ttd-summon", version = 1, call = S.template }))
	end)
end

local function load_template()
	if not (isfile and readfile and isfile(TEMPLATE_PATH)) then
		return
	end
	local ok, d = pcall(function()
		return HttpService:JSONDecode(readfile(TEMPLATE_PATH))
	end)
	if ok and type(d) == "table" and d.format == "eveda-ttd-summon" and type(d.call) == "table" then
		S.template = d.call
	end
end

local function save_macro()
	if #macro.actions == 0 then
		say("Macro trống, không lưu.")
		return false
	end
	local data = {
		format = "eveda-ttd-macro",
		version = 1,
		name = S.name,
		placeId = game.PlaceId,
		created = os.date("%Y-%m-%d %H:%M:%S"),
		actions = macro.actions,
	}
	local ok, json = pcall(function()
		return HttpService:JSONEncode(data)
	end)
	if not ok then
		say("JSON lỗi: " .. tostring(json))
		return false
	end
	if writefile then
		ensure_folder()
		local path = CFG.folder .. "/" .. sanitize(S.name) .. ".json"
		local w, err = pcall(writefile, path, json)
		if w then
			say("Đã lưu " .. path .. " (" .. tostring(#macro.actions) .. " action)")
			return true
		end
		say("writefile lỗi: " .. tostring(err))
	end
	if setclipboard then
		setclipboard(json)
		say("Không ghi được file, đã copy JSON vào clipboard.")
		return true
	end
	say("Executor không có writefile/setclipboard.")
	return false
end

local function load_macro_path(path)
	local ok, txt = pcall(readfile, path)
	if not ok then
		say("Không đọc được file.")
		return
	end
	local okj, data = pcall(function()
		return HttpService:JSONDecode(txt)
	end)
	if not okj or type(data) ~= "table" or data.format ~= "eveda-ttd-macro" or type(data.actions) ~= "table" then
		say("File không đúng định dạng macro.")
		return
	end
	macro.actions = data.actions
	S.name = data.name or S.name
	local warn_place = (data.placeId and data.placeId ~= game.PlaceId) and (" | khác PlaceId " .. tostring(data.placeId)) or ""
	say("Đã nạp " .. tostring(#macro.actions) .. " action" .. warn_place)
end

---------------------------------------------------------------- remote hook (record + learn summon)
local function is_ping(args)
	-- dang ping thay trong log lobby: {{ "⁂", <chuoi nhi phan ~16 byte> }}
	local outer = args[1]
	if type(outer) ~= "table" then
		return false
	end
	local inner = outer[1]
	if type(inner) ~= "table" or #inner ~= 2 or inner[1] ~= "⁂" then
		return false
	end
	local s = inner[2]
	return type(s) == "string" and #s <= 20 and s:find("[%z\1-\8\14-\31\127-\255]") ~= nil
end

local function on_remote_call(self, method, ...)
	if not S.alive then
		return
	end
	local want_rec = rec.on and rec.t0 ~= nil
	if not (want_rec or S.learn) then
		return
	end
	local cls = self.ClassName
	if cls ~= "RemoteEvent" and cls ~= "RemoteFunction" then
		return
	end
	local args = table.pack(...)
	if (S.learn or S.filter_ping) and is_ping(args) then
		return
	end
	local path = inst_path(self)
	if not path then
		return
	end
	local sargs = {}
	local ok = pcall(function()
		for i = 1, args.n do
			sargs[i] = ser(args[i])
		end
	end)
	if not ok then
		if want_rec then
			rec.dropped = rec.dropped + 1
		end
		if S.learn then
			say("Gói tin có kiểu dữ liệu chưa hỗ trợ, thử bấm lại.")
		end
		return
	end
	if S.learn then
		S.learn = false
		S.template = { kind = method, remote = path, args = sargs }
		save_template()
		say("Đã học Summon: " .. desc_call(S.template))
	end
	if want_rec and #macro.actions < CFG.max_actions then
		local t = math.floor((os.clock() - rec.t0) * 100 + 0.5) / 100
		macro.actions[#macro.actions + 1] = {
			t = t,
			kind = method,
			remote = path,
			args = sargs,
			wave = read_wave(),
		}
	end
end

local hook_ok = false
if hookmetamethod and getnamecallmethod and checkcaller then
	hook_ok = true
	env.__EVEDA_TTD_REC = on_remote_call
	if not env.__EVEDA_TTD_HOOKED then
		env.__EVEDA_TTD_HOOKED = true
		local nc = newcclosure or function(f)
			return f
		end
		local old
		old = hookmetamethod(game, "__namecall", nc(function(self, ...)
			local m = getnamecallmethod()
			if (m == "FireServer" or m == "InvokeServer") and not checkcaller() then
				local h = env.__EVEDA_TTD_REC
				if h then
					pcall(h, self, m, ...)
					if setnamecallmethod then
						setnamecallmethod(m)
					end
				end
			end
			return old(self, ...)
		end))
	end
end

---------------------------------------------------------------- play recorded calls
local function play_action(a)
	local c = game
	for _, n in ipairs(a.remote) do
		c = c and c:FindFirstChild(n)
	end
	if not c then
		error("khong thay remote")
	end
	local args = {}
	for i, x in ipairs(a.args) do
		args[i] = de(x)
	end
	local n = #a.args
	if a.kind == "InvokeServer" then
		task.spawn(function()
			pcall(function()
				c:InvokeServer(table.unpack(args, 1, n))
			end)
		end)
	else
		c:FireServer(table.unpack(args, 1, n))
	end
end

local function stop_replay()
	S.replay_token = S.replay_token + 1
	S.replaying = false
end

local function start_replay_now()
	if #macro.actions == 0 then
		say("Chưa có macro để chạy.")
		return
	end
	stop_replay()
	S.replaying = true
	S.replay_i, S.replay_fail = 0, 0
	local token = S.replay_token
	local t0 = os.clock()
	task.spawn(function()
		for i, a in ipairs(macro.actions) do
			while S.alive and S.replay_token == token and os.clock() - t0 < a.t do
				task.wait(0.03)
			end
			if not S.alive or S.replay_token ~= token then
				return
			end
			local ok = pcall(play_action, a)
			if not ok then
				S.replay_fail = S.replay_fail + 1
			end
			S.replay_i = i
		end
		if S.replay_token == token then
			S.replaying = false
			say("Macro chạy xong (" .. tostring(S.replay_fail) .. " lỗi).")
		end
	end)
end

---------------------------------------------------------------- finding + clicking buttons
local bcache = { skip = nil, again = nil, skip_t = 0, again_t = 0 }

local function find_btn(kind)
	local pg = PG()
	if not pg then
		return nil
	end
	local cached = bcache[kind]
	if cached and cached.Parent and cached:IsDescendantOf(pg) then
		return cached
	end
	local b = getp(pg, kind == "skip" and CFG.skip_path or CFG.again_path)
	if b and b:IsA("GuiButton") then
		bcache[kind] = b
		return b
	end
	local now = os.clock()
	if now - bcache[kind .. "_t"] < 2 then
		return nil
	end
	bcache[kind .. "_t"] = now
	local want = (kind == "skip") and "skip" or "play again"
	for _, d in ipairs(pg:GetDescendants()) do
		if d:IsA("TextButton") and string.lower(d.Text):find(want, 1, true) then
			bcache[kind] = d
			return d
		end
	end
	return nil
end

local function fire_conns(btn, names)
	if not getconnections then
		return false, "thiếu getconnections"
	end
	local n = 0
	for _, nm in ipairs(names) do
		local okc, list = pcall(getconnections, btn[nm])
		if okc and list then
			for _, c in ipairs(list) do
				n = n + 1
				pcall(function()
					if c.Fire then
						c:Fire()
					elseif c.Function then
						c.Function()
					end
				end)
			end
		end
	end
	return n > 0, tostring(n) .. " conn"
end

local function vim_xy(btn, use_inset)
	local ap, as = btn.AbsolutePosition, btn.AbsoluteSize
	local x, y = ap.X + as.X / 2, ap.Y + as.Y / 2
	if use_inset then
		local inset = GuiService:GetGuiInset()
		x, y = x + inset.X, y + inset.Y
	end
	return x, y
end

-- chay trong thread rieng (co task.wait)
local function attempt(btn, m)
	if m == 1 then
		return fire_conns(btn, { "Activated" })
	elseif m == 2 then
		return fire_conns(btn, { "MouseButton1Click" })
	elseif m == 3 then
		return fire_conns(btn, { "MouseButton1Down", "MouseButton1Up" })
	elseif m == 4 then
		if not firesignal then
			return false, "thiếu firesignal"
		end
		local a = pcall(firesignal, btn.MouseButton1Click)
		local b = pcall(firesignal, btn.Activated)
		return a or b, "firesignal"
	elseif m == 5 or m == 6 then
		if not VIM then
			return false, "thiếu VirtualInputManager"
		end
		local x, y = vim_xy(btn, m == 5)
		local ok = pcall(function()
			VIM:SendMouseButtonEvent(x, y, 0, true, game, 1)
			task.wait(0.05)
			VIM:SendMouseButtonEvent(x, y, 0, false, game, 1)
		end)
		return ok, string.format("%d,%d", x, y)
	elseif m == 7 then
		if not VIM then
			return false, "thiếu VirtualInputManager"
		end
		local x, y = vim_xy(btn, true)
		local ok = pcall(function()
			VIM:SendTouchEvent(1, 0, x, y)
			task.wait(0.05)
			VIM:SendTouchEvent(1, 2, x, y)
		end)
		return ok, string.format("%d,%d", x, y)
	elseif m == 8 then
		if not VIM then
			return false, "thiếu VirtualInputManager"
		end
		local ok = pcall(function()
			GuiService.SelectedObject = btn
			task.wait(0.05)
			VIM:SendKeyEvent(true, Enum.KeyCode.Return, false, game)
			task.wait(0.05)
			VIM:SendKeyEvent(false, Enum.KeyCode.Return, false, game)
			task.wait(0.05)
			GuiService.SelectedObject = nil
		end)
		return ok, "Enter"
	end
	return false, "?"
end

local function pick_method(kind)
	if S.click_mode > 0 then
		return S.click_mode
	end
	local good = S[kind .. "_good"]
	if good then
		return good
	end
	S[kind .. "_rot"] = S[kind .. "_rot"] % #METHODS + 1
	return S[kind .. "_rot"]
end

local function skip_attempt(btn)
	if S.skip_busy then
		return
	end
	S.skip_busy = true
	task.spawn(function()
		local m = pick_method("skip")
		local wave0 = read_wave()
		local ok, info = attempt(btn, m)
		S.skip_info = METHODS[m] .. ": " .. (ok and "đã bấm" or "không bấm được") .. " (" .. tostring(info) .. ")"
		S.skip_n = S.skip_n + 1
		task.wait(0.7)
		local w1 = read_wave()
		if ok and S.click_mode == 0 and ((not is_visible(btn)) or (w1 and wave0 and w1 > wave0)) then
			S.skip_good = m
		end
		S.skip_busy = false
	end)
end

local function again_attempt(btn)
	if S.again_busy then
		return
	end
	S.again_busy = true
	task.spawn(function()
		local m = pick_method("again")
		local ok, info = attempt(btn, m)
		S.again_info = METHODS[m] .. ": " .. (ok and "đã bấm" or "không bấm được") .. " (" .. tostring(info) .. ")"
		S.again_n = S.again_n + 1
		task.wait(1.2)
		if ok and S.click_mode == 0 and not is_visible(btn) then
			S.again_good = m
		end
		S.again_busy = false
	end)
end

---------------------------------------------------------------- match flow
local function finish_record(reason)
	rec.on = false
	rec.t0 = nil
	if #macro.actions > 0 then
		local saved = save_macro()
		say(reason .. ": " .. tostring(#macro.actions) .. " action" .. (saved and ", đã lưu JSON." or "."))
	else
		say(reason .. ": không ghi được action nào.")
	end
end

local function on_match_start()
	S.in_round = true
	S.match_t0 = os.clock()
	if rec.on and not rec.t0 then
		rec.t0 = S.match_t0
		say("Vào trận, đang ghi macro...")
	end
	if S.play and #macro.actions > 0 then
		start_replay_now()
	end
end

local function on_match_end()
	S.in_round = false
	stop_replay()
	S.rounds_done = S.rounds_done + 1
	if rec.on then
		finish_record("Hết trận, tự tắt ghi")
	end
	if S.autoagain and S.rounds_target > 0 and S.rounds_done >= S.rounds_target then
		S.autoagain = false
		say("Đã chơi đủ " .. tostring(S.rounds_target) .. " trận, tắt auto chơi lại.")
	end
end

local function flow_step()
	local pg = PG()
	if not pg then
		return
	end
	local now = os.clock()
	local vv = is_visible(getp(pg, CFG.vote_path))
	local fin = is_visible(getp(pg, CFG.finish_path))
	local sv = is_visible(getp(pg, CFG.skipframe_path))

	if S.first then
		S.first = false
		if sv and not fin then
			S.in_round = true
			S.match_t0 = now
		end
	else
		if S.vote_was and not vv and not S.in_round and not fin then
			on_match_start()
		end
		if sv and not S.sv_was and not S.in_round and not vv and not fin then
			on_match_start()
		end
		if fin and not S.fin_was then
			on_match_end()
		end
	end
	S.vote_was, S.fin_was, S.sv_was = vv, fin, sv

	if S.autoskip and sv and not fin and now >= S.skip_next then
		local b = find_btn("skip")
		if b and is_visible(b) then
			S.skip_next = now + 0.8
			skip_attempt(b)
		end
	end
	if S.autoagain and fin and now >= S.again_next then
		local b = find_btn("again")
		if b and is_visible(b) then
			S.again_next = now + 1.6
			again_attempt(b)
		end
	end
	S.wave = read_wave()
end

---------------------------------------------------------------- Khanh Script UI
local Workspace = game:GetService("Workspace")

local guiparent
do
	local ok, g = pcall(function()
		return (gethui and gethui()) or game:GetService("CoreGui")
	end)
	guiparent = ok and g or lp:WaitForChild("PlayerGui")
end

local ACCENT = Color3.fromRGB(125, 152, 238)
local BG = Color3.fromRGB(38, 46, 66)
local PANEL = Color3.fromRGB(24, 30, 46)
local TXT = Color3.fromRGB(228, 232, 245)
local MUTED = Color3.fromRGB(135, 146, 172)

S.autojoin = false
local joinList = {}
local joinSel = nil

local gui = new("ScreenGui", {
	Name = HttpService:GenerateGUID(false),
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999,
}, guiparent)

local cam = Workspace.CurrentCamera
local vp = cam and cam.ViewportSize or Vector2.new(800, 380)
local W0 = math.min(400, vp.X - 30)
local H0 = math.min(240, vp.Y - 50)

local win = new("Frame", {
	Size = UDim2.fromOffset(W0, H0),
	Position = UDim2.new(0.5, -W0 / 2, 0.5, -H0 / 2),
	BackgroundColor3 = BG,
	BackgroundTransparency = S.dim,
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, gui)
new("UICorner", { CornerRadius = UDim.new(0, 10) }, win)
new("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.85, Thickness = 1 }, win)

-- top bar
local top = new("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1 }, win)
new("TextLabel", {
	Position = UDim2.fromOffset(8, 0),
	Size = UDim2.fromOffset(16, 28),
	BackgroundTransparency = 1,
	Text = "✦",
	TextColor3 = ACCENT,
	Font = Enum.Font.GothamBold,
	TextSize = 13,
}, top)
new("TextLabel", {
	Position = UDim2.fromOffset(26, 0),
	Size = UDim2.fromOffset(96, 28),
	BackgroundTransparency = 1,
	Text = "Khánh Script",
	TextColor3 = TXT,
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
}, top)
local backb = new("TextButton", {
	Position = UDim2.fromOffset(122, 4),
	Size = UDim2.fromOffset(20, 20),
	BackgroundTransparency = 1,
	Text = "<",
	TextColor3 = MUTED,
	Font = Enum.Font.GothamBold,
	TextSize = 13,
}, top)
local searchBox = new("TextBox", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -34, 0, 5),
	Size = UDim2.fromOffset(110, 18),
	BackgroundColor3 = PANEL,
	BackgroundTransparency = 0.2,
	Text = "",
	PlaceholderText = "Search",
	PlaceholderColor3 = MUTED,
	TextColor3 = TXT,
	Font = Enum.Font.Gotham,
	TextSize = 11,
	ClearTextOnFocus = false,
}, top)
new("UICorner", { CornerRadius = UDim.new(0, 4) }, searchBox)
local minb = new("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -8, 0, 4),
	Size = UDim2.fromOffset(20, 20),
	BackgroundTransparency = 1,
	Text = "–",
	TextColor3 = TXT,
	Font = Enum.Font.GothamBold,
	TextSize = 14,
}, top)

-- sidebar + content
local sidebar = new("Frame", {
	Position = UDim2.fromOffset(0, 28),
	Size = UDim2.new(0, 104, 1, -28),
	BackgroundColor3 = PANEL,
	BackgroundTransparency = 0.35,
	BorderSizePixel = 0,
}, win)
new("TextLabel", {
	Position = UDim2.fromOffset(8, 4),
	Size = UDim2.new(1, -12, 0, 28),
	BackgroundTransparency = 1,
	Text = "TOILET TOWER\nDEFENSE",
	TextColor3 = TXT,
	Font = Enum.Font.GothamBold,
	TextSize = 9,
	TextXAlignment = Enum.TextXAlignment.Left,
}, sidebar)
local tablist = new("Frame", {
	Position = UDim2.fromOffset(6, 36),
	Size = UDim2.new(1, -12, 1, -40),
	BackgroundTransparency = 1,
}, sidebar)
new("UIListLayout", { Padding = UDim.new(0, 2) }, tablist)

local content = new("Frame", {
	Position = UDim2.fromOffset(110, 32),
	Size = UDim2.new(1, -116, 1, -38),
	BackgroundTransparency = 1,
}, win)

local sidebar_on = true
local function layout()
	sidebar.Visible = sidebar_on
	content.Position = UDim2.fromOffset(sidebar_on and 110 or 8, 32)
	content.Size = UDim2.new(1, sidebar_on and -116 or -16, 1, -38)
end
track(backb.Activated:Connect(function()
	sidebar_on = not sidebar_on
	backb.Text = sidebar_on and "<" or ">"
	layout()
end))

-- pages
local pages, tabbtns, tab_hooks, regs = {}, {}, {}, {}
local cur_tab = nil

local function reg(frame, text, page)
	regs[#regs + 1] = { f = frame, t = string.lower(text), p = page }
end

local function apply_search()
	local q = string.lower(searchBox.Text or "")
	for _, r in ipairs(regs) do
		if r.p == cur_tab then
			r.f.Visible = (q == "") or (r.t:find(q, 1, true) ~= nil)
		end
	end
end

local function select_tab(name)
	cur_tab = name
	for n, p in pairs(pages) do
		p.Visible = (n == name)
		local b = tabbtns[n]
		b.BackgroundTransparency = (n == name) and 0.25 or 1
		b.TextColor3 = (n == name) and Color3.new(1, 1, 1) or MUTED
	end
	searchBox.Text = ""
	for _, r in ipairs(regs) do
		r.f.Visible = true
	end
	if tab_hooks[name] then
		tab_hooks[name]()
	end
end

local function add_page(name, label_text)
	local b = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundColor3 = ACCENT,
		BackgroundTransparency = 1,
		Text = "  " .. label_text,
		TextColor3 = MUTED,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutoButtonColor = false,
	}, tablist)
	new("UICorner", { CornerRadius = UDim.new(0, 4) }, b)
	local p = new("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false,
	}, content)
	new("UIListLayout", { Padding = UDim.new(0, 5) }, p)
	new("UIPadding", { PaddingRight = UDim.new(0, 6) }, p)
	new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Text = label_text,
		TextColor3 = TXT,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, p)
	pages[name], tabbtns[name] = p, b
	track(b.Activated:Connect(function()
		select_tab(name)
	end))
	return p
end

track(searchBox:GetPropertyChangedSignal("Text"):Connect(apply_search))

-- widgets
local function section(page, text)
	local row = new("Frame", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, ClipsDescendants = true }, page)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 6),
	}, row)
	new("TextLabel", {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 16),
		BackgroundTransparency = 1,
		Text = "– " .. text,
		TextColor3 = ACCENT,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
	}, row)
	new("Frame", {
		Size = UDim2.fromOffset(800, 1),
		BackgroundColor3 = MUTED,
		BackgroundTransparency = 0.6,
		BorderSizePixel = 0,
	}, row)
end

local function label(page, text)
	local l = new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = MUTED,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, page)
	reg(l, text, page)
	return l
end

local function button(page, text, cb)
	local b = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundColor3 = ACCENT,
		Text = text,
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBold,
		TextSize = 11,
	}, page)
	new("UICorner", { CornerRadius = UDim.new(0, 4) }, b)
	track(b.Activated:Connect(function()
		cb(b)
	end))
	reg(b, text, page)
	return b
end

local function toggle(page, text, key, cb)
	local row = new("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1 }, page)
	new("TextLabel", {
		Size = UDim2.new(1, -44, 1, 0),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = TXT,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, row)
	local sw = new("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -2, 0.5, 0),
		Size = UDim2.fromOffset(32, 16),
		BackgroundColor3 = Color3.fromRGB(70, 78, 100),
		BorderSizePixel = 0,
	}, row)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, sw)
	local knob = new("Frame", {
		Size = UDim2.fromOffset(12, 12),
		Position = UDim2.fromOffset(2, 2),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
	}, sw)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)
	local hit = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "" }, row)
	local function paint()
		sw.BackgroundColor3 = S[key] and ACCENT or Color3.fromRGB(70, 78, 100)
		knob.Position = UDim2.fromOffset(S[key] and 18 or 2, 2)
	end
	paint()
	painters[key] = paint
	track(hit.Activated:Connect(function()
		S[key] = not S[key]
		paint()
		if cb then
			cb(S[key])
		end
	end))
	reg(row, text, page)
end

local function slider(page, text, key, lo, hi, int, cb)
	local row = new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1 }, page)
	local lab = new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		TextColor3 = TXT,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
	}, row)
	local bar = new("Frame", {
		Position = UDim2.fromOffset(0, 22),
		Size = UDim2.new(1, 0, 0, 6),
		BackgroundColor3 = Color3.fromRGB(60, 68, 92),
		BorderSizePixel = 0,
	}, row)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, bar)
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = ACCENT, BorderSizePixel = 0 }, bar)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)
	local hit = new("TextButton", {
		Position = UDim2.fromOffset(0, -8),
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		Text = "",
	}, bar)
	local function paint()
		fill.Size = UDim2.fromScale(math.clamp((S[key] - lo) / (hi - lo), 0, 1), 1)
		lab.Text = text .. ": " .. tostring(math.floor(S[key] * 100 + 0.5) / 100)
	end
	paint()
	local dragging = false
	local function upd(x)
		local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		local v = lo + (hi - lo) * a
		if int then
			v = math.floor(v + 0.5)
		else
			v = math.floor(v * 100 + 0.5) / 100
		end
		S[key] = v
		paint()
		if cb then
			cb(v)
		end
	end
	track(hit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			upd(i.Position.X)
		end
	end))
	track(UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			upd(i.Position.X)
		end
	end))
	track(UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
	reg(row, text, page)
end

local function dropdown(page, text, on_select)
	local box = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, page)
	new("UIListLayout", { Padding = UDim.new(0, 3) }, box)
	new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = TXT,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, box)
	local btn = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundColor3 = PANEL,
		BackgroundTransparency = 0.1,
		Text = "  Select...",
		TextColor3 = MUTED,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutoButtonColor = false,
	}, box)
	new("UICorner", { CornerRadius = UDim.new(0, 4) }, btn)
	new("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.fromOffset(10, 10),
		BackgroundTransparency = 1,
		Text = "▾",
		TextColor3 = MUTED,
		TextSize = 10,
	}, btn)
	local list = new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundColor3 = PANEL,
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		Visible = false,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, box)
	new("UICorner", { CornerRadius = UDim.new(0, 4) }, list)
	new("UIListLayout", {}, list)
	local obj = { frame = box }
	function obj.set_options(opts)
		for _, c in ipairs(list:GetChildren()) do
			if c:IsA("TextButton") then
				c:Destroy()
			end
		end
		for i, o in ipairs(opts) do
			local b = new("TextButton", {
				Size = UDim2.new(1, 0, 0, 22),
				BackgroundTransparency = 1,
				Text = "  " .. o,
				TextColor3 = TXT,
				Font = Enum.Font.Gotham,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
			}, list)
			b.Activated:Connect(function()
				btn.Text = "  " .. o
				btn.TextColor3 = TXT
				list.Visible = false
				on_select(i, o)
			end)
		end
		list.Size = UDim2.new(1, 0, 0, math.min(100, math.max(22, #opts * 22)))
		if #opts == 0 then
			btn.Text = "  Select..."
			btn.TextColor3 = MUTED
		end
	end
	track(btn.Activated:Connect(function()
		list.Visible = not list.Visible
	end))
	reg(box, text, page)
	return obj
end

local function textbox(page, default, placeholder, on_change)
	local tb = new("TextBox", {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundColor3 = PANEL,
		BackgroundTransparency = 0.1,
		Text = default,
		PlaceholderText = placeholder,
		PlaceholderColor3 = MUTED,
		TextColor3 = TXT,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		ClearTextOnFocus = false,
	}, page)
	new("UICorner", { CornerRadius = UDim.new(0, 4) }, tb)
	track(tb.FocusLost:Connect(function()
		on_change(tb.Text)
	end))
	reg(tb, placeholder, page)
	return tb
end

-- window drag / resize / minimize
local function drag(handle, target_gui, on_click)
	local dragging, start, orig, moved = false, nil, nil, false
	track(handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, start, orig, moved = true, i.Position, target_gui.Position, false
		end
	end))
	track(UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - start
			if d.Magnitude > 6 then
				moved = true
			end
			target_gui.Position = UDim2.new(orig.X.Scale, orig.X.Offset + d.X, orig.Y.Scale, orig.Y.Offset + d.Y)
		end
	end))
	track(UIS.InputEnded:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			if not moved and on_click then
				on_click()
			end
		end
	end))
end

local titleDrag = new("Frame", { Size = UDim2.new(1, -250, 1, 0), Position = UDim2.fromOffset(26, 0), BackgroundTransparency = 1 }, top)
drag(titleDrag, win)

local grip = new("TextLabel", {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.fromScale(1, 1),
	Size = UDim2.fromOffset(20, 20),
	BackgroundTransparency = 1,
	Text = "◢",
	TextColor3 = Color3.new(1, 1, 1),
	TextSize = 14,
	ZIndex = 10,
	Active = true,
}, win)
do
	local resizing, start, orig = false, nil, nil
	track(grip.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			resizing, start, orig = true, i.Position, win.AbsoluteSize
		end
	end))
	track(UIS.InputChanged:Connect(function(i)
		if resizing and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - start
			local w = math.clamp(orig.X + d.X, 300, math.max(300, vp.X - 20))
			local h = math.clamp(orig.Y + d.Y, 190, math.max(190, vp.Y - 20))
			win.Size = UDim2.fromOffset(w, h)
		end
	end))
	track(UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			resizing = false
		end
	end))
end

local fb = new("ImageButton", {
	Size = UDim2.fromOffset(46, 46),
	Position = UDim2.new(0, 14, 0.5, -23),
	Image = IMAGE,
	BackgroundColor3 = PANEL,
	ScaleType = Enum.ScaleType.Crop,
	Visible = false,
}, gui)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, fb)
new("UIStroke", { Color = ACCENT, Thickness = 2 }, fb)
track(minb.Activated:Connect(function()
	win.Visible = false
	fb.Visible = true
end))
drag(fb, fb, function()
	win.Visible = true
	fb.Visible = false
end)

---------------------------------------------------------------- auto join (heuristic)
local JOIN_KW = { "join", "queue", "lobby", "elevator", "portal", "play", "start", "enter", "room", "pad", "seat", "slot" }

local function owner_pos(o)
	if not o then
		return nil
	end
	if o:IsA("BasePart") then
		return o.Position
	elseif o:IsA("Model") then
		local ok, cf = pcall(function()
			return o:GetPivot()
		end)
		return ok and cf.Position or nil
	elseif o:IsA("Attachment") then
		return o.WorldPosition
	end
	return nil
end

local joinDrop
local scanning_join = false
local function scan_join()
	if scanning_join then
		return
	end
	scanning_join = true
	task.spawn(function()
		local found = {}
		local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		local n = 0
		for _, d in ipairs(Workspace:GetDescendants()) do
			n = n + 1
			if n % 2000 == 0 then
				task.wait()
			end
			local kind, owner
			if d:IsA("ProximityPrompt") then
				kind = "prompt"
				owner = d.Parent
				if owner and owner:IsA("Attachment") then
					owner = owner.Parent
				end
			elseif d:IsA("Seat") or d:IsA("VehicleSeat") then
				kind = "seat"
				owner = d
			end
			if owner then
				local txt = string.lower(owner.Name .. " " .. (owner.Parent and owner.Parent.Name or ""))
				if kind == "prompt" then
					txt = txt .. " " .. string.lower(d.ObjectText .. " " .. d.ActionText)
				end
				for _, kw in ipairs(JOIN_KW) do
					if txt:find(kw, 1, true) then
						local pos = owner_pos(owner)
						if pos then
							found[#found + 1] = {
								kind = kind,
								inst = d,
								owner = owner,
								dist = hrp and (pos - hrp.Position).Magnitude or 0,
								label = (owner.Parent and owner.Parent.Name .. "/" or "") .. owner.Name .. " [" .. kind .. "]",
							}
						end
						break
					end
				end
			end
			if #found >= 60 then
				break
			end
		end
		table.sort(found, function(a, b)
			return a.dist < b.dist
		end)
		joinList, joinSel = found, nil
		local opts = {}
		for i, t in ipairs(found) do
			opts[i] = trunc(t.label, 34) .. " (" .. tostring(math.floor(t.dist)) .. ")"
		end
		if joinDrop then
			joinDrop.set_options(opts)
		end
		say("Tìm thấy " .. tostring(#found) .. " mục có thể là chỗ vào.")
		scanning_join = false
	end)
end

local function join_once(t)
	if not t.inst.Parent then
		say("Mục đã biến mất, bấm Làm mới danh sách.")
		return
	end
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local pos = owner_pos(t.owner)
	if not (hrp and hum and pos) then
		return
	end
	if t.kind == "prompt" then
		local reach = (t.inst.MaxActivationDistance or 10) * 0.7
		if (hrp.Position - pos).Magnitude > reach then
			hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
			task.wait(0.3)
		end
		if fireproximityprompt then
			pcall(fireproximityprompt, t.inst)
		else
			say("Executor thiếu fireproximityprompt.")
		end
	elseif hum.SeatPart ~= t.owner then
		hrp.CFrame = t.owner.CFrame + Vector3.new(0, 2.5, 0)
	end
end

task.spawn(function()
	while S.alive do
		if S.autojoin and not S.in_round and joinSel and joinList[joinSel] then
			pcall(join_once, joinList[joinSel])
		end
		task.wait(2.5)
	end
end)

---------------------------------------------------------------- pages
local pAuto = add_page("Auto", "Auto")
local pMacro = add_page("Macro", "Macro")
local pSum = add_page("Summon", "Summon")
local pSet = add_page("UI", "UI Setting")

-- Auto
section(pAuto, "Lobby")
joinDrop = dropdown(pAuto, "Chọn chỗ", function(i)
	joinSel = i
end)
button(pAuto, "Làm mới danh sách", function()
	scan_join()
end)
toggle(pAuto, "Auto join", "autojoin", function(on)
	if on and not joinSel then
		S.autojoin = false
		painters.autojoin()
		say("Hãy chọn chỗ trước (bấm Làm mới danh sách).")
	end
end)
section(pAuto, "Game")
toggle(pAuto, "Auto skip wave", "autoskip")
toggle(pAuto, "Auto chơi lại (Play Again)", "autoagain")
slider(pAuto, "Số trận (0 = vô hạn)", "rounds_target", 0, 99, true)
section(pAuto, "Chẩn đoán bấm nút")
local modeBtn = button(pAuto, "Phương thức bấm: Auto", function()
	S.click_mode = (S.click_mode + 1) % (#METHODS + 1)
	S.skip_good, S.again_good = nil, nil
end)
button(pAuto, "Test bấm Skip", function()
	local b = find_btn("skip")
	if b then
		skip_attempt(b)
	else
		S.skip_info = "không thấy nút Skip"
	end
end)
button(pAuto, "Test bấm Play Again", function()
	local b = find_btn("again")
	if b then
		again_attempt(b)
	else
		S.again_info = "không thấy nút Play Again"
	end
end)
local diag = label(pAuto, "")
local statusLabel = label(pAuto, "")

-- Macro
section(pMacro, "Macro")
local nameBox = textbox(pMacro, S.name, "Đặt tên macro", function(t)
	S.name = t
end)
local recBtn = button(pMacro, "● Record", function()
	S.name = nameBox.Text
	if rec.on then
		finish_record("Dừng ghi")
		return
	end
	if not hook_ok then
		say("Executor thiếu hookmetamethod/getnamecallmethod/checkcaller, không ghi được.")
		return
	end
	macro.actions = {}
	rec.dropped = 0
	rec.on = true
	if S.in_round and S.match_t0 then
		rec.t0 = S.match_t0
		say("Đang ghi (tính giờ từ đầu trận).")
	else
		rec.t0 = nil
		say("Đang chờ vào trận rồi ghi. Hết trận tự tắt và lưu JSON.")
	end
end)
toggle(pMacro, "Play macro (mỗi trận)", "play", function(on)
	if on and #macro.actions == 0 then
		S.play = false
		painters.play()
		say("Chưa có macro. Hãy Record hoặc nạp file bên dưới.")
		return
	end
	if on then
		say(S.in_round and "Macro sẽ chạy từ trận sau." or "Macro sẽ chạy khi vào trận.")
	else
		stop_replay()
	end
end)
local macroLabel = label(pMacro, "")
section(pMacro, "File đã lưu")
local flist = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, pMacro)
new("UIListLayout", { Padding = UDim.new(0, 3) }, flist)
local function refresh_files()
	for _, c in ipairs(flist:GetChildren()) do
		if c:IsA("TextButton") then
			c:Destroy()
		end
	end
	if not (listfiles and isfolder and isfolder(CFG.folder)) then
		return
	end
	local ok, files = pcall(listfiles, CFG.folder)
	if not ok then
		return
	end
	for _, path in ipairs(files) do
		local p = tostring(path)
		local nm = p:match("([^/\\]+)$") or p
		if p:lower():match("%.json$") and nm ~= "summon_template.json" then
			local b = new("TextButton", {
				Size = UDim2.new(1, 0, 0, 22),
				BackgroundColor3 = PANEL,
				BackgroundTransparency = 0.2,
				Text = "  Nạp: " .. nm,
				TextColor3 = TXT,
				Font = Enum.Font.Gotham,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
			}, flist)
			new("UICorner", { CornerRadius = UDim.new(0, 4) }, b)
			b.Activated:Connect(function()
				load_macro_path(p)
				nameBox.Text = S.name
			end)
		end
	end
end
tab_hooks["Macro"] = refresh_files

-- Summon
section(pSum, "Summon")
label(pSum, "Bấm “Học nút Summon”, rồi tự bấm Summon 1 lần trong game. Script ghi lại lệnh đó để lặp lại.")
local tmplLabel = label(pSum, "")
button(pSum, "Học nút Summon", function()
	if not hook_ok then
		say("Executor thiếu hookmetamethod, không học được.")
		return
	end
	S.learn = true
	say("Đang chờ: hãy bấm Summon 1 lần trong game...")
end)
button(pSum, "Summon 1 lần (thử)", function()
	if not S.template then
		say("Chưa học nút Summon.")
		return
	end
	local ok = pcall(play_action, S.template)
	say(ok and "Đã gửi 1 lệnh Summon." or "Gửi lệnh lỗi (remote/instance không còn).")
end)
toggle(pSum, "Auto Summon", "autosummon", function(on)
	if on then
		if not S.template then
			S.autosummon = false
			painters.autosummon()
			say("Chưa học nút Summon.")
			return
		end
		S.summon_count = 0
	end
end)
slider(pSum, "Delay (giây)", "summon_delay", 0.2, 5, false)
slider(pSum, "Số lần (0 = vô hạn)", "summon_target", 0, 200, true)
local sumStatus = label(pSum, "")

-- UI Setting
section(pSet, "Giao diện")
slider(pSet, "Độ trong suốt nền", "dim", 0, 0.8, false, function(v)
	win.BackgroundTransparency = v
end)
toggle(pSet, "Lọc ping DataRemote khi ghi (đoán)", "filter_ping")
section(pSet, "Executor")
label(pSet, "Hook ghi macro: " .. (hook_ok and "có" or "KHÔNG")
	.. "\nwritefile: " .. ((writefile and "có") or "không")
	.. " | getconnections: " .. ((getconnections and "có") or "không")
	.. "\nfiresignal: " .. ((firesignal and "có") or "không")
	.. " | VirtualInputManager: " .. ((VIM and "có") or "không"))
button(pSet, "Gỡ script", function()
	if env.__EVEDA_KS and env.__EVEDA_KS.unload then
		env.__EVEDA_KS.unload()
	end
end)

layout()
select_tab("Auto")

---------------------------------------------------------------- loops
load_template()

local function conn_count(btn, sig)
	if not (btn and getconnections) then
		return "?"
	end
	local ok, l = pcall(getconnections, btn[sig])
	return ok and tostring(#l) or "?"
end

local function refresh_ui()
	recBtn.Text = rec.on and "■ Dừng ghi & lưu" or "● Record"
	recBtn.BackgroundColor3 = rec.on and Color3.fromRGB(220, 70, 90) or ACCENT
	modeBtn.Text = "Phương thức bấm: " .. (S.click_mode == 0 and "Auto" or (tostring(S.click_mode) .. " " .. METHODS[S.click_mode]))

	local n = #macro.actions
	local lines = {}
	for i = math.max(1, n - 3), n do
		local a = macro.actions[i]
		lines[#lines + 1] = string.format("%.1fs %s %s", a.t, a.kind, tostring(a.remote[#a.remote]))
	end
	macroLabel.Text = "Macro: " .. S.name .. " — " .. tostring(n) .. " action"
		.. (rec.on and (rec.t0 and " | ĐANG GHI" or " | chờ vào trận") or "")
		.. (S.replaying and (" | chạy " .. tostring(S.replay_i) .. "/" .. tostring(n)) or "")
		.. "\n" .. S.msg
		.. ((n > 0) and ("\n" .. table.concat(lines, "\n")) or "")

	tmplLabel.Text = S.template and ("Đã học: " .. desc_call(S.template)) or "Chưa học nút Summon."
	sumStatus.Text = "Đã summon: " .. tostring(S.summon_count) .. "\n" .. S.msg
	statusLabel.Text = S.msg

	local sb, ab = bcache.skip, bcache.again
	diag.Text = "Trận: " .. (S.in_round and "đang chơi" or "ngoài trận")
		.. " | xong " .. tostring(S.rounds_done) .. "/" .. (S.rounds_target == 0 and "∞" or tostring(S.rounds_target))
		.. " | Wave " .. (S.wave and tostring(S.wave) or "?")
		.. "\nSkip: nút " .. ((sb and sb.Parent) and "có" or "không") .. ", hiện " .. (is_visible(sb) and "có" or "không")
		.. ", conn A/C " .. conn_count(sb, "Activated") .. "/" .. conn_count(sb, "MouseButton1Click")
		.. ", đã bấm " .. tostring(S.skip_n)
		.. "\n  " .. S.skip_info .. (S.skip_good and (" | khoá: " .. METHODS[S.skip_good]) or "")
		.. "\nPlay Again: nút " .. ((ab and ab.Parent) and "có" or "không") .. ", hiện " .. (is_visible(ab) and "có" or "không")
		.. ", conn A/C " .. conn_count(ab, "Activated") .. "/" .. conn_count(ab, "MouseButton1Click")
		.. ", đã bấm " .. tostring(S.again_n)
		.. "\n  " .. S.again_info .. (S.again_good and (" | khoá: " .. METHODS[S.again_good]) or "")

	for _, p in pairs(painters) do
		p()
	end
end

task.spawn(function()
	local t_ui = 0
	while S.alive do
		local ok, err = pcall(flow_step)
		if not ok then
			say("Lỗi flow: " .. tostring(err))
		end
		local now = os.clock()
		if now - t_ui > 0.5 then
			t_ui = now
			pcall(refresh_ui)
		end
		task.wait(0.25)
	end
end)

task.spawn(function()
	while S.alive do
		if S.autosummon and S.template then
			if S.summon_target > 0 and S.summon_count >= S.summon_target then
				S.autosummon = false
				say("Summon đủ " .. tostring(S.summon_target) .. " lần.")
			else
				local ok = pcall(play_action, S.template)
				if ok then
					S.summon_count = S.summon_count + 1
				else
					S.autosummon = false
					say("Summon lỗi (không thấy remote), đã tắt.")
				end
			end
		end
		task.wait(math.max(0.15, S.summon_delay))
	end
end)

---------------------------------------------------------------- unload
env.__EVEDA_KS = {
	unload = function()
		S.alive = false
		rec.on = false
		stop_replay()
		env.__EVEDA_TTD_REC = nil
		for _, c in ipairs(conns) do
			pcall(function()
				c:Disconnect()
			end)
		end
		pcall(function()
			gui:Destroy()
		end)
		env.__EVEDA_KS = nil
	end,
}
