print("BOOT_OK")

local P, R, U, RS, TS, CG, VIM =
	game:GetService("Players"),
	game:GetService("RunService"),
	game:GetService("UserInputService"),
	game:GetService("ReplicatedStorage"),
	game:GetService("TweenService"),
	game:GetService("CoreGui"),
	(function()
		local ok, s = pcall(game.GetService, game, "VirtualInputManager")
		return ok and s or nil
	end)()

local lp = P.LocalPlayer or P.PlayerAdded:Wait()

local function getUiParent()
	if typeof(gethui) == "function" then
		local ok, h = pcall(gethui)
		if ok and typeof(h) == "Instance" then
			return h
		end
	end
	local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
	return pg or CG
end

local parent = getUiParent()
for _, n in ipairs({ "EMİRHAN X BERAT", "LasterStoreMenu", "BeratXUmutMenu" }) do
	for _, t in ipairs({ parent, CG, lp and lp:FindFirstChildOfClass("PlayerGui") }) do
		local o = t and t:FindFirstChild(n)
		if o then pcall(o.Destroy, o) end
	end
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "EMİRHAN X BERAT"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.DisplayOrder = 999
Gui.Parent = parent

local function rnd(o, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
end

local function stk(o, col, t, tr)
	local s = Instance.new("UIStroke")
	s.Color = col
	s.Thickness = t or 1
	s.Transparency = tr or .35
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = o
end

local snd = Instance.new("Sound")
snd.SoundId = "rbxassetid://6895079853"
snd.Volume = .4
snd.Parent = Gui

local function fx(b, p)
	b.ClipsDescendants = true
	b.MouseButton1Down:Connect(function()
		pcall(function()
			snd.PlaybackSpeed = p or 1
			snd.TimePosition = 0
			snd:Play()
		end)
		local m, ap = U:GetMouseLocation(), b.AbsolutePosition
		local rp = Instance.new("Frame")
		rp.AnchorPoint = Vector2.new(.5, .5)
		rp.Position = UDim2.new(0, m.X - ap.X, 0, m.Y - ap.Y)
		rp.Size = UDim2.new(0, 6, 0, 6)
		rp.BackgroundColor3 = Color3.fromRGB(145, 225, 255)
		rp.BackgroundTransparency = .35
		rp.BorderSizePixel = 0
		rp.ZIndex = b.ZIndex + 6
		rp.Parent = b
		rnd(rp, 999)
		local d = math.max(b.AbsoluteSize.X, b.AbsoluteSize.Y) * 2.4
		local tw = TS:Create(rp, TweenInfo.new(.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, d, 0, d),
			BackgroundTransparency = 1,
		})
		tw:Play()
		tw.Completed:Connect(function() pcall(rp.Destroy, rp) end)
	end)
end

local C = {
	Menu = true,
	AimFov = false,
	AimPart = "Head", -- "Head" | "Neck" | "Body"
	Trig = false,
	TrigMs = 70,
	TrigR = 26,
	MagFov = false,
	OneShot = false,
	SkipRag = true,
	AutoKill = false,
	Aura = false,
	AuraR = 25,
	TpAura = false,
	TpAuraCd = 0.16,
	TpAuraY = 2.5,
	LootCollect = true,
	Speed = false,
	Vel = false,
	SkipSpd = true,
	Walk = 22,
	Cap = 36,
	AimR = 160,
	MagR = 150,
	Smooth = 2,
	Team = false,
	Esp = false,
	EspForceFallback = true,
	Skel = false,
	Box = false,
	Tag = false,
	Line = true,
	Fly = false,
	FlyS = 140,
	FlyB = 260,
	AutoParry = false,
	ParryPad = 7,
	ParryPingMs = 80,
	ParryCd = 0.18,
}

local selPlr, syncFly, rebuild, syncTpAura, updateStopBtn
local tpAuraTarget, tpAuraActive, tpAuraLastHit = nil, false, 0
local lastTargetPos, lootUntil, lootBusy = nil, 0, false
local parryKey = Enum.KeyCode.F
local lastParryAt, lastBallPos, lastBallTime = 0, nil, nil

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 520, 0, 560)
Main.Position = UDim2.new(.5, -260, .5, -280)
Main.BackgroundColor3 = Color3.fromRGB(5, 7, 16)
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.ZIndex = 20
Main.Active = true
Main.Draggable = true
Main.Parent = Gui
rnd(Main, 16)
stk(Main, Color3.fromRGB(115, 165, 255), 1.5, .25)

