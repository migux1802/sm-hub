local SM = getgenv().SM
local Create = SM.Create
local THEME = SM.THEME
local AddBorder = SM.AddBorder
local Notify = SM.Notify
local CreateNewTab = SM.CreateNewTab

local plrTab = CreateNewTab("Player", "")
plrTab.IsPreset = true
plrTab.GridSection.Visible = false
plrTab.TopMediaSection.Visible = true
local plrX = plrTab.Button:FindFirstChild("DeleteTabX")
if plrX then plrX:Destroy() end

local plrOrder = 0
local function PlrNext()
	plrOrder += 1
	return plrOrder
end

local function PlrSection(text)
	Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1,
		Text = text, TextColor3 = THEME.TextPrimary,
		Font = THEME.FontMain, TextSize = 17,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = PlrNext(), Parent = plrTab.TopMediaSection,
	})
end

local function PlrRow()
	local row = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = THEME.Surface,
		LayoutOrder = PlrNext(), Parent = plrTab.TopMediaSection,
	})
	AddBorder(row, THEME.BorderDim, 1)
	return row
end

local function PlrLabel(row, text, width)
	Create("TextLabel", {
		Size = UDim2.new(0, width or 150, 1, 0),
		Position = UDim2.new(0, 8, 0, 0), BackgroundTransparency = 1,
		Text = text, TextColor3 = THEME.TextPrimary,
		Font = THEME.FontMain, TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left, Parent = row,
	})
end

local function PlrToggle(text, callback)
	local row = PlrRow()
	PlrLabel(row, text, 220)
	local state = false
	local btn = Create("TextButton", {
		Size = UDim2.new(0, 64, 0, 26), Position = UDim2.new(1, -72, 0.5, -13),
		BackgroundColor3 = THEME.Background, Text = "OFF",
		TextColor3 = THEME.AccentError, Font = THEME.FontMain, TextSize = 14,
		AutoButtonColor = false, Parent = row,
	})
	AddBorder(btn, THEME.Border, 1)
	btn.MouseButton1Click:Connect(function()
		state = not state
		btn.Text = state and "ON" or "OFF"
		btn.TextColor3 = state and THEME.AccentSuccess or THEME.AccentError
		callback(state)
	end)
	return function() return state end
end

local function PlrSlider(text, min, max, start, callback)
	local row = PlrRow()
	PlrLabel(row, text, 110)
	local bar = Create("TextButton", {
		Size = UDim2.new(1, -190, 0, 10), Position = UDim2.new(0, 118, 0.5, -5),
		BackgroundColor3 = THEME.Background, Text = "",
		AutoButtonColor = false, Parent = row,
	})
	AddBorder(bar, THEME.BorderDim, 1)
	local fill = Create("Frame", {
		Size = UDim2.new((start - min) / (max - min), 0, 1, 0),
		BackgroundColor3 = THEME.AccentSuccess, BorderSizePixel = 0,
		Parent = bar,
	})
	local valLabel = Create("TextLabel", {
		Size = UDim2.new(0, 56, 1, 0), Position = UDim2.new(1, -60, 0, 0),
		BackgroundTransparency = 1, Text = tostring(start),
		TextColor3 = THEME.TextPrimary, Font = THEME.FontMain, TextSize = 14,
		Parent = row,
	})
	local dragging = false
	local function update(inputX)
		local pct = math.clamp((inputX - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		local value = math.floor(min + pct * (max - min))
		fill.Size = UDim2.new(pct, 0, 1, 0)
		valLabel.Text = tostring(value)
		callback(value)
	end
	bar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			update(input.Position.X)
		end
	end)
	game:GetService("UserInputService").InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			update(input.Position.X)
		end
	end)
	game:GetService("UserInputService").InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

local function PlrButton(text, callback)
	local row = PlrRow()
	PlrLabel(row, text, 220)
	local btn = Create("TextButton", {
		Size = UDim2.new(0, 64, 0, 26), Position = UDim2.new(1, -72, 0.5, -13),
		BackgroundColor3 = THEME.Background, Text = "Ir",
		TextColor3 = THEME.TextPrimary, Font = THEME.FontMain, TextSize = 14,
		AutoButtonColor = false, Parent = row,
	})
	AddBorder(btn, THEME.Border, 1)
	btn.MouseButton1Click:Connect(callback)
end

local LocalPlayer = game.Players.LocalPlayer
local function GetHum()
	local char = LocalPlayer.Character
	return char and char:FindFirstChildOfClass("Humanoid")
end
local function GetRoot()
	local char = LocalPlayer.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

