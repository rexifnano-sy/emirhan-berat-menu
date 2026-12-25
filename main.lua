# emirhan-berat-menu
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
	AimR = 120,
	MagR = 150,
	Smooth = 4,
	Team = false,
	Esp = false,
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

local rng, stars = Random.new(20261221), {}
for i = 1, 60 do
	local s = Instance.new("Frame")
	local sz = rng:NextInteger(2, 4)
	local x, y = rng:NextNumber(.02, .98), rng:NextNumber(.02, .98)
	s.Size = UDim2.new(0, sz, 0, sz)
	s.Position = UDim2.new(x, 0, y, 0)
	s.BackgroundColor3 = i % 5 == 0 and Color3.fromRGB(120, 225, 255) or Color3.fromRGB(245, 248, 255)
	s.BackgroundTransparency = rng:NextNumber(.05, .55)
	s.BorderSizePixel = 0
	s.ZIndex = 21
	s.Parent = Bg
	rnd(s, 999)
	stars[i] = { s, x, y, rng:NextNumber(.01, .032), rng:NextNumber(0, math.pi * 2) }
end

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
local tabHeights = {
	AIM = 460,
	ESP = 330,
	TP = 452,
	KILL = 590,
	SPEED = 240,
	BALL = 270,
}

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
adj(A, 52, "Aimbot FOV Boyutu", "AimR", 15, 30, 500, syncFov)
adj(A, 96, "Aim Yumuşatma", "Smooth", 1, 0, 20)
tog(A, 140, "Triggerbot", "Trig")
adj(A, 184, "Trigger Gecikmesi (ms)", "TrigMs", 15, 15, 350)
adj(A, 228, "Trigger Yarıçapı (px)", "TrigR", 4, 8, 80)
tog(A, 272, "Magic Bullet FOV", "MagFov", syncFov)
adj(A, 316, "Magic Bullet FOV Boyutu", "MagR", 15, 30, 500, syncFov)
tog(A, 360, "Tek Atma (One-Shot)", "OneShot")
tog(A, 404, "Ragdoll / Düşmüş Hedefi Atla", "SkipRag")

tog(E, 8, "ESP Açma / Kapama", "Esp")
tog(E, 52, "Skeleton ESP", "Skel")
tog(E, 96, "Box ESP", "Box")
tog(E, 140, "İsim ve Mesafe", "Tag")
tog(E, 184, "Line / Tracer ESP", "Line")
syncFly = tog(E, 228, "Araba İçi Fly [F]", "Fly")
adj(E, 272, "Araba Fly Hızı", "FlyS", 25, 40, 400)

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

local fireRem
task.spawn(function()
	for _, c in ipairs({ RS, workspace }) do
		for _, o in ipairs(c:GetDescendants()) do
			if o:IsA("RemoteEvent") and o.Name:lower():match("shoot|fire|bullet|gun|hit|damage|kill") then
				fireRem = o
				return
			end
		end
	end
end)

local function kill(p)
	local ch = p and p.Character
	local h = ch and ch:FindFirstChildOfClass("Humanoid")
	if not h or h.Health <= 0 then return end
	pcall(function() h.Health = 0 end)
	local hp = ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChildWhichIsA("BasePart")
	if fireRem and hp then pcall(fireRem.FireServer, fireRem, hp, hp.Position, h.MaxHealth) end
end

local function tpAuraTriggerWeapon()
	local ch = lp and lp.Character
	local tool = ch and ch:FindFirstChildOfClass("Tool")
	if not tool then return end
	pcall(function() tool:Activate() end)
end

local function triggerLootAt(pos)
	local m = mover()
	if not (m and pos) then return end
	m.AssemblyLinearVelocity = Vector3.zero
	m.AssemblyAngularVelocity = Vector3.zero
	m.CFrame = CFrame.new(pos + Vector3.new(0, 1.5, 0))
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("ProximityPrompt") and obj.Enabled then
			local parentPart = obj.Parent and obj.Parent:IsA("BasePart") and obj.Parent
			if parentPart and (parentPart.Position - pos).Magnitude <= 18 then
				pcall(fireproximityprompt, obj)
			end
		elseif obj:IsA("ClickDetector") then
			local parentPart = obj.Parent and obj.Parent:IsA("BasePart") and obj.Parent
			if parentPart and (parentPart.Position - pos).Magnitude <= 18 then
				pcall(fireclickdetector, obj)
			end
		end
	end
