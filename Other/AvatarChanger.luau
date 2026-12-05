
local Players = game:GetService("Players")

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local LocalPlayer
do
    local t0 = tick()
    while not LocalPlayer and tick() - t0 < 60 do
        LocalPlayer = Players.LocalPlayer
        if not LocalPlayer then task.wait(0.1) end
    end
end
if not LocalPlayer then return end

local TARGET_NAME      = "haz3mn"
local CLEAR_EXISTING   = true
local DEBUG_NOTIFY     = false

local ANIM = {
    idle1 = "122257458498464", idle2 = "102357151005774",
    walk  = "122150855457006", run   = "82598234841035",
    jump  = "75290611992385",  climb = "88763136693023",
    fall  = "98600215928904",
}

local COMMON_ATTS = {
    "HatAttachment", "HairAttachment", "FaceFrontAttachment", "FaceCenterAttachment",
    "NeckAttachment", "ShoulderAttachment", "LeftCollarAttachment", "RightCollarAttachment",
    "BodyFrontAttachment", "BodyBackAttachment", "WaistCenterAttachment",
    "BodyFrontCenterAttachment", "BodyBackCenterAttachment", "WaistBackAttachment",
}

local function toAsset(id)
    local m = tostring(id):match("%d+")
    return m and ("rbxassetid://" .. m) or id
end

-- 🆕 is target local player?
local function isLocalTheTarget()
    local clean = TARGET_NAME:gsub("^@", ""):lower()
    local myName = (LocalPlayer.Name or ""):lower()
    local myDisp = (LocalPlayer.DisplayName or ""):lower()
    return myName == clean or myDisp == clean
end

local resolvedId
local function resolveTarget()
    if resolvedId then return resolvedId end
    local ok, id = pcall(Players.GetUserIdFromNameAsync, Players, TARGET_NAME:gsub("^@", ""))
    if ok and id then resolvedId = id end
    return resolvedId
end

local function findLiveTarget()
    local clean = TARGET_NAME:gsub("^@", ""):lower()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and (p.Name:lower() == clean or p.DisplayName:lower() == clean) then
            return p
        end
    end
    return nil
end

local function getSource()
    local live = findLiveTarget()
    if live and live.Character then
        return live.Character, true
    end
    local id = resolveTarget()
    if id then
        local ok, model = pcall(Players.GetCharacterAppearanceAsync, Players, id)
        if ok and model then
            return model, false
        end
    end
    return nil, false
end

local function clearMine(char)
    if not CLEAR_EXISTING then return end
    for _, c in ipairs(char:GetChildren()) do
        if c:IsA("Accessory") or c:IsA("Hat") then
            pcall(function() c:Destroy() end)
        end
    end
end

local function weldAcc(acc, myChar, stackIdx)
    local handle = acc:FindFirstChild("Handle")
    if not handle or not handle:IsA("BasePart") then return false end

    local srcAtt
    for _, c in ipairs(handle:GetChildren()) do
        if c:IsA("Attachment") then srcAtt = c; break end
    end

    local hum   = myChar:FindFirstChildOfClass("Humanoid")
    local isR6  = hum and hum.RigType == Enum.HumanoidRigType.R6
    local head  = myChar:FindFirstChild("Head")
    local torso = myChar:FindFirstChild("Torso") or myChar:FindFirstChild("UpperTorso")

    local tPart, tAtt

    if srcAtt then
        for _, d in ipairs(myChar:GetDescendants()) do
            if d:IsA("Attachment") and d.Name == srcAtt.Name
               and d.Parent and d.Parent:IsA("BasePart")
               and d.Parent.Parent == myChar then
                tPart = d.Parent; tAtt = d; break
            end
        end
    end

    if not tPart and not isR6 then
        for _, name in ipairs(COMMON_ATTS) do
            for _, d in ipairs(myChar:GetDescendants()) do
                if d:IsA("Attachment") and d.Name == name
                   and d.Parent and d.Parent:IsA("BasePart")
                   and d.Parent.Parent == myChar then
                    tPart = d.Parent; tAtt = d; break
                end
            end
            if tPart then break end
        end
    end

    if not tPart then
        tPart = head or torso
    end
    if not tPart then return false end

    for _, c in ipairs(handle:GetChildren()) do
        if c:IsA("Weld") or c:IsA("Motor6D") or c:IsA("ManualWeld") then
            pcall(function() c:Destroy() end)
        end
    end

    local w = Instance.new("Weld")
    w.Part0 = tPart
    w.Part1 = handle
    if tAtt and srcAtt then
        w.C0 = tAtt.CFrame
        w.C1 = srcAtt.CFrame
    else
        w.C0 = CFrame.new(0, 1.2 + (stackIdx or 0) * 0.35, 0)
        w.C1 = CFrame.new()
    end
    w.Parent = tPart

    for _, d in ipairs(acc:GetDescendants()) do
        if d:IsA("BasePart") then
            d.CanCollide = false
            d.Massless = true
        end
    end

    acc.Parent = myChar
    return true
