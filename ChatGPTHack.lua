-- ADMIN TOOLS + AIM ASSIST + STICKY AIM + TEAM CHECK + EXTRA TOOLS
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local Teams = game:GetService("Teams")
local LP = Players.LocalPlayer
local Mouse = LP:GetMouse()

-- ================= SETTINGS =================
local Settings = {
    ESP = true,
    ShowName = true,
    ShowDistance = true,
    ShowHealth = true,

    AimEnabled = false,
    AimKey = Enum.UserInputType.MouseButton2,
    AimKeyDown = false,
    AimIntensity = 0.25,
    StickyAim = false,
    TeamCheck = false,
    WallCheck = false,
    TargetPartName = "Head",

    WalkSpeed = 16,
    JumpPower = 50,
    Fly = false,
    Noclip = false,
    Gravity = workspace.Gravity,
    InfiniteJump = false,

    FOV = 200,
    FOVOpacity = 0.8,
    Color = Color3.fromRGB(255,0,0),
    FOVVisible = true,
    TriggerVisible = true,
}

local guiVisible = true
local WaitingForBind = false
local currentTarget = nil

-- ================= GUI =================
local gui = Instance.new("ScreenGui")
gui.Name = "AdminTools"
gui.ResetOnSpawn = false
gui.Parent = LP:WaitForChild("PlayerGui")

local panel = Instance.new("Frame", gui)
panel.Size = UDim2.new(0,400,0,700)
panel.Position = UDim2.new(0,50,0,200)
panel.BackgroundColor3 = Color3.fromRGB(25,25,25)
panel.BorderSizePixel = 0
Instance.new("UICorner", panel).CornerRadius = UDim.new(0,10)

-- Title
local title = Instance.new("TextLabel", panel)
title.Size = UDim2.new(1,0,0,35)
title.Position = UDim2.new(0,0,0,0)
title.BackgroundTransparency = 1
title.Text = "ADMIN TOOLS"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.SourceSansBold
title.TextScaled = true

-- Minimize button
local minimizeBtn = Instance.new("TextButton", panel)
minimizeBtn.Size = UDim2.new(0,30,0,30)
minimizeBtn.Position = UDim2.new(1,-35,0,2)
minimizeBtn.Text = "-"
minimizeBtn.Font = Enum.Font.SourceSansBold
minimizeBtn.TextScaled = true
minimizeBtn.BackgroundColor3 = Color3.fromRGB(80,80,80)
minimizeBtn.TextColor3 = Color3.new(1,1,1)
minimizeBtn.BorderSizePixel = 0

-- Make panel draggable
local dragging = false
local dragStart = Vector2.new()
local startPos = Vector2.new()

-- Start dragging when left mouse button is pressed on the title
title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = Vector2.new(panel.Position.X.Offset, panel.Position.Y.Offset)
    end
end)

-- Stop dragging when mouse button is released anywhere
UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- Update panel position while dragging
UIS.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(0, startPos.X + delta.X, 0, startPos.Y + delta.Y)
    end
end)

-- Content frame
local contentFrame = Instance.new("Frame", panel)
contentFrame.Size = UDim2.new(1,0,1,-35)
contentFrame.Position = UDim2.new(0,0,0,35)
contentFrame.BackgroundTransparency = 1

-- ================= UI HELPERS =================
local function makeToggle(text, y, default, cb)
    local b = Instance.new("TextButton", contentFrame)
    b.Size = UDim2.new(1,-20,0,30)
    b.Position = UDim2.new(0,10,0,y)
    b.BackgroundColor3 = default and Settings.Color or Color3.fromRGB(40,40,40)
    b.TextColor3 = Color3.new(1,1,1)
    b.Font = Enum.Font.SourceSansBold
    b.TextScaled = true
    b.BorderSizePixel = 0
    local state = default
    b.Text = text .. ": " .. (state and "ON" or "OFF")
    b.MouseButton1Click:Connect(function()
        state = not state
        b.Text = text .. ": " .. (state and "ON" or "OFF")
        b.BackgroundColor3 = state and Settings.Color or Color3.fromRGB(40,40,40)
        cb(state)
    end)
end

