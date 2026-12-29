-- Tycoon Empresa: refacao completa
-- Praca central (spawn/encontro) + 4 empresas ao redor.
-- Cada jogador recebe um plot, comeca numa garagem vazia e evolui por compras.
-- Nenhuma compra com Robux da vantagem: a progressao e so do jogo.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local DataStoreService = game:GetService("DataStoreService")

local okStore, store = pcall(function()
	return DataStoreService:GetDataStore("TycoonEmpresaV1")
end)
if not okStore then
	store = nil
end

local ETAPAS = {
	{ nome = "Mesa e PC", preco = 100, renda = 0, efeito = "clique no PC: +$10" },
	{ nome = "Primeiro funcionario", preco = 250, renda = 5, efeito = "+$5/s" },
	{ nome = "Escritorio de verdade", preco = 600, renda = 9, efeito = "+$9/s" },
	{ nome = "Esteira de pedidos", preco = 900, renda = 20, efeito = "+$20/s" },
	{ nome = "Departamento de Vendas", preco = 1400, renda = 34, efeito = "+$34/s" },
	{ nome = "Departamento de TI", preco = 2200, renda = 55, efeito = "+$55/s" },
	{ nome = "Segundo andar", preco = 3500, renda = 85, efeito = "+$85/s" },
	{ nome = "Fachada corporativa", preco = 5500, renda = 125, efeito = "+$125/s" },
	{ nome = "Corporacao", preco = 9000, renda = 190, efeito = "+$190/s" },
}

