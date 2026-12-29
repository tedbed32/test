--[[ Anime Pixel Legends — v2 (keyless, injection durcie) ]]

print("[APL] v2 chargé — si tu lis ça, l'exécution a fonctionné")

local Players = game:GetService("Players")
local RS      = game:GetService("ReplicatedStorage")
local WS      = game:GetService("Workspace")
local UIS     = game:GetService("UserInputService")
local VU      = game:GetService("VirtualUser")
local LP      = Players.LocalPlayer

local CFG = { attackRange = 70, collectRange = 90, tpRange = 400, tick = 0.15, attackCd = 0.4 }
local State = { attack = false, collect = false, tp = false, summon = false, esp = false }

-----------------------------------------------------------------
-- Parent sûr pour l'interface
-----------------------------------------------------------------
local function safeParent()
    local ok, h = pcall(function() return gethui and gethui() end)
    if ok and h then return h end
    local ok2, c = pcall(function() return game:GetService("CoreGui") end)
    if ok2 and c then
        local probe = Instance.new("Folder")
        if pcall(function() probe.Parent = c end) then
            probe:Destroy()
            return c
        end
        probe:Destroy()
    end
    return LP:WaitForChild("PlayerGui")
end

-----------------------------------------------------------------
-- Utilitaires
-----------------------------------------------------------------
local function getHum()
    local c = LP.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

LP.Idled:Connect(function()
    VU:CaptureController()
    VU:ClickButton2(Vector2.new())
end)

UIS.JumpRequest:Connect(function()
    local h = getHum()
    if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

-----------------------------------------------------------------
-- Scan des remotes
-----------------------------------------------------------------
local atkRemotes, summonRemotes = {}, {}
pcall(function()
    for _, d in ipairs(RS:GetDescendants()) do
        if d:IsA("RemoteEvent") then
            local n = d.Name:lower()
            if n:find("attack") or n:find("hit") or n:find("tap")
            or n:find("damage") or n:find("skill") or n:find("ult") then
                table.insert(atkRemotes, d)
            end
            if n:find("summon") or n:find("roll") then
                table.insert(summonRemotes, d)
            end
        end
    end
end)
print(("[APL] %d remotes combat / %d summon"):format(#atkRemotes, #summonRemotes))

-----------------------------------------------------------------
-- Cibles
-----------------------------------------------------------------
local cache, lastScan = {}, 0
local function scanTargets()
    if os.clock() - lastScan < 0.5 then return cache end
    lastScan = os.clock()
    cache = {}
    local char = LP.Character
    if not char or not char.PrimaryPart then return cache end
    local origin = char.PrimaryPart.Position
    for _, m in ipairs(WS:GetDescendants()) do
        if m:IsA("Model") and not Players:GetPlayerFromCharacter(m) then
            local hum  = m:FindFirstChildOfClass("Humanoid")
            local root = m.PrimaryPart or m:FindFirstChild("HumanoidRootPart")
            if hum and root and hum.Health > 0 then
                local d = (root.Position - origin).Magnitude
                if d <= CFG.attackRange then
                    table.insert(cache, { dist = d, root = root })
                end
            end
        end
    end
    table.sort(cache, function(a, b) return a.dist < b.dist end)
    return cache
end

-----------------------------------------------------------------
-- Actions
-----------------------------------------------------------------
local lastAtk = 0
local function stepAttack()
    local t   = scanTargets()[1]
    local hum = getHum()
    if not t or not hum then return end
    hum:MoveTo(t.root.Position)
    if os.clock() - lastAtk > CFG.attackCd then
        lastAtk = os.clock()
        for _, r in ipairs(atkRemotes) do pcall(function() r:FireServer() end) end
    end
end

local function stepCollect()
    local char = LP.Character
    if not char or not char.PrimaryPart then return end
    local pos = char.PrimaryPart.Position
    for _, d in ipairs(WS:GetDescendants()) do
        local p = d.Parent
        if p and p:IsA("BasePart") then
            local near = (p.Position - pos).Magnitude <= CFG.collectRange
            if near and d:IsA("ProximityPrompt") and d.Enabled then
                if fireproximityprompt then pcall(fireproximityprompt, d) end
            elseif near and d:IsA("ClickDetector") then
                if fireclickdetector then pcall(fireclickdetector, d) end
            end
        end
    end
end

local function stepTP()
    local char = LP.Character
    if not char or not char.PrimaryPart then return end
    local pos, best, bd = char.PrimaryPart.Position, nil, nil
    for _, d in ipairs(WS:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled then
            local p = d.Parent
            if p and p:IsA("BasePart") then
                local dist = (p.Position - pos).Magnitude
                if dist <= CFG.tpRange and (not bd or dist < bd) then best, bd = p, dist end
            end
        end
    end
    if best then char:PivotTo(CFrame.new(best.Position + Vector3.new(0, 3, 0))) end
end

local function stepSummon()
    for _, r in ipairs(summonRemotes) do pcall(function() r:FireServer() end) end
end

-----------------------------------------------------------------
-- ESP
-----------------------------------------------------------------
local espRoot = Instance.new("Folder")
espRoot.Name = "APL_ESP"
espRoot.Parent = safeParent()
local tracked = {}

local function stepESP()
    for _, m in ipairs(WS:GetDescendants()) do
        if m:IsA("Model") and not Players:GetPlayerFromCharacter(m) then
            local hum = m:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 and not tracked[m] then
                local hl = Instance.new("Highlight")
                hl.FillColor = Color3.fromRGB(255, 60, 60)
                hl.OutlineColor = Color3.new(1, 1, 1)
                hl.FillTransparency = 0.6
                hl.Adornee = m
                hl.Parent = espRoot
                tracked[m] = hl
            end
        end
    end
    for m, hl in pairs(tracked) do
        if not m.Parent then hl:Destroy() tracked[m] = nil end
    end
end

-----------------------------------------------------------------
-- Interface
-----------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "APL_Inject"
gui.ResetOnSpawn = false
gui.Parent = safeParent()

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 240, 0, 340)
frame.Position = UDim2.new(0, 20, 0.5, -170)
frame.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
frame.BorderSizePixel = 0
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 32)
title.BackgroundColor3 = Color3.fromRGB(34, 34, 44)
title.BorderSizePixel = 0
title.Text = "  ANIME PIXEL LEGENDS"
title.TextColor3 = Color3.fromRGB(120, 255, 170)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 6)
list.Parent = frame

local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 42)
pad.PaddingLeft = UDim.new(0, 8)
pad.PaddingRight = UDim.new(0, 8)
pad.Parent = frame

