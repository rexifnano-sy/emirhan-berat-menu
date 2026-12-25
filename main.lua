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
	Skel = true,
	Box = true,
	Tag = false,
	Line = true,
	Fly = false,
	FlyS = 140,
	FlyB = 260,
	AutoParry = false,
	ParryPad = 7,
	ParryPingMs = 80,
	ParryCd = 0.18,
	PlayerFovEnabled = false,
	PlayerFov = 90,
	Mevlana = false,
	MevlanaSpeed = 28,
}

local selPlr, syncFly, rebuild, syncTpAura, updateStopBtn
local tpAuraTarget, tpAuraActive, tpAuraLastHit = nil, false, 0
local parryKey = Enum.KeyCode.F
local lastParryAt, lastBallPos, lastBallTime = 0, nil, nil
local mevlanaYaw, savedAutoRotate = 0, nil
local defaultFov = (workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView) or 70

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

local function syncPlayerFov()
	local cam = workspace.CurrentCamera
	if not cam then return end
	if C.PlayerFovEnabled then
		cam.FieldOfView = math.clamp(tonumber(C.PlayerFov) or 90, 1, 1000)
	else
		cam.FieldOfView = defaultFov
	end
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

local tabNames = { "AIM", "FOV", "ESP", "TP", "KILL", "SPEED", "BALL" }
local tabHeights = { AIM = 504, FOV = 280, ESP = 380, TP = 452, KILL = 590, SPEED = 240, BALL = 270 }