local function makeSlider(text, y, min, max, val, cb)
    local lbl = Instance.new("TextLabel", contentFrame)
    lbl.Size = UDim2.new(1,-20,0,20)
    lbl.Position = UDim2.new(0,10,0,y)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.new(1,1,1)
    lbl.Font = Enum.Font.SourceSansBold
    lbl.TextScaled = true
    lbl.Text = text..": "..val

    local bar = Instance.new("Frame", contentFrame)
    bar.Size = UDim2.new(1,-20,0,18)
    bar.Position = UDim2.new(0,10,0,y+22)
    bar.BackgroundColor3 = Color3.fromRGB(60,60,60)

    local fill = Instance.new("Frame", bar)
    fill.BackgroundColor3 = Settings.Color
    fill.Size = UDim2.new((val-min)/(max-min),0,1,0)

    local drag = false
    bar.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=true end end)
    bar.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end end)
    UIS.InputChanged:Connect(function(i)
        if drag and i.UserInputType==Enum.UserInputType.MouseMovement then
            local r = math.clamp((i.Position.X-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1)
            local v = min + (max-min)*r
            fill.Size = UDim2.new(r,0,1,0)
            lbl.Text = text..": "..string.format("%.2f",v)
            cb(v)
        end
    end)
end

-- ================= TOGGLES & SLIDERS =================
local yPos = 10
makeToggle("ESP", yPos, Settings.ESP, function(v) Settings.ESP=v end); yPos=yPos+35
makeToggle("Show Name", yPos, Settings.ShowName, function(v) Settings.ShowName=v end); yPos=yPos+35
makeToggle("Show Distance", yPos, Settings.ShowDistance, function(v) Settings.ShowDistance=v end); yPos=yPos+35
makeToggle("Show Health", yPos, Settings.ShowHealth, function(v) Settings.ShowHealth=v end); yPos=yPos+35
makeToggle("Aim Assist", yPos, Settings.AimEnabled, function(v) Settings.AimEnabled=v end); yPos=yPos+35
makeToggle("Sticky Aim", yPos, Settings.StickyAim, function(v) Settings.StickyAim=v end); yPos=yPos+35
makeToggle("Team Check", yPos, Settings.TeamCheck, function(v) Settings.TeamCheck=v end); yPos=yPos+35
makeToggle("Wall Check", yPos, Settings.WallCheck, function(v) Settings.WallCheck=v end); yPos=yPos+35
makeToggle("Infinite Jump", yPos, Settings.InfiniteJump, function(v) Settings.InfiniteJump=v end); yPos=yPos+35
makeToggle("Fly", yPos, Settings.Fly, function(v) Settings.Fly=v end); yPos=yPos+35
makeToggle("Noclip", yPos, Settings.Noclip, function(v) Settings.Noclip=v end); yPos=yPos+35

makeSlider("FOV Size", yPos, 50, 400, Settings.FOV, function(v) Settings.FOV=math.floor(v) end); yPos=yPos+50
makeSlider("Aim Intensity", yPos, 0.05, 1, Settings.AimIntensity, function(v) Settings.AimIntensity=v end); yPos=yPos+50
makeSlider("WalkSpeed", yPos, 16, 500, Settings.WalkSpeed, function(v)
    Settings.WalkSpeed=v
    if LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") then
        LP.Character:FindFirstChildOfClass("Humanoid").WalkSpeed=v
    end
end); yPos=yPos+50
makeSlider("JumpPower", yPos, 50, 500, Settings.JumpPower, function(v)
    Settings.JumpPower=v
    if LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") then
        LP.Character:FindFirstChildOfClass("Humanoid").JumpPower=v
    end
end); yPos=yPos+50
makeSlider("Gravity", yPos, 0, 500, workspace.Gravity, function(v)
    Settings.Gravity=v
    workspace.Gravity=v
end); yPos=yPos+50

-- Minimize
minimizeBtn.MouseButton1Click:Connect(function()
    if contentFrame.Visible then
        -- Minimize: hide content and shrink panel
        contentFrame.Visible = false
        panel.Size = UDim2.new(0,400,0,35) -- only title visible
    else
        -- Restore: show content and restore panel size
        contentFrame.Visible = true
        panel.Size = UDim2.new(0,400,0,700)
    end
end)


-- ================= FOV & TRIGGER DOT =================
local fov = Instance.new("Frame", gui)
fov.AnchorPoint = Vector2.new(0.5,0.5)
fov.BackgroundTransparency = 1
Instance.new("UICorner", fov).CornerRadius = UDim.new(1,0)
local fovStroke = Instance.new("UIStroke", fov)
fovStroke.Thickness = 2
fovStroke.Color = Settings.Color

local trigger = Instance.new("Frame", gui)
trigger.AnchorPoint = Vector2.new(0.5,0.5)
trigger.Size = UDim2.fromOffset(14,14)
trigger.BackgroundTransparency = 1
Instance.new("UICorner", trigger).CornerRadius = UDim.new(1,0)
local tStroke = Instance.new("UIStroke", trigger)
tStroke.Thickness = 2
tStroke.Color = Color3.fromRGB(0,255,0)

-- ================= ESP =================
local espCache = {}
local function clearESP(p)
    if espCache[p] then
        if espCache[p].Billboard then espCache[p].Billboard:Destroy() end
        if espCache[p].Highlight then espCache[p].Highlight:Destroy() end
        espCache[p] = nil
    end
end

local function applyESP(p)
    if p==LP or not p.Character then return end
    clearESP(p)
    local char = p.Character
    local head = char:FindFirstChild("Head")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not head or not hum then return end

    local bb = Instance.new("BillboardGui")
    bb.Adornee = head
    bb.Size = UDim2.new(0,200,0,60)
    bb.StudsOffset = Vector3.new(0,2.5,0)
    bb.AlwaysOnTop = true
    bb.Parent = gui

    local txt = Instance.new("TextLabel", bb)
    txt.Size = UDim2.fromScale(1,1)
    txt.BackgroundTransparency = 1
    txt.TextColor3 = Settings.Color
    txt.TextStrokeTransparency = 0
    txt.Font = Enum.Font.SourceSansBold
    txt.TextScaled = true

    local hl = Instance.new("Highlight", char)
    hl.FillTransparency = 1
    hl.OutlineColor = Settings.Color
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop

    espCache[p] = {Billboard=bb, Highlight=hl}

    RunService.RenderStepped:Connect(function()
        if not Settings.ESP or not char.Parent then
            bb.Enabled=false
            hl.Enabled=false
            return
        end
        local lines={}
        if Settings.ShowName then table.insert(lines,p.Name) end
        if Settings.ShowDistance then table.insert(lines,math.floor((Camera.CFrame.Position-head.Position).Magnitude).." studs") end
        if Settings.ShowHealth then table.insert(lines,math.floor((hum.Health/hum.MaxHealth*100)).."% HP") end
        txt.Text = table.concat(lines,"\n")
        bb.Enabled=true
        hl.Enabled=true
    end)
end

for _,p in ipairs(Players:GetPlayers()) do
    applyESP(p)
    p.CharacterAdded:Connect(function() task.wait(0.5) applyESP(p) end)
end
Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function() task.wait(0.5) applyESP(p) end)
end)
Players.PlayerRemoving:Connect(clearESP)

