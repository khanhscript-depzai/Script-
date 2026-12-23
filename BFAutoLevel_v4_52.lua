-- Luau, Roblox executor-side, PlaceId 75616037906915 (Blox Fruits clone).
-- v4.52: bo man hinh getkey (script vao thang). v4.51: man hinh nhap key (getkey) truoc khi vao script; vo MAC DINH danh thuong (khong thu/cam lai) vi thu/cam lai lam vo 0 dame. v4.50: toi uu Combat/vo: dung sat quai hon (bat dau thap, tu ha do cao khi 1.2s khong mat mau, nho do cao da ra dame cho tung vu khi); truoc day do cao co dinh ~8 studs tren quai, vo co tam ngan khong cham toi. v4.49: "Danh nhanh" (vo) mac dinh BAT (config cu bat lai 1 lan); vo uu tien M1Remote. v4.48: kiem va trai (moi tool khong phai vo) LUON thu ve + cam lai moi don (cach duy nhat tung ra don voi kiem/trai: v4.18-v4.19), khong nhip toi thieu; nut "Danh nhanh" chi con dieu khien VO. v4.47: TU DO cach danh cho tung tool: thu lan luot remote (theo STYLES, M1Remote, Remote, remote khac trong tool) roi Activate; 3s toi gan quai ma khong mat mau thi doi cach va bao tren man hinh; cach nao lam mat mau thi giu. v4.46: nut "Danh nhanh" tra ve cach da chay tot (v4.19/v4.42): thu tool ve roi cam lai moi don, cho CA vo, kiem, trai, khong nhip toi thieu; bo kieu Activate. Tat nut = danh thuong voi nhip toi thieu theo spy (v4.45). v4.45: tab "Cai dat farm" rieng (khong chung voi tab cay), tu cong diem (RequestAddStat) + tu bat Buso (EquipBuso) theo spy 19/12, menu kieu moi (o vuong vang, o tim kiem, tieu de tab), trai (Light-Light) danh bang FireServer co nhip toi thieu theo spy. v4.44: nut "Danh nhanh" (Tool:Activate) thay cho nut Fast Attack Super cu: bo nut Super + thanh Vu khi 2 (khong con thu/cam lai hay doi luan phien). v4.43: chong khoa (auto_speed) mac dinh TAT vi anti cua game yeu (config cu bat lai 1 lan, bat lai o tab Chinh neu can); them che do "bam man hinh" (Tool:Activate) de so sanh. v4.42: Fast Attack Super BAT -> vo cung danh nhanh (thu/cam lai nhu kiem va trai); TAT -> vo danh binh thuong voi nhip toi thieu theo spy. Kiem va trai giu nguyen. v4.41: Combat doi sang M1Remote 1..4 (spy 17/12, buoc 0.50-0.64s): gui nhanh hon 0.5s/don bi server khoa -> bo chong khoa nghi 5.5s nhieu lan; them min_step theo vo, bao khi bi khoa. v4.40: menu mac dinh co anh nen + cau vong (config cu duoc bat lai 1 lan); chi danh khi da toi gan quai (het khoa/giam toc do danh luc bay); bot lag: cache spawn / mob song / noclip; bao khi khong tim thay vu khi. v4.39: anh chinh thuc 135592383092587 cho logo, nut tron nho va nen menu. v4.38: nut tron nho giu anh 121781712611489 (chu KS la TextLabel trong code, da xoa o v4.36; v4.37 doi anh la khong can). v4.36: bo chu "KS" de len nut tron nho (fab), chi con anh. v4.35: Fast Attack Super mac dinh TAT (config cu cung duoc dat ve tat 1 lan, bat lai o tab Chinh). v4.34: VO (Combat/Electric/Black Leg/Water Kung Fu) khong con dung Fast Attack Super (khong thu/cam lai, khong luan phien): danh nhu binh thuong, nhip toi thieu 0.34s + nhip nghi cuoi combo; kiem va trai giu nguyen. v4.33: anh nen menu doi sang rbxassetid 135592383092587 (logo + nut KS giu 121781712611489). v4.32: menu: anh nen + logo + nut KS dung anh rbxassetid 121781712611489, vien cau vong xoay (menu, nut KS, logo, duong ke tieu de), hang/khung ban trong suot; bat/tat o tab Khac. v4.31: chong nghen: dang trung don ma server ngung nhan -> nghi 5.5s (khong gui don, khong equip lai) roi danh cham lai; bo kieu thu nhanh dan. v4.30: bo moc 60s; nhan lai quest khi dong tien do tren HUD quest BIEN MAT (quest xong / mat) hoac server bao x/y du. v4.29: khong nhan lai quest khi dem kill cua script da du nhung server van con quai (doc tien do (x/y) tren HUD quest, dong bo lai bo dem). v4.28: quest Prisoner / Dangerous Prisoner (Lv190-210) bi bo qua vi khong co bai quai (vi tri mau Head Jailer lam script tuong co bai) -> tu 190 farm quest dao troi (SkyQuest) cho toi khi toi quest khac. v4.27: Vu khi 1 mac dinh "Auto" = tool dang cam tren tay (khong can chon); Vu khi 2 de "-" = giong vu khi 1. v4.26: Fast Attack Super: hai thanh vu khi TRUNG nhau (hoac thanh 2 trong) = moi don tat tool roi cam lai (Unequip + Equip) roi danh. v4.25: bo nut "cam len roi cat" (reequip + equip_wait); "Doi Kiem/Combat" thanh "Fast Attack Super", mac dinh BAT; hai thanh vu khi deu chon duoc vo / kiem / trai; them Black Leg + Water Kung Fu vao STYLES (M1Remote 1..3, chua co spy). v4.24: nut "cam len -> danh -> tat" thanh chu ky 2 pha that su (cam len, cho equip_wait, danh, cat vao Backpack, lap lai) thay vi Unequip+Equip cung 1 khung. v4.23: Pipe vao STYLES (M1Remote 1..4, spy 16/12); nut bat/tat "cam lai moi don" (re-equip) de so sanh khi melee khong ra dame. v4.22: tool la co M1Remote (kiem Pipe...) gui FireServer(combo) nhu Electric thay vi Activate; them lai thanh m1_combo + goc gap; chan doan 0 dame tinh tu luc toi gan quai, ghi duong danh dang dung. v4.21: them vi tri QUAI cua quest Lv1-750 (scan 15/12) lam diem bay toi khi chua thay quai/spawn; chan doan "0 dame" trong tran. v4.20: them vi tri NPC quest tu scan 15/12 (Lv 1-750), dung du phong khi chua thay NPC va chua luu vi tri. v4.19: moi don = thu tool ve roi cam lai roi danh (mac dinh cho vo/kiem/trai, khong can chon 2 thanh giong nhau); bo cac toggle activate_unknown/sword_remote/platform_stand/m1_combo va thanh nhip thuong/nhanh, chi con 1 thanh "Nhip danh" (swap_int). v4.18: kiem (tool la chi co Remote, khong co M1Remote) gui Remote:FireServer(1) theo spy cu thay vi Activate; toggle tat PlatformStand. v4.17: chon CA HAI thanh vu khi la cung 1 tool + bat swap = che do re-equip: moi don thu tool ve roi cam lai roi danh (ap dung cho vo, kiem, trai). v4.16: tu the nam ngang tu het han sau 0.25s neu vong danh dung/loi (khong con ghim vi tri cu), tha tu the truoc khi bay toi quai moi. v4.15: nam ngang (90 do) duoc giu moi khung hinh + PlatformStand trong luc danh, het cai canh dung thang giua 2 nhip 0.06s. v4.14: kiem/trai la (khong co trong STYLES) danh bang Tool:Activate() de script cua game tu gui dung remote + combo; combo dem rieng tung tool (khong reset khi swap); swap cho equip xong moi doi tool. v4.13: luon gap nguoi 90 do (bo toggle/slider, khong con dung thang). v4.12: farm level cung gap 90 do mac dinh (config cu duoc chuyen 1 lan). v4.11: gap nguoi mac dinh BAT khi farm level (60 do, chinh trong menu); farm keo luon gap toi da 90 do. v4.10: nhip danh ha toi 0.01s (san cu 0.30 da bo; Heartbeat gui toi da 1 don/khung hinh) + che do "gap nguoi" (nghieng than ve phia truoc khi danh). v4.9: + Fix lag (Misc > Hieu nang): xoa texture/decal, vat lieu Smooth, tat hat/hieu ung/bong, khoi phuc khi tat hoac go script. v4.8: moi vo/trai co remote + so combo rieng (Electric: M1Remote 1..3, Light-Light: M1Remote 1..4, Combat: Remote 1..5), theo spy 14/12. v4.7: sua loi thieu dau phay trong SAVED (menu khong hien). v4.6: kiem/fruit cung dung tren dau quai nhu Combat. v4.5: kiem/fruit danh bang Remote:FireServer(1) (theo spy), dung yen sat quai. v4.4 (da bo aim/tool_height). v4.3: dung thang nguoi khi danh + doi Kiem/Combat (thu nghiem). v4.2: + Candy Farm (tab Main). v4: sidebar menu (Main/Teleport/Shop/Visual/Misc), island teleport (positions from the scan file), player ESP + fruit ESP.
-- Farm/combat/candy/chest logic is unchanged from fix3.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local env = (getgenv and getgenv()) or _G
if env.BFAutoLevel and env.BFAutoLevel.stop then pcall(env.BFAutoLevel.stop) end