end

local function startLootSweep(pos)
	if not (C.LootCollect and pos) or lootBusy then return end
	lootBusy = true
	lootUntil = os.clock() + 1.6
	task.spawn(function()
		while os.clock() < lootUntil do
			triggerLootAt(pos)
			task.wait(0.2)
		end
		lootBusy = false
	end)
end

local function toggleTpAuraStop()
	if tpAuraActive then
		tpAuraActive = false
		C.TpAura = false
		if syncTpAura then syncTpAura() end
		updateStopBtn()
		if rebuild then rebuild() end
		return
	end
	local candidate = (tpAuraTarget and enemy(tpAuraTarget)) and tpAuraTarget
		or ((selPlr and enemy(selPlr)) and selPlr or nil)
	if candidate then
		tpAuraTarget = candidate
		selPlr = candidate
		C.TpAura = true
		tpAuraActive = true
		if syncTpAura then syncTpAura() end
		updateStopBtn()
		if rebuild then rebuild() end
	end
end

stopBtn.MouseButton1Click:Connect(toggleTpAuraStop)

local function pickNextTpAuraTarget(exclude)
	local m = mover()
	local origin = m and m.Position
	local list = {}
	for _, p in ipairs(P:GetPlayers()) do
		if p ~= lp and p ~= exclude and enemy(p) then
			table.insert(list, p)
		end
	end
	if #list == 0 then
		if exclude and enemy(exclude) then return exclude end
		return nil
	end
	if origin then
		table.sort(list, function(a, b)
			local ra = a.Character and a.Character:FindFirstChild("HumanoidRootPart")
			local rb = b.Character and b.Character:FindFirstChild("HumanoidRootPart")
			local da = ra and (ra.Position - origin).Magnitude or math.huge
			local db = rb and (rb.Position - origin).Magnitude or math.huge
			return da < db
		end)
	end
	return list[1]
end

local function handleTpAuraKey()
	local currentValid = tpAuraTarget and P:FindFirstChild(tpAuraTarget.Name) and enemy(tpAuraTarget)
	if not currentValid then
		local candidate = (selPlr and enemy(selPlr)) and selPlr or pickNextTpAuraTarget(nil)
		if candidate then
			tpAuraTarget = candidate
			selPlr = candidate
			C.TpAura = true
			tpAuraActive = true
			if syncTpAura then syncTpAura() end
			updateStopBtn()
			rebuild()
		else
			tpAuraTarget = nil
			tpAuraActive = false
			C.TpAura = false
			if syncTpAura then syncTpAura() end
			updateStopBtn()
		end
		return
	end

	local nextPlr = pickNextTpAuraTarget(tpAuraTarget)
	if nextPlr and nextPlr ~= tpAuraTarget then
		tpAuraTarget = nextPlr
		selPlr = nextPlr
	end
	C.TpAura = true
	tpAuraActive = true
	if syncTpAura then syncTpAura() end
	updateStopBtn()
	rebuild()
end

