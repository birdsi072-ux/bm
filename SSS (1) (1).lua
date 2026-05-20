if not game:IsLoaded() then
    game.Loaded:Wait()
end
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")

    local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
    local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
    local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/SaveManager.lua"))()
    local InterfaceManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/InterfaceManager.lua"))()
    local Window = Fluent:CreateWindow({
        Title = "[🏆] Spin a Soccer Card",
        SubTitle = "Made by BenJaMinX",
        TabWidth = 200,
        Size = UDim2.fromOffset(580,400),
        Acrylic = false,
        Theme = "Dark",
        MinimizeKey = Enum.KeyCode.LeftControl
    })
    local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/SaveManager.lua"))()
    local player = Players.LocalPlayer
    local character = player.Character or player.CharacterAdded:Wait()
    local humanoid = character:WaitForChild("Humanoid")
    local hrp = character:WaitForChild("HumanoidRootPart")

    local function initCharacter(char)
        character = char
        humanoid = character:WaitForChild("Humanoid")
        hrp = character:WaitForChild("HumanoidRootPart")
    end

    local TabMain = Window:AddTab({ Title = "Auto Farm", Icon = "pin" })
    local Setting = Window:AddTab({ Title = "Setting", Icon = "settings" })

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local VirtualUser = game:GetService("VirtualUser")

player.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "BenJaMinZ Hub",
    Text = "AntiAFK Active",
    Duration = 5
})


local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local gui = PlayerGui:WaitForChild("TournamentServer")
local shop = gui:WaitForChild("Shop")

local craftTrophyRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CraftTrophy")
local tournamentRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Tournament")
local shopRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("TournamentServer")
local scarletRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("BuyGemShopItem")
local spinRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("SpinWheel")
local gachaRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("PerformWish")

local FileName = "BenJaMinX.json"

local Config = {
    AutoBuyScarlet2Min = false,
    AutoTournamentShop = false,
    AutoJoinTournamentRed = false,
    AutoSpinWheel = false,
    AutoGachaWish = false
}

local function SaveConfig()
    writefile(FileName, HttpService:JSONEncode(Config))
end

local function LoadConfig()
    if isfile(FileName) then
        local ok, data = pcall(function()
            return HttpService:JSONDecode(readfile(FileName))
        end)

        if ok and type(data) == "table" then
            for k, v in pairs(data) do
                Config[k] = v
            end
        end
    end
end

LoadConfig()

local targetItems = {
     ["Kvaratskhelia"] = true,
}

local AutoBuyScarletLoop = Config.AutoBuyScarlet2Min

local function buyScarlet()
    for i = 1, 5 do
        scarletRemote:FireServer("scarlet")
    end
    
    pcall(function()
        craftTrophyRemote:FireServer("Immortal Chalice")
    end)
end

local Enabled = Config.AutoJoinTournamentRed
local Connections = {}

local function fireJoin()
    tournamentRemote:FireServer("join")
end

local function start()
    for _, plot in pairs(workspace.Plots:GetChildren()) do
        local textLabel = plot:FindFirstChild("UI")
            and plot.UI:FindFirstChild("A")
            and plot.UI.A:FindFirstChild("TextLabel")

        if textLabel and string.find(textLabel.Text, "Your Plot") then

            local desc = plot:FindFirstChild("Tournament")
                and plot.Tournament:FindFirstChild("UI")
                and plot.Tournament.UI:FindFirstChild("BillboardGui")
                and plot.Tournament.UI.BillboardGui:FindFirstChild("Description")

            if desc then
                local function checkColor()
                    local c = desc.TextColor3
                    if c.R == 1 and c.G == 0 and c.B == 0 then
                        fireJoin()
                    end
                end

                checkColor()

                table.insert(Connections,
                    desc:GetPropertyChangedSignal("TextColor3"):Connect(checkColor)
                )
            end
        end
    end
end

local function stop()
    for _, conn in ipairs(Connections) do
        pcall(function()
            conn:Disconnect()
        end)
    end
    table.clear(Connections)
end

local Running = Config.AutoTournamentShop

local function isUIValid()
    return gui.Enabled == true and shop.Visible == true
end

local function getTokens()
    return tonumber(shop.Frame.Main.TournamentCurrency.Text:match("%d+")) or 0
end

local function getPrice(reward)
    local p = reward:FindFirstChild("Shown")
        and reward.Shown:FindFirstChild("CurrencyText")
    if not p then return nil end
    return tonumber(p.Text)
end

local function allRewardsChanged(middle)
    for i = 1, 3 do
        local reward = middle:FindFirstChild("Reward_" .. i)

        if reward
            and reward:FindFirstChild("Shown")
            and reward.Shown:FindFirstChild("ItemName") then

            local name = reward.Shown.ItemName.Text

            if name == "Astral" then
                return false
            end
        else
            return false
        end
    end

    return true
end

local function closeShop()
    local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

    local closeButton = playerGui:WaitForChild("TournamentServer")
        :WaitForChild("Shop")
        :WaitForChild("Frame")
        :WaitForChild("Main")
        :WaitForChild("CloseFrame")
        :WaitForChild("Close")

    GuiService.SelectedObject = closeButton
    task.wait(0.25)

    if GuiService.SelectedObject == closeButton then
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Return, false, game)
        task.wait(0.08)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Return, false, game)
    end

    task.wait(0.1)
    GuiService.SelectedObject = nil
