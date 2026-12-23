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
-- Generic scanner (no game-specific folder names): everything is discovered from names, classes, prompts, attributes and sizes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local results, result_keys, sel_res, scanning = {}, {}, nil, false
local auto_npc = false
local CAT_COLOR = {
	NPC = C.accent2, Prompt = C.dim, Island = C.orange, Location = C.orange, Unloaded = C.dim,
	Chest = Color3.fromRGB(255, 215, 90), Mob = Color3.fromRGB(255, 110, 110), Spawn = Color3.fromRGB(255, 160, 160),
	Quest = Color3.fromRGB(120, 230, 160), Gui = Color3.fromRGB(150, 190, 255),
}
local KINDS = {
	npc = { NPC = true, Prompt = true }, mobs = { Mob = true, Spawn = true }, quests = { Quest = true },
	islands = { Island = true, Location = true, Unloaded = true }, chests = { Chest = true }, gui = { Gui = true },
}
-- kept across scans: NPCs and islands stream in as you travel, so results from earlier scans must survive a new scan
local ACCUM = { NPC = true, Prompt = true, Island = true, Location = true }

local function norm(s) return (tostring(s):lower():gsub("[^%a%d]", "")) end
local function has_word(s, words)
	s = tostring(s):lower()
	for _, w in ipairs(words) do
		if s:find(w, 1, true) then return w end
	end
	return nil
end

local NPC_WORDS = { "npc", "quest", "giver", "dealer", "shop", "merchant", "vendor", "trader", "seller", "guide", "trainer", "banker", "blacksmith",
	"innkeeper", "villager", "citizen", "clerk", "keeper", "teacher", "chef", "doctor", "elder", "mission", "bounty", "recruiter", "master" }
local MOB_WORDS = { "enem", "mob", "monster", "hostile", "creep", "zombie", "minion", "boss", "wild" }
local QUEST_WORDS = { "quest", "mission", "task", "bounty", "giver", "contract", "request", "job" }
local TALK_WORDS = { "talk", "speak", "chat", "quest", "mission", "shop", "buy", "sell", "trade", "interact", "accept", "dialog", "hello", "greet" }

local function pos_of(inst)
	if inst:IsA("BasePart") then return inst.Position end
	if inst:IsA("Model") then
		local hrp = inst:FindFirstChild("HumanoidRootPart")
		if hrp and hrp:IsA("BasePart") then return hrp.Position end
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

-- the readable name of a thing: display attributes / name value objects / Humanoid.DisplayName / sign text, else the instance name
local NAME_ATTRS = { "DisplayName", "Display", "Title", "IslandName", "ZoneName", "LocationName", "RegionName", "AreaName", "NpcName", "NPCName", "Label" }
local function display_name_of(inst)
	for _, a in ipairs(NAME_ATTRS) do
		local v = inst:GetAttribute(a)
		if type(v) == "string" and v ~= "" then return v, "attribute " .. a end
	end
	for _, c in ipairs(inst:GetChildren()) do
		if c:IsA("StringValue") and c.Value ~= "" then
			local ln = c.Name:lower()
			if ln == "name" or ln == "displayname" or ln == "title" then return c.Value, "StringValue " .. c.Name end
		end
	end
	local hum = inst:IsA("Model") and inst:FindFirstChildOfClass("Humanoid")
	if hum and hum.DisplayName ~= "" and hum.DisplayName ~= inst.Name then return hum.DisplayName, "Humanoid.DisplayName" end
	local bb = inst:FindFirstChildWhichIsA("BillboardGui", true)
	if bb then
		local tl = bb:FindFirstChildWhichIsA("TextLabel", true)
		if tl and tl.Text ~= "" and #tl.Text <= 40 then return tl.Text, "sign text" end
	end
	return inst.Name, nil
end

local function is_player_char(m)
	return Players:GetPlayerFromCharacter(m) ~= nil
end

local function in_mobish_container(inst)
	local cur = inst.Parent
	local depth = 0
	while cur and cur ~= workspace and depth < 8 do
		if has_word(cur.Name, MOB_WORDS) then return cur.Name end
		cur = cur.Parent
		depth = depth + 1
	end
	return nil
end

local function mob_base_name(name)
	local n = (name:gsub("%s*%b[]", ""):gsub("%s*%b()", ""):gsub("%s*[Ll][Vv]%.?%s*%d+", ""):gsub("%s*[Ss]pawner?$", ""):gsub("%s*%d+$", ""))
	n = (n:gsub("^%s+", ""):gsub("%s+$", ""))
	if n == "" then return name end
	return n
end

local function add_result(cat, inst, info, opts)
	info = info or ""
	opts = opts or {}
	local req
	if cat == "Spawn" or cat == "Mob" then req = tonumber(inst.Name:match("[Ll][Vv]%.?%s*(%d+)")) end
	local pos = nil
	if not opts.no_pos then pos = opts.pos or pos_of(inst) end
	local r = { cat = cat, name = opts.name or inst.Name, pos = pos, path = path_of(inst), class = inst.ClassName, info = info, req = req,
		giver = opts.giver or false, extra = opts.extra }
	return push(r)
end

