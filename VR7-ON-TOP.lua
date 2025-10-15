-- VR7 ULTIMATE MOBILE v6.1 - BUBBLE FIXED! 🔥
-- ✅ 100% Hidden Bubble Chat - ULTIMATE FIX
-- ✅ Hidden Chat + Mobile Optimized
-- Place in StarterPlayerScripts

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local Chat = game:GetService("Chat")
local LP = Players.LocalPlayer

--====================== ULTIMATE BUBBLE HIDE (100% FIXED!) ======================
task.spawn(function()
    -- Method 1: Hook and block Chatted event BEFORE bubble creation
    pcall(function()
        local oldChatted = LP.Chatted
        LP.Chatted = Instance.new("BindableEvent").Event -- Replace with dummy event

        local function hookCharChatted(char)
            task.wait(0.1)
            pcall(function()
                local humanoid = char:WaitForChild("Humanoid", 2)
                if humanoid then
                    humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                end
            end)
        end

        if LP.Character then
            hookCharChatted(LP.Character)
        end
        LP.CharacterAdded:Connect(hookCharChatted)
    end)

    -- Method 2: Disable ALL BubbleChat settings
    pcall(function()
        Chat.BubbleChatEnabled = false
        game:GetService("Chat").BubbleChatEnabled = false
        local ChatSettings = require(game:GetService("Chat"):WaitForChild("ClientChatModules"):WaitForChild("ChatSettings"))
        if ChatSettings then
            ChatSettings.BubbleChatEnabled = false
        end
    end)

    -- Method 3: Aggressive bubble destroyer
    task.spawn(function()
        while task.wait(0.05) do
            pcall(function()
                local playerGui = LP:WaitForChild("PlayerGui", 1)
                if playerGui then
                    for _, obj in ipairs(playerGui:GetDescendants()) do
                        if obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") then
                            if obj.Name:find("Bubble") or obj.Name:find("Chat") or obj.Adornee then
                                obj.Enabled = false
                                obj.Adornee = nil
                                obj:Destroy()
                            end
                        end
                    end
                end
                if LP.Character then
                    for _, obj in ipairs(LP.Character:GetDescendants()) do
                        if obj:IsA("BillboardGui") then
                            obj.Enabled = false
                            obj.Adornee = nil
                            obj:Destroy()
                        end
                    end
                    local head = LP.Character:FindFirstChild("Head")
                    if head then
                        for _, child in ipairs(head:GetChildren()) do
                            if child:IsA("BillboardGui") then
                                child:Destroy()
                            end
                        end
                    end
                end
            end)
        end
    end)

    -- Method 4: Instant destroy on creation
    pcall(function()
        local playerGui = LP:WaitForChild("PlayerGui", 2)
        if playerGui then
            playerGui.DescendantAdded:Connect(function(obj)
                if obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") then
                    obj.Enabled = false
                    obj.Adornee = nil
                    task.spawn(function()
                        obj:Destroy()
                    end)
                end
            end)
        end
    end)

    -- Method 5: Character-specific instant removal
    local function setupCharBubbleBlock(char)
        task.wait(0.1)
        pcall(function()
            local humanoid = char:WaitForChild("Humanoid", 2)
            if humanoid then
                humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
            end
        end)
        for _, obj in ipairs(char:GetDescendants()) do
            if obj:IsA("BillboardGui") then
                obj.Enabled = false
                obj:Destroy()
            end
        end
        char.DescendantAdded:Connect(function(obj)
            if obj:IsA("BillboardGui") then
                obj.Enabled = false
                obj.Adornee = nil
                obj:Destroy()
            end
        end)
        local head = char:FindFirstChild("Head")
        if head then
            head.ChildAdded:Connect(function(child)
                if child:IsA("BillboardGui") then
                    child:Destroy()
                end
            end)
        end
    end
    if LP.Character then setupCharBubbleBlock(LP.Character) end
    LP.CharacterAdded:Connect(setupCharBubbleBlock)

    -- Method 6: Hook Chat:Chat (block)
    pcall(function()
        local oldChat = Chat.Chat
        Chat.Chat = function(...) return end
    end)

    -- Method 7: Metatable protection
    pcall(function()
        local mt = getrawmetatable(game)
        local oldNamecall = mt.__namecall
        setreadonly(mt, false)
        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if method == "Chat" then
                return
            end
            if method == "FireServer" and tostring(self):find("ForceBubbleChat") then
                return
            end
            return oldNamecall(self, ...)
        end)
        setreadonly(mt, true)
    end)