local player = Players.LocalPlayer
local alive, enabled, loop_running = true, false, false
local conns = {}
local function track(c) conns[#conns + 1] = c return c end

local UI_IMAGE_ID = "rbxassetid://135592383092587" -- logo + nut tron nho (anh chinh thuc)
local UI_BG_ID = "rbxassetid://135592383092587" -- menu background image
local AUTO_WEAPON = "Auto (weapon in hand)" -- weapon_name sentinel: use the tool the player is holding when the farm starts
local cfg = {
	lang = "vi",
	toggle_key = Enum.KeyCode.L,
	menu_key = Enum.KeyCode.RightShift,
	skip_boss_quests = true,
	go_to_giver = true,
	travel_speed = 260,
	attack_interval = 0.40,
	combo_max = 5,
	fps_boost = false,
	ui_v = 0,
	ui_image = true,
	ui_rainbow = true,
	m1_combo = 3,
	bend_angle = 90,
	stand_distance = 2,
	height_offset = 6,
	target_timeout = 12,
	weapon_name = AUTO_WEAPON,
	auto_range = true,
	range_max = 25,
	bring_mobs = false,
	pull_radius = 120,
	pull_distance = 3.5,
	fast_attack = true,
	fast_interval = 0.34,
	burst = 1,
	auto_speed = false,
	click_mode = false,
	auto_stat = false,
	stat_melee = true,
	stat_defense = false,
	stat_sword = false,
	stat_gun = false,
	stat_fruit = false,
	stat_burst = 3,
	auto_buso = false,
	min_interval = 0.06,
	auto_candy = false,
	candy_farm = false,
	swap_weapon = false,
	weapon2 = "",
	swap_interval = 0.22,
	candy_isle = "Marine + Pirate",
	candy_radius = 700,
	candy_swap = 8,
	auto_buy = false,
	candy_cat = 1,
	candy_idx = 1,
	auto_chest = false,
	chest_tele = true,
	chest_range = 3000,
	boss_wait = 12,
	-- teleport
	tp_instant = false,
	tp_speed = 600,
	tp_ground = true,
	-- esp
	esp_player = false,
	esp_box = true,
	esp_name = true,
	esp_dist = true,
	esp_health = true,
	esp_max = 2000,
	esp_fruit = false,
	fruit_deep = false,
	fruit_pattern = "Fruit",
	quest_npc_pos = {},
}
local SAVED = { "lang", "skip_boss_quests", "go_to_giver", "travel_speed", "attack_interval", "combo_max", "ui_v", "click_mode", "auto_stat", "stat_melee", "stat_defense", "stat_sword", "stat_gun", "stat_fruit", "stat_burst", "auto_buso", "m1_combo", "bend_angle", "fps_boost", "stand_distance", "height_offset", "target_timeout", "weapon_name", "auto_range", "range_max", "bring_mobs", "pull_radius", "pull_distance", "fast_attack", "fast_interval", "burst", "auto_speed", "candy_cat", "candy_idx", "candy_isle", "candy_radius", "candy_swap", "swap_weapon", "weapon2", "swap_interval", "chest_tele", "chest_range", "boss_wait", "tp_instant", "tp_speed", "tp_ground", "esp_player", "esp_box", "esp_name", "esp_dist", "esp_health", "esp_max", "esp_fruit", "fruit_deep", "fruit_pattern", "ui_image", "ui_rainbow" }

-- Vi tri NPC nhan quest lay tu cac file Scan_*.txt (15/12), chi quest Lv 1-750. Chi khi ten NPC khop ten quest (kieu "<Ten> Quest Giver").
-- Dung lam du phong: thu tu uu tien khi bay toi NPC = vi tri da luu (cfg.quest_npc_pos) > NPC tim thay trong workspace > bang nay.
-- Cac NPC quest khac (Jungle, Buggy, Desert, Snow, MarineQuest2, Sky, Impel, Prisoner, Magma, Fishman, SkyExp1/2, Fountain, Area1) CHUA co vi tri chac chan
-- trong scan: dung nut luu vi tri NPC khi dung canh NPC, hoac quet lai o do. NPC trong scan chua ro quest nao (tham khao, khong dung):
--   Desert Adventurer (894.489, 5.140, 4392.434) | Pirate Adventurer (-1141.075, 4.100, 3831.550) | Parlus (-4929.188, 95.060, 3869.826)
--   Marine (-5039.586, 27.350, 4324.680) | Head Jailer (4856.211, 4.949, 746.727) | Military Detective (4853.362, 4.350, 717.711)
--   Hasan (1320.373, 15.014, 4486.446) | Sky Adventurer (-4839.530, 716.369, -2619.442) | Mole (-4721.889, 843.875, -1949.966)
--   Living Skeleton (-5461.577, 7.905, 8877.755) | The Mayor (-5313.370, 10.950, 8515.294) | Marine Recruiter (902.386, 6.307, 1305.656)
local SEED_QUEST_NPC = {
	BanditQuest1   = Vector3.new(1059.3719482422, 17.450000762939, 1550.4229736328),   -- Bandit Quest Giver
	MarineQuest    = Vector3.new(-2708.5769042969, 23.218999862671, 2105.3479003906),  -- Marine Quest Giver
	ColosseumQuest = Vector3.new(-1580.0469970703, 6.0870480537415, -2986.4750976562), -- Colosseum Quest Giver
}

-- Vi tri QUAI theo ten (lay tu dong "NOT the NPC: nearest '<quai>'" trong Scan_*.txt, quest Lv 1-750). Chi dung lam diem bay toi khi khong co mob song
-- va khong co diem spawn nao tim duoc (ban do xa, chua stream). Khi toi noi mob/spawn load ra thi script tu dung vi tri that.
local SEED_ENEMY_POS = {
	["Bandit"] = Vector3.new(1232.515625, 15.4453125, 1539.8046875), -- Lv0 BanditQuest1#1
	["Trainee"] = Vector3.new(-2966.09375, 38.3515625, 2319.3125), -- Lv0 MarineQuest#1
	["Monkey"] = Vector3.new(-1743.06640625, 20.1875, -90.65625), -- Lv10 JungleQuest#1
	["The Gorilla King"] = Vector3.new(-1088.76171875, 6.03515625, -488.55859375), -- Lv20 JungleQuest#3
	["Pirate"] = Vector3.new(-1269.515625, 3.453125, 3857.15625), -- Lv30 BuggyQuest1#1
	["Brute"] = Vector3.new(-1248.2222900391, 13.88330078125, 4255.501953125), -- Lv40 BuggyQuest1#2
	["Desert Bandit"] = Vector3.new(859.8154296875, 5.1480102539062, 4488.0595703125), -- Lv60 DesertQuest#1
	["Desert Officer"] = Vector3.new(1578.3664550781, 7.8850722312927, 4299.2333984375), -- Lv75 DesertQuest#2
	["Snow Bandit"] = Vector3.new(1199.328125, 85.96875, -1329.0390625), -- Lv90 SnowQuest#1
	["Snowman"] = Vector3.new(1035.98046875, 104.46484375, -1489.359375), -- Lv100 SnowQuest#2
	["Yeti"] = Vector3.new(1145.99609375, 105.65234375, -1527.734375), -- Lv105 SnowQuest#3
	["Chief Petty Officer"] = Vector3.new(-4989.3134765625, 19.349975585938, 3947.6398925781), -- Lv120 MarineQuest2#1
	["Vice Admiral"] = Vector3.new(-5142.4833984375, 98.718688964844, 4447.4291992188), -- Lv130 MarineQuest2#2
	["Sky Bandit"] = Vector3.new(-4944.96875, 276.76416015625, -2784.9055175781), -- Lv150 SkyQuest#1
	["Dark Master"] = Vector3.new(-5234.1801757812, 387.34997558594, -2367.0141601562), -- Lv175 SkyQuest#2
	["Warden"] = Vector3.new(5278.0463867188, 2.7100830078125, 944.10119628906), -- Lv200 ImpelQuest#1
	["Chief Warden"] = Vector3.new(5206.9267578125, 2.7037353515625, 814.97583007812), -- Lv225 ImpelQuest#2
	["Toga Warrior"] = Vector3.new(-2128.4140625, 5.984375, -2853.25), -- Lv250 ColosseumQuest#1
	["Gladiator"] = Vector3.new(-1483.703125, 6.3125, -3195.2109375), -- Lv275 ColosseumQuest#2
	["Military Soldier"] = Vector3.new(-5565.6015625, 7.2884521484375, 8327.5693359375), -- Lv300 MagmaQuest#1
	["Military Spy"] = Vector3.new(-5787.0053710938, 75.826293945312, 8651.6630859375), -- Lv325 MagmaQuest#2
	["God's Guard"] = Vector3.new(-4820.5673828125, 841.98516845703, -2049.0153808594), -- Lv450 SkyExp1Quest#1
	["Shanda"] = Vector3.new(-7595.154296875, 5544.1909179688, -653.55700683594), -- Lv475 SkyExp1Quest#2
	["Royal Squad"] = Vector3.new(-7527.9501953125, 5605.576171875, -1539.0130615234), -- Lv525 SkyExp2Quest#1
	["Royal Soldier"] = Vector3.new(-7772.3754882812, 5607.6518554688, -1775.0435791016), -- Lv550 SkyExp2Quest#2
	["Galley Pirate"] = Vector3.new(5297.078125, 37.365783691406, 3976.8173828125), -- Lv625 FountainQuest#1
	["Galley Captain"] = Vector3.new(5352.0083007812, 37.530029296875, 4929.3989257812), -- Lv650 FountainQuest#2
	-- XAP XI (khong co trong scan): Prisoner / Dangerous Prisoner (Lv190-210) o nha tu Impel Down, lay vi tri Head Jailer (4856, 5, 747) de bay toi truoc.
	["Prisoner"] = Vector3.new(4856.2109375, 4.9489998817444, 746.72698974609),
	["Dangerous Prisoner"] = Vector3.new(4856.2109375, 4.9489998817444, 746.72698974609),
}

-- Enemies of quests that have NO mob field in this game (reported by the user: nothing to farm at Lv190 PrisonerQuest). pick_quest ignores these quests,
-- so from level 190 the farm stays on the best quest that does have mobs (the sky island SkyQuest) instead of flying to an empty prison.
local NO_FIELD_ENEMIES = {
	["Prisoner"] = true,
	["Dangerous Prisoner"] = true,
}

local LANG = {
	en = {
		title = "KHÁNH SCRIPT (BETA)",
		subtitle = "L = farm | RShift = menu",
		ready = "Ready.",
		tab_main = "Main",
		tab_farmset = "Farm Settings",
		sec_quest_set = "Quest & travel",
		sec_addstat = "Auto stats",
		auto_stat = "Auto add stat points",
		stat_melee = "Melee",
		stat_defense = "Defense",
		stat_sword = "Sword",
		stat_gun = "Gun",
		stat_fruit = "Blox Fruit",
		stat_burst = "Points per tick",
		sec_haki = "Haki",
		auto_buso = "Auto Buso Haki",
		search_ph = "Search section or function",
		tab_teleport = "Teleport",
		tab_shop = "Shop",
		tab_visual = "Visual",
		tab_misc = "Misc",
		sec_autofarm = "Auto Farm",
		sec_chest = "Auto Chest",
		sec_candyfarm = "Candy Farm (kill mobs)",
		candy_farm = "Auto Farm Candy",
		candy_isle = "Island",
		candy_radius = "Farm radius around island (studs)",
		candy_swap = "Switch island every N kills",
		st_candy = "Candies (gained)",
		sec_farm_settings = "Farm Settings",
		sec_stats = "Stats",
		sec_candy = "Candy Dealer",
		sec_tp = "Teleport Settings",
		sec_islands = "Islands",
		sec_pesp = "Player ESP",
		sec_fesp = "Fruit ESP",
		sec_general = "General",
		sec_perf = "Performance",
		fps_boost = "Fix lag (remove textures, effects, shadows)",
		status = "Status",
		select_weapon = "Weapon 1 (Auto = the one in your hand)",
		auto_level = "Auto Farm Level  (L)",
		skip_boss = "Skip boss quests",
		fly_giver = "Fly to the quest giver first",
		travel_speed = "Travel speed (studs/s)",
		give_up = "Give up on an enemy after (s)",
		save_npc = "Save my position as this quest's NPC",
		normal_int = "Normal interval (s)",
		fast_attack = "Fast attack",
		fast_int = "Fast interval (s)",
		swap_weapon = "Fast Attack Super (alternates Weapon 1 / Weapon 2 every hit; same weapon in both = unequip and re-equip every hit)",
		click_mode = "Fast Attack (melee, experimental)",
		select_weapon2 = "Weapon 2 (- = same as Weapon 1)",
		swap_int = "Attack interval (s)",
		m1_combo = "Combo hits for other M1 weapons (sword...)",
		bend_angle = "Bend angle (deg, 0 = standing)",
		auto_speed = "Anti-lockout: pause 5s + slow down when the server stops taking hits",
		combo_len = "Combo length",
		stand_dist = "Stand distance / start (studs)",
		height_off = "Height above mob head (studs)",
		bend = "Bend over while attacking",
		bend_angle = "Bend angle (deg)",
		auto_reach = "Auto reach (find max hit distance)",
		max_reach = "Max reach (studs)",
		bring_mobs = "Bring mobs to me",
		pull_rad = "Pull radius (studs)",
		pull_dist = "Pull distance in front (studs)",
		candies = "Candies",
		selected = "Selected",
		last_result = "Last result",
		check_candy = "Check candies + shop",
		auto_check = "Auto check every 10 s",
		auto_buy = "Auto buy selected when affordable",
		buy_sel = "Buy selected",
		confirm_buy = "Tap again to confirm (spends candies)",
		st_state = "State",
		st_level = "Level",
		st_quest = "Quest",
		st_target = "Target",
		st_kills = "Kills",
		st_attacks = "Attacks sent",
		st_reach = "Reach now",
		st_dps = "Damage rate",
		st_reply = "StartQuest reply",
		unload = "Unload script",
		farm_on = "Auto Farm Level: ON",
		farm_off = "Auto Farm Level: OFF",
		fighting = "Fighting",
		quest = "Quest",
		fly_giver_st = "Flying to quest giver",
		req_quest = "Requesting Quest",
		auto_chest = "Auto collect chests (teleport)",
		chest_tele = "Teleport straight to chest (off = fly)",
		chest_range = "Max chest distance (studs)",
		boss_wait = "Boss quest: wait for spawn (s)",
		st_chests = "Chests collected",
		chest_st = "Collecting chest",
		chest_on = "Auto chest: ON",
		chest_off = "Auto chest: OFF",
		-- teleport
		tp_instant = "Instant teleport (off = fly)",
		tp_speed = "Fly speed (studs/s)",
		tp_ground = "Land on the ground after arriving",
		tp_stop = "Cancel teleport",
		tp_label = "Teleport",
		tp_idle = "Idle",
		tp_going = "Going to",
		tp_landed = "Arrived at",
		tp_noground = "Arrived (no ground found, falling)",
		tp_cancelled = "Teleport cancelled",
		tp_nochar = "No character.",
		tp_farm_off = "Auto farm / chest turned off for teleport",
		-- esp
		esp_player = "Player ESP",
		esp_box = "Box",
		esp_name = "Name",
		esp_dist = "Distance",
		esp_health = "Health",
		esp_max = "Max ESP distance (studs)",
		esp_fruit = "Fruit ESP",
		fruit_deep = "Deep scan (finds more, may lag)",
		fruit_pattern = "Fruit name contains",
		fruit_found = "Fruits found",
		-- misc
		lang_switch = "Language: English / Tiếng Việt",
		ui_image = "Background image",
		ui_rainbow = "Rainbow border",
		keys_lbl = "Hotkeys",
	},
	vi = {
		title = "KHÁNH SCRIPT (BETA)",
		subtitle = "L = farm | RShift = menu",
		ready = "Sẵn sàng.",
		tab_main = "Chính",
		tab_farmset = "Cài đặt farm",
		sec_quest_set = "Quest và di chuyển",
		sec_addstat = "Tự cộng điểm",
		auto_stat = "Tự cộng điểm chỉ số",
		stat_melee = "Cận chiến",
		stat_defense = "Phòng thủ",
		stat_sword = "Kiếm",
		stat_gun = "Súng",
		stat_fruit = "Trái ác quỷ",
		stat_burst = "Số điểm mỗi nhịp",
		sec_haki = "Haki",
		auto_buso = "Tự bật Haki vũ trang (Buso)",
		search_ph = "Tìm mục hoặc chức năng",
		tab_teleport = "Dịch chuyển",
		tab_shop = "Cửa hàng",
		tab_visual = "Hiển thị",
		tab_misc = "Khác",
		sec_autofarm = "Tự cày",
		sec_chest = "Tự lụm rương",
		sec_candyfarm = "Cày kẹo (đánh quái)",
		candy_farm = "Tự cày kẹo",
		candy_isle = "Đảo",
		candy_radius = "Bán kính cày quanh đảo (studs)",
		candy_swap = "Đổi đảo sau N quái",
		st_candy = "Kẹo (đã nhận thêm)",
		sec_farm_settings = "Cài đặt farm",
		sec_stats = "Thống kê",
		sec_candy = "Đổi kẹo",
		sec_tp = "Cài đặt dịch chuyển",
		sec_islands = "Các đảo",
		sec_pesp = "ESP người chơi",
		sec_fesp = "ESP trái ác quỷ",
		sec_general = "Chung",
		sec_perf = "Hiệu năng",
		fps_boost = "Fix lag (xóa texture, hiệu ứng, bóng)",
		status = "Trạng thái",
		select_weapon = "Vũ khí 1 (Auto = đang cầm trên tay)",
		auto_level = "Tự cày Level  (L)",
		skip_boss = "Bỏ qua quest boss",
		fly_giver = "Bay tới NPC nhận quest trước",
		travel_speed = "Tốc độ bay (studs/s)",
		give_up = "Đổi mục tiêu sau (giây)",
		save_npc = "Lưu vị trí hiện tại làm NPC quest này",
		normal_int = "Nhịp đánh thường (s)",
		fast_attack = "Đánh nhanh (Fast attack)",
		fast_int = "Nhịp đánh nhanh (s)",
		swap_weapon = "Fast Attack Super (đổi luân phiên Vũ khí 1 / Vũ khí 2 mỗi đòn; 2 thanh giống nhau = tắt rồi cầm lại mỗi đòn)",
		click_mode = "Đánh nhanh (võ, thử nghiệm)",
		select_weapon2 = "Vũ khí 2 (- = giống Vũ khí 1)",
		swap_int = "Nhịp đánh (s)",
		m1_combo = "Số đòn combo vũ khí M1 khác (kiếm...)",
		bend_angle = "Góc gập người (độ, 0 = đứng)",
		auto_speed = "Chống nghẽn: tự nghỉ 5s + đánh chậm lại khi server ngừng nhận đòn",
		combo_len = "Độ dài combo",
		stand_dist = "Khoảng cách đứng (studs)",
		height_off = "Độ cao trên đầu quái (studs)",
		bend = "Gập người khi đánh",
		bend_angle = "Góc gập (độ)",
		auto_reach = "Tự dò tầm đánh tối đa",
		max_reach = "Tầm đánh tối đa (studs)",
		bring_mobs = "Gom quái lại gần",
		pull_rad = "Bán kính gom quái (studs)",
		pull_dist = "Khoảng cách gom phía trước (studs)",
		candies = "Số kẹo",
		selected = "Đã chọn",
		last_result = "Kết quả gần nhất",
		check_candy = "Kiểm tra kẹo + shop",
		auto_check = "Tự kiểm tra mỗi 10 giây",
		auto_buy = "Tự mua món đã chọn khi đủ kẹo",
		buy_sel = "Mua món đã chọn",
		confirm_buy = "Bấm lần nữa để xác nhận (tốn kẹo)",
		st_state = "Trạng thái",
		st_level = "Cấp độ",
		st_quest = "Nhiệm vụ",
		st_target = "Mục tiêu",
		st_kills = "Đã diệt",
		st_attacks = "Đòn đã đánh",
		st_reach = "Tầm đánh",
		st_dps = "Tốc độ gây dame",
		st_reply = "Phản hồi Quest",
		unload = "Gỡ script",
		farm_on = "Tự cày Level: BẬT",
		farm_off = "Tự cày Level: TẮT",
		fighting = "Đang đánh",
		quest = "Nhiệm vụ",
		fly_giver_st = "Đang bay tới NPC quest",
		req_quest = "Đang nhận quest",
		auto_chest = "Tự lụm rương (tele)",
		chest_tele = "Tele thẳng tới rương (tắt = bay)",
		chest_range = "Khoảng cách rương tối đa (studs)",
		boss_wait = "Quest boss: chờ boss hồi sinh (giây)",
		st_chests = "Rương đã lụm",
		chest_st = "Đang lụm rương",
		chest_on = "Auto rương: BẬT",
		chest_off = "Auto rương: TẮT",
		-- teleport
		tp_instant = "Tele tức thì (tắt = bay)",
		tp_speed = "Tốc độ bay (studs/s)",
		tp_ground = "Đáp xuống đất sau khi tới",
		tp_stop = "Hủy dịch chuyển",
		tp_label = "Dịch chuyển",
		tp_idle = "Rảnh",
		tp_going = "Đang đi tới",
		tp_landed = "Đã tới",
		tp_noground = "Đã tới (không thấy mặt đất, đang rơi)",
		tp_cancelled = "Đã hủy dịch chuyển",
		tp_nochar = "Không có nhân vật.",
		tp_farm_off = "Đã tắt auto farm / rương để dịch chuyển",
		-- esp
		esp_player = "ESP người chơi",
		esp_box = "Khung (Box)",
		esp_name = "Tên",
		esp_dist = "Khoảng cách",
		esp_health = "Máu",
		esp_max = "Khoảng cách ESP tối đa (studs)",
		esp_fruit = "ESP trái ác quỷ",
		fruit_deep = "Quét sâu (thấy nhiều hơn, có thể lag)",
		fruit_pattern = "Tên trái chứa chữ",
		fruit_found = "Số trái tìm thấy",
		-- misc
		lang_switch = "Ngôn ngữ: Tiếng Việt / English",
		ui_image = "Ảnh nền menu",
		ui_rainbow = "Viền cầu vồng",
		keys_lbl = "Phím tắt",
	},
}

local function tr(key)
	local dict = LANG[cfg.lang] or LANG.en
	return dict[key] or LANG.en[key] or key
end

local state = { phase = "Idle", level = "-", quest = "-", quest_name = nil, target = "-", kills = 0, need = 0, reply = "-", attacks = 0, chests = 0, reach = "-", dps = "-" }

local set_enabled, set_chest, save_config, save_npc_here, check_candy, buy_candy, apply_language, teleport_to, cancel_teleport

-- ===================== config file =====================
local FOLDER, FOLDER2, CFG_FILE = "khánh script", "khanh script", "BFAutoLevel.json"
local active_folder
local function write_cfg_file(text)
	if not writefile then return false end
	local order = active_folder and { active_folder } or { FOLDER, FOLDER2 }
	for _, folder in ipairs(order) do
		local ok = pcall(function()
			if makefolder and isfolder and not isfolder(folder) then makefolder(folder) end
			writefile(folder .. "/" .. CFG_FILE, text)
		end)
		if ok then active_folder = folder return true end
	end
	return false
end

local function load_config()
	if not (readfile and isfile) then return end
	for _, folder in ipairs({ FOLDER, FOLDER2 }) do
		local ok, raw = pcall(function()
			local path = folder .. "/" .. CFG_FILE
			if isfile(path) then return readfile(path) end
		end)
		if ok and raw then
			local ok2, data = pcall(function() return HttpService:JSONDecode(raw) end)
			if ok2 and type(data) == "table" then
				for _, k in ipairs(SAVED) do
					if type(data[k]) == type(cfg[k]) then cfg[k] = data[k] end
				end
				if cfg.lang ~= "vi" and cfg.lang ~= "en" then cfg.lang = "vi" end
				if type(data.quest_npc_pos) == "table" then
					for name, p in pairs(data.quest_npc_pos) do
						if type(p) == "table" and tonumber(p[1]) and tonumber(p[2]) and tonumber(p[3]) then
							cfg.quest_npc_pos[name] = Vector3.new(p[1], p[2], p[3])
						end
					end
				end
				return
			end
		end
	end
end
load_config()
-- one-time migration: Fast Attack Super (swap_weapon) becomes the default even if an older config saved it as off
if (tonumber(cfg.ui_v) or 0) < 1 then cfg.ui_v, cfg.swap_weapon = 1, true end
-- one-time: both weapon bars follow the weapon in hand (pick one by hand in the bars any time to override)
if (tonumber(cfg.ui_v) or 0) < 2 then cfg.ui_v, cfg.weapon_name, cfg.weapon2 = 2, AUTO_WEAPON, "" end
-- one-time: anti-lockout guard on
if (tonumber(cfg.ui_v) or 0) < 3 then cfg.ui_v, cfg.auto_speed = 3, true end
-- one-time: Fast Attack Super defaults to OFF (turn it on in the Main tab; the choice is saved afterwards)
if (tonumber(cfg.ui_v) or 0) < 4 then cfg.ui_v, cfg.swap_weapon = 4, false end
-- one-time: menu background image + rainbow border ON by default (you can still switch them off in the Display tab)
if (tonumber(cfg.ui_v) or 0) < 5 then cfg.ui_v, cfg.ui_image, cfg.ui_rainbow = 5, true, true end
-- one-time: anti-lockout guard OFF by default (the game's anti is weak; it can be switched on again in the Main tab)
if (tonumber(cfg.ui_v) or 0) < 6 then cfg.ui_v, cfg.auto_speed = 6, false end
-- one-time: "Fast Attack" (melee) ON by default; swords/fruits always re-equip each hit
if (tonumber(cfg.ui_v) or 0) < 7 then cfg.ui_v, cfg.click_mode = 7, true end
-- one-time: melee attacks normally again (re-equip every hit gave 0 damage with fighting styles); the toggle stays for experiments
if (tonumber(cfg.ui_v) or 0) < 8 then cfg.ui_v, cfg.click_mode = 8, false end
cfg.swap_weapon, cfg.weapon2 = false, "" -- Fast Attack Super da bo: nut "Danh nhanh" (click_mode) thay the
cfg.attack_interval = math.max(tonumber(cfg.attack_interval) or 0.40, 0.01)
cfg.fast_interval = math.max(tonumber(cfg.fast_interval) or 0.34, 0.01)

cfg.burst = 1
cfg.combo_max = math.clamp(math.floor(tonumber(cfg.combo_max) or 5), 1, 5)

-- Island positions: copied from Scan_75616037906915_20261212_111515.txt (PlaceId 75616037906915).
-- Runtime world positions as scanned (not file offsets). 'src' = where the scan read it from.
local ISLANDS = {
	{ name = "Marine Starter (Quest Giver)", pos = Vector3.new(-2708.5769042969, 23.218999862671, 2105.3479003906), src = "NPCs.Marine Quest Giver" },
	{ name = "Middle Town", pos = Vector3.new(-832.37097167969, 34.665000915527, 1621.4780273438), src = "Map.Town" },
	{ name = "Jungle", pos = Vector3.new(-1368.6564941406, 62.200347900391, -56.946823120117), src = "Map.Jungle" },
	{ name = "Pirate Village", pos = Vector3.new(-1087.8247070312, 44.566387176514, 4148.365234375), src = "Map.Pirate" },
	{ name = "Marine Fortress", pos = Vector3.new(-4934.068359375, 165.3850402832, 4324.1044921875), src = "Map.MarineBase" },
	{ name = "Boss Island (MobBoss)", pos = Vector3.new(-2833.5339355469, 36.915355682373, 5464.8715820312), src = "Map.MobBoss" },
	{ name = "Windmill", pos = Vector3.new(1068.0799560547, 34.497001647949, 1442.6820068359), src = "Map.Windmill" },
	{ name = "Desert", pos = Vector3.new(1216.3452148438, 32.102203369141, 4366.6875), src = "Map.Desert" },
	{ name = "Frozen Village", pos = Vector3.new(1254.0190429688, 7.1129999160767, -1464.7559814453), src = "Map.Ice" },
	{ name = "Colosseum", pos = Vector3.new(-1650.7580566406, 56.654998779297, -3169.9309082031), src = "Map.Colosseum" },
	{ name = "Magma Village", pos = Vector3.new(-5563.203125, 118.3570022583, 8656.625), src = "Map.Magma" },
	{ name = "Prison", pos = Vector3.new(5272.0532226562, 64.264999389648, 747.97698974609), src = "Map.Prison" },
	{ name = "Fountain City", pos = Vector3.new(5713.7231445312, 281.52429199219, 4392.4106445312), src = "Map.Fountain" },
	{ name = "Sky Island 1", pos = Vector3.new(-4622.1508789062, 830.77801513672, -1817.2629394531), src = "_WorldOrigin.Locations.Skylands #1" },
	{ name = "Sky Island 2", pos = Vector3.new(-5024.2099609375, 794.39801025391, -2618.6931152344), src = "_WorldOrigin.Locations.Skylands #2" },
	{ name = "Sky Island 3", pos = Vector3.new(-7872.2099609375, 5719.2177734375, -1428.8630371094), src = "_WorldOrigin.Locations.Skylands #3" },
	{ name = "Underwater City (Fishmen)", pos = Vector3.new(61376.1328125, 143.5119934082, 1415.7950439453), src = "Map.Fishmen" },
	{ name = "Teleport Spawn", pos = Vector3.new(32463.00390625, -7.4611768722534, 91.462280273438), src = "Map.TeleportSpawn" },
}

-- ===================== UI =====================
local C = {
	bg = Color3.fromRGB(22, 22, 24), panel = Color3.fromRGB(34, 34, 36), panel2 = Color3.fromRGB(46, 46, 48), off = Color3.fromRGB(62, 62, 64),
	accent = Color3.fromRGB(246, 178, 46), accent2 = Color3.fromRGB(255, 208, 96), red = Color3.fromRGB(200, 50, 50),
	text = Color3.fromRGB(240, 240, 240), dim = Color3.fromRGB(150, 150, 150), line = Color3.fromRGB(52, 52, 54),
}

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function corner(o, r) return new("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function label(parent, text, size, color, font, xalign)
	return new("TextLabel", { BackgroundTransparency = 1, Text = text, TextSize = size, TextColor3 = color or C.text, Font = font or Enum.Font.Gotham, TextXAlignment = xalign or Enum.TextXAlignment.Left }, parent)
end

local gui = Instance.new("ScreenGui")
gui.Name = "BFA_" .. tostring(math.random(100000, 999999))
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.IgnoreGuiInset = true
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

-- ESP draws under the menu (created before `main`, same ZIndex, so the menu is on top)
local esp_layer = new("Frame", { Name = "ESP", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)

local RAINBOW = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
	ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 165, 0)),
	ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 255, 0)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 0)),
	ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 170, 255)),
	ColorSequenceKeypoint.new(0.83, Color3.fromRGB(140, 60, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
})
local UIFX = { grads = {} } -- rotating rainbow strokes; line / line_g = the rainbow rule under the title bar
local apply_theme
local function rainbow_stroke(inst, thickness)
	local st = new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = thickness }, inst)
	local g = new("UIGradient", { Color = RAINBOW }, st)
	UIFX.grads[#UIFX.grads + 1] = { grad = g, stroke = st }
	return st
end

local W, H = 600, 360
local main = new("Frame", { Size = UDim2.fromOffset(W, H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = C.bg, BorderSizePixel = 0, Active = true, ClipsDescendants = true }, gui)
corner(main, 8)
rainbow_stroke(main, 2.5)
-- background image + dark shade (keeps the text readable), both behind every other child
local bg_img = new("ImageLabel", { Name = "BG", BackgroundTransparency = 1, Image = UI_BG_ID, ImageTransparency = 0.05, ScaleType = Enum.ScaleType.Crop, Size = UDim2.fromScale(1, 1), ZIndex = 0 }, main)
corner(bg_img, 8)
local bg_shade = new("Frame", { Name = "Shade", BackgroundColor3 = Color3.fromRGB(8, 8, 12), BackgroundTransparency = 0.4, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 0 }, main)
corner(bg_shade, 8)
local scale = new("UIScale", {}, main)
local cam = workspace.CurrentCamera
if cam then scale.Scale = math.clamp(math.min(cam.ViewportSize.X / (W + 40), cam.ViewportSize.Y / (H + 40)), 0.55, 1) end

-- title bar
local top = new("Frame", { Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = C.bg, BackgroundTransparency = 0.45, BorderSizePixel = 0 }, main)
UIFX.line = new("Frame", { Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, top)
UIFX.line_g = new("UIGradient", { Color = RAINBOW }, UIFX.line)
local title_row = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -150, 1, 0), Position = UDim2.fromOffset(14, 0), ClipsDescendants = true }, top)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, title_row)
local logo = new("ImageLabel", { Image = UI_IMAGE_ID, BackgroundColor3 = C.panel, Size = UDim2.fromOffset(24, 24), ScaleType = Enum.ScaleType.Crop, LayoutOrder = 0 }, title_row)
corner(logo, 12)
rainbow_stroke(logo, 1.5)
local title = label(title_row, tr("title"), 14, C.text, Enum.Font.GothamBold)
title.AutomaticSize, title.Size, title.LayoutOrder = Enum.AutomaticSize.X, UDim2.fromOffset(0, 20), 1
local subtitle = label(title_row, tr("subtitle"), 10, C.dim)
subtitle.AutomaticSize, subtitle.Size, subtitle.LayoutOrder = Enum.AutomaticSize.X, UDim2.fromOffset(0, 20), 2