local function addButton(label, cb, col)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 30)
    b.BackgroundColor3 = col or Color3.fromRGB(40, 40, 50)
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 12
    b.TextColor3 = Color3.fromRGB(200, 200, 210)
    b.Text = label
    b.Parent = frame
    b.MouseButton1Click:Connect(cb)
    return b
end

local function addToggle(label, key)
    local b = addButton(label .. " : OFF", function()
        State[key] = not State[key]
        b.Text = label .. (State[key] and " : ON" or " : OFF")
        b.BackgroundColor3 = State[key] and Color3.fromRGB(30, 120, 70) or Color3.fromRGB(40, 40, 50)
    end)
end

addToggle("Attaque auto", "attack")
addToggle("Collecte auto", "collect")
addToggle("TP collecte", "tp")
addToggle("Invocation auto", "summon")
addToggle("ESP", "esp")
addButton("DÉCHARGER", function() gui:Destroy() espRoot:Destroy() end, Color3.fromRGB(120, 35, 35))

local dragging, dragStart, startPos
frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging, dragStart, startPos = true, input.Position, frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
frame.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)

-----------------------------------------------------------------
-- Boucle
-----------------------------------------------------------------
task.spawn(function()
    while gui.Parent do
        pcall(function()
            if State.attack  then stepAttack()  end
            if State.collect then stepCollect() end
            if State.tp      then stepTP()      end
            if State.esp     then stepESP()     end
        end)
        task.wait(CFG.tick)
    end
end)

task.spawn(function()
    while gui.Parent do
        if State.summon then pcall(stepSummon) end
        task.wait(2)
    end
end)