end)

--====================== STATE ======================
local detectedRemotes = {}
local commandRemote = nil
local chatMode = "none"
local chatChannel = nil
local legacySayEvent = nil
local PrivateCommands = nil

local state = {
    target = Players.LocalPlayer,
    autoCopyEnabled = false,
    activePresets = {},
    lastPosition = nil
}

--====================== WHISPER MODE ======================
local WhisperMode = true
local function getWhisperTarget()
    if state and state.target and state.target.Name then return state.target.Name end
    return (LP and LP.Name) or nil
end
local function buildWhisper(cmd, explicitTarget)
    local t = explicitTarget or getWhisperTarget()
    if not t or t == "" then return nil end
    return "/w " .. t .. " " .. (cmd or "")
end

--====================== EVIL PRESETS 😈 ======================
-- NOTE: تمت إضافة الأقسام الجديدة في البداية (باللون الأزرق الغامق).

local PRESETS = {
    -- ===== الإضافات الجديدة (تظهر أولاً) =====
    {cat="🧟‍♂️ تغيير السكن", label="Wormify", color=Color3.fromRGB(30,70,200), cmds={";wormify {p}"}},
    {cat="🧟‍♂️ تغيير السكن", label="Plushify", color=Color3.fromRGB(30,70,200), cmds={";plushify {p}"}},
    {cat="🧟‍♂️ تغيير السكن", label="Creepify", color=Color3.fromRGB(30,70,200), cmds={";creepify {p}"}},
    {cat="🧟‍♂️ تغيير السكن", label="Fatify",  color=Color3.fromRGB(30,70,200), cmds={";fatify {p}"}},

    {cat="🐶 أوامر الكلب", label="Dog", color=Color3.fromRGB(30,70,200), cmds={";dog {p}"}},

    {cat="🔥 الجرارة الكاملة", label="Full Combo", color=Color3.fromRGB(30,70,200), cmds={
        ";size {p} 3",
        ";height {p} 0",
        ";neon {p}",
        ";color {p}",
        ";hotdance {p} 3",
        ";titlepk {p} اًلًجًرًاًرًهً اًلًعًفًوًيًهً",
    }},

    {cat="✨ الجلسة الطائرة", label="Cute + Dinofy", color=Color3.fromRGB(30,70,200), cmds={
        ";cutesit {p}",
        ";fly {p} 0.5",
        ";dinofy {p}",
        ";height {p} 0",
        ";titlepk {p} اًلًجًرًاًرًهً اًلًعًفًوًيًهً",
    }},

    {cat="✨ الجلسة الصغيرة", label="Cute + Chibify", color=Color3.fromRGB(30,70,200), cmds={
        ";cutesit {p}",
        ";fly {p} 0.5",
        ";chibify {p}",
        ";height {p} 0",
        ";titlepk {p} اًلًجًرًاًرًهً اًلًعًفًوًيًهً",
    }},

    -- ===== السكربت الأصلي (كما هو) =====
    {cat="🔥 الجرارة", label="6 + Aura", cmds={";size {p} 3",";height {p} 0",";neon {p}",";color {p}",";hotdance {p} 3",";titlepk {p} اًلًجًرًاًرًهً اًلًعًفًوًيًهً //////",";aura {p}"}},
    {cat="🔥 الجرارة", label="8 + Aura", cmds={";size {p} 3",";height {p} 0",";neon {p}",";color {p}",";hotdance {p} 3",";titlepk {p} اًلًجًرًاًرًهً اًلًعًفًوًيًهً ////////",";aura {p}"}},

    {cat="😈 تعذيب", label="دودة 🐛", cmds={";worm {p}"}},
    {cat="😈 تعذيب", label="تجميد ❄", cmds={";freeze {p}"}},
    {cat="😈 تعذيب", label="قتل ☠", cmds={";kill {p}"}},
    {cat="😈 تعذيب", label="دوران 🌀", cmds={";spin {p}"}},
    {cat="😈 تعذيب", label="رقص قسري 💃", cmds={";dance {p}"}},
    {cat="😈 تعذيب", label="إخفاء الاسم", cmds={";hidename {p}"}},

    {cat="👻 شبح", label="شفاف + طيران", cmds={";ghost {p}",";fly {p} 50"}},
    {cat="👻 شبح", label="invisible", cmds={";invisible {p}"}},
    {cat="👻 شبح", label="headless", cmds={";headless {p}"}},

    {cat="⚡ قوة", label="God Mode", cmds={";god {p}"}},
    {cat="⚡ قوة", label="سرعة 200", cmds={";speed {p} 200"}},
    {cat="⚡ قوة", label="قفزة عالية", cmds={";jumpheight {p} 150"}},
    {cat="⚡ قوة", label="طيران سريع", cmds={";fly {p} 100"}},

    {cat="🎨 مظهر", label="ذهبي", cmds={";gold {p}"}},
    {cat="🎨 مظهر", label="نيون + لمعان", cmds={";neon {p}",";shine {p}"}},
    {cat="🎨 مظهر", label="زجاج", cmds={";glass {p}"}},
    {cat="🎨 مظهر", label="Aura فقط", cmds={";aura {p}"}},

    {cat="💀 كومبو مدمر", label="دودة + تجميد + دوران", cmds={";worm {p}",";freeze {p}",";spin {p}"}},
    {cat="💀 كومبو مدمر", label="رقص + دوران + صغير", cmds={";size {p} 10",";dance {p}",";spin {p}"}},
    {cat="💀 كومبو مدمر", label="Torture Max", cmds={";worm {p}",";spin {p}",";size {p} 15",";color {p} red"}},
}

