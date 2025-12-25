--// SETTINGS
local HitboxSize = 15        -- chỉnh độ lớn hitbox (số)
local HitboxTransparency = 0.7
local HitboxMaterial = Enum.Material.Neon
local HitboxColor = Color3.fromRGB(255, 0, 0)

--// SERVICES
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

--// TOGGLES
local HitboxEnabled = false
local Aimlockrbl = false
local LockedTarget = nil

--// HITBOX FUNCTION
local function ApplyHitbox(player)
    if player ~= LocalPlayer and player.Character then
        local hrp = player.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.Size = Vector3.new(HitboxSize, HitboxSize, HitboxSize)
            hrp.Transparency = HitboxTransparency
            hrp.Material = HitboxMaterial
            hrp.Color = HitboxColor
            hrp.CanCollide = false
        end
    end
end

local function ResetHitbox(player)
    if player.Character then
        local hrp = player.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.Size = Vector3.new(2, 2, 1)
            hrp.Transparency = 1
            hrp.Material = Enum.Material.Plastic
        end
    end
end

--// TOGGLE HITBOX
local function ToggleHitbox()
    HitboxEnabled = not HitboxEnabled
    for _, plr in pairs(Players:GetPlayers()) do
        if HitboxEnabled then
            ApplyHitbox(plr)
        else
            ResetHitbox(plr)
        end
    end
end

--// AIMLOCK TARGET
local function GetClosestPlayer()
    local closest = nil
    local shortestDistance = math.huge

    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local pos, onscreen = Camera:WorldToViewportPoint(plr.Character.HumanoidRootPart.Position)
            if onscreen then
                local dist = (Vector2.new(pos.X, pos.Y) - UIS:GetMouseLocation()).Magnitude
                if dist < shortestDistance then
                    shortestDistance = dist
                    closest = plr
                end
            end
        end
    end
    return closest
end

--// AIMLOCK LOOP
RunService.RenderStepped:Connect(function()
    if Aimlockrbl and LockedTarget and LockedTarget.Character then
        local hrp = LockedTarget.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, hrp.Position)
        end
    end
end)

--// FASTKEYS
UIS.InputBegan:Connect(function(input, gpe)
    if gpe then return end

    -- H bật / tắt AIMLOCK
    if input.KeyCode == Enum.KeyCode.H then
        Aimlockrbl = not Aimlockrbl
        if Aimlockrbl then
            LockedTarget = GetClosestPlayer()
        else
            LockedTarget = nil
        end
        warn("Aimlock:", Aimlockrbl)
    end

    -- J bật / tắt HITBOX (có thể đổi phím)
    if input.KeyCode == Enum.KeyCode.J then
        ToggleHitbox()
        warn("Hitbox:", HitboxEnabled)
    end
end)