local SM = getgenv().SM
local Create = SM.Create
local THEME = SM.THEME
local AddBorder = SM.AddBorder
local Notify = SM.Notify
local CreateNewTab = SM.CreateNewTab
local souDono = SM.souDono

local executorTab = CreateNewTab("Executor", "Cole um script e execute")
executorTab.IsPreset = true
executorTab.TopMediaSection.Visible = true

if not souDono then
	local x = executorTab.Button:FindFirstChild("DeleteTabX")
	if x then x:Destroy() end
end

local execForm = Create("Frame", {
	Size = UDim2.new(1, 0, 0, 260),
	BackgroundColor3 = THEME.Surface,
	LayoutOrder = 3,
	Parent = executorTab.TopMediaSection,
})
AddBorder(execForm, THEME.BorderDim, 1)

local execBox = Create("TextBox", {
	Size = UDim2.new(1, -16, 0, 200),
	Position = UDim2.new(0, 8, 0, 8),
	BackgroundColor3 = THEME.Background,
	PlaceholderText = "Cole o script aqui...",
	Text = "",
	TextColor3 = THEME.TextPrimary,
	Font = THEME.FontMain,
	TextSize = 13,
	TextWrapped = true,
	MultiLine = true,
	ClearTextOnFocus = false,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = execForm,
})
AddBorder(execBox, THEME.Border, 1)

local execBtn = Create("TextButton", {
	Size = UDim2.new(0.5, -12, 0, 36),
	Position = UDim2.new(0, 8, 0, 216),
	BackgroundColor3 = THEME.SurfaceActive,
	Text = "▶ Executar",
	TextColor3 = THEME.TextPrimary,
	Font = THEME.FontMain,
	TextSize = 15,
	AutoButtonColor = false,
	Parent = execForm,
})
AddBorder(execBtn, THEME.Border, 1)

local limparBtn = Create("TextButton", {
	Size = UDim2.new(0.5, -12, 0, 36),
	Position = UDim2.new(0.5, 4, 0, 216),
	BackgroundColor3 = THEME.SurfaceActive,
	Text = "Limpar",
	TextColor3 = THEME.TextPrimary,
	Font = THEME.FontMain,
	TextSize = 15,
	AutoButtonColor = false,
	Parent = execForm,
})
AddBorder(limparBtn, THEME.Border, 1)

execBtn.MouseButton1Click:Connect(function()
	local codigo = execBox.Text
	if codigo:match("^%s*$") then
		Notify("Cola um script primeiro.", THEME.AccentError)
		return
	end
	local fn, erro = loadstring(codigo)
	if not fn then
		Notify("Erro no script: " .. tostring(erro), THEME.AccentError)
		return
	end
	task.spawn(function()
		local ok, err = pcall(fn)
		if ok then
			Notify("Script executado!", THEME.AccentSuccess)
		else
			Notify("Erro ao executar: " .. tostring(err), THEME.AccentError)
		end
	end)
end)

limparBtn.MouseButton1Click:Connect(function()
	execBox.Text = ""
end)