local function findTrackedBall(rootPos)
	local ballsFolder = workspace:FindFirstChild("Balls")
	local bestPart, bestDist = nil, math.huge
	local pool = ballsFolder and ballsFolder:GetChildren() or {}
	if #pool == 0 then
		for _, o in ipairs(workspace:GetChildren()) do
			local n = o.Name:lower()
			if n:find("ball") or n:find("sphere") then
				table.insert(pool, o)
			end
		end
	end
	for _, obj in ipairs(pool) do
		local part = obj:IsA("BasePart") and obj or (obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")))
		if part then
			local d = rootPos and (part.Position - rootPos).Magnitude or 0
			if d < bestDist then
				bestDist, bestPart = d, part
			end
		end
	end
	return bestPart, bestDist
end

local function triggerParry()
	local now = os.clock()
	if (now - lastParryAt) < C.ParryCd then
		return
	end
	lastParryAt = now
	if VIM then
		pcall(function()
			VIM:SendKeyEvent(true, parryKey, false, game)
			task.delay(0.03, function()
				pcall(VIM.SendKeyEvent, VIM, false, parryKey, false, game)
			end)
		end)
	elseif typeof(keypress) == "function" and typeof(keyrelease) == "function" then
		pcall(function()
			keypress(0x46)
			task.delay(0.03, function()
				pcall(keyrelease, 0x46)
			end)
		end)
	end
end

local function stepAutoParry()
	local ch = lp and lp.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	if not (hum and hum.Health > 0 and root) then
		lastBallPos = nil
		ballStatusLbl.Text = "Top: Karakter yok | Parry Tuşu: " .. parryKey.Name
		return
	end

	local ball, dist = findTrackedBall(root.Position)
	if not ball then
		lastBallPos = nil
		ballStatusLbl.Text = "Top: Bulunamadı | Parry Tuşu: " .. parryKey.Name
		return
	end

	local now = os.clock()
	local pos = ball.Position
	local vel = ball.AssemblyLinearVelocity
	if vel.Magnitude < 1 and lastBallPos and lastBallTime and (now - lastBallTime) > 0 then
		vel = (pos - lastBallPos) / (now - lastBallTime)
	end
	lastBallPos = pos
	lastBallTime = now

	local speed = vel.Magnitude
	local toPlayer = root.Position - pos
	local aimDot = (dist > 0.05 and speed > 1) and toPlayer.Unit:Dot(vel.Unit) or -1
	local tti = speed > 1 and (dist / speed) or math.huge
	local window = (C.ParryPad / math.max(speed, 1)) + (C.ParryPingMs / 1000)

	ballStatusLbl.Text = ("Top: %.0f stud | %.0f u/s | Parry: %s"):format(dist, speed, parryKey.Name)
	if C.AutoParry and aimDot >= 0.72 and speed >= 5 and tti <= window then
		triggerParry()
	end
end

U.InputBegan:Connect(function(i, gp)
	if listeningParryKey then
		if i.KeyCode ~= Enum.KeyCode.Unknown then
			parryKey = i.KeyCode
			keyBtn.Text = parryKey.Name
			keyBtn.BackgroundColor3 = Color3.fromRGB(58, 125, 240)
			listeningParryKey = false
		end
		return
	end
	if gp then return end
	if i.KeyCode == Enum.KeyCode.RightShift then
		setMenu(not C.Menu)
	elseif i.KeyCode == Enum.KeyCode.F then
		C.Fly = not C.Fly
		if syncFly then syncFly() end
	elseif i.KeyCode == Enum.KeyCode.H then
		handleTpAuraKey()
	elseif i.KeyCode == Enum.KeyCode.U then
		toggleTpAuraStop()
	end
end)

local AIM_CFG = {
	aimParts = { "Head", "UpperTorso", "Torso", "HumanoidRootPart" },
	raycastCheck = true,
	maxAimDeltaPerSec = 24,
	stickSec = .35,
	leadFactor = .12,
	trigCooldown = .11,
}

local lockedPlayer, lockedUntil = nil, 0
local lastTrigAt, trigPendingSince, trigDownUntil = 0, nil, 0

local function getAimPart(ch)
	if not ch then return nil end
	for _, name in ipairs(AIM_CFG.aimParts) do
		local part = ch:FindFirstChild(name)
		if part and part:IsA("BasePart") then return part end
	end
	return nil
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
			if ok and sp.Z > 0 and (Vector2.new(sp.X, sp.Y) - center).Magnitude <= rad * 1.25 and isTargetVisible(cam, pt, localChar, ch) then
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
	if smooth <= 0 then
		cam.CFrame = desired
		return
	end
	local rate = math.clamp(AIM_CFG.maxAimDeltaPerSec / math.max(smooth * .35, 0.35), 2, 65)
	cam.CFrame = cam.CFrame:Lerp(desired, math.clamp(dt * rate, 0, 1))
end

local function releaseTrigger()
	if trigDownUntil > 0 then
		trigDownUntil = 0
		if VIM then
			pcall(VIM.SendMouseButtonEvent, VIM, 0, 0, 0, false, game, 1)
		elseif typeof(mouse1release) == "function" then
			pcall(mouse1release)
		end
	end
end

local function stepTriggerbot(cam, now)
	if not (C.Trig and cam) then
		trigPendingSince = nil
		releaseTrigger()
		return
	end
	if trigDownUntil > 0 and now >= trigDownUntil then
		releaseTrigger()
	end

	local pt, ch = fovTarget(math.max(C.TrigR, C.AimFov and C.AimR or C.TrigR), now)
	if not pt or not ch then
		trigPendingSince = nil
		return
	end
	local sp, ok = cam:WorldToViewportPoint(pt.Position)
	if not ok or sp.Z <= 0 then
		trigPendingSince = nil
		return
	end
	local center = Vector2.new(cam.ViewportSize.X * .5, cam.ViewportSize.Y * .5)
	if (Vector2.new(sp.X, sp.Y) - center).Magnitude > C.TrigR then
		trigPendingSince = nil
		return
	end

	trigPendingSince = trigPendingSince or now
	local delaySec = (tonumber(C.TrigMs) or 70) / 1000
	if (now - trigPendingSince) < delaySec or (now - lastTrigAt) < AIM_CFG.trigCooldown then
		return
	end

	lastTrigAt = now
	trigPendingSince = nil
	if VIM then
		pcall(VIM.SendMouseButtonEvent, VIM, center.X, center.Y, 0, true, game, 1)
		trigDownUntil = now + .035
	elseif typeof(mouse1press) == "function" then
		pcall(mouse1press)
		trigDownUntil = now + .035
	elseif typeof(mouse1click) == "function" then
		pcall(mouse1click)
	end
end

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
	local n = 0
	for _, p in ipairs(P:GetPlayers()) do
		if p ~= lp then
			n += 1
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
				selPlr = p
				tpAuraTarget = p
				rebuild()
			end)
		end
	end
	tpList.CanvasSize = UDim2.new(0, 0, 0, n * 40)
	kList.CanvasSize = UDim2.new(0, 0, 0, n * 40)