local function valorAteEtapa(etapa)
	local total = 0
	for i = 1, math.min(etapa, #ETAPAS) do
		total += ETAPAS[i].preco
	end
	return total
end

local function etapaPorValor(valor)
	local etapa = 0
	for i, dados in ETAPAS do
		if valor >= valorAteEtapa(i) then
			etapa = i
		end
	end
	return etapa
end

local CORES = {
	ink = Color3.fromRGB(24, 27, 32),
	papel = Color3.fromRGB(247, 246, 243),
	parede = Color3.fromRGB(238, 233, 224),
	tijolo = Color3.fromRGB(176, 112, 88),
	madeira = Color3.fromRGB(154, 108, 72),
	madeiraClara = Color3.fromRGB(205, 164, 116),
	metal = Color3.fromRGB(70, 78, 88),
	vidro = Color3.fromRGB(150, 205, 232),
	verde = Color3.fromRGB(62, 160, 92),
	azul = Color3.fromRGB(62, 118, 200),
	laranja = Color3.fromRGB(240, 140, 60),
	roxo = Color3.fromRGB(138, 92, 220),
	vermelho = Color3.fromRGB(205, 72, 72),
	amarelo = Color3.fromRGB(250, 205, 80),
}

local CORES_PLOT = {
	Color3.fromRGB(62, 160, 92),
	Color3.fromRGB(62, 118, 200),
	Color3.fromRGB(240, 140, 60),
	Color3.fromRGB(138, 92, 220),
}

-- ---------------------------------------------------------------------------
-- Construtores basicos
-- ---------------------------------------------------------------------------

local function criarParte(parent, nome, tamanho, cframe, cor, material, formato, transparencia)
	local p = Instance.new("Part")
	p.Name = nome
	p.Size = tamanho
	p.CFrame = cframe
	p.Anchored = true
	p.Color = cor
	p.Material = material or Enum.Material.Concrete
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if formato then
		p.Shape = formato
	end
	if transparencia then
		p.Transparency = transparencia
	end
	p.Parent = parent
	return p
end

local function parteMundo(parent, nome, tamanho, pos, cor, material, formato, transparencia, rotacao)
	local cf = CFrame.new(pos)
	if rotacao then
		cf = cf * rotacao
	end
	return criarParte(parent, nome, tamanho, cf, cor, material, formato, transparencia)
end

local function parteLocal(plot, nome, tamanho, posLocal, cor, material, formato, transparencia, rotacao)
	local cf = plot.cf * CFrame.new(posLocal)
	if rotacao then
		cf = cf * rotacao
	end
	return criarParte(plot.modelo, nome, tamanho, cf, cor, material, formato, transparencia)
end

local function adicionarTexto(parte, texto, face, corTexto, corFundo, transparenciaFundo)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face or Enum.NormalId.Back
	gui.PixelsPerStud = 50
	gui.Parent = parte
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = corFundo or CORES.ink
	label.BackgroundTransparency = transparenciaFundo == nil and 0 or transparenciaFundo
	label.Text = texto
	label.TextColor3 = corTexto or CORES.papel
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.Parent = gui
	return label
end

local function placaLocal(plot, nome, tamanho, posLocal, texto, corFundo)
	local placa = parteLocal(plot, nome, tamanho, posLocal, corFundo or CORES.ink, Enum.Material.Metal)
	-- O +Z local aponta para a praca; quem olha de frente ve a face Back.
	local label = adicionarTexto(placa, texto, Enum.NormalId.Back, CORES.papel, corFundo or CORES.ink, 0)
	return placa, label
end

local function arvore(parent, pos, escala, cfBase)
	escala = escala or 1
	local function p(nome, tamanho, desloc, cor, material, formato)
		if cfBase then
			return criarParte(parent, nome, tamanho, cfBase * CFrame.new(pos + desloc), cor, material, formato)
		end
		return parteMundo(parent, nome, tamanho, pos + desloc, cor, material, formato)
	end
	p("Tronco", Vector3.new(0.9, 4.5, 0.9) * escala, Vector3.new(0, 2.25, 0) * escala, Color3.fromRGB(112, 78, 52), Enum.Material.Wood)
	p("Copa", Vector3.new(5.5, 5.5, 5.5) * escala, Vector3.new(0, 6.5, 0) * escala, Color3.fromRGB(66, 150, 78), Enum.Material.Grass, Enum.PartType.Ball)
	p("Copa2", Vector3.new(4, 4, 4) * escala, Vector3.new(1.6, 8, 0.8) * escala, Color3.fromRGB(84, 170, 88), Enum.Material.Grass, Enum.PartType.Ball)
end

local function luminaria(parent, pos, cfBase)
	local function p(nome, tamanho, desloc, cor, material)
		if cfBase then
			return criarParte(parent, nome, tamanho, cfBase * CFrame.new(pos + desloc), cor, material)
		end
		return parteMundo(parent, nome, tamanho, pos + desloc, cor, material)
	end
	p("Poste", Vector3.new(0.45, 6, 0.45), Vector3.new(0, 3, 0), CORES.metal, Enum.Material.Metal)
	local luz = p("LuzPoste", Vector3.new(1.4, 0.55, 1.4), Vector3.new(0, 6.2, 0), Color3.fromRGB(255, 232, 170), Enum.Material.Neon)
	local point = Instance.new("PointLight")
	point.Color = Color3.fromRGB(255, 226, 170)
	point.Brightness = 0.7
	point.Range = 18
	point.Parent = luz
end

local function npcSentado(plot, posLocal, corCamisa, corPele)
	local base = posLocal
	parteLocal(plot, "CadeiraAssento", Vector3.new(1.8, 0.35, 1.8), base + Vector3.new(0, 1.15, 0), CORES.ink, Enum.Material.Fabric)
	parteLocal(plot, "CadeiraEncosto", Vector3.new(1.8, 2.2, 0.35), base + Vector3.new(0, 2.3, 0.85), CORES.ink, Enum.Material.Fabric)
	parteLocal(plot, "NpcPernas", Vector3.new(1.5, 0.7, 1.7), base + Vector3.new(0, 1.55, -0.35), Color3.fromRGB(48, 54, 72), Enum.Material.Fabric)
	parteLocal(plot, "NpcTronco", Vector3.new(1.7, 2.1, 0.95), base + Vector3.new(0, 2.9, 0.25), corCamisa, Enum.Material.Fabric)
	parteLocal(plot, "NpcCabeca", Vector3.new(1.25, 1.25, 1.25), base + Vector3.new(0, 4.65, 0.25), corPele or Color3.fromRGB(238, 196, 156), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	parteLocal(plot, "NpcCabelo", Vector3.new(1.35, 0.45, 1.35), base + Vector3.new(0, 5.25, 0.35), Color3.fromRGB(42, 34, 30), Enum.Material.Fabric, Enum.PartType.Ball)
	parteLocal(plot, "NpcBracoE", Vector3.new(0.55, 0.55, 2), base + Vector3.new(-1.05, 3.35, -0.65), corCamisa, Enum.Material.Fabric)
	parteLocal(plot, "NpcBracoD", Vector3.new(0.55, 0.55, 2), base + Vector3.new(1.05, 3.35, -0.65), corCamisa, Enum.Material.Fabric)
end

local function mesaCompleta(plot, x, y, z, corTela)
	parteLocal(plot, "MesaTampo", Vector3.new(5.4, 0.35, 2.6), Vector3.new(x, y + 1.65, z), CORES.madeiraClara, Enum.Material.WoodPlanks)
	for _, dx in { -2.4, 2.4 } do
		for _, dz in { -1, 1 } do
			parteLocal(plot, "MesaPerna", Vector3.new(0.35, 1.65, 0.35), Vector3.new(x + dx, y + 0.82, z + dz), CORES.metal, Enum.Material.Metal)
		end
	end
	parteLocal(plot, "Monitor", Vector3.new(2.7, 1.7, 0.22), Vector3.new(x, y + 2.85, z - 0.85), CORES.ink, Enum.Material.Metal)
	parteLocal(plot, "TelaMonitor", Vector3.new(2.4, 1.4, 0.08), Vector3.new(x, y + 2.85, z - 0.7), corTela or Color3.fromRGB(90, 210, 240), Enum.Material.Neon)
	parteLocal(plot, "Teclado", Vector3.new(2.2, 0.16, 0.8), Vector3.new(x, y + 1.92, z + 0.25), CORES.papel, Enum.Material.SmoothPlastic)
	parteLocal(plot, "Caneca", Vector3.new(0.45, 0.55, 0.45), Vector3.new(x + 1.9, y + 2.1, z + 0.45), plot.cor, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder, nil, CFrame.Angles(0, 0, math.rad(90)))
end

local function plantaLocal(plot, posLocal)
	parteLocal(plot, "Vaso", Vector3.new(1.1, 1, 1.1), posLocal + Vector3.new(0, 0.5, 0), CORES.tijolo, Enum.Material.Brick, Enum.PartType.Cylinder, nil, CFrame.Angles(0, 0, math.rad(90)))
	parteLocal(plot, "Planta", Vector3.new(1.7, 2.2, 1.7), posLocal + Vector3.new(0, 2, 0), Color3.fromRGB(70, 160, 82), Enum.Material.Grass, Enum.PartType.Ball)
end

-- ---------------------------------------------------------------------------
-- Mundo: iluminacao, praca, caminhos e cidade ao fundo
-- ---------------------------------------------------------------------------

local function construirMundo()
	Lighting.Technology = Enum.Technology.Future
	Lighting.GlobalShadows = true
	Lighting.ClockTime = 15.2
	Lighting.Brightness = 2.6
	Lighting.Ambient = Color3.fromRGB(150, 160, 175)
	Lighting.OutdoorAmbient = Color3.fromRGB(170, 180, 195)

	local atmosfera = Instance.new("Atmosphere")
	atmosfera.Density = 0.22
	atmosfera.Offset = 0.25
	atmosfera.Color = Color3.fromRGB(205, 224, 242)
	atmosfera.Decay = Color3.fromRGB(120, 145, 175)
	atmosfera.Parent = Lighting

	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.25
	bloom.Size = 24
	bloom.Threshold = 1.2
	bloom.Parent = Lighting

	local correcao = Instance.new("ColorCorrectionEffect")
	correcao.Contrast = 0.06
	correcao.Saturation = 0.08
	correcao.Parent = Lighting

	local mundo = Instance.new("Model")
	mundo.Name = "Cidade"
	mundo.Parent = Workspace

	parteMundo(mundo, "Gramado", Vector3.new(220, 0.5, 190), Vector3.new(0, -0.25, 0), Color3.fromRGB(88, 168, 92), Enum.Material.Grass)

	-- Caminhos largos ligando a praca as quatro empresas.
	parteMundo(mundo, "CaminhoHorizontal", Vector3.new(150, 0.35, 11), Vector3.new(0, 0.18, 0), Color3.fromRGB(216, 208, 194), Enum.Material.Cobblestone)
	parteMundo(mundo, "CaminhoVertical", Vector3.new(11, 0.35, 130), Vector3.new(0, 0.18, 0), Color3.fromRGB(216, 208, 194), Enum.Material.Cobblestone)
	for i = -6, 6 do
		parteMundo(mundo, "GuiaCaminho", Vector3.new(3.5, 0.45, 0.55), Vector3.new(i * 11, 0.3, -5.8), CORES.metal, Enum.Material.Concrete)
		parteMundo(mundo, "GuiaCaminho", Vector3.new(3.5, 0.45, 0.55), Vector3.new(i * 11, 0.3, 5.8), CORES.metal, Enum.Material.Concrete)
	end

	-- Praca central: spawn e ponto de encontro.
	parteMundo(mundo, "Praca", Vector3.new(48, 0.7, 36), Vector3.new(0, 0.35, 0), Color3.fromRGB(226, 218, 203), Enum.Material.Cobblestone)
	parteMundo(mundo, "PracaCentro", Vector3.new(22, 0.25, 22), Vector3.new(0, 0.82, -3), Color3.fromRGB(198, 188, 172), Enum.Material.Marble, Enum.PartType.Cylinder, nil, CFrame.Angles(0, 0, math.rad(90)))

	-- Chafariz de verdade: bacia, agua, coluna, taca e jatos.
	parteMundo(mundo, "ChafarizBacia", Vector3.new(2.2, 13, 13), Vector3.new(0, 1.6, -3), Color3.fromRGB(205, 198, 186), Enum.Material.Marble, Enum.PartType.Cylinder, nil, CFrame.Angles(0, 0, math.rad(90)))
	parteMundo(mundo, "ChafarizAgua", Vector3.new(0.45, 11.4, 11.4), Vector3.new(0, 2.65, -3), Color3.fromRGB(105, 195, 238), Enum.Material.Glass, Enum.PartType.Cylinder, 0.25, CFrame.Angles(0, 0, math.rad(90)))
	parteMundo(mundo, "ChafarizColuna", Vector3.new(1.5, 5.5, 1.5), Vector3.new(0, 5, -3), Color3.fromRGB(190, 182, 170), Enum.Material.Marble)
	parteMundo(mundo, "ChafarizTaca", Vector3.new(1, 6.5, 6.5), Vector3.new(0, 7.8, -3), Color3.fromRGB(205, 198, 186), Enum.Material.Marble, Enum.PartType.Cylinder, nil, CFrame.Angles(0, 0, math.rad(90)))
	parteMundo(mundo, "ChafarizJato", Vector3.new(0.55, 3.2, 0.55), Vector3.new(0, 9.8, -3), Color3.fromRGB(170, 225, 250), Enum.Material.Glass, nil, 0.35)
	for i = 0, 7 do
		local a = i * math.pi / 4
		local x = math.cos(a) * 3.8
		local z = -3 + math.sin(a) * 3.8
		parteMundo(mundo, "ChafarizQueda", Vector3.new(0.35, 4.6, 0.35), Vector3.new(x, 5.4, z), Color3.fromRGB(170, 225, 250), Enum.Material.Glass, nil, 0.45)
	end

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "SpawnPraca"
	spawn.Size = Vector3.new(12, 0.7, 8)
	spawn.Position = Vector3.new(0, 1.05, 12)
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Color = Color3.fromRGB(238, 232, 220)
	spawn.Material = Enum.Material.Marble
	spawn.Parent = mundo
	adicionarTexto(spawn, "PRACA CENTRAL", Enum.NormalId.Top, CORES.ink, CORES.papel, 1)

	for i = 0, 7 do
		local a = i * math.pi / 4 + math.pi / 8
		local x = math.cos(a) * 19
		local z = math.sin(a) * 13.5
		local banco = parteMundo(mundo, "BancoPraca", Vector3.new(5.2, 0.55, 1.7), Vector3.new(x, 1.25, z), CORES.madeira, Enum.Material.WoodPlanks, nil, nil, CFrame.Angles(0, -a, 0))
		banco.Name = "BancoPraca"
		arvore(mundo, Vector3.new(math.cos(a) * 22, 0.7, math.sin(a) * 15.5), 0.95)
	end
	for _, pos in { Vector3.new(-21, 0.7, -15), Vector3.new(21, 0.7, -15), Vector3.new(-21, 0.7, 15), Vector3.new(21, 0.7, 15) } do
		luminaria(mundo, pos)
	end

	-- Predios vizinhos e arvores so como fundo da cidade, longe dos plots.
	for i = 0, 10 do
		local x = -85 + i * 17
		local altura = 22 + (i % 4) * 9
		parteMundo(mundo, "PredioVizinho", Vector3.new(13, altura, 12), Vector3.new(x, altura / 2, -88), Color3.fromRGB(178 + (i % 3) * 12, 186, 198), Enum.Material.Concrete)
		parteMundo(mundo, "TelhadoVizinho", Vector3.new(14, 1, 13), Vector3.new(x, altura + 0.5, -88), CORES.metal, Enum.Material.Metal)
		for linha = 0, 4 do
			for coluna = -1, 1 do
				local y = 6 + linha * 7
				if y < altura - 2 then
					parteMundo(mundo, "JanelaVizinho", Vector3.new(2.2, 3, 0.3), Vector3.new(x + coluna * 3.6, y, -81.8), Color3.fromRGB(255, 232, 168), Enum.Material.Neon)
				end
			end
		end
	end
	for i = 0, 16 do
		arvore(mundo, Vector3.new(-96 + i * 12, 0, 82), 1.15)
	end

	-- Torre do relogio como referencia da praca, sem placao de rank.
	parteMundo(mundo, "TorreRelogio", Vector3.new(5, 24, 5), Vector3.new(0, 12, 70), Color3.fromRGB(150, 118, 96), Enum.Material.Brick)
	parteMundo(mundo, "TorreTopo", Vector3.new(7, 6, 7), Vector3.new(0, 27, 70), CORES.papel, Enum.Material.Concrete)
	parteMundo(mundo, "TorreTelhado", Vector3.new(8, 1.2, 8), Vector3.new(0, 30.6, 70), CORES.metal, Enum.Material.Metal)
	local relogio = parteMundo(mundo, "Relogio", Vector3.new(0.4, 4.6, 4.6), Vector3.new(0, 27, 66.3), CORES.papel, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder, nil, CFrame.Angles(0, 0, math.rad(90)))
	adicionarTexto(relogio, "12", Enum.NormalId.Back, CORES.ink, CORES.papel, 1)
end

-- ---------------------------------------------------------------------------
-- Plot: garagem inicial vazia, pronta para evoluir
-- ---------------------------------------------------------------------------

local plots = {}
local dadosJogador = {}

local function construirPlotBase(indice, centro)
	local direcaoPraca = (Vector3.new(0, 0, 0) - centro).Unit
	local yaw = math.atan(direcaoPraca.X, direcaoPraca.Z)
	local modelo = Instance.new("Model")
	modelo.Name = "Empresa" .. indice
	modelo.Parent = Workspace

	local plot = {
		indice = indice,
		cf = CFrame.new(centro) * CFrame.Angles(0, yaw, 0),
		modelo = modelo,
		cor = CORES_PLOT[indice],
		dono = nil,
		etapa = 0,
		botao = nil,
		textoBotao = nil,
		textoPlaca = nil,
		textoEntrada = nil,
	}

	-- Terreno da empresa.
	parteLocal(plot, "Terreno", Vector3.new(46, 1, 46), Vector3.new(0, 0.5, 0), Color3.fromRGB(214, 208, 197), Enum.Material.Concrete)
	parteLocal(plot, "Patio", Vector3.new(42, 0.28, 19), Vector3.new(0, 1.12, 12), Color3.fromRGB(58, 63, 70), Enum.Material.Asphalt)
	parteLocal(plot, "PisoGaragem", Vector3.new(26, 0.3, 20), Vector3.new(0, 1.12, -8), Color3.fromRGB(190, 176, 158), Enum.Material.Concrete)
	for _, x in { -22.5, 22.5 } do
		parteLocal(plot, "BordaTerreno", Vector3.new(1, 1.5, 46), Vector3.new(x, 1, 0), plot.cor, Enum.Material.Metal)
	end
	parteLocal(plot, "BordaFundo", Vector3.new(46, 1.5, 1), Vector3.new(0, 1, -22.5), plot.cor, Enum.Material.Metal)
	parteLocal(plot, "LinhaPatio", Vector3.new(38, 0.12, 0.7), Vector3.new(0, 1.32, 20.5), CORES.amarelo, Enum.Material.Neon)

	-- Garagem inicial: paredes de tijolo, frente aberta, telhado e luz.
	parteLocal(plot, "ParedeFundoGaragem", Vector3.new(26, 9, 1), Vector3.new(0, 5.5, -17.5), CORES.tijolo, Enum.Material.Brick)
	parteLocal(plot, "ParedeEsquerdaGaragem", Vector3.new(1, 9, 19), Vector3.new(-12.5, 5.5, -8), CORES.tijolo, Enum.Material.Brick)
	parteLocal(plot, "ParedeDireitaGaragem", Vector3.new(1, 9, 19), Vector3.new(12.5, 5.5, -8), CORES.tijolo, Enum.Material.Brick)
	parteLocal(plot, "TelhadoGaragem", Vector3.new(28, 1, 21), Vector3.new(0, 10.5, -8), CORES.metal, Enum.Material.Metal)
	parteLocal(plot, "VigaFrente", Vector3.new(26, 1.4, 1), Vector3.new(0, 9.3, 1.5), CORES.metal, Enum.Material.Metal)
	for _, x in { -12.5, 12.5 } do
		parteLocal(plot, "PilarFrente", Vector3.new(1.2, 9, 1.2), Vector3.new(x, 5.5, 1.5), CORES.metal, Enum.Material.Metal)
	end
	for i = -2, 2 do
		parteLocal(plot, "JanelaFundo", Vector3.new(3.2, 2.4, 0.25), Vector3.new(i * 5, 7.2, -16.9), CORES.vidro, Enum.Material.Glass, nil, 0.3)
	end
	local luzGaragem = parteLocal(plot, "LuzGaragem", Vector3.new(8, 0.35, 1), Vector3.new(0, 9.65, -8), Color3.fromRGB(255, 238, 190), Enum.Material.Neon)
	local point = Instance.new("PointLight")
	point.Color = Color3.fromRGB(255, 232, 190)
	point.Brightness = 1.1
	point.Range = 28
	point.Parent = luzGaragem

	-- Interior de quem esta comecando: caixas, prateleira e laptop numa caixa.
	for i = 0, 3 do
		parteLocal(plot, "Caixa", Vector3.new(2.4, 2.4, 2.4), Vector3.new(-9.5 + (i % 2) * 2.7, 2.45 + math.floor(i / 2) * 2.45, -14.5), CORES.madeiraClara, Enum.Material.WoodPlanks)
	end
	parteLocal(plot, "Prateleira", Vector3.new(8, 0.4, 1.6), Vector3.new(7.5, 4.6, -16.2), CORES.madeira, Enum.Material.WoodPlanks)
	parteLocal(plot, "Prateleira2", Vector3.new(8, 0.4, 1.6), Vector3.new(7.5, 6.6, -16.2), CORES.madeira, Enum.Material.WoodPlanks)
	for i = 0, 4 do
		parteLocal(plot, "ProdutoPrateleira", Vector3.new(1.1, 1.5, 1.1), Vector3.new(4.6 + i * 1.45, 5.55, -16.2), CORES_PLOT[(i % 4) + 1], Enum.Material.SmoothPlastic)
	end
	parteLocal(plot, "CaixaLaptop", Vector3.new(3.4, 2.2, 3), Vector3.new(0, 2.35, -7), CORES.madeiraClara, Enum.Material.WoodPlanks)
	local laptop = parteLocal(plot, "LaptopTrabalho", Vector3.new(2.5, 0.25, 1.8), Vector3.new(0, 3.6, -7), CORES.ink, Enum.Material.Metal)
	parteLocal(plot, "TelaLaptop", Vector3.new(2.5, 1.7, 0.18), Vector3.new(0, 4.45, -7.85), Color3.fromRGB(90, 210, 240), Enum.Material.Neon)
	local click = Instance.new("ClickDetector")
	click.MaxActivationDistance = 40
	click.Parent = laptop
	click.MouseClick:Connect(function(player)
		if plot.dono ~= player then
			return
		end
		local stats = player:FindFirstChild("leaderstats")
		if stats then
			stats.Dinheiro.Value += 10
		end
	end)

	-- Placas: nome do dono em cima da garagem e na entrada do terreno.
	local _, textoPlaca = placaLocal(plot, "PlacaEmpresa", Vector3.new(18, 2.6, 0.6), Vector3.new(0, 8.1, 2.1), "EMPRESA LIVRE", CORES.ink)
	plot.textoPlaca = textoPlaca
	for _, x in { -7, 7 } do
		parteLocal(plot, "PilarEntrada", Vector3.new(1, 7, 1), Vector3.new(x, 4.5, 21.5), CORES.metal, Enum.Material.Metal)
	end
	local _, textoEntrada = placaLocal(plot, "PlacaEntrada", Vector3.new(15, 2.2, 0.6), Vector3.new(0, 7.6, 21.5), "EMPRESA " .. indice, plot.cor)
	plot.textoEntrada = textoEntrada

	arvore(modelo, Vector3.new(-19, 1, 17), 0.9, plot.cf)
	arvore(modelo, Vector3.new(19, 1, 17), 0.9, plot.cf)
	luminaria(modelo, Vector3.new(-19, 1, 3), plot.cf)
	luminaria(modelo, Vector3.new(19, 1, 3), plot.cf)

	return plot
end

-- ---------------------------------------------------------------------------
-- Evolucao visual de cada compra
-- ---------------------------------------------------------------------------

local function aplicarEtapa(plot, etapa)
	if etapa == 1 then
		parteLocal(plot, "TapeteEscritorio", Vector3.new(18, 0.14, 10), Vector3.new(0, 1.35, -8), Color3.fromRGB(72, 86, 110), Enum.Material.Fabric)
		mesaCompleta(plot, -5.5, 1.25, -8, Color3.fromRGB(90, 210, 240))
		npcSentado(plot, Vector3.new(-5.5, 1.25, -5.2), plot.cor)
		plantaLocal(plot, Vector3.new(-10.5, 1.25, -3))
	elseif etapa == 2 then
		mesaCompleta(plot, 5.5, 1.25, -8, Color3.fromRGB(120, 240, 170))
		npcSentado(plot, Vector3.new(5.5, 1.25, -5.2), CORES.azul, Color3.fromRGB(190, 138, 104))
		local quadro = parteLocal(plot, "QuadroMetas", Vector3.new(8, 4.2, 0.3), Vector3.new(0, 5.8, -16.85), CORES.papel, Enum.Material.SmoothPlastic)
		adicionarTexto(quadro, "METAS  /  VENDAS  /  CRESCER", Enum.NormalId.Back, CORES.ink, CORES.papel, 1)
		for i = 0, 4 do
			parteLocal(plot, "GraficoMeta", Vector3.new(0.8, 1 + i * 0.45, 0.12), Vector3.new(-2.6 + i * 1.3, 4.6 + i * 0.22, -16.65), plot.cor, Enum.Material.Neon)
		end
	elseif etapa == 3 then
		-- A garagem vira escritorio: vidro na frente, recepcao e sofa.
		for _, x in { -8.6, 8.6 } do
			parteLocal(plot, "VidroFrente", Vector3.new(7.4, 7.6, 0.35), Vector3.new(x, 5, 1.5), CORES.vidro, Enum.Material.Glass, nil, 0.32)
		end
		parteLocal(plot, "PortaVidro", Vector3.new(5.6, 7.6, 0.4), Vector3.new(0, 5, 1.5), Color3.fromRGB(90, 150, 185), Enum.Material.Glass, nil, 0.22)
		parteLocal(plot, "Macaneta", Vector3.new(0.25, 2.2, 0.25), Vector3.new(1.9, 4.8, 1.95), CORES.papel, Enum.Material.Metal)
		parteLocal(plot, "BalcaoRecepcao", Vector3.new(10, 2.6, 2.4), Vector3.new(-6.5, 2.55, -1.5), CORES.papel, Enum.Material.Marble)
		parteLocal(plot, "BalcaoDetalhe", Vector3.new(10.3, 0.45, 2.7), Vector3.new(-6.5, 4, -1.5), plot.cor, Enum.Material.Metal)
		parteLocal(plot, "Sofa", Vector3.new(7.5, 1.8, 2.8), Vector3.new(7, 2.15, -1.5), Color3.fromRGB(78, 98, 132), Enum.Material.Fabric)
		parteLocal(plot, "SofaEncosto", Vector3.new(7.5, 2.4, 0.8), Vector3.new(7, 3.6, -2.8), Color3.fromRGB(66, 84, 116), Enum.Material.Fabric)
		plantaLocal(plot, Vector3.new(11, 1.25, -1))
		plantaLocal(plot, Vector3.new(-11, 1.25, -1))
	elseif etapa == 4 then
		-- Esteira no patio: caixas saem da empresa e viram pedidos.
		parteLocal(plot, "EsteiraBase", Vector3.new(22, 0.7, 3.6), Vector3.new(0, 2, 11), CORES.ink, Enum.Material.Metal)
		for i = -5, 5 do
			parteLocal(plot, "RoloEsteira", Vector3.new(0.55, 3.2, 0.55), Vector3.new(i * 2, 2.45, 11), CORES.metal, Enum.Material.Metal, Enum.PartType.Cylinder, nil, CFrame.Angles(math.rad(90), 0, 0))
		end
		for _, x in { -10, -3.5, 3.5, 10 } do
			parteLocal(plot, "PeEsteira", Vector3.new(0.7, 1.7, 3), Vector3.new(x, 1.1, 11), CORES.metal, Enum.Material.Metal)
		end
		parteLocal(plot, "MaquinaPedidos", Vector3.new(4.5, 5.5, 5), Vector3.new(-13.5, 3.9, 11), plot.cor, Enum.Material.Metal)
		local placaMaquina = parteLocal(plot, "PlacaPedidos", Vector3.new(4.2, 1.4, 0.3), Vector3.new(-13.5, 6.2, 13.65), CORES.ink, Enum.Material.Metal)
		adicionarTexto(placaMaquina, "PEDIDOS", Enum.NormalId.Back, CORES.papel, CORES.ink, 0)
		parteLocal(plot, "ColetorPedidos", Vector3.new(4.5, 4, 5), Vector3.new(13.5, 3.15, 11), CORES.verde, Enum.Material.Metal)
		parteLocal(plot, "LuzColetor", Vector3.new(3.6, 0.5, 0.3), Vector3.new(13.5, 5.35, 13.65), CORES.amarelo, Enum.Material.Neon)
	elseif etapa == 5 or etapa == 6 then
		-- Anexos laterais: Vendas a esquerda, TI a direita.
		local esquerda = etapa == 5
		local x = esquerda and -17.5 or 17.5
		local cor = esquerda and CORES.verde or CORES.azul
		parteLocal(plot, "AnexoParedeFundo", Vector3.new(9, 8, 1), Vector3.new(x, 5, -15.5), CORES.parede, Enum.Material.Brick)
		parteLocal(plot, "AnexoParedeLado", Vector3.new(1, 8, 17), Vector3.new(x + (esquerda and -4.5 or 4.5), 5, -7), CORES.parede, Enum.Material.Brick)
		parteLocal(plot, "AnexoVidro", Vector3.new(9, 6.4, 0.35), Vector3.new(x, 4.4, 1.5), CORES.vidro, Enum.Material.Glass, nil, 0.3)
		parteLocal(plot, "AnexoTelhado", Vector3.new(10.5, 0.9, 19), Vector3.new(x, 9.45, -7), CORES.metal, Enum.Material.Metal)
		parteLocal(plot, "AnexoPiso", Vector3.new(9.5, 0.3, 18), Vector3.new(x, 1.2, -7), CORES.madeiraClara, Enum.Material.WoodPlanks)
		local _, texto = placaLocal(plot, "PlacaAnexo", Vector3.new(8.5, 1.9, 0.5), Vector3.new(x, 8.35, 1.85), esquerda and "VENDAS" or "TI", cor)
		texto.TextColor3 = CORES.papel
		if esquerda then
			mesaCompleta(plot, x, 1.35, -10.5, Color3.fromRGB(120, 240, 170))
			npcSentado(plot, Vector3.new(x, 1.35, -7.7), CORES.verde)
			mesaCompleta(plot, x, 1.35, -3.5, Color3.fromRGB(250, 205, 80))
			npcSentado(plot, Vector3.new(x, 1.35, -0.7), CORES.laranja, Color3.fromRGB(190, 138, 104))
		else
			for i = 0, 2 do
				local rackX = x - 2.8 + i * 2.8
				parteLocal(plot, "Servidor", Vector3.new(2.2, 6.5, 1.6), Vector3.new(rackX, 4.6, -13.8), CORES.ink, Enum.Material.Metal)
				for j = 0, 5 do
					parteLocal(plot, "LuzServidor", Vector3.new(1.5, 0.22, 0.12), Vector3.new(rackX, 2.4 + j * 0.9, -12.95), j % 2 == 0 and CORES.verde or CORES.azul, Enum.Material.Neon)
				end
			end
			mesaCompleta(plot, x, 1.35, -5, Color3.fromRGB(90, 210, 240))
			npcSentado(plot, Vector3.new(x, 1.35, -2.2), CORES.azul)
		end
	elseif etapa == 7 then
		-- Segundo andar sobre a garagem/escritorio.
		parteLocal(plot, "LajeSegundoAndar", Vector3.new(28, 0.8, 21), Vector3.new(0, 11.2, -8), CORES.metal, Enum.Material.Metal)
		parteLocal(plot, "ParedeFundo2", Vector3.new(26, 8, 1), Vector3.new(0, 15.6, -17.5), CORES.parede, Enum.Material.Brick)
		parteLocal(plot, "ParedeEsquerda2", Vector3.new(1, 8, 19), Vector3.new(-12.5, 15.6, -8), CORES.parede, Enum.Material.Brick)
		parteLocal(plot, "ParedeDireita2", Vector3.new(1, 8, 19), Vector3.new(12.5, 15.6, -8), CORES.parede, Enum.Material.Brick)
		parteLocal(plot, "VidroSegundoAndar", Vector3.new(25, 6.8, 0.35), Vector3.new(0, 15.2, 1.5), CORES.vidro, Enum.Material.Glass, nil, 0.3)
		parteLocal(plot, "TelhadoSegundoAndar", Vector3.new(28, 1, 21), Vector3.new(0, 20.1, -8), CORES.metal, Enum.Material.Metal)
		for i = 0, 3 do
			local x = -9 + i * 6
			mesaCompleta(plot, x, 11.6, -9, CORES_PLOT[(i % 4) + 1])
			npcSentado(plot, Vector3.new(x, 11.6, -6.2), CORES_PLOT[((i + 1) % 4) + 1])
		end
		for i = 0, 7 do
			parteLocal(plot, "DegrauEscada", Vector3.new(3.4, 0.45, 1.5), Vector3.new(15.2, 1.8 + i * 1.25, 18 - i * 1.35), CORES.metal, Enum.Material.Metal)
		end
	elseif etapa == 8 then
		-- Fachada, marquise, estacionamento, carro e bandeiras.
		for _, x in { -13.5, -4.5, 4.5, 13.5 } do
			parteLocal(plot, "PilarFachada", Vector3.new(1.3, 20, 1.3), Vector3.new(x, 11, 3.2), plot.cor, Enum.Material.Metal)
		end
		parteLocal(plot, "Marquise", Vector3.new(24, 0.8, 7), Vector3.new(0, 8.8, 5), CORES.ink, Enum.Material.Metal)
		local nomeFachada = plot.dono and string.upper(plot.dono.Name) or "EMPRESA"
		placaLocal(plot, "PlacaFachada", Vector3.new(20, 3, 0.6), Vector3.new(0, 18.6, 3.9), nomeFachada, plot.cor)
		for _, x in { -10, 10 } do
			parteLocal(plot, "LuzMarquise", Vector3.new(6, 0.3, 0.5), Vector3.new(x, 8.3, 8.4), CORES.amarelo, Enum.Material.Neon)
		end
		for i = 0, 3 do
			parteLocal(plot, "VagaCarro", Vector3.new(0.45, 0.12, 8), Vector3.new(-19 + i * 5.2, 1.34, 16), CORES.papel, Enum.Material.SmoothPlastic)
		end
		-- Carro da empresa.
		parteLocal(plot, "CarroCorpo", Vector3.new(7.5, 1.7, 3.6), Vector3.new(15.5, 2.25, 16.5), plot.cor, Enum.Material.Metal)
		parteLocal(plot, "CarroCabine", Vector3.new(4.2, 1.6, 3.2), Vector3.new(15.2, 3.8, 16.5), CORES.vidro, Enum.Material.Glass, nil, 0.25)
		for _, dx in { -2.6, 2.6 } do
			for _, dz in { -1.85, 1.85 } do
				parteLocal(plot, "CarroRoda", Vector3.new(0.7, 1.5, 1.5), Vector3.new(15.5 + dx, 1.55, 16.5 + dz), CORES.ink, Enum.Material.Rubber, Enum.PartType.Cylinder, nil, CFrame.Angles(0, 0, math.rad(90)))
			end
		end
		for _, x in { -18, 18 } do
			parteLocal(plot, "MastroBandeira", Vector3.new(0.35, 11, 0.35), Vector3.new(x, 6.5, 20), CORES.papel, Enum.Material.Metal)
			parteLocal(plot, "Bandeira", Vector3.new(4.2, 2.4, 0.18), Vector3.new(x + (x < 0 and 2.25 or -2.25), 10.4, 20), plot.cor, Enum.Material.Fabric)
		end
	elseif etapa == 9 then
		-- Terceiro andar, terraco e logo no topo: virou corporacao.
		parteLocal(plot, "LajeTerceiroAndar", Vector3.new(28, 0.8, 21), Vector3.new(0, 20.9, -8), CORES.metal, Enum.Material.Metal)
		parteLocal(plot, "ParedeFundo3", Vector3.new(26, 8, 1), Vector3.new(0, 25.3, -17.5), CORES.ink, Enum.Material.Concrete)
		parteLocal(plot, "ParedeEsquerda3", Vector3.new(1, 8, 19), Vector3.new(-12.5, 25.3, -8), CORES.ink, Enum.Material.Concrete)
		parteLocal(plot, "ParedeDireita3", Vector3.new(1, 8, 19), Vector3.new(12.5, 25.3, -8), CORES.ink, Enum.Material.Concrete)
		parteLocal(plot, "VidroTerceiroAndar", Vector3.new(25, 6.8, 0.35), Vector3.new(0, 24.9, 1.5), Color3.fromRGB(110, 190, 230), Enum.Material.Glass, nil, 0.25)
		parteLocal(plot, "TelhadoCorporacao", Vector3.new(29, 1.1, 22), Vector3.new(0, 29.9, -8), CORES.ink, Enum.Material.Metal)
		for i = 0, 3 do
			local x = -9 + i * 6
			mesaCompleta(plot, x, 21.3, -9, Color3.fromRGB(250, 205, 80))
			npcSentado(plot, Vector3.new(x, 21.3, -6.2), CORES.ink)
		end
		local logo = parteLocal(plot, "LogoCorporacao", Vector3.new(13, 3.4, 0.7), Vector3.new(0, 32.4, 1.8), plot.cor, Enum.Material.Neon)
		local nome = plot.dono and string.upper(plot.dono.Name) or "CORPORACAO"
		adicionarTexto(logo, nome .. " CORP", Enum.NormalId.Back, CORES.papel, plot.cor, 1)
		for _, x in { -10, -5, 5, 10 } do
			plantaLocal(plot, Vector3.new(x, 30.45, -15))
		end
		parteLocal(plot, "Heliponto", Vector3.new(0.35, 11, 11), Vector3.new(17.5, 10.15, -7), CORES.ink, Enum.Material.Asphalt, Enum.PartType.Cylinder, nil, CFrame.Angles(0, 0, math.rad(90)))
		local h = parteLocal(plot, "HelipontoH", Vector3.new(5, 0.15, 5), Vector3.new(17.5, 10.42, -7), CORES.amarelo, Enum.Material.Neon)
		adicionarTexto(h, "H", Enum.NormalId.Top, CORES.ink, CORES.amarelo, 1)
	end
end

-- ---------------------------------------------------------------------------
-- Botao da proxima compra, objetivo e salvamento
-- ---------------------------------------------------------------------------

local function atualizarJogador(player)
	local dados = dadosJogador[player]
	if not dados then
		return
	end
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		stats.ValorEmpresa.Value = valorAteEtapa(dados.etapa)
	end
	local renda = dados.etapa > 0 and ETAPAS[dados.etapa].renda or 0
	player:SetAttribute("Etapa", dados.etapa)
	player:SetAttribute("Renda", renda)
	player:SetAttribute("Plot", dados.plot and dados.plot.indice or 0)
	if not dados.plot then
		player:SetAttribute("Objetivo", "Aguardando uma empresa livre")
	elseif dados.etapa == 0 then
		player:SetAttribute("Objetivo", "Clique no laptop da garagem (+$10) e junte $100 para a Mesa e PC")
	elseif dados.etapa >= #ETAPAS then
		player:SetAttribute("Objetivo", "Corporacao completa! Renda $" .. renda .. "/s")
	else
		local proxima = ETAPAS[dados.etapa + 1]
		player:SetAttribute("Objetivo", "Proxima compra: " .. proxima.nome .. " - $" .. proxima.preco .. " (" .. proxima.efeito .. ")")
	end
end

local function salvarJogador(player)
	local dados = dadosJogador[player]
	local stats = player:FindFirstChild("leaderstats")
	if not dados or not stats or not store then
		return
	end
	pcall(function()
		store:SetAsync("p_" .. player.UserId, {
			Dinheiro = stats.Dinheiro.Value,
			ValorEmpresa = valorAteEtapa(dados.etapa),
			Rebirths = stats.Rebirths.Value,
			Etapa = dados.etapa,
		})
	end)
end

local function atualizarBotao(plot)
	if plot.botao then
		plot.botao:Destroy()
		plot.botao = nil
	end
	if not plot.dono or plot.etapa >= #ETAPAS then
		return
	end
	local proxima = ETAPAS[plot.etapa + 1]
	local botaoX = plot.etapa % 2 == 0 and -7 or 7
	local botao = parteLocal(plot, "BotaoProximaCompra", Vector3.new(9, 0.7, 6), Vector3.new(botaoX, 1.65, 16.5), plot.cor, Enum.Material.Neon)
	plot.botao = botao
	local label = adicionarTexto(botao, proxima.nome .. "\n$" .. proxima.preco, Enum.NormalId.Top, CORES.papel, plot.cor, 1)
	label.TextStrokeTransparency = 0.35

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "AvisoCompra"
	billboard.Size = UDim2.fromOffset(280, 82)
	billboard.StudsOffset = Vector3.new(0, 4.2, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = botao
	local fundo = Instance.new("Frame")
	fundo.Size = UDim2.fromScale(1, 1)
	fundo.BackgroundColor3 = CORES.papel
	fundo.BorderSizePixel = 0
	fundo.Parent = billboard
	local canto = Instance.new("UICorner")
	canto.CornerRadius = UDim.new(0, 10)
	canto.Parent = fundo
	local texto = Instance.new("TextLabel")
	texto.Size = UDim2.fromScale(1, 1)
	texto.BackgroundTransparency = 1
	texto.Text = proxima.nome .. "  $" .. proxima.preco .. "\n" .. proxima.efeito .. "  •  pise para comprar"
	texto.TextColor3 = CORES.ink
	texto.Font = Enum.Font.GothamBold
	texto.TextScaled = true
	texto.Parent = fundo

	local comprando = false
	botao.Touched:Connect(function(hit)
		if comprando or plot.dono == nil or os.clock() - (plot.ultimaCompra or 0) < 2 then
			return
		end
		local player = Players:GetPlayerFromCharacter(hit.Parent)
		if player ~= plot.dono then
			return
		end
		local dados = dadosJogador[player]
		local stats = player:FindFirstChild("leaderstats")
		if not dados or not stats or dados.etapa ~= plot.etapa then
			return
		end
		local etapaCompra = plot.etapa + 1
		local compra = ETAPAS[etapaCompra]
		if not compra or stats.Dinheiro.Value < compra.preco then
			return
		end
		comprando = true
		plot.ultimaCompra = os.clock()
		stats.Dinheiro.Value -= compra.preco
		plot.etapa = etapaCompra
		dados.etapa = etapaCompra
		aplicarEtapa(plot, etapaCompra)
		atualizarJogador(player)
		atualizarBotao(plot)
		task.spawn(salvarJogador, player)
	end)
end

local function atribuirPlot(player, etapaSalva)
	for _, plot in plots do
		if not plot.dono then
			plot.dono = player
			plot.etapa = etapaSalva
			dadosJogador[player].plot = plot
			dadosJogador[player].etapa = etapaSalva
			plot.textoPlaca.Text = "EMPRESA DE " .. string.upper(player.Name)
			plot.textoEntrada.Text = string.upper(player.Name)
			for etapa = 1, etapaSalva do
				aplicarEtapa(plot, etapa)
			end
			atualizarBotao(plot)
			atualizarJogador(player)
			return plot
		end
	end
	atualizarJogador(player)
	return nil
end

local function liberarPlot(player)
	local dados = dadosJogador[player]
	if not dados or not dados.plot then
		return
	end
	local plotAntigo = dados.plot
	local indice = plotAntigo.indice
	local centro = plotAntigo.cf.Position
	plotAntigo.modelo:Destroy()
	plots[indice] = construirPlotBase(indice, centro)
	dados.plot = nil
end

local function aoEntrar(player)
	if dadosJogador[player] then
		return
	end
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	stats.Parent = player
	for _, nome in { "Dinheiro", "ValorEmpresa", "Rebirths" } do
		local valor = Instance.new("IntValue")
		valor.Name = nome
		valor.Parent = stats
	end

	local dinheiro = 75
	local rebirths = 0
	local etapa = 0
	if store then
		local ok, data = pcall(function()
			return store:GetAsync("p_" .. player.UserId)
		end)
		if ok and data then
			dinheiro = data.Dinheiro or dinheiro
			rebirths = data.Rebirths or 0
			etapa = data.Etapa or etapaPorValor(data.ValorEmpresa or 0)
		end
	end
	etapa = math.clamp(etapa, 0, #ETAPAS)
	stats.Dinheiro.Value = dinheiro
	stats.Rebirths.Value = rebirths
	stats.ValorEmpresa.Value = valorAteEtapa(etapa)
	dadosJogador[player] = { etapa = etapa, plot = nil }
	atribuirPlot(player, etapa)
end

-- ---------------------------------------------------------------------------
-- Inicio do mundo e loops de renda / movimento
-- ---------------------------------------------------------------------------

construirMundo()
local centros = {
	Vector3.new(-52, 0, -42),
	Vector3.new(52, 0, -42),
	Vector3.new(-52, 0, 42),
	Vector3.new(52, 0, 42),
}
for indice, centro in centros do
	plots[indice] = construirPlotBase(indice, centro)
end

Players.PlayerAdded:Connect(aoEntrar)
for _, player in Players:GetPlayers() do
	task.spawn(aoEntrar, player)
end

Players.PlayerRemoving:Connect(function(player)
	salvarJogador(player)
	liberarPlot(player)
	dadosJogador[player] = nil
end)

game:BindToClose(function()
	for _, player in Players:GetPlayers() do
		salvarJogador(player)
	end
end)

-- Renda por segundo, sempre para o dono do plot.
task.spawn(function()
	while true do
		task.wait(1)
		for _, plot in plots do
			if plot.dono and plot.etapa > 0 then
				local stats = plot.dono:FindFirstChild("leaderstats")
				if stats then
					stats.Dinheiro.Value += ETAPAS[plot.etapa].renda
				end
			end
		end
	end
end)

-- Caixas andando na esteira de quem ja comprou a etapa 4.
task.spawn(function()
	while true do
		task.wait(2.4)
		for _, plot in plots do
			if plot.dono and plot.etapa >= 4 then
				local pacote = parteLocal(plot, "PacotePedido", Vector3.new(1.7, 1.7, 1.7), Vector3.new(-10.5, 3.65, 11), CORES.madeiraClara, Enum.Material.WoodPlanks)
				pacote.Anchored = false
				pacote.CanCollide = false
				local velocidade = Instance.new("LinearVelocity")
				velocidade.VectorVelocity = plot.cf:VectorToWorldSpace(Vector3.new(7, 0, 0))
				velocidade.MaxForce = 100000
				velocidade.RelativeTo = Enum.ActuatorRelativeTo.World
				velocidade.Parent = pacote
				task.delay(3.4, function()
					if pacote.Parent then
						pacote:Destroy()
					end
				end)
			end
		end
	end
end)

-- Clientes chegando pela praca nas empresas que ja viraram escritorio.
task.spawn(function()
	while true do
		task.wait(7)
		for _, plot in plots do
			if plot.dono and plot.etapa >= 3 then
				local cliente = Instance.new("Model")
				cliente.Name = "ClienteChegando"
				cliente.Parent = Workspace
				local inicio = plot.cf:PointToWorldSpace(Vector3.new(0, 3.2, 34))
				local corpo = parteMundo(cliente, "ClienteCorpo", Vector3.new(1.7, 3.2, 1), inicio, plot.cor, Enum.Material.Fabric)
				corpo.Anchored = false
				corpo.CanCollide = false
				local cabeca = parteMundo(cliente, "ClienteCabeca", Vector3.new(1.3, 1.3, 1.3), inicio + Vector3.new(0, 2.3, 0), Color3.fromRGB(238, 196, 156), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
				cabeca.Anchored = false
				cabeca.CanCollide = false
				local solda = Instance.new("WeldConstraint")
				solda.Part0 = corpo
				solda.Part1 = cabeca
				solda.Parent = corpo
				local velocidade = Instance.new("LinearVelocity")
				velocidade.VectorVelocity = plot.cf:VectorToWorldSpace(Vector3.new(0, 0, -5))
				velocidade.MaxForce = 100000
				velocidade.RelativeTo = Enum.ActuatorRelativeTo.World
				velocidade.Parent = corpo
				task.delay(5.5, function()
					if cliente.Parent then
						cliente:Destroy()
					end
				end)
			end
		end
	end
end)
