-- Luau, Roblox executor-side. Remote spy: shows runnable code for every FireServer/InvokeServer call. Not run in-game.
-- The hook never changes, delays or blocks a call: it queues (remote, method, args) and passes the call straight through.
-- Needs hookmetamethod + getnamecallmethod. Optional: newcclosure, checkcaller, setclipboard.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local env = (getgenv and getgenv()) or _G
if env.RemoteSpy and env.RemoteSpy.stop then pcall(env.RemoteSpy.stop) end

local player = Players.LocalPlayer
local alive = true
local conns = {}
local function track(c) conns[#conns + 1] = c return c end

local cfg = {
	menu_key = Enum.KeyCode.RightShift,
	folder = "khánh script",          -- created inside the executor's workspace folder
	folder_fallback = "khanh script", -- used if the executor cannot create a folder with accents
	max_entries = 400,        -- rows kept in the list
	max_queue = 2000,         -- calls buffered between frames
	per_frame = 15,           -- calls turned into rows per frame
}

local flags = { paused = false, show_exec = false, capture_returns = false, autoscroll = true, autosave = false }

-- ===================== pure helpers: values -> runnable code =====================
local KEYWORDS = {}
for _, k in ipairs({ "and", "break", "do", "else", "elseif", "end", "false", "for", "function", "if", "in", "local", "nil", "not", "or", "repeat", "return", "then", "true", "until", "while", "continue" }) do KEYWORDS[k] = true end

local function is_ident(s)
	return type(s) == "string" and s:match("^[%a_][%w_]*$") ~= nil and not KEYWORDS[s]
end

local function quote(s) return string.format("%q", s) end

local function path_of(inst)
	if inst == nil then return "nil" end
	local chain, cur = {}, inst
	while cur and cur ~= game do
		table.insert(chain, 1, cur)
		cur = cur.Parent
	end
	if cur ~= game then return "nil --[[instance not in game: " .. tostring(inst.Name) .. "]]" end
	if #chain == 0 then return "game" end
	local first = chain[1]
	local s, start
	if first.ClassName == "Workspace" then
		s, start = "workspace", 2
	else
		s, start = 'game:GetService("' .. first.ClassName .. '")', 2
	end
	if first.ClassName == "Players" and chain[2] == player then
		s, start = s .. ".LocalPlayer", 3
	end
	for i = start, #chain do
		local n = chain[i].Name
		if is_ident(n) then s = s .. "." .. n else s = s .. "[" .. quote(n) .. "]" end
	end
	return s
end

local function num(n)
	if n ~= n then return "0/0" end
	if n == math.huge then return "math.huge" end
	if n == -math.huge then return "-math.huge" end
	if n % 1 == 0 and math.abs(n) < 1e15 then return string.format("%d", n) end
	return string.format("%.14g", n)
end

local to_code
to_code = function(v, indent, seen, depth)
	local t = typeof(v)
	if t == "string" then return quote(v) end
	if t == "number" then return num(v) end
	if t == "boolean" or t == "nil" then return tostring(v) end
	if t == "Instance" then return path_of(v) end
	if t == "Vector3" then return "Vector3.new(" .. num(v.X) .. ", " .. num(v.Y) .. ", " .. num(v.Z) .. ")" end
	if t == "Vector2" then return "Vector2.new(" .. num(v.X) .. ", " .. num(v.Y) .. ")" end
	if t == "CFrame" then
		local c = { v:GetComponents() }
		for i = 1, #c do c[i] = num(c[i]) end
		return "CFrame.new(" .. table.concat(c, ", ") .. ")"
	end
	if t == "Color3" then return "Color3.new(" .. num(v.R) .. ", " .. num(v.G) .. ", " .. num(v.B) .. ")" end
	if t == "UDim2" then return "UDim2.new(" .. num(v.X.Scale) .. ", " .. num(v.X.Offset) .. ", " .. num(v.Y.Scale) .. ", " .. num(v.Y.Offset) .. ")" end
	if t == "UDim" then return "UDim.new(" .. num(v.Scale) .. ", " .. num(v.Offset) .. ")" end
	if t == "EnumItem" then return tostring(v) end
	if t == "BrickColor" then return "BrickColor.new(" .. quote(v.Name) .. ")" end
	if t == "table" then
		if seen[v] then return "nil --[[cyclic table]]" end
		if depth > 12 then return "nil --[[too deep]]" end
		seen[v] = true
		local pad, pad_in = string.rep("\t", indent), string.rep("\t", indent + 1)
		local lines, n_array = {}, 0
		while v[n_array + 1] ~= nil do n_array = n_array + 1 end
		for i = 1, n_array do lines[#lines + 1] = pad_in .. to_code(v[i], indent + 1, seen, depth + 1) end
		for k, val in pairs(v) do
			local is_arr = type(k) == "number" and k >= 1 and k <= n_array and k % 1 == 0
			if not is_arr then
				local ks
				if is_ident(k) then ks = k elseif type(k) == "string" then ks = "[" .. quote(k) .. "]" else ks = "[" .. to_code(k, indent + 1, seen, depth + 1) .. "]" end
				lines[#lines + 1] = pad_in .. ks .. " = " .. to_code(val, indent + 1, seen, depth + 1)
			end
		end
		seen[v] = nil
		if #lines == 0 then return "{}" end
		return "{\n" .. table.concat(lines, ",\n") .. "\n" .. pad .. "}"
	end
	return "nil --[[" .. t .. "]]"
end

local function build_code(e)
	local out = {}
	local kind = e.remote.ClassName
	out[#out + 1] = string.format("-- %s | %s | +%.2fs | %s", kind, e.method, e.t, e.ours and "called by executor" or "called by game")
	local n = e.args.n
	if n > 0 then
		out[#out + 1] = "local args = {"
		local items = {}
		for i = 1, n do items[i] = "\t[" .. i .. "] = " .. to_code(e.args[i], 1, {}, 0) end
		out[#out + 1] = table.concat(items, ",\n")
		out[#out + 1] = "}"
	end
	local call = path_of(e.remote) .. ":" .. e.method .. "(" .. (n > 0 and ("table.unpack(args, 1, " .. n .. ")") or "") .. ")"
	out[#out + 1] = call
	if e.ret then
		local rs = {}
		for i = 1, e.ret.n do rs[i] = to_code(e.ret[i], 0, {}, 0) end
		out[#out + 1] = "\n-- server returned: " .. (e.ret.n > 0 and table.concat(rs, ", ") or "(nothing)")
	elseif e.method:lower() == "invokeserver" and flags.capture_returns then
		out[#out + 1] = "\n-- server returned: (waiting / not captured)"
	end
	return table.concat(out, "\n")
end

local function block_of(e)
	return "do\n" .. build_code(e) .. "\nend"
end

local function safe_name(s)
	return (tostring(s):gsub("[^%w_%-]", "_"))
end

-- ===================== file export =====================
local folder_ready, active_folder = {}, nil

local function try_write(folder, name, text, append)
	if makefolder and isfolder and not folder_ready[folder] then
		if not isfolder(folder) then makefolder(folder) end
		folder_ready[folder] = true
	end
	local path = folder .. "/" .. name
	if append and appendfile then appendfile(path, text) else writefile(path, text) end
	return path
end

local function write_file(name, text, append)
	if not writefile then return nil, "this executor has no writefile" end
	local order = active_folder and { active_folder } or { cfg.folder, cfg.folder_fallback }
	local last_err = "unknown error"
	for _, folder in ipairs(order) do
		local ok, res = pcall(try_write, folder, name, text, append)
		if ok then active_folder = folder return res end
		last_err = tostring(res)
	end
	return nil, last_err
end

-- ===================== UI (built first) =====================
local C = {
	bg = Color3.fromRGB(15, 15, 22), panel = Color3.fromRGB(26, 26, 38), off = Color3.fromRGB(58, 58, 76),
	accent = Color3.fromRGB(124, 92, 255), accent2 = Color3.fromRGB(64, 170, 255), orange = Color3.fromRGB(255, 170, 70),
	red = Color3.fromRGB(200, 70, 90), text = Color3.fromRGB(235, 235, 245), dim = Color3.fromRGB(150, 150, 172),
}

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function corner(o, r) return new("UICorner", { CornerRadius = UDim.new(0, r) }, o) end

local gui = Instance.new("ScreenGui")
gui.Name = "RS_" .. tostring(math.random(100000, 999999))
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local parent_name = "none"
local function try_parent(name, getter)
	if parent_name ~= "none" then return end
	local ok = pcall(function() gui.Parent = getter() end)
	if ok and gui.Parent then parent_name = name end
end
if syn and syn.protect_gui then pcall(syn.protect_gui, gui) end
try_parent("gethui", function() return gethui() end)
try_parent("CoreGui", function() return game:GetService("CoreGui") end)
try_parent("PlayerGui", function() return player:WaitForChild("PlayerGui", 5) end)
print("[RemoteSpy] UI parent: " .. parent_name)

local W, H = 640, 450
local main = new("Frame", { Size = UDim2.fromOffset(W, H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = C.bg, Active = true }, gui)
corner(main, 14)
new("UIStroke", { Color = C.accent, Thickness = 1.5, Transparency = 0.3 }, main)
local scale = new("UIScale", {}, main)
local cam = workspace.CurrentCamera
if cam then scale.Scale = math.clamp(math.min(cam.ViewportSize.X / (W + 40), cam.ViewportSize.Y / (H + 40)), 0.55, 1) end

local top = new("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = C.panel }, main)
corner(top, 14)
local title = new("TextLabel", { BackgroundTransparency = 1, Text = "REMOTE SPY  •  0 calls", Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -110, 1, 0) }, top)
local btn_min = new("TextButton", { Text = "-", Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = C.text, BackgroundColor3 = C.off, Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -72, 0, 7) }, top)
corner(btn_min, 8)
local btn_close = new("TextButton", { Text = "X", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = C.text, BackgroundColor3 = C.red, Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -38, 0, 7) }, top)
corner(btn_close, 8)

local dragging, drag_start, start_pos = false, nil, nil
track(top.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		dragging, drag_start, start_pos = true, i.Position, main.Position
	end
end))
track(UserInputService.InputChanged:Connect(function(i)
	if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local d = (i.Position - drag_start) / scale.Scale
		main.Position = UDim2.new(start_pos.X.Scale, start_pos.X.Offset + d.X, start_pos.Y.Scale, start_pos.Y.Offset + d.Y)
	end
end))
track(UserInputService.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
end))

local body = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -42), Position = UDim2.fromOffset(0, 42), ClipsDescendants = true }, main)

local tab_bar = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -20, 0, 28), Position = UDim2.fromOffset(10, 6) }, body)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, tab_bar)
local function make_tab(text, order)
	local b = new("TextButton", { Text = text, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = C.off, Size = UDim2.fromOffset(90, 28), LayoutOrder = order, AutoButtonColor = false }, tab_bar)
	corner(b, 8)
	return b
