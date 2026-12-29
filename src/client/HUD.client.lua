local Players = game:GetService("Players")
local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Parent = player:WaitForChild("PlayerGui")
local label = Instance.new("TextLabel")
label.Size = UDim2.new(0, 260, 0, 44)
label.Position = UDim2.new(0, 16, 0, 16)
label.BackgroundColor3 = Color3.fromRGB(247, 246, 243)
label.BackgroundTransparency = 0
label.TextColor3 = Color3.fromRGB(17, 17, 17)
label.Font = Enum.Font.GothamBold
label.TextScaled = true
label.Parent = gui
local stats = player:WaitForChild("leaderstats")
local function atualizar()
	label.Text = "$" .. stats.Dinheiro.Value .. "  |  Empresa $" .. stats.ValorEmpresa.Value
end
stats.Dinheiro.Changed:Connect(atualizar)
stats.ValorEmpresa.Changed:Connect(atualizar)
atualizar()
