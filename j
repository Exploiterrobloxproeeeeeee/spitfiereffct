local player = game:GetService("Players").LocalPlayer
local debris = workspace:WaitForChild("Debris")
local itemsFolder = workspace:WaitForChild("Items")

-- CONFIG
local TARGET_MODEL_NAME = "FireOfHell_Hell"
local megaWidth = 0.02
local trailLifetime = 0.722
local detectionRange = 2.7 -- Max distance between Arm and UZI / Arm and Trail

-- COLOR CONFIG
local darkPurple = Color3.fromRGB(255, 255, 255) 
local darkWhite = Color3.fromRGB(244, 244, 0)

-- Helper to get the specific model
local function getTargetModel()
    return workspace:FindFirstChild(TARGET_MODEL_NAME)
end

-- Helper to get the Left Arm
local function getLeftArm()
    local model = getTargetModel()
    return model and model:FindFirstChild("Left Arm")
end

-- Check if any UZI in Workspace.Items is near the Left Arm
local function isUziNearArm()
    local arm = getLeftArm()
    if not arm then return false end

    for _, item in pairs(itemsFolder:GetChildren()) do
        if item.Name == "SPAS-12" then
            -- Works if UZI is a Part or a Model
            local uziPos = item:IsA("Model") and item:GetPivot().Position or item.Position
            if (uziPos - arm.Position).Magnitude <= detectionRange then
                return true
            end
        end
    end
    return false
end

local function applyMuzzle()
    if not isUziNearArm() then return end
    
    local model = getTargetModel()
    if model then
        for _, p in pairs(model:GetDescendants()) do
            if p.Name == "Muzzle" and p:IsA("BasePart") then
                p.Color = darkPurple
                p.Material = Enum.Material.Neon
            end
        end
    end
end

local function handleTrail(obj)
    if not obj:IsA("Trail") then return end
    
    local arm = getLeftArm()
    if not arm then return end

    -- Only proceed if the Trail's parent is near the arm 
    -- AND there is an UZI near the arm
    local projectile = obj.Parent
    if projectile:IsA("BasePart") then
        local distToArm = (projectile.Position - arm.Position).Magnitude
        
        if distToArm <= detectionRange and isUziNearArm() then 
            pcall(function()
                -- Delay to ensure we don't fight with the internal engine
                task.delay(0.01, function() 
                    if obj and obj.Parent then
                        obj.Parent = workspace 
                        debris:AddItem(obj, 2)
                    end
                end)

                -- Visuals
                obj.WidthScale = NumberSequence.new(megaWidth)
                obj.Lifetime = trailLifetime
                obj.LightEmission = 0.8 
                obj.FaceCamera = true
                
                obj.Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(1, 1)
                })
                
                obj.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, darkPurple),
                    ColorSequenceKeypoint.new(1, darkWhite)
                })
            end)
        end
    end
end

-- Listen for new trails
debris.DescendantAdded:Connect(handleTrail)

-- Muzzle Glow Loop
task.spawn(function()
    while true do 
        applyMuzzle() 
        task.wait(0.1)
    end
end)