end
local tab_spy, tab_scan = make_tab("Spy", 1), make_tab("Scan", 2)
local spy_page = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -80), Position = UDim2.fromOffset(0, 36) }, body)
local scan_page = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -80), Position = UDim2.fromOffset(0, 36), Visible = false }, body)
local function show_tab(which)
	spy_page.Visible = which == "spy"
	scan_page.Visible = which == "scan"
	tab_spy.BackgroundColor3 = which == "spy" and C.accent or C.off
	tab_scan.BackgroundColor3 = which == "scan" and C.accent or C.off
end
tab_spy.Activated:Connect(function() show_tab("spy") end)
tab_scan.Activated:Connect(function() show_tab("scan") end)
show_tab("spy")

local list_frame = new("ScrollingFrame", { Size = UDim2.new(0, 220, 1, -82), Position = UDim2.fromOffset(10, 8), BackgroundColor3 = C.panel, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, spy_page)
corner(list_frame, 8)
new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, list_frame)
new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }, list_frame)

local code_frame = new("ScrollingFrame", { Size = UDim2.new(1, -250, 1, -82), Position = UDim2.fromOffset(238, 8), BackgroundColor3 = C.panel, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, spy_page)
corner(code_frame, 8)
new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 6) }, code_frame)
local code_box = new("TextBox", { BackgroundTransparency = 1, Text = "Click anything in the game. Calls appear on the left; click one to see its code.", Font = Enum.Font.Code, TextSize = 13, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, MultiLine = true, ClearTextOnFocus = false, TextEditable = false, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, code_frame)

local toolbar = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -20, 0, 66), Position = UDim2.new(0, 10, 1, -70) }, spy_page)
new("UIGridLayout", { CellSize = UDim2.fromOffset(71, 30), CellPadding = UDim2.fromOffset(5, 6), SortOrder = Enum.SortOrder.LayoutOrder }, toolbar)
local status = new("TextLabel", { BackgroundTransparency = 1, Text = "", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.dim, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.new(1, -20, 0, 34), Position = UDim2.new(0, 10, 1, -40) }, body)
local function set_status(text, color) status.Text = tostring(text) status.TextColor3 = color or C.dim end