PlrSection("Movimento")
PlrSlider("Velocidade", 16, 200, 16, function(v)
	local hum = GetHum()
	if hum then hum.WalkSpeed = v end
end)
PlrSlider("Pulo", 50, 300, 50, function(v)
	local hum = GetHum()
	if hum then
		hum.UseJumpPower = true
		hum.JumpPower = v
	end
end)
PlrSlider("Gravidade", 0, 196, 196, function(v)
	workspace.Gravity = v
end)
PlrSlider("FOV da Camera", 70, 120, 70, function(v)
	workspace.CurrentCamera.FieldOfView = v
end)
local flySpeed = 60
local flyConn, flyBV, flyBG, flyUpBtn, flyDownBtn
local flyUp, flyDown = false, false

local function StopFly()
	if flyConn then flyConn:Disconnect() flyConn = nil end
	if flyBV then flyBV:Destroy() flyBV = nil end
	if flyBG then flyBG:Destroy() flyBG = nil end
	if flyUpBtn then flyUpBtn:Destroy() flyUpBtn = nil end
	if flyDownBtn then flyDownBtn:Destroy() flyDownBtn = nil end
	flyUp, flyDown = false, false
	local hum = GetHum()
	if hum then hum.PlatformStand = false end
end

local function StartFly()
	StopFly()
	local root = GetRoot()
	local hum = GetHum()
	if not root or not hum then return end
	hum.PlatformStand = true
	flyBV = Instance.new("BodyVelocity", root)
	flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
	flyBV.Velocity = Vector3.zero
	flyBG = Instance.new("BodyGyro", root)
	flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
	flyBG.P = 1e4
	flyBG.CFrame = root.CFrame
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local function makeBtn(text, yOffset, setState)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(0, 56, 0, 56)
		btn.Position = UDim2.new(1, -76, 0.5, yOffset)
		btn.BackgroundColor3 = THEME.Surface
		btn.BackgroundTransparency = 0.3
		btn.Text = text
		btn.TextColor3 = THEME.TextPrimary
		btn.Font = THEME.FontMain
		btn.TextSize = 24
		btn.Parent = playerGui:FindFirstChildOfClass("ScreenGui") or playerGui
		btn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseButton1 then
				setState(true)
			end
		end)
		btn.InputEnded:Connect(function() setState(false) end)
		return btn
	end
	flyUpBtn = makeBtn("^", -70, function(v) flyUp = v end)
	flyDownBtn = makeBtn("v", 10, function(v) flyDown = v end)
	flyConn = game:GetService("RunService").RenderStepped:Connect(function()
		local cam = workspace.CurrentCamera
		local move = hum.MoveDirection
		local vel = cam.CFrame:VectorToWorldSpace(Vector3.new(move.X, 0, move.Z)) * flySpeed
		if flyUp
        PlrSection("Teleporte e Utilidades")

local savedPos = nil
PlrButton("Salvar Posicao", function()
	local root = GetRoot()
	if root then
		savedPos = root.CFrame
		Notify("Posicao salva", THEME.AccentSuccess)
	end
end)
PlrButton("Voltar pra Posicao", function()
	local root = GetRoot()
	if root and savedPos then
		root.CFrame = savedPos
	else
		Notify("Nenhuma posicao salva", THEME.AccentError)
	end
end)

local clickTP = false
PlrToggle("Click Teleport", function(on) clickTP = on end)
local mouse = LocalPlayer:GetMouse()
mouse.Button1Down:Connect(function()
	if clickTP and mouse.Hit then
		local root = GetRoot()
		if root then
			root.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0))
		end
	end
end)

local antiAFKConn = nil
PlrToggle("Anti-AFK", function(on)
	if antiAFKConn then antiAFKConn:Disconnect() antiAFKConn = nil end
	if on then
		local vu = game:GetService("VirtualUser")
		antiAFKConn = LocalPlayer.Idled:Connect(function()
			vu:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
			task.wait(1)
			vu:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
		end)
	end
end)

PlrButton("Resetar Personagem", function()
	local hum = GetHum()
	if hum then hum.Health = 0 end
end)

PlrButton("Reentrar no Servidor", function()
	game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
end)

PlrButton("Copiar ID do Servidor", function()
	if setclipboard then
		setclipboard(game.JobId)
		Notify("ID copiado", THEME.AccentSuccess)
	else
		Notify("Seu executor nao copia", THEME.AccentError)
	end
end)

PlrSection("Extras")

PlrSlider("Zoom Maximo", 10, 500, 128, function(v)
	LocalPlayer.CameraMaxZoomDistance = v
end)

PlrSlider("Transparencia do Corpo", 0, 10, 0, function(v)
	local char = LocalPlayer.Character
	if char then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
				part.Transparency = v / 10
			end
		end
	end
end)