local Bg = Instance.new("Frame")
Bg.Size = UDim2.new(1, 0, 1, 0)
Bg.BackgroundColor3 = Color3.fromRGB(6, 8, 19)
Bg.BorderSizePixel = 0
Bg.ZIndex = 20
Bg.Parent = Main
rnd(Bg, 16)

local gr = Instance.new("UIGradient")
gr.Rotation = 130
gr.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(8, 10, 28)),
	ColorSequenceKeypoint.new(.5, Color3.fromRGB(28, 14, 58)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 22, 46)),
})
gr.Parent = Bg

local Top = Instance.new("Frame")
Top.Size = UDim2.new(1, 0, 0, 44)
Top.BackgroundColor3 = Color3.fromRGB(14, 18, 38)
Top.BackgroundTransparency = .35
Top.BorderSizePixel = 0
Top.ZIndex = 23
Top.Parent = Main
rnd(Top, 14)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -120, 1, 0)
Title.Position = UDim2.new(0, 14, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "EMİRHAN X BERAT"
Title.TextColor3 = Color3.fromRGB(240, 246, 255)
Title.TextSize = 15
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 24
Title.Parent = Top

local Tog = Instance.new("TextButton")
Tog.Size = UDim2.new(0, 92, 0, 28)
Tog.Position = UDim2.new(1, -104, .5, -14)
Tog.BackgroundColor3 = Color3.fromRGB(58, 125, 240)
Tog.BorderSizePixel = 0
Tog.Text = "KAPAT"
Tog.TextColor3 = Color3.fromRGB(255, 255, 255)
Tog.TextSize = 12
Tog.Font = Enum.Font.GothamBold
Tog.ZIndex = 24
Tog.Parent = Top
rnd(Tog, 9)
fx(Tog, 1.08)

local Re = Instance.new("TextButton")
Re.Size = UDim2.new(0, 168, 0, 34)
Re.Position = UDim2.new(0, 16, 0, 16)
Re.BackgroundColor3 = Color3.fromRGB(12, 16, 36)
Re.BorderSizePixel = 0
Re.Text = "EMİRHAN X BERAT [AÇ]"
Re.TextColor3 = Color3.fromRGB(240, 246, 255)
Re.TextSize = 12
Re.Font = Enum.Font.GothamBold
Re.Visible = false
Re.ZIndex = 30
Re.Active = true
Re.Draggable = true
Re.Parent = Gui
rnd(Re, 10)
stk(Re, Color3.fromRGB(115, 165, 255), 1.2, .35)
fx(Re, 1.12)

local function fovRing(col)
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(.5, .5)
	f.BackgroundTransparency = 1
	f.ZIndex = 60
	f.Visible = false
	f.Parent = Gui
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(1, 0)
	c.Parent = f
	local s = Instance.new("UIStroke")
	s.Thickness = 1.5
	s.Color = col
	s.Transparency = .1
	s.Parent = f
	return f
end

local aimRing, magRing = fovRing(Color3.fromRGB(255, 255, 255)), fovRing(Color3.fromRGB(80, 220, 255))

local function syncFov()
	local cam = workspace.CurrentCamera
	local cx, cy = (cam and cam.ViewportSize.X or 1920) * .5, (cam and cam.ViewportSize.Y or 1080) * .5
	aimRing.Visible, aimRing.Position, aimRing.Size = C.AimFov, UDim2.new(0, cx, 0, cy), UDim2.new(0, C.AimR * 2, 0, C.AimR * 2)
	magRing.Visible, magRing.Position, magRing.Size = C.MagFov, UDim2.new(0, cx, 0, cy), UDim2.new(0, C.MagR * 2, 0, C.MagR * 2)
end

local function setMenu(v)
	C.Menu = v
	Main.Visible = v
	Re.Visible = not v
	Tog.Text = v and "KAPAT" or "AÇ"
end
setMenu(true)

Tog.MouseButton1Click:Connect(function() setMenu(not C.Menu) end)
Re.MouseButton1Click:Connect(function() setMenu(true) end)

local tabNames = { "AIM", "ESP", "TP", "KILL", "SPEED", "BALL" }
local tabHeights = { AIM = 504, ESP = 380, TP = 452, KILL = 590, SPEED = 240, BALL = 270 }

local tabs, pages = {}, {}
for i, name in ipairs(tabNames) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1 / #tabNames, -8, 0, 36)
	b.Position = UDim2.new((i - 1) / #tabNames, 10 - (i - 1) * 4, 0, 54)
	b.BorderSizePixel = 0
	b.Text = name
	b.TextSize = 11
	b.Font = Enum.Font.GothamBold
	b.ZIndex = 24
	b.Parent = Main
	rnd(b, 11)
	stk(b, Color3.fromRGB(130, 175, 255), 1.1, .4)
	fx(b, 1.04)

	local p = Instance.new("ScrollingFrame")
	p.Size = UDim2.new(1, -24, 1, -108)
	p.Position = UDim2.new(0, 12, 0, 98)
	p.BackgroundColor3 = Color3.fromRGB(14, 19, 38)
	p.BackgroundTransparency = .48
	p.BorderSizePixel = 0
	p.ScrollBarThickness = 5
	p.CanvasSize = UDim2.new(0, 0, 0, tabHeights[name] or 480)
	p.ZIndex = 23
	p.Visible = i == 1
	p.Parent = Main
	rnd(p, 12)
	stk(p, Color3.fromRGB(95, 140, 255), 1, .55)

	pages[name] = p
	tabs[name] = b
	b.MouseButton1Click:Connect(function()
		for _, k in ipairs(tabNames) do
			pages[k].Visible = k == name
			tabs[k].BackgroundColor3 = k == name and Color3.fromRGB(64, 136, 255) or Color3.fromRGB(20, 26, 48)
			tabs[k].TextColor3 = k == name and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(185, 202, 235)
		end
	end)
end
tabs.AIM.BackgroundColor3, tabs.AIM.TextColor3 = Color3.fromRGB(64, 136, 255), Color3.fromRGB(255, 255, 255)

local function row(p, y, t)
	local r = Instance.new("Frame")
	r.Size = UDim2.new(1, -16, 0, 40)
	r.Position = UDim2.new(0, 8, 0, y)
	r.BackgroundColor3 = Color3.fromRGB(22, 29, 54)
	r.BackgroundTransparency = .35
	r.BorderSizePixel = 0
	r.ZIndex = 24
	r.Parent = p
	rnd(r, 9)
	stk(r, Color3.fromRGB(95, 135, 240), 1, .65)

	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -106, 1, 0)
	l.Position = UDim2.new(0, 10, 0, 0)
	l.BackgroundTransparency = 1
	l.Text = t
	l.TextColor3 = Color3.fromRGB(230, 238, 255)
	l.TextSize = 13
	l.Font = Enum.Font.GothamMedium
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.ZIndex = 25
	l.Parent = r
	return r, l
end

local function tog(p, y, t, k, cb)
	local r = row(p, y, t)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 84, 0, 26)
	b.Position = UDim2.new(1, -94, .5, -13)
	b.BorderSizePixel = 0
	b.TextSize = 12
	b.Font = Enum.Font.GothamBold
	b.ZIndex = 25
	b.Parent = r
	rnd(b, 7)
	fx(b, 1.1)
	local function s()
		b.Text = C[k] and "AÇIK" or "KAPALI"
		b.BackgroundColor3 = C[k] and Color3.fromRGB(38, 166, 91) or Color3.fromRGB(58, 68, 96)
		b.TextColor3 = Color3.fromRGB(255, 255, 255)
	end
	s()
	b.MouseButton1Click:Connect(function()
		C[k] = not C[k]
		s()
		if cb then cb() end
	end)
	return s
