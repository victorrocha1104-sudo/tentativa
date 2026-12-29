local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local okStore, store = pcall(function() return DataStoreService:GetDataStore("TycoonEmpresaV1") end)
if not okStore then store = nil end

Players.PlayerAdded:Connect(function(player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	stats.Parent = player
	for _, name in {"Dinheiro", "ValorEmpresa", "Rebirths"} do
		local v = Instance.new("IntValue")
		v.Name = name
		v.Parent = stats
	end
	local ok, data = false, nil
	if store then ok, data = pcall(function() return store:GetAsync("p_" .. player.UserId) end) end
	if ok and data then
		stats.Dinheiro.Value = data.Dinheiro or 0
		stats.ValorEmpresa.Value = data.ValorEmpresa or 0
		stats.Rebirths.Value = data.Rebirths or 0
	end
end)

Players.PlayerRemoving:Connect(function(player)
	local stats = player:FindFirstChild("leaderstats")
	if stats and store then
		pcall(function()
			store:SetAsync("p_" .. player.UserId, {
				Dinheiro = stats.Dinheiro.Value,
				ValorEmpresa = stats.ValorEmpresa.Value,
				Rebirths = stats.Rebirths.Value,
			})
		end)
	end
end)

-- Parte 2: trabalhar no PC e botao de compra
local Workspace = game:GetService("Workspace")
local function setupPlot()
	local pc = Instance.new("Part")
	pc.Name = "PC_Trabalho"
	pc.Size = Vector3.new(4, 1, 2)
	pc.Position = Vector3.new(0, 1, 0)
	pc.Anchored = true
	pc.Parent = Workspace
	local click = Instance.new("ClickDetector")
	click.Parent = pc
	click.MouseClick:Connect(function(player)
		local stats = player:FindFirstChild("leaderstats")
		if stats then stats.Dinheiro.Value += 10 end
	end)
end
setupPlot()

-- Parte 3: botao de compra (mesa por 100)
local function botaoCompra(nome, preco, pos, cor, aoComprar)
	local b = Instance.new("Part")
	b.Name = "Comprar_" .. nome
	b.Size = Vector3.new(4, 0.5, 4)
	b.Position = pos
	b.Anchored = true
	b.Color = cor
	b.Parent = Workspace
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Top
	gui.Parent = b
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = nome .. " - $" .. preco
	label.TextScaled = true
	label.Parent = gui
	local comprado = false
	b.Touched:Connect(function(hit)
		if comprado then return end
		local player = Players:GetPlayerFromCharacter(hit.Parent)
		if not player then return end
		local stats = player:FindFirstChild("leaderstats")
		if stats and stats.Dinheiro.Value >= preco then
			comprado = true
			stats.Dinheiro.Value -= preco
			stats.ValorEmpresa.Value += preco
			b:Destroy()
			aoComprar(player)
		end
	end)
end

botaoCompra("Mesa", 100, Vector3.new(8, 0.5, 0), Color3.fromRGB(80, 200, 120), function()
	local mesa = Instance.new("Part")
	mesa.Name = "Mesa"
	mesa.Size = Vector3.new(6, 1, 3)
	mesa.Position = Vector3.new(8, 1, 0)
	mesa.Anchored = true
	mesa.Color = Color3.fromRGB(160, 110, 70)
	mesa.Parent = Workspace
end)

-- Parte 4: funcionario NPC (+5/s)
botaoCompra("Funcionario", 250, Vector3.new(16, 0.5, 0), Color3.fromRGB(80, 140, 255), function(player)
	local npc = Instance.new("Part")
	npc.Name = "Funcionario"
	npc.Size = Vector3.new(2, 4, 2)
	npc.Position = Vector3.new(16, 2, 0)
	npc.Anchored = true
	npc.Color = Color3.fromRGB(240, 200, 160)
	npc.Parent = Workspace
	task.spawn(function()
		while npc.Parent do
			task.wait(1)
			local stats = player:FindFirstChild("leaderstats")
			if stats then stats.Dinheiro.Value += 5 end
		end
	end)
end)

-- Parte 5: escritorio (paredes + placa)
botaoCompra("Escritorio", 600, Vector3.new(24, 0.5, 0), Color3.fromRGB(255, 180, 80), function()
	for _, spec in {
		{Vector3.new(24, 4, -8), Vector3.new(20, 8, 1)},
		{Vector3.new(14, 4, 0), Vector3.new(1, 8, 16)},
		{Vector3.new(34, 4, 0), Vector3.new(1, 8, 16)},
	} do
		local parede = Instance.new("Part")
		parede.Size = spec[2]
		parede.Position = spec[1]
		parede.Anchored = true
		parede.Color = Color3.fromRGB(235, 235, 235)
		parede.Parent = Workspace
	end
end)

-- Parte 6: HUD dinheiro + rebirth + rank
botaoCompra("Rebirth", 5000, Vector3.new(32, 0.5, 8), Color3.fromRGB(180, 80, 255), function(player)
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		stats.Rebirths.Value += 1
		stats.Dinheiro.Value = 0
	end
end)

-- Visual: chao, grade e iluminacao
local Lighting = game:GetService("Lighting")
Lighting.ClockTime = 14
Lighting.Brightness = 2
local chao = Instance.new("Part")
chao.Name = "ChaoEmpresa"
chao.Size = Vector3.new(60, 1, 40)
chao.Position = Vector3.new(16, 0.1, 0)
chao.Anchored = true
chao.Color = Color3.fromRGB(52, 58, 64)
chao.Material = Enum.Material.SmoothPlastic
chao.Parent = Workspace

-- Pacote visual: predio, mesas, arvores, rua
local function parte(nome, tamanho, pos, cor, material)
	local p = Instance.new("Part")
	p.Name = nome
	p.Size = tamanho
	p.Position = pos
	p.Anchored = true
	p.Color = cor
	p.Material = material or Enum.Material.SmoothPlastic
	p.Parent = Workspace
	return p
end
parte("Rua", Vector3.new(70, 0.2, 8), Vector3.new(16, 0.2, 24), Color3.fromRGB(40, 42, 46))
for i = -3, 3 do parte("Faixa", Vector3.new(4, 0.25, 0.6), Vector3.new(16 + i * 9, 0.25, 24), Color3.fromRGB(247, 246, 243)) end
for _, x in {-8, 40} do
	parte("Tronco", Vector3.new(1, 4, 1), Vector3.new(x, 2, 14), Color3.fromRGB(120, 85, 60), Enum.Material.Wood)
	local copa = parte("Copa", Vector3.new(5, 5, 5), Vector3.new(x, 6, 14), Color3.fromRGB(90, 140, 90))
	copa.Shape = Enum.PartType.Ball
end
for i = 0, 3 do
	parte("MesaTrabalho", Vector3.new(5, 0.4, 2.5), Vector3.new(4 + i * 8, 1.6, -6), Color3.fromRGB(247, 246, 243))
	parte("Monitor", Vector3.new(2.4, 1.6, 0.2), Vector3.new(4 + i * 8, 2.8, -6.8), Color3.fromRGB(17, 17, 17))
end
parte("PlacaEmpresa", Vector3.new(16, 3, 0.5), Vector3.new(16, 10, -14), Color3.fromRGB(17, 17, 17))

-- Esteira de pacotes: dropper -> coletor -> dinheiro
local esteira = parte("Esteira", Vector3.new(24, 0.6, 3), Vector3.new(16, 1, 10), Color3.fromRGB(35, 38, 42))
parte("Coletor", Vector3.new(4, 3, 4), Vector3.new(29, 2, 10), Color3.fromRGB(52, 168, 92))
task.spawn(function()
	while true do
		task.wait(2)
		local pacote = parte("Pacote", Vector3.new(1.6, 1.6, 1.6), Vector3.new(5, 2.2, 10), Color3.fromRGB(196, 154, 108), Enum.Material.Wood)
		pacote.Anchored = false
		local vel = Instance.new("LinearVelocity")
		vel.VectorVelocity = Vector3.new(6, 0, 0)
		vel.MaxForce = 10000
		vel.RelativeTo = Enum.ActuatorRelativeTo.World
		vel.Parent = pacote
		task.delay(5, function()
			if pacote.Parent then pacote:Destroy() end
			for _, player in Players:GetPlayers() do
				local stats = player:FindFirstChild("leaderstats")
				if stats then stats.Dinheiro.Value += 15 end
			end
		end)
	end
end)

-- Pacote maior: predio, andares, clientes, eventos
for andar = 0, 2 do
	local y = 4 + andar * 8
	parte("ParedeFundo", Vector3.new(44, 8, 1), Vector3.new(16, y, -14), Color3.fromRGB(247, 246, 243))
	parte("Vidro", Vector3.new(44, 6, 0.4), Vector3.new(16, y, 2), Color3.fromRGB(170, 205, 225), Enum.Material.Glass)
	parte("Laje", Vector3.new(46, 0.6, 18), Vector3.new(16, y + 4, -6), Color3.fromRGB(52, 58, 64))
end
for i = 0, 5 do
	parte("Cliente", Vector3.new(1.6, 3.6, 1.6), Vector3.new(-4 + i * 7, 2, 18), Color3.fromRGB(90 + i * 20, 120, 180))
end
parte("Carro", Vector3.new(7, 2, 3.4), Vector3.new(0, 1.4, 26), Color3.fromRGB(180, 60, 60))
parte("Carro2", Vector3.new(7, 2, 3.4), Vector3.new(30, 1.4, 22), Color3.fromRGB(60, 90, 180))
botaoCompra("Andar2", 2000, Vector3.new(8, 0.5, 14), Color3.fromRGB(255, 140, 60), function(player)
	local stats = player:FindFirstChild("leaderstats")
	if stats then stats.ValorEmpresa.Value += 2000 end
end)
botaoCompra("Marketing", 1200, Vector3.new(20, 0.5, 14), Color3.fromRGB(255, 200, 60), function(player)
	task.spawn(function()
		for _ = 1, 30 do
			task.wait(1)
			local stats = player:FindFirstChild("leaderstats")
			if stats then stats.Dinheiro.Value += 25 end
		end
	end)
end)

-- Sistemas: missoes, rank temporada, eventos aleatorios
local missoes = {
	{nome = "Primeira venda", meta = 500, premio = 200},
	{nome = "Empresa crescendo", meta = 2000, premio = 800},
	{nome = "Corporacao", meta = 10000, premio = 4000},
}
task.spawn(function()
	while true do
		task.wait(60)
		for _, player in Players:GetPlayers() do
			local stats = player:FindFirstChild("leaderstats")
			if stats then
				for _, m in missoes do
					if stats.ValorEmpresa.Value >= m.meta and not player:GetAttribute("Missao_" .. m.nome) then
						player:SetAttribute("Missao_" .. m.nome, true)
						stats.Dinheiro.Value += m.premio
					end
				end
			end
		end
	end
end)

-- Loja cosmética (sem pay to win) + temporada
botaoCompra("TemaEscuro", 300, Vector3.new(-4, 0.5, 14), Color3.fromRGB(30, 30, 30), function()
	chao.Color = Color3.fromRGB(28, 30, 34)
end)
botaoCompra("PlantaDecoracao", 150, Vector3.new(-4, 0.5, 6), Color3.fromRGB(90, 160, 90), function()
	parte("Planta", Vector3.new(2, 3, 2), Vector3.new(-4, 2, 6), Color3.fromRGB(70, 140, 70))
end)


-- Departamentos e upgrades
botaoCompra("Vendas", 800, Vector3.new(28, 0.5, 14), Color3.fromRGB(80, 200, 160), function(player)
	task.spawn(function()
		while true do
			task.wait(3)
			local stats = player:FindFirstChild("leaderstats")
			if stats then stats.Dinheiro.Value += 20 end
		end
	end)
end)
botaoCompra("TI", 1500, Vector3.new(36, 0.5, 14), Color3.fromRGB(100, 140, 255), function(player)
	task.spawn(function()
		while true do
			task.wait(3)
			local stats = player:FindFirstChild("leaderstats")
			if stats then stats.Dinheiro.Value += 45 end
		end
	end)
end)

-- Progressao visual por valor da empresa
task.spawn(function()
	while true do
		task.wait(5)
		for _, player in Players:GetPlayers() do
			local stats = player:FindFirstChild("leaderstats")
			if stats and stats.ValorEmpresa.Value >= 3000 and not Workspace:FindFirstChild("LogoTopo") then
				parte("LogoTopo", Vector3.new(10, 4, 0.6), Vector3.new(16, 28, -6), Color3.fromRGB(17, 17, 17))
			end
		end
	end
end)

-- Organizacao: zonas nomeadas no chao
for _, zona in {
	{"RECEPCAO", Vector3.new(-2, 0.35, 16)},
	{"PRODUCAO", Vector3.new(16, 0.35, 10)},
	{"ESCRITORIO", Vector3.new(16, 0.35, -6)},
} do
	local placa = parte("Zona_" .. zona[1], Vector3.new(10, 0.2, 2), zona[2], Color3.fromRGB(247, 246, 243))
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Top
	gui.Parent = placa
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = zona[1]
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(17, 17, 17)
	label.Parent = gui
end

-- Modelagem: fachada, porta, janelas, interior
parte("Porta", Vector3.new(6, 7, 0.5), Vector3.new(16, 3.5, 2.3), Color3.fromRGB(30, 34, 38), Enum.Material.Glass)
for i = -2, 2 do
	parte("Janela", Vector3.new(5, 4, 0.3), Vector3.new(16 + i * 8, 12, 2.3), Color3.fromRGB(190, 220, 240), Enum.Material.Glass)
	parte("Janela2", Vector3.new(5, 4, 0.3), Vector3.new(16 + i * 8, 20, 2.3), Color3.fromRGB(190, 220, 240), Enum.Material.Glass)
end
for i = 0, 3 do
	parte("Cadeira", Vector3.new(2, 2.4, 2), Vector3.new(4 + i * 8, 1.2, -3), Color3.fromRGB(40, 44, 50))
	parte("Teclado", Vector3.new(2, 0.2, 0.8), Vector3.new(4 + i * 8, 1.9, -5), Color3.fromRGB(220, 220, 220))
end
parte("Balcao", Vector3.new(14, 3, 3), Vector3.new(0, 1.5, 14), Color3.fromRGB(247, 246, 243))
parte("Sofa", Vector3.new(8, 2.4, 3), Vector3.new(-6, 1.2, 8), Color3.fromRGB(90, 110, 140))
-- Funcionamento: clientes andando e comprando
task.spawn(function()
	while true do
		task.wait(4)
		local cliente = parte("ClienteAndando", Vector3.new(1.6, 3.6, 1.6), Vector3.new(-12, 2, 18), Color3.fromRGB(230, 180, 120))
		cliente.Anchored = false
		local vel = Instance.new("LinearVelocity")
		vel.VectorVelocity = Vector3.new(4, 0, -2)
		vel.MaxForce = 10000
		vel.RelativeTo = Enum.ActuatorRelativeTo.World
		vel.Parent = cliente
		task.delay(6, function()
			if cliente.Parent then cliente:Destroy() end
			for _, player in Players:GetPlayers() do
				local stats = player:FindFirstChild("leaderstats")
				if stats then stats.Dinheiro.Value += 30 end
			end
		end)
	end
end)

-- Identidade: nome da empresa, cores, detalhes
local nomeEmpresa = "NOVA CORP"
local placa = parte("NomeEmpresa", Vector3.new(20, 3, 0.5), Vector3.new(16, 25, 2.5), Color3.fromRGB(17, 17, 17))
local guiNome = Instance.new("SurfaceGui")
guiNome.Face = Enum.NormalId.Front
guiNome.Parent = placa
local textoNome = Instance.new("TextLabel")
textoNome.Size = UDim2.fromScale(1, 1)
textoNome.BackgroundTransparency = 1
textoNome.Text = nomeEmpresa
textoNome.Font = Enum.Font.GothamBlack
textoNome.TextScaled = true
textoNome.TextColor3 = Color3.fromRGB(247, 246, 243)
textoNome.Parent = guiNome
for i = -3, 3 do
	parte("Luminaria", Vector3.new(0.6, 3.5, 0.6), Vector3.new(16 + i * 9, 1.75, 20), Color3.fromRGB(40, 44, 50))
	local luz = parte("Luz", Vector3.new(1.2, 0.6, 1.2), Vector3.new(16 + i * 9, 3.8, 20), Color3.fromRGB(255, 230, 170), Enum.Material.Neon)
end
parte("Fonte", Vector3.new(8, 1, 8), Vector3.new(-8, 0.5, 18), Color3.fromRGB(170, 205, 225), Enum.Material.Glass)

-- Expansao: gramado, plots visitantes
parte("Gramado", Vector3.new(220, 0.4, 160), Vector3.new(16, -0.1, 10), Color3.fromRGB(92, 168, 92), Enum.Material.Grass)
for i, pos in {Vector3.new(-45, 0.25, 45), Vector3.new(77, 0.25, 45), Vector3.new(-45, 0.25, -15), Vector3.new(77, 0.25, -15)} do
	parte("Plot" .. i, Vector3.new(44, 0.5, 44), pos, Color3.fromRGB(235, 232, 225))
	parte("PlacaPlot" .. i, Vector3.new(12, 2.5, 0.5), pos + Vector3.new(0, 1.75, 22), Color3.fromRGB(17, 17, 17))
end
parte("Praca", Vector3.new(50, 0.5, 30), Vector3.new(16, 0.25, 45), Color3.fromRGB(225, 220, 210))

local spawn = Instance.new("SpawnLocation")
spawn.Name = "SpawnPraca"
spawn.Size = Vector3.new(12, 1, 12)
spawn.Position = Vector3.new(16, 0.8, 45)
spawn.Anchored = true
spawn.Neutral = true
spawn.Color = Color3.fromRGB(247, 246, 243)
spawn.Parent = Workspace

-- Pracinha ponto de encontro
parte("ChafarizBase", Vector3.new(10, 1.2, 10), Vector3.new(16, 0.6, 45), Color3.fromRGB(210, 205, 195))
parte("ChafarizAgua", Vector3.new(8, 0.5, 8), Vector3.new(16, 1.3, 45), Color3.fromRGB(140, 200, 235), Enum.Material.Glass)
parte("ChafarizCentro", Vector3.new(1.6, 4, 1.6), Vector3.new(16, 3, 45), Color3.fromRGB(190, 185, 175))
for i = 0, 7 do
	local a = i * math.pi / 4
	local x, z = 16 + math.cos(a) * 16, 45 + math.sin(a) * 11
	parte("BancoPraca", Vector3.new(5, 0.6, 1.6), Vector3.new(x, 1, z), Color3.fromRGB(150, 110, 75), Enum.Material.Wood)
	parte("ArvorePracaTronco", Vector3.new(0.8, 4, 0.8), Vector3.new(16 + math.cos(a) * 21, 2, 45 + math.sin(a) * 13), Color3.fromRGB(110, 80, 55), Enum.Material.Wood)
	local copa = parte("ArvorePracaCopa", Vector3.new(5, 5, 5), Vector3.new(16 + math.cos(a) * 21, 6, 45 + math.sin(a) * 13), Color3.fromRGB(70, 150, 80))
	copa.Shape = Enum.PartType.Ball
end

-- Skill building-maps: caminhos largos, landmarks, zonas distintas
parte("CaminhoPrincipal", Vector3.new(12, 0.4, 90), Vector3.new(16, 0.2, 10), Color3.fromRGB(215, 210, 198))
parte("CaminhoLateral", Vector3.new(140, 0.4, 10), Vector3.new(16, 0.2, 45), Color3.fromRGB(215, 210, 198))
local relogio = parte("TorreRelogio", Vector3.new(4, 18, 4), Vector3.new(16, 9, 62), Color3.fromRGB(90, 95, 105))
parte("RelogioTopo", Vector3.new(6, 6, 6), Vector3.new(16, 21, 62), Color3.fromRGB(247, 246, 243))

-- Texturas/materiais e iluminacao (shader/sombra)
local Lighting = game:GetService("Lighting")
Lighting.Technology = Enum.Technology.Future
Lighting.GlobalShadows = true
Lighting.ClockTime = 15.5
Lighting.Brightness = 2.5
local atmosfera = Instance.new("Atmosphere")
atmosfera.Density = 0.25
atmosfera.Color = Color3.fromRGB(210, 225, 240)
atmosfera.Parent = Lighting
for _, obj in Workspace:GetDescendants() do
	if obj:IsA("BasePart") then
		if obj.Name:find("Gramado") or obj.Name:find("Arvore") then obj.Material = Enum.Material.Grass
		elseif obj.Name:find("Caminho") or obj.Name:find("Praca") or obj.Name:find("Chafariz") then obj.Material = Enum.Material.Cobblestone
		elseif obj.Name:find("Janela") or obj.Name:find("Porta") or obj.Name:find("Agua") then obj.Material = Enum.Material.Glass; obj.Transparency = 0.35
		elseif obj.Name:find("Banco") or obj.Name:find("Mesa") then obj.Material = Enum.Material.WoodPlanks
		elseif obj.Name:find("Rua") or obj.Name:find("Chao") then obj.Material = Enum.Material.Asphalt
		end
	end
end

-- Pacote grande: texturas em tudo, detalhes, evolucao por compra
for _, obj in Workspace:GetDescendants() do
	if obj:IsA("BasePart") and obj.Material == Enum.Material.SmoothPlastic then
		obj.Material = Enum.Material.Concrete
	end
end
for i = 0, 5 do
	parte("Pilar", Vector3.new(1.5, 24, 1.5), Vector3.new(-2 + i * 7.2, 12, 2), Color3.fromRGB(70, 76, 84), Enum.Material.Metal)
	parte("Viga", Vector3.new(44, 1.2, 1.2), Vector3.new(16, 8 + i * 4, 2), Color3.fromRGB(70, 76, 84), Enum.Material.Metal)
end
for i = 0, 9 do
	parte("FaixaRua", Vector3.new(6, 0.15, 0.8), Vector3.new(-40 + i * 12, 0.55, 28), Color3.fromRGB(250, 220, 90), Enum.Material.Neon)
end

-- Arrisco: cidade viva completa
for i = 0, 12 do
	local x = -80 + i * 14
	parte("PredioVizinho", Vector3.new(10, 18 + (i % 4) * 8, 10), Vector3.new(x, 9 + (i % 4) * 4, -85), Color3.fromRGB(180 + i * 3, 185, 195), Enum.Material.Concrete)
	for j = 0, 5 do
		parte("JanelaVizinho", Vector3.new(1.6, 2, 0.3), Vector3.new(x - 3 + (j % 3) * 3, 6 + math.floor(j / 3) * 7 + (i % 3) * 4, -79.8), Color3.fromRGB(255, 230, 160), Enum.Material.Neon)
	end
end
for i = 0, 20 do
	local copa = parte("ArvoreCidade", Vector3.new(6, 7, 6), Vector3.new(-90 + i * 10, 6, 78), Color3.fromRGB(60, 140, 75), Enum.Material.Grass)
	copa.Shape = Enum.PartType.Ball
	parte("TroncoCidade", Vector3.new(1, 5, 1), Vector3.new(-90 + i * 10, 2.5, 78), Color3.fromRGB(110, 80, 55), Enum.Material.Wood)
end

-- Refeito: plots com empresa inicial, predio detalhado
for i, pos in {Vector3.new(-45, 0, 45), Vector3.new(77, 0, 45), Vector3.new(-45, 0, -15), Vector3.new(77, 0, -15)} do
	parte("BasePlot" .. i, Vector3.new(30, 1, 30), pos + Vector3.new(0, 0.5, 0), Color3.fromRGB(200, 195, 185), Enum.Material.Concrete)
	parte("GaragemPlot" .. i, Vector3.new(20, 8, 16), pos + Vector3.new(0, 4, -6), Color3.fromRGB(235, 232, 225), Enum.Material.Brick)
	parte("TelhadoPlot" .. i, Vector3.new(22, 1, 18), pos + Vector3.new(0, 8.5, -6), Color3.fromRGB(60, 65, 72), Enum.Material.Metal)
	parte("PortaoPlot" .. i, Vector3.new(12, 6, 0.5), pos + Vector3.new(0, 3, 2), Color3.fromRGB(90, 95, 105), Enum.Material.Metal)
end
