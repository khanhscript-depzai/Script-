--[[
  Menu Khanh | Script Eveda  -  v2 (giao dien moi)
  Roblox client-side Luau (executor). PlaceId 9872472334.

  Giao dien theo anh mau: tab Credit / Home / Settings, AFK Farm (cong tac),
  Hang Mode (Stand / Orbit), Orbit Radius (slider), dong trang thai gio | ON | mode.
  Chuc năng giu nguyen tu script cu: farm tren part tren troi, tele lum ticket,
  ESP Player / Nextbot / Ticket, Anti AFK.

  Cac gia dinh (CHUA kiem chung trong game):
  * Anh nen/avatar dung rbxassetid://135592383092587 (lay tu script cu). ID anh
    trong video mau KHONG doc duoc tu screenshot -> doi CFG.image_id neu muon.
  * Ticket nhan dien theo TEN chua "ticket" (Name, thu muc cha, hoac ProximityPrompt).
  * "Round dang chay": workspace.Map.ItemSpawns ton tai va nhan vat nam trong khung X/Z.
  * Vung an toan: chi tranh bang hinh hoc (AABB voi workspace.Map.SafeZones).
  * Part se tu to theo radius: canh = max(140, radius*2 + 40).
  CHUA chay thu trong game.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local PPS = game:GetService("ProximityPromptService")
local lp = Players.LocalPlayer

local env = (getgenv and getgenv()) or _G
if env.__EVEDA_TICKET and env.__EVEDA_TICKET.unload then
	pcall(env.__EVEDA_TICKET.unload)
end

---------------------------------------------------------------- config
local CFG = {
	title = "Menu Khánh",
	image_id = "rbxassetid://135592383092587",
	ticket_word = "ticket",
	spawns_path = { "Map", "ItemSpawns" },
	safezones_path = { "Map", "SafeZones" },
	nextbot_container = "Players",
	platform_min = 140,
	platform_thick = 4,
	round_margin = 150,
	start_delay = 3,
	retry_step = 60,
	retry_max = 12,
	clearance = 60,
	item_cooldown = 6,
	esp_ticket_cap = 25,
	pick_interval = 0.15,
	pick_max = 20,
	tele_offset = Vector3.new(0, 1, 0),
	prompt_distance = 60,
	radius_min = 10,
	radius_max = 140,
}

local S = {
	alive = true,
	farm = false,
	force = false,
	pick = true,
	antiafk = true,
	esp_player = false,
	esp_nextbot = false,
	esp_ticket = false,
	esp_dist = true,
	exclude = {},
	radius = 60,
	sky_y = 450,
	dim = 0.35,
	mode = "Orbit", -- "Stand" | "Orbit"
	phase = "idle",
	cframe_mode = false,
	collected = 0,
	run_s = 0,
	round_t = 0,
	was_active = false,
}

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

local function getpath(root, path)
	local c = root
	for _, n in ipairs(path) do
		c = c and c:FindFirstChild(n)
	end
	return c
end

local function finite(v)
	return v.X == v.X and v.Y == v.Y and v.Z == v.Z and math.abs(v.X) < 1e7 and math.abs(v.Y) < 1e7 and math.abs(v.Z) < 1e7
end

---------------------------------------------------------------- image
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

---------------------------------------------------------------- map helpers
local bcache = { t = 0 }
local function map_bounds()
	local now = os.clock()
	if now - bcache.t < 5 then
		return bcache.mn, bcache.mx
	end
	bcache.t = now
	bcache.mn, bcache.mx = nil, nil
	local f = getpath(Workspace, CFG.spawns_path)
	if not f then
		return nil
	end
	local mn, mx
	for _, d in ipairs(f:GetDescendants()) do
		if d:IsA("BasePart") then
			local p = d.Position
			if finite(p) then
				if not mn then
					mn, mx = p, p
				else
					mn = Vector3.new(math.min(mn.X, p.X), math.min(mn.Y, p.Y), math.min(mn.Z, p.Z))
					mx = Vector3.new(math.max(mx.X, p.X), math.max(mx.Y, p.Y), math.max(mx.Z, p.Z))
				end
			end
		end
	end
	bcache.mn, bcache.mx = mn, mx
	return mn, mx
end

local function in_map(pos, xz_margin, y_margin)
	local mn, mx = map_bounds()
	if not mn then
		return true
	end
	return pos.X >= mn.X - xz_margin and pos.X <= mx.X + xz_margin
		and pos.Z >= mn.Z - xz_margin and pos.Z <= mx.Z + xz_margin
		and pos.Y >= mn.Y - y_margin and pos.Y <= mx.Y + y_margin + 600
end

local function round_active()
	local mn, mx = map_bounds()
	if not mn then
		return false
	end
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return false
	end
	local p = hrp.Position
	local m = CFG.round_margin
	return p.X >= mn.X - m and p.X <= mx.X + m and p.Z >= mn.Z - m and p.Z <= mx.Z + m
end

local function overlaps_safezone(center, size)
	local sz = getpath(Workspace, CFG.safezones_path)
	if not sz then
		return false
	end
	local half = size / 2
	for _, d in ipairs(sz:GetDescendants()) do
		if d:IsA("BasePart") then
			local cf, s = d.CFrame, d.Size
			local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
			local ex = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
			local ey = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
			local ez = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
			local c = cf.Position
			if math.abs(center.X - c.X) <= half.X + ex
				and math.abs(center.Y - c.Y) <= half.Y + ey
				and math.abs(center.Z - c.Z) <= half.Z + ez then
				return true
			end
		end
	end
	return false
end

---------------------------------------------------------------- nextbots
local function nextbots()
	local out = {}
	local c = Workspace:FindFirstChild(CFG.nextbot_container)
	if c then
		for _, m in ipairs(c:GetChildren()) do
			if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(m) then
				out[#out + 1] = m
			end
		end
	end
	return out
end

local function bot_root(m)
	return m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
end

local function nextbot_near(pos, r)
	for _, m in ipairs(nextbots()) do
		local root = bot_root(m)
		if root and (root.Position - pos).Magnitude < r then
			return true
		end
	end
	return false
end

---------------------------------------------------------------- platform
local platform = nil
local plat_center = nil
local plat_top = nil

local function destroy_platform()
	if platform then
		pcall(function()
			platform:Destroy()
		end)
	end
	platform, plat_center, plat_top = nil, nil, nil
end

local function build_platform()
	destroy_platform()
	local side = math.max(CFG.platform_min, S.radius * 2 + 40)
	local size = Vector3.new(side, CFG.platform_thick, side)
	local mn, mx = map_bounds()
	local cx, cz = 0, 0
	if mn then
		cx, cz = (mn.X + mx.X) / 2, (mn.Z + mx.Z) / 2
	else
		local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		if hrp then
			cx, cz = hrp.Position.X, hrp.Position.Z
		end
	end
	local y = S.sky_y
	local tries = 0
	while overlaps_safezone(Vector3.new(cx, y, cz), size) and tries < CFG.retry_max do
		y = y + CFG.retry_step
		tries = tries + 1
	end
	local p = new("Part", {
		Name = HttpService:GenerateGUID(false),
		Size = size,
		Anchored = true,
		CanCollide = true,
		CanTouch = false,
		CanQuery = false,
		Material = Enum.Material.SmoothPlastic,
		Color = Color3.fromRGB(40, 30, 60),
		CFrame = CFrame.new(cx, y, cz),
	})
	new("Decal", { Texture = CFG.image_id, Face = Enum.NormalId.Top }, p)
	new("Decal", { Texture = CFG.image_id, Face = Enum.NormalId.Bottom }, p)
	p.Parent = Workspace
	platform = p
	plat_center = Vector3.new(cx, y, cz)
	plat_top = y + CFG.platform_thick / 2
	return tries
end

local function tp_to_platform()
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hrp and plat_center then
		local off = (S.mode == "Orbit") and S.radius or 0
		hrp.CFrame = CFrame.new(plat_center + Vector3.new(off, CFG.platform_thick / 2 + 3, 0))
		hrp.AssemblyLinearVelocity = Vector3.zero
	end
end

---------------------------------------------------------------- ticket detection
local tickets = {}
local known = setmetatable({}, { __mode = "k" })

local function ticket_owner(d)
	local word = CFG.ticket_word
	if d:IsA("ProximityPrompt") then
		local t = string.lower((d.ObjectText or "") .. " " .. (d.ActionText or ""))
		if t:find(word, 1, true) then
			local p = d.Parent
			if p and p:IsA("Attachment") then
				p = p.Parent
			end
			if p and p ~= Workspace then
				return p, "prompt"
			end
		end
		return nil
	end
	if d:IsA("Model") or d:IsA("BasePart") or d:IsA("Tool") then
		if d:IsA("Model") and d:FindFirstChildOfClass("Humanoid") then
			return nil
		end
		local n = string.lower(d.Name)
		if n ~= "tickets" and n:find(word, 1, true) then
			return d, "name"
		end
		local p = d.Parent
		if p and p ~= Workspace and (p:IsA("Folder") or p:IsA("Model")) then
			if string.lower(p.Name):find(word, 1, true) and not p:FindFirstChildOfClass("Humanoid") then
				return d, "parent"
			end
		end
	end
	return nil
end

local function inst_pos(i)
	if i:IsA("BasePart") then
		return i.Position
	elseif i:IsA("Model") then
		local ok, cf = pcall(function()
			return i:GetPivot()
		end)
		return ok and cf.Position or nil
	elseif i:IsA("Tool") then
		local h = i:FindFirstChild("Handle")
		return h and h:IsA("BasePart") and h.Position or nil
	end
	return nil
end

local function register(inst, reason)
	if known[inst] or not inst.Parent then
		return
	end
	if not inst:IsDescendantOf(Workspace) then
		return
	end
	if platform and inst:IsDescendantOf(platform) then
		return
	end
	local a = inst.Parent
	while a and a ~= Workspace do
		if known[a] then
			return
		end
		if a:IsA("Model") and a:FindFirstChildOfClass("Humanoid") then
			return
		end
		a = a.Parent
	end
	local pos = inst_pos(inst)
	if not pos or not finite(pos) then
		return
	end
	if not in_map(pos, 60, 100) then
		return
	end
	known[inst] = true
	tickets[#tickets + 1] = { inst = inst, reason = reason, tries = 0, cd = 0 }
end

local scanning = false
local function scan_tickets()
	if scanning then
		return
	end
	scanning = true
	task.spawn(function()
		local n = 0
		for _, d in ipairs(Workspace:GetDescendants()) do
			if not S.alive then
				break
			end
			local o, r = ticket_owner(d)
			if o then
				register(o, r)
			end
			n = n + 1
			if n % 1500 == 0 then
				task.wait()
			end
		end
		scanning = false
	end)
end

local function prune_tickets()
	for i = #tickets, 1, -1 do
		local it = tickets[i]
		if not it.inst.Parent or not it.inst:IsDescendantOf(Workspace) then
			known[it.inst] = nil
			table.remove(tickets, i)
		end
	end
end

---------------------------------------------------------------- trigger
local function trigger_ticket(it, hrp)
	it.tries = it.tries + 1
	local list = it.inst:GetDescendants()
	list[#list + 1] = it.inst
	local touched = 0
	for _, d in ipairs(list) do
		if d:IsA("ProximityPrompt") then
			pcall(function()
				d.HoldDuration = 0
				d.RequiresLineOfSight = false
				if d.MaxActivationDistance < CFG.prompt_distance then
					d.MaxActivationDistance = CFG.prompt_distance
				end
			end)
			if fireproximityprompt then
				pcall(fireproximityprompt, d)
			end
		elseif d:IsA("ClickDetector") then
			if fireclickdetector then
				pcall(fireclickdetector, d)
			end
		elseif d:IsA("BasePart") and touched < 8 then
			if firetouchinterest then
				touched = touched + 1
				pcall(function()
					firetouchinterest(hrp, d, 0)
					firetouchinterest(hrp, d, 1)
				end)
			end
		end
	end
end

track(PPS.PromptShown:Connect(function(prompt)
	if not (S.alive and S.farm and S.pick) then
		return
	end
	local t = string.lower((prompt.ObjectText or "") .. " " .. (prompt.ActionText or ""))
	if t:find(CFG.ticket_word, 1, true) and fireproximityprompt then
		pcall(fireproximityprompt, prompt)
	end
end))

---------------------------------------------------------------- farm movement
local target = nil
local pick_t = 0
local pick_count = 0
local circ_last, circ_prog, circ_t = nil, 0, 0

local function idle_phase()
	return (S.mode == "Orbit") and "circle" or "stand"
end

local function angdiff(a, b)
	local d = a - b
	return math.atan2(math.sin(d), math.cos(d))
end

local function finish_target(cooldown)
	if target then
		target.cd = os.clock() + (cooldown or CFG.item_cooldown)
	end
	target = nil
	S.phase = "returning"
end

local function farm_move(dt)
	if not S.alive or not S.farm or not platform or not plat_center then
		return
	end
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp or hum.Health <= 0 then
		return
	end
	local stand = Vector3.new(plat_center.X, plat_top + 3, plat_center.Z)
	local now = os.clock()

	if S.phase == "circle" then
		if hrp.Position.Y < plat_top - 15 then
			tp_to_platform()
			return
		end
		local dx, dz = hrp.Position.X - plat_center.X, hrp.Position.Z - plat_center.Z
		local a = math.atan2(dz, dx)
		if circ_last then
			circ_prog = circ_prog + math.abs(angdiff(a, circ_last))
		end
		circ_last = a
		if now - circ_t > 1.5 then
			if circ_prog < 0.15 and not S.cframe_mode then
				S.cframe_mode = true
			end
			circ_prog, circ_t = 0, now
		end
		if S.cframe_mode then
			local na = a + (24 / math.max(S.radius, 5)) * dt
			local np = Vector3.new(plat_center.X + math.cos(na) * S.radius, plat_top + 3, plat_center.Z + math.sin(na) * S.radius)
			hrp.CFrame = CFrame.new(np, np + Vector3.new(-math.sin(na), 0, math.cos(na)))
			hrp.AssemblyLinearVelocity = Vector3.zero
		else
			local ta = a + 0.6
			local tp = Vector3.new(plat_center.X + math.cos(ta) * S.radius, hrp.Position.Y, plat_center.Z + math.sin(ta) * S.radius)
			local dir = tp - hrp.Position
			if dir.Magnitude > 0.1 then
				hum:Move(dir.Unit, false)
			end
		end
	elseif S.phase == "stand" then
		-- dung yen o giua part
		if (hrp.Position - stand).Magnitude > 3 then
			hrp.CFrame = CFrame.new(stand) * hrp.CFrame.Rotation
		end
		hrp.AssemblyLinearVelocity = Vector3.zero
	elseif S.phase == "going" then
		if not target or not target.inst.Parent then
			target = nil
			S.phase = "returning"
			return
		end
		local tp = inst_pos(target.inst)
		if not tp or nextbot_near(tp, CFG.clearance) then
			finish_target(3)
			return
		end
		hrp.CFrame = CFrame.new(tp + CFG.tele_offset) * hrp.CFrame.Rotation
		hrp.AssemblyLinearVelocity = Vector3.zero
		S.phase = "picking"
		pick_t, pick_count = 0, 0
	elseif S.phase == "picking" then
		if not target or not target.inst.Parent or not target.inst:IsDescendantOf(Workspace) then
			S.collected = S.collected + 1
			target = nil
			S.phase = "returning"
			return
		end
		local tp = inst_pos(target.inst)
		if not tp or nextbot_near(tp, CFG.clearance) then
			finish_target(3)
			return
		end
		hrp.CFrame = CFrame.new(tp + CFG.tele_offset) * hrp.CFrame.Rotation
		hrp.AssemblyLinearVelocity = Vector3.zero
		if now - pick_t >= CFG.pick_interval then
			pick_t = now
			pick_count = pick_count + 1
			trigger_ticket(target, hrp)
			if pick_count >= CFG.pick_max then
				finish_target()
			end
		end
	elseif S.phase == "returning" then
		hrp.CFrame = CFrame.new(stand) * hrp.CFrame.Rotation
		hrp.AssemblyLinearVelocity = Vector3.zero
		circ_last, circ_prog, circ_t = nil, 0, now
		S.phase = idle_phase()
	end
end

local function choose_ticket()
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return nil
	end
	local now = os.clock()
	local best, bd = nil, math.huge
	for _, it in ipairs(tickets) do
		if it.inst.Parent and now >= it.cd then
			local p = inst_pos(it.inst)
			if p and finite(p) and in_map(p, 60, 100) and not nextbot_near(p, CFG.clearance) then
				local d = (p - hrp.Position).Magnitude
				if d < bd then
					best, bd = it, d
				end
			end
		end
	end
	return best
end

local function farm_decide()
	if not (S.farm and S.pick and platform) then
		return
	end
	if S.phase ~= "circle" and S.phase ~= "stand" then
		return
	end
	local it = choose_ticket()
	if not it then
		return
	end
	target = it
	S.phase = "going"
end

-- Tele lum 1 lan (chi chay khi chua dung part)
local grabbing = false
local function tele_grab_once()
	if grabbing or platform then
		return
	end
	local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return
	end
	local it = choose_ticket()
	if not it then
		return
	end
	grabbing = true
	task.spawn(function()
		local back = hrp.CFrame
		local n = 0
		while S.alive and n < CFG.pick_max and hrp.Parent and it.inst.Parent and it.inst:IsDescendantOf(Workspace) do
			local tp = inst_pos(it.inst)
			if not tp or nextbot_near(tp, CFG.clearance) then
				break
			end
			hrp.CFrame = CFrame.new(tp + CFG.tele_offset)
			hrp.AssemblyLinearVelocity = Vector3.zero
			trigger_ticket(it, hrp)
			n = n + 1
			task.wait(CFG.pick_interval)
		end
		if hrp.Parent then
			hrp.CFrame = back
			hrp.AssemblyLinearVelocity = Vector3.zero
		end
		it.cd = os.clock() + CFG.item_cooldown
		grabbing = false
	end)
end

---------------------------------------------------------------- anti afk
track(lp.Idled:Connect(function()
	if S.antiafk then
		pcall(function()
			local vu = game:GetService("VirtualUser")
			vu:CaptureController()
			vu:ClickButton2(Vector2.new())
		end)
	end
end))

---------------------------------------------------------------- gui root
local guiparent
do
	local ok, g = pcall(function()
		return (gethui and gethui()) or game:GetService("CoreGui")
	end)
	guiparent = ok and g or lp:WaitForChild("PlayerGui")
end

local esp_folder = new("Folder", { Name = HttpService:GenerateGUID(false) }, guiparent)
local esp = {}

local function esp_upsert(key, part, hl_target, color, lbl)
	local e = esp[key]
	if not e then
		e = {}
		if hl_target then
			e.hl = new("Highlight", {
				FillTransparency = 0.65,
				DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
			}, esp_folder)
		end
		e.bb = new("BillboardGui", {
			AlwaysOnTop = true,
			Size = UDim2.fromOffset(160, 26),
			StudsOffset = Vector3.new(0, 3, 0),
		}, esp_folder)
		e.lab = new("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			TextSize = 13,
			Font = Enum.Font.GothamBold,
			TextStrokeTransparency = 0.4,
		}, e.bb)
		esp[key] = e
	end
	if e.hl then
		e.hl.Adornee = hl_target
		e.hl.FillColor = color
		e.hl.OutlineColor = color
	end
	e.bb.Adornee = part
	e.lab.Text = lbl
	e.lab.TextColor3 = color
	e.seen = true
end

local function dist_text(lbl, part, hrp)
	if S.esp_dist and hrp then
		return lbl .. " [" .. tostring(math.floor((part.Position - hrp.Position).Magnitude)) .. "]"
	end
	return lbl
end

local function esp_step()
	for _, e in pairs(esp) do
		e.seen = false
	end
	local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	if S.esp_player then
		for _, pl in ipairs(Players:GetPlayers()) do
			if pl ~= lp and not S.exclude[pl.Name] and pl.Character then
				local r = pl.Character:FindFirstChild("HumanoidRootPart")
				if r then
					esp_upsert("p" .. pl.UserId, r, pl.Character, Color3.fromRGB(90, 170, 255), dist_text(pl.DisplayName, r, hrp))
				end
			end
		end
	end
	if S.esp_nextbot then
		for i, m in ipairs(nextbots()) do
			local r = bot_root(m)
			if r then
				esp_upsert("n" .. tostring(i) .. m.Name, r, m, Color3.fromRGB(255, 70, 70), dist_text(m.Name, r, hrp))
			end
		end
	end
	if S.esp_ticket then
		local shown = 0
		for _, it in ipairs(tickets) do
			if shown >= CFG.esp_ticket_cap then
				break
			end
			if it.inst.Parent then
				local p = inst_pos(it.inst)
				local part = it.inst:IsA("BasePart") and it.inst or it.inst:FindFirstChildWhichIsA("BasePart", true)
				if p and part then
					shown = shown + 1
					esp_upsert("t" .. tostring(it.inst), part, nil, Color3.fromRGB(255, 205, 60),
						dist_text("TICKET", part, hrp))
				end
			end
		end
	end
	for k, e in pairs(esp) do
		if not e.seen then
			if e.hl then
				e.hl:Destroy()
			end
			e.bb:Destroy()
			esp[k] = nil
		end
	end
end

---------------------------------------------------------------- start / stop
local function start_now()
	S.farm, S.force = true, true
	local t = build_platform()
	tp_to_platform()
	S.phase = idle_phase()
	S.cframe_mode = false
	circ_last, circ_prog, circ_t = nil, 0, os.clock()
	return t
end

local function stop_now()
	S.farm, S.force = false, false
	S.phase = "idle"
	target = nil
	destroy_platform()
end

local function rebuild_keep_force()
	if platform then
		local f = S.force
		start_now()
		S.force = f
	end
end

---------------------------------------------------------------- UI theme
local WHITE = Color3.new(1, 1, 1)
local BG = Color3.fromRGB(14, 14, 16)
local CARD = Color3.fromRGB(32, 32, 36)
local CARD_ON = Color3.fromRGB(235, 235, 238)
local SUB = Color3.fromRGB(175, 175, 182)
local LINE = Color3.fromRGB(200, 200, 206)

local gui = new("ScreenGui", {
	Name = HttpService:GenerateGUID(false),
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999,
}, guiparent)

local WIN_W, WIN_H = 330, 300

-- root: khong clip de avatar nhô ra ngoai goc
local root = new("Frame", {
	Size = UDim2.fromOffset(WIN_W, WIN_H),
	Position = UDim2.new(0.5, -WIN_W / 2, 0.5, -WIN_H / 2),
	BackgroundTransparency = 1,
}, gui)

local body = new("ImageLabel", {
	Size = UDim2.fromScale(1, 1),
	Image = IMAGE,
	ScaleType = Enum.ScaleType.Crop,
	BackgroundColor3 = BG,
	ClipsDescendants = true,
}, root)
new("UICorner", { CornerRadius = UDim.new(0, 14) }, body)
new("UIStroke", { Color = LINE, Thickness = 1.5, Transparency = 0.2 }, body)

local overlay = new("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = BG,
	BackgroundTransparency = S.dim,
	BorderSizePixel = 0,
}, body)

-- header
local header = new("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1 }, overlay)
new("TextLabel", {
	Size = UDim2.new(1, -110, 1, 0),
	Position = UDim2.fromOffset(60, 0),
	BackgroundTransparency = 1,
	Text = string.upper(CFG.title),
	TextColor3 = WHITE,
	Font = Enum.Font.GothamBlack,
	TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Left,
}, header)
local closeb = new("TextButton", {
	Size = UDim2.fromOffset(24, 24),
	Position = UDim2.new(1, -34, 0, 8),
	BackgroundColor3 = CARD,
	Text = "x",
	TextColor3 = WHITE,
	Font = Enum.Font.GothamBold,
	TextSize = 13,
}, header)
new("UICorner", { CornerRadius = UDim.new(0, 6) }, closeb)
new("UIStroke", { Color = LINE, Thickness = 1 }, closeb)

-- avatar tron (nhô ra goc tren-trai, theo anh mau)
local avatar = new("ImageLabel", {
	Size = UDim2.fromOffset(50, 50),
	Position = UDim2.fromOffset(-6, -22),
	Image = IMAGE,
	ScaleType = Enum.ScaleType.Crop,
	BackgroundColor3 = BG,
	ZIndex = 5,
}, root)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, avatar)
new("UIStroke", { Color = LINE, Thickness = 2 }, avatar)

-- tabs
local tabbar = new("Frame", {
	Size = UDim2.new(1, -20, 0, 28),
	Position = UDim2.fromOffset(10, 42),
	BackgroundTransparency = 1,
}, overlay)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	Padding = UDim.new(0, 6),
}, tabbar)

local holder = new("Frame", {
	Size = UDim2.new(1, -20, 1, -82),
	Position = UDim2.fromOffset(10, 76),
	BackgroundTransparency = 1,
}, overlay)

local pages, tabbtns = {}, {}
local function show_tab(name)
	for n, p in pairs(pages) do
		p.Visible = (n == name)
		tabbtns[n].BackgroundColor3 = (n == name) and CARD_ON or CARD
		tabbtns[n].TextColor3 = (n == name) and BG or WHITE
	end
end

local function add_tab(name)
	local b = new("TextButton", {
		Size = UDim2.new(1 / 3, -4, 1, 0),
		BackgroundColor3 = CARD,
		Text = name,
		TextColor3 = WHITE,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
	}, tabbar)
	new("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
	new("UIStroke", { Color = LINE, Thickness = 1, Transparency = 0.5 }, b)
	local p = new("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false,
	}, holder)
	new("UIListLayout", { Padding = UDim.new(0, 6) }, p)
	pages[name], tabbtns[name] = p, b
	track(b.Activated:Connect(function()
		show_tab(name)
	end))
	return p
end

---------------------------------------------------------------- UI widgets
local function card(parent, h)
	local f = new("Frame", {
		Size = UDim2.new(1, -6, 0, h),
		BackgroundColor3 = CARD,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
	}, parent)
	new("UICorner", { CornerRadius = UDim.new(0, 8) }, f)
	new("UIStroke", { Color = LINE, Thickness = 1, Transparency = 0.6 }, f)
	return f
end

local function row_label(parent, text)
	return new("TextLabel", {
		Size = UDim2.new(1, -80, 1, 0),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = WHITE,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, parent)
end

-- cong tac kieu pill (nhu "AFK Farm Stars" trong anh)
local function switch(parent, text, key, cb)
	local row = card(parent, 36)
	row_label(row, text)
	local track_f = new("TextButton", {
		Size = UDim2.fromOffset(46, 22),
		Position = UDim2.new(1, -56, 0.5, -11),
		Text = "",
		AutoButtonColor = false,
	}, row)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, track_f)
	local knob = new("Frame", {
		Size = UDim2.fromOffset(18, 18),
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
	}, track_f)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)
	local function paint()
		local on = S[key]
		track_f.BackgroundColor3 = on and Color3.fromRGB(110, 110, 118) or Color3.fromRGB(60, 60, 66)
		knob.Position = on and UDim2.fromOffset(26, 2) or UDim2.fromOffset(2, 2)
		knob.BackgroundColor3 = on and WHITE or Color3.fromRGB(160, 160, 166)
	end
	paint()
	track(track_f.Activated:Connect(function()
		S[key] = not S[key]
		paint()
		if cb then
			cb(S[key])
		end
	end))
	return paint