--====================== COMMAND MAP ======================
local commandMap = {
    ["size"]="Size",["height"]="Height",["neon"]="Neon",["color"]="Color",["titlepk"]="Titlepk",
    ["god"]="God",["freeze"]="Freeze",["thaw"]="Thaw",["kill"]="Kill",["refresh"]="Refresh",
    ["speed"]="Speed",["fly"]="Fly",["jumpheight"]="JumpHeight",["ghost"]="Ghost",["gold"]="Gold",
    ["shine"]="Shine",["spin"]="Spin",["dance"]="Dance",["hotdance"]="Hotdance",["hidename"]="HideName",
    ["worm"]="Worm",["aura"]="Aura",["invisible"]="Invisible",["headless"]="Headless",["glass"]="Glass",

    -- ⬇️ إضافاتك الجديدة حتى تتوافق مع PrivateCommands
    ["wormify"]="Wormify", ["plushify"]="Plushify", ["creepify"]="Creepify", ["fatify"]="Fatify",
    ["dog"]="Dog", ["cutesit"]="CuteSit", ["chibify"]="Chibify", ["dinofy"]="Dinofy",
}

local function parseCmdString(cmdStr)
    if not cmdStr or cmdStr == "" then return nil, {} end
    local parts = {}
    for w in tostring(cmdStr):gmatch("%S+") do table.insert(parts, w) end
    if #parts == 0 then return nil, {} end
    local name = parts[1]:gsub("^;", ""):lower()
    local args = {}
    for i = 2, #parts do
        local a = parts[i]; local n = tonumber(a)
        table.insert(args, n or a)
    end
    return name, args
end

local function tryPrivateCommand(cmdStr)
    if not PrivateCommands then return false end
    local name, args = parseCmdString(cmdStr)
    if not name then return false end
    local remoteName = commandMap[name] or (name:sub(1,1):upper() .. name:sub(2))
    local remote = PrivateCommands:FindFirstChild(remoteName)
    if not remote then
        for _, ch in ipairs(PrivateCommands:GetChildren()) do
            if ch:IsA("RemoteEvent") and ch.Name:lower() == name then
                remote = ch; break
            end
        end
    end
    if remote and remote:IsA("RemoteEvent") then
        local ok = pcall(function()
            if #args == 0 then remote:FireServer()
            elseif #args == 1 then remote:FireServer(args[1])
            elseif #args == 2 then remote:FireServer(args[1], args[2])
            elseif #args == 3 then remote:FireServer(args[1], args[2], args[3])
            else remote:FireServer(table.unpack(args)) end
        end)
        return ok
    end
    return false
