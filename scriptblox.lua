local SM = getgenv().SM
local Create = SM.Create
local THEME = SM.THEME
local AddBorder = SM.AddBorder
local Notify = SM.Notify
local CreateNewTab = SM.CreateNewTab
local Tabs = SM.Tabs
local SelectTab = SM.SelectTab
local HttpService = game:GetService("HttpService")

local sbTab = CreateNewTab("ScriptBlox", "")
sbTab.IsPreset = true
sbTab.GridSection.Visible = false
sbTab.TopMediaSection.Visible = true
local sbX = sbTab.Button:FindFirstChild("DeleteTabX")
if sbX then sbX:Destroy() end

local sbOrder = 10
local function SBNext()
	sbOrder += 1
	return sbOrder
end

local sbRow = Create("Frame", {
	Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1,
	LayoutOrder = 1, Parent = sbTab.TopMediaSection,
})
local sbBox = Create("TextBox", {
	Size = UDim2.new(1, -92, 1, 0), BackgroundColor3 = THEME.InputBg,
	PlaceholderText = "Pesquisar script... (ex: arsenal, fly, blox fruits)",
	Text = "", TextColor3 = THEME.TextPrimary, Font = THEME.FontMain,
	TextSize = 14, ClearTextOnFocus = false,
	TextXAlignment = Enum.TextXAlignment.Left, Parent = sbRow,
})
AddBorder(sbBox, THEME.Border, 1)
local sbBtn = Create("TextButton", {
	Size = UDim2.new(0, 84, 1, 0), Position = UDim2.new(1, -84, 0, 0),
	BackgroundColor3 = THEME.Surface, Text = "Buscar",
	TextColor3 = THEME.TextPrimary, Font = THEME.FontMain, TextSize = 15,
	AutoButtonColor = false, Parent = sbRow,
})
AddBorder(sbBtn, THEME.Border, 1)

local sbStatus = Create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1,
	Text = "", TextColor3 = THEME.TextSecondary, Font = THEME.FontMain,
	TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
	LayoutOrder = 2, Parent = sbTab.TopMediaSection,
})

local sbQuery = ""
local sbPage = 1
local sbLoading = false
local sbMore = nil

local function SBCard(item)
	local card = Create("Frame", {
		Name = "SBCard",
		Size = UDim2.new(1, 0, 0, 64), BackgroundColor3 = THEME.Surface,
		LayoutOrder = SBNext(), Parent = sbTab.TopMediaSection,
	})
	AddBorder(card, THEME.Border, 1)
	Create("TextLabel", {
		Size = UDim2.new(1, -16, 0, 22), Position = UDim2.new(0, 8, 0, 4),
		BackgroundTransparency = 1, Text = tostring(item.title or "Sem titulo"),
		TextColor3 = THEME.TextPrimary, Font = THEME.FontMain, TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = card,
	})
	local gameName = item.game and item.game.name or "Universal"
	Create("TextLabel", {
		Size = UDim2.new(1, -16, 0, 18), Position = UDim2.new(0, 8, 0, 26),
		BackgroundTransparency = 1, Text = tostring(gameName),
		TextColor3 = THEME.TextSecondary, Font = THEME.FontMain, TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = card,
	})
	local execBtn = Create("TextButton", {
		Size = UDim2.new(0, 90, 0, 24), Position = UDim2.new(1, -188, 1, -28),
		BackgroundColor3 = THEME.Background, Text = "Executar",
		TextColor3 = THEME.TextPrimary, Font = THEME.FontMain, TextSize = 13,
		AutoButtonColor = false, Parent = card,
	})
	AddBorder(execBtn, THEME.Border, 1)
	local copyBtn = Create("TextButton", {
		Size = UDim2.new(0, 90, 0, 24), Position = UDim2.new(1, -94, 1, -28),
		BackgroundColor3 = THEME.Background, Text = "Copiar",
		TextColor3 = THEME.TextPrimary, Font = THEME.FontMain, TextSize = 13,
		AutoButtonColor = false, Parent = card,
	})
	AddBorder(copyBtn, THEME.Border, 1)
	execBtn.MouseButton1Click:Connect(function()
		local ok, err = pcall(function()
			loadstring(item.script)()
		end)
		if ok then Notify("Script executado") else Notify("Erro: " .. tostring(err)) end
	end)
	copyBtn.MouseButton1Click:Connect(function()
		if setclipboard then
			setclipboard(item.script)
			Notify("Copiado")
		else
			Notify("Seu executor nao copia")
		end
	end)
end

local function SB_Load(reset)
	if sbLoading then return end
	sbLoading = true
	if reset then
		sbPage = 1
		for _, c in ipairs(sbTab.TopMediaSection:GetChildren()) do
			if c.Name == "SBCard" or c.Name == "SBMore" then c:Destroy() end
		end
	end
	sbStatus.Text = "Carregando..."
	task.spawn(function()
		local url = "https://scriptblox.com/api/script/search?q=" .. HttpService:UrlEncode(sbQuery) .. "&page=" .. sbPage
		local ok, res = pcall(function() return game:HttpGet(url) end)
		if not ok then
			sbStatus.Text = "Erro ao carregar"
			sbLoading = false
			return
		end
		local ok2, data = pcall(function() return HttpService:JSONDecode(res) end)
		if not ok2 or not data.result or not data.result.scripts then
			sbStatus.Text = "Nada encontrado"
			sbLoading = false
			return
		end
		for _, item in ipairs(data.result.scripts) do
			SBCard(item)
		end
		sbStatus.Text = ""
		if sbMore then sbMore:Destroy() end
		sbMore = Create("TextButton", {
			Name = "SBMore",
			Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = THEME.Surface,
			Text = "Carregar mais", TextColor3 = THEME.TextPrimary,
			Font = THEME.FontMain, TextSize = 15, AutoButtonColor = false,
			LayoutOrder = SBNext(), Parent = sbTab.TopMediaSection,
		})
		AddBorder(sbMore, THEME.Border, 1)
		sbMore.MouseButton1Click:Connect(function()
			sbPage += 1
			SB_Load(false)
		end)
		sbLoading = false
	end)
end

local function SB_Search()
	sbQuery = sbBox.Text
	SB_Load(true)
end

sbBtn.MouseButton1Click:Connect(SB_Search)
sbBox.FocusLost:Connect(function(enter)
	if enter then SB_Search() end
end)

SB_Load(true)
SelectTab(Tabs[1])
