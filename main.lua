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

local L = game:GetService("Lighting")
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
	FpsPack = false,
}

local selPlr, syncFly, rebuild, syncTpAura, updateStopBtn
local tpAuraTarget, tpAuraActive, tpAuraLastHit = nil, false, 0
local parryKey = Enum.KeyCode.F
local lastParryAt, lastBallPos, lastBallTime = 0, nil, nil
local mevlanaYaw, savedAutoRotate = 0, nil
local defaultFov = (workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView) or 70

local function isSameTeam(plr)
	if not C.Team then return false end
	if lp.Team and plr.Team then return lp.Team == plr.Team end
	return lp.TeamColor == plr.TeamColor
end

local function resolvePart(ch, mode)
	if not ch then return nil end
	if mode == "Head" then
		return ch:FindFirstChild("Head")
	elseif mode == "Neck" then
		return ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso") or ch:FindFirstChild("Head")
	end
	return ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso")
end

local function getAimOrigin(cam)
	if U.MouseBehavior == Enum.MouseBehavior.LockCenter then
		return Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	end
	local m = U:GetMouseLocation()
	return Vector2.new(m.X, m.Y)
end

-- SADE AIMBOT (eskisi gibi)
local Aimbot = {}
do
	local bound = false

	function Aimbot.GetTarget()
		local cam = workspace.CurrentCamera
		if not cam then return nil end
		local origin = getAimOrigin(cam)
		local bestPart, bestDist = nil, tonumber(C.AimR) or 160

		for _, plr in ipairs(P:GetPlayers()) do
			if plr ~= lp and not isSameTeam(plr) and plr.Character then
				local hum = plr.Character:FindFirstChildOfClass("Humanoid")
				local dead = not hum or hum.Health <= 0
				local rag = C.SkipRag and hum and hum:GetState() == Enum.HumanoidStateType.Physics
				if not dead and not rag then
					local part = resolvePart(plr.Character, C.AimPart)
					if part and part:IsA("BasePart") then
						local sp, onScreen = cam:WorldToViewportPoint(part.Position)
						if onScreen and sp.Z > 0 then
							local dist = (Vector2.new(sp.X, sp.Y) - origin).Magnitude
							if dist <= bestDist then
								bestDist = dist
								bestPart = part
							end
						end
					end
				end
			end
		end
		return bestPart
	end

	function Aimbot.Step(dt)
		if not C.AimFov then return end
		if not U:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return end
		local cam = workspace.CurrentCamera
		local target = Aimbot.GetTarget()
		if not cam or not target then return end

		local cur = cam.CFrame
		local goal = CFrame.lookAt(cur.Position, target.Position)
		local smooth = tonumber(C.Smooth) or 0
		if smooth <= 0 then
			cam.CFrame = goal
			return
		end
		local alpha = math.clamp(1 - math.exp(-(60 / math.max(smooth, 0.25)) * math.max(dt, 1 / 240)), 0.08, 1)
		cam.CFrame = cur:Lerp(goal, alpha)
	end

	function Aimbot.Bind()
		if bound then return end
		bound = true
		R:BindToRenderStep("EmirhanBeratAimbot", Enum.RenderPriority.Camera.Value + 2, function(dt)
			Aimbot.Step(dt)
		end)
	end
end