local function top_btn(text, x, w, color)
	return new("TextButton", { Text = text, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = color or C.text, BackgroundTransparency = 1, Size = UDim2.fromOffset(w, 38), Position = UDim2.new(1, x, 0, 0), AutoButtonColor = false }, top)
end
local btn_close = top_btn("X", -34, 32)
local btn_min = top_btn("-", -66, 32)
local btn_lang = top_btn(cfg.lang == "vi" and "VI" or "EN", -104, 36, C.accent2)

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

-- body: sidebar (left) + pages (right) + footer
local body = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -38), Position = UDim2.fromOffset(0, 38), ClipsDescendants = true }, main)
local side = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0, 146, 1, -36), Position = UDim2.fromOffset(10, 10) }, body)
new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, side)
-- search box (top of the sidebar): filters the tab list and the rows of every page
local search_box = new("TextBox", { Text = "", PlaceholderText = tr("search_ph"), Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.text, PlaceholderColor3 = C.dim, BackgroundColor3 = C.panel2, BorderSizePixel = 0, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 0 }, side)
corner(search_box, 6)
new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 6) }, search_box)
-- title bar of the content panel (name of the open tab, centred)
local head_bar = new("Frame", { BackgroundColor3 = C.panel2, BackgroundTransparency = 0.15, BorderSizePixel = 0, Size = UDim2.new(1, -172, 0, 28), Position = UDim2.fromOffset(164, 8) }, body)
corner(head_bar, 6)
local head_label = label(head_bar, "", 13, C.text, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
head_label.Size = UDim2.fromScale(1, 1)
local pages_holder = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -172, 1, -72), Position = UDim2.fromOffset(164, 42) }, body)
local footer = label(body, tr("ready"), 11, C.dim)
footer.TextStrokeTransparency = 0.55
footer.Size, footer.Position = UDim2.new(1, -24, 0, 18), UDim2.new(0, 12, 1, -22)

local note_id = 0
local function notify(text, color)
	note_id = note_id + 1
	local mine = note_id
	footer.Text, footer.TextColor3 = tostring(text), color or C.accent2
	task.delay(6, function()
		if note_id == mine and footer.Parent then footer.Text, footer.TextColor3 = tr("ready"), C.dim end
	end)
end

local tabs, pages = {}, {}
local current_tab = nil
local function select_tab(name)
	current_tab = name
	for n, page in pairs(pages) do page.Visible = (n == name) end
	for n, info in pairs(tabs) do
		local on = (n == name)
		info.btn.BackgroundColor3 = on and C.panel2 or C.panel
		info.btn.TextColor3 = on and C.text or C.dim
		info.bar.Visible = on
	end
	if tabs[name] then head_label.Text = tr(tabs[name].key) end
end
local tab_order = 0
local function add_tab(id, label_key)
	tab_order = tab_order + 1
	local holder = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 32), LayoutOrder = tab_order }, side)
	local b = new("TextButton", { Text = tr(label_key), Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = C.dim, BackgroundColor3 = C.panel, BackgroundTransparency = 0.3, Size = UDim2.fromScale(1, 1), AutoButtonColor = false, TextXAlignment = Enum.TextXAlignment.Left }, holder)
	corner(b, 6)
	new("UIPadding", { PaddingLeft = UDim.new(0, 18) }, b)
	local bar = new("Frame", { Size = UDim2.fromOffset(3, 18), Position = UDim2.new(0, 4, 0.5, -9), BackgroundColor3 = C.accent, BorderSizePixel = 0, Visible = false, ZIndex = 2 }, holder)
	corner(bar, 2)
	local page = new("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false }, pages_holder)
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, page)
	new("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, page)
	tabs[id] = { btn = b, bar = bar, key = label_key, holder = holder }
	pages[id] = page
	b.Activated:Connect(function() select_tab(id) end)
	return page
end

local localized_items = {}
local function reg_key(obj, key)
	localized_items[#localized_items + 1] = { obj = obj, key = key }
end

local function make_row(page, h)
	local r = new("Frame", { Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = C.panel, BackgroundTransparency = 0.25, BorderSizePixel = 0 }, page)
	corner(r, 6)
	return r
end

local function add_section(page, key)
	local f = new("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1 }, page)
	local l = label(f, tr(key), 15, C.text, Enum.Font.GothamBold)
	l.Size, l.Position, l.TextYAlignment = UDim2.new(1, -4, 1, 0), UDim2.fromOffset(2, 0), Enum.TextYAlignment.Bottom
	reg_key(l, key)
end

local function add_toggle(page, key, initial, on_change)
	local r = make_row(page, 36)
	local l = label(r, tr(key), 13) l.Size, l.Position = UDim2.new(1, -60, 1, 0), UDim2.fromOffset(12, 0)
	l.TextTruncate = Enum.TextTruncate.AtEnd
	reg_key(l, key)
	-- square checkbox: grey outline when off, amber fill when on
	local box = new("TextButton", { Text = "", Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -34, 0.5, -11), BackgroundColor3 = C.bg, AutoButtonColor = false }, r)
	corner(box, 5)
	local stroke = new("UIStroke", { Color = Color3.fromRGB(130, 130, 130), Thickness = 1.5 }, box)
	local fill = new("Frame", { Size = UDim2.fromOffset(14, 14), Position = UDim2.new(0.5, -7, 0.5, -7), BackgroundColor3 = C.accent, BorderSizePixel = 0, Visible = false }, box)
	corner(fill, 3)
	local function paint(v)
		fill.Visible = v
		stroke.Color = v and C.accent or Color3.fromRGB(130, 130, 130)
	end
	local value = initial and true or false
	paint(value)
	local function set(v, silent)
		value = v and true or false
		paint(value)
		if not silent then on_change(value) end
	end
	box.Activated:Connect(function() set(not value) end)
	return set
end

local function add_slider(page, key, min, max, step, initial, on_change)
	local r = make_row(page, 38)
	local l = label(r, tr(key), 13) l.Size, l.Position = UDim2.new(0.55, -50, 1, 0), UDim2.fromOffset(12, 0)
	l.TextTruncate = Enum.TextTruncate.AtEnd
	reg_key(l, key)
	local val = label(r, "", 12, C.text, Enum.Font.GothamBold, Enum.TextXAlignment.Right) val.Size, val.Position = UDim2.fromOffset(44, 38), UDim2.new(0.55, -46, 0, 0)
	local track_f = new("Frame", { Size = UDim2.new(0.45, -14, 0, 6), Position = UDim2.new(0.55, 0, 0.5, -3), BackgroundColor3 = C.off, BorderSizePixel = 0 }, r) corner(track_f, 3)
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.accent, BorderSizePixel = 0 }, track_f) corner(fill, 3)
	local knob = new("Frame", { Size = UDim2.fromOffset(12, 12), BackgroundColor3 = Color3.fromRGB(230, 230, 230), BorderSizePixel = 0, ZIndex = 2 }, track_f) corner(knob, 6)
	local hit = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.new(0.45, 0, 1, 0), Position = UDim2.fromScale(0.55, 0) }, r)
	local function paint(v)
		local pct = (v - min) / (max - min)
		fill.Size, knob.Position, val.Text = UDim2.fromScale(pct, 1), UDim2.new(pct, -6, 0.5, -6), tostring(v)
	end
	local function set(v)
		v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
		v = math.floor(v * 1000 + 0.5) / 1000
		paint(v)
		on_change(v)
	end
	local function apply(x) set(min + math.clamp((x - track_f.AbsolutePosition.X) / math.max(track_f.AbsoluteSize.X, 1), 0, 1) * (max - min)) end
	local active = false
	hit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then active = true apply(i.Position.X) end
	end)
	track(UserInputService.InputChanged:Connect(function(i)
		if active and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then apply(i.Position.X) end
	end))
	track(UserInputService.InputEnded:Connect(function(i)
		if active and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
			active = false
			if save_config then save_config() end
		end
	end))
	paint(initial)
end

local function add_textbox(page, key, initial, on_change)
	local r = make_row(page, 36)
	local l = label(r, tr(key), 13) l.Size, l.Position = UDim2.new(0.5, -12, 1, 0), UDim2.fromOffset(12, 0)
	reg_key(l, key)
	local box = new("TextBox", { Text = initial, PlaceholderText = "...", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.text, PlaceholderColor3 = C.dim, BackgroundColor3 = C.off, ClearTextOnFocus = false, Size = UDim2.new(0.5, -22, 0, 24), Position = UDim2.new(0.5, 8, 0.5, -12) }, r)
	corner(box, 5)
	box.FocusLost:Connect(function() on_change(box.Text) end)
end

local function add_button(page, key, color, on_click)
	local b = new("TextButton", { Text = tr(key), Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = ((color == nil or color == C.accent) and Color3.fromRGB(24, 24, 24) or Color3.new(1, 1, 1)), BackgroundColor3 = color or C.accent, Size = UDim2.new(1, 0, 0, 34), BorderSizePixel = 0 }, page)
	corner(b, 6)
	reg_key(b, key)
	b.Activated:Connect(on_click)
	return b
end

-- label on the left, value on the right
local function add_status(page, key)
	local r = make_row(page, 30)
	local l = label(r, tr(key), 12, C.dim) l.Size, l.Position = UDim2.new(0, 130, 1, 0), UDim2.fromOffset(12, 0)
	reg_key(l, key)
	local v = label(r, "-", 12, C.text, Enum.Font.GothamMedium) v.Size, v.Position = UDim2.new(1, -150, 1, 0), UDim2.fromOffset(140, 0)
	v.TextTruncate = Enum.TextTruncate.AtEnd
	return v
end

-- title on top, small red value line under it (like the "Status" row in the reference screenshot)
local function add_info(page, key)
	local r = make_row(page, 46)
	local l = label(r, tr(key), 13) l.Size, l.Position = UDim2.new(1, -24, 0, 20), UDim2.fromOffset(12, 5)
	reg_key(l, key)
	local v = label(r, "-", 11, C.accent, Enum.Font.GothamMedium) v.Size, v.Position = UDim2.new(1, -24, 0, 16), UDim2.fromOffset(12, 25)
	v.TextTruncate = Enum.TextTruncate.AtEnd
	return v
end

