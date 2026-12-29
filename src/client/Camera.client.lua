-- Camera estilo SimCity: vista de cima, arrastar e zoom
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
UserInputService.MouseBehavior = Enum.MouseBehavior.Default
player.CameraMode = Enum.CameraMode.Classic
camera.CameraType = Enum.CameraType.Scriptable
local centro = Vector3.new(0, 0, 0)
local distancia = 112
local angulo = math.rad(45)
local giro = 0
local arrastando = false
local ultimo = Vector2.zero
UserInputService.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		arrastando = true
		ultimo = Vector2.new(input.Position.X, input.Position.Y)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then arrastando = false end
end)
UserInputService.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseWheel then
		distancia = math.clamp(distancia - input.Position.Z * 6, 38, 175)
	elseif arrastando and input.UserInputType == Enum.UserInputType.MouseMovement then
		local atual = Vector2.new(input.Position.X, input.Position.Y)
		local delta = atual - ultimo
		ultimo = atual
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then giro += delta.X * 0.01; angulo = math.clamp(angulo + delta.Y * 0.005, math.rad(20), math.rad(80)) else local direita = Vector3.new(math.cos(giro), 0, -math.sin(giro)); local frente = Vector3.new(-math.sin(giro), 0, -math.cos(giro)); centro -= direita * delta.X * 0.12; centro += frente * delta.Y * 0.12 end
		centro = Vector3.new(math.clamp(centro.X, -85, 85), 0, math.clamp(centro.Z, -75, 75))
	end
end)
RunService.RenderStepped:Connect(function()
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	UserInputService.MouseIconEnabled = true
	local pos = centro + Vector3.new(distancia * math.cos(angulo) * math.sin(giro), distancia * math.sin(angulo), distancia * math.cos(angulo) * math.cos(giro))
	camera.CFrame = CFrame.lookAt(pos, centro)
end)
