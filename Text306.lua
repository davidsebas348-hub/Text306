local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer

local HumFolder = Workspace:WaitForChild("Hum")
local activated = false -- Para que solo se active una vez

-- Función para encontrar el prompt D2
local function findD2Prompt()
	for _, obj in pairs(Workspace:GetDescendants()) do
		if obj:IsA("MeshPart") and obj.Name == "D2" then
			local prompt = obj:FindFirstChildOfClass("ProximityPrompt")
			if prompt then
				return prompt, obj
			end
		end
	end
	return nil, nil
end

-- Función para teletransportarse y activar prompt
local function teleportAndActivate(prompt, part)
	local char = player.Character or player.CharacterAdded:Wait()
	local root = char:WaitForChild("HumanoidRootPart")
	root.CFrame = part.CFrame + Vector3.new(0,3,0)
	task.wait(0.2)
	pcall(function()
		fireproximityprompt(prompt)
	end)
end

-- Chequeo inicial y eventos de HumFolder
local function checkMan7(model)
	if model.Name == "Man7" and model:GetAttribute("Done") == false and not activated then
		local prompt, part = findD2Prompt()
		if prompt and part then
			teleportAndActivate(prompt, part)
			print("Prompt D2 activado por Man7 con Done=false")
			activated = true

			-- Esperar hasta que Done sea true para resetear la activación
			model:GetAttributeChangedSignal("Done"):Connect(function()
				if model:GetAttribute("Done") == true then
					print("Man7 ahora tiene Done=true. Prompt puede activarse nuevamente si reaparece.")
					activated = false
				end
			end)
		end
	end
end

-- Revisar modelos que ya existen
for _, model in pairs(HumFolder:GetChildren()) do
	if model:IsA("Model") then
		checkMan7(model)
	end
end

-- Detectar nuevos modelos que aparezcan
HumFolder.ChildAdded:Connect(function(model)
	if model:IsA("Model") then
		task.wait(0.2) -- esperar a que se carguen atributos
		checkMan7(model)
	end
end)