-- row with a field on the right; tap it to open the option list underneath
local function add_dropdown(page, key, get_options, initial, on_change)
	local holder = new("Frame", { Size = UDim2.new(1, 0, 0, 36), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.panel, BackgroundTransparency = 0.25, BorderSizePixel = 0 }, page)
	corner(holder, 6)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, holder)
	local head = new("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, LayoutOrder = 1 }, holder)
	local l = label(head, tr(key), 13) l.Size, l.Position = UDim2.new(0.5, -12, 1, 0), UDim2.fromOffset(12, 0)
	reg_key(l, key)
	local field = new("TextButton", { Text = tostring(initial), Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.text, BackgroundColor3 = C.off, AutoButtonColor = false, Size = UDim2.new(0.5, -22, 0, 24), Position = UDim2.new(0.5, 8, 0.5, -12), TextTruncate = Enum.TextTruncate.AtEnd }, head)
	corner(field, 5)
	local list = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = false, LayoutOrder = 2 }, holder)
	new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingBottom = UDim.new(0, 8) }, list)
	local function rebuild()
		for _, c in ipairs(list:GetChildren()) do
			if c:IsA("TextButton") then c:Destroy() end
		end
		for i, name in ipairs(get_options()) do
			local b = new("TextButton", { Text = name, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.text, BackgroundColor3 = C.panel2, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = i, AutoButtonColor = true, BorderSizePixel = 0 }, list)
			corner(b, 5)
			b.Activated:Connect(function()
				field.Text = name
				list.Visible = false
				on_change(name)
			end)
		end
	end
	field.Activated:Connect(function()
		if list.Visible then list.Visible = false else rebuild() list.Visible = true end
	end)
end