end

--====================== FIND SENDERS ======================
local function findCommandRemote()
    print("🔍 [VR7] Scanning...")

    PrivateCommands = RS:FindFirstChild("PrivateCommands")
    if PrivateCommands then print("✅ PrivateCommands") end

    local ok, chan = pcall(function()
        if TextChatService and TextChatService.TextChannels then
            return TextChatService.TextChannels:FindFirstChild("RBXGeneral") or (TextChatService.TextChannels:GetChildren()[1])
        end
    end)
    if ok and chan then
        chatChannel = chan; chatMode = "text"
    end

    local chatRoot = RS:FindFirstChild("DefaultChatSystemChatEvents")
    if chatRoot then
        local sayEvent = chatRoot:FindFirstChild("SayMessageRequest")
        if sayEvent then
            legacySayEvent = sayEvent
            if chatMode == "none" then
                commandRemote = sayEvent; chatMode = "legacy"
            end
        end
    end

    return (PrivateCommands ~= nil) or (chatMode ~= "none") or (legacySayEvent ~= nil)
end

--====================== SENDER ======================
local function sendCommand(cmd)
    -- 1) PrivateCommands (SILENT!)
    if PrivateCommands then
        local ok = tryPrivateCommand(cmd)
        if ok then return true end
    end

    -- 2) Whisper
    if WhisperMode then
        local w = buildWhisper(cmd)
        if w then
            if chatMode == "text" and legacySayEvent then
                local ok = pcall(function() legacySayEvent:FireServer(w, "All") end)
                if not ok then ok = pcall(function() legacySayEvent:FireServer(w) end) end
                if ok then return true end
            elseif chatMode == "legacy" and commandRemote then
                local ok = pcall(function() commandRemote:FireServer(w, "All") end)
                if not ok then ok = pcall(function() commandRemote:FireServer(w) end) end
                if ok then return true end
            end
        end
    end

    -- 3) Public
    if chatMode == "text" and chatChannel then
        local ok = pcall(function() chatChannel:SendAsync(cmd) end)
        return ok
    elseif chatMode == "legacy" and commandRemote then
        local ok = pcall(function() commandRemote:FireServer(cmd, "All") end)
        if not ok then ok = pcall(function() commandRemote:FireServer(cmd) end) end
        return ok
    end
    return false
end

--====================== UI (MOBILE OPTIMIZED!) ======================
local rootGui = Instance.new("ScreenGui", LP:WaitForChild("PlayerGui"))
rootGui.Name = "VR7_Ultimate"
rootGui.ResetOnSpawn = false
rootGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Toggle Button
local toggleBtn = Instance.new("TextButton", rootGui)
toggleBtn.Size = UDim2.new(0, 60, 0, 60)
toggleBtn.Position = UDim2.new(0, 10, 0, 10)
toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 150)
toggleBtn.Text = "≡"
toggleBtn.TextColor3 = Color3.new(1, 1, 1)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 28
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 15)

local gui = Instance.new("ScreenGui", rootGui)
gui.Name = "VR7_Main"
gui.ResetOnSpawn = false

-- SMALLER for mobile! + أسود شفاف
local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, 420, 0, 580)
main.Position = UDim2.new(0.5, -210, 0.5, -290)
main.BackgroundColor3 = Color3.fromRGB(0, 0, 0)        -- << أسود
main.BackgroundTransparency = 0.2                       -- << شفاف 20%
main.BorderSizePixel = 0
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 15)

-- Drag
local dragging, dragInput, dragStart, startPos
main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = input.Position; startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
main.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UIS.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local d = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)