-- ================= AIM ASSIST =================
local function canSee(part)
    if not Settings.WallCheck then return true end
    local ray = workspace:Raycast(Camera.CFrame.Position, part.Position-Camera.CFrame.Position)
    return ray and ray.Instance:IsDescendantOf(part.Parent)
end

local function getTarget()
    local best,bestDist = nil,Settings.FOV
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP and p.Character then
            if Settings.TeamCheck and p.Team==LP.Team then continue end
            local part=p.Character:FindFirstChild(Settings.TargetPartName)
            local hum=p.Character:FindFirstChildOfClass("Humanoid")
            if part and hum and hum.Health>0 and canSee(part) then
                local pos,onScreen=Camera:WorldToViewportPoint(part.Position)
                if onScreen then
                    local d=(Vector2.new(pos.X,pos.Y)-Vector2.new(Mouse.X,Mouse.Y)).Magnitude
                    if d<bestDist then bestDist,best=d,part end
                end
            end
        end
    end
    return best
end

-- ================= MAIN LOOP =================
local flyVelocity
RunService.RenderStepped:Connect(function()
    local x,y = Mouse.X,Mouse.Y

    -- FOV circle
    fov.Visible=Settings.FOVVisible
    fov.Position=UDim2.fromOffset(x,y)
    fov.Size=UDim2.fromOffset(Settings.FOV*2,Settings.FOV*2)
    fovStroke.Transparency=1-Settings.FOVOpacity

    -- Trigger dot
    trigger.Visible=Settings.TriggerVisible
    trigger.Position=UDim2.fromOffset(x,y)

    -- Aim Assist
    if Settings.AimEnabled and Settings.AimKeyDown then
        if not Settings.StickyAim then
            currentTarget=getTarget()
        else
            if not currentTarget or not currentTarget.Parent then
                currentTarget=getTarget()
            end
        end
        if currentTarget then
            Camera.CFrame = Camera.CFrame:Lerp(
                CFrame.new(Camera.CFrame.Position,currentTarget.Position),
                Settings.AimIntensity
            )
        end
    else
        currentTarget=nil
    end

    -- Fly
    if Settings.Fly and guiVisible and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
        local HRP=LP.Character.HumanoidRootPart
        local Hum=LP.Character:FindFirstChildOfClass("Humanoid")
        if not flyVelocity then
            flyVelocity=Instance.new("BodyVelocity")
            flyVelocity.Name="FlyVelocity"
            flyVelocity.MaxForce=Vector3.new(1e5,1e5,1e5)
            flyVelocity.Velocity=Vector3.new(0,0,0)
            flyVelocity.Parent=HRP
            Hum.PlatformStand=true
        end

        local direction=Vector3.new()
        if UIS:IsKeyDown(Enum.KeyCode.W) then direction+=Camera.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then direction-=Camera.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then direction-=Camera.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then direction+=Camera.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then direction+=Vector3.new(0,1,0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then direction-=Vector3.new(0,1,0) end

        if direction.Magnitude>0 then
            flyVelocity.Velocity=direction.Unit*50
        else
            flyVelocity.Velocity=Vector3.new(0,0,0)
        end
    else
        if flyVelocity then
            flyVelocity:Destroy()
            flyVelocity=nil
            if LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") then
                LP.Character:FindFirstChildOfClass("Humanoid").PlatformStand=false
            end
        end
    end

    -- Noclip
    if Settings.Noclip and LP.Character then
        for _,part in pairs(LP.Character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide=false end
        end
    end
end)

-- Infinite Jump
UIS.InputBegan:Connect(function(input,gp)
    if gp then return end
    if Settings.InfiniteJump and input.KeyCode==Enum.KeyCode.Space and LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") then
        LP.Character:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- Aim key input
UIS.InputBegan:Connect(function(input,gp)
    if gp then return end
    if WaitingForBind then
        Settings.AimKey=input.KeyCode~=Enum.KeyCode.Unknown and input.KeyCode or input.UserInputType
        WaitingForBind=false
        return
    end
    if input.KeyCode==Settings.AimKey or input.UserInputType==Settings.AimKey then
        Settings.AimKeyDown=true
    end
end)
UIS.InputEnded:Connect(function(input)
    if input.KeyCode==Settings.AimKey or input.UserInputType==Settings.AimKey then
        Settings.AimKeyDown=false
    end
end)

-- ================= AIM KEYBIND BUTTON =================
local aimBindBtn = Instance.new("TextButton", contentFrame) -- make sure this is inside your contentFrame
aimBindBtn.Size = UDim2.new(1,-20,0,30)
aimBindBtn.Position = UDim2.new(0,10,0,yPos)
aimBindBtn.BackgroundColor3 = Color3.fromRGB(40,40,40)
aimBindBtn.TextColor3 = Color3.new(1,1,1)
aimBindBtn.Font = Enum.Font.SourceSansBold
aimBindBtn.TextScaled = true
aimBindBtn.BorderSizePixel = 0

local function keyName()
    return Settings.AimKey.Name or tostring(Settings.AimKey)
end
aimBindBtn.Text = "Aim Key: "..keyName()

aimBindBtn.MouseButton1Click:Connect(function()
    WaitingForBind = true
    aimBindBtn.Text = "Press a key..."
end)

UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if WaitingForBind then
        Settings.AimKey = input.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode or input.UserInputType
        aimBindBtn.Text = "Aim Key: "..keyName()
        WaitingForBind = false
    end

    if input.KeyCode == Settings.AimKey or input.UserInputType == Settings.AimKey then
        Settings.AimKeyDown = true
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.KeyCode == Settings.AimKey or input.UserInputType == Settings.AimKey then
        Settings.AimKeyDown = false
    end
end)

-- Toggle GUI visibility with RightShift
UIS.InputBegan:Connect(function(input,gp)
    if gp then return end
    if input.KeyCode==Enum.KeyCode.RightShift then
        guiVisible=not guiVisible
        panel.Visible=guiVisible
    end
end)
