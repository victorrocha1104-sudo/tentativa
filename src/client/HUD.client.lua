local Players = game:GetService("Players")
local player = Players.LocalPlayer
local stats = player:WaitForChild("leaderstats")

local gui = Instance.new("ScreenGui")
gui.Name = "HudEmpresa"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function criarPainel(posicao, tamanho)
	local painel = Instance.new("Frame")
	painel.Position = posicao
	painel.Size = tamanho
	painel.BackgroundColor3 = Color3.fromRGB(247, 246, 243)
	painel.BorderSizePixel = 0
	painel.Parent = gui
	local canto = Instance.new("UICorner")
	canto.CornerRadius = UDim.new(0, 10)
	canto.Parent = painel
	local borda = Instance.new("UIStroke")
	borda.Color = Color3.fromRGB(24, 27, 32)
	borda.Thickness = 1
	borda.Transparency = 0.82
	borda.Parent = painel
	return painel
end

local painelDinheiro = criarPainel(UDim2.new(0, 16, 0, 16), UDim2.new(0, 360, 0, 58))
local dinheiro = Instance.new("TextLabel")
dinheiro.Size = UDim2.new(1, -24, 1, -12)
dinheiro.Position = UDim2.new(0, 12, 0, 6)
dinheiro.BackgroundTransparency = 1
dinheiro.TextColor3 = Color3.fromRGB(24, 27, 32)
dinheiro.Font = Enum.Font.GothamBlack
dinheiro.TextSize = 24
dinheiro.TextXAlignment = Enum.TextXAlignment.Left
dinheiro.Parent = painelDinheiro

local painelObjetivo = criarPainel(UDim2.new(0, 16, 0, 84), UDim2.new(0, 520, 0, 52))
local objetivo = Instance.new("TextLabel")
objetivo.Size = UDim2.new(1, -24, 1, -10)
objetivo.Position = UDim2.new(0, 12, 0, 5)
objetivo.BackgroundTransparency = 1
objetivo.TextColor3 = Color3.fromRGB(24, 27, 32)
objetivo.Font = Enum.Font.GothamBold
objetivo.TextSize = 17
objetivo.TextWrapped = true
objetivo.TextXAlignment = Enum.TextXAlignment.Left
objetivo.Parent = painelObjetivo

local function atualizar()
	local renda = player:GetAttribute("Renda") or 0
	local etapa = player:GetAttribute("Etapa") or 0
	dinheiro.Text = "$" .. stats.Dinheiro.Value .. "   Empresa $" .. stats.ValorEmpresa.Value .. "   +" .. renda .. "/s"
	objetivo.Text = "Etapa " .. etapa .. "/9  •  " .. (player:GetAttribute("Objetivo") or "Clique no laptop da sua garagem: +$10")
end

stats.Dinheiro.Changed:Connect(atualizar)
stats.ValorEmpresa.Changed:Connect(atualizar)
player:GetAttributeChangedSignal("Objetivo"):Connect(atualizar)
player:GetAttributeChangedSignal("Renda"):Connect(atualizar)
player:GetAttributeChangedSignal("Etapa"):Connect(atualizar)
atualizar()