-- ESP MOTORU (Highlight + BillboardGui + opsiyonel Drawing Box/Line)
local EspEngine = {}
do
	local hasDrawing = typeof(Drawing) == "table" and typeof(Drawing.new) == "function"
	local entries = {}

	local function newDraw(kind, props)
		if not hasDrawing then return nil end
		local ok, obj = pcall(Drawing.new, kind)
		if not ok or not obj then return nil end
		for k, v in pairs(props) do
			pcall(function() obj[k] = v end)
		end
		return obj
	end

	local function clearEntry(plr)
		local e = entries[plr]
		if not e then return end
		if e.highlight then pcall(e.highlight.Destroy, e.highlight) end
		if e.billboard then pcall(e.billboard.Destroy, e.billboard) end
		if e.box then pcall(e.box.Remove, e.box) end
		if e.line then pcall(e.line.Remove, e.line) end
		entries[plr] = nil
	end

	local function ensureEntry(plr)
		local e = entries[plr]
		if e then return e end
		e = {
			highlight = Instance.new("Highlight"),
			billboard = Instance.new("BillboardGui"),
			label = Instance.new("TextLabel"),
			box = newDraw("Square", { Thickness = 1.5, Filled = false, Visible = false }),
			line = newDraw("Line", { Thickness = 1.25, Visible = false }),
		}
		e.highlight.Name = "EB_HL"
		e.highlight.FillTransparency = 0.72
		e.highlight.OutlineTransparency = 0.1
		e.highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		e.highlight.Parent = Gui

		e.billboard.Name = "EB_TAG"
		e.billboard.Size = UDim2.new(0, 180, 0, 34)
		e.billboard.StudsOffset = Vector3.new(0, 3.2, 0)
		e.billboard.AlwaysOnTop = true
		e.billboard.Parent = Gui

		e.label.Size = UDim2.new(1, 0, 1, 0)
		e.label.BackgroundTransparency = 1
		e.label.TextColor3 = Color3.fromRGB(240, 248, 255)
		e.label.TextStrokeTransparency = 0.2
		e.label.Font = Enum.Font.GothamBold
		e.label.TextSize = 12
		e.label.Parent = e.billboard

		entries[plr] = e
		return e
	end

	function EspEngine.ClearAll()
		for plr in pairs(entries) do
			clearEntry(plr)
		end
	end

	function EspEngine.Step()
		local cam = workspace.CurrentCamera
		if not C.Esp or not cam then
			EspEngine.ClearAll()
			return
		end

		for plr in pairs(entries) do
			if plr.Parent ~= P then
				clearEntry(plr)
			end
		end

		local vp = cam.ViewportSize
		local bottomCenter = Vector2.new(vp.X * 0.5, vp.Y)

		for _, plr in ipairs(P:GetPlayers()) do
			if plr == lp or isSameTeam(plr) then
				clearEntry(plr)
			else
				local ch = plr.Character
				local root = ch and ch:FindFirstChild("HumanoidRootPart")
				local head = ch and ch:FindFirstChild("Head")
				local hum = ch and ch:FindFirstChildOfClass("Humanoid")
				local valid = ch and root and hum and hum.Health > 0
				if valid and C.SkipRag and hum:GetState() == Enum.HumanoidStateType.Physics then
					valid = false
				end

				if not valid then
					clearEntry(plr)
				else
					local e = ensureEntry(plr)
					local col = (plr.Team and plr.Team.TeamColor and plr.Team.TeamColor.Color) or Color3.fromRGB(90, 195, 255)

					e.highlight.Adornee = ch
					e.highlight.FillColor = col
					e.highlight.OutlineColor = col
					e.highlight.Enabled = C.Skel or C.EspForceFallback

					local dist = math.floor((root.Position - cam.CFrame.Position).Magnitude)
					local hp = math.floor(hum.Health)
					e.billboard.Adornee = head or root
					e.billboard.Enabled = C.Tag or C.EspForceFallback
					e.label.TextColor3 = col
					e.label.Text = string.format("%s [%d HP | %dm]", plr.DisplayName or plr.Name, hp, dist)

					local topPos, topVis = cam:WorldToViewportPoint((head or root).Position + Vector3.new(0, 1.1, 0))
					local botPos, botVis = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 3.0, 0))
					local onScreen = (topVis or botVis) and (topPos.Z > 0 or botPos.Z > 0)

					if e.box then
						if C.Box and onScreen then
							local h = math.clamp(math.abs(botPos.Y - topPos.Y), 16, 400)
							local w = h * 0.58
							local cx = (topPos.X + botPos.X) * 0.5
							local ty = math.min(topPos.Y, botPos.Y)
							e.box.Visible = true
							e.box.Color = col
							e.box.Size = Vector2.new(w, h)
							e.box.Position = Vector2.new(cx - w * 0.5, ty)
						else
							e.box.Visible = false
						end
					end

					if e.line then
						if C.Line and onScreen then
							e.line.Visible = true
							e.line.Color = col
							e.line.From = bottomCenter
							e.line.To = Vector2.new(botPos.X, botPos.Y)
						else
							e.line.Visible = false
						end
					end
				end
			end
		end
	end

	P.PlayerRemoving:Connect(clearEntry)
end