local tabs, pages = {}, {}
for i, name in ipairs(tabNames) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1 / #tabNames, -6, 0, 36)
	b.Position = UDim2.new((i - 1) / #tabNames, 8 - (i - 1) * 3, 0, 54)
	b.BorderSizePixel = 0
	b.Text = name
	b.TextSize = 10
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

local A, F, E, T, K, S, B = pages.AIM, pages.FOV, pages.ESP, pages.TP, pages.KILL, pages.SPEED, pages.BALL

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
local function syncAimPartBtn() aimPartBtn.Text = C.AimPart end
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

tog(F, 8, "Oyuncu FOV Aktif", "PlayerFovEnabled", syncPlayerFov)
adj(F, 52, "Oyuncu FOV (1-1000)", "PlayerFov", 50, 1, 1000, syncPlayerFov)
tog(F, 96, "Mevlana (Spinbot)", "Mevlana", function()
	local ch = lp.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if C.Mevlana and hum then
		if savedAutoRotate == nil then savedAutoRotate = hum.AutoRotate end
		hum.AutoRotate = false
	elseif hum and savedAutoRotate ~= nil then
		hum.AutoRotate = savedAutoRotate
		savedAutoRotate = nil
	end
end)
adj(F, 140, "Mevlana Hızı", "MevlanaSpeed", 4, 1, 120)

local fovResetRow, fovResetLbl = row(F, 184, "FOV Varsayılana Dön")
fovResetLbl.Size = UDim2.new(1, -146, 1, 0)
local fovResetBtn = Instance.new("TextButton")
fovResetBtn.Size = UDim2.new(0, 126, 0, 26)
fovResetBtn.Position = UDim2.new(1, -136, .5, -13)
fovResetBtn.BackgroundColor3 = Color3.fromRGB(58, 125, 240)
fovResetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
fovResetBtn.BorderSizePixel = 0
fovResetBtn.Text = "SIFIRLA"
fovResetBtn.TextSize = 11
fovResetBtn.Font = Enum.Font.GothamBold
fovResetBtn.ZIndex = 25
fovResetBtn.Parent = fovResetRow
rnd(fovResetBtn, 7)
fx(fovResetBtn, 1.05)
fovResetBtn.MouseButton1Click:Connect(function()
	C.PlayerFovEnabled = false
	C.PlayerFov = defaultFov
	syncPlayerFov()
	rebuild()
end)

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
	if ko and ko:IsA("BoolValue") and ko.Value then return true end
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
	local hp = ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChildWhichIsA("BasePart")
	if fireRem and hp then
		pcall(fireRem.FireServer, fireRem, hp, hp.Position, C.OneShot and h.MaxHealth or 25)
	end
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
	local candidate = (tpAuraTarget and enemy(tpAuraTarget)) and tpAuraTarget or ((selPlr and enemy(selPlr)) and selPlr or nil)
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
		if p ~= lp and p ~= exclude and enemy(p) then table.insert(list, p) end
	end
	if #list == 0 then return (exclude and enemy(exclude)) and exclude or nil end
	if origin then
		table.sort(list, function(a, b)
			local ra = a.Character and (a.Character:FindFirstChild("HumanoidRootPart") or a.Character:FindFirstChildWhichIsA("BasePart"))
			local rb = b.Character and (b.Character:FindFirstChild("HumanoidRootPart") or b.Character:FindFirstChildWhichIsA("BasePart"))
			return (ra and (ra.Position - origin).Magnitude or math.huge) < (rb and (rb.Position - origin).Magnitude or math.huge)
		end)
	end
	return list[1]
end

local function handleTpAuraKey()
	local currentValid = tpAuraTarget and P:FindFirstChild(tpAuraTarget.Name) and enemy(tpAuraTarget)
	local candidate = currentValid and pickNextTpAuraTarget(tpAuraTarget) or ((selPlr and enemy(selPlr)) and selPlr or pickNextTpAuraTarget(nil))
	if candidate then
		tpAuraTarget = candidate
		selPlr = candidate
		C.TpAura = true
		tpAuraActive = true
	else
		tpAuraTarget = nil
		tpAuraActive = false
		C.TpAura = false
	end
	if syncTpAura then syncTpAura() end
	updateStopBtn()
	if rebuild then rebuild() end
end

local function findTrackedBall(rootPos)
	local ballsFolder = workspace:FindFirstChild("Balls")
	local bestPart, bestDist = nil, math.huge
	local pool = ballsFolder and ballsFolder:GetChildren() or {}
	if #pool == 0 then
		for _, o in ipairs(workspace:GetChildren()) do
			local n = o.Name:lower()
			if n:find("ball") or n:find("sphere") then table.insert(pool, o) end
		end
	end
	for _, obj in ipairs(pool) do
		local part = obj:IsA("BasePart") and obj or (obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")))
		if part then
			local d = rootPos and (part.Position - rootPos).Magnitude or 0
			if d < bestDist then bestDist, bestPart = d, part end
		end
	end
	return bestPart, bestDist
end

local function triggerParry()
	local now = os.clock()
	if (now - lastParryAt) < C.ParryCd then return end
	lastParryAt = now
	if VIM then
		pcall(function()
			VIM:SendKeyEvent(true, parryKey, false, game)
			task.delay(0.03, function() pcall(VIM.SendKeyEvent, VIM, false, parryKey, false, game) end)
		end)
	elseif typeof(keypress) == "function" and typeof(keyrelease) == "function" then
		pcall(function()
			keypress(0x46)
			task.delay(0.03, function() pcall(keyrelease, 0x46) end)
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
	lastBallPos, lastBallTime = pos, now
	local speed = vel.Magnitude
	local toPlayer = root.Position - pos
	local aimDot = (dist > 0.05 and speed > 1) and toPlayer.Unit:Dot(vel.Unit) or -1
	local tti = speed > 1 and (dist / speed) or math.huge
	local window = (C.ParryPad / math.max(speed, 1)) + (C.ParryPingMs / 1000)
	ballStatusLbl.Text = ("Top: %.0f stud | %.0f u/s | Parry: %s"):format(dist, speed, parryKey.Name)
	if C.AutoParry and aimDot >= 0.72 and speed >= 5 and tti <= window then triggerParry() end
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

local AIM_CFG = { maxAimDeltaPerSec = 45, stickSec = .35, leadFactor = .12, trigCooldown = .11 }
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

local function predictAimPos(cam, part)
	local dist = (part.Position - cam.CFrame.Position).Magnitude
	local leadTime = math.clamp(dist / 650, 0, .18) * AIM_CFG.leadFactor
	local predicted = part.Position + part.AssemblyLinearVelocity * leadTime
	if predicted.X ~= predicted.X or predicted.Y ~= predicted.Y or predicted.Z ~= predicted.Z then return part.Position end
	return predicted
end

local function fovTarget(rad, now)
	local cam = workspace.CurrentCamera
	if not cam then return nil, nil end
	local vp = cam.ViewportSize
	local center = Vector2.new(vp.X * .5, vp.Y * .5)
	if lockedPlayer and now <= lockedUntil and enemy(lockedPlayer) then
		local ch = lockedPlayer.Character
		local pt = getAimPart(ch)
		if pt then
			local sp, ok = cam:WorldToViewportPoint(pt.Position)
			if ok and sp.Z > 0 and (Vector2.new(sp.X, sp.Y) - center).Magnitude <= rad * 1.4 then return pt, ch end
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
					if d <= bestScore then bestScore, bestPart, bestChar, bestPlr = d, pt, ch, p end
				end
			end
		end
	end
	if bestPlr then lockedPlayer, lockedUntil = bestPlr, now + AIM_CFG.stickSec end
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
	local targetPos = predictAimPos(cam, pt)
	if (targetPos - cam.CFrame.Position).Magnitude < 1e-3 then return end
	local desired = CFrame.lookAt(cam.CFrame.Position, targetPos)
	local smooth = tonumber(C.Smooth) or 0
	local alpha = smooth <= 0 and 1 or math.clamp(dt * math.clamp(AIM_CFG.maxAimDeltaPerSec / math.max(smooth * .35, 0.35), 4, 90), 0, 1)
	cam.CFrame = cam.CFrame:Lerp(desired, alpha)
end

local function releaseTrigger()
	if trigDownUntil > 0 then
		trigDownUntil = 0
		if VIM then pcall(VIM.SendMouseButtonEvent, VIM, 0, 0, 0, false, game, 1)
		elseif typeof(mouse1release) == "function" then pcall(mouse1release) end
	end
end

local function stepTriggerbot(cam, now)
	if not (C.Trig and cam) then trigPendingSince = nil; releaseTrigger(); return end
	if trigDownUntil > 0 and now >= trigDownUntil then releaseTrigger() end
	local pt, ch = fovTarget(math.max(C.TrigR, C.AimFov and C.AimR or C.TrigR), now)
	if not pt or not ch then trigPendingSince = nil; return end
	local sp, ok = cam:WorldToViewportPoint(pt.Position)
	if not ok or sp.Z <= 0 then trigPendingSince = nil; return end
	local center = Vector2.new(cam.ViewportSize.X * .5, cam.ViewportSize.Y * .5)
	if (Vector2.new(sp.X, sp.Y) - center).Magnitude > C.TrigR then trigPendingSince = nil; return end
	trigPendingSince = trigPendingSince or now
	if (now - trigPendingSince) < ((tonumber(C.TrigMs) or 70) / 1000) or (now - lastTrigAt) < AIM_CFG.trigCooldown then return end
	lastTrigAt, trigPendingSince = now, nil
	if VIM then
		pcall(VIM.SendMouseButtonEvent, VIM, center.X, center.Y, 0, true, game, 1)
		trigDownUntil = now + .035
	elseif typeof(mouse1press) == "function" then
		pcall(mouse1press); trigDownUntil = now + .035
	elseif typeof(mouse1click) == "function" then
		pcall(mouse1click)
	end
end

local function stepMovementAndMevlana(cam, dt)
	local m, hum = mover()
	if not (m and hum) then return end
	local ch = lp.Character
	local ragNow = rag(ch, hum)

	if C.Speed and not (C.SkipSpd and ragNow) then
		local targetSpd = math.clamp(tonumber(C.Walk) or 22, 16, tonumber(C.Cap) or 36)
		hum.WalkSpeed = targetSpd
		if C.Vel and hum.MoveDirection.Magnitude > 0.05 then
			m.AssemblyLinearVelocity = Vector3.new(hum.MoveDirection.X * targetSpd, m.AssemblyLinearVelocity.Y, hum.MoveDirection.Z * targetSpd)
		end
	end

	if C.Fly then
		local dir = Vector3.zero
		if U:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
		if U:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
		if U:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
		if U:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
		if U:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
		if U:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
		if dir.Magnitude > 0 then dir = dir.Unit end
		local spd = tonumber(C.FlyS) or 140
		m.AssemblyLinearVelocity = dir * spd
		m.CFrame = m.CFrame + dir * spd * dt
	end

	if C.Mevlana and not hum.SeatPart then
		mevlanaYaw = (mevlanaYaw + (tonumber(C.MevlanaSpeed) or 28) * dt * 10) % 360
		local pos = m.Position
		m.CFrame = CFrame.new(pos) * CFrame.Angles(0, math.rad(mevlanaYaw), 0)
	end
end

local function stepCombatAuras(now)
	local m = mover()
	local origin = m and m.Position
	local auraCount = 0
	if C.Aura and origin then
		local r = tonumber(C.AuraR) or 25
		for _, p in ipairs(P:GetPlayers()) do
			if enemy(p) then
				local rp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if rp and (rp.Position - origin).Magnitude <= r then
					kill(p)
					auraCount += 1
				end
			end
		end
	end
	if C.AutoKill and selPlr and enemy(selPlr) then
		kill(selPlr)
	end
	if C.TpAura and tpAuraActive and tpAuraTarget and enemy(tpAuraTarget) and m then
		local tr = tpAuraTarget.Character and tpAuraTarget.Character:FindFirstChild("HumanoidRootPart")
		if tr then
			if (now - tpAuraLastHit) >= (tonumber(C.TpAuraCd) or 0.16) then
				tpAuraLastHit = now
				m.AssemblyLinearVelocity = Vector3.zero
				m.CFrame = CFrame.lookAt(tr.Position + Vector3.new(0, tonumber(C.TpAuraY) or 2.5, 0), tr.Position)
				kill(tpAuraTarget)
			end
		end
	end
	auraLbl.Text = ("Kill Aura: %s (%d) | TP Aura [H]: %s"):format(
		C.Aura and "Aktif" or "Pasif",
		auraCount,
		(C.TpAura and tpAuraActive) and "Aktif" or "Pasif"
	)
end

local hasDrawing = typeof(Drawing) == "table" and typeof(Drawing.new) == "function"
local espCache = {}
local BONE_PAIRS_R15 = {
	{ "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
	{ "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
	{ "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
	{ "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
	{ "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
}
local BONE_PAIRS_R6 = {
	{ "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" }, { "Torso", "Left Leg" }, { "Torso", "Right Leg" },
}

local function newLine(thickness, col)
	if not hasDrawing then return nil end
	local ok, ln = pcall(Drawing.new, "Line")
	if not (ok and ln) then return nil end
	ln.Thickness, ln.Color, ln.Visible = thickness, col, false
	return ln
end

local function getEspEntry(p)
	if espCache[p] then return espCache[p] end
	local entry = { outline = nil, box = nil, lines = {}, adorn = nil }
	if hasDrawing then
		local okO, out = pcall(Drawing.new, "Square")
		local okB, bx = pcall(Drawing.new, "Square")
		if okO and okB and out and bx then
			out.Thickness, out.Color, out.Filled, out.Visible = 3.5, Color3.fromRGB(0, 0, 0), false, false
			bx.Thickness, bx.Color, bx.Filled, bx.Visible = 1.6, Color3.fromRGB(90, 220, 255), false, false
			entry.outline, entry.box = out, bx
		end
		for i = 1, 16 do entry.lines[i] = newLine(1.5, Color3.fromRGB(255, 220, 90)) end
	end
	espCache[p] = entry
	return entry
end

local function clearEspEntry(p)
	local entry = espCache[p]
	if not entry then return end
	if entry.outline then pcall(entry.outline.Remove, entry.outline) end
	if entry.box then pcall(entry.box.Remove, entry.box) end
	if entry.lines then for _, ln in ipairs(entry.lines) do pcall(ln.Remove, ln) end end
	if entry.adorn then pcall(entry.adorn.Destroy, entry.adorn) end
	espCache[p] = nil
end

local function stepEsp(cam)
	for p in pairs(espCache) do if not P:FindFirstChild(p.Name) then clearEspEntry(p) end end
	for _, p in ipairs(P:GetPlayers()) do
		if p == lp or not C.Esp or not cam then clearEspEntry(p); continue end
		local ch = p.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		local head = ch and ch:FindFirstChild("Head")
		if not (hum and hum.Health > 0 and hrp and head) then clearEspEntry(p); continue end
		local entry = getEspEntry(p)
		local isEnemy = not (C.Team and lp.Team and p.Team and lp.Team == p.Team)
		local col = isEnemy and Color3.fromRGB(255, 75, 95) or Color3.fromRGB(80, 230, 140)
		local skelCol = isEnemy and Color3.fromRGB(255, 215, 85) or Color3.fromRGB(130, 245, 255)

		if C.Box and entry.outline and entry.box then
			local topSp, topOk = cam:WorldToViewportPoint(head.Position + Vector3.new(0, head.Size.Y * 0.65, 0))
			local botSp, botOk = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, hrp.Size.Y * 1.65, 0))
			if (topOk or botOk) and topSp.Z > 0 and botSp.Z > 0 then
				local h = math.max(8, math.abs(botSp.Y - topSp.Y))
				local w = math.max(6, h * 0.56)
				local x, y = topSp.X - w * 0.5, math.min(topSp.Y, botSp.Y)
				entry.outline.Position, entry.outline.Size, entry.outline.Visible = Vector2.new(x, y), Vector2.new(w, h), true
				entry.box.Color, entry.box.Position, entry.box.Size, entry.box.Visible = col, Vector2.new(x, y), Vector2.new(w, h), true
			else
				entry.outline.Visible, entry.box.Visible = false, false
			end
		else
			if entry.outline then entry.outline.Visible = false end
			if entry.box then entry.box.Visible = false end
		end

		if C.Skel and hasDrawing and #entry.lines > 0 then
			local pairsList = ch:FindFirstChild("UpperTorso") and BONE_PAIRS_R15 or BONE_PAIRS_R6
			local idx = 0
			for _, pair in ipairs(pairsList) do
				idx += 1
				local ln = entry.lines[idx]
				if not ln then break end
				local p0, p1 = ch:FindFirstChild(pair[1]), ch:FindFirstChild(pair[2])
				if p0 and p0:IsA("BasePart") and p1 and p1:IsA("BasePart") then
					local s0, o0 = cam:WorldToViewportPoint(p0.Position)
					local s1, o1 = cam:WorldToViewportPoint(p1.Position)
					if (o0 or o1) and s0.Z > 0 and s1.Z > 0 then
						ln.From, ln.To, ln.Color, ln.Visible = Vector2.new(s0.X, s0.Y), Vector2.new(s1.X, s1.Y), skelCol, true
					else
						ln.Visible = false
					end
				else
					ln.Visible = false
				end
			end
			for i = idx + 1, #entry.lines do entry.lines[i].Visible = false end
		elseif entry.lines then
			for _, ln in ipairs(entry.lines) do ln.Visible = false end
		end

		if C.Box and not (entry.outline and entry.box) and C.EspForceFallback then
			if not entry.adorn then
				local ad = Instance.new("BoxHandleAdornment")
				ad.Name, ad.AlwaysOnTop, ad.ZIndex, ad.Transparency, ad.Parent = "BeratBoxEsp", true, 10, 0.55, Gui
				entry.adorn = ad
			end
			entry.adorn.Adornee, entry.adorn.Size, entry.adorn.Color3, entry.adorn.Visible = hrp, Vector3.new(4, 5.5, 2), col, true
		elseif entry.adorn then
			entry.adorn.Visible = false
		end
	end
end
P.PlayerRemoving:Connect(clearEspEntry)

rebuild = function()
	for _, l in ipairs({ tpList, kList }) do
		for _, c in ipairs(l:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
	end
	if selPlr and not P:FindFirstChild(selPlr.Name) then selPlr = nil end
	if tpAuraTarget and not P:FindFirstChild(tpAuraTarget.Name) then tpAuraTarget, tpAuraActive = nil, false end
	selLbl.Text = selPlr and ("Hedef: " .. selPlr.DisplayName .. " (@" .. selPlr.Name .. ")") or "Hedef: Seçilmedi"
	for _, p in ipairs(P:GetPlayers()) do
		if p ~= lp then
			local txt = p.DisplayName .. " (@" .. p.Name .. ")"
			local tb = Instance.new("TextButton")
			tb.Size, tb.BackgroundColor3, tb.BorderSizePixel = UDim2.new(1, -12, 0, 34), Color3.fromRGB(28, 36, 62), 0
			tb.TextColor3, tb.TextSize, tb.Font, tb.ZIndex, tb.Text, tb.Parent = Color3.fromRGB(240, 246, 255), 12, Enum.Font.GothamBold, 25, txt, tpList
			rnd(tb, 8); fx(tb, 1.05)
			tb.MouseButton1Click:Connect(function()
				local m = mover()
				local th = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if m and th then
					m.AssemblyLinearVelocity = Vector3.zero
					m.CFrame = CFrame.lookAt(th.Position + th.CFrame.LookVector * -3 + Vector3.new(0, 1.5, 0), th.Position)
				end
			end)
			local kb = Instance.new("TextButton")
			kb.Size, kb.BorderSizePixel = UDim2.new(1, -12, 0, 34), 0
			local s = selPlr == p
			local locked = tpAuraActive and tpAuraTarget == p
			kb.BackgroundColor3 = locked and Color3.fromRGB(45, 135, 225) or (s and Color3.fromRGB(190, 50, 65) or Color3.fromRGB(28, 36, 62))
			kb.TextColor3, kb.TextSize, kb.Font, kb.ZIndex, kb.Parent = Color3.fromRGB(255, 255, 255), 12, Enum.Font.GothamBold, 25, kList
			kb.Text = (locked and "[TP-H] " or (s and "[SEÇİLİ] " or "")) .. txt
			rnd(kb, 8); fx(kb, .96)
			kb.MouseButton1Click:Connect(function() selPlr = (selPlr == p) and nil or p; rebuild() end)
		end
	end
end

rebuild()
P.PlayerAdded:Connect(rebuild)
P.PlayerRemoving:Connect(rebuild)
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(syncPlayerFov)

R.RenderStepped:Connect(function(dt)
	local now = os.clock()
	local cam = workspace.CurrentCamera
	syncFov()
	syncPlayerFov()
	stepAimbot(cam, dt, now)
	stepTriggerbot(cam, now)
	stepMovementAndMevlana(cam, dt)
	stepCombatAuras(now)
	stepAutoParry()
	stepEsp(cam)
end)