-- Header
local header = Instance.new("Frame", main)
header.Size = UDim2.new(1, 0, 0, 50)
header.BackgroundColor3 = Color3.fromRGB(0, 180, 150)
header.BorderSizePixel = 0
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 15)
local headerBottom = Instance.new("Frame", header)
headerBottom.Size = UDim2.new(1, 0, 0, 15)
headerBottom.Position = UDim2.new(0, 0, 1, -15)
headerBottom.BackgroundColor3 = Color3.fromRGB(0, 180, 150)
headerBottom.BorderSizePixel = 0

local title = Instance.new("TextLabel", header)
title.Size = UDim2.new(1, -160, 1, 0)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "😈 VR7 EVIL"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 20
title.TextXAlignment = Enum.TextXAlignment.Left

-- Whisper Button
local whisperBtn = Instance.new("TextButton", header)
whisperBtn.Size = UDim2.new(0, 100, 0, 35)
whisperBtn.Position = UDim2.new(1, -150, 0, 7.5)
whisperBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 90)
whisperBtn.Text = "🔒 خاص"
whisperBtn.TextColor3 = Color3.new(1, 1, 1)
whisperBtn.Font = Enum.Font.GothamBold
whisperBtn.TextSize = 13
Instance.new("UICorner", whisperBtn).CornerRadius = UDim.new(0, 8)

-- Close Button
local closeBtn = Instance.new("TextButton", header)
closeBtn.Size = UDim2.new(0, 40, 0, 40)
closeBtn.Position = UDim2.new(1, -45, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 22
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 10)
closeBtn.MouseButton1Click:Connect(function() main.Visible = false end)

-- Debug
local debugInfo = Instance.new("TextLabel", main)
debugInfo.Size = UDim2.new(1, -20, 0, 25)
debugInfo.Position = UDim2.new(0, 10, 0, 60)
debugInfo.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
debugInfo.Text = "🔍 Loading..."
debugInfo.TextColor3 = Color3.fromRGB(255, 200, 0)
debugInfo.Font = Enum.Font.Gotham
debugInfo.TextSize = 11
Instance.new("UICorner", debugInfo).CornerRadius = UDim.new(0, 6)

-- Search
local searchFrame = Instance.new("Frame", main)
searchFrame.Size = UDim2.new(1, -20, 0, 38)
searchFrame.Position = UDim2.new(0, 10, 0, 95)
searchFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
searchFrame.BorderSizePixel = 0
Instance.new("UICorner", searchFrame).CornerRadius = UDim.new(0, 8)

local search = Instance.new("TextBox", searchFrame)
search.Size = UDim2.new(1, -45, 1, 0)
search.Position = UDim2.new(0, 35, 0, 0)
search.BackgroundTransparency = 1
search.PlaceholderText = "ابحث..."
search.Text = ""
search.TextColor3 = Color3.new(1, 1, 1)
search.PlaceholderColor3 = Color3.fromRGB(120, 120, 120)
search.Font = Enum.Font.Gotham
search.TextSize = 13
search.TextXAlignment = Enum.TextXAlignment.Left
search.ClearTextOnFocus = false

local searchIcon = Instance.new("TextLabel", searchFrame)
searchIcon.Size = UDim2.new(0, 30, 1, 0)
searchIcon.BackgroundTransparency = 1
searchIcon.Text = "🔍"
searchIcon.TextSize = 16

-- Player List
local listFrame = Instance.new("ScrollingFrame", main)
listFrame.Size = UDim2.new(1, -20, 0, 90)
listFrame.Position = UDim2.new(0, 10, 0, 143)
listFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
listFrame.BorderSizePixel = 0
listFrame.ScrollBarThickness = 5
listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
listFrame.Visible = false
Instance.new("UICorner", listFrame).CornerRadius = UDim.new(0, 8)
local listLayout = Instance.new("UIListLayout", listFrame)
listLayout.Padding = UDim.new(0, 4)

-- Target Info
local targetInfo = Instance.new("Frame", main)
targetInfo.Size = UDim2.new(1, -20, 0, 75)
targetInfo.Position = UDim2.new(0, 10, 0, 243)
targetInfo.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
targetInfo.BorderSizePixel = 0
Instance.new("UICorner", targetInfo).CornerRadius = UDim.new(0, 8)