PlrButton("Pular Agora", function()
	local hum = GetHum()
	if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

PlrButton("Parar de Cair", function()
	local root = GetRoot()
	if root then
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end
end)

PlrSection("Tamanho")

local function SetScale(name, v)
	local hum = GetHum()
	if hum then
		local scale = hum:FindFirstChild(name)
		if scale then scale.Value = v / 10 end
	end
end
PlrSlider("Altura do Corpo", 1, 30, 10, function(v)
	SetScale("BodyHeightScale", v)
end)
PlrSlider("Largura do Corpo", 1, 30, 10, function(v)
	SetScale("BodyWidthScale", v)
	SetScale("BodyDepthScale", v)
end)
PlrSlider("Tamanho da Cabeca (scale)", 1, 30, 10, function(v)
	SetScale("HeadScale", v)
end)
PlrButton("Voltar Tamanho Normal", function()
	SetScale("BodyHeightScale", 10)
	SetScale("BodyWidthScale", 10)
	SetScale("BodyDepthScale", 10)
	SetScale("HeadScale", 10)
end)

PlrSection("Pulo e Queda")

local doubleJump = false
local jumps = 0
PlrToggle("Pulo Duplo", function(on) doubleJump = on end)
game:GetService("UserInputService").JumpRequest:Connect(function()
	if not doubleJump then return end
	local hum = GetHum()
	if not hum then return end
	if hum.FloorMaterial ~= Enum.Material.Air then
		jumps = 0
	elseif jumps < 1 then
		jumps += 1
		local root = GetRoot()
		if root then
			root.AssemblyLinearVelocity = Vector3.new(
				root.AssemblyLinearVelocity.X, hum.JumpPower, root.AssemblyLinearVelocity.Z)
		end
	end
end)

local parachuteConn = nil
PlrToggle("Paraquedas", function(on)
	if parachuteConn then parachuteConn:Disconnect() parachuteConn = nil end
	if on then
		parachuteConn = game:GetService("RunService").RenderStepped:Connect(function()
			local root = GetRoot()
			local hum = GetHum()
			if root and hum and hum.FloorMaterial == Enum.Material.Air
				and root.AssemblyLinearVelocity.Y < -15 then
				root.AssemblyLinearVelocity = Vector3.new(
					root.AssemblyLinearVelocity.X, -15, root.AssemblyLinearVelocity.Z)
			end
		end)
	end
end)

local jetpack = false
local jetConn = nil
PlrToggle("Jetpack", function(on)
	jetpack = on
	if jetConn then jetConn:Disconnect() jetConn = nil end
	if on then
		jetConn = game:GetService("RunService").RenderStepped:Connect(function()
			if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.Space) then
				local root = GetRoot()
				if root then
					root.AssemblyLinearVelocity = Vector3.new(
						root.AssemblyLinearVelocity.X, 50, root.AssemblyLinearVelocity.Z)
				end
			end
		end)
	end
end)

local grapple = false
PlrToggle("Gancho (clica e voa ate la)", function(on) grapple = on end)
mouse.Button1Down:Connect(function()
	if grapple and mouse.Hit then
		local root = GetRoot()
		if root then
			local target = mouse.Hit.Position
			local dir = (target - root.Position)
			root.AssemblyLinearVelocity = dir.Unit * math.clamp(dir.Magnitude * 2, 50, 200)
		end
	end
end)
        PlrSection("Travar Valores")

local lockSpeedConn = nil
PlrToggle("Travar Velocidade Atual", function(on)
	if lockSpeedConn then lockSpeedConn:Disconnect() lockSpeedConn = nil end
	if on then
		local hum = GetHum()
		local locked = hum and hum.WalkSpeed or 16
		lockSpeedConn = game:GetService("RunService").RenderStepped:Connect(function()
			local h = GetHum()
			if h and h.WalkSpeed ~= locked then h.WalkSpeed = locked end
		end)
	end
end)

local lockJumpConn = nil
PlrToggle("Travar Pulo Atual", function(on)
	if lockJumpConn then lockJumpConn:Disconnect() lockJumpConn = nil end
	if on then
		local hum = GetHum()
		local locked = hum and hum.JumpPower or 50
		lockJumpConn = game:GetService("RunService").RenderStepped:Connect(function()
			local h = GetHum()
			if h and h.JumpPower ~= locked then h.JumpPower = locked end
		end)
	end
end)

local antiSitConn = nil
PlrToggle("Anti-Congelar / Anti-Sentar", function(on)
	if antiSitConn then antiSitConn:Disconnect() antiSitConn = nil end
	if on then
		antiSitConn = game:GetService("RunService").RenderStepped:Connect(function()
			local hum = GetHum()
			local root = GetRoot()
			if hum and hum.Sit then hum.Sit = false end
			if root and root.Anchored then root.Anchored = false end
		end)
	end
end)