end

P.PlayerAdded:Connect(rebuild)
P.PlayerRemoving:Connect(function(p)
	if selPlr == p then selPlr = nil end
	if lockedPlayer == p then lockedPlayer = nil end
	if tpAuraTarget == p then
		tpAuraTarget = nil
		tpAuraActive = false
		if updateStopBtn then updateStopBtn() end
	end
	rebuild()
end)
rebuild()

task.spawn(function()
	while task.wait(.2) do
		local cnt = 0
		if C.Aura then
			local m = mover()
			if m then
				for _, p in ipairs(P:GetPlayers()) do
					local r = enemy(p) and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
					if r and (r.Position - m.Position).Magnitude <= C.AuraR then
						cnt += 1
						kill(p)
					end
				end
			end
		end
		if C.AutoKill and selPlr then kill(selPlr) end

		local tpStatus = lootBusy and "TP [H]: Loot Toplanıyor"
			or ((tpAuraActive and tpAuraTarget)
				and ("TP [H]: @" .. tpAuraTarget.Name)
				or (tpAuraTarget and ("TP [H]: Bekle (@" .. tpAuraTarget.Name .. " öldü)") or "TP [H]: Pasif"))
		auraLbl.Text = (C.Aura and ("Kill Aura: " .. cnt) or "Kill Aura: Pasif") .. " | " .. tpStatus
		auraLbl.TextColor3 = tpAuraActive and Color3.fromRGB(110, 235, 160) or (lootBusy and Color3.fromRGB(120, 225, 255) or (cnt > 0 and Color3.fromRGB(245, 195, 90) or Color3.fromRGB(185, 202, 235)))
	end
end)

local hasDraw = typeof(Drawing) == "table" and typeof(Drawing.new) == "function"
local esp, fb = {}, {}