end

local spinEnabled = Config.AutoSpinWheel
local fired = false

local spinDesc = workspace:WaitForChild("Map")
    :WaitForChild("SpinWheel")
    :WaitForChild("UI")
    :WaitForChild("BillboardGui")
    :WaitForChild("Description")

local function claimFreeSpin()
    spinRemote:FireServer("claim_free")
end

local function doSpin()
    spinRemote:FireServer("spin")
end

local function checkSpin()
    if not spinEnabled then
        return
    end

    if spinDesc.Text == "FREE SPIN!" and not fired then
        fired = true

        print("FREE SPIN detected")

        claimFreeSpin()

        task.wait(0.5)

        doSpin()
    end
end

local player = Players.LocalPlayer

local amount = player:WaitForChild("PlayerGui")
    :WaitForChild("Gacha")
    :WaitForChild("Main")
    :WaitForChild("TicketAmountFrame")
    :WaitForChild("Amount")

local gachaRunning = Config.AutoGachaWish

local function getValue()
    return tonumber(amount.Text) or 0
end

task.spawn(function()
    while true do
        if Enabled then
            local args = {
                [1] = "join"
            }
            pcall(function()
                tournamentRemote:FireServer(unpack(args))
            end)
            task.wait(1)
        else
            task.wait(1)
        end
    end
end)

TabMain:AddToggle("AutoBuyScarlet2MinToggle", {
    Title = "ออโต้ซื้อการ์ดแดงทุกๆ 2 นาที / คราฟถ้วย",
    Default = Config.AutoBuyScarlet2Min
}):OnChanged(function(v)
    Config.AutoBuyScarlet2Min = v
    SaveConfig()

    AutoBuyScarletLoop = v

    if v then
        task.spawn(function()
            buyScarlet() 
            
            while AutoBuyScarletLoop do
                task.wait(120)
                if not AutoBuyScarletLoop then break end
                buyScarlet()
            end
        end)
    end
end)

TabMain:AddToggle("AutoJoinTournamentRedToggle", {
    Title = "ออโต้เข้าร่วม Tournament",
    Default = Config.AutoJoinTournamentRed
}):OnChanged(function(v)
    Config.AutoJoinTournamentRed = v
    SaveConfig()

    Enabled = v
    if v then
        start()
    else
        stop()
    end
end)

TabMain:AddToggle("AutoTournamentShopToggle", {
    Title = "ออโต้ซื้อของใน Tournament",
    Default = Config.AutoTournamentShop
}):OnChanged(function(v)
    Config.AutoTournamentShop = v
    SaveConfig()

    Running = v

    if v then
        task.spawn(function()
            while Running do
                task.wait(0.3)

                if isUIValid() then
                    local middle = shop.Frame.Main.Middle

                    if not allRewardsChanged(middle) then
                        continue
                    end

                    local myTokens = getTokens()
                    local bought = false

                    for i = 1, 3 do
                        local reward = middle:FindFirstChild("Reward_" .. i)

                        if reward and reward:FindFirstChild("Shown")
                            and reward.Shown:FindFirstChild("ItemName") then

                            local name = reward.Shown.ItemName.Text

                            if targetItems[name] then
                                local price = getPrice(reward)

                                if not price or myTokens < price then
                                    closeShop()
                                    bought = true
                                    break
                                end

                                shopRemote:FireServer("buy", i)

                                bought = true
                                break
                            end
                        end
                    end

                    if not bought then
                        task.wait(0.3)
                        closeShop()
                    end
                end
            end
        end)
    end
end)

TabMain:AddToggle("AutoSpinWheelToggle", {
    Title = "ออโต้สปิน",
    Default = Config.AutoSpinWheel
}):OnChanged(function(v)
    Config.AutoSpinWheel = v
    SaveConfig()

    spinEnabled = v

    if v then
        fired = false
        checkSpin()
    end
end)

checkSpin()

spinDesc:GetPropertyChangedSignal("Text"):Connect(checkSpin)

TabMain:AddToggle("AutoGachaWishToggle", {
    Title = "ออโต้ใช้ตั๋วทอง",
    Default = Config.AutoGachaWish
}):OnChanged(function(v)
    Config.AutoGachaWish = v
    SaveConfig()

    gachaRunning = v

    if v then
        task.spawn(function()
            while gachaRunning do
                if getValue() > 0 then
                    gachaRemote:InvokeServer()
                    task.wait(0.1)
                else
                    task.wait(0.5)
                end
            end
        end)
    end
end)
-------------------------------------------------------------------------------------------------------------------------------------
SaveManager:LoadAutoloadConfig()
SaveManager:SetLibrary(Fluent)
InterfaceManager:SetLibrary(Fluent)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({})
InterfaceManager:SetFolder("FluentScriptHub")
SaveManager:SetFolder("FluentScriptHub/specific-game")
InterfaceManager:BuildInterfaceSection(Setting)
SaveManager:BuildConfigSection(Setting)
Window:SelectTab(1)