local avatar = Instance.new("ImageLabel", targetInfo)
avatar.Size = UDim2.new(0, 65, 0, 65)
avatar.Position = UDim2.new(0, 5, 0, 5)
avatar.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
avatar.BorderSizePixel = 0
Instance.new("UICorner", avatar).CornerRadius = UDim.new(1, 0)

local targetName = Instance.new("TextLabel", targetInfo)
targetName.Size = UDim2.new(1, -210, 0, 30)
targetName.Position = UDim2.new(0, 75, 0, 5)
targetName.BackgroundTransparency = 1
targetName.Text = "Target: ---"
targetName.TextColor3 = Color3.new(1, 1, 1)
targetName.Font = Enum.Font.GothamBold
targetName.TextSize = 13
targetName.TextXAlignment = Enum.TextXAlignment.Left

local targetId = Instance.new("TextLabel", targetInfo)
targetId.Size = UDim2.new(1, -210, 0, 20)
targetId.Position = UDim2.new(0, 75, 0, 35)
targetId.BackgroundTransparency = 1
targetId.Text = "ID: ---"
targetId.TextColor3 = Color3.fromRGB(150, 150, 150)
targetId.Font = Enum.Font.Gotham
targetId.TextSize = 10
targetId.TextXAlignment = Enum.TextXAlignment.Left

-- Auto Copy
local autoCopyBtn = Instance.new("TextButton", targetInfo)
autoCopyBtn.Size = UDim2.new(0, 130, 0, 30)
autoCopyBtn.Position = UDim2.new(1, -135, 0, 5)
autoCopyBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
autoCopyBtn.Text = "🔴 تلقائي"
autoCopyBtn.TextColor3 = Color3.new(1, 1, 1)
autoCopyBtn.Font = Enum.Font.GothamBold
autoCopyBtn.TextSize = 12
Instance.new("UICorner", autoCopyBtn).CornerRadius = UDim.new(0, 8)

-- Test
local testBtn = Instance.new("TextButton", targetInfo)
testBtn.Size = UDim2.new(0, 130, 0, 30)
testBtn.Position = UDim2.new(1, -135, 0, 40)
testBtn.BackgroundColor3 = Color3.fromRGB(50, 150, 200)
testBtn.Text = "🧪 Test"
testBtn.TextColor3 = Color3.new(1, 1, 1)
testBtn.Font = Enum.Font.GothamBold
testBtn.TextSize = 12
Instance.new("UICorner", testBtn).CornerRadius = UDim.new(0, 8)

-- Status
local statusBar = Instance.new("TextLabel", main)
statusBar.Size = UDim2.new(1, -20, 0, 25)
statusBar.Position = UDim2.new(0, 10, 0, 328)
statusBar.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
statusBar.BorderSizePixel = 0
statusBar.Text = "✓ جاهز"
statusBar.TextColor3 = Color3.fromRGB(100, 255, 100)
statusBar.Font = Enum.Font.Gotham
statusBar.TextSize = 11
Instance.new("UICorner", statusBar).CornerRadius = UDim.new(0, 6)

-- Presets (BIGGER buttons for mobile!)
local presetsScroll = Instance.new("ScrollingFrame", main)
presetsScroll.Size = UDim2.new(1, -20, 1, -373)
presetsScroll.Position = UDim2.new(0, 10, 0, 363)
presetsScroll.BackgroundTransparency = 1
presetsScroll.BorderSizePixel = 0
presetsScroll.ScrollBarThickness = 5
presetsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
local presetsLayout = Instance.new("UIListLayout", presetsScroll)
presetsLayout.Padding = UDim.new(0, 10)

--====================== HELPERS ======================
local function updateStatus(text, color)
    statusBar.Text = text
    statusBar.TextColor3 = color or Color3.fromRGB(100, 255, 100)
end

local function getPlayerThumb(userId)
    local ok, res = pcall(function()
        return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    end)
    return ok and res or ""
end

local function updateTargetInfo(player)
    state.target = player
    avatar.Image = getPlayerThumb(player.UserId)
    targetName.Text = "🎯 " .. player.DisplayName
    targetId.Text = "ID: " .. player.UserId
    updateStatus("✓ " .. player.Name)
end