end

-- chon 1 trong nhieu (Stand | Orbit)
local function segmented(parent, text, key, options, cb)
	local row = card(parent, 36)
	row_label(row, text)
	local box = new("Frame", {
		Size = UDim2.fromOffset(120, 24),
		Position = UDim2.new(1, -128, 0.5, -12),
		BackgroundColor3 = Color3.fromRGB(14, 14, 16),
		BorderSizePixel = 0,
	}, row)
	new("UICorner", { CornerRadius = UDim.new(0, 6) }, box)
	new("UIStroke", { Color = LINE, Thickness = 1, Transparency = 0.4 }, box)
	local btns = {}
	local function paint()
		for opt, b in pairs(btns) do
			local sel = (S[key] == opt)
			b.BackgroundColor3 = sel and WHITE or Color3.fromRGB(14, 14, 16)
			b.TextColor3 = sel and BG or WHITE
		end
	end
	for i, opt in ipairs(options) do
		local b = new("TextButton", {
			Size = UDim2.new(1 / #options, -2, 1, -4),
			Position = UDim2.new((i - 1) / #options, 1, 0, 2),
			Text = opt,
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			BorderSizePixel = 0,
			AutoButtonColor = false,
		}, box)
		new("UICorner", { CornerRadius = UDim.new(0, 5) }, b)
		btns[opt] = b
		track(b.Activated:Connect(function()
			S[key] = opt
			paint()
			if cb then
				cb(opt)
			end
		end))
	end
	paint()
end

local function button(parent, text, cb)
	local b = new("TextButton", {
		Size = UDim2.new(1, -6, 0, 32),
		BackgroundColor3 = CARD_ON,
		Text = text,
		TextColor3 = BG,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
	}, parent)
	new("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
	track(b.Activated:Connect(cb))
	return b
end

-- slider; cb_move goi khi keo, cb_end goi khi tha
local function slider(parent, text, key, lo, hi, unit, cb_move, cb_end)
	local row = card(parent, 46)
	local lab = new("TextLabel", {
		Size = UDim2.new(1, -20, 0, 20),
		Position = UDim2.fromOffset(12, 4),
		BackgroundTransparency = 1,
		TextColor3 = WHITE,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
	}, row)
	local bar = new("Frame", {
		Size = UDim2.new(1, -24, 0, 8),
		Position = UDim2.fromOffset(12, 30),
		BackgroundColor3 = Color3.fromRGB(14, 14, 16),
		BorderSizePixel = 0,
	}, row)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, bar)
	new("UIStroke", { Color = LINE, Thickness = 1, Transparency = 0.5 }, bar)
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, bar)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)
	local hit = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 30),
		Position = UDim2.fromOffset(0, -11),
		BackgroundTransparency = 1,
		Text = "",
	}, bar)
	local function paint()
		local a = (S[key] - lo) / (hi - lo)
		fill.Size = UDim2.fromScale(math.clamp(a, 0, 1), 1)
		lab.Text = text .. ": " .. tostring(math.floor(S[key] + 0.5)) .. (unit or "")
	end
	paint()
	local dragging = false
	local function upd(x)
		local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		S[key] = lo + (hi - lo) * a
		paint()
		if cb_move then
			cb_move(S[key])
		end
	end
	local function is_press(i)
		return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
	end
	track(hit.InputBegan:Connect(function(i)
		if is_press(i) then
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
		if dragging and is_press(i) then
			dragging = false
			if cb_end then
				cb_end(S[key])
			end
		end
	end))