local function toolbar_button(text, order, color)
	local b = new("TextButton", { Text = text, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = color or C.off, Size = UDim2.fromOffset(71, 32), LayoutOrder = order, AutoButtonColor = true }, toolbar)
	corner(b, 8)
	return b
end
local b_pause = toolbar_button("Pause", 1)
local b_copy = toolbar_button("Copy code", 2, C.accent)
local b_path = toolbar_button("Copy path", 3, C.accent)
local b_ignore = toolbar_button("Hide remote", 4)
local b_clear = toolbar_button("Clear", 5, C.red)
local b_exec = toolbar_button("Exec calls", 6)
local b_ret = toolbar_button("Returns", 7)
local b_scroll = toolbar_button("Autoscroll", 8, C.accent)
local b_save = toolbar_button("Save call", 9, C.accent2)
local b_all = toolbar_button("Export all", 10, C.accent2)
local b_auto = toolbar_button("Auto-save", 11)

-- floating toggle (always visible) + hotkey + minimize
local fab = new("TextButton", { Text = "SPY", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = C.accent, Size = UDim2.fromOffset(46, 46), Position = UDim2.new(0, 14, 0.5, 30), ZIndex = 10 }, gui)
corner(fab, 23)
new("UIStroke", { Color = C.accent2, Thickness = 2 }, fab)
fab.Activated:Connect(function() main.Visible = not main.Visible end)
track(UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == cfg.menu_key then main.Visible = not main.Visible end
end))
local minimized = false
btn_min.Activated:Connect(function()
	minimized = not minimized
	body.Visible = not minimized
	main.Size = UDim2.fromOffset(W, minimized and 42 or H)
end)

-- ===================== state, rows, hook =====================
local entries, queue, ignored = {}, {}, {}
local selected, total, next_id = nil, 0, 0
local spy_old, hooked = nil, false

local function paint_toggle(b, on) b.BackgroundColor3 = on and C.accent or C.off end
paint_toggle(b_pause, false) paint_toggle(b_exec, flags.show_exec) paint_toggle(b_ret, flags.capture_returns) paint_toggle(b_scroll, flags.autoscroll) paint_toggle(b_auto, false)

local function select_entry(e)
	selected = e
	for _, x in ipairs(entries) do if x.row then x.row.BackgroundColor3 = (x == e) and C.accent or C.bg end end
	code_box.Text = build_code(e)
	code_frame.CanvasPosition = Vector2.new(0, 0)
end