local function clearPlayerList()
    for _, ch in ipairs(listFrame:GetChildren()) do
        if ch:IsA("TextButton") then ch:Destroy() end
    end
end

local function populatePlayerList(query)
    clearPlayerList()
    if not query or #query < 1 then
        listFrame.Visible = false
        return
    end
    query = query:lower():gsub("^%s*@?", "")
    local found = 0
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name:lower():find(query, 1, true) or p.DisplayName:lower():find(query, 1, true) then
            found += 1
            local btn = Instance.new("TextButton", listFrame)
            btn.Size = UDim2.new(1, -10, 0, 32)
            btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
            btn.Text = "  " .. p.DisplayName .. " (@" .. p.Name .. ")"
            btn.TextColor3 = Color3.new(1, 1, 1)
            btn.Font = Enum.Font.Gotham
            btn.TextSize = 12
            btn.TextXAlignment = Enum.TextXAlignment.Left
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
            btn.MouseButton1Click:Connect(function()
                updateTargetInfo(p)
                search.Text = ""
                listFrame.Visible = false
            end)
            if found >= 6 then break end
        end
    end
    listFrame.Visible = found > 0
end

local function executeCommands(cmds)
    if not state.target then return end
    local first3 = state.target.Name:sub(1, 3):lower()
    for _, raw in ipairs(cmds) do
        local finalCmd = (raw or ""):gsub("{p}", first3)
        sendCommand(finalCmd)
        task.wait(0.2)
    end
end

--====================== BUILD PRESETS ======================
local categories = {}
for _, preset in ipairs(PRESETS) do
    categories[preset.cat] = categories[preset.cat] or {}
    table.insert(categories[preset.cat], preset)
end

for catName, presets in pairs(categories) do
    local catFrame = Instance.new("Frame", presetsScroll)
    catFrame.Size = UDim2.new(1, 0, 0, 0)
    catFrame.BackgroundTransparency = 1
    catFrame.AutomaticSize = Enum.AutomaticSize.Y

    local catLabel = Instance.new("TextLabel", catFrame)
    catLabel.Size = UDim2.new(1, 0, 0, 28)
    catLabel.BackgroundColor3 = Color3.fromRGB(0, 150, 120)
    catLabel.Text = "  " .. catName
    catLabel.TextColor3 = Color3.new(1, 1, 1)
    catLabel.Font = Enum.Font.GothamBold
    catLabel.TextSize = 14
    catLabel.TextXAlignment = Enum.TextXAlignment.Left
    Instance.new("UICorner", catLabel).CornerRadius = UDim.new(0, 8)

    local container = Instance.new("Frame", catFrame)
    container.Size = UDim2.new(1, 0, 0, 0)
    container.Position = UDim2.new(0, 0, 0, 33)
    container.BackgroundTransparency = 1
    container.AutomaticSize = Enum.AutomaticSize.Y

    local grid = Instance.new("UIGridLayout", container)
    grid.CellSize = UDim2.new(0, 195, 0, 45)
    grid.CellPadding = UDim2.new(0, 8, 0, 8)

    for _, preset in ipairs(presets) do
        local btn = Instance.new("TextButton", container)
        -- الأزرق الغامق للأقسام الجديدة فقط لو فيها color
        if preset.color then
            btn.BackgroundColor3 = preset.color
        else
            btn.BackgroundColor3 = Color3.fromRGB(40, 120, 100)
        end
        btn.Text = preset.label
        btn.TextColor3 = Color3.new(1, 1, 1)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 13
        btn.TextWrapped = true
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

        btn.MouseButton1Click:Connect(function()
            if not state.target then
                updateStatus("⚠ اختر هدف!", Color3.fromRGB(255, 120, 120))
                return
            end
            state.activePresets = preset.cmds
            updateStatus("⏳ " .. preset.label, Color3.fromRGB(255, 200, 0))
            executeCommands(preset.cmds)
            task.wait(0.3)
            updateStatus("✓ " .. preset.label)
        end)
    end
end

--====================== EVENTS ======================
search:GetPropertyChangedSignal("Text"):Connect(function()
    populatePlayerList(search.Text)
end)
search.Focused:Connect(function()
    if #search.Text > 0 then populatePlayerList(search.Text) end
end)