end

local function text_label(parent, text)
	return new("TextLabel", {
		Size = UDim2.new(1, -6, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = Color3.fromRGB(235, 235, 240),
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, parent)
end

local function drag(handle, target_gui, on_click)
	local dragging, start, orig, moved = false, nil, nil, false
	local function is_press(i)
		return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
	end
	track(handle.InputBegan:Connect(function(i)
		if is_press(i) then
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
		if dragging and is_press(i) then
			dragging = false
			if not moved and on_click then
				on_click()
			end
		end
	end))
end

---------------------------------------------------------------- pages
local pCredit = add_tab("Credit")
local pHome = add_tab("Home")
local pSet = add_tab("Settings")

-- Credit
do
	local c = card(pCredit, 70)
	new("TextLabel", {
		Size = UDim2.new(1, -20, 1, -10),
		Position = UDim2.fromOffset(10, 5),
		BackgroundTransparency = 1,
		Text = CFG.title .. " | Script Eveda\nTicket farm · ESP · Anti AFK",
		TextColor3 = WHITE,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	}, c)
	text_label(pCredit, "Anh nen: " .. CFG.image_id)
end

-- Home: o thong ke + trang thai
local stat_row = new("Frame", { Size = UDim2.new(1, -6, 0, 44), BackgroundTransparency = 1 }, pHome)
local function stat_box(xs, w)
	local f = new("Frame", {
		Size = UDim2.new(w, -3, 0, 20),
		Position = UDim2.new(xs, 0, 0, 0),
		BackgroundColor3 = CARD,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
	}, stat_row)
	new("UICorner", { CornerRadius = UDim.new(0, 5) }, f)
	return new("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "-",
		TextColor3 = WHITE,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
	}, f)
end
local tick_lbl = stat_box(0, 0.5)
local ping_lbl = stat_box(0.5, 0.5)
local status_lbl = new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 18),
	Position = UDim2.fromOffset(0, 24),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = SUB,
	Font = Enum.Font.GothamBold,
	TextSize = 10,
}, stat_row)