local function cleanupPlayerVisuals(p)
	if esp[p] then
		pcall(function() esp[p].box.Visible = false; esp[p].box:Remove() end)
		pcall(function() esp[p].boxBg.Visible = false; esp[p].boxBg:Remove() end)
		pcall(function() esp[p].lbl.Visible = false; esp[p].lbl:Remove() end)
		pcall(function() esp[p].line.Visible = false; esp[p].line:Remove() end)
		pcall(function() esp[p].hpBg.Visible = false; esp[p].hpBg:Remove() end)
		pcall(function() esp[p].hp.Visible = false; esp[p].hp:Remove() end)
		if type(esp[p].b) == "table" then
			for _, l in ipairs(esp[p].b) do
				pcall(function() l.Visible = false; l:Remove() end)
			end
		end
		esp[p] = nil
	end
	if fb[p] then
		pcall(function() fb[p].h.Enabled = false; fb[p].h:Destroy() end)
		pcall(function() fb[p].b.Enabled = false; fb[p].b:Destroy() end)
		fb[p] = nil
	end
end

P.PlayerRemoving:Connect(cleanupPlayerVisuals)

local function hpColor(ratio)
	ratio = math.clamp(ratio, 0, 1)
	if ratio > .5 then
		return Color3.fromRGB(80, 235, 150):Lerp(Color3.fromRGB(250, 210, 80), (1 - ratio) * 2)
	end
	return Color3.fromRGB(250, 210, 80):Lerp(Color3.fromRGB(245, 75, 95), (.5 - ratio) * 2)
end