PlrSection("Checkpoints")

local checkpoints = {}
for i = 1, 3 do
	PlrButton("Salvar Checkpoint " .. i, function()
		local root = GetRoot()
		if root then
			checkpoints[i] = root.CFrame
			Notify("Checkpoint " .. i .. " salvo", THEME.AccentSuccess)
		end
	end)
	PlrButton("Ir pro Checkpoint " .. i, function()
		local root = GetRoot()
		if root and checkpoints[i] then
			root.CFrame = checkpoints[i]
		else
			Notify("Checkpoint " .. i .. " vazio", THEME.AccentError)
		end
	end)
end

PlrButton("TP pro Spawn", function()
	local root = GetRoot()
	local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
	if root and spawn then
		root.CFrame = spawn.CFrame + Vector3.new(0, 3, 0)
	else
		Notify("Sem spawn nesse mapa", THEME.AccentError)
	end
end)

PlrButton("TP pra Parte Mais Alta", function()
	local root = GetRoot()
	if not root then return end
	local highest, bestY = nil, -math.huge
	for _, part in ipairs(workspace:GetDescendants()) do
		if part:IsA("BasePart") and part.Position.Y > bestY then
			bestY = part.Position.Y
			highest = part
		end
	end
	if highest then
		root.CFrame = CFrame.new(highest.Position + Vector3.new(0, 5, 0))
	end
end)

PlrButton("TP em Jogador Aleatorio", function()
	local root = GetRoot()
	local others = {}
	for _, plr in ipairs(game.Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character
			and plr.Character:FindFirstChild("HumanoidRootPart") then
			table.insert(others, plr)
		end
	end
	if root and #others > 0 then
		local target = others[math.random(1, #others)]
		root.CFrame = target.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
		Notify("TP em " .. target.Name, THEME.AccentSuccess)
	else
		Notify("Ninguem no servidor", THEME.AccentError)
	end
end)

PlrSection("Ferramentas")

local function GiveTool(name, className)
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
	if not backpack then return end
	local tool = Instance.new(className)
	tool.Name = name
	tool.Parent = backpack
	Notify(name .. " na mochila", THEME.AccentSuccess)
end
PlrButton("Pegar Ferramenta de Apagar", function()
	GiveTool("Apagar", "HopperBin")
end)
PlrButton("Pegar Ferramenta de Clonar", function()
	GiveTool("Clonar", "HopperBin")
end)

PlrSection("Veiculo")

local vehFlyConn, vehBV, vehBG = nil, nil, nil
local function GetVehicleSeat()
	local hum = GetHum()
	if hum and hum.SeatPart and hum.SeatPart:IsA("VehicleSeat") then
		return hum.SeatPart
	end
	return nil
end
local function StopVehFly()
	if vehFlyConn then vehFlyConn:Disconnect() vehFlyConn = nil end
	if vehBV then vehBV:Destroy() vehBV = nil end
	if vehBG then vehBG:Destroy() vehBG = nil end
end
PlrToggle("Fly do Veiculo", function(on)
	StopVehFly()
	if not on then return end
	local seat = GetVehicleSeat()
	if not seat then
		Notify("Senta num veiculo primeiro", THEME.AccentError)
		return
	end
	local base = seat.AssemblyRootPart or seat
	vehBV = Instance.new("BodyVelocity", base)
	vehBV.MaxForce = Vector3.new(1e6, 1e6, 1e6)
	vehBV.Velocity = Vector3.zero
	vehBG = Instance.new("BodyGyro", base)
	vehBG.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
	vehBG.P = 1e4
	vehBG.CFrame = base.CFrame
	vehFlyConn = game:GetService("RunService").RenderStepped:Connect(function()
		local cam = workspace.CurrentCamera
		local hum = GetHum()
		local move = hum and hum.MoveDirection or Vector3.zero
		vehBV.Velocity = cam.CFrame:VectorToWorldSpace(Vector3.new(move.X, 0, move.Z)) * 80
		vehBG.CFrame = CFrame.new(base.Position, base.Position + cam.CFrame.LookVector)
	end)
end)

PlrButton("Desvirar Veiculo", function()
	local seat = GetVehicleSeat()
	if not seat then
		Notify("Senta num veiculo primeiro", THEME.AccentError)
		return
	end
	local base = seat.AssemblyRootPart or seat
	local pos = base.Position
	base.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
	base.AssemblyLinearVelocity = Vector3.zero
	base.AssemblyAngularVelocity = Vector3.zero
end)