switch(pHome, "AFK Farm (khi vào trận)", "farm", function(on)
	if not on then
		stop_now()
	end
end)
switch(pHome, "Auto lụm ticket", "pick")
segmented(pHome, "Hang Mode", "mode", { "Stand", "Orbit" }, function()
	if platform and (S.phase == "circle" or S.phase == "stand") then
		S.phase = idle_phase()
		circ_last, circ_prog, circ_t = nil, 0, os.clock()
		S.cframe_mode = false
	end
end)
slider(pHome, "Orbit Radius", "radius", CFG.radius_min, CFG.radius_max, " stud", nil, function()
	rebuild_keep_force() -- part doi kich thuoc theo radius
end)
button(pHome, "Bắt đầu / dừng ngay", function()
	if platform then
		stop_now()
	else
		start_now()
	end
end)
button(pHome, "Tele lấy ticket gần nhất", tele_grab_once)

-- Settings
switch(pSet, "Anti AFK", "antiafk")
switch(pSet, "ESP Ticket", "esp_ticket")
switch(pSet, "ESP Player", "esp_player")
switch(pSet, "ESP Nextbot", "esp_nextbot")
switch(pSet, "Hiện khoảng cách", "esp_dist")
text_label(pSet, "Chạm tên player để loại khỏi ESP:")
local plist = new("Frame", { Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, pSet)
new("UIListLayout", { Padding = UDim.new(0, 4) }, plist)
local function rebuild_players()
	for _, c in ipairs(plist:GetChildren()) do
		if c:IsA("TextButton") then
			c:Destroy()
		end
	end
	for _, pl in ipairs(Players:GetPlayers()) do
		if pl ~= lp then
			local b = new("TextButton", {
				Size = UDim2.new(1, 0, 0, 24),
				BackgroundColor3 = S.exclude[pl.Name] and Color3.fromRGB(80, 40, 50) or CARD,
				Text = (S.exclude[pl.Name] and "✗ " or "✓ ") .. pl.DisplayName,
				TextColor3 = WHITE,
				Font = Enum.Font.Gotham,
				TextSize = 12,
			}, plist)
			new("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
			b.Activated:Connect(function()
				S.exclude[pl.Name] = not S.exclude[pl.Name] or nil
				rebuild_players()
			end)
		end
	end
end
rebuild_players()

slider(pSet, "Độ cao part", "sky_y", 200, 900, "", nil, function()
	rebuild_keep_force()
end)
slider(pSet, "Độ mờ nền menu", "dim", 0, 0.9, "", function(v)
	overlay.BackgroundTransparency = v
end)
button(pSet, "Gỡ script", function()
	if env.__EVEDA_TICKET and env.__EVEDA_TICKET.unload then
		env.__EVEDA_TICKET.unload()
	end
end)

show_tab("Home")

-- nut tron noi (anh mau: icon nho o giua tren)
local fb = new("ImageButton", {
	Size = UDim2.fromOffset(44, 44),
	Position = UDim2.new(0.5, -22, 0, 8),
	Image = IMAGE,
	BackgroundColor3 = BG,
	ScaleType = Enum.ScaleType.Crop,
}, gui)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, fb)
new("UIStroke", { Color = LINE, Thickness = 2 }, fb)
drag(header, root)
drag(fb, fb, function()
	root.Visible = not root.Visible
end)
track(closeb.Activated:Connect(function()
	root.Visible = false
end))

---------------------------------------------------------------- status text
local function get_ping()
	local ok, v = pcall(function()
		return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	return (ok and type(v) == "number") and math.floor(v) or 0
end

local function update_status()
	local s = math.floor(S.run_s)
	status_lbl.Text = string.format("%02d:%02d:%02d | %s | %s", math.floor(s / 3600), math.floor(s / 60) % 60, s % 60,
		S.farm and "ON" or "OFF", S.mode)
	tick_lbl.Text = "Ticket: " .. tostring(S.collected)
	ping_lbl.Text = tostring(get_ping()) .. "ms"
end

---------------------------------------------------------------- loops
pcall(function()
	RunService:BindToRenderStep("EvedaTicketMove", Enum.RenderPriority.Last.Value, farm_move)
end)

track(Workspace.DescendantAdded:Connect(function(d)
	if not S.alive then
		return
	end
	task.delay(0.2, function()
		if not S.alive then
			return
		end
		local ok, o, r = pcall(ticket_owner, d)
		if ok and o then
			register(o, r)
		end
	end)
end))

track(Players.PlayerAdded:Connect(rebuild_players))
track(Players.PlayerRemoving:Connect(function()
	task.delay(0.1, rebuild_players)
end))

scan_tickets()

task.spawn(function()
	local t_scan, t_esp = 0, 0
	local last = os.clock()
	while S.alive do
		local now = os.clock()
		if S.farm then
			S.run_s = S.run_s + (now - last)
		end
		last = now

		local active = round_active()
		if active and not S.was_active then
			S.round_t = now
		end
		S.was_active = active

		if S.farm then
			if not platform and (S.force or (active and now - S.round_t >= CFG.start_delay)) then
				start_now()
			elseif platform and not S.force and not active then
				destroy_platform()
				S.phase = "idle"
				target = nil
			end
		end

		prune_tickets()
		pcall(farm_decide)
		pcall(update_status)

		if now - t_scan > 10 then
			t_scan = now
			scan_tickets()
		end
		if now - t_esp > 0.3 then
			t_esp = now
			pcall(esp_step)
		end
		task.wait(0.25)
	end
end)

---------------------------------------------------------------- unload
env.__EVEDA_TICKET = {
	unload = function()
		S.alive = false
		S.farm = false
		pcall(function()
			RunService:UnbindFromRenderStep("EvedaTicketMove")
		end)
		for _, c in ipairs(conns) do
			pcall(function()
				c:Disconnect()
			end)
		end
		destroy_platform()
		pcall(function()
			esp_folder:Destroy()
		end)
		pcall(function()
			gui:Destroy()
		end)
		env.__EVEDA_TICKET = nil
	end,
}
