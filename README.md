-- LocalScript dans StarterPlayer > StarterPlayerScripts
local Players = game:GetService("Players")
local joueur = Players.LocalPlayer

local STYLES = {
	{ nom = "Normal" },
	{ nom = "Feu",   couleur = Color3.fromRGB(255, 90, 20),   contour = Color3.fromRGB(255, 220, 80) },
	{ nom = "Glace", couleur = Color3.fromRGB(110, 200, 255), contour = Color3.fromRGB(255, 255, 255) },
	{ nom = "Ombre", couleur = Color3.fromRGB(25, 10, 45),    contour = Color3.fromRGB(150, 60, 255) },
}

local styleActuel = STYLES[1]
local effets = {}

local function appliquer(personnage)
	for _, effet in effets do
		effet:Destroy()
	end
	table.clear(effets)

	if not personnage or not styleActuel.couleur then
		return
	end

	local surbrillance = Instance.new("Highlight")
	surbrillance.FillColor = styleActuel.couleur
	surbrillance.FillTransparency = 0.4
	surbrillance.OutlineColor = styleActuel.contour
	surbrillance.DepthMode = Enum.HighlightDepthMode.Occluded
	surbrillance.Parent = personnage
	table.insert(effets, surbrillance)

	local racine = personnage:WaitForChild("HumanoidRootPart", 5)
	if racine and surbrillance.Parent then
		local particules = Instance.new("ParticleEmitter")
		particules.Color = ColorSequence.new(styleActuel.couleur, styleActuel.contour)
		particules.Rate = 15
		particules.Lifetime = NumberRange.new(0.5, 1)
		particules.Parent = racine
		table.insert(effets, particules)
	end
end

-- Menu
local gui = Instance.new("ScreenGui")
gui.Name = "MenuStyles"
gui.ResetOnSpawn = false
gui.Parent = joueur:WaitForChild("PlayerGui")

local cadre = Instance.new("Frame")
cadre.AnchorPoint = Vector2.new(0, 0.5)
cadre.Position = UDim2.new(0, 12, 0.5, 0)
cadre.Size = UDim2.fromOffset(140, #STYLES * 44)
cadre.BackgroundTransparency = 1
cadre.Parent = gui

local liste = Instance.new("UIListLayout")
liste.Padding = UDim.new(0, 6)
liste.SortOrder = Enum.SortOrder.LayoutOrder
liste.Parent = cadre

for ordre, style in STYLES do
	local bouton = Instance.new("TextButton")
	bouton.LayoutOrder = ordre
	bouton.Size = UDim2.new(1, 0, 0, 38)
	bouton.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
	bouton.TextColor3 = style.contour or Color3.new(1, 1, 1)
	bouton.Font = Enum.Font.GothamBold
	bouton.TextSize = 16
	bouton.Text = style.nom
	bouton.Parent = cadre

	local coins = Instance.new("UICorner")
	coins.Parent = bouton

	bouton.Activated:Connect(function()
		styleActuel = style
		appliquer(joueur.Character)
	end)
end

joueur.CharacterAdded:Connect(appliquer)