-- FPS PACK
local FpsPack = {}
do
	local state = {
		active = false,
		captured = false,
		lighting = {},
		terrain = {},
		parts = {},
		effects = {},
		conn = nil,
	}

	local function capture()
		if state.captured then return end
		state.captured = true
		state.lighting = {
			GlobalShadows = L.GlobalShadows,
			Brightness = L.Brightness,
			EnvironmentSpecularScale = L.EnvironmentSpecularScale,
			EnvironmentDiffuseScale = L.EnvironmentDiffuseScale,
		}
		local terrain = workspace:FindFirstChildOfClass("Terrain")
		if terrain then
			state.terrain = {
				WaterWaveSize = terrain.WaterWaveSize,
				WaterWaveSpeed = terrain.WaterWaveSpeed,
				WaterReflectance = terrain.WaterReflectance,
				WaterTransparency = terrain.WaterTransparency,
				Decoration = terrain.Decoration,
			}
		end
		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("BasePart") then
				state.parts[obj] = { obj.Material, obj.CastShadow }
			elseif obj:IsA("Decal") or obj:IsA("Texture") then
				state.effects[obj] = obj.Transparency
			elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
				state.effects[obj] = obj.Enabled
			end
		end
	end

	local function applyObj(obj)
		if obj:IsA("BasePart") then
			if not state.parts[obj] then state.parts[obj] = { obj.Material, obj.CastShadow } end
			pcall(function()
				obj.CastShadow = false
				if not lp.Character or not obj:IsDescendantOf(lp.Character) then
					obj.Material = Enum.Material.SmoothPlastic
				end
			end)
		elseif obj:IsA("Decal") or obj:IsA("Texture") then
			if state.effects[obj] == nil then state.effects[obj] = obj.Transparency end
			pcall(function() obj.Transparency = 1 end)
		elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
			if state.effects[obj] == nil then state.effects[obj] = obj.Enabled end
			pcall(function() obj.Enabled = false end)
		end
	end

	function FpsPack.SetEnabled(enabled)
		if enabled then
			capture()
			state.active = true
			pcall(function()
				L.GlobalShadows = false
				L.EnvironmentSpecularScale = 0
				L.EnvironmentDiffuseScale = 0
			end)
			local terrain = workspace:FindFirstChildOfClass("Terrain")
			if terrain then
				pcall(function()
					terrain.WaterWaveSize = 0
					terrain.WaterWaveSpeed = 0
					terrain.WaterReflectance = 0
					terrain.WaterTransparency = 1
					terrain.Decoration = false
				end)
			end
			for obj in pairs(state.parts) do if obj.Parent then applyObj(obj) end end
			for obj in pairs(state.effects) do if obj.Parent then applyObj(obj) end end
			if not state.conn then
				state.conn = workspace.DescendantAdded:Connect(function(obj)
					if state.active then applyObj(obj) end
				end)
			end
		else
			state.active = false
			if state.conn then state.conn:Disconnect(); state.conn = nil end
			if not state.captured then return end
			pcall(function() for k, v in pairs(state.lighting) do L[k] = v end end)
			local terrain = workspace:FindFirstChildOfClass("Terrain")
			if terrain then
				pcall(function() for k, v in pairs(state.terrain) do terrain[k] = v end end)
			end
			for obj, prev in pairs(state.parts) do
				if obj.Parent then
					pcall(function() obj.Material = prev[1]; obj.CastShadow = prev[2] end)
				end
			end
			for obj, prev in pairs(state.effects) do
				if obj.Parent then
					pcall(function()
						if typeof(prev) == "number" then obj.Transparency = prev
						elseif typeof(prev) == "boolean" then obj.Enabled = prev end
					end)
				end
			end
		end
	end
end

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

U.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		setMenu(not C.Menu)
	end
end)

local tabNames = { "AIM", "FOV", "ESP", "TP", "KILL", "SPEED", "BALL" }
local tabHeights = { AIM = 504, FOV = 340, ESP = 380, TP = 452, KILL = 590, SPEED = 240, BALL = 270 }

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
	if math.abs(step - math.floor(step)) < 1e-6 then return tostring(math.floor(v + 0.5)) end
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

-- AIM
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
	for i, v in ipairs(aimPartOrder) do if v == C.AimPart then idx = i break end end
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

-- FOV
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
	if rebuild then rebuild() end
end)

tog(F, 228, "FPS Pack (Max FPS)", "FpsPack", function()
	FpsPack.SetEnabled(C.FpsPack)
end)

-- ESP
tog(E, 8, "ESP Açma / Kapama", "Esp", function()
	if not C.Esp then EspEngine.ClearAll() end
end)
tog(E, 52, "FPS 3D/Billboard Yedek", "EspForceFallback")
tog(E, 96, "Skeleton / Highlight ESP", "Skel")
tog(E, 140, "Box ESP", "Box")
tog(E, 184, "Tag / İsim ESP", "Tag")
tog(E, 228, "Tracer Line ESP", "Line")

-- TP
tog(T, 8, "TP Aura", "TpAura")
adj(T, 52, "TP Aura Bekleme (sn)", "TpAuraCd", 0.02, 0.04, 1.0)
adj(T, 96, "TP Aura Yükseklik (Y)", "TpAuraY", 0.5, 0, 12)
tog(T, 140, "Loot Toplama", "LootCollect")

-- KILL
tog(K, 8, "Auto Kill", "AutoKill")
tog(K, 52, "Aura", "Aura")
adj(K, 96, "Aura Mesafesi", "AuraR", 5, 5, 100)
tog(K, 140, "One-Shot", "OneShot")

-- SPEED
tog(S, 8, "Speed Aktif", "Speed")
tog(S, 52, "Velocity Modu", "Vel")
tog(S, 96, "Speed Bypass", "SkipSpd")
adj(S, 140, "WalkSpeed", "Walk", 2, 8, 120)
adj(S, 184, "Cap", "Cap", 4, 16, 200)

-- BALL
tog(B, 8, "Auto Parry", "AutoParry")
adj(B, 52, "Parry Pad", "ParryPad", 1, 1, 30)
adj(B, 96, "Parry Ping (ms)", "ParryPingMs", 10, 0, 300)
adj(B, 140, "Parry Bekleme (sn)", "ParryCd", 0.02, 0.04, 1.0)

Aimbot.Bind()

R.RenderStepped:Connect(function(dt)
	syncFov()
	syncPlayerFov()
	EspEngine.Step()

	if C.Mevlana then
		local ch = lp.Character
		local root = ch and ch:FindFirstChild("HumanoidRootPart")
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if root and hum then
			if savedAutoRotate == nil then savedAutoRotate = hum.AutoRotate end
			hum.AutoRotate = false
			mevlanaYaw = (mevlanaYaw + (tonumber(C.MevlanaSpeed) or 28) * dt * 10) % 360
			root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, math.rad(mevlanaYaw), 0)
		end
	end
end)