local function weapon_options()
	local out, seen = {}, {}
	local function add(n)
		if n and n ~= "" and not seen[n] then seen[n] = true out[#out + 1] = n end
	end
	add(AUTO_WEAPON)
	add(cfg.weapon_name)
	local bp = player:FindFirstChild("Backpack")
	if bp then
		for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") then add(t.Name) end end
	end
	local ch = player.Character
	if ch then
		for _, t in ipairs(ch:GetChildren()) do if t:IsA("Tool") then add(t.Name) end end
	end
	return out
end

local function weapon_options2()
	local out = { "-" }
	for _, n in ipairs(weapon_options()) do
		if n ~= AUTO_WEAPON then out[#out + 1] = n end
	end
	return out
end

-- handles the rest of the script needs from the pages below
local set_farm_switch, set_chest_switch, set_auto_buy_sw, set_candy_switch
local buso_last_t = 0
local candy_count_label, candy_sel_label, candy_result_label, candy_list_frame
local main_status, tp_status, fruit_found_label
local st = {}
local isl_rows = {}

do -- Main
	local pg = add_tab("Main", "tab_main")
	add_section(pg, "sec_autofarm")
	main_status = add_info(pg, "status")
	set_farm_switch = add_toggle(pg, "auto_level", false, function(v)
		if v and cfg.candy_farm then
			cfg.candy_farm = false
			if set_candy_switch then set_candy_switch(false, true) end
		end
		if set_enabled then set_enabled(v) end
	end)
	add_button(pg, "save_npc", C.accent, function() if save_npc_here then save_npc_here() end end)

	add_section(pg, "sec_candyfarm")
	set_candy_switch = add_toggle(pg, "candy_farm", false, function(v)
		cfg.candy_farm = v
		if set_enabled then
			set_enabled(v)
			if v and set_farm_switch then set_farm_switch(false, true) end
		end
	end)
	add_dropdown(pg, "candy_isle", function() return { "Marine + Pirate", "Marine Starter (Quest Giver)", "Pirate Village", "Marine Fortress" } end, cfg.candy_isle, function(name)
		cfg.candy_isle = name
		if save_config then save_config() end
	end)
	add_slider(pg, "candy_radius", 200, 1500, 50, cfg.candy_radius, function(v) cfg.candy_radius = v end)
	add_slider(pg, "candy_swap", 1, 30, 1, cfg.candy_swap, function(v) cfg.candy_swap = v end)

	add_section(pg, "sec_chest")
	set_chest_switch = add_toggle(pg, "auto_chest", false, function(v) if set_chest then set_chest(v) else cfg.auto_chest = v end end)
	add_toggle(pg, "chest_tele", cfg.chest_tele, function(v) cfg.chest_tele = v if save_config then save_config() end end)
	add_slider(pg, "chest_range", 200, 8000, 100, cfg.chest_range, function(v) cfg.chest_range = v end)

	add_section(pg, "sec_stats")
	st.phase, st.level, st.quest = add_status(pg, "st_state"), add_status(pg, "st_level"), add_status(pg, "st_quest")
	st.target, st.kills, st.attacks = add_status(pg, "st_target"), add_status(pg, "st_kills"), add_status(pg, "st_attacks")
	st.reach, st.chests, st.dps, st.reply = add_status(pg, "st_reach"), add_status(pg, "st_chests"), add_status(pg, "st_dps"), add_status(pg, "st_reply")
	st.candy = add_status(pg, "st_candy")
end

do -- Farm settings (own tab; the "Main" tab only has the start switches)
	local pg = add_tab("FarmSet", "tab_farmset")
	add_section(pg, "sec_farm_settings")
	add_dropdown(pg, "select_weapon", weapon_options, cfg.weapon_name, function(name)
		cfg.weapon_name = name
		if save_config then save_config() end
		notify("Weapon: " .. name)
	end)
	add_toggle(pg, "click_mode", cfg.click_mode, function(v) cfg.click_mode = v if save_config then save_config() end end)
	add_slider(pg, "swap_int", 0.01, 0.6, 0.01, cfg.swap_interval, function(v) cfg.swap_interval = v end)
	add_toggle(pg, "auto_speed", cfg.auto_speed, function(v) cfg.auto_speed = v if save_config then save_config() end end)
	add_slider(pg, "combo_len", 1, 5, 1, cfg.combo_max, function(v) cfg.combo_max = v end)
	add_slider(pg, "stand_dist", 0, 20, 0.5, cfg.stand_distance, function(v) cfg.stand_distance = v end)
	add_slider(pg, "height_off", 2, 16, 0.5, cfg.height_offset, function(v) cfg.height_offset = v end)
	add_slider(pg, "bend_angle", 0, 90, 5, cfg.bend_angle, function(v) cfg.bend_angle = v end)
	add_slider(pg, "m1_combo", 1, 6, 1, cfg.m1_combo, function(v) cfg.m1_combo = v end)
	add_toggle(pg, "auto_reach", cfg.auto_range, function(v) cfg.auto_range = v if save_config then save_config() end end)
	add_slider(pg, "max_reach", 5, 40, 1, cfg.range_max, function(v) cfg.range_max = v end)
	add_toggle(pg, "bring_mobs", cfg.bring_mobs, function(v) cfg.bring_mobs = v if save_config then save_config() end end)
	add_slider(pg, "pull_rad", 20, 300, 10, cfg.pull_radius, function(v) cfg.pull_radius = v end)
	add_slider(pg, "pull_dist", 2, 15, 0.5, cfg.pull_distance, function(v) cfg.pull_distance = v end)


	add_section(pg, "sec_quest_set")
	add_toggle(pg, "skip_boss", cfg.skip_boss_quests, function(v) cfg.skip_boss_quests = v if save_config then save_config() end end)
	add_toggle(pg, "fly_giver", cfg.go_to_giver, function(v) cfg.go_to_giver = v if save_config then save_config() end end)
	add_slider(pg, "boss_wait", 5, 60, 1, cfg.boss_wait, function(v) cfg.boss_wait = v end)
	add_slider(pg, "travel_speed", 100, 500, 10, cfg.travel_speed, function(v) cfg.travel_speed = v end)
	add_slider(pg, "give_up", 5, 40, 1, cfg.target_timeout, function(v) cfg.target_timeout = v end)

	add_section(pg, "sec_addstat")
	add_toggle(pg, "auto_stat", cfg.auto_stat, function(v) cfg.auto_stat = v if save_config then save_config() end end)
	add_toggle(pg, "stat_melee", cfg.stat_melee, function(v) cfg.stat_melee = v if save_config then save_config() end end)
	add_toggle(pg, "stat_defense", cfg.stat_defense, function(v) cfg.stat_defense = v if save_config then save_config() end end)
	add_toggle(pg, "stat_sword", cfg.stat_sword, function(v) cfg.stat_sword = v if save_config then save_config() end end)
	add_toggle(pg, "stat_gun", cfg.stat_gun, function(v) cfg.stat_gun = v if save_config then save_config() end end)
	add_toggle(pg, "stat_fruit", cfg.stat_fruit, function(v) cfg.stat_fruit = v if save_config then save_config() end end)
	add_slider(pg, "stat_burst", 1, 20, 1, cfg.stat_burst, function(v) cfg.stat_burst = v end)

	add_section(pg, "sec_haki")
	add_toggle(pg, "auto_buso", cfg.auto_buso, function(v)
		cfg.auto_buso = v
		buso_last_t = 0
		if save_config then save_config() end
	end)
end

do -- Teleport
	local pg = add_tab("Teleport", "tab_teleport")
	add_section(pg, "sec_tp")
	tp_status = add_info(pg, "tp_label")
	tp_status.Text = tr("tp_idle")
	add_toggle(pg, "tp_instant", cfg.tp_instant, function(v) cfg.tp_instant = v if save_config then save_config() end end)
	add_slider(pg, "tp_speed", 100, 3000, 50, cfg.tp_speed, function(v) cfg.tp_speed = v end)
	add_toggle(pg, "tp_ground", cfg.tp_ground, function(v) cfg.tp_ground = v if save_config then save_config() end end)
	add_button(pg, "tp_stop", C.red, function() if cancel_teleport then cancel_teleport() end end)
	add_section(pg, "sec_islands")
	for _, dest in ipairs(ISLANDS) do
		local b = new("TextButton", { Text = "", BackgroundColor3 = C.panel, Size = UDim2.new(1, 0, 0, 34), AutoButtonColor = true, BorderSizePixel = 0 }, pg)
		corner(b, 6)
		local nl = label(b, dest.name, 13) nl.Size, nl.Position = UDim2.new(1, -120, 1, 0), UDim2.fromOffset(12, 0)
		local dl = label(b, "", 11, C.accent2, Enum.Font.GothamMedium, Enum.TextXAlignment.Right) dl.Size, dl.Position = UDim2.fromOffset(100, 34), UDim2.new(1, -110, 0, 0)
		b.Activated:Connect(function() if teleport_to then teleport_to(dest) end end)
		isl_rows[#isl_rows + 1] = { dest = dest, dist = dl }
	end
end

do -- Shop (candy dealer)
	local pg = add_tab("Shop", "tab_shop")
	add_section(pg, "sec_candy")
	candy_count_label = add_status(pg, "candies")
	candy_sel_label = add_status(pg, "selected")
	candy_result_label = add_status(pg, "last_result")
	add_button(pg, "check_candy", C.accent, function()
		if check_candy then task.spawn(check_candy) else notify("Not ready yet.", C.red) end
	end)
	add_toggle(pg, "auto_check", false, function(v) cfg.auto_candy = v end)
	set_auto_buy_sw = add_toggle(pg, "auto_buy", false, function(v) cfg.auto_buy = v end)
	local buy_confirm_until = 0
	local candy_buy_btn
	candy_buy_btn = add_button(pg, "buy_sel", C.accent, function()
		if not buy_candy then notify("Not ready yet.", C.red) return end
		if os.clock() < buy_confirm_until then
			buy_confirm_until = 0
			candy_buy_btn.Text = tr("buy_sel")
			task.spawn(buy_candy)
		else
			buy_confirm_until = os.clock() + 4
			candy_buy_btn.Text = tr("confirm_buy")
			task.delay(4, function()
				if candy_buy_btn.Parent and os.clock() >= buy_confirm_until then candy_buy_btn.Text = tr("buy_sel") end
			end)
		end
	end)
	candy_list_frame = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, pg)
	new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, candy_list_frame)
end

do -- Visual (ESP)
	local pg = add_tab("Visual", "tab_visual")
	add_section(pg, "sec_pesp")
	add_toggle(pg, "esp_player", cfg.esp_player, function(v) cfg.esp_player = v if save_config then save_config() end end)
	add_toggle(pg, "esp_box", cfg.esp_box, function(v) cfg.esp_box = v if save_config then save_config() end end)
	add_toggle(pg, "esp_name", cfg.esp_name, function(v) cfg.esp_name = v if save_config then save_config() end end)
	add_toggle(pg, "esp_dist", cfg.esp_dist, function(v) cfg.esp_dist = v if save_config then save_config() end end)
	add_toggle(pg, "esp_health", cfg.esp_health, function(v) cfg.esp_health = v if save_config then save_config() end end)
	add_slider(pg, "esp_max", 200, 10000, 100, cfg.esp_max, function(v) cfg.esp_max = v end)
	add_section(pg, "sec_fesp")
	add_toggle(pg, "esp_fruit", cfg.esp_fruit, function(v) cfg.esp_fruit = v if save_config then save_config() end end)
	add_toggle(pg, "fruit_deep", cfg.fruit_deep, function(v) cfg.fruit_deep = v if save_config then save_config() end end)
	add_textbox(pg, "fruit_pattern", cfg.fruit_pattern, function(t)
		if t ~= "" then cfg.fruit_pattern = t if save_config then save_config() end end
	end)
	fruit_found_label = add_status(pg, "fruit_found")
	fruit_found_label.Text = "0"
end

-- ---------- Fix lag: xoa texture / giam do hoa ----------
-- Bat: moi BasePart -> SmoothPlastic, Reflectance 0, khong do bong; Decal/Texture an; MeshPart.TextureID rong; SurfaceAppearance go ra;
-- hat / vet / tia / lua / khoi tat; Bloom/Blur/SunRays/DepthOfField tat; Lighting.GlobalShadows tat; QualityLevel 1.
-- Gia tri goc duoc luu lai, tat toggle (hoac go script) se khoi phuc. Doi tuong moi spawn trong luc bat cung bi xu ly.
local set_fps_boost
do
	local Lighting = game:GetService("Lighting")
	local saved = {}      -- instance -> { prop = gia_tri_goc }
	local detached = {}   -- { inst = SurfaceAppearance, parent = cha_cu }
	local conns_fps = {}
	local run_id = 0
	local EMITTER = { ParticleEmitter = true, Trail = true, Beam = true, Fire = true, Smoke = true, Sparkles = true }
	local POST = { BloomEffect = true, BlurEffect = true, SunRaysEffect = true, DepthOfFieldEffect = true }

	local function remember(inst, prop)
		local t = saved[inst]
		if not t then t = {} saved[inst] = t end
		if t[prop] == nil then
			local ok, v = pcall(function() return inst[prop] end)
			if ok and v ~= nil then t[prop] = v end
		end
	end

	local function strip(inst)
		local cls = inst.ClassName
		if EMITTER[cls] or POST[cls] then
			remember(inst, "Enabled")
			pcall(function() inst.Enabled = false end)
		elseif inst:IsA("Decal") then -- gom ca Texture
			remember(inst, "Transparency")
			pcall(function() inst.Transparency = 1 end)
		elseif cls == "SurfaceAppearance" then
			local par = inst.Parent
			if par then
				detached[#detached + 1] = { inst = inst, parent = par }
				pcall(function() inst.Parent = nil end)
			end
		elseif inst:IsA("BasePart") and not inst:IsA("Terrain") then
			remember(inst, "Material") remember(inst, "Reflectance") remember(inst, "CastShadow")
			pcall(function()
				inst.Material = Enum.Material.SmoothPlastic
				inst.Reflectance = 0
				inst.CastShadow = false
			end)
			if cls == "MeshPart" then
				remember(inst, "TextureID")
				pcall(function() inst.TextureID = "" end)
			end
		end
	end

	local function scan(id)
		local n = 0
		for _, root in ipairs({ workspace, Lighting }) do
			for _, inst in ipairs(root:GetDescendants()) do
				if id ~= run_id or not alive then return end
				strip(inst)
				n = n + 1
				if n % 300 == 0 then task.wait() end
			end
		end
	end

	local terrain_deco = nil
	local function terrain_water(on)
		local terrain = workspace:FindFirstChildOfClass("Terrain")
		if not terrain then return end
		if on then
			for _, p in ipairs({ "WaterWaveSize", "WaterWaveSpeed", "WaterReflectance" }) do
				remember(terrain, p)
				pcall(function() terrain[p] = 0 end)
			end
			if gethiddenproperty and sethiddenproperty then
				local ok, v = pcall(gethiddenproperty, terrain, "Decoration")
				if ok and type(v) == "boolean" then
					terrain_deco = v
					pcall(sethiddenproperty, terrain, "Decoration", false)
				end
			end
		elseif terrain_deco ~= nil and sethiddenproperty then
			pcall(sethiddenproperty, terrain, "Decoration", terrain_deco)
			terrain_deco = nil
		end
	end

	local function restore()
		for inst, props in pairs(saved) do
			for prop, v in pairs(props) do pcall(function() inst[prop] = v end) end
		end
		saved = {}
		for _, d in ipairs(detached) do
			if d.inst and d.parent and d.parent.Parent then pcall(function() d.inst.Parent = d.parent end) end
		end
		detached = {}
		terrain_water(false)
	end

	set_fps_boost = function(v)
		v = v and true or false
		run_id = run_id + 1
		for _, c in ipairs(conns_fps) do pcall(function() c:Disconnect() end) end
		conns_fps = {}
		if not v then restore() return end
		local id = run_id
		remember(Lighting, "GlobalShadows")
		pcall(function() Lighting.GlobalShadows = false end)
		local ok_r, rendering = pcall(function() return settings().Rendering end)
		if ok_r and rendering then
			remember(rendering, "QualityLevel")
			pcall(function() rendering.QualityLevel = Enum.QualityLevel.Level01 end)
		end
		terrain_water(true)
		for _, root in ipairs({ workspace, Lighting }) do
			conns_fps[#conns_fps + 1] = root.DescendantAdded:Connect(function(inst)
				if id == run_id and alive then pcall(strip, inst) end
			end)
		end
		task.spawn(scan, id)
	end
end

do -- Misc
	local pg = add_tab("Misc", "tab_misc")
	add_section(pg, "sec_general")
	add_status(pg, "keys_lbl").Text = "L = farm | RightShift = menu"
	add_button(pg, "lang_switch", C.accent, function()
		cfg.lang = (cfg.lang == "vi") and "en" or "vi"
		if apply_language then apply_language() end
		if save_config then save_config() end
	end)
	add_toggle(pg, "ui_image", cfg.ui_image, function(v)
		cfg.ui_image = v
		if apply_theme then apply_theme() end
		if save_config then save_config() end
	end)
	add_toggle(pg, "ui_rainbow", cfg.ui_rainbow, function(v)
		cfg.ui_rainbow = v
		if apply_theme then apply_theme() end
		if save_config then save_config() end
	end)
	add_section(pg, "sec_perf")
	add_toggle(pg, "fps_boost", cfg.fps_boost, function(v)
		cfg.fps_boost = v
		set_fps_boost(v)
		if save_config then save_config() end
	end)
	add_button(pg, "unload", C.red, function() env.BFAutoLevel.stop() end)
end
if cfg.fps_boost then set_fps_boost(true) end


-- search: filters the tab list (by tab name) and the rows of every page (by their text)
local function row_matches(row, q)
	local function text_of(o) return (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")) and o.Text:lower() or nil end
	local t0 = text_of(row)
	if t0 and t0:find(q, 1, true) then return true end
	for _, d in ipairs(row:GetDescendants()) do
		local t = text_of(d)
		if t and t ~= "" and t:find(q, 1, true) then return true end
	end
	return false
end
local function apply_search()
	local q = search_box.Text:lower()
	for _, info in pairs(tabs) do
		info.holder.Visible = (q == "") or (tr(info.key):lower():find(q, 1, true) ~= nil)
	end
	for _, page in pairs(pages) do
		for _, row in ipairs(page:GetChildren()) do
			if row:IsA("GuiObject") then
				if q == "" then
					if row:GetAttribute("hid_by_search") then row.Visible = true row:SetAttribute("hid_by_search", nil) end
				elseif row.Visible or row:GetAttribute("hid_by_search") then
					if row_matches(row, q) then
						if row:GetAttribute("hid_by_search") then row.Visible = true row:SetAttribute("hid_by_search", nil) end
					else
						row.Visible = false
						row:SetAttribute("hid_by_search", true)
					end
				end
			end
		end
	end
end
search_box:GetPropertyChangedSignal("Text"):Connect(apply_search)

-- ---------- Tu cong diem + Buso Haki (remote theo spy 19/12) ----------
-- RequestAddStat:FireServer("Melee" | "Defense" | "Sword" | "Gun" | "Blox Fruit", 1)  - game gui 1 diem moi lan bam.
-- EquipBuso:FireServer() / UnequipBuso:FireServer() - hai remote rieng, khong tham so. Spy khong cho biet server co bo qua EquipBuso khi dang bat.
local STAT_LIST = {
	{ key = "stat_melee", name = "Melee" }, { key = "stat_defense", name = "Defense" }, { key = "stat_sword", name = "Sword" },
	{ key = "stat_gun", name = "Gun" }, { key = "stat_fruit", name = "Blox Fruit" },
}
local function game_remote(name)
	local rs = game:GetService("ReplicatedStorage")
	local folder = rs:FindFirstChild("Remotes")
	local r = folder and folder:FindFirstChild(name)
	return (r and r:IsA("RemoteEvent")) and r or nil
end
task.spawn(function()
	while alive do
		task.wait(0.5)
		if cfg.auto_stat then
			local ev = game_remote("RequestAddStat")
			if ev then
				for _, st_ in ipairs(STAT_LIST) do
					if cfg[st_.key] then
						for _ = 1, math.clamp(math.floor(tonumber(cfg.stat_burst) or 3), 1, 20) do
							pcall(function() ev:FireServer(st_.name, 1) end)
						end
					end
				end
			end
		end
	end
end)
track(player.CharacterAdded:Connect(function() buso_last_t = 0 end))
task.spawn(function()
	while alive do
		task.wait(1)
		if cfg.auto_buso and os.clock() - buso_last_t >= 30 then
			local ev = game_remote("EquipBuso")
			local char = player.Character
			if ev and char and char:FindFirstChildOfClass("Humanoid") then
				buso_last_t = os.clock()
				pcall(function() ev:FireServer() end)
			end
		end
	end
end)

select_tab("Main")

apply_language = function()
	btn_lang.Text = cfg.lang == "vi" and "VI" or "EN"
	title.Text = tr("title")
	subtitle.Text = tr("subtitle")
	footer.Text = tr("ready")
	search_box.PlaceholderText = tr("search_ph")
	for _, info in pairs(tabs) do
		info.btn.Text = tr(info.key)
	end
	if current_tab and tabs[current_tab] then head_label.Text = tr(tabs[current_tab].key) end
	for _, item in ipairs(localized_items) do
		item.obj.Text = tr(item.key)
	end
	if tp_status and not tp_status.Text:find("%S") then tp_status.Text = tr("tp_idle") end
end

btn_lang.Activated:Connect(function()
	cfg.lang = (cfg.lang == "vi") and "en" or "vi"
	apply_language()
	if save_config then save_config() end
end)

task.spawn(function()
	while alive and gui.Parent do
		st.phase.Text, st.level.Text, st.quest.Text = state.phase, tostring(state.level), state.quest
		st.target.Text, st.kills.Text = state.target, string.format("%d / %d", state.kills, state.need)
		st.attacks.Text, st.reply.Text, st.reach.Text = tostring(state.attacks), state.reply, state.reach
		st.dps.Text = state.dps
		st.chests.Text = tostring(state.chests)
		main_status.Text = string.format("%s | %s: %s | %s: %d/%d", tostring(state.phase), tr("st_target"), tostring(state.target), tr("st_kills"), state.kills, state.need)
		task.wait(0.25)
	end
end)

local fab = new("ImageButton", { Image = UI_IMAGE_ID, ScaleType = Enum.ScaleType.Crop, BackgroundColor3 = C.accent, Size = UDim2.fromOffset(44, 44), Position = UDim2.new(0, 14, 0.5, -22), ZIndex = 10 }, gui)
corner(fab, 22)
rainbow_stroke(fab, 2.5)

apply_theme = function()
	local on = cfg.ui_rainbow
	for _, e in ipairs(UIFX.grads) do
		e.grad.Enabled = on
		e.stroke.Color = on and Color3.new(1, 1, 1) or Color3.fromRGB(70, 70, 70)
	end
	UIFX.line_g.Enabled = on
	UIFX.line.BackgroundColor3 = on and Color3.new(1, 1, 1) or C.line
	bg_img.Visible, bg_shade.Visible, logo.Visible = cfg.ui_image, cfg.ui_image, cfg.ui_image
	fab.Image = cfg.ui_image and UI_IMAGE_ID or ""
end
apply_theme()
track(RunService.RenderStepped:Connect(function(dt)
	if not cfg.ui_rainbow then return end
	for _, e in ipairs(UIFX.grads) do e.grad.Rotation = (e.grad.Rotation + dt * 90) % 360 end
	UIFX.line_g.Offset = Vector2.new(math.sin(os.clock() * 0.9) * 0.5, 0)
end))
fab.Activated:Connect(function() main.Visible = not main.Visible end)

local minimized = false
btn_min.Activated:Connect(function()
	minimized = not minimized
	body.Visible = not minimized
	main.Size = UDim2.fromOffset(W, minimized and 38 or H)
end)

local function stop()
	if not alive then return end
	alive, enabled = false, false
	if set_fps_boost then pcall(set_fps_boost, false) end
	pcall(function() -- go script giua luc dang nam danh: tra nhan vat ve tu the dung binh thuong
		local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if h then h.PlatformStand = false h.AutoRotate = true end
	end)
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	pcall(function() gui:Destroy() end)
end
btn_close.Activated:Connect(function() env.BFAutoLevel.stop() end)
env.BFAutoLevel = { stop = stop }

-- ===================== logic =====================
local ok_logic, err_logic = pcall(function()

	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local quest_request = remotes:WaitForChild("QuestRequest")
	local enemies_folder = workspace:FindFirstChild("Enemies") or workspace
	local world_origin = workspace:FindFirstChild("_WorldOrigin")
	local spawns_folder = world_origin and world_origin:FindFirstChild("EnemySpawns")

	local function norm(s) return (tostring(s):lower():gsub("[^%a%d]", "")) end
	local function root_of(m) return m and m:FindFirstChild("HumanoidRootPart") end

	local nc_parts, nc_char, nc_t = {}, nil, 0 -- danh sach part cua nhan vat, lam moi moi 1s (truoc day GetDescendants moi khung vat ly)
	track(RunService.Stepped:Connect(function()
		if not alive or not enabled then return end
		local char = player.Character
		if char then
			if char ~= nc_char or os.clock() - nc_t > 1 then
				nc_char, nc_t, nc_parts = char, os.clock(), {}
				for _, part in ipairs(char:GetDescendants()) do
					if part:IsA("BasePart") then nc_parts[#nc_parts + 1] = part end
				end
			end
			for _, part in ipairs(nc_parts) do
				if part.Parent then part.CanCollide = false end
			end
			local root = root_of(char)
			if root then
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
			end
		end
	end))

	local function pos_of(inst)
		if inst:IsA("BasePart") then return inst.Position end
		if inst:IsA("Model") then
			local ok, cf = pcall(function() return inst:GetPivot() end)
			if ok then return cf.Position end
		end
		local part = inst:FindFirstChildWhichIsA("BasePart", true)
		return part and part.Position or nil
	end

	local function brief(v)
		if type(v) == "table" then
			local ok, s = pcall(function() return HttpService:JSONEncode(v) end)
			return ok and s or "<table>"
		end
		return tostring(v)
	end

	save_config = function()
		local data = { quest_npc_pos = {} }
		for _, k in ipairs(SAVED) do data[k] = cfg[k] end
		for name, v in pairs(cfg.quest_npc_pos) do data.quest_npc_pos[name] = { v.X, v.Y, v.Z } end
		local ok, json = pcall(function() return HttpService:JSONEncode(data) end)
		if ok then write_cfg_file(json) end
	end

	-- Chi muc diem spawn (ten + vi tri), lam moi moi 15s: truoc day moi lan goi deu quet ca EnemySpawns bang GetDescendants.
	local spawn_index, spawn_index_t = nil, 0
	local function get_spawn_index()
		if spawn_index and os.clock() - spawn_index_t < 15 then return spawn_index end
		local out = {}
		if spawns_folder then
			for _, sp in ipairs(spawns_folder:GetDescendants()) do
				local p = pos_of(sp)
				if p then out[#out + 1] = { name = sp.Name, pos = p } end
			end
		end
		spawn_index, spawn_index_t = out, os.clock()
		return out
	end

	-- Boss = quest chỉ cần 1 con, hoặc điểm spawn có nhãn [Boss] trong EnemySpawns ("Chief Warden [Lv. 230] [Boss]")
	local function is_boss_enemy(name)
		if not spawns_folder or not name or name == "" then return false end
		local prefix = name .. " ["
		for _, e in ipairs(get_spawn_index()) do
			if e.name:sub(1, #prefix) == prefix and e.name:find("[Boss]", 1, true) then return true end
		end
		return false
	end

	local function load_quests()
		local list, seen = {}, {}
		local mods = ReplicatedStorage:FindFirstChild("Modules")
		local sources = {}
		local a = mods and mods:FindFirstChild("Quests")
		if a and a:IsA("ModuleScript") then sources[#sources + 1] = a end
		local b = ReplicatedStorage:FindFirstChild("QuestData")
		if b and b:IsA("ModuleScript") then sources[#sources + 1] = b end
		for _, mod in ipairs(sources) do
			local ok, data = pcall(require, mod)
			if ok and type(data) == "table" then
				for quest_name, entries in pairs(data) do
					if type(entries) == "table" and quest_name ~= "PlayerHunterQuest" and quest_name ~= "OwnerTask" then
						for index, entry in ipairs(entries) do
							if type(entry) == "table" and type(entry.Task) == "table" and tonumber(entry.LevelReq) then
								local enemy, count = next(entry.Task)
								local key = quest_name .. "#" .. index
								if enemy and tonumber(count) and not seen[key] then
									seen[key] = true
									list[#list + 1] = { quest = quest_name, index = index, req = tonumber(entry.LevelReq), enemy = enemy, count = tonumber(count), boss = (tonumber(count) <= 1) or is_boss_enemy(enemy) }
								end
							end
						end
					end
				end
			end
		end
		if #list == 0 then
			list[#list + 1] = { quest = "MarineQuest", index = 1, req = 1, enemy = "", count = 1 }
		end
		return list
	end

	local quests = load_quests()
	notify(string.format("Loaded %d quest entries.", #quests))

	local function player_level()
		local v = player:FindFirstChild("Level")
		if not v then
			local data = player:FindFirstChild("Data")
			v = data and (data:FindFirstChild("Level") or data:FindFirstChild("Lv"))
		end
		if not v then
			local ls = player:FindFirstChild("leaderstats")
			v = ls and (ls:FindFirstChild("Level") or ls:FindFirstChild("Lv"))
		end
		return (v and tonumber(v.Value)) or 1
	end

	local function spawn_positions(enemy)
		local out = {}
		if not spawns_folder or not enemy or enemy == "" then return out end
		local prefix = enemy .. " ["
		for _, e in ipairs(get_spawn_index()) do
			if e.name == enemy or e.name:sub(1, #prefix) == prefix then out[#out + 1] = e.pos end
		end
		return out
	end

	-- Diem spawn that neu co, khong thi vi tri mau tu scan (SEED_ENEMY_POS).
	local function enemy_spawns(enemy)
		local out = spawn_positions(enemy)
		if #out == 0 and SEED_ENEMY_POS[enemy] then out[1] = SEED_ENEMY_POS[enemy] end
		return out
	end

	-- Danh sach model quai (ke ca da chet) lam moi moi 0.25s; live_enemies loc theo ten + kiem tra lai mau moi lan goi.
	-- Truoc day moi lan goi (pull_mobs goi moi 0.06s) deu GetDescendants ca thu muc Enemies.
	local enemy_models, enemy_models_t = {}, 0
	local function enemy_model_list()
		local now = os.clock()
		if now - enemy_models_t < 0.25 then return enemy_models end
		local list = {}
		local container = workspace:FindFirstChild("Enemies") or enemies_folder
		for _, m in ipairs(container:GetDescendants()) do
			if m:IsA("Model") and m ~= player.Character then list[#list + 1] = m end
		end
		enemy_models, enemy_models_t = list, now
		return list
	end

	local function live_enemies(enemy)
		local out = {}
		for _, m in ipairs(enemy_model_list()) do
			if m.Parent then
				local match_name = (not enemy or enemy == "" or m.Name == enemy or m.Name:find(enemy, 1, true) ~= nil)
				if match_name then
					local hum = m:FindFirstChildOfClass("Humanoid")
					if hum and hum.Health > 0 and root_of(m) then
						out[#out + 1] = m
					end
				end
			end
		end
		return out
	end

	local quest_block = {}  -- ["Quest#index"] = os.clock() hết hạn khoá
	local function qkey(q) return q.quest .. "#" .. q.index end

	local function pick_quest(level, team_name)
		local starter = (team_name == "Marines") and "MarineQuest" or "BanditQuest1"
		local best_loaded, best_any = nil, nil
		for _, q in ipairs(quests) do
			local wrong_team = (q.quest == "MarineQuest" or q.quest == "BanditQuest1") and (team_name ~= nil) and (q.quest ~= starter)
			local blocked = (quest_block[qkey(q)] or 0) > os.clock()
			local boss_skip = q.boss and cfg.skip_boss_quests
			local no_field = NO_FIELD_ENEMIES[q.enemy] == true
			if not wrong_team and q.req <= level and not blocked and not boss_skip and not no_field then
				if not best_any or q.req > best_any.req then
					best_any = q
				end
				if #enemy_spawns(q.enemy) > 0 or #live_enemies(q.enemy) > 0 then
					if not best_loaded or q.req > best_loaded.req then
						best_loaded = q
					end
				end
			end
		end
		return best_loaded or best_any
	end

	local function tween_to(pos)
		local root = root_of(player.Character)
		if not root then return end
		local dist = (root.Position - pos).Magnitude
		if dist < 2 then return end
		local t = math.clamp(dist / math.max(cfg.travel_speed, 50), 0.05, 5)
		local tween = TweenService:Create(root, TweenInfo.new(t, Enum.EasingStyle.Linear), { CFrame = CFrame.new(pos) })
		tween:Play()
		local deadline = os.clock() + t + 0.5
		while tween.PlaybackState == Enum.PlaybackState.Playing and alive and (enabled or cfg.auto_chest) and os.clock() < deadline do
			root.AssemblyLinearVelocity = Vector3.zero
			task.wait(0.04)
		end
		if tween.PlaybackState == Enum.PlaybackState.Playing then tween:Cancel() end
		root.AssemblyLinearVelocity = Vector3.zero
	end

	local function above_head_cframe(target_pos, dist, y_override)
		local y_off = y_override and math.max(y_override, -1) or math.max(cfg.height_offset, 3) -- y_override: do cao tu dieu chinh theo tran (-1..)
		local z_off = math.clamp(dist or cfg.stand_distance, 0, 8)
		local hover_pos = target_pos + Vector3.new(0, y_off, z_off * 0.25)
		-- Thang nguoi: chi xoay quanh truc Y (nhin ngang), khong cui xuong quai nua.
		local flat = Vector3.new(target_pos.X - hover_pos.X, 0, target_pos.Z - hover_pos.Z)
		if flat.Magnitude < 0.05 then flat = Vector3.new(0, 0, -1) end
		local cf = CFrame.lookAt(hover_pos, hover_pos + flat.Unit)
		-- gap nguoi: nghieng than ve phia truoc (dau chui xuong) quanh truc X cua nhan vat.
		-- Goc gap theo cfg.bend_angle (mac dinh 90 = nam ngang; 0 = dung thang de thu xem melee co ra dame khong).
		cf = cf * CFrame.Angles(-math.rad(math.clamp(tonumber(cfg.bend_angle) or 90, 0, 90)), 0, 0)
		return cf
	end

	local function find_giver(quest_name)
		local npcs = workspace:FindFirstChild("NPCs")
		if not npcs then return nil end
		local base = norm((quest_name:gsub("Quest%d*$", "")))
		for _, n in ipairs(npcs:GetDescendants()) do
			local nn = norm(n.Name)
			if nn:find("questgiver", 1, true) and (base == "" or nn:find(base, 1, true)) then
				local p = pos_of(n)
				if p then return p end
			end
		end
		return nil
	end

	save_npc_here = function()
		local root = root_of(player.Character)
		if not state.quest_name then notify("Turn Auto Level on once so a quest is picked.", C.red) return end
		if not root then notify("No character.", C.red) return end
		cfg.quest_npc_pos[state.quest_name] = root.Position
		save_config()
		notify("Saved NPC position for " .. state.quest_name)
	end

	local function accept_quest(q)
		state.phase = tr("quest")
		if cfg.go_to_giver then
			local gp = find_giver(q.quest)
			if gp and not cfg.quest_npc_pos[q.quest] then
				cfg.quest_npc_pos[q.quest] = gp
				save_config()
			end
			gp = cfg.quest_npc_pos[q.quest] or gp or SEED_QUEST_NPC[q.quest]
			if gp then
				state.phase = tr("fly_giver_st")
				tween_to(gp + Vector3.new(0, 3, 0))
			end
		end
		state.phase = tr("req_quest")
		local ok, res = pcall(function()
			return quest_request:InvokeServer("StartQuest", { Table = q.quest, Number = q.index })
		end)
		state.reply = ok and brief(res) or ("error: " .. tostring(res))
	end

	-- Theo spy 14/12 (RemoteSpy_..._20261214_203222): moi vo/trai danh bang remote khac nhau, tham so DUY NHAT la so combo.
	--   Combat      : <Char>.Combat.Remote:FireServer(1..5)
	--   Electric    : <Char>.Electric.M1Remote:FireServer(1..3)  (3 -> 1 cach nhau >= ~0.63s trong spy; 1->2->3 cach ~0.32-0.40s)
	--   Light-Light : <Backpack/Char>["Light-Light"].M1Remote:FireServer(1..4)  (.Remote chi dung cho skill: "Flight", "Bounce")
	-- Tool la thu khac (kiem...) chua co M1Remote trong spy -> giu hanh vi cu: Remote:FireServer(1).
	local STYLES = {
		["Combat"]      = { remote = "M1Remote", combo = 4, melee = true, min_step = 0.52 }, -- spy 17/12: M1Remote 1..4, buoc 0.50-0.64s (truoc 14/12: Remote 1..5, 0.33-0.43s)
		["Electric"]    = { remote = "M1Remote", combo = 3, wrap = 0.65, melee = true },
		["Light-Light"] = { remote = "M1Remote", combo = 4, fruit = true, min_step = 0.40, gaps = { [3] = 0.72, [4] = 0.78 } }, -- spy 16/12: 0.37-0.49s, sau don 3 va 4 cach 0.70-0.78s; trai luon gui FireServer (khong Activate)
		["Pipe"]        = { remote = "M1Remote", combo = 4, wrap = 0.85, min_step = 0.45 }, -- spy 16/12: 1..4, buoc 0.42-0.69s, 4->1 cach 0.85-0.98s
		["Black Leg"]   = { remote = "M1Remote", combo = 3, melee = true }, -- CHUA co spy: gia dinh giong Electric (M1Remote 1..3); neu 0 dame, gui spy cho Black Leg
		["Water Kung Fu"] = { remote = "M1Remote", combo = 3, melee = true }, -- CHUA co spy
	}
	local STYLE_ORDER = { "Combat", "Electric", "Light-Light", "Pipe", "Black Leg", "Water Kung Fu" }
	-- Vo (fighting style) danh nhu binh thuong: khong Fast Attack Super (khong thu ve/cam lai, khong luan phien). Kiem va trai khong bi anh huong.
	local function is_melee_name(name)
		local st_ = STYLES[name]
		return st_ ~= nil and st_.melee == true
	end

	local function attack_remote_of(tool)
		if not tool then return nil end
		local st_ = STYLES[tool.Name]
		local r = st_ and tool:FindFirstChild(st_.remote)
		if not (r and r:IsA("RemoteEvent")) then r = tool:FindFirstChild("M1Remote") end
		if not (r and r:IsA("RemoteEvent")) then r = tool:FindFirstChild("Remote") end
		if not (r and r:IsA("RemoteEvent")) then r = tool:FindFirstChildWhichIsA("RemoteEvent", true) end
		return (r and r:IsA("RemoteEvent")) and r or nil
	end

	local function tool_info(tool)
		if not tool then return nil end
		return { remote = attack_remote_of(tool), tool = tool }
	end

	-- ===== Tu do cach danh (moi tool/tai khoan co the dung remote khac: Combat luc la Remote 1..5, luc la M1Remote 1..4) =====
	-- Thu tu: remote theo STYLES, M1Remote, Remote, remote khac trong tool, cuoi cung Tool:Activate(). 3 giay toi gan quai ma khong mat mau
	-- thi sang cach ke tiep va bao; cach nao lam quai mat mau thi duoc giu (chi trong phien nay).
	local atk_mode_idx, atk_mode_ok, atk_mode_tried = {}, {}, {}
	local function attack_modes(tool)
		local list, seen = {}, {}
		local function add_remote(r)
			if r and r:IsA("RemoteEvent") and not seen[r] then seen[r] = true list[#list + 1] = { kind = "remote", remote = r } end
		end
		local st_ = STYLES[tool.Name]
		if st_ then add_remote(tool:FindFirstChild(st_.remote)) end
		add_remote(tool:FindFirstChild("M1Remote"))
		add_remote(tool:FindFirstChild("Remote"))
		for _, d in ipairs(tool:GetDescendants()) do add_remote(d) end
		list[#list + 1] = { kind = "activate" }
		return list
	end
	local function current_attack_mode(tool)
		local modes = attack_modes(tool)
		local i = atk_mode_idx[tool.Name] or 1
		if i > #modes then i = 1 end
		return modes[i]
	end
	-- Sang cach ke tiep. Tra ve (mo_ta) khi da doi, (nil, true) khi da thu het, nil khi cach hien tai da duoc xac nhan.
	local function advance_attack_mode(tool)
		local name = tool.Name
		if atk_mode_ok[name] then return nil end
		local modes = attack_modes(tool)
		atk_mode_tried[name] = (atk_mode_tried[name] or 1) + 1
		if atk_mode_tried[name] > #modes then
			atk_mode_tried[name], atk_mode_idx[name] = nil, 1
			return nil, true
		end
		local i = ((atk_mode_idx[name] or 1) % #modes) + 1
		atk_mode_idx[name] = i
		local m = modes[i]
		return (m.kind == "activate") and "Activate" or ("remote " .. m.remote.Name)
	end

	-- Tim tool theo ten cfg.weapon_name (trong nguoi roi toi Backpack). Neu khong co thi lay vo da biet (STYLES) truoc, roi moi toi tool bat ky.
	-- "Auto": remember the tool held while the farm is OFF (and once more when it is switched on); it stays fixed during the farm, because
	-- Fast Attack Super keeps swapping what is in hand.
	local held_name = nil
	local function note_held()
		local ch = player.Character
		local t = ch and ch:FindFirstChildOfClass("Tool")
		if t and t.Name ~= held_name then
			held_name = t.Name
			if cfg.weapon_name == AUTO_WEAPON then notify("Auto weapon: " .. t.Name) end
		end
	end
	task.spawn(function()
		while alive do
			if not enabled then note_held() end
			task.wait(0.3)
		end
	end)
	local function weapon1_name()
		if cfg.weapon_name == AUTO_WEAPON then return held_name or "" end
		return cfg.weapon_name
	end

	local function find_weapon_tool(char)
		local bp = player:FindFirstChild("Backpack")
		local wn = weapon1_name()
		local t = wn ~= "" and char:FindFirstChild(wn) or nil
		if t and t:IsA("Tool") then return t, true end
		t = wn ~= "" and bp and bp:FindFirstChild(wn) or nil
		if t and t:IsA("Tool") then return t, false end
		for _, name in ipairs(STYLE_ORDER) do
			t = char:FindFirstChild(name)
			if t and t:IsA("Tool") then return t, true end
		end
		for _, name in ipairs(STYLE_ORDER) do
			t = bp and bp:FindFirstChild(name)
			if t and t:IsA("Tool") then return t, false end
		end
		t = char:FindFirstChildOfClass("Tool")
		if t then return t, true end
		t = bp and bp:FindFirstChildOfClass("Tool")
		return t, false
	end

	local last_equip_t = 0
	local function ensure_weapon()
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum then return nil end
		local tool, equipped = find_weapon_tool(char)
		if not tool then return nil end
		if not equipped and os.clock() - last_equip_t >= 0.35 then
			last_equip_t = os.clock()
			pcall(function() hum:EquipTool(tool) end)
		end
		return tool_info(tool)
	end

	local reach = cfg.stand_distance
	-- Spy: game tự gửi Combat.Remote:FireServer(1..5) cách nhau ~0.33-0.43s (nhanh nhất 0.22s lúc quay 5->1).
	-- Gửi nhanh hơn nhiều -> server nghẽn/cooldown (hiện tượng đứng ~3s). MIN_SWING là sàn cứng.
	local MIN_SWING = 0.01
	-- Anti-lockout guard. Past its limit the server ignores ALL swings for ~5s, lets one through, then blocks again ("0 damage").
	-- Signature: hits were landing, then 4+ swings with no HP loss for >1s (history kept across targets, up to 8s back).
	-- Reaction: stop sending AND stop re-equipping for 5.5s (swings sent during the block can keep it alive), then continue slower:
	-- at least 0.33s (the game's own cadence in the spy) and +0.05s per further lockout. The slower value is kept until you move the
	-- "Nhip danh" slider (that resets what was learned). The script never speeds itself up: every probe past the limit costs ~5s.
	local gov = { iv = nil, base = nil, sent_since_hit = 0, last_hit_t = 0, pause_until = 0, locks = 0 }
	local function base_interval()
		local iv = math.max(tonumber(cfg.swap_interval) or 0.22, MIN_SWING) -- thanh "Nhip danh"
		if gov.base ~= cfg.swap_interval then gov.base, gov.iv = cfg.swap_interval, nil end
		if cfg.auto_speed and gov.iv and gov.iv > iv then iv = gov.iv end
		return math.clamp(iv, MIN_SWING, 1)
	end
	local function gov_tick(now)
		if not cfg.auto_speed or now < gov.pause_until then return end
		local since = now - gov.last_hit_t
		if gov.last_hit_t > 0 and gov.sent_since_hit >= 4 and since > 1.0 and since < 8 then
			gov.locks = gov.locks + 1
			gov.pause_until = now + 5.5
			gov.iv = math.min(math.max((gov.iv or base_interval()) + 0.05, 0.33), 0.8)
			gov.sent_since_hit = 0
			notify(string.format("Server khoa don (lan %d) | nghi 5.5s | nhip moi >= %.2fs", gov.locks, gov.iv), C.red)
		end
	end

	local function boost_ownership()
		pcall(function() if sethiddenproperty then sethiddenproperty(player, "SimulationRadius", math.huge) end end)
		pcall(function() if setsimulationradius then setsimulationradius(math.huge, math.huge) end end)
		pcall(function() player.MaximumSimulationRadius = math.huge end)
	end

	-- Gather point is FIXED for the whole fight (anchor). The old code re-derived it from the player's own position every tick,
	-- so each tick the player rose ~2.5 studs and dragged the mobs up with it ("pulled into the sky").
	local function pull_mobs(enemy_name, root, anchor)
		local n = 0
		for _, m in ipairs(live_enemies(enemy_name)) do
			local r = root_of(m)
			if r and (r.Position - root.Position).Magnitude <= cfg.pull_radius then
				n = n + 1
				local ang = n * 2.4
				local spread = math.min(0.8 * math.sqrt(n), 3)
				r.CFrame = CFrame.new(anchor.X + math.cos(ang) * spread, anchor.Y, anchor.Z + math.sin(ang) * spread) * r.CFrame.Rotation
				r.AssemblyLinearVelocity = Vector3.zero
				r.AssemblyAngularVelocity = Vector3.zero
			end
		end
		return n
	end

	local tune = { win_start = os.clock(), dmg = 0 }
	local function tune_tick(now)
		if now - tune.win_start < 3 then return end
		local dps = tune.dmg / (now - tune.win_start)
		state.dps = string.format("%.0f hp/s  (%.2fs, lockouts %d)", dps, base_interval(), gov.locks)
		tune.win_start, tune.dmg = now, 0
	end

	local combos = {} -- ten tool -> don combo ke tiep (dem rieng tung tool, doi vu khi khong lam mat combo)
	-- Tool trong STYLES (Combat / Electric / Light-Light): FireServer(so_combo) vao dung remote theo spy, combo tuan tu 1..N.
	-- Tool khac (kiem, trai khac): mac dinh Tool:Activate() -> LocalScript cua game tu gui dung remote + combo + cooldown.
	-- Khong tron FireServer va Activate tren cung mot tool (se gui chong combo).
	-- Tra ve (thoi_gian_cho_don_ke, da_danh). Tool chua nam trong nguoi (dang equip) -> cho 0.05s, chua tinh la da danh.
	local function dispatch_attack(w_info, target_pos)
		local char = player.Character
		local remote = w_info and w_info.remote
		local held = w_info and w_info.tool
		if not held then
			local ct = char and char:FindFirstChild("Combat")
			remote = ct and ct:FindFirstChild("Remote")
			held = ct
		end
		if not held then return base_interval(), false end
		if held.Parent ~= char then return 0.05, false end
		local style = STYLES[held.Name]
		-- Tool nao co RemoteEvent thi gui FireServer(so_combo): Combat/Electric/Light-Light theo bang STYLES; tool la co "M1Remote" (kiem Pipe...) dung
		-- cfg.m1_combo; tool chi co "Remote" (kiem kieu cu) gui 1. Activate chi la phuong an cuoi khi khong tim thay remote nao.
		local mode = current_attack_mode(held)
		if mode.kind == "remote" then remote = mode.remote end
		if mode.kind == "activate" or not (remote and remote:IsA("RemoteEvent")) then
			pcall(function() held:Activate() end)
			state.attacks = state.attacks + 1
			gov.sent_since_hit = gov.sent_since_hit + 1
			state.path = held.Name .. ": Activate"
			return base_interval(), true
		end
		local maxc
		if style then
			maxc = style.combo
			if held.Name == "Combat" then maxc = math.min(style.combo, math.clamp(math.floor(cfg.combo_max), 1, 5)) end
		elseif remote.Name == "M1Remote" then
			maxc = math.clamp(math.floor(tonumber(cfg.m1_combo) or 3), 1, 6)
		else
			maxc = 1
		end
		local c = ((combos[held.Name] or 0) % maxc) + 1
		combos[held.Name] = c
		pcall(function() remote:FireServer(c) end)
		state.attacks = state.attacks + 1
		gov.sent_since_hit = gov.sent_since_hit + 1
		state.path = string.format("%s: %s:FireServer(%d/%d)", held.Name, remote.Name, c, maxc)
		-- Nhip toi thieu theo spy cho moi vu khi (gui nhanh hon -> server khoa va bo qua don): Combat 0.52s, Pipe 0.45s, trai 0.40s, vo khac 0.34s, tool la 0.40s.
		local iv = base_interval()
		if not (cfg.click_mode or not (style and style.melee)) then -- chi VO khi tat "Danh nhanh": nhip theo spy; con lai: nhip theo thanh "Nhip danh"
			if style then iv = math.max(iv, style.min_step or 0.34) else iv = math.max(iv, 0.40) end
			if style and style.wrap and c == maxc then iv = math.max(iv, style.wrap) end
			if style and style.gaps and style.gaps[c] then iv = math.max(iv, style.gaps[c]) end
		end
		return iv, true
	end

	-- Hai thanh vu khi trung nhau (hoac thanh 2 trong): moi don thu tool ve Backpack -> cam lai -> danh (nhu bam phim hotbar tat roi mo lai).
	local function reequip_info()
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum then return nil end
		local tool = find_weapon_tool(char)
		if not tool then return nil end
		if tool.Parent == char then pcall(function() hum:UnequipTools() end) end
		pcall(function() hum:EquipTool(tool) end)
		return tool_info(tool)
	end

	-- Fast Attack Super: doi luan phien weapon_name <-> weapon2 moi don (hai vu khi KHAC nhau, moi cai co the la vo / kiem / trai). Thanh 2 trong hoac giong thanh 1 = tat roi cam lai thanh 1 moi don.
	local swap_idx = 1
	local function swap_info()
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum or cfg.weapon2 == "" or cfg.weapon2 == weapon1_name() then return reequip_info() or ensure_weapon() end
		local want = (swap_idx == 1) and weapon1_name() or cfg.weapon2
		local tool = char:FindFirstChild(want)
		if not tool then
			local bp = player:FindFirstChild("Backpack")
			local t = bp and bp:FindFirstChild(want)
			if t and t:IsA("Tool") then
				pcall(function() hum:EquipTool(t) end)
				tool = char:FindFirstChild(want) or t
			end
		end
		if not tool then return ensure_weapon() end
		return tool_info(tool)
	end

	-- Dedicated attack ticker so combat loop never hangs on slow remote/tool calls
	local active_combat_target = nil
	local next_attack_at, last_notool_t = 0, 0
	track(RunService.Heartbeat:Connect(function()
		if not alive or not enabled or not active_combat_target then return end
		local hum = active_combat_target:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 or not active_combat_target.Parent then
			active_combat_target = nil
			return
		end
		local now = os.clock()
		if now < gov.pause_until then return end
		-- Chi danh khi da toi gan quai. Truoc day script vung danh ca luc dang bay toi (khong trung) -> bo dem "khong mat mau" ->
		-- tuong la bi khoa, nghi 5.5s va tu giam toc do danh: nhin nhu bi lag / dung danh.
		local my_root, tg_root = root_of(player.Character), root_of(active_combat_target)
		if not my_root or not tg_root or (my_root.Position - tg_root.Position).Magnitude > 30 then
			gov.sent_since_hit = 0
			return
		end
		if now >= next_attack_at then
			-- Kiem / trai (tool khong phai vo): luon thu ve + cam lai moi don. Vo: chi khi bat "Danh nhanh".
			local fw_tool = player.Character and find_weapon_tool(player.Character)
			local fast_ok = cfg.click_mode or (fw_tool ~= nil and not is_melee_name(fw_tool.Name))
			local w_info = (fast_ok and swap_info()) or ensure_weapon()
			if not w_info and now - last_notool_t > 5 then
				last_notool_t = now
				local names = {}
				local bp_ = player:FindFirstChild("Backpack")
				for _, holder in ipairs({ player.Character, bp_ }) do
					if holder then for _, t in ipairs(holder:GetChildren()) do if t:IsA("Tool") then names[#names + 1] = t.Name end end end
				end
				notify("Khong tim thay vu khi de danh | co: " .. (#names > 0 and table.concat(names, ", ") or "(trong)"), C.red)
			end
			local tr_part = root_of(active_combat_target)
			local iv, fired = dispatch_attack(w_info, tr_part and tr_part.Position)
			next_attack_at = now + (iv or base_interval())
			if fired and fast_ok and cfg.weapon2 ~= "" then swap_idx = swap_idx % 2 + 1 end
		end
	end))

	-- Tu the dang danh: fight() ghi hold_cf, Heartbeat dat lai root.CFrame MOI KHUNG HINH. Truoc day chi dat moi 0.06s,
	-- giua hai lan do Humanoid tu dung thang lai nen server/animation thay nhan vat dung.
	local hold_cf, hold_t = nil, 0
	local height_ok = {} -- ten vu khi -> do cao da lam quai mat mau (nho trong phien)
	local HEIGHT_MIN = -1.0
	track(RunService.Heartbeat:Connect(function()
		if not alive or not hold_cf then return end
		if os.clock() - hold_t > 0.25 then hold_cf = nil return end -- vong danh khong cap nhat nua (loi/dung) -> khong ghim vi tri cu
		local r = root_of(player.Character)
		if r then
			r.CFrame = hold_cf
			r.AssemblyLinearVelocity = Vector3.zero
			r.AssemblyAngularVelocity = Vector3.zero
		end
	end))

	local function fight(target)
		local hum = target:FindFirstChildOfClass("Humanoid")
		if not hum or not root_of(target) then return false end
		state.phase, state.target = tr("fighting"), target.Name
		hold_cf = nil -- bat dau tran moi: khong con tu the cua quai truoc
		active_combat_target = target
		local anchor, last_boost = nil, 0
		reach = math.clamp(reach, 1, cfg.range_max)
		local t0 = os.clock()
		local hp_prev, last_hit, last_probe = hum.Health, os.clock(), os.clock()
		local last_dmg_t, last_ease = os.clock(), os.clock()
		local fight_t0, warned_nodmg, total_drop, arrived = os.clock(), false, 0, false
		-- Do cao dung so voi quai: vo (tam ngan) bat dau <= 3.5, vu khi khac theo thanh "Do cao"; tool da tung ra dame thi dung lai do cao do.
		local wt0 = find_weapon_tool(player.Character)
		local fight_height = (wt0 and height_ok[wt0.Name]) or ((wt0 and STYLES[wt0.Name] and STYLES[wt0.Name].melee) and math.min(cfg.height_offset, 3.5)) or cfg.height_offset
		local my_hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		local ps_prev, ar_prev
		if my_hum then
			ps_prev, ar_prev = my_hum.PlatformStand, my_hum.AutoRotate
			pcall(function() my_hum.PlatformStand = true my_hum.AutoRotate = false end) -- khong cho Humanoid tu dung thang lai
		end
		while alive and enabled and hum.Health > 0 and target.Parent and (os.clock() - t0) < cfg.target_timeout do
			local root, tr_part = root_of(player.Character), root_of(target)
			if not root or not tr_part then break end
			local dist = cfg.auto_range and reach or cfg.stand_distance
			local head_pos = tr_part.Position + Vector3.new(0, 2.5, 0)
			local d = (head_pos - root.Position).Magnitude
			if d > 22 then
				hold_cf = nil -- tha tu the de tween_to bay duoc toi quai moi (neu khong Heartbeat keo ve cho cu)
				tween_to(above_head_cframe(head_pos, dist, fight_height).Position)
				root, tr_part = root_of(player.Character), root_of(target)
				if not root or not tr_part then break end
				head_pos = tr_part.Position + Vector3.new(0, 2.5, 0)
			end
			if cfg.bring_mobs then
				if not anchor then anchor = tr_part.Position end -- where the target stands when we start; never changes during this fight
				if os.clock() - last_boost > 0.5 then boost_ownership() last_boost = os.clock() end
				hold_cf, hold_t = above_head_cframe(anchor + Vector3.new(0, 2.5, 0), dist, fight_height), os.clock()
				root.CFrame = hold_cf
				local n = pull_mobs(target.Name, root, anchor)
				state.reach = string.format("pull %d (%.1f)", n, dist)
			else
				hold_cf, hold_t = above_head_cframe(head_pos, dist, fight_height), os.clock()
				root.CFrame = hold_cf
				state.reach = string.format("%.1f studs%s", dist, cfg.auto_range and " (auto)" or "")
			end
			root.AssemblyLinearVelocity = Vector3.zero

			local now = os.clock()
			local hp_now = hum.Health
			local dropped = hp_prev - hp_now
			if dropped > 0 then
				tune.dmg = tune.dmg + dropped last_dmg_t = now total_drop = total_drop + dropped gov.sent_since_hit, gov.last_hit_t = 0, now
				local ok_tool = find_weapon_tool(player.Character)
				if ok_tool then
					height_ok[ok_tool.Name] = fight_height
					if not atk_mode_ok[ok_tool.Name] then atk_mode_ok[ok_tool.Name], atk_mode_tried[ok_tool.Name] = true, nil end
				end
			end
			if not arrived and d <= 22 then arrived, fight_t0 = true, now end -- tinh 3s tu luc toi gan quai, khong tinh luc bay
			if arrived and total_drop <= 0 and fight_height > HEIGHT_MIN then
				-- chua mat mau: ha do cao 1.5 studs moi 1.2s cho toi khi cham quai (vo can sat quai)
				if now - fight_t0 > 1.2 then
					fight_t0 = now
					fight_height = math.max(fight_height - 1.5, HEIGHT_MIN)
				end
			elseif arrived and total_drop <= 0 and now - fight_t0 > 3 then
				fight_t0 = now -- cua so 3s ke tiep
				local dbg_tool = find_weapon_tool(player.Character)
				local dbg_remote = dbg_tool and attack_remote_of(dbg_tool)
				local switched, exhausted
				if dbg_tool then switched, exhausted = advance_attack_mode(dbg_tool) end
				notify(string.format("0 dame sau 3s | quai=%s | tool=%s (%s) | remote=%s | dist=%.1f | cao=%.1f | d=%.1f | %s%s", tostring(target.Name), dbg_tool and dbg_tool.Name or "nil", dbg_tool and dbg_tool.Parent and dbg_tool.Parent.Name or "nil", dbg_remote and dbg_remote.Name or "none", dist, fight_height, d, tostring(state.path), switched and (" | THU CACH: " .. switched) or (exhausted and " | DA THU HET CACH" or "")), C.red)
			end
			gov_tick(now)
			if now < gov.pause_until then
				last_hit, last_dmg_t, fight_t0 = now, now, now -- silent on purpose: do not shrink auto-reach or warn about 0 damage
				state.reach = string.format("server lockout: waiting %.1fs", gov.pause_until - now)
			end
			if cfg.auto_range then
				if dropped > 0 then
					last_hit = now
					if now - last_probe >= 2 then reach = math.min(reach + 1, cfg.range_max) last_probe = now end
				elseif now - last_hit > 1.2 then
					reach = math.max(reach - 1.5, 1)
					last_hit, last_probe = now, now
				end
			end
			hp_prev = hp_now
			tune_tick(now)
			task.wait(0.06)
		end
		hold_cf = nil
		if my_hum then pcall(function() my_hum.PlatformStand = ps_prev my_hum.AutoRotate = ar_prev end) end
		if active_combat_target == target then active_combat_target = nil end
		return hum.Health <= 0
	end

	-- ---------- candy fruit dealer ----------
	local testing_event = remotes:FindFirstChild("TestingEvent")
	local candy_shop, candy_selected = nil, nil
	local BUY_TEXT = { [1] = "Trade completed", [2] = "Not enough candies", [3] = "You already have this item" }

	local function sort_keys(t)
		local keys = {}
		for k in pairs(t) do keys[#keys + 1] = k end
		table.sort(keys, function(x, y)
			if type(x) == "number" and type(y) == "number" then return x < y end
			return tostring(x) < tostring(y)
		end)
		return keys
	end

	local function select_candy(cat, idx, item)
		candy_selected = { cat = cat, idx = idx, name = tostring(item[1]), price = tonumber(item[2]) or 0 }
		cfg.candy_cat = tonumber(cat) or cfg.candy_cat
		cfg.candy_idx = tonumber(idx) or cfg.candy_idx
		candy_sel_label.Text = string.format("%s (%d)", candy_selected.name, candy_selected.price)
		save_config()
	end

	local function render_candy_rows()
		for _, c in ipairs(candy_list_frame:GetChildren()) do
			if c:IsA("TextButton") then c:Destroy() end
		end
		if type(candy_shop) ~= "table" then return end
		local order = 0
		for _, cat in ipairs(sort_keys(candy_shop)) do
			local items = candy_shop[cat]
			if type(items) == "table" then
				for _, idx in ipairs(sort_keys(items)) do
					local item = items[idx]
					if type(item) == "table" then
						order = order + 1
						local row = new("TextButton", { Text = string.format("[%s.%s] %s - %s", tostring(cat), tostring(idx), tostring(item[1]), tostring(item[2])), Font = Enum.Font.Code, TextSize = 12, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, BackgroundColor3 = C.panel, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = order, AutoButtonColor = true }, candy_list_frame)
						corner(row, 6)
						new("UIPadding", { PaddingLeft = UDim.new(0, 8) }, row)
						row.Activated:Connect(function() select_candy(cat, idx, item) end)
						if not candy_selected and tonumber(cat) == cfg.candy_cat and tonumber(idx) == cfg.candy_idx then select_candy(cat, idx, item) end
					end
				end
			end
		end
	end

	check_candy = function()
		if not testing_event then notify("TestingEvent remote not found.", C.red) return nil end
		local ok, count, shop = pcall(function() return testing_event:InvokeServer("CandyFruit", "Check") end)
		if not ok or typeof(count) ~= "number" then
			candy_count_label.Text = "check failed"
			return nil
		end
		if type(shop) == "table" then
			candy_shop = shop
			render_candy_rows()
		end
		candy_count_label.Text = tostring(count)
		return count
	end

	buy_candy = function()
		if not testing_event then notify("TestingEvent remote not found.", C.red) return nil end
		if not candy_selected then notify("Pick an item first.", C.red) return nil end
		local sel = candy_selected
		local ok, res = pcall(function() return testing_event:InvokeServer("CandyFruit", "Buy", sel.cat, sel.idx) end)
		local text = ok and (BUY_TEXT[res] or ("reply " .. brief(res))) or ("error: " .. tostring(res))
		candy_result_label.Text = sel.name .. ": " .. text
		check_candy()
		return ok and res or nil
	end

	task.spawn(function()
		while alive do
			task.wait(10)
			if alive and cfg.auto_candy then
				local count = check_candy()
				if count and cfg.auto_buy and candy_selected and count >= candy_selected.price then
					local res = buy_candy()
					if res == 1 or res == 3 then
						cfg.auto_buy = false
						set_auto_buy_sw(false, true)
					end
				end
			end
		end
	end)

	-- ---------- auto chest ----------
	-- [scan] rương là Part Workspace.Chests.Chest1/2/3. Cách nhặt (chạm) CHƯA xác nhận trong game:
	-- script tele lên rương + firetouchinterest (nếu có), rồi coi là xong nếu rương biến mất; không thì đưa vào danh sách chặn 90s.
	local chest_black = {}
	local chest_loop_running = false
	local function chest_pos(c)
		if c:IsA("BasePart") then return c.Position end
		return pos_of(c)
	end
	local function next_chest()
		local folder = workspace:FindFirstChild("Chests")
		local root = root_of(player.Character)
		if not (folder and root) then return nil end
		local best, bd, now = nil, cfg.chest_range, os.clock()
		for _, c in ipairs(folder:GetChildren()) do
			if (chest_black[c] or 0) < now then
				local p = chest_pos(c)
				if p then
					local d = (p - root.Position).Magnitude
					if d <= bd then best, bd = c, d end
				end
			end
		end
		return best
	end
	local function collect_one()
		local c = next_chest()
		local root = root_of(player.Character)
		if not (c and root) then return false end
		local p = chest_pos(c)
		state.phase = tr("chest_st")
		local target_pos = p + Vector3.new(0, 3, 0)
		if cfg.chest_tele then
			root.CFrame = CFrame.new(target_pos)
			root.AssemblyLinearVelocity = Vector3.zero
		else
			tween_to(target_pos)
			root = root_of(player.Character)
			if not root then return true end
		end
		task.wait(0.25)
		local part = c:IsA("BasePart") and c or c:FindFirstChildWhichIsA("BasePart", true)
		if part and firetouchinterest and root then
			pcall(function() firetouchinterest(root, part, 0) firetouchinterest(root, part, 1) end)
		end
		task.wait(0.9)
		local gone = (not c.Parent) or (c:IsA("BasePart") and c.Transparency >= 1)
		if gone then
			state.chests = state.chests + 1
		else
			chest_black[c] = os.clock() + 90
		end
		return true
	end
	local function chest_loop()
		chest_loop_running = true
		while alive and loop_running do task.wait(0.1) end
		while alive and cfg.auto_chest and not enabled do
			local ok, did = pcall(collect_one)
			if not (ok and did) then task.wait(2) end
			task.wait(0.15)
		end
		chest_loop_running = false
	end
	set_chest = function(v)
		cfg.auto_chest = v
		notify(v and tr("chest_on") or tr("chest_off"))
		if v and not enabled and not chest_loop_running then task.spawn(chest_loop) end
	end

	-- ---------- main loop ----------
	local current
	local boss_wait_t, boss_wait_key = nil, nil

	local function nearest_of(list, origin, get_pos)
		local best, best_d
		for _, item in ipairs(list) do
			local p = get_pos(item)
			if p then
				local d = (p - origin).Magnitude
				if not best_d or d < best_d then best, best_d = item, d end
			end
		end
		return best, best_d
	end

	-- ---------- candy farm: danh quai quanh dao Marine / Pirate (khong dung quest) ----------
	local candy_prev_active, candy_base, candy_last_check, candy_leg, candy_leg_kills = false, nil, 0, 1, 0

	local function candy_centers()
		local want, out = cfg.candy_isle, {}
		for _, isl in ipairs(ISLANDS) do
			if want == "Marine + Pirate" then
				if isl.name == "Marine Starter (Quest Giver)" or isl.name == "Pirate Village" then out[#out + 1] = isl end
			elseif isl.name == want then
				out[#out + 1] = isl
			end
		end
		return out
	end

	local function flat(a, b) return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude end

	local function candy_step()
		local root = root_of(player.Character)
		if not root then task.wait(0.3) return end
		if not candy_prev_active then
			candy_prev_active, candy_base, candy_last_check, candy_leg_kills = true, nil, 0, 0
		end
		local centers = candy_centers()
		if #centers == 0 then state.phase = "Candy: island not found" task.wait(1) return end
		if candy_leg > #centers then candy_leg = 1 end
		if #centers > 1 and candy_leg_kills >= cfg.candy_swap then
			candy_leg, candy_leg_kills = candy_leg % #centers + 1, 0
		end
		local center = centers[candy_leg]
		state.phase = "Candy: " .. center.name

		if os.clock() - candy_last_check > 20 and check_candy then
			candy_last_check = os.clock()
			local c = tonumber(check_candy())
			if c then
				candy_base = candy_base or c
				if st.candy then st.candy.Text = string.format("%d (+%d)", c, c - candy_base) end
			end
		end

		ensure_weapon()
		local best, bd
		for _, m in ipairs(live_enemies("")) do
			local r = root_of(m)
			if r and flat(r.Position, center.pos) <= cfg.candy_radius and not (cfg.skip_boss_quests and is_boss_enemy(m.Name)) then
				local d = (r.Position - root.Position).Magnitude
				if not bd or d < bd then best, bd = m, d end
			end
		end
		if best then
			state.target = best.Name
			if fight(best) then
				state.kills = state.kills + 1
				candy_leg_kills = candy_leg_kills + 1
			end
			return
		end

		-- khong co quai song: bay toi diem spawn gan nhat trong ban kinh, khong co thi bay len tam dao
		state.target = "-"
		local sp, sd
		if spawns_folder then
			for _, e in ipairs(get_spawn_index()) do
				local p = e.pos
				if p and flat(p, center.pos) <= cfg.candy_radius then
					local d = (p - root.Position).Magnitude
					if not sd or d < sd then sp, sd = p, d end
				end
			end
		end
		local dest = sp and (sp + Vector3.new(0, 6, 0)) or (center.pos + Vector3.new(0, 60, 0))
		if (root.Position - dest).Magnitude > 25 then tween_to(dest) else task.wait(0.4) end
	end

	-- ---------- quest progress as the SERVER sees it ----------
	-- The script counts its own kills; when that counter reaches the quest count it used to call StartQuest again right away. If the
	-- server had credited fewer kills (e.g. 6 still missing), StartQuest restarted the quest and the progress was lost.
	-- The quest HUD shows text like "... Bandits (0/5)": read it and only re-accept when the server says the quest is done.
	local function gui_shown(d, pg)
		local cur = d
		while cur and cur ~= pg do
			if cur:IsA("GuiObject") and not cur.Visible then return false end
			if cur:IsA("ScreenGui") and not cur.Enabled then return false end
			cur = cur.Parent
		end
		return true
	end

	local function quest_progress(q)
		local pg = player:FindFirstChild("PlayerGui")
		local key = tostring(q.enemy or ""):lower()
		if not pg or key == "" then return nil end
		for _, d in ipairs(pg:GetDescendants()) do
			if d:IsA("TextLabel") and d.Text ~= "" and d.Text:lower():find(key, 1, true) and gui_shown(d, pg) then
				local a, b = d.Text:match("(%d+)%s*/%s*(%d+)")
				if a then return tonumber(a), tonumber(b) end
			end
		end
		return nil
	end

	-- Re-accept when the quest is gone: the HUD progress text was visible since the last accept and has now vanished (finished or lost),
	-- or it shows x/y with x >= y. If the HUD text was never readable, fall back to the script's own kill counter.
	local seen_label, gone_since, accepted_t = false, nil, 0
	local function quest_lost(q)
		local now = os.clock()
		local done, need = quest_progress(q)
		if done then
			seen_label, gone_since = true, nil
			state.need = need
			state.kills = done
			return done >= need and now - accepted_t > 1.5
		end
		if seen_label then
			gone_since = gone_since or now
			return now - gone_since > 1.0
		end
		return state.kills >= q.count
	end

	local function step()
		local level = player_level()
		local team = player.Team and player.Team.Name
		state.level = level

		if cfg.auto_chest and collect_one() then return end
		if cfg.candy_farm then candy_step() return end
		candy_prev_active = false

		local q = pick_quest(level, team)
		if not q then
			state.phase = tr("fighting")
			local root = root_of(player.Character)
			if root then
				ensure_weapon()
				local any_mob = nearest_of(live_enemies(""), root.Position, function(m) local r = root_of(m) return r and r.Position end)
				if any_mob then fight(any_mob) else task.wait(0.4) end
			end
			return
		end

		state.quest_name = q.quest
		state.quest = string.format("%s #%d: %s x%d (Lv%d)", q.quest, q.index, q.enemy, q.count, q.req)
		state.need = q.count

		if not current or current.quest ~= q.quest or current.index ~= q.index or quest_lost(q) then
			accept_quest(q)
			current, state.kills = q, 0
			seen_label, gone_since, accepted_t = false, nil, os.clock()
		end

		local root = root_of(player.Character)
		if not root then task.wait(0.3) return end
		ensure_weapon()

		local target = nearest_of(live_enemies(q.enemy), root.Position, function(m) local r = root_of(m) return r and r.Position end)
		-- KHÔNG đánh quái khác khi quest chỉ định mob (trước đây fallback này làm "nhận quest boss mà đi cày quái thường")
		if target then
			boss_wait_t = nil
			if fight(target) then state.kills = state.kills + 1 end
			if q.boss and state.kills >= q.count then
				quest_block[qkey(q)] = os.clock() + 300   -- boss xong -> lần chọn sau lấy quest quái thường hợp level
				current = nil
				boss_wait_key = nil
			end
			return
		end

		state.target = "-"
		local sp_list = enemy_spawns(q.enemy)
		local sp, d = nearest_of(sp_list, root.Position, function(p) return p end)
		local at_spawn = (not sp) or d <= 25
		if sp and d > 25 then
			boss_wait_t = nil
			tween_to(sp + Vector3.new(0, 6, 0))
		else
			task.wait(0.35)
		end
		if q.boss and at_spawn then          -- boss chưa hồi sinh: chờ tối đa cfg.boss_wait giây rồi bỏ quest boss, sang quest thường
			if boss_wait_key ~= qkey(q) or not boss_wait_t then boss_wait_key, boss_wait_t = qkey(q), os.clock() end
			if os.clock() - boss_wait_t > cfg.boss_wait then
				quest_block[qkey(q)] = os.clock() + 120
				boss_wait_t, boss_wait_key, current = nil, nil, nil
				notify("Boss " .. tostring(q.enemy) .. " chưa hồi sinh -> sang quest thường", C.accent2)
			end
		end
	end

	local function farm_loop()
		loop_running = true
		while alive and enabled do
			local ok, err = pcall(step)
			if not ok then
				state.phase = "Error"
				notify("Farm error: " .. tostring(err), C.red)
				task.wait(0.8)
			end
			task.wait(0.03)
		end
		active_combat_target = nil
		state.phase, state.target = "Idle", "-"
		loop_running = false
	end

	set_enabled = function(v)
		if v then note_held() end
		enabled = v
		if not v then active_combat_target = nil end
		set_farm_switch(v, true)
		notify(v and tr("farm_on") or tr("farm_off"))
		if v and not loop_running then task.spawn(farm_loop) end
		if not v and cfg.auto_chest and not chest_loop_running then task.spawn(chest_loop) end
	end
end)

-- ===================== teleport (islands) =====================
-- Positions come from ISLANDS (scan file). Flow: stop farm/chest -> move above the island -> wait for the map to stream in -> drop to the ground.
do
	local TP_HOVER = 120 -- studs above the scanned point; the scanned point is an island pivot, not a known ground height
	local tp_token = 0

	local function my_root()
		local ch = player.Character
		return ch and ch:FindFirstChild("HumanoidRootPart")
	end

	local function ground_below(root)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { player.Character }
		local hit = workspace:Raycast(root.Position, Vector3.new(0, -900, 0), params)
		return hit and hit.Position or nil
	end

	cancel_teleport = function()
		tp_token = tp_token + 1
		tp_status.Text = tr("tp_cancelled")
		notify(tr("tp_cancelled"))
	end

	teleport_to = function(dest)
		if not alive then return end
		tp_token = tp_token + 1
		local mine = tp_token
		task.spawn(function()
			-- the farm / chest loops would fight the movement
			local turned_off = false
			if enabled and set_enabled then set_enabled(false) turned_off = true end
			if cfg.auto_chest and set_chest then
				set_chest(false)
				set_chest_switch(false, true)
				turned_off = true
			end
			if turned_off then
				notify(tr("tp_farm_off"))
				local t0 = os.clock()
				while alive and loop_running and os.clock() - t0 < 2 do task.wait(0.05) end
				task.wait(0.3)
			end
			if not alive or tp_token ~= mine then return end

			local root = my_root()
			if not root then
				tp_status.Text = tr("tp_nochar")
				notify(tr("tp_nochar"), C.red)
				return
			end

			tp_status.Text = tr("tp_going") .. " " .. dest.name
			-- keep the character from falling / colliding while it moves, and while the map streams in
			local noclip = RunService.Stepped:Connect(function()
				if tp_token ~= mine then return end
				local ch = player.Character
				if ch then
					for _, part in ipairs(ch:GetDescendants()) do
						if part:IsA("BasePart") then part.CanCollide = false end
					end
				end
				local r = my_root()
				if r then
					r.AssemblyLinearVelocity = Vector3.zero
					r.AssemblyAngularVelocity = Vector3.zero
				end
			end)

			local goal = dest.pos + Vector3.new(0, TP_HOVER, 0)
			pcall(function()
				if cfg.tp_instant then
					root.CFrame = CFrame.new(goal)
				else
					local dist = (root.Position - goal).Magnitude
					local t = math.clamp(dist / math.max(cfg.tp_speed, 50), 0.1, 90)
					local tween = TweenService:Create(root, TweenInfo.new(t, Enum.EasingStyle.Linear), { CFrame = CFrame.new(goal) })
					tween:Play()
					local deadline = os.clock() + t + 1
					while alive and tp_token == mine and tween.PlaybackState == Enum.PlaybackState.Playing and os.clock() < deadline do
						task.wait(0.05)
					end
					if tween.PlaybackState == Enum.PlaybackState.Playing then tween:Cancel() end
				end
			end)

			local result_key = "tp_landed"
			if alive and tp_token == mine and cfg.tp_ground then
				task.wait(1.5) -- let the streamed map load before looking for the ground
				local landed = false
				local t0 = os.clock()
				while alive and tp_token == mine and os.clock() - t0 < 3 do
					local r = my_root()
					if not r then break end
					local gp = ground_below(r)
					if gp then
						r.CFrame = CFrame.new(gp + Vector3.new(0, 4, 0))
						r.AssemblyLinearVelocity = Vector3.zero
						landed = true
						break
					end
					task.wait(0.25)
				end
				if not landed then result_key = "tp_noground" end
			end

			pcall(function() noclip:Disconnect() end)
			if alive and tp_token == mine then
				tp_status.Text = tr(result_key) .. ": " .. dest.name
				notify(tr(result_key) .. ": " .. dest.name)
			end
		end)
	end

	-- distance to every island, refreshed while the Teleport page is open
	task.spawn(function()
		while alive do
			local page = pages.Teleport
			local root = my_root()
			if page and page.Visible and main.Visible and root then
				for _, row in ipairs(isl_rows) do
					row.dist.Text = string.format("%d", math.floor((row.dest.pos - root.Position).Magnitude + 0.5))
				end
			end
			task.wait(1)
		end
	end)
end

-- ===================== ESP (players + fruits) =====================
-- Drawn with plain GUI objects projected through WorldToViewportPoint (no Drawing library needed, works on mobile executors).
-- Fruit detection is a name match on Tool / Model / BasePart (cfg.fruit_pattern). The scan file has no fruit instances, so the
-- real name/location of dropped fruits in this place is NOT confirmed: use "Fruits found" in the Visual tab to check it.
do
	local PLAYER_COLOR = Color3.fromRGB(236, 64, 52)
	local FRUIT_COLOR = Color3.fromRGB(255, 196, 64)
	local SKIP_ROOTS = { "Map", "Unloaded", "Enemies", "NPCs", "Chests", "_WorldOrigin" }

	local widgets = {}
	local fruit_list = {}

	local function fruit_part(inst)
		if inst:IsA("BasePart") then return inst end
		if inst:IsA("Tool") then return inst:FindFirstChild("Handle") or inst:FindFirstChildWhichIsA("BasePart", true) end
		if inst:IsA("Model") then return inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true) end
		return nil
	end

	local function name_hit(name, pat)
		return name:lower():find(pat, 1, true) ~= nil
	end

	local function scan_fruits()
		local pat = tostring(cfg.fruit_pattern or ""):lower()
		local out = {}
		if pat == "" then return out end
		local skip = {}
		for _, nm in ipairs(SKIP_ROOTS) do
			local f = workspace:FindFirstChild(nm)
			if f then skip[#skip + 1] = f end
		end
		local function consider(inst)
			if not (inst:IsA("Tool") or inst:IsA("Model") or inst:IsA("BasePart")) then return end
			if not name_hit(inst.Name, pat) then return end
			if inst:IsA("Model") and inst:FindFirstChildOfClass("Humanoid") then return end
			local p = inst.Parent
			if p and Players:GetPlayerFromCharacter(p) then return end
			if p and p ~= workspace and name_hit(p.Name, pat) then return end -- child of an already matching fruit
			for _, f in ipairs(skip) do
				if inst == f or inst:IsDescendantOf(f) then return end
			end
			if fruit_part(inst) then out[#out + 1] = inst end
		end
		if cfg.fruit_deep then
			for _, inst in ipairs(workspace:GetDescendants()) do consider(inst) end
		else
			for _, inst in ipairs(workspace:GetChildren()) do consider(inst) end
		end
		return out
	end

	task.spawn(function()
		while alive do
			if cfg.esp_fruit then
				local ok, list = pcall(scan_fruits)
				if ok then
					fruit_list = list
					fruit_found_label.Text = tostring(#list)
				end
				task.wait(cfg.fruit_deep and 4 or 1)
			else
				if #fruit_list > 0 then fruit_list = {} fruit_found_label.Text = "0" end
				task.wait(0.5)
			end
		end
	end)

	local function get_widget(key, kind)
		local w = widgets[key]
		if w then return w end
		w = { kind = kind }
		if kind == "player" then
			w.box = new("Frame", { BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false }, esp_layer)
			new("UIStroke", { Color = PLAYER_COLOR, Thickness = 1.5 }, w.box)
		else
			w.dot = new("Frame", { BackgroundColor3 = FRUIT_COLOR, BorderSizePixel = 0, Size = UDim2.fromOffset(8, 8), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false }, esp_layer)
			corner(w.dot, 4)
		end
		w.text = new("TextLabel", {
			BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 12, TextStrokeTransparency = 0.35, TextStrokeColor3 = Color3.new(0, 0, 0),
			TextColor3 = (kind == "player") and Color3.fromRGB(255, 235, 235) or FRUIT_COLOR, Size = UDim2.fromOffset(220, 30),
			AnchorPoint = Vector2.new(0.5, 1), TextYAlignment = Enum.TextYAlignment.Bottom, Visible = false,
		}, esp_layer)
		widgets[key] = w
		return w
	end

	local function hide(w)
		if w.box then w.box.Visible = false end
		if w.dot then w.dot.Visible = false end
		w.text.Visible = false
	end

	local function release(key)
		local w = widgets[key]
		if not w then return end
		for _, o in pairs(w) do
			if typeof(o) == "Instance" then o:Destroy() end
		end
		widgets[key] = nil
	end

	local function draw_player(pl, hrp, hum, cam, origin)
		local w = get_widget(pl, "player")
		local pos = hrp.Position
		local dist = (pos - origin).Magnitude
		if dist > cfg.esp_max then hide(w) return end
		local top_v = cam:WorldToViewportPoint(pos + Vector3.new(0, 3, 0))
		local bot_v = cam:WorldToViewportPoint(pos - Vector3.new(0, 3.2, 0))
		if top_v.Z <= 0 or bot_v.Z <= 0 then hide(w) return end
		local y0 = math.min(top_v.Y, bot_v.Y)
		local h = math.max(math.abs(bot_v.Y - top_v.Y), 8)
		local wd = h * 0.55
		w.box.Size = UDim2.fromOffset(wd, h)
		w.box.Position = UDim2.fromOffset(top_v.X - wd / 2, y0)
		w.box.Visible = cfg.esp_box
		local lines, info = {}, {}
		if cfg.esp_name then lines[#lines + 1] = pl.Name end
		if cfg.esp_dist then info[#info + 1] = string.format("%.0fm", dist) end
		if cfg.esp_health then info[#info + 1] = string.format("%.0f/%.0f", hum.Health, hum.MaxHealth) end
		if #info > 0 then lines[#lines + 1] = table.concat(info, " | ") end
		w.text.Text = table.concat(lines, "\n")
		w.text.Position = UDim2.fromOffset(top_v.X, y0 - 2)
		w.text.Visible = #lines > 0
	end

	local function draw_fruit(inst, part, cam, origin)
		local w = get_widget(inst, "fruit")
		local dist = (part.Position - origin).Magnitude
		if dist > cfg.esp_max then hide(w) return end
		local v = cam:WorldToViewportPoint(part.Position)
		if v.Z <= 0 then hide(w) return end
		w.dot.Position = UDim2.fromOffset(v.X, v.Y)
		w.dot.Visible = true
		w.text.Text = cfg.esp_dist and string.format("%s [%.0fm]", inst.Name, dist) or inst.Name
		w.text.Position = UDim2.fromOffset(v.X, v.Y - 6)
		w.text.Visible = true
	end

	track(RunService.RenderStepped:Connect(function()
		if not alive then return end
		local cam = workspace.CurrentCamera
		if not cam then return end
		local origin = cam.CFrame.Position
		local live = {}
		if cfg.esp_player then
			for _, pl in ipairs(Players:GetPlayers()) do
				if pl ~= player then
					local ch = pl.Character
					local hum = ch and ch:FindFirstChildOfClass("Humanoid")
					local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
					if hum and hrp and hum.Health > 0 then
						live[pl] = true
						draw_player(pl, hrp, hum, cam, origin)
					end
				end
			end
		end
		if cfg.esp_fruit then
			for _, inst in ipairs(fruit_list) do
				if inst.Parent then
					local part = fruit_part(inst)
					if part then
						live[inst] = true
						draw_fruit(inst, part, cam, origin)
					end
				end
			end
		end
		for key in pairs(widgets) do
			if not live[key] then release(key) end
		end
	end))
end

track(UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == cfg.toggle_key then
		if set_enabled then set_enabled(not enabled) else notify("Not ready yet.", C.red) end
	elseif input.KeyCode == cfg.menu_key then
		main.Visible = not main.Visible
	end
end))

if ok_logic then
	notify(tr("ready"))
else
	notify("INIT ERROR: " .. tostring(err_logic), C.red)
	print("[BFAutoLevel] INIT ERROR: " .. tostring(err_logic))
end