-- ---------- one pass over the world, shared by every scan of the same run ----------
-- Collects humanoid models, prompts / click detectors / dialogues, spawn-like objects, chest-like objects, location markers, big parts.
local world_cache = nil
local function collect_world(fast)
	local w = { humans = {}, interact = {}, spawns = {}, chests = {}, markers = {}, bigparts = {}, island_containers = {}, unloaded = {}, n = 0 }
	local counter = 0
	local function visit(d, area)
		counter = counter + 1
		if not fast and counter % 3000 == 0 then task.wait() end
		if d:IsA("Humanoid") then
			local m = d.Parent
			if m and m:IsA("Model") and not is_player_char(m) then w.humans[#w.humans + 1] = { model = m, hum = d, area = area } end
		elseif d:IsA("ProximityPrompt") or d:IsA("ClickDetector") or d:IsA("Dialog") then
			w.interact[#w.interact + 1] = { inst = d, area = area }
		elseif d:IsA("BasePart") then
			local ln = d.Name:lower()
			if ln:find("spawn", 1, true) and not d:IsA("SpawnLocation") then w.spawns[#w.spawns + 1] = { inst = d, area = area } end
			if ln:find("chest", 1, true) or ln:find("treasure", 1, true) or ln:find("crate", 1, true) then w.chests[#w.chests + 1] = { inst = d, area = area } end
			if area == "world" and not fast then
				local s = d.Size
				if math.max(s.X, s.Z) >= 100 and not d:IsA("Terrain") and d.Anchored and d.Transparency < 1 and not (player.Character and d:IsDescendantOf(player.Character)) then
					w.bigparts[#w.bigparts + 1] = d
				end
			end
		elseif d:IsA("Model") or d:IsA("Folder") then
			local ln = d.Name:lower()
			if ln:find("spawn", 1, true) and d:IsA("Model") then w.spawns[#w.spawns + 1] = { inst = d, area = area } end
			if (ln:find("chest", 1, true) or ln:find("treasure", 1, true)) and d:IsA("Model") then w.chests[#w.chests + 1] = { inst = d, area = area } end
			if d:IsA("Folder") or d:IsA("Model") then
				if ln:find("location", 1, true) or ln:find("zone", 1, true) or ln:find("region", 1, true) or ln:find("landmark", 1, true) or ln:find("waypoint", 1, true) then
					w.markers[#w.markers + 1] = d
				end
				if ln == "map" or ln:find("island", 1, true) or ln:find("world", 1, true) or ln:find("landmass", 1, true) then
					w.island_containers[#w.island_containers + 1] = d
				end
				if ln:find("unload", 1, true) or ln:find("stream", 1, true) or ln:find("offscreen", 1, true) then
					w.unloaded[#w.unloaded + 1] = d
				end
			end
		end
	end
	for _, d in ipairs(workspace:GetDescendants()) do visit(d, "world") end
	if not fast then
		for _, root in ipairs({ ReplicatedStorage, game:GetService("ReplicatedFirst") }) do
			for _, d in ipairs(root:GetDescendants()) do
				if d:IsA("Humanoid") then
					local m = d.Parent
					if m and m:IsA("Model") then w.humans[#w.humans + 1] = { model = m, hum = d, area = "template", label = root.Name } end
				end
			end
		end
	end
	w.n = counter
	return w
end

local function get_world(fast)
	if not world_cache then world_cache = collect_world(fast) end
	return world_cache
end

-- ---------- NPCs ----------
-- score every humanoid model; prompts/click detectors/dialogues on a model add to its score
local function npc_candidates(w)
	local cand = {}
	local function entry(m)
		local c = cand[m]
		if not c then c = { score = 0, reasons = {}, giver = false, mob = false } cand[m] = c end
		return c
	end
	for _, h in ipairs(w.humans) do
		local m = h.model
		local c = entry(m)
		c.area, c.label = h.area, h.label
		c.score = c.score + 1
		c.reasons[#c.reasons + 1] = "has Humanoid"
		local mob_cont = in_mobish_container(m)
		if mob_cont or m.Name:find("[Ll][Vv]%.?%s*%d") then
			c.mob = true
			c.reasons[#c.reasons + 1] = mob_cont and ("inside mob-like container '" .. mob_cont .. "'") or "name has a level tag"
		end
	end
	for _, it in ipairs(w.interact) do
		local d = it.inst
		local holder = d.Parent
		if holder then
			local m = holder:IsA("Model") and holder or holder:FindFirstAncestorOfClass("Model")
			if m and not is_player_char(m) then
				local c = entry(m)
				c.area = c.area or it.area
				c.score = c.score + 2
				local txt = d:IsA("ProximityPrompt") and string.format("ProximityPrompt Action=%q Object=%q", d.ActionText, d.ObjectText)
					or (d:IsA("Dialog") and "Dialog" or "ClickDetector")
				c.reasons[#c.reasons + 1] = txt
				local lt = txt:lower()
				if has_word(lt, TALK_WORDS) then c.score = c.score + 1 end
				if has_word(lt, QUEST_WORDS) then c.giver = true end
			end
		end
	end
	local name_count = {}
	for _, h in ipairs(w.humans) do
		if h.area ~= "template" then name_count[h.model.Name] = (name_count[h.model.Name] or 0) + 1 end
	end
	for m, c in pairs(cand) do
		local word = has_word(m.Name, NPC_WORDS)
		if word then
			c.score = c.score + 2
			c.reasons[#c.reasons + 1] = "name contains '" .. word .. "'"
		end
		if has_word(m.Name, QUEST_WORDS) then c.giver = true end
		for k, v in pairs(m:GetAttributes()) do
			local lk = tostring(k):lower()
			if lk:find("quest", 1, true) or lk:find("dialog", 1, true) or lk:find("npc", 1, true) or lk:find("shop", 1, true) then
				c.score = c.score + 2
				c.reasons[#c.reasons + 1] = "attribute " .. tostring(k) .. "=" .. tostring(v)
				if lk:find("quest", 1, true) or tostring(v):lower():find("quest", 1, true) then c.giver = true end
			end
		end
		local cont = m.Parent
		local depth = 0
		while cont and cont ~= workspace and depth < 6 do
			local ln = cont.Name:lower()
			if ln:find("npc", 1, true) or ln:find("people", 1, true) or ln:find("citizen", 1, true) then
				c.score = c.score + 2
				c.reasons[#c.reasons + 1] = "inside container '" .. cont.Name .. "'"
				break
			end
			cont = cont.Parent
			depth = depth + 1
		end
		if c.area ~= "template" and not c.mob and c.score < 3 and (name_count[m.Name] or 0) >= 3 then
			c.mob = true
			c.reasons[#c.reasons + 1] = string.format("name repeated %d times, no NPC signals (likely spawned enemies)", name_count[m.Name])
		end
	end
	return cand
end

local function emit_npcs(w)
	local cand = npc_candidates(w)
	local added = 0
	for m, c in pairs(cand) do
		if not c.mob then
			local disp = display_name_of(m)
			local why = table.concat(c.reasons, "; ")
			local opts = { giver = c.giver, extra = { display = disp } }
			local info = why
			if c.area == "template" then
				local p = pos_of(m)
				local usable = p ~= nil and p.Magnitude > 5
				info = "stored copy in " .. tostring(c.label) .. (usable and " (position = its saved pivot, likely its real spot)" or " (pivot at origin: no usable position)") .. " | " .. why
				opts.no_pos = not usable
			end
			if disp ~= m.Name then info = info .. " | display name: " .. disp end
			if c.giver then info = info .. " | quest giver likely" end
			if add_result("NPC", m, info, opts) then added = added + 1 end
		end
	end
	return added
end

-- fast pass for Auto NPC: only the first levels of the workspace, no yielding
local function scan_npcs_light()
	local added = 0
	local budget = 6000
	local function walk(inst, depth)
		for _, c in ipairs(inst:GetChildren()) do
			budget = budget - 1
			if budget <= 0 then return end
			if c:IsA("Model") and c:FindFirstChildOfClass("Humanoid") and not is_player_char(c) and not in_mobish_container(c)
				and not c.Name:find("[Ll][Vv]%.?%s*%d") then
				local prompt = c:FindFirstChildWhichIsA("ProximityPrompt", true) or c:FindFirstChildWhichIsA("ClickDetector", true)
				if prompt or has_word(c.Name, NPC_WORDS) or has_word(c.Parent.Name, NPC_WORDS) then
					if add_result("NPC", c, "fast pass: humanoid with prompt / NPC-like name", { giver = has_word(c.Name, QUEST_WORDS) ~= nil }) then added = added + 1 end
				end
			elseif depth < 3 and (c:IsA("Folder") or c:IsA("Model")) then
				walk(c, depth + 1)
			end
		end
	end
	walk(workspace, 1)
	return added
end

local function scan_npcs()
	local w = get_world()
	emit_npcs(w)
	-- every other prompt / click detector that is NOT on an NPC: useful for doors, shops, boards
	local count = 0
	for _, it in ipairs(w.interact) do
		local d = it.inst
		local holder = d.Parent
		if holder and count < 2000 and it.area == "world" then
			local m = holder:IsA("Model") and holder or holder:FindFirstAncestorOfClass("Model") or holder
			if not (m:IsA("Model") and m:FindFirstChildOfClass("Humanoid")) then
				count = count + 1
				local txt = d:IsA("ProximityPrompt") and string.format("ProximityPrompt Action=%q Object=%q", d.ActionText, d.ObjectText) or d.ClassName
				add_result("Prompt", m, txt, { giver = has_word(txt, QUEST_WORDS) ~= nil })
			end
		end
	end
end

-- ---------- mobs / spawns ----------
local function scan_mobs()
	local w = get_world()
	local cand = npc_candidates(w)
	for m, c in pairs(cand) do
		if c.area ~= "template" and c.mob then
			local hum = m:FindFirstChildOfClass("Humanoid")
			add_result("Mob", m, hum and string.format("humanoid, HP %.0f/%.0f | %s", hum.Health, hum.MaxHealth, table.concat(c.reasons, "; ")) or "no humanoid")
		end
	end
	for _, s in ipairs(w.spawns) do
		if s.area == "world" then add_result("Spawn", s.inst, attr_string(s.inst)) end
	end
end

-- ---------- chests ----------
local function scan_chests()
	local w = get_world()
	local seen = {}
	for _, c in ipairs(w.chests) do
		local inst = c.inst
		local m = inst
		if inst:IsA("BasePart") and inst.Parent and inst.Parent:IsA("Model") and not inst.Parent:FindFirstChildOfClass("Humanoid") and inst.Parent ~= workspace then
			m = inst.Parent
		end
		if not seen[m] and c.area == "world" then
			seen[m] = true
			add_result("Chest", m, "name matches chest / treasure / crate")
		end
	end
end

-- ---------- GUI (PlayerGui): path, name, class, visibility, size, text ----------
-- Lists every GUI object of the local PlayerGui (this script's own window is skipped). "Visible only" (button) hides objects that are not
-- on screen right now: an object is shown only if it and all its ancestors are Visible / Enabled. The Lua path is ready to paste.
local GUIX = {} -- GUI scan helpers kept in one table: the main chunk is close to the 200-locals limit
GUIX.visible_only = true
GUIX.stats = { total = 0, shown = 0, roots = {}, order = {} }
GUIX.skip = {
	UICorner = true, UIStroke = true, UIListLayout = true, UIGridLayout = true, UIPadding = true, UIAspectRatioConstraint = true, UIScale = true,
	UIGradient = true, UISizeConstraint = true, UITextSizeConstraint = true, UIPageLayout = true, UITableLayout = true, UIFlexItem = true,
}

function GUIX.shown(d, pg)
	local cur = d
	while cur and cur ~= pg do
		if cur:IsA("GuiObject") and not cur.Visible then return false end
		if cur:IsA("LayerCollector") and not cur.Enabled then return false end
		cur = cur.Parent
	end
	return true
end

function GUIX.chain(d, pg)
	local chain, cur = {}, d
	while cur and cur ~= pg do
		table.insert(chain, 1, cur.Name)
		cur = cur.Parent
	end
	return chain
end

function GUIX.hex(c)
	return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end

function GUIX.make(d, pg, shown)
	local chain = GUIX.chain(d, pg)
	local rel = table.concat(chain, ".")
	local info = { d.ClassName, shown and "visible" or "HIDDEN" }
	if d:IsA("GuiObject") then
		info[#info + 1] = string.format("pos=%.0f,%.0f size=%.0fx%.0f z=%d", d.AbsolutePosition.X, d.AbsolutePosition.Y, d.AbsoluteSize.X, d.AbsoluteSize.Y, d.ZIndex)
		info[#info + 1] = string.format("bg=%s a=%.2f", GUIX.hex(d.BackgroundColor3), d.BackgroundTransparency)
	elseif d:IsA("LayerCollector") then
		info[#info + 1] = d.Enabled and "Enabled" or "disabled"
	end
	if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
		info[#info + 1] = string.format("text=%q", (d.Text:gsub("[\r\n]+", " ")):sub(1, 80))
	end
	if d:IsA("ImageLabel") or d:IsA("ImageButton") then info[#info + 1] = "image=" .. tostring(d.Image) end
	local parts = { 'game:GetService("Players").LocalPlayer.PlayerGui' }
	for _, nme in ipairs(chain) do parts[#parts + 1] = string.format("[%q]", nme) end
	return {
		cat = "Gui", name = rel, pos = nil, path = "PlayerGui." .. rel, class = d.ClassName,
		info = table.concat(info, " | "), lua = table.concat(parts), inst = d,
	}
end

local function scan_gui()
	local pg = player:FindFirstChild("PlayerGui")
	GUIX.stats = { total = 0, shown = 0, roots = {}, order = {} }
	if not pg then return end
	local used, n, pushed = {}, 0, 0
	for _, d in ipairs(pg:GetDescendants()) do
		n = n + 1
		if n % 2000 == 0 then task.wait() end
		if d:IsA("GuiBase2d") and not GUIX.skip[d.ClassName] and d ~= gui and not d:IsDescendantOf(gui) then
			local root = d
			while root.Parent and root.Parent ~= pg do root = root.Parent end
			local rs = GUIX.stats.roots[root.Name]
			if not rs then
				rs = { enabled = root:IsA("LayerCollector") and root.Enabled or false, total = 0, shown = 0 }
				GUIX.stats.roots[root.Name] = rs
				GUIX.stats.order[#GUIX.stats.order + 1] = root.Name
			end
			local shown = GUIX.shown(d, pg)
			GUIX.stats.total, rs.total = GUIX.stats.total + 1, rs.total + 1
			if shown then GUIX.stats.shown, rs.shown = GUIX.stats.shown + 1, rs.shown + 1 end
			if (shown or not GUIX.visible_only) and pushed < 5000 then
				local r = GUIX.make(d, pg, shown)
				used[r.name] = (used[r.name] or 0) + 1
				if used[r.name] > 1 then r.name = r.name .. " #" .. used[r.name] end
				pushed = pushed + 1
				push(r)
			end
		end
	end
end

local function gui_lines()
	local lines = { string.format("PLAYERGUI: %d objects, %d visible now | ScreenGui | state | visible/total", GUIX.stats.total, GUIX.stats.shown) }
	local order = table.clone(GUIX.stats.order)
	table.sort(order, function(a, b)
		local ra, rb = GUIX.stats.roots[a], GUIX.stats.roots[b]
		if ra.shown ~= rb.shown then return ra.shown > rb.shown end
		return a < b
	end)
	for _, name in ipairs(order) do
		local rs = GUIX.stats.roots[name]
		lines[#lines + 1] = string.format("%s | %s | %d/%d", name, rs.enabled and "Enabled" or "disabled", rs.shown, rs.total)
	end
	if GUIX.stats.total == 0 then lines[#lines + 1] = "No GUI objects found in PlayerGui." end
	return lines
end

local function gui_tree_lines()
	local lines = {}
	for _, r in ipairs(results) do
		if r.cat == "Gui" then lines[#lines + 1] = r.lua .. " | " .. r.info end
	end
	table.sort(lines)
	if #lines > 0 then table.insert(lines, 1, string.format("GUI OBJECTS (%d): Lua path | class | state | details", #lines)) end
	return lines
end

-- ---------- islands ----------
-- Discovery without fixed folder names:
--   1. children of containers named like map / island / world / landmass -> big ones are island candidates (bounding box)
--   2. location markers (children of containers named like location / zone / region / landmark / waypoint) -> real display names
--   3. each island takes the NEAREST marker as its name (models are often named differently from the place: "Town" vs "Middle Town")
--   4. if that finds few islands, clusters of very large anchored parts are listed as guesses
local WATER_WORDS = { "water", "ocean", "sea", "fog", "effect", "fx", "boundary", "border", "kill", "baseplate", "plane", "wave" }
local ISLAND_MIN_EXTENT = 60

local function folder_extents(f)
	local minv, maxv, n = nil, nil, 0
	for _, d in ipairs(f:GetDescendants()) do
		if d:IsA("BasePart") then
			n = n + 1
			local p, half = d.Position, d.Size * 0.5
			local lo, hi = p - half, p + half
			if minv then
				minv = Vector3.new(math.min(minv.X, lo.X), math.min(minv.Y, lo.Y), math.min(minv.Z, lo.Z))
				maxv = Vector3.new(math.max(maxv.X, hi.X), math.max(maxv.Y, hi.Y), math.max(maxv.Z, hi.Z))
			else
				minv, maxv = lo, hi
			end
			if n >= 4000 then break end
		end
	end
	if not minv then return nil end
	return (minv + maxv) * 0.5, maxv - minv, n
end

local function horiz(a, b)
	local dx, dz = a.X - b.X, a.Z - b.Z
	return math.sqrt(dx * dx + dz * dz)
end

-- add an island result; if one already exists within 120 studs keep the better-named one (accumulated scans must not duplicate)
local function push_island(r)
	for i, old in ipairs(results) do
		if old.cat == "Island" and old.pos and horiz(old.pos, r.pos) <= 120 then
			local better = (old.guess and not r.guess) or (not old.marker_named and r.marker_named)
			if not better then return false end
			table.remove(results, i)
			result_keys[result_key(old.cat, old.name, old.pos)] = nil
			break
		end
	end
	return push(r)
end

local function emit_islands(w)
	local isl, filtered, seen = {}, 0, {}
	local function consider(c, container_name)
		if seen[c] then return end
		seen[c] = true
		if has_word(c.Name, WATER_WORDS) then filtered = filtered + 1 return end
		local center, size
		if c:IsA("BasePart") then
			center, size = c.Position, c.Size
		elseif c:IsA("Model") then
			local ok, cf, sz = pcall(function() return c:GetBoundingBox() end)
			if ok and cf then center, size = cf.Position, sz end
		elseif c:IsA("Folder") then
			center, size = folder_extents(c)
		end
		if not center then return end
		if math.max(size.X, size.Z) < ISLAND_MIN_EXTENT then filtered = filtered + 1 return end
		isl[#isl + 1] = { inst = c, center = center, size = size, container = container_name }
	end
	for _, cont in ipairs(w.island_containers) do
		for _, c in ipairs(cont:GetChildren()) do consider(c, cont.Name) end
	end

	local markers = {}
	for _, cont in ipairs(w.markers) do
		for _, c in ipairs(cont:GetChildren()) do
			if c:IsA("BasePart") or c:IsA("Model") then
				local p = pos_of(c)
				if p then
					local nm, src = display_name_of(c)
					markers[#markers + 1] = { inst = c, name = nm, src = src, pos = p, container = cont.Name }
				end
			end
		end
	end

	-- assign markers to islands, closest pair first, each marker and island used once
	local pairs_list = {}
	for i, it in ipairs(isl) do
		local radius = math.max(200, 0.7 * math.max(it.size.X, it.size.Z))
		for j, mk in ipairs(markers) do
			local d = horiz(it.center, mk.pos)
			if d <= radius then pairs_list[#pairs_list + 1] = { i = i, j = j, d = d } end
		end
	end
	table.sort(pairs_list, function(a, b) return a.d < b.d end)
	local used_i, used_j = {}, {}
	for _, p in ipairs(pairs_list) do
		if not used_i[p.i] and not used_j[p.j] then
			used_i[p.i], used_j[p.j] = true, true
			isl[p.i].marker, isl[p.i].mdist = markers[p.j], p.d
		end
	end

	-- markers that now belong to an island must not stay behind as separate "Location" rows from an earlier scan
	for j, mk in ipairs(markers) do
		if used_j[j] then
			for i = #results, 1, -1 do
				local r = results[i]
				if r.cat == "Location" and r.name == mk.name and r.pos and horiz(r.pos, mk.pos) < 1 then
					table.remove(results, i)
					result_keys[result_key(r.cat, r.name, r.pos)] = nil
				end
			end
		end
	end

	local added = 0
	for _, it in ipairs(isl) do
		local model_name = display_name_of(it.inst)
		local name = it.marker and it.marker.name or model_name
		local top = Vector3.new(it.center.X, it.center.Y + it.size.Y * 0.5, it.center.Z)
		local info = string.format("model '%s' in '%s' | size %.0fx%.0fx%.0f studs | position = horizontal center, top of the model (center Y %.0f)",
			it.inst.Name, it.container, it.size.X, it.size.Y, it.size.Z, it.center.Y)
		if it.marker then info = info .. string.format(" | name taken from marker '%s' in '%s' (%.0f studs away)", it.marker.name, it.marker.container, it.mdist) end
		local inst = it.inst
		if push_island({ cat = "Island", name = name, pos = top, path = path_of(inst), class = inst.ClassName, info = info, marker_named = it.marker ~= nil }) then added = added + 1 end
	end
	for j, mk in ipairs(markers) do
		if not used_j[j] then
			add_result("Location", mk.inst, string.format("marker in '%s' (no island model within range)%s", mk.container, mk.src and (" | name from " .. mk.src) or ""), { name = mk.name, pos = mk.pos })
		end
	end

	-- fallback: few islands found -> cluster very large anchored parts (flood fill over a 600-stud grid)
	local island_count = 0
	for _, r in ipairs(results) do if r.cat == "Island" then island_count = island_count + 1 end end
	local guessed = 0
	if island_count < 6 and #w.bigparts > 0 then
		local CELL = 600
		local cells = {}
		for _, p in ipairs(w.bigparts) do
			if not has_word(p.Name, WATER_WORDS) then
				local cx, cz = math.floor(p.Position.X / CELL), math.floor(p.Position.Z / CELL)
				local k = cx .. "," .. cz
				local c = cells[k]
				if not c then c = { cx = cx, cz = cz, parts = {} } cells[k] = c end
				c.parts[#c.parts + 1] = p
			end
		end
		local visited = {}
		for k, c in pairs(cells) do
			if not visited[k] then
				local stack, group = { c }, {}
				visited[k] = true
				while #stack > 0 do
					local cur = table.remove(stack)
					for _, p in ipairs(cur.parts) do group[#group + 1] = p end
					for dx = -1, 1 do
						for dz = -1, 1 do
							local nk = (cur.cx + dx) .. "," .. (cur.cz + dz)
							if cells[nk] and not visited[nk] then visited[nk] = true stack[#stack + 1] = cells[nk] end
						end
					end
				end
				local sum, top, names = Vector3.zero, -math.huge, {}
				for _, p in ipairs(group) do
					sum = sum + p.Position
					top = math.max(top, p.Position.Y + p.Size.Y * 0.5)
					local pn = p.Parent and p.Parent ~= workspace and p.Parent.Name or p.Name
					names[pn] = (names[pn] or 0) + 1
				end
				local center = sum / #group
				local best_name, best_n = "?", 0
				for nm, n in pairs(names) do if n > best_n then best_name, best_n = nm, n end end
				local near_marker, near_d
				for _, mk in ipairs(markers) do
					local d = horiz(mk.pos, center)
					if d <= 500 and (not near_d or d < near_d) then near_marker, near_d = mk, d end
				end
				local name = near_marker and near_marker.name or best_name
				local gpos = Vector3.new(center.X, top, center.Z)
				if push_island({ cat = "Island", name = name, pos = gpos, path = "(cluster of " .. #group .. " large parts)", class = "cluster", guess = true,
					marker_named = near_marker ~= nil,
					info = string.format("GUESS: cluster of %d very large anchored parts, most under '%s'%s", #group, best_name, near_marker and (" | name from marker '" .. near_marker.name .. "'") or "") }) then guessed = guessed + 1 end
			end
		end
	end

	for _, cont in ipairs(w.unloaded) do
		for _, c in ipairs(cont:GetChildren()) do
			if c:IsA("Model") or c:IsA("BasePart") or c:IsA("Folder") then
				add_result("Unloaded", c, "child of '" .. cont.Name .. "' (map streamed out)")
			end
		end
	end
	return added + guessed, filtered, #markers, guessed
end

local islands_stats = { filtered = 0, markers = 0, guessed = 0 }
local function scan_islands()
	local w = get_world()
	local _, filtered, markers, guessed = emit_islands(w)
	islands_stats = { filtered = filtered, markers = markers, guessed = guessed }
end

-- ---------- quests ----------
-- Quest data is found by shape, not by module name: any ModuleScript named like quest/mission/task/bounty/contract
-- (ReplicatedStorage, ReplicatedFirst, loaded modules). Any table that has two of {level, task, reward} fields is a quest entry.
local function set_of(list)
	local s = {}
	for _, k in ipairs(list) do s[k] = true end
	return s
end
local QSET = {
	LEVEL = set_of({ "levelreq", "level", "minlevel", "requiredlevel", "reqlevel", "lvl", "levelrequirement", "reqlvl", "minlvl" }),
	TASK = set_of({ "task", "tasks", "objective", "objectives", "target", "targets", "kill", "goal", "goals", "requirements", "requirement" }),
	REWARD = set_of({ "reward", "rewards", "exp", "xp", "money", "beli", "coins", "gold", "cash", "experience" }),
	GIVER = set_of({ "npc", "giver", "questgiver", "npcname", "givername", "from", "talkto", "owner", "questnpc" }),
	POS = set_of({ "pos", "position", "location", "cframe", "coords", "coordinates", "spawn", "teleport", "destination" }),
	TITLE = set_of({ "name", "title", "questname" }),
}

local function find_key(t, set)
	for k, v in pairs(t) do
		if type(k) == "string" and set[k:lower()] then return k, v end
	end
	return nil
end

local function to_vec3(v, depth)
	depth = depth or 0
	local ty = typeof(v)
	if ty == "Vector3" then return v end
	if ty == "CFrame" then return v.Position end
	if ty == "Instance" then return pos_of(v) end
	if type(v) == "string" then
		local x, y, z = v:match("(-?[%d%.]+)%s*,%s*(-?[%d%.]+)%s*,%s*(-?[%d%.]+)")
		local nx, ny, nz = tonumber(x), tonumber(y), tonumber(z)
		if nx and ny and nz then return Vector3.new(nx, ny, nz) end
		return nil
	end
	if type(v) == "table" and depth < 2 then
		local x, y, z = v.X or v.x, v.Y or v.y, v.Z or v.z
		if type(x) == "number" and type(y) == "number" and type(z) == "number" then return Vector3.new(x, y, z) end
		if #v == 3 and type(v[1]) == "number" and type(v[2]) == "number" and type(v[3]) == "number" then return Vector3.new(v[1], v[2], v[3]) end
		for _, vv in pairs(v) do
			local p = to_vec3(vv, depth + 1)
			if p then return p end
		end
	end
	return nil
end

local function looks_like_quest(t)
	local g = 0
	local _, lv = find_key(t, QSET.LEVEL)
	if tonumber(lv) then g = g + 1 end
	if find_key(t, QSET.TASK) then g = g + 1 end
	if find_key(t, QSET.REWARD) then g = g + 1 end
	if g >= 2 then return true end
	local _, title = find_key(t, QSET.TITLE)
	return tonumber(lv) ~= nil and type(title) == "string"
end

local function walk_quest_data(t, trail, depth, out, seen)
	if depth > 6 or seen[t] then return end
	seen[t] = true
	if looks_like_quest(t) then out[#out + 1] = { trail = trail, data = t } return end
	for k, v in pairs(t) do
		if type(v) == "table" then
			local nt = table.clone(trail)
			nt[#nt + 1] = tostring(k)
			walk_quest_data(v, nt, depth + 1, out, seen)
		end
	end
end

local function parse_tasks(v)
	local targets, parts, farm = {}, {}, false
	local function add_target(name, count)
		targets[#targets + 1] = tostring(name)
		parts[#parts + 1] = count ~= nil and (tostring(name) .. " x" .. tostring(count)) or tostring(name)
		if (tonumber(count) or 0) > 1 then farm = true end
	end
	if type(v) == "string" then
		add_target(v)
	elseif type(v) == "table" then
		for k, val in pairs(v) do
			if type(k) == "string" and type(val) == "number" then add_target(k, val)
			elseif type(val) == "string" then add_target(val)
			elseif type(val) == "table" then
				local n = val.Name or val.Enemy or val.Target or val.Mob
				local c = val.Count or val.Amount or val.Number or val.Kills
				if type(n) == "string" then add_target(n, c) end
			end
		end
	end
	table.sort(parts)
	return targets, table.concat(parts, ", "), farm
end

local function reward_text(e)
	local parts = {}
	for k, v in pairs(e) do
		if type(k) == "string" and QSET.REWARD[k:lower()] then
			if type(v) == "table" then
				for kk, vv in pairs(v) do
					if type(vv) ~= "table" then parts[#parts + 1] = tostring(kk) .. "=" .. tostring(vv) end
				end
			else
				parts[#parts + 1] = k .. "=" .. tostring(v)
			end
		end
	end
	table.sort(parts)
	while #parts > 8 do table.remove(parts) end
	return table.concat(parts, " ")
end

local function find_quest_modules()
	local mods, seen = {}, {}
	local function consider(m)
		if m:IsA("ModuleScript") and not seen[m] then
			local hay = m.Name .. " " .. (m.Parent and m.Parent.Name or "")
			if has_word(hay, { "quest", "mission", "task", "objective", "bounty", "contract" }) then
				seen[m] = true
				mods[#mods + 1] = m
			end
		end
	end
	for _, root in ipairs({ ReplicatedStorage, game:GetService("ReplicatedFirst") }) do
		for _, d in ipairs(root:GetDescendants()) do consider(d) end
	end
	if getloadedmodules then
		local ok, list = pcall(getloadedmodules)
		if ok and type(list) == "table" then
			for _, m in ipairs(list) do pcall(consider, m) end
		end
	end
	return mods
end

-- NPC lookup by a name found in quest data: exact (normalized) first, then containment; nearest to the player wins
local function find_npc_by_name(npc_list, name)
	local n = norm(name)
	if n == "" then return nil end
	local best, best_d
	for pass = 1, 2 do
		for _, r in ipairs(npc_list) do
			local rn = norm(r.name)
			local dn = r.extra and r.extra.display and norm(r.extra.display) or nil
			local hit
			if pass == 1 then
				hit = rn == n or dn == n
			else
				hit = #n >= 4 and ((#rn >= 4 and (rn:find(n, 1, true) or n:find(rn, 1, true))) or (dn and #dn >= 4 and (dn:find(n, 1, true) or n:find(dn, 1, true))))
			end
			if hit then
				local d = dist_to(r.pos) or 0
				if not best or d < best_d then best, best_d = r, d end
			end
		end
		if best then return best end
	end
	return nil
end

-- quest key "BanditQuest1" / "SnowQuest" -> an NPC whose name contains the key without digits / the word Quest
local function find_npc_by_key(npc_list, quest_name)
	local base = norm((tostring(quest_name):gsub("%d+$", ""):gsub("[Qq]uest$", "")))
	if #base < 3 then return nil end
	local best, best_d
	for _, r in ipairs(npc_list) do
		local rn = norm(r.name)
		if rn:find(base, 1, true) and (r.giver or rn:find("quest", 1, true) or rn:find("giver", 1, true)) then
			local d = dist_to(r.pos) or 0
			if not best or d < best_d then best, best_d = r, d end
		end
	end
	if best then return best end
	if #base >= 5 then
		for _, r in ipairs(npc_list) do
			if norm(r.name):find(base, 1, true) then
				local d = dist_to(r.pos) or 0
				if not best or d < best_d then best, best_d = r, d end
			end
		end
	end
	return best
end

-- where the quest's target enemies live: from the mobs + spawn-like objects of this run and from earlier Mob/Spawn results
local function build_enemy_index(w)
	local idx = {}
	local function add(name, p)
		if not p then return end
		local k = norm(mob_base_name(name))
		if k == "" then return end
		local l = idx[k]
		if not l then l = {} idx[k] = l end
		l[#l + 1] = p
	end
	local cand = npc_candidates(w)
	for m, c in pairs(cand) do
		if c.area ~= "template" and c.mob then add(m.Name, pos_of(m)) end
	end
	for _, s in ipairs(w.spawns) do
		if s.area == "world" then add(s.inst.Name, pos_of(s.inst)) end
	end
	for _, r in ipairs(results) do
		if (r.cat == "Mob" or r.cat == "Spawn") and r.pos then add(r.name, r.pos) end
	end
	return idx
end

local quest_stats = { modules = 0, entries = 0, with_pos = 0 }
local function scan_quests()
	local w = get_world()
	emit_npcs(w) -- NPC positions are needed to place the quest givers
	local npc_list = {}
	for _, r in ipairs(results) do
		if r.cat == "NPC" and r.pos then npc_list[#npc_list + 1] = r end
	end
	local enemy_idx = build_enemy_index(w)
	local mods = find_quest_modules()
	quest_stats = { modules = #mods, entries = 0, with_pos = 0 }
	local origin = player_pos()
	for _, m in ipairs(mods) do
		local ok, data = pcall(require, m)
		if ok and type(data) == "table" then
			local list = {}
			walk_quest_data(data, {}, 0, list, {})
			for _, q in ipairs(list) do
				local e = q.data
				local trail = q.trail
				local last = trail[#trail]
				local index, qname
				if last and tonumber(last) and #trail >= 2 then index, qname = tonumber(last), trail[#trail - 1] else qname = last or m.Name end
				local _, lv = find_key(e, QSET.LEVEL)
				local level = tonumber(lv)
				local _, task_v = find_key(e, QSET.TASK)
				local targets, task_text, farm = parse_tasks(task_v)
				local _, title = find_key(e, QSET.TITLE)
				local _, giver_v = find_key(e, QSET.GIVER)
				local giver_name = (type(giver_v) == "string" and giver_v) or (typeof(giver_v) == "Instance" and giver_v.Name) or nil

				-- position, best source first
				local pos, kind, why
				local _, pv = find_key(e, QSET.POS)
				if pv ~= nil then pos = to_vec3(pv) end
				if not pos then
					for _, v in pairs(e) do
						if typeof(v) == "Vector3" or typeof(v) == "CFrame" then pos = to_vec3(v) break end
					end
				end
				if pos then kind, why = "data", "position stored in the quest data" end
				local npc
				if not pos and giver_name then
					npc = find_npc_by_name(npc_list, giver_name)
					if npc then pos, kind, why = npc.pos, "giver", string.format("giver '%s' (named in the quest data) = NPC '%s'", giver_name, npc.name) end
				end
				if not pos then
					npc = find_npc_by_key(npc_list, qname)
					if npc then pos, kind, why = npc.pos, "giver", string.format("NPC '%s' matched by quest name '%s'", npc.name, tostring(qname)) end
				end
				if not pos then
					local best, best_d, best_en
					for _, en in ipairs(targets) do
						for _, p in ipairs(enemy_idx[norm(mob_base_name(en))] or {}) do
							local d = origin and (p - origin).Magnitude or 0
							if not best or d < best_d then best, best_d, best_en = p, d, en end
						end
					end
					if best then pos, kind, why = best, "enemy", string.format("NOT the NPC: nearest '%s' (target enemy). Go near the quest giver and scan again for the NPC", tostring(best_en)) end
				end
				if not pos then why = "no position: no position in data, no matching NPC loaded, no target enemy found. Travel near it and scan again" end
				quest_stats.entries = quest_stats.entries + 1
				if pos then quest_stats.with_pos = quest_stats.with_pos + 1 end

				local shown_name = string.format("Lv%s %s%s", level and string.format("%.0f", level) or "?", tostring(qname), index and (" #" .. index) or "")
				push({
					cat = "Quest", req = level or 0, enemies = targets, class = "quest entry", name = shown_name,
					path = path_of(m) .. " -> " .. table.concat(trail, "."), pos = pos, pos_kind = kind, quest_name = tostring(qname),
					giver_name = npc and npc.name or giver_name, farm = farm, task_text = task_text,
					info = string.format("%s | %s%s | Task: %s | Reward: %s", farm and "LEVEL FARM (kill several)" or "single target / special", why,
						type(title) == "string" and (" | Title: " .. title) or "", task_text ~= "" and task_text or "?", reward_text(e)),
				})
			end
		end
	end
end

-- ---------- summaries shown in the right panel ----------
local function giver_lines()
	local list, total = {}, 0
	for _, r in ipairs(results) do
		if r.cat == "NPC" then
			total = total + 1
			if r.giver then list[#list + 1] = r end
		end
	end
	table.sort(list, function(a, b)
		local da, db = dist_to(a.pos) or math.huge, dist_to(b.pos) or math.huge
		if da ~= db then return da < db end
		return a.name < b.name
	end)
	local lines = { string.format("QUEST GIVER NPCs: %d (of %d NPC results) | name | position | distance", #list, total) }
	for _, r in ipairs(list) do
		local d = dist_to(r.pos)
		lines[#lines + 1] = string.format("%s | %s | %s", r.name, r.pos and to_code(r.pos, 0, {}, 0) or "no usable position", d and string.format("%.0f studs", d) or "-")
	end
	if #list == 0 then
		lines[#lines + 1] = "None flagged as quest giver. Click rows in the list: each NPC shows why it was detected (prompt text, name, attributes)."
	end
	return lines
end

local function quest_lines()
	local groups, order = {}, {}
	for _, r in ipairs(results) do
		if r.cat == "Quest" then
			local g = groups[r.quest_name]
			if not g then
				g = { name = r.quest_name, min = r.req, max = r.req, giver = r.giver_name, pos = r.pos, pos_kind = r.pos_kind, farm = false, tasks = {} }
				groups[r.quest_name] = g
				order[#order + 1] = r.quest_name
			end
			g.min, g.max = math.min(g.min, r.req), math.max(g.max, r.req)
			if r.farm then g.farm = true end
			if not g.pos and r.pos then g.pos, g.pos_kind, g.giver = r.pos, r.pos_kind, r.giver_name end
			g.tasks[#g.tasks + 1] = r.task_text
		end
	end
	table.sort(order, function(a, b)
		local ga, gb = groups[a], groups[b]
		if ga.min ~= gb.min then return ga.min < gb.min end
		return a < b
	end)
	local lines = { string.format("QUESTS: %d entries in %d quest modules, %d with a position | quest | levels | NPC | position | tasks",
		quest_stats.entries, quest_stats.modules, quest_stats.with_pos) }
	for _, name in ipairs(order) do
		local g = groups[name]
		local where = "no position"
		if g.pos then
			where = to_code(g.pos, 0, {}, 0)
			if g.pos_kind == "enemy" then where = where .. " (target enemy, NOT the NPC)" elseif g.pos_kind == "data" then where = where .. " (from quest data)" end
		end
		lines[#lines + 1] = string.format("%s%s | Lv %.0f-%.0f | %s | %s | %s", g.farm and "" or "[special] ", g.name, g.min, g.max, g.giver or "NPC unknown", where, table.concat(g.tasks, " ; "))
	end
	if quest_stats.modules == 0 then
		lines[#lines + 1] = "No quest data module found (looked for ModuleScripts named quest / mission / task / objective / bounty / contract in ReplicatedStorage, ReplicatedFirst and loaded modules). The game may keep quests on the server only."
	elseif #order == 0 then
		lines[#lines + 1] = "Quest modules were found but no table in them looks like a quest (needs two of: level, task, reward)."
	end
	return lines
end

local function island_lines()
	local list = {}
	for _, r in ipairs(results) do
		if r.cat == "Island" or r.cat == "Location" then list[#list + 1] = r end
	end
	table.sort(list, function(a, b)
		local da, db = dist_to(a.pos) or math.huge, dist_to(b.pos) or math.huge
		if da ~= db then return da < db end
		return a.name < b.name
	end)
	local n_isl = 0
	for _, r in ipairs(list) do if r.cat == "Island" then n_isl = n_isl + 1 end end
	local lines = { string.format("ISLANDS: %d (+ %d markers without a model) | name | position | distance | note", n_isl, #list - n_isl) }
	for _, r in ipairs(list) do
		local d = dist_to(r.pos)
		lines[#lines + 1] = string.format("%s%s | %s | %s | %s", r.cat == "Location" and "[marker] " or "", r.name, r.pos and to_code(r.pos, 0, {}, 0) or "no position",
			d and string.format("%.0f studs", d) or "-", r.guess and "guess (cluster)" or (r.marker_named and "named by marker" or "model name"))
	end
	if n_isl < 3 then
		lines[#lines + 1] = "Few islands found. The map may be streamed in around you: move to other areas and press Scan islands again (results add up)."
	end
	lines[#lines + 1] = string.format("(%d candidates ignored as too small / water-like, %d markers read, %d guesses)", islands_stats.filtered, islands_stats.markers, islands_stats.guessed)
	return lines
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
local s_list = scan_button("Copy list", 11)
local s_gui = scan_button("Scan GUI", 12, C.accent)
local s_vis = scan_button("Visible only", 13, C.accent)

local res_list = new("ScrollingFrame", { Size = UDim2.new(0, 220, 1, -88), Position = UDim2.fromOffset(10, 80), BackgroundColor3 = C.panel, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, scan_page)
corner(res_list, 8)
new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, res_list)
new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }, res_list)
local res_detail = new("ScrollingFrame", { Size = UDim2.new(1, -250, 1, -88), Position = UDim2.fromOffset(238, 80), BackgroundColor3 = C.panel, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, scan_page)
corner(res_detail, 8)
new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 6) }, res_detail)
local INTRO = "Generic scanner (no game-specific names).\nScan NPCs: humanoids with prompts / NPC-like names / attributes, with name + position. [NPC*] = looks like a quest giver.\nScan quests: finds quest data modules by shape and places each quest at its giver NPC (or its target enemy, labelled).\nScan islands: finds large map pieces and names them from the nearest location marker.\nOnly objects the game has loaded around you exist: travel and scan again, NPC and island results add up.\nScan GUI: lists the game's PlayerGui objects (Lua path, class, visible, size, text). Copy pos copies the Lua path of the selected GUI.\nTap GUI: hides this window, tap any GUI of the game and its name + path + Lua path show up (the tap still reaches the game)."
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
	if r.lua then lines[#lines + 1] = "Lua: " .. r.lua end
	if r.cat == "Quest" then
		if r.giver_name then lines[#lines + 1] = "Giver NPC: " .. r.giver_name end
		if r.pos_kind == "enemy" then lines[#lines + 1] = "Note: the position is a target enemy, not the quest NPC." end
	end
	if r.cat == "Quest" and r.enemies then
		lines[#lines + 1] = "\nTarget enemies:"
		for _, en in ipairs(r.enemies) do
			local key = norm(mob_base_name(en))
			local count, best, best_d = 0, nil, nil
			for _, o in ipairs(results) do
				if (o.cat == "Spawn" or o.cat == "Mob") and o.pos and norm(mob_base_name(o.name)) == key then
					count = count + 1
					local od = dist_to(o.pos) or 0
					if not best or od < best_d then best, best_d = o, od end
				end
			end
			if count > 0 then
				lines[#lines + 1] = string.format("  %s: %d spawns/mobs, nearest %s", en, count, to_code(best.pos, 0, {}, 0))
			else
				lines[#lines + 1] = "  " .. en .. ": none scanned yet (press Scan mobs)"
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
		if i > 3000 then break end
		local d = dist_to(r.pos)
		local row = new("TextButton", { Text = string.format("[%s%s] %s  %s", r.cat, r.giver and "*" or "", r.name, d and (math.floor(d) .. "m") or ""), Font = Enum.Font.Code, TextSize = 12, TextColor3 = CAT_COLOR[r.cat] or C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, BackgroundColor3 = C.bg, Size = UDim2.new(1, 0, 0, 24), LayoutOrder = i, AutoButtonColor = true }, res_list)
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
		world_cache = nil
		local ok, err = pcall(function()
			if kind == "npc" or kind == "all" then scan_npcs() end
			if kind == "mobs" or kind == "all" then scan_mobs() end
			if kind == "quests" or kind == "all" then scan_quests() end
			if kind == "islands" or kind == "all" then scan_islands() end
			if kind == "chests" or kind == "all" then scan_chests() end
			if kind == "gui" then scan_gui() end
		end)
		scanning = false
		sel_res = nil
		if not ok then set_status("Scan error: " .. tostring(err), C.red) return end
		render_results()
		world_cache = nil
		local out = {}
		local function add_all(ls)
			if #out > 0 then out[#out + 1] = "" end
			for _, l in ipairs(ls) do out[#out + 1] = l end
		end
		if kind == "npc" or kind == "all" then add_all(giver_lines()) end
		if kind == "quests" or kind == "all" then add_all(quest_lines()) end
		if kind == "islands" or kind == "all" then add_all(island_lines()) end
		if kind == "gui" then add_all(gui_lines()) end
		if #out > 0 then
			res_text.Text = table.concat(out, "\n") .. "\n\nClick a row on the left for the full path and details."
		else
			res_text.Text = "Click a result to see its name, path, position and details."
		end
		set_status("Scan done: " .. count_summary(), C.accent2)
	end)
end

s_npc.Activated:Connect(function() run_scan("npc") end)
s_mobs.Activated:Connect(function() run_scan("mobs") end)
s_quest.Activated:Connect(function() run_scan("quests") end)
s_isl.Activated:Connect(function() run_scan("islands") end)
s_chest.Activated:Connect(function() run_scan("chests") end)
s_all.Activated:Connect(function() run_scan("all") end)
s_gui.Activated:Connect(function() run_scan("gui") end)
s_vis.Activated:Connect(function()
	GUIX.visible_only = not GUIX.visible_only
	paint_toggle(s_vis, GUIX.visible_only)
	s_vis.Text = GUIX.visible_only and "Visible only" or "All GUI"
	set_status(GUIX.visible_only and "Scan GUI: only objects visible on screen." or "Scan GUI: every object, including hidden ones (can be thousands).")
end)
do -- Tap GUI: hides this window, tap any GUI of the game, get its name + path + Lua path
	local GuiService = game:GetService("GuiService")
	local s_tap = scan_button("Tap GUI", 14, C.accent2)
	local pick_mode, pick_token = false, 0
	local hint = new("TextLabel", { Text = "Chạm vào GUI cần dò  |  chạm nút SPY để huỷ", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = C.accent, Size = UDim2.fromOffset(340, 30), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 50), Visible = false, ZIndex = 50 }, gui)
	corner(hint, 8)

	local function end_pick()
		pick_mode = false
		pick_token = pick_token + 1
		hint.Visible = false
		main.Visible = true
	end

	-- GetGuiObjectsAtPosition wants coordinates with or without the top-bar inset depending on the ScreenGui, so both are tried
	local function objects_at(x, y)
		local pg = player:FindFirstChild("PlayerGui")
		local out, seen = {}, {}
		if not pg then return out end
		local inset = GuiService:GetGuiInset()
		for _, p in ipairs({ Vector2.new(x, y), Vector2.new(x - inset.X, y - inset.Y) }) do
			local ok, list = pcall(function() return pg:GetGuiObjectsAtPosition(p.X, p.Y) end)
			if ok and type(list) == "table" then
				for _, o in ipairs(list) do
					if not seen[o] and o ~= gui and not o:IsDescendantOf(gui) then
						seen[o] = true
						out[#out + 1] = o
					end
				end
			end
		end
		return out
	end

	local function inside(obj, x, y)
		local ap, as = obj.AbsolutePosition, obj.AbsoluteSize
		return x >= ap.X and x <= ap.X + as.X and y >= ap.Y and y <= ap.Y + as.Y
	end

	s_tap.Activated:Connect(function()
		pick_mode = true
		pick_token = pick_token + 1
		local mine = pick_token
		main.Visible = false
		hint.Visible = true
		task.delay(30, function() if pick_mode and pick_token == mine then end_pick() set_status("Tap GUI: hết 30 giây, đã huỷ.", C.red) end end)
	end)
	fab.Activated:Connect(function() if pick_mode then end_pick() end end) -- the SPY button cancels (it also toggled the window)

	track(UserInputService.InputBegan:Connect(function(input)
		if not pick_mode then return end
		local t = input.UserInputType
		if t ~= Enum.UserInputType.Touch and t ~= Enum.UserInputType.MouseButton1 then return end
		local x, y = input.Position.X, input.Position.Y
		local inset = GuiService:GetGuiInset()
		if inside(fab, x, y) or inside(fab, x - inset.X, y - inset.Y) then return end -- tap on the SPY button: handled above
		local list = objects_at(x, y)
		end_pick()
		local pg = player:FindFirstChild("PlayerGui")
		local lines = { string.format("GUI TẠI ĐIỂM CHẠM (%d, %d): %d đối tượng, trên cùng xếp trước", x, y, #list) }
		local first
		for i, d in ipairs(list) do
			if i > 12 then break end
			local r = GUIX.make(d, pg, GUIX.shown(d, pg))
			if i == 1 then first = r end
			push(r)
			lines[#lines + 1] = string.format("%d. Tên: %s  (%s)", i, d.Name, d.ClassName)
			lines[#lines + 1] = "   Đường dẫn: " .. r.path
			lines[#lines + 1] = "   Lua: " .. r.lua
			if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
				lines[#lines + 1] = string.format("   Chữ: %q", (d.Text:gsub("[\r\n]+", " ")):sub(1, 60))
			end
		end
		if #list == 0 then lines[#lines + 1] = "Không có GUI nào ở điểm đó (chạm trúng 3D hoặc GUI ngoài PlayerGui)." end
		render_results()
		sel_res = first
		res_text.Text = table.concat(lines, "\n")
		if first then copy_text(first.lua, "GUI Lua path (trên cùng)") else set_status("Tap GUI: không thấy GUI.", C.red) end
	end))
end
s_auto.Activated:Connect(function()
	auto_npc = not auto_npc
	paint_toggle(s_auto, auto_npc)
	set_status(auto_npc and "Auto NPC ON: checking for NPCs near you every 4s. Travel to other islands to collect theirs." or "Auto NPC OFF.")
end)
s_list.Activated:Connect(function()
	if #results == 0 then set_status("Run a scan first.", C.red) return end
	local out = {}
	for _, ls in ipairs({ giver_lines(), quest_lines(), island_lines(), gui_tree_lines() }) do
		if #ls > 0 then
			if #out > 0 then out[#out + 1] = "" end
			for _, l in ipairs(ls) do out[#out + 1] = l end
		end
	end
	copy_text(table.concat(out, "\n"), "NPC / quest / island / GUI list")
end)
s_copy.Activated:Connect(function()
	if sel_res and sel_res.lua then copy_text(sel_res.lua, "GUI Lua path")
	elseif sel_res and sel_res.pos then copy_text(to_code(sel_res.pos, 0, {}, 0), "position")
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
	for _, ls in ipairs({ giver_lines(), quest_lines(), island_lines(), gui_tree_lines() }) do
		if #ls > 0 then lines[#lines + 1] = "\n-- " .. table.concat(ls, "\n") end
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