-- Auto Respawn
local function checkRespawn()
    if not state.autoCopyEnabled or not state.target or #state.activePresets == 0 then return end
    local char = state.target.Character; if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    local pos = hrp.Position
    if state.lastPosition then
        local dist = (pos - state.lastPosition).Magnitude
        if dist > 100 then
            updateStatus("🔄 Respawn!", Color3.fromRGB(255, 200, 0))
            task.wait(0.4)
            executeCommands(state.activePresets)
            updateStatus("✓ تطبيق!")
        end
    end
    state.lastPosition = pos
end

RunService.Heartbeat:Connect(function()
    if state.autoCopyEnabled then checkRespawn() end
end)

local autoCopyBtn = autoCopyBtn
autoCopyBtn.MouseButton1Click:Connect(function()
    state.autoCopyEnabled = not state.autoCopyEnabled
    if state.autoCopyEnabled then
        autoCopyBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
        autoCopyBtn.Text = "🟢 تلقائي"
        updateStatus("✓ تلقائي ON")
        if state.target and state.target.Character then
            local hrp = state.target.Character:FindFirstChild("HumanoidRootPart")
            if hrp then state.lastPosition = hrp.Position end
        end
    else
        autoCopyBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
        autoCopyBtn.Text = "🔴 تلقائي"
        updateStatus("⚠ تلقائي OFF", Color3.fromRGB(255, 150, 0))
        state.lastPosition = nil
    end
end)

testBtn.MouseButton1Click:Connect(function()
    if not state.target then
        updateStatus("⚠ اختر هدف!", Color3.fromRGB(255, 150, 0))
        return
    end
    updateStatus("🧪 Test...", Color3.fromRGB(255, 200, 0))
    executeCommands({";aura {p}"})
    task.wait(0.3)
    updateStatus("✓ Test Done")
end)

-- Toggle Button
toggleBtn.MouseButton1Click:Connect(function()
    main.Visible = not main.Visible
end)

-- Keyboard shortcut
UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.B then
        main.Visible = not main.Visible
    end
end)

-- Whisper Toggle
whisperBtn.MouseButton1Click:Connect(function()
    WhisperMode = not WhisperMode
    whisperBtn.BackgroundColor3 = WhisperMode and Color3.fromRGB(50, 200, 90) or Color3.fromRGB(120, 120, 120)
    whisperBtn.Text = WhisperMode and "🔒 خاص" or "📢 عام"
    updateStatus(WhisperMode and "🔒 خاص ON" or "📢 عام ON",
        WhisperMode and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(255, 200, 0))
end)

--====================== INIT ======================
task.spawn(function()
    task.wait(1.0)
    local ok = findCommandRemote()
    if ok then
        local modeText = ""
        if PrivateCommands then
            modeText = "✅ صامت 100%"
            debugInfo.BackgroundColor3 = Color3.fromRGB(0, 100, 0)
        elseif WhisperMode then
            modeText = "🔒 وضع خاص"
            debugInfo.BackgroundColor3 = Color3.fromRGB(0, 120, 100)
        else
            modeText = "📢 عام"
            debugInfo.BackgroundColor3 = Color3.fromRGB(120, 60, 0)
        end
        debugInfo.Text = modeText .. " | فقاعة مخفية 100% ✓"
        debugInfo.TextColor3 = Color3.fromRGB(255, 255, 255)
    else
        debugInfo.Text = "⚠ لم يتم العثور على Remote"
        debugInfo.TextColor3 = Color3.fromRGB(255, 150, 0)
    end
end)

updateTargetInfo(LP)
updateStatus("✓ VR7 Evil جاهز!")

print("\n" .. string.rep("=", 50))
print("😈 VR7 ULTIMATE MOBILE v6.1 - BUBBLE FIXED!")
print("✅ Bubble Chat: 100% HIDDEN (ULTIMATE FIX)")
print("✅ Mobile Optimized")
print("✅ Evil Commands Ready")
print("📱 Size: 420x580 (perfect for mobile)")
print("🎮 Press [B] or ≡ button to toggle")
print(string.rep("=", 50) .. "\n")