end

local function fmtNum(v, step)
	if math.abs(step - math.floor(step)) < 1e-6 then
		return tostring(math.floor(v + 0.5))
	end
	return string.format("%.2f", v)
end

local function adj(p, y, t, k, st, mn, mx, cb)
	local r, l = row(p, y, "")
	l.Size = UDim2.new(1, -146, 1, 0)
	local function ref() l.Text = t .. ": " .. fmtNum(C[k], st) end
	ref()
	for _, d in ipairs({ { -124, -st, Color3.fromRGB(58, 68, 96), .94 }, { -64, st, Color3.fromRGB(58, 125, 240), 1.16 } }) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(0, 54, 0, 26)
		b.Position = UDim2.new(1, d[1], .5, -13)
		b.BackgroundColor3 = d[3]
		b.TextColor3 = Color3.fromRGB(255, 255, 255)
		b.BorderSizePixel = 0
		b.Text = (d[2] > 0 and "+" or "") .. fmtNum(d[2], st)
		b.TextSize = 12
		b.Font = Enum.Font.GothamBold
		b.ZIndex = 25
		b.Parent = r
		rnd(b, 7)
		fx(b, d[4])
		b.MouseButton1Click:Connect(function()
			local nextVal = math.clamp(C[k] + d[2], mn, mx)
			if math.abs(st - math.floor(st)) >= 1e-6 then
				nextVal = tonumber(string.format("%.2f", nextVal)) or nextVal
			end
			C[k] = nextVal
			ref()
			if cb then cb() end
		end)
	end