end

local function copyFrom(src)
    local myChar = LocalPlayer.Character
    if not myChar then return 0 end
    local hum = myChar:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return 0 end

    clearMine(myChar)

    local copied, idx = 0, 0
    for _, c in ipairs(src:GetChildren()) do
        if c:IsA("Accessory") or c:IsA("Hat") then
            local clone = c:Clone()
            if weldAcc(clone, myChar, idx) then
                idx += 1
                copied += 1
            else
                pcall(function() clone:Destroy() end)
            end
        end
    end

    for _, cls in ipairs({"Shirt", "Pants", "ShirtGraphic"}) do
        local s = src:FindFirstChildOfClass(cls)
        if s then
            for _, c in ipairs(myChar:GetChildren()) do
                if c.ClassName == cls then pcall(function() c:Destroy() end) end
            end
            pcall(function() s:Clone().Parent = myChar end)
        end
    end

    local sbc = src:FindFirstChildOfClass("BodyColors")
    if sbc then
        local bc = myChar:FindFirstChildOfClass("BodyColors") or Instance.new("BodyColors")
        bc.Parent = myChar
        pcall(function()
            bc.HeadColor3     = sbc.HeadColor3
            bc.TorsoColor3    = sbc.TorsoColor3
            bc.LeftArmColor3  = sbc.LeftArmColor3
            bc.RightArmColor3 = sbc.RightArmColor3
            bc.LeftLegColor3  = sbc.LeftLegColor3
            bc.RightLegColor3 = sbc.RightLegColor3
        end)
    end

    return copied
end

local function applyAnims(char)
    local animate = char:FindFirstChild("Animate")
    if not animate then return end

    local function applyId(id, name, sub)
        if not id then return end
        local node = animate:FindFirstChild(name)
            or animate:FindFirstChild(name:sub(1,1):upper()..name:sub(2))
            or animate:FindFirstChild(name:lower())
        if not node then return end
        if sub then
            local s = node:FindFirstChild(sub)
            if s then s.AnimationId = toAsset(id) end
        else
            for _, c in pairs(node:GetChildren()) do
                if c:IsA("Animation") then c.AnimationId = toAsset(id) end
            end
        end
    end

    animate.Disabled = true
    applyId(ANIM.idle1, "idle", "Animation1")
    applyId(ANIM.idle2, "idle", "Animation2")
    applyId(ANIM.run,   "run")
    applyId(ANIM.walk,  "walk")
    applyId(ANIM.jump,  "jump")
    applyId(ANIM.fall,  "fall")
    applyId(ANIM.climb, "climb")

    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        for _, t in pairs(hum:GetPlayingAnimationTracks()) do
            pcall(function() t:Stop(0) end)
        end
    end
    animate.Disabled = false
end

local applying = false
local function run()
    if applying then return end
    applying = true

    local char = LocalPlayer.Character
    local hum  = char and char:FindFirstChildOfClass("Humanoid")

    if not char or not hum then
        local t0 = tick()
        repeat
            task.wait(0.2)
            char = LocalPlayer.Character
            hum  = char and char:FindFirstChildOfClass("Humanoid")
        until (char and hum and hum.Health > 0) or tick() - t0 > 15
    end

    if not char or not hum then
        applying = false
        return
    end

    local t0 = tick()
    while hum.Health <= 0 and tick() - t0 < 10 do
        task.wait(0.1)
        if LocalPlayer.Character ~= char then
            applying = false
            return
        end
    end
    if LocalPlayer.Character ~= char then
        applying = false
        return
    end

    char:WaitForChild("Animate", 5)
    char:WaitForChild("Head", 5)

    -- 🆕 if I AM the target -> skip accessory copy, apply anims only
    local selfIsTarget = isLocalTheTarget()
    local copied = 0
    local src

    if not selfIsTarget then
        local isLive
        src, isLive = getSource()

        if src then
            local ok, n = pcall(copyFrom, src)
            if ok and type(n) == "number" then copied = n end
            if not isLive then pcall(function() src:Destroy() end) end
        end
    end

    task.wait(0.3)
    if LocalPlayer.Character == char and hum.Parent and hum.Health > 0 then
        pcall(applyAnims, char)
    end

    if DEBUG_NOTIFY then
        local msg
        if selfIsTarget then
            msg = "You are the target — anims only (no copy)"
        elseif not src then
            msg = "Target '" .. TARGET_NAME .. "' not found"
        else
            msg = "Copied " .. tostring(copied) .. " accessories + animations"
        end
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "Cosmetics", Text = msg, Duration = 5
            })
        end)
    end

    applying = false
end

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(2)
    run()
end)

Players.PlayerAdded:Connect(function(plr)
    if plr == LocalPlayer then return end
    local clean = TARGET_NAME:gsub("^@", ""):lower()
    if plr.Name:lower() == clean or plr.DisplayName:lower() == clean then
        task.delay(3, run)
    end
end)

task.spawn(function()
    task.wait(1)
    run()
end)