local function add_row(e)
	next_id = next_id + 1
	e.id = next_id
	local is_func = e.remote.ClassName == "RemoteFunction"
	local tag = is_func and "[F] " or "[E] "
	local row = new("TextButton", { Text = tag .. e.remote.Name, Font = Enum.Font.Code, TextSize = 12, TextColor3 = e.ours and C.dim or (is_func and C.orange or C.accent2), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, BackgroundColor3 = C.bg, Size = UDim2.new(1, 0, 0, 24), LayoutOrder = e.id, AutoButtonColor = true }, list_frame)
	corner(row, 6)
	new("UIPadding", { PaddingLeft = UDim.new(0, 6) }, row)
	e.row = row
	row.Activated:Connect(function() select_entry(e) end)
	entries[#entries + 1] = e
	while #entries > cfg.max_entries do
		local old = table.remove(entries, 1)
		if old.row then old.row:Destroy() end
		if selected == old then selected = nil end
	end
	if flags.autoscroll then list_frame.CanvasPosition = Vector2.new(0, 1e6) end
end

local function install_hook()
	if hooked then return true end
	if not (hookmetamethod and getnamecallmethod) then return false end
	local fn = function(self, ...)
		local method = getnamecallmethod()
		if alive and not flags.paused and typeof(self) == "Instance"
			and (method == "FireServer" or method == "fireServer" or method == "InvokeServer" or method == "invokeServer") then
			local cn = self.ClassName
			if cn == "RemoteEvent" or cn == "RemoteFunction" or cn == "UnreliableRemoteEvent" then
				local ours = checkcaller and checkcaller() or false
				if (flags.show_exec or not ours) and #queue < cfg.max_queue then
					local entry = { t = os.clock(), remote = self, method = method, args = table.pack(...), ours = ours }
					queue[#queue + 1] = entry
					if flags.capture_returns and (method == "InvokeServer" or method == "invokeServer") then
						local r = table.pack(spy_old(self, ...)) -- same call, same args; results are handed back unchanged
						entry.ret = r
						if selected == entry then entry.dirty = true end
						return table.unpack(r, 1, r.n)
					end
				end
			end
		end
		return spy_old(self, ...)
	end
	spy_old = hookmetamethod(game, "__namecall", newcclosure and newcclosure(fn) or fn)
	hooked = true
	return true
end

-- auto-save: every shown call is appended to one session file
local session = { name = nil, header = "", pending = {}, all = {}, last = 0 }
local function session_add(e)
	local blk = block_of(e) .. "\n\n"
	session.pending[#session.pending + 1] = blk
	session.all[#session.all + 1] = blk
end
local function flush_session(force)
	if not session.name or #session.pending == 0 then return end
	if not force and os.clock() - session.last < 1 then return end
	session.last = os.clock()
	local path, err
	if appendfile then
		path, err = write_file(session.name, table.concat(session.pending), true)
	else
		path, err = write_file(session.name, session.header .. table.concat(session.all), false)
	end
	session.pending = {}
	if not path then set_status("Auto-save failed: " .. tostring(err), C.red) end
end

-- turn queued calls into rows outside the hook, a few per frame
local start_clock = os.clock()
track(RunService.Heartbeat:Connect(function()
	local n = 0
	while #queue > 0 and n < cfg.per_frame do
		local e = table.remove(queue, 1)
		n = n + 1
		e.t = e.t - start_clock
		if not ignored[e.remote.Name] then
			total = total + 1
			local ok, err = pcall(add_row, e)
			if not ok then set_status("row error: " .. tostring(err), C.red)
			elseif flags.autosave then session_add(e) end
		end
	end
	if n > 0 then title.Text = string.format("REMOTE SPY  •  %d calls", total) end
	flush_session(false)
	if selected and selected.dirty and selected.ret then
		selected.dirty = false
		code_box.Text = build_code(selected)
	end
end))

-- ===================== buttons =====================
local function copy_text(text, what)
	if setclipboard then
		local ok = pcall(setclipboard, text)
		set_status(ok and ("Copied " .. what .. ".") or "setclipboard failed.", ok and C.accent2 or C.red)
	else
		set_status("This executor has no setclipboard; select the text in the code box instead.", C.red)
	end
end

b_pause.Activated:Connect(function()
	flags.paused = not flags.paused
	b_pause.Text = flags.paused and "Resume" or "Pause"
	paint_toggle(b_pause, flags.paused)
	set_status(flags.paused and "Paused: new calls are not recorded (they still go through normally)." or "Recording.")
end)
b_copy.Activated:Connect(function()
	if selected then copy_text(build_code(selected), "code") else set_status("Select a call first.", C.red) end
end)
b_path.Activated:Connect(function()
	if selected then copy_text(path_of(selected.remote), "remote path") else set_status("Select a call first.", C.red) end
end)
b_ignore.Activated:Connect(function()
	if not selected then set_status("Select a call first.", C.red) return end
	local name = selected.remote.Name
	ignored[name] = true
	for i = #entries, 1, -1 do
		if entries[i].remote.Name == name then
			if entries[i].row then entries[i].row:Destroy() end
			table.remove(entries, i)
		end
	end
	selected = nil
	code_box.Text = "Hidden remote: " .. name .. " (it is only hidden from this list, calls are untouched)."
	set_status("Hiding '" .. name .. "'. Press Clear to un-hide everything.")
end)
b_clear.Activated:Connect(function()
	for _, e in ipairs(entries) do if e.row then e.row:Destroy() end end
	entries, queue, ignored, selected, total = {}, {}, {}, nil, 0
	title.Text = "REMOTE SPY  •  0 calls"
	code_box.Text = "Cleared."
	set_status("Cleared (hidden remotes are visible again).")
end)
b_exec.Activated:Connect(function()
	flags.show_exec = not flags.show_exec
	paint_toggle(b_exec, flags.show_exec)
	set_status(flags.show_exec and "Also showing calls made by executor scripts (grey)." or "Showing only calls made by the game.")
end)
b_ret.Activated:Connect(function()
	flags.capture_returns = not flags.capture_returns
	paint_toggle(b_ret, flags.capture_returns)
	set_status(flags.capture_returns and "Capturing InvokeServer replies for new calls (the call is forwarded and its result returned unchanged)." or "Not capturing replies.")
end)
b_scroll.Activated:Connect(function()
	flags.autoscroll = not flags.autoscroll
	paint_toggle(b_scroll, flags.autoscroll)
end)

b_save.Activated:Connect(function()
	if not selected then set_status("Select a call first.", C.red) return end
	local name = string.format("Call_%s_%s.lua", safe_name(selected.remote.Name), os.date("%Y%m%d_%H%M%S"))
	local path, err = write_file(name, build_code(selected) .. "\n", false)
	if path then set_status("Saved: " .. path .. "  (inside your executor's workspace folder)", C.accent2)
	else set_status("Save failed: " .. tostring(err), C.red) end
end)
b_all.Activated:Connect(function()
	if #entries == 0 then set_status("Nothing to export yet.", C.red) return end
	local parts = { string.format("-- Remote Spy export | PlaceId %d | %s | %d calls\n", game.PlaceId, os.date("%Y-%m-%d %H:%M:%S"), #entries) }
	for _, e in ipairs(entries) do parts[#parts + 1] = block_of(e) .. "\n" end
	local name = string.format("RemoteSpy_%d_%s.lua", game.PlaceId, os.date("%Y%m%d_%H%M%S"))
	local path, err = write_file(name, table.concat(parts, "\n"), false)
	if path then set_status(string.format("Exported %d calls: %s", #entries, path), C.accent2)
	else set_status("Export failed: " .. tostring(err), C.red) end
end)
b_auto.Activated:Connect(function()
	if not flags.autosave then
		session.name = string.format("Session_%d_%s.lua", game.PlaceId, os.date("%Y%m%d_%H%M%S"))
		session.header = string.format("-- Remote Spy session | PlaceId %d | started %s\n\n", game.PlaceId, os.date("%Y-%m-%d %H:%M:%S"))
		session.pending, session.all = {}, {}
		local path, err = write_file(session.name, session.header, false)
		if not path then set_status("Auto-save failed: " .. tostring(err), C.red) return end
		flags.autosave = true
		paint_toggle(b_auto, true)
		set_status("Auto-save ON: new calls are appended to " .. path)
	else
		flush_session(true)
		flags.autosave = false
		paint_toggle(b_auto, false)
		set_status("Auto-save OFF. File kept: " .. tostring(session.name))
	end
end)

-- ===================== scan tab: NPCs, mobs, quests, islands, chests =====================
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local results, result_keys, sel_res, scanning = {}, {}, nil, false
local auto_npc = false
local CAT_COLOR = {
	NPC = C.accent2, Prompt = C.dim, Island = C.orange, Location = C.orange, Unloaded = C.dim,
	Chest = Color3.fromRGB(255, 215, 90), Mob = Color3.fromRGB(255, 110, 110), Spawn = Color3.fromRGB(255, 160, 160),
	Quest = Color3.fromRGB(120, 230, 160),
}
local KINDS = {
	npc = { NPC = true, Prompt = true }, mobs = { Mob = true, Spawn = true }, quests = { Quest = true },
	islands = { Island = true, Location = true, Unloaded = true }, chests = { Chest = true },
}
local ACCUM = { NPC = true, Prompt = true } -- NPC results are merged across scans so other islands add up as you travel

-- quest-giver dialogue keys found in ReplicatedStorage.DialoguesList [dump]
local QUEST_GIVER_KEYS = {
	"BanditQuestGiver", "AdventureQuestGiver", "PirateAdventureQuestGiver", "DesertQuestGiver", "SnowQuestGiver",
	"MarineQuestGiver", "SkyQuestGiver", "PrisonerQuestGiver", "MagmaQuestGiver", "ImpelQuestGiver",
	"ColosseumQuestGiver", "FreezeburgQuestGiver", "StarterHunterQuestGiver", "Bartilo", "PlayerHunter", "Citizen",
}
local giver_norm = {}
local function norm(s) return (tostring(s):lower():gsub("[^%a%d]", "")) end
for _, k in ipairs(QUEST_GIVER_KEYS) do giver_norm[#giver_norm + 1] = { norm(k), k } end
local function giver_hint(name)
	local n = norm(name)
	for _, g in ipairs(giver_norm) do
		if n:find(g[1], 1, true) then return g[2] end
	end
	if n:find("quest", 1, true) then return "name contains 'quest'" end
	return nil
end

local function pos_of(inst)
	if inst:IsA("BasePart") then return inst.Position end
	if inst:IsA("Model") then
		local ok, cf = pcall(function() return inst:GetPivot() end)
		if ok then return cf.Position end
	end
	local part = inst:FindFirstChildWhichIsA("BasePart", true)
	return part and part.Position or nil
end

local function player_pos()
	local c = player.Character
	local r = c and c:FindFirstChild("HumanoidRootPart")
	return r and r.Position or nil
end

local function dist_to(pos)
	local o = player_pos()
	if o and pos then return (pos - o).Magnitude end
	return nil
end

local function attr_string(inst)
	local parts = {}
	for k, v in pairs(inst:GetAttributes()) do parts[#parts + 1] = k .. "=" .. tostring(v) end
	table.sort(parts)
	return table.concat(parts, ", ")
end

local function result_key(cat, name, pos)
	if pos then
		return string.format("%s|%s|%d,%d,%d", cat, name, math.floor(pos.X + 0.5), math.floor(pos.Y + 0.5), math.floor(pos.Z + 0.5))
	end
	return cat .. "|" .. name
end

local function push(r)
	local k = result_key(r.cat, r.name, r.pos)
	if result_keys[k] then return false end
	result_keys[k] = true
	results[#results + 1] = r
	return true
end

local function add_result(cat, inst, info)
	info = info or ""
	if cat == "NPC" or cat == "Prompt" then
		local g = giver_hint(inst.Name)
		if g then info = info .. " | quest giver? (" .. g .. ")" end
	end
	local req
	if cat == "Spawn" or cat == "Mob" then req = tonumber(inst.Name:match("%[Lv%. (%d+)%]")) end
	return push({ cat = cat, name = inst.Name, pos = pos_of(inst), path = path_of(inst), class = inst.ClassName, info = info, req = req })
end

local function scan_npcs_light()
	local added = 0
	local npcs = workspace:FindFirstChild("NPCs")
	if npcs then
		for _, n in ipairs(npcs:GetChildren()) do
			if add_result("NPC", n, "Workspace.NPCs") then added = added + 1 end
		end
	end
	return added
end

local function scan_npcs()
	scan_npcs_light()
	local seen = {}
	local enemies_f, chars_f = workspace:FindFirstChild("Enemies"), workspace:FindFirstChild("Characters")
	local counter, prompts = 0, 0
	for _, d in ipairs(workspace:GetDescendants()) do
		counter = counter + 1
		if counter % 2000 == 0 then task.wait() end
		if d:IsA("Humanoid") then
			local m = d.Parent
			if m and m:IsA("Model") and not seen[m]
				and not (enemies_f and m:IsDescendantOf(enemies_f))
				and not (chars_f and m:IsDescendantOf(chars_f))
				and not Players:GetPlayerFromCharacter(m) then
				seen[m] = true
				add_result("NPC", m, "humanoid model outside Enemies/Characters")
			end
		elseif d:IsA("ProximityPrompt") and d.ActionText ~= "" and d.Parent and prompts < 300 then
			prompts = prompts + 1
			add_result("Prompt", d.Parent, string.format("Action=%q Object=%q", d.ActionText, d.ObjectText))
		end
	end
end

local function scan_mobs()
	local enemies_f = workspace:FindFirstChild("Enemies")
	if enemies_f then
		for _, m in ipairs(enemies_f:GetChildren()) do
			local hum = m:FindFirstChildOfClass("Humanoid")
			add_result("Mob", m, hum and string.format("alive now, HP %.0f/%.0f", hum.Health, hum.MaxHealth) or "no humanoid")
		end
	end
	local origin = workspace:FindFirstChild("_WorldOrigin")
	local spawns = origin and origin:FindFirstChild("EnemySpawns")
	if spawns then
		for _, sp in ipairs(spawns:GetChildren()) do add_result("Spawn", sp, attr_string(sp)) end
	end
end

local function scan_quests()
	local mods = ReplicatedStorage:FindFirstChild("Modules")
	local sources = {}
	local q1 = mods and mods:FindFirstChild("Quests")
	if q1 and q1:IsA("ModuleScript") then sources[#sources + 1] = { "ReplicatedStorage.Modules.Quests", q1 } end
	local q2 = ReplicatedStorage:FindFirstChild("QuestData")
	if q2 and q2:IsA("ModuleScript") then sources[#sources + 1] = { "ReplicatedStorage.QuestData", q2 } end
	for _, src in ipairs(sources) do
		local ok, data = pcall(require, src[2])
		if ok and type(data) == "table" then
			for quest_name, list in pairs(data) do
				if type(list) == "table" then
					for index, entry in ipairs(list) do
						if type(entry) == "table" and entry.LevelReq then
							local tasks, enemies_list = {}, {}
							for en, cnt in pairs(entry.Task or {}) do
								tasks[#tasks + 1] = en .. " x" .. tostring(cnt)
								enemies_list[#enemies_list + 1] = en
							end
							local reward = entry.Reward or {}
							push({
								cat = "Quest", req = tonumber(entry.LevelReq) or 0, enemies = enemies_list, class = "quest entry",
								name = string.format("Lv%s %s #%d", tostring(entry.LevelReq), tostring(quest_name), index),
								path = src[1] .. "." .. tostring(quest_name) .. "[" .. index .. "]",
								info = string.format("Name=%s | Task: %s | Beli=%s Exp=%s", tostring(entry.Name), table.concat(tasks, ", "), tostring(reward.Beli), tostring(reward.Exp)),
							})
						end
					end
				end
			end
		end
	end
end

local function scan_islands()
	local map = workspace:FindFirstChild("Map")
	if map then for _, c in ipairs(map:GetChildren()) do add_result("Island", c, "Workspace.Map") end end
	local origin = workspace:FindFirstChild("_WorldOrigin")
	local loc = origin and origin:FindFirstChild("Locations")
	if loc then for _, c in ipairs(loc:GetChildren()) do add_result("Location", c, "_WorldOrigin.Locations") end end
	local unl = workspace:FindFirstChild("Unloaded")
	if unl then for _, c in ipairs(unl:GetChildren()) do add_result("Unloaded", c, "Workspace.Unloaded (map streamed out)") end end
end

local function scan_chests()
	local f = workspace:FindFirstChild("Chests")
	if f then for _, c in ipairs(f:GetChildren()) do add_result("Chest", c, "Workspace.Chests") end end
end

-- scan page UI
local scan_bar = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -20, 0, 66), Position = UDim2.fromOffset(10, 8) }, scan_page)
new("UIGridLayout", { CellSize = UDim2.fromOffset(82, 30), CellPadding = UDim2.fromOffset(5, 5), SortOrder = Enum.SortOrder.LayoutOrder }, scan_bar)
local function scan_button(text, order, color)
	local b = new("TextButton", { Text = text, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = color or C.off, LayoutOrder = order, AutoButtonColor = true }, scan_bar)
	corner(b, 8)
	return b
end
local s_npc = scan_button("Scan NPCs", 1, C.accent)
local s_mobs = scan_button("Scan mobs", 2, C.accent)
local s_quest = scan_button("Scan quests", 3, C.accent)
local s_isl = scan_button("Scan islands", 4, C.accent)
local s_chest = scan_button("Scan chests", 5, C.accent)
local s_all = scan_button("Scan all", 6, C.accent2)
local s_auto = scan_button("Auto NPC", 7)
local s_copy = scan_button("Copy pos", 8)
local s_save = scan_button("Save scan", 9, C.accent2)
local s_clear = scan_button("Clear", 10, C.red)

local res_list = new("ScrollingFrame", { Size = UDim2.new(0, 220, 1, -88), Position = UDim2.fromOffset(10, 80), BackgroundColor3 = C.panel, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, scan_page)
corner(res_list, 8)
new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, res_list)
new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }, res_list)
local res_detail = new("ScrollingFrame", { Size = UDim2.new(1, -250, 1, -88), Position = UDim2.fromOffset(238, 80), BackgroundColor3 = C.panel, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, scan_page)
corner(res_detail, 8)
new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 6) }, res_detail)
local INTRO = "Scan NPCs / mobs / quests / islands / chests. Results are sorted by distance from you (quests by level).\nOnly objects the game has loaded around you can be found: NPCs on other islands appear once you are near them.\nTurn on Auto NPC and travel: new NPCs are added to the list every few seconds."
local res_text = new("TextBox", { BackgroundTransparency = 1, Text = INTRO, Font = Enum.Font.Code, TextSize = 13, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, MultiLine = true, ClearTextOnFocus = false, TextEditable = false, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, res_detail)

local function detail_of(r)
	local lines = {
		"Name: " .. r.name,
		"Category: " .. r.cat,
		"Class: " .. tostring(r.class),
		"Path: " .. tostring(r.path),
		"Position: " .. (r.pos and to_code(r.pos, 0, {}, 0) or "none"),
	}
	local d = dist_to(r.pos)
	if d then lines[#lines + 1] = string.format("Distance: %.1f studs", d) end
	lines[#lines + 1] = "Info: " .. r.info
	if r.cat == "Quest" and r.enemies then
		lines[#lines + 1] = "\nWhere to fight:"
		for _, en in ipairs(r.enemies) do
			local prefix, count, best, best_d = en .. " [", 0, nil, nil
			for _, o in ipairs(results) do
				if o.cat == "Spawn" and o.name:sub(1, #prefix) == prefix then
					count = count + 1
					local od = dist_to(o.pos) or 0
					if not best or od < best_d then best, best_d = o, od end
				end
			end
			if count > 0 then
				lines[#lines + 1] = string.format("  %s: %d spawns, nearest %s", en, count, best.pos and to_code(best.pos, 0, {}, 0) or "?")
			else
				lines[#lines + 1] = "  " .. en .. ": no spawn scanned yet (press Scan mobs)"
			end
		end
	end
	return table.concat(lines, "\n")
end

local function render_results()
	for _, c in ipairs(res_list:GetChildren()) do
		if c:IsA("TextButton") then c:Destroy() end
	end
	local origin = player_pos()
	table.sort(results, function(a, b)
		local da = origin and a.pos and (a.pos - origin).Magnitude or nil
		local db = origin and b.pos and (b.pos - origin).Magnitude or nil
		if da and db then
			if da ~= db then return da < db end
			return a.name < b.name
		end
		if da then return true end
		if db then return false end
		local ra, rb = a.req or 1e9, b.req or 1e9
		if ra ~= rb then return ra < rb end
		return a.name < b.name
	end)
	for i, r in ipairs(results) do
		if i > 600 then break end
		local d = dist_to(r.pos)
		local row = new("TextButton", { Text = string.format("[%s] %s  %s", r.cat, r.name, d and (math.floor(d) .. "m") or ""), Font = Enum.Font.Code, TextSize = 12, TextColor3 = CAT_COLOR[r.cat] or C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, BackgroundColor3 = C.bg, Size = UDim2.new(1, 0, 0, 24), LayoutOrder = i, AutoButtonColor = true }, res_list)
		corner(row, 6)
		new("UIPadding", { PaddingLeft = UDim.new(0, 6) }, row)
		row.Activated:Connect(function()
			sel_res = r
			for _, c in ipairs(res_list:GetChildren()) do
				if c:IsA("TextButton") then c.BackgroundColor3 = C.bg end
			end
			row.BackgroundColor3 = C.accent
			res_text.Text = detail_of(r)
			res_detail.CanvasPosition = Vector2.new(0, 0)
		end)
	end
end

local function count_summary()
	local counts, order = {}, {}
	for _, r in ipairs(results) do
		if not counts[r.cat] then counts[r.cat] = 0 order[#order + 1] = r.cat end
		counts[r.cat] = counts[r.cat] + 1
	end
	local parts = {}
	for _, c in ipairs(order) do parts[#parts + 1] = c .. " " .. counts[c] end
	return #parts > 0 and table.concat(parts, " | ") or "nothing found"
end

local function run_scan(kind)
	if scanning then set_status("A scan is already running...", C.red) return end
	scanning = true
	set_status("Scanning...")
	task.spawn(function()
		local keep = {}
		result_keys = {}
		for _, r in ipairs(results) do
			if ACCUM[r.cat] or (kind ~= "all" and not KINDS[kind][r.cat]) then
				keep[#keep + 1] = r
				result_keys[result_key(r.cat, r.name, r.pos)] = true
			end
		end
		results = keep
		local ok, err = pcall(function()
			if kind == "npc" or kind == "all" then scan_npcs() end
			if kind == "mobs" or kind == "all" then scan_mobs() end
			if kind == "quests" or kind == "all" then scan_quests() end
			if kind == "islands" or kind == "all" then scan_islands() end
			if kind == "chests" or kind == "all" then scan_chests() end
		end)
		scanning = false
		sel_res = nil
		if not ok then set_status("Scan error: " .. tostring(err), C.red) return end
		render_results()
		res_text.Text = "Click a result to see its name, path, position and (for quests) where to fight."
		set_status("Scan done: " .. count_summary(), C.accent2)
	end)
end

s_npc.Activated:Connect(function() run_scan("npc") end)
s_mobs.Activated:Connect(function() run_scan("mobs") end)
s_quest.Activated:Connect(function() run_scan("quests") end)
s_isl.Activated:Connect(function() run_scan("islands") end)
s_chest.Activated:Connect(function() run_scan("chests") end)
s_all.Activated:Connect(function() run_scan("all") end)
s_auto.Activated:Connect(function()
	auto_npc = not auto_npc
	paint_toggle(s_auto, auto_npc)
	set_status(auto_npc and "Auto NPC ON: checking Workspace.NPCs every 4s. Travel to other islands to collect their NPCs." or "Auto NPC OFF.")
end)
s_copy.Activated:Connect(function()
	if sel_res and sel_res.pos then copy_text(to_code(sel_res.pos, 0, {}, 0), "position")
	else set_status("Select a result that has a position first.", C.red) end
end)
s_clear.Activated:Connect(function()
	results, result_keys, sel_res = {}, {}, nil
	render_results()
	res_text.Text = INTRO
	set_status("Scan results cleared.")
end)
s_save.Activated:Connect(function()
	if #results == 0 then set_status("Nothing to save: run a scan first.", C.red) return end
	local lines = { string.format("-- Scan | PlaceId %d | %s | %s", game.PlaceId, os.date("%Y-%m-%d %H:%M:%S"), count_summary()) }
	for _, r in ipairs(results) do
		lines[#lines + 1] = string.format("[%s] %s | %s | %s | %s", r.cat, r.name, r.pos and to_code(r.pos, 0, {}, 0) or "no position", tostring(r.path), r.info)
	end
	-- enemy summary: one line per mob type with spawn count and the nearest spawn
	local groups, order = {}, {}
	for _, r in ipairs(results) do
		if r.cat == "Spawn" then
			local g = groups[r.name]
			if not g then g = { n = 0, first = r.pos } groups[r.name] = g order[#order + 1] = r.name end
			g.n = g.n + 1
		end
	end
	if #order > 0 then
		table.sort(order, function(a, b)
			local la, lb = tonumber(a:match("%[Lv%. (%d+)%]")) or 0, tonumber(b:match("%[Lv%. (%d+)%]")) or 0
			if la ~= lb then return la < lb end
			return a < b
		end)
		lines[#lines + 1] = "\n-- ENEMY SPAWN SUMMARY (by level): name | spawns | first position"
		for _, name in ipairs(order) do
			local g = groups[name]
			lines[#lines + 1] = string.format("%s | %d | %s", name, g.n, g.first and to_code(g.first, 0, {}, 0) or "no position")
		end
	end
	local name = string.format("Scan_%d_%s.txt", game.PlaceId, os.date("%Y%m%d_%H%M%S"))
	local path, err = write_file(name, table.concat(lines, "\n"), false)
	if path then set_status(string.format("Saved %d results: %s", #results, path), C.accent2)
	else set_status("Save failed: " .. tostring(err), C.red) end
end)

task.spawn(function()
	while alive do
		task.wait(4)
		if auto_npc and not scanning then
			local ok, added = pcall(scan_npcs_light)
			if ok and added and added > 0 then
				render_results()
				set_status(string.format("Auto NPC: +%d new NPC (total results %d).", added, #results), C.accent2)
			end
		end
	end
end)

local function stop()
	if not alive then return end
	pcall(flush_session, true)
	alive = false
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	pcall(function() gui:Destroy() end)
end
btn_close.Activated:Connect(stop)
env.RemoteSpy = { stop = stop } -- the namecall hook stays installed but passes everything through once stopped

local ok, res = pcall(install_hook)
if ok and res then
	set_status("Recording. Click around in the game; calls show up on the left. (UI parent: " .. parent_name .. ")", C.accent2)
elseif ok then
	set_status("This executor lacks hookmetamethod/getnamecallmethod, so the spy cannot hook remotes.", C.red)
else
	set_status("Hook error: " .. tostring(res), C.red)
end