local t = 0
R.RenderStepped:Connect(function(dt)
	t += dt
	syncFov()
	stepAutoParry()
	if Main.Visible then
		for _, e in ipairs(stars) do
			e[3] = (e[3] + dt * e[4]) % 1
			e[1].Position = UDim2.new(e[2], 0, e[3], 0)
			e[1].BackgroundTransparency = .1 + .55 * (.5 + .5 * math.sin(t * 2.4 + e[5]))
		end
	end

	local cam = workspace.CurrentCamera
	if cam then
		stepAimbot(cam, dt, t)
		stepTriggerbot(cam, t)
		local mp = C.MagFov and fovTarget(C.MagR, t) or nil
		if C.OneShot and mp then
			local pl = P:GetPlayerFromCharacter(mp.Parent)
			if pl then kill(pl) end
		end

		if C.TpAura and tpAuraActive then
			local valid = tpAuraTarget and P:FindFirstChild(tpAuraTarget.Name) and enemy(tpAuraTarget)
			local m = mover()
			local head = valid and tpAuraTarget.Character and (tpAuraTarget.Character:FindFirstChild("Head") or tpAuraTarget.Character:FindFirstChild("HumanoidRootPart"))
			if valid and m and head then
				lastTargetPos = head.Position
				m.AssemblyLinearVelocity = Vector3.zero
				m.AssemblyAngularVelocity = Vector3.zero
				m.CFrame = CFrame.lookAt(head.Position + Vector3.new(0, C.TpAuraY, 0), head.Position)
				if (t - tpAuraLastHit) >= C.TpAuraCd then
					tpAuraLastHit = t
					tpAuraTriggerWeapon()
				end
			else
				local sweepPos = lastTargetPos
				tpAuraActive = false
				if updateStopBtn then updateStopBtn() end
				if sweepPos then
					startLootSweep(sweepPos)
				end
			end
		end

		local ch = lp and lp.Character
		local h = ch and ch:FindFirstChildOfClass("Humanoid")
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if h and h.Health > 0 then
			if not C.Speed then
				defSpd = h.WalkSpeed > 0 and h.WalkSpeed or defSpd
			elseif not (C.SkipSpd and rag(ch, h)) then
				local sp = h.WalkSpeed + (math.min(C.Walk, C.Cap) - h.WalkSpeed) * math.clamp(dt * 10, 0, 1)
				h.WalkSpeed = sp
				if C.Vel and hrp and h.MoveDirection.Magnitude > .05 then
					local v = hrp.AssemblyLinearVelocity
					local b = Vector3.new(v.X, 0, v.Z):Lerp(Vector3.new(h.MoveDirection.X, 0, h.MoveDirection.Z).Unit * sp, math.clamp(dt * 8, 0, 1))
					hrp.AssemblyLinearVelocity = Vector3.new(b.X, v.Y, b.Z)
				end
			end
		end

		if C.Fly then
			local m = mover()
			if m then
				local spd = U:IsKeyDown(Enum.KeyCode.LeftShift) and math.max(C.FlyS * 1.8, C.FlyB) or C.FlyS
				local d = Vector3.zero
				if U:IsKeyDown(Enum.KeyCode.W) then d += cam.CFrame.LookVector end
				if U:IsKeyDown(Enum.KeyCode.S) then d -= cam.CFrame.LookVector end
				if U:IsKeyDown(Enum.KeyCode.D) then d += cam.CFrame.RightVector end
				if U:IsKeyDown(Enum.KeyCode.A) then d -= cam.CFrame.RightVector end
				if U:IsKeyDown(Enum.KeyCode.Space) then d += Vector3.yAxis end
				if U:IsKeyDown(Enum.KeyCode.LeftControl) then d -= Vector3.yAxis end
				m.AssemblyLinearVelocity = Vector3.zero
				m.AssemblyAngularVelocity = Vector3.zero
				if d.Magnitude > 0 then
					local mv = d.Unit * spd * dt
					m.CFrame = CFrame.lookAt(m.Position + mv, m.Position + mv + cam.CFrame.LookVector)
				end
			end
		end

		local vp = cam.ViewportSize
		local tracerOrigin = Vector2.new(vp.X * .5, vp.Y)

		for _, p in ipairs(P:GetPlayers()) do
			if p ~= lp then
				local pc = p.Character
				local ph = pc and pc:FindFirstChildOfClass("Humanoid")
				local pr = pc and pc:FindFirstChild("HumanoidRootPart")
				local hd = pc and pc:FindFirstChild("Head")
				local ok = C.Esp and pc and ph and ph.Health > 0 and pr and hd
				local isFriendly = C.Team and lp.Team and p.Team and lp.Team == p.Team
				local ratio = ph and ph.MaxHealth > 0 and (ph.Health / ph.MaxHealth) or 0
				local accent = isFriendly and Color3.fromRGB(110, 220, 255) or hpColor(ratio)

				if hasDraw then
					esp[p] = esp[p] or {
						boxBg = (function()
							local s = Drawing.new("Square")
							s.Thickness = 3
							s.Filled = false
							s.Transparency = .45
							s.Color = Color3.fromRGB(5, 8, 18)
							return s
						end)(),
						box = (function()
							local s = Drawing.new("Square")
							s.Thickness = 1.5
							s.Filled = false
							return s
						end)(),
						hpBg = (function()
							local l = Drawing.new("Line")
							l.Thickness = 4
							l.Transparency = .65
							l.Color = Color3.fromRGB(8, 12, 24)
							return l
						end)(),
						hp = (function()
							local l = Drawing.new("Line")
							l.Thickness = 2
							return l
						end)(),
						line = (function()
							local l = Drawing.new("Line")
							l.Thickness = 1.35
							l.Transparency = .2
							return l
						end)(),
						lbl = (function()
							local x = Drawing.new("Text")
							x.Size = 13
							x.Center = true
							x.Outline = true
							x.Color = Color3.fromRGB(240, 246, 255)
							return x
						end)(),
						b = (function()
							local a = {}
							for i = 1, 6 do
								local l = Drawing.new("Line")
								l.Thickness = 1.3
								a[i] = l
							end
							return a
						end)(),
					}
					local e = esp[p]
					if not ok then
						e.boxBg.Visible = false
						e.box.Visible = false
						e.hpBg.Visible = false
						e.hp.Visible = false
						e.line.Visible = false
						e.lbl.Visible = false
						for _, l in ipairs(e.b) do l.Visible = false end
					else
						local t2 = cam:WorldToViewportPoint(hd.Position + Vector3.new(0, .85, 0))
						local b2 = cam:WorldToViewportPoint(pr.Position - Vector3.new(0, 3, 0))
						local r2, rOk = cam:WorldToViewportPoint(pr.Position)
						local dist = hrp and math.floor((pr.Position - hrp.Position).Magnitude) or 0

						local showBox = C.Box and rOk
						e.box.Visible = showBox
						e.boxBg.Visible = showBox
						e.hpBg.Visible = showBox
						e.hp.Visible = showBox
						if showBox then
							local h2 = math.max(12, math.abs(b2.Y - t2.Y))
							local w2 = h2 * .55
							local pos = Vector2.new(r2.X - w2 * .5, t2.Y)
							local sz = Vector2.new(w2, h2)
							e.boxBg.Size = sz
							e.boxBg.Position = pos
							e.box.Size = sz
							e.box.Position = pos
							e.box.Color = accent

							local barX = pos.X - 5
							e.hpBg.From = Vector2.new(barX, pos.Y)
							e.hpBg.To = Vector2.new(barX, pos.Y + h2)
							e.hp.From = Vector2.new(barX, pos.Y + h2 * (1 - ratio))
							e.hp.To = Vector2.new(barX, pos.Y + h2)
							e.hp.Color = hpColor(ratio)
						end

						e.line.Visible = C.Line and rOk
						if C.Line then
							e.line.From = tracerOrigin
							e.line.To = Vector2.new(r2.X, math.clamp(b2.Y, 0, vp.Y))
							e.line.Color = accent
						end

						e.lbl.Visible = C.Tag and rOk
						if C.Tag then
							e.lbl.Text = ("%s [%dm] | %dHP"):format(p.DisplayName, dist, math.floor(ph.Health))
							e.lbl.Position = Vector2.new(r2.X, t2.Y - 18)
							e.lbl.Color = accent
						end

						local pairsList = {
							{ "Head", "UpperTorso" },
							{ "UpperTorso", "LowerTorso" },
							{ "UpperTorso", "LeftUpperArm" },
							{ "UpperTorso", "RightUpperArm" },
							{ "LowerTorso", "LeftUpperLeg" },
							{ "LowerTorso", "RightUpperLeg" },
						}
						for i, pair in ipairs(pairsList) do
							local p0 = pc:FindFirstChild(pair[1]) or pc:FindFirstChild("Torso")
							local p1 = pc:FindFirstChild(pair[2]) or pc:FindFirstChild("Torso")
							local l = e.b[i]
							if C.Skel and p0 and p1 then
								local a, aO = cam:WorldToViewportPoint(p0.Position)
								local b, bO = cam:WorldToViewportPoint(p1.Position)
								l.From = Vector2.new(a.X, a.Y)
								l.To = Vector2.new(b.X, b.Y)
								l.Color = accent
								l.Visible = aO and bO
							else
								l.Visible = false
							end
						end
					end
				else
					fb[p] = fb[p] or (function()
						local hGui = Instance.new("Highlight")
						hGui.FillTransparency = .75
						hGui.OutlineTransparency = .1
						hGui.Parent = parent
						local bGui = Instance.new("BillboardGui")
						bGui.Size = UDim2.new(0, 190, 0, 28)
						bGui.StudsOffset = Vector3.new(0, 3.2, 0)
						bGui.AlwaysOnTop = true
						bGui.Parent = parent
						local x = Instance.new("TextLabel")
						x.Size = UDim2.new(1, 0, 1, 0)
						x.BackgroundTransparency = 1
						x.TextColor3 = Color3.fromRGB(240, 246, 255)
						x.TextStrokeTransparency = .25
						x.Font = Enum.Font.GothamBold
						x.TextSize = 12
						x.Parent = bGui
						return { h = hGui, b = bGui, x = x }
					end)()
					fb[p].h.Adornee = ok and C.Box and pc or nil
					fb[p].h.Enabled = ok and C.Box
					fb[p].h.OutlineColor = accent
					fb[p].b.Adornee = ok and C.Tag and hd or nil
					fb[p].b.Enabled = ok and C.Tag
					if ok and C.Tag then
						local dist = hrp and math.floor((pr.Position - hrp.Position).Magnitude) or 0
						fb[p].x.Text = ("%s [%dm] | %dHP"):format(p.DisplayName, dist, math.floor(ph.Health))
						fb[p].x.TextColor3 = accent
					end
				end
			end
		end
	end
end)
