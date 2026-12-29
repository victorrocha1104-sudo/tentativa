-- Camera estilo SimCity: vista de cima, arrastar e zoom
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
UserInputService.MouseBehavior = Enum.MouseBehavior.Default
player.CameraMode = Enum.CameraMode.Classic
camera.CameraType = Enum.CameraType.Scriptable
local centro = Vector3.new(12, 0, 0)
local distancia = 70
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
		distancia = math.clamp(distancia - input.Position.Z * 5, 40, 140)
	elseif arrastando and input.UserInputType == Enum.UserInputType.MouseMovement then
		local atual = Vector2.new(input.Position.X, input.Position.Y)
		local delta = atual - ultimo
		ultimo = atual
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then giro += delta.X * 0.01; angulo = math.clamp(angulo + delta.Y * 0.005, math.rad(20), math.rad(80)) else centro -= Vector3.new(delta.X * 0.1, 0, delta.Y * 0.1) end
		centro = Vector3.new(centro.X, math.max(centro.Y, 0), centro.Z)
	end
end)
RunService.RenderStepped:Connect(function()
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	UserInputService.MouseIconEnabled = true
	local pos = centro + Vector3.new(distancia * math.cos(angulo) * math.sin(giro), distancia * math.sin(angulo), distancia * math.cos(angulo) * math.cos(giro))
	camera.CFrame = CFrame.lookAt(pos, centro)
end)
