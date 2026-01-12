local Players = game:GetService("Players")
local lp = Players.LocalPlayer
local pgui = lp:WaitForChild("PlayerGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- 1. ELITE UI (Pro Draggable)
local screenGui = Instance.new("ScreenGui", pgui)
screenGui.Name = "EconomySmasherV31"

local main = Instance.new("Frame", screenGui)
main.Size = UDim2.new(0, 280, 0, 160)
main.Position = UDim2.new(0.3, 0, 0.4, 0)
main.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
main.Active = true
main.Draggable = true

local corner = Instance.new("UICorner", main)
corner.CornerRadius = UDim.new(0, 10)

local status = Instance.new("TextLabel", main)
status.Size = UDim2.new(1, 0, 0, 50)
status.Text = "STEP 1: CLICK SHARK"
status.TextColor3 = Color3.new(1, 1, 1)
status.BackgroundTransparency = 1
status.Font = Enum.Font.GothamBold
status.TextSize = 14

local btnDupe = Instance.new("TextButton", main)
btnDupe.Size = UDim2.new(0, 240, 0, 50)
btnDupe.Position = UDim2.new(0, 20, 0, 80)
btnDupe.Text = "CALCULATE & CLONE"
btnDupe.BackgroundColor3 = Color3.fromRGB(0, 120, 200)
btnDupe.TextColor3 = Color3.new(1, 1, 1)
btnDupe.Font = Enum.Font.GothamBold

local lastTarget = nil

-- 2. SMART IDENTIFIER
game:GetService("UserInputService").InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        local objects = pgui:GetGuiObjectsAtPosition(input.Position.X, input.Position.Y)
        for _, obj in pairs(objects) do
            if not obj:IsDescendantOf(main) then
                local current = obj
                while current and current.Parent do
                    if current.Parent:IsA("ScrollingFrame") or current.Parent:FindFirstChildOfClass("UIGridLayout") then
                        lastTarget = current
                        status.Text = "LOCKED: " .. current.Name
                        break
                    end
                    current = current.Parent
                end
            end
        end
    end
end)

-- 3. THE ECONOMY ENGINE (Price & Weight Sync)
btnDupe.MouseButton1Click:Connect(function()
    if not lastTarget then status.Text = "CLICK FISH FIRST!"; return end
    
    status.Text = "SYNCING ECONOMY DATA..."
    local remote = ReplicatedStorage:FindFirstChild("CreateRewardInfoEvent", true) or 
                   ReplicatedStorage:FindFirstChild("SellItem", true)

    for i = 1, 5 do
        local clone = lastTarget:Clone()
        local randomWeightNum = math.random(320, 480) + (math.random(1, 9) / 10)
        local basePricePerKg = 38000 -- Asumsi harga per kg (sesuaikan jika perlu)
        local newPrice = math.floor(randomWeightNum * basePricePerKg)

        -- Manipulasi Semua Label Secara Serentak
        for _, v in pairs(clone:GetDescendants()) do
            if v:IsA("TextLabel") then
                if v.Text:match("kg") then
                    v.Text = tostring(randomWeightNum) .. "kg"
                elseif v.Text:match("RP") or v.Text:match("%$") or v.Text:match("%d+M") then
                    v.Text = "RP " .. string.format("%.0f", newPrice):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
                end
            end
        end

        clone.Name = "EliteClone_" .. tick()
        clone.Parent = lastTarget.Parent
        
        -- Injeksi Tombol Jual/Equip
        for _, b in pairs(clone:GetDescendants()) do
            if b:IsA("GuiButton") then
                b.MouseButton1Click:Connect(function()
                    if remote then
                        -- Mengirimkan sinyal dengan data yang sudah disinkronkan
                        remote:FireServer(clone.Name, true)
                        print("Elite Sell Signal: " .. clone.Name .. " for RP " .. newPrice)
                    end
                    -- Paksa visual 'Equipped' agar tidak lompat
                    if b.Text:lower():match("equip") then
                        for _, sibling in pairs(clone.Parent:GetChildren()) do
                            local eqLabel = sibling:FindFirstChild("Equipped", true)
                            if eqLabel then eqLabel.Visible = (sibling == clone) end
                        end
                    end
                end)
            end
        end
        task.wait(0.05)
    end
    status.Text = "ECONOMY SYNCED! TRY SELL."
end)