end

local A, E, T, K, S, B = pages.AIM, pages.ESP, pages.TP, pages.KILL, pages.SPEED, pages.BALL
tog(A, 8, "Aimbot FOV (Sağ Tık)", "AimFov", syncFov)

local aimPartRow, aimPartLbl = row(A, 52, "Aimbot Hedef Bölgesi")
aimPartLbl.Size = UDim2.new(1, -146, 1, 0)
local aimPartBtn = Instance.new("TextButton")
aimPartBtn.Size = UDim2.new(0, 126, 0, 26)
aimPartBtn.Position = UDim2.new(1, -136, .5, -13)
aimPartBtn.BackgroundColor3 = Color3.fromRGB(58, 125, 240)
aimPartBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
aimPartBtn.BorderSizePixel = 0
aimPartBtn.TextSize = 11
aimPartBtn.Font = Enum.Font.GothamBold
aimPartBtn.ZIndex = 25
aimPartBtn.Parent = aimPartRow
rnd(aimPartBtn, 7)
fx(aimPartBtn, 1.06)

local aimPartOrder = { "Head", "Neck", "Body" }
local function syncAimPartBtn()
	aimPartBtn.Text = C.AimPart
end
syncAimPartBtn()
aimPartBtn.MouseButton1Click:Connect(function()
	local idx = 1
	for i, v in ipairs(aimPartOrder) do
		if v == C.AimPart then idx = i break end
	end
	C.AimPart = aimPartOrder[(idx % #aimPartOrder) + 1]
	syncAimPartBtn()
end)

adj(A, 96, "Aimbot FOV Boyutu", "AimR", 15, 30, 500, syncFov)
adj(A, 140, "Aim Yumuşatma", "Smooth", 1, 0, 20)
tog(A, 184, "Triggerbot", "Trig")
adj(A, 228, "Trigger Gecikmesi (ms)", "TrigMs", 15, 15, 350)
adj(A, 272, "Trigger Yarıçapı (px)", "TrigR", 4, 8, 80)
tog(A, 316, "Magic Bullet FOV", "MagFov", syncFov)
adj(A, 360, "Magic Bullet FOV Boyutu", "MagR", 15, 30, 500, syncFov)
tog(A, 404, "Tek Atma (One-Shot)", "OneShot")
tog(A, 448, "Ragdoll / Düşmüş Hedefi Atla", "SkipRag")

tog(E, 8, "ESP Açma / Kapama", "Esp")
tog(E, 52, "FPS 3D/Billboard Yedek", "EspForceFallback")
tog(E, 96, "Skeleton ESP", "Skel")
tog(E, 140, "Box ESP", "Box")
tog(E, 184, "İsim ve Mesafe", "Tag")
tog(E, 228, "Line / Tracer ESP", "Line")
syncFly = tog(E, 272, "Araba İçi Fly [F]", "Fly")
adj(E, 316, "Araba Fly Hızı", "FlyS", 25, 40, 400)

local tpLbl = Instance.new("TextLabel")
tpLbl.Size = UDim2.new(1, -16, 0, 28)
tpLbl.Position = UDim2.new(0, 8, 0, 8)
tpLbl.BackgroundTransparency = 1
tpLbl.Text = "Oyuncuya Işınlan (Üstüne Tıkla)"
tpLbl.TextColor3 = Color3.fromRGB(230, 238, 255)
tpLbl.TextSize = 13
tpLbl.Font = Enum.Font.GothamBold
tpLbl.TextXAlignment = Enum.TextXAlignment.Left
tpLbl.ZIndex = 24
tpLbl.Parent = T

local tpList = Instance.new("ScrollingFrame")
tpList.Size = UDim2.new(1, -16, 0, 400)
tpList.Position = UDim2.new(0, 8, 0, 38)
tpList.BackgroundColor3 = Color3.fromRGB(20, 26, 48)
tpList.BackgroundTransparency = .45
tpList.BorderSizePixel = 0
tpList.ScrollBarThickness = 5
tpList.ZIndex = 24
tpList.Parent = T
rnd(tpList, 9)
Instance.new("UIListLayout", tpList).Padding = UDim.new(0, 6)

local auraLbl = Instance.new("TextLabel")
auraLbl.Size = UDim2.new(1, -16, 0, 22)
auraLbl.Position = UDim2.new(0, 8, 0, 4)
auraLbl.BackgroundTransparency = 1
auraLbl.Text = "Kill Aura: Pasif | TP Aura [H]: Pasif"
auraLbl.TextColor3 = Color3.fromRGB(185, 202, 235)
auraLbl.TextSize = 12
auraLbl.Font = Enum.Font.GothamBold
auraLbl.TextXAlignment = Enum.TextXAlignment.Left
auraLbl.ZIndex = 24
auraLbl.Parent = K

tog(K, 28, "Kill Aura", "Aura")
adj(K, 72, "Kill Aura Menzili", "AuraR", 5, 5, 150)
tog(K, 116, "Seçili Oyuncuya Oto Kill", "AutoKill")
syncTpAura = tog(K, 160, "TP Aura [H] Kilit", "TpAura", function()
	if not C.TpAura then
		tpAuraActive = false
		tpAuraTarget = nil
	end
	if updateStopBtn then updateStopBtn() end
end)
adj(K, 204, "TP Aura Y Ofseti", "TpAuraY", 0.5, -6, 12)
adj(K, 248, "TP Aura Cooldown (sn)", "TpAuraCd", 0.04, 0.04, 1.0)

local stopRow, stopLbl = row(K, 292, "TP Aura Durdur / Devam [Ü]")
stopLbl.Size = UDim2.new(1, -146, 1, 0)
local stopBtn = Instance.new("TextButton")
stopBtn.Size = UDim2.new(0, 126, 0, 26)
stopBtn.Position = UDim2.new(1, -136, .5, -13)
stopBtn.BorderSizePixel = 0
stopBtn.TextSize = 11
stopBtn.Font = Enum.Font.GothamBold
stopBtn.ZIndex = 25
stopBtn.Parent = stopRow
rnd(stopBtn, 7)
fx(stopBtn, 1.02)

updateStopBtn = function()
	if tpAuraActive then
		stopBtn.Text = "DURDUR [Ü]"
		stopBtn.BackgroundColor3 = Color3.fromRGB(205, 65, 75)
	else
		stopBtn.Text = "DEVAM [Ü]"
		stopBtn.BackgroundColor3 = Color3.fromRGB(58, 125, 240)
	end
	stopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
end
updateStopBtn()

local selLbl = Instance.new("TextLabel")
selLbl.Size = UDim2.new(1, -16, 0, 24)
selLbl.Position = UDim2.new(0, 8, 0, 340)
selLbl.BackgroundTransparency = 1
selLbl.Text = "Hedef: Seçilmedi"
selLbl.TextColor3 = Color3.fromRGB(240, 140, 150)
selLbl.TextSize = 12
selLbl.Font = Enum.Font.GothamBold
selLbl.TextXAlignment = Enum.TextXAlignment.Left
selLbl.ZIndex = 24
selLbl.Parent = K

local kList = Instance.new("ScrollingFrame")
kList.Size = UDim2.new(1, -16, 0, 200)
kList.Position = UDim2.new(0, 8, 0, 368)
kList.BackgroundColor3 = Color3.fromRGB(20, 26, 48)
kList.BackgroundTransparency = .45
kList.BorderSizePixel = 0
kList.ScrollBarThickness = 5
kList.ZIndex = 24
kList.Parent = K
rnd(kList, 9)
Instance.new("UIListLayout", kList).Padding = UDim.new(0, 6)

local defSpd = 16
tog(S, 8, "Hız Modu (Rob Run)", "Speed", function()
	if not C.Speed and lp.Character and lp.Character:FindFirstChildOfClass("Humanoid") then
		lp.Character.Humanoid.WalkSpeed = defSpd
	end
end)
adj(S, 52, "Yürüme Hızı", "Walk", 2, 16, 120)
adj(S, 96, "Hız Adım Sınırı", "Cap", 4, 18, 120)
tog(S, 140, "Ragdoll Sırasında Bekle", "SkipSpd")
tog(S, 184, "Kademeli Velocity Destek", "Vel")

local ballStatusLbl = Instance.new("TextLabel")
ballStatusLbl.Size = UDim2.new(1, -16, 0, 24)
ballStatusLbl.Position = UDim2.new(0, 8, 0, 4)
ballStatusLbl.BackgroundTransparency = 1
ballStatusLbl.Text = "Top: Aranıyor | Parry Tuşu: F"
ballStatusLbl.TextColor3 = Color3.fromRGB(185, 202, 235)
ballStatusLbl.TextSize = 12
ballStatusLbl.Font = Enum.Font.GothamBold
ballStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
ballStatusLbl.ZIndex = 24
ballStatusLbl.Parent = B

tog(B, 32, "Otomatik Savunma (Auto Parry)", "AutoParry")
adj(B, 76, "Mesafe Payı (stud)", "ParryPad", 1, 2, 24)
adj(B, 120, "Ping Payı (ms)", "ParryPingMs", 15, 0, 300)
adj(B, 164, "Parry Cooldown (sn)", "ParryCd", 0.04, 0.06, 0.8)

local keyRow, keyLbl = row(B, 208, "Parry Tuşunu Değiştir")
keyLbl.Size = UDim2.new(1, -146, 1, 0)
local keyBtn = Instance.new("TextButton")
keyBtn.Size = UDim2.new(0, 126, 0, 26)
keyBtn.Position = UDim2.new(1, -136, .5, -13)
keyBtn.BackgroundColor3 = Color3.fromRGB(58, 125, 240)
keyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
keyBtn.BorderSizePixel = 0
keyBtn.Text = parryKey.Name
keyBtn.TextSize = 11
keyBtn.Font = Enum.Font.GothamBold
keyBtn.ZIndex = 25
keyBtn.Parent = keyRow
rnd(keyBtn, 7)
fx(keyBtn, 1.05)

local listeningParryKey = false
keyBtn.MouseButton1Click:Connect(function()
	listeningParryKey = true
	keyBtn.Text = "TUSA BAS..."
	keyBtn.BackgroundColor3 = Color3.fromRGB(220, 150, 45)
end)

local function rag(ch, h)
	if not ch or not h then return false end
	if h.PlatformStand or ch:GetAttribute("Ragdolled") or ch:GetAttribute("Downed") or ch:GetAttribute("Knocked") then
		return true
	end
	local be = ch:FindFirstChild("BodyEffects")
	local ko = be and be:FindFirstChild("K.O.")
	if ko and ko:IsA("BoolValue") and ko.Value then
		return true
	end
	local ok, st = pcall(h.GetState, h)
	return ok and (st == Enum.HumanoidStateType.Physics or st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown)
end

local function enemy(p)
	if not p or p == lp then return false end
	if C.Team and lp.Team and p.Team and lp.Team == p.Team then return false end
	local ch = p.Character
	local h = ch and ch:FindFirstChildOfClass("Humanoid")
	return ch and h and h.Health > 0 and not (C.SkipRag and rag(ch, h))
end

local function mover()
	local ch = lp and lp.Character
	local h = ch and ch:FindFirstChildOfClass("Humanoid")
	local sp = h and h.SeatPart
	if sp and sp:IsA("BasePart") then
		local m = sp:FindFirstAncestorOfClass("Model")
		return (m and m.PrimaryPart) or sp, h
	end
	return ch and ch:FindFirstChild("HumanoidRootPart"), h
end

local AIM_CFG = {
	raycastCheck = false,
	maxAimDeltaPerSec = 45,
	stickSec = .35,
	leadFactor = .12,
	trigCooldown = .11,
}

local lockedPlayer, lockedUntil = nil, 0
local lastTrigAt, trigPendingSince, trigDownUntil = 0, nil, 0

local function getAimPart(ch)
	if not ch then return nil end
	local mode = C.AimPart or "Head"
	if mode == "Head" then
		local p = ch:FindFirstChild("Head")
		if p and p:IsA("BasePart") then return p end
	elseif mode == "Neck" then
		for _, n in ipairs({ "Neck", "UpperTorso", "Torso", "Head" }) do
			local p = ch:FindFirstChild(n)
			if p and p:IsA("BasePart") then return p end
		end
	else
		for _, n in ipairs({ "HumanoidRootPart", "UpperTorso", "Torso", "LowerTorso" }) do
			local p = ch:FindFirstChild(n)
			if p and p:IsA("BasePart") then return p end
		end
	end
	return ch:FindFirstChildWhichIsA("BasePart")
end

local function isTargetVisible(cam, part, localChar, targetChar)
	if not AIM_CFG.raycastCheck then return true end
	local origin = cam.CFrame.Position
	local dir = part.Position - origin
	if dir.Magnitude <= 0.05 then return true end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	if localChar then table.insert(ignore, localChar) end
	if targetChar then table.insert(ignore, targetChar) end
	local m = mover()
	if m and m.Parent then table.insert(ignore, m.Parent) end
	params.FilterDescendantsInstances = ignore
	return workspace:Raycast(origin, dir, params) == nil
end

local function predictAimPos(cam, part)
	local dist = (part.Position - cam.CFrame.Position).Magnitude
	local leadTime = math.clamp(dist / 650, 0, .18) * AIM_CFG.leadFactor
	local vel = part.AssemblyLinearVelocity
	local predicted = part.Position + vel * leadTime
	if predicted.X ~= predicted.X or predicted.Y ~= predicted.Y or predicted.Z ~= predicted.Z then
		return part.Position
	end
	return predicted
end

local function fovTarget(rad, now)
	local cam = workspace.CurrentCamera
	if not cam then return nil, nil end
	local vp = cam.ViewportSize
	local center = Vector2.new(vp.X * .5, vp.Y * .5)
	local localChar = lp and lp.Character

	if lockedPlayer and now <= lockedUntil and enemy(lockedPlayer) then
		local ch = lockedPlayer.Character
		local pt = getAimPart(ch)
		if pt then
			local sp, ok = cam:WorldToViewportPoint(pt.Position)
			if ok and sp.Z > 0 and (Vector2.new(sp.X, sp.Y) - center).Magnitude <= rad * 1.4 and isTargetVisible(cam, pt, localChar, ch) then
				return pt, ch
			end
		end
	end

	local bestPart, bestChar, bestPlr, bestScore = nil, nil, nil, rad
	for _, p in ipairs(P:GetPlayers()) do
		if enemy(p) then
			local ch = p.Character
			local pt = getAimPart(ch)
			if pt then
				local sp, ok = cam:WorldToViewportPoint(pt.Position)
				if ok and sp.Z > 0 then
					local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
					if d <= bestScore and isTargetVisible(cam, pt, localChar, ch) then
						bestScore, bestPart, bestChar, bestPlr = d, pt, ch, p
					end
				end
			end
		end
	end
	if bestPlr then
		lockedPlayer = bestPlr
		lockedUntil = now + AIM_CFG.stickSec
	end
	return bestPart, bestChar
end

local function stepAimbot(cam, dt, now)
	if not (C.AimFov and cam) or not U:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
		lockedPlayer = nil
		return
	end
	local pt, ch = fovTarget(C.AimR, now)
	if not pt or not ch then return end
	local h = ch:FindFirstChildOfClass("Humanoid")
	if not h or h.Health <= 0 then return end

	local origin = cam.CFrame.Position
	local targetPos = predictAimPos(cam, pt)
	if (targetPos - origin).Magnitude < 1e-3 then return end
	local desired = CFrame.lookAt(origin, targetPos)
	local smooth = tonumber(C.Smooth) or 0
	local nextCf = smooth <= 0 and desired or cam.CFrame:Lerp(desired, math.clamp(dt * math.clamp(AIM_CFG.maxAimDeltaPerSec / math.max(smooth * .35, 0.35), 4, 90), 0, 1))
	cam.CFrame = nextCf
end

local hasDrawing = typeof(Drawing) == "table" and typeof(Drawing.new) == "function"
local boxCache = {}

local function getOrCreateBox(p)
	if boxCache[p] then return boxCache[p] end
	local entry = { adorn = nil, outline = nil, box = nil }
	if hasDrawing then
		local okO, out = pcall(Drawing.new, "Square")
		local okB, bx = pcall(Drawing.new, "Square")
		if okO and okB and out and bx then
			out.Thickness = 3.5
			out.Color = Color3.fromRGB(0, 0, 0)
			out.Filled = false
			out.Visible = false

			bx.Thickness = 1.6
			bx.Color = Color3.fromRGB(90, 220, 255)
			bx.Filled = false
			bx.Visible = false

			entry.outline = out
			entry.box = bx
		end
	end
	boxCache[p] = entry
	return entry
end

local function clearBox(p)
	local entry = boxCache[p]
	if not entry then return end
	if entry.outline then pcall(entry.outline.Remove, entry.outline) end
	if entry.box then pcall(entry.box.Remove, entry.box) end
	if entry.adorn then pcall(entry.adorn.Destroy, entry.adorn) end
	boxCache[p] = nil
end

local function stepBoxEsp(cam)
	for p in pairs(boxCache) do
		if not P:FindFirstChild(p.Name) then
			clearBox(p)
		end
	end

	for _, p in ipairs(P:GetPlayers()) do
		if p == lp or not C.Esp or not C.Box or not cam then
			clearBox(p)
			continue
		end
		local ch = p.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		local head = ch and ch:FindFirstChild("Head")
		if not (hum and hum.Health > 0 and hrp and head) then
			clearBox(p)
			continue
		end

		local entry = getOrCreateBox(p)
		local isEnemy = not (C.Team and lp.Team and p.Team and lp.Team == p.Team)
		local col = isEnemy and Color3.fromRGB(255, 75, 95) or Color3.fromRGB(80, 230, 140)

		local topWorld = head.Position + Vector3.new(0, head.Size.Y * 0.65, 0)
		local botWorld = hrp.Position - Vector3.new(0, hrp.Size.Y * 1.65, 0)
		local topSp, topOk = cam:WorldToViewportPoint(topWorld)
		local botSp, botOk = cam:WorldToViewportPoint(botWorld)

		if entry.outline and entry.box then
			if (topOk or botOk) and topSp.Z > 0 and botSp.Z > 0 then
				local h = math.max(8, math.abs(botSp.Y - topSp.Y))
				local w = math.max(6, h * 0.56)
				local x = topSp.X - w * 0.5
				local y = math.min(topSp.Y, botSp.Y)

				entry.outline.Position = Vector2.new(x, y)
				entry.outline.Size = Vector2.new(w, h)
				entry.outline.Visible = true

				entry.box.Color = col
				entry.box.Position = Vector2.new(x, y)
				entry.box.Size = Vector2.new(w, h)
				entry.box.Visible = true
			else
				entry.outline.Visible = false
				entry.box.Visible = false
			end
		elseif C.EspForceFallback then
			if not entry.adorn then
				local ad = Instance.new("BoxHandleAdornment")
				ad.Name = "BeratBoxEsp"
				ad.AlwaysOnTop = true
				ad.ZIndex = 10
				ad.Transparency = 0.55
				ad.Parent = Gui
				entry.adorn = ad
			end
			entry.adorn.Adornee = hrp
			entry.adorn.Size = Vector3.new(4, 5.5, 2)
			entry.adorn.Color3 = col
			entry.adorn.Visible = true
		end
	end
end

P.PlayerRemoving:Connect(clearBox)

rebuild = function()
	for _, l in ipairs({ tpList, kList }) do
		for _, c in ipairs(l:GetChildren()) do
			if c:IsA("TextButton") then c:Destroy() end
		end
	end
	if selPlr and not P:FindFirstChild(selPlr.Name) then selPlr = nil end
	if tpAuraTarget and not P:FindFirstChild(tpAuraTarget.Name) then
		tpAuraTarget = nil
		tpAuraActive = false
	end
	selLbl.Text = selPlr and ("Hedef: " .. selPlr.DisplayName .. " (@" .. selPlr.Name .. ")") or "Hedef: Seçilmedi"
	for _, p in ipairs(P:GetPlayers()) do
		if p ~= lp then
			local txt = p.DisplayName .. " (@" .. p.Name .. ")"
			local tb = Instance.new("TextButton")
			tb.Size = UDim2.new(1, -12, 0, 34)
			tb.BackgroundColor3 = Color3.fromRGB(28, 36, 62)
			tb.BorderSizePixel = 0
			tb.TextColor3 = Color3.fromRGB(240, 246, 255)
			tb.TextSize = 12
			tb.Font = Enum.Font.GothamBold
			tb.ZIndex = 25
			tb.Text = txt
			tb.Parent = tpList
			rnd(tb, 8)
			fx(tb, 1.05)
			tb.MouseButton1Click:Connect(function()
				local m = mover()
				local th = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if m and th then
					m.AssemblyLinearVelocity = Vector3.zero
					m.CFrame = CFrame.lookAt(th.Position + th.CFrame.LookVector * -3 + Vector3.new(0, 1.5, 0), th.Position)
				end
			end)

			local kb = Instance.new("TextButton")
			kb.Size = UDim2.new(1, -12, 0, 34)
			local s = selPlr == p
			local locked = tpAuraActive and tpAuraTarget == p
			kb.BackgroundColor3 = locked and Color3.fromRGB(45, 135, 225) or (s and Color3.fromRGB(190, 50, 65) or Color3.fromRGB(28, 36, 62))
			kb.BorderSizePixel = 0
			kb.TextColor3 = Color3.fromRGB(255, 255, 255)
			kb.TextSize = 12
			kb.Font = Enum.Font.GothamBold
			kb.ZIndex = 25
			kb.Text = (locked and "[TP-H] " or (s and "[SEÇİLİ] " or "")) .. txt
			kb.Parent = kList
			rnd(kb, 8)
			fx(kb, .96)
			kb.MouseButton1Click:Connect(function()
				selPlr = (selPlr == p) and nil or p
				rebuild()
			end)
		end
	end
end

rebuild()
P.PlayerAdded:Connect(rebuild)
P.PlayerRemoving:Connect(rebuild)

R.RenderStepped:Connect(function(dt)
	local now = os.clock()
	local cam = workspace.CurrentCamera
	syncFov()
	stepAimbot(cam, dt, now)
	stepBoxEsp(cam)
end)
