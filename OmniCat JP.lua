local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera

local TrollConfig = {
    Enabled = false,
    IndivEnabled = false,
    Size = 20,
    Color = Color3.fromRGB(255, 0, 0),
    TargetPlayer = "",
    Whitelist = {}
}

local function SetInitialOrientation()
    pcall(function()
        LocalPlayer.PlayerGui.ScreenOrientation = Enum.ScreenOrientation.LandscapeRight
    end)
end
SetInitialOrientation()

local function getSafeParent()
    local success, target = pcall(function() return CoreGui end)
    if success and target then return target end
    return PlayerGui
end
local SafeParent = getSafeParent()

if SafeParent:FindFirstChild("Orion") then SafeParent.Orion:Destroy() end
if SafeParent:FindFirstChild("KnyzxToggle") then SafeParent.KnyzxToggle:Destroy() end
if SafeParent:FindFirstChild("QuickTPGui") then SafeParent.QuickTPGui:Destroy() end
if SafeParent:FindFirstChild("RTATimerGui") then SafeParent.RTATimerGui:Destroy() end

local OrionLib = loadstring(game:HttpGet("https://raw.githubusercontent.com/Seven7-lua/Roblox/refs/heads/main/Librarys/Orion/Orion.lua"))()

local Character, Humanoid, HRP
local noAnim = false 

local function cacheChar(c)
    Character = c
    Humanoid = c:WaitForChild("Humanoid", 5)
    HRP = c:WaitForChild("HumanoidRootPart", 5)
    if noAnim and Humanoid then
        local animate = Character:FindFirstChild("Animate")
        if animate then animate.Disabled = true end
    end
end
if LocalPlayer.Character then cacheChar(LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(cacheChar)

local RTATimer = { Running = false, Time = 0, LastUpdate = os.clock() }
local RTGui = Instance.new("ScreenGui", SafeParent)
RTGui.Name = "RTATimerGui"; RTGui.Enabled = false
local RTFrame = Instance.new("Frame", RTGui)
RTFrame.Size = UDim2.fromOffset(120, 80); RTFrame.Position = UDim2.new(1, -130, 0, 50); RTFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20); RTFrame.BackgroundTransparency = 0.3; Instance.new("UICorner", RTFrame)
local TimeLabel = Instance.new("TextLabel", RTFrame)
TimeLabel.Size = UDim2.new(1, 0, 0.5, 0); TimeLabel.BackgroundTransparency = 1; TimeLabel.Text = "00:00.00"; TimeLabel.TextColor3 = Color3.new(1, 1, 1); TimeLabel.TextSize = 22; TimeLabel.Font = Enum.Font.Code
local StartBtn = Instance.new("TextButton", RTFrame)
StartBtn.Size = UDim2.new(0.5, -5, 0.4, 0); StartBtn.Position = UDim2.new(0, 3, 0.5, 5); StartBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40); StartBtn.Text = "Start"; StartBtn.TextColor3 = Color3.new(0, 1, 0); Instance.new("UICorner", StartBtn)
local ResetBtn = Instance.new("TextButton", RTFrame)
ResetBtn.Size = UDim2.new(0.5, -5, 0.4, 0); ResetBtn.Position = UDim2.new(0.5, 2, 0.5, 5); ResetBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40); ResetBtn.Text = "Reset"; ResetBtn.TextColor3 = Color3.new(1, 0.3, 0.3); Instance.new("UICorner", ResetBtn)

StartBtn.MouseButton1Click:Connect(function()
    RTATimer.Running = not RTATimer.Running
    RTATimer.LastUpdate = os.clock()
    StartBtn.Text = RTATimer.Running and "Stop" or "Start"
    StartBtn.TextColor3 = RTATimer.Running and Color3.new(1, 0, 0) or Color3.new(0, 1, 0)
end)
ResetBtn.MouseButton1Click:Connect(function() RTATimer.Time = 0; TimeLabel.Text = "00:00.00" end)

local MobileShiftLock = {}
function MobileShiftLock:Toggle(state)
    pcall(function()
        local PlayerScripts = LocalPlayer:WaitForChild("PlayerScripts")
        local PlayerModule = require(PlayerScripts:WaitForChild("PlayerModule"))
        local Cameras = PlayerModule:GetCameras()
        if Cameras then Cameras:setShiftLockRespected(state) end
        LocalPlayer.DevEnableMouseLock = state
    end)
end

local speedOn, speedVal, physicsSpeedOn = false, 16, false
local jumpOn, jumpVal, infJump, autoJump, noclip = false, 50, false, false, false
local spinOn, spinSpeed = false, 50
local savedPos, loopPosState, loopPosSpeed = {nil, nil, nil}, {false, false, false}, {1.0, 1.0, 1.0}
local follow, targetUser, dir, followDist, orbSpeed, orbAngle = false, "", "オービット", 10, 50, 0
local spectateOn, thirdPersonEnabled, maxZoomVal, lockFirstPersonOn, shiftLockOn = false, false, 100, false, false
local aimbotOn, aimbotV2On, aimbotV3On, aimIgnoreTeam, aimSensitivity, fovRadius, showFov = false, false, false, false, 0.2, 150, false
local aimTargetPart, fovColor = "Head", Color3.new(1,1,1)
local showDot, showLines, retRgb, retColor, retGap, retSize = false, false, false, Color3.new(0,1,0), 5, 15
local retLineThick, retDotSize = 2, 2
local rotating, rotSpeed, pulsing, curAngle = false, 5, false, 0
local showMyName, myNameSize = false, 14
local fpsEspOn, normalEspOn, rgbEspOn, teamEspOn, healthBarOn, tracerEspOn, detailNameOn = false, false, false, false, false, false, false
local normalEspColor, xrayOn, instantInteractOn, fullBrightOn = Color3.fromRGB(255,255,255), false, false, false
local randomTpOn, randomTpSpeed = false, 1.0

local QuickTPGui = Instance.new("ScreenGui", SafeParent); QuickTPGui.Name = "QuickTPGui"; QuickTPGui.Enabled = false
local QuickFrame = Instance.new("Frame", QuickTPGui); QuickFrame.Size = UDim2.fromOffset(180, 50); QuickFrame.Position = UDim2.new(0.5, -90, 0.85, 0); QuickFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30); QuickFrame.BackgroundTransparency = 0.3; Instance.new("UICorner", QuickFrame)
local QuickLayout = Instance.new("UIListLayout", QuickFrame); QuickLayout.FillDirection = Enum.FillDirection.Horizontal; QuickLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center; QuickLayout.VerticalAlignment = Enum.VerticalAlignment.Center; QuickLayout.Padding = UDim.new(0, 10)
for i=1,3 do
    local btn = Instance.new("TextButton", QuickFrame); btn.Name = "TP"..i; btn.Size = UDim2.fromOffset(40, 40); btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50); btn.Text = tostring(i); btn.TextColor3 = Color3.new(1, 1, 1); btn.TextSize = 20; btn.Font = Enum.Font.SourceSansBold; Instance.new("UICorner", btn)
    btn.MouseButton1Click:Connect(function() if HRP and savedPos[i] then HRP.CFrame = savedPos[i] end end)
end

local FOVCircle = Drawing.new("Circle"); FOVCircle.Visible = false; FOVCircle.Filled = false; FOVCircle.Thickness = 1
local CenterDot = Drawing.new("Circle")
local MyNameTag = Drawing.new("Text"); MyNameTag.Center = true; MyNameTag.Outline = true; MyNameTag.Visible = false
local function createLine() local l = Drawing.new("Line"); l.Transparency = 1; l.Visible = false; return l end
local Lines = {createLine(), createLine(), createLine(), createLine()}
local DrawingCache = {}

local function getDrawingObjects(plr)
    if not DrawingCache[plr] then 
        DrawingCache[plr] = {Tracer = Drawing.new("Line"), Name = Drawing.new("Text")}
        local d = DrawingCache[plr]
        d.Tracer.Thickness = 1.5
        d.Tracer.Transparency = 0.8
        d.Name.Size = 16
        d.Name.Center = true
        d.Name.Outline = true
    end 
    return DrawingCache[plr]
end

local function updateCamera()
    if spectateOn and targetUser ~= "" then
        local t = Players:FindFirstChild(targetUser)
        if t and t.Character and t.Character:FindFirstChild("Humanoid") then 
            Camera.CameraSubject = t.Character.Humanoid; Camera.CameraType = Enum.CameraType.Custom 
        end
    elseif Humanoid then 
        Camera.CameraSubject = Humanoid; Camera.CameraType = Enum.CameraType.Custom 
    end
end

local function isVisibleLegacy(targetPart, targetCharacter)
    if not HRP or not targetPart then return false end
    local parts = Camera:GetPartsObscuringTarget({HRP.Position, targetPart.Position}, {Character, targetCharacter})
    return #parts == 0
end

local function isTargetVisible(targetPart, targetCharacter)
    if not Character or not Character:FindFirstChild("Head") then return false end
    local origin = Camera.CFrame.Position; local direction = (targetPart.Position - origin).Unit * (targetPart.Position - origin).Magnitude
    local raycastParams = RaycastParams.new(); raycastParams.FilterDescendantsInstances = {Character, targetCharacter}; raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    local result = workspace:Raycast(origin, direction, raycastParams)
    return result == nil
end

local function toggleXray(state)
    xrayOn = state
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and not obj:IsDescendantOf(LocalPlayer.Character) and not obj:FindFirstChildOfClass("Humanoid") then
            if xrayOn then
                if not obj:FindFirstChild("OriginalTransparency") then local val = Instance.new("NumberValue", obj); val.Name = "OriginalTransparency"; val.Value = obj.Transparency end
                obj.Transparency = 0.5
            elseif obj:FindFirstChild("OriginalTransparency") then 
                obj.Transparency = obj.OriginalTransparency.Value 
            end
        end
    end
end

local Window = OrionLib:MakeWindow({Name = "OmniCat (JP)", HidePremium = true, SaveConfig = false, IntroEnabled = false})

local PlayerTab = Window:MakeTab({Name="プレイヤー", Icon="rbxassetid://4483345998"})
PlayerTab:AddSection({Name = "移動設定"})
PlayerTab:AddToggle({Name="スピード v1", Callback=function(v) speedOn = v if not v and Humanoid then Humanoid.WalkSpeed = 16 end end})
PlayerTab:AddToggle({Name="スピード v2 (物理挙動)", Callback=function(v) physicsSpeedOn = v if not v and Humanoid then Humanoid.WalkSpeed = 16 end end})
PlayerTab:AddSlider({Name="スピード調整", Min=16, Max=500, Default=16, Callback=function(v) speedVal = v end})
PlayerTab:AddToggle({Name="ジャンプ強化", Callback=function(v) jumpOn = v if not v and Humanoid then Humanoid.UseJumpPower = false; Humanoid.JumpPower = 50 end end})
PlayerTab:AddSlider({Name="ジャンプ力調整", Min=0, Max=1000, Default=50, Callback=function(v) jumpVal = v end})
PlayerTab:AddToggle({Name="無限ジャンプ", Callback=function(v) infJump = v end})
PlayerTab:AddToggle({Name="自動ジャンプ", Callback=function(v) autoJump = v end}) 
PlayerTab:AddToggle({Name="ノークリップ (壁抜け)", Callback=function(v) noclip = v end}) 
PlayerTab:AddSection({Name = "ビジュアル & 視点"})
PlayerTab:AddToggle({Name="歩行アニメーション無効", Callback=function(v) noAnim = v if Character and Character:FindFirstChild("Animate") then Character.Animate.Disabled = v end end})
PlayerTab:AddToggle({Name="三人称視点有効化", Callback=function(v) thirdPersonEnabled = v if v then lockFirstPersonOn = false end end})
PlayerTab:AddSlider({Name="最大ズーム距離", Min=10, Max=1000, Default=100, Callback=function(v) maxZoomVal = v end})
PlayerTab:AddToggle({Name="シフトロック (モバイル)", Callback=function(v) shiftLockOn = v; if v then lockFirstPersonOn = false end MobileShiftLock:Toggle(v) end})
PlayerTab:AddToggle({Name="一人称視点固定", Callback=function(v) lockFirstPersonOn = v if v then thirdPersonEnabled = false; shiftLockOn = false; MobileShiftLock:Toggle(false) end end})
PlayerTab:AddSection({Name = "その他"})
PlayerTab:AddButton({Name="キャラクターをリセット", Callback=function() if Character and Humanoid then Humanoid.Health = 0 end end})
PlayerTab:AddToggle({Name="高速回転 (スピン)", Callback=function(v) spinOn = v end})
PlayerTab:AddSlider({Name="回転速度", Min=1, Max=500, Default=50, Callback=function(v) spinSpeed = v end})

local TPTab = Window:MakeTab({Name="テレポート", Icon="rbxassetid://4483345998"})
TPTab:AddSection({Name = "クイックテレポート"})
TPTab:AddToggle({Name="UIを表示", Callback=function(v) QuickTPGui.Enabled = v end})
local targetDropdown = TPTab:AddDropdown({Name="ターゲット選択", Options={}, Callback=function(v) targetUser = v:match("@([^%)]+)") or "" end})
TPTab:AddButton({Name="プレイヤーへテレポート", Callback=function() local t = Players:FindFirstChild(targetUser) if t and t.Character and t.Character:FindFirstChild("HumanoidRootPart") then HRP.CFrame = t.Character.HumanoidRootPart.CFrame end end})
TPTab:AddToggle({Name="観戦する", Callback=function(v) spectateOn = v; updateCamera() end})
TPTab:AddToggle({Name="追従 / オービット", Callback=function(v) follow = v end})
TPTab:AddDropdown({Name="追従モード", Options={"オービット","前方","後方","左","右","上空"}, Default="オービット", Callback=function(v) dir = v end})
TPTab:AddSlider({Name="距離", Min=0, Max=100, Default=10, Callback=function(v) followDist = v end})
TPTab:AddSlider({Name="オービット速度", Min=1, Max=300, Default=50, Callback=function(v) orbSpeed = v end})
TPTab:AddSection({Name = "ランダムTP"})
TPTab:AddToggle({Name="ランダム(プレイヤー)tp", Callback=function(v) 
    randomTpOn = v 
    if v then
        task.spawn(function()
            while randomTpOn do
                local plrs = Players:GetPlayers()
                local otherPlrs = {}
                for _, p in pairs(plrs) do
                    if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                        table.insert(otherPlrs, p)
                    end
                end
                if #otherPlrs > 0 and HRP then
                    local target = otherPlrs[math.random(1, #otherPlrs)]
                    HRP.CFrame = target.Character.HumanoidRootPart.CFrame
                end
                task.wait(randomTpSpeed)
            end
        end)
    end
end})
TPTab:AddSlider({Name="ランダムtpの速さ", Min=0, Max=10, Default=1, Increment = 0.1, Callback=function(v) randomTpSpeed = v end})
TPTab:AddSection({Name = "座標保存"})
for i=1,3 do
    TPTab:AddButton({Name="位置を保存 "..i, Callback=function() if HRP then savedPos[i] = HRP.CFrame end end})
    TPTab:AddButton({Name="テレポート "..i, Callback=function() if HRP and savedPos[i] then HRP.CFrame = savedPos[i] end end})
    TPTab:AddToggle({Name="ループテレポート "..i, Callback = function(v) loopPosState[i] = v if v then task.spawn(function() while loopPosState[i] do if HRP and savedPos[i] then HRP.CFrame = savedPos[i] end task.wait(loopPosSpeed[i]) end end) end end})
    TPTab:AddSlider({Name="間隔 "..i, Min=0, Max=10, Default=1, Increment = 0.1, Callback=function(v) loopPosSpeed[i] = v end})
end

local AimTab = Window:MakeTab({Name="エイム / ビジュアル", Icon="rbxassetid://4483345998"})
AimTab:AddSection({Name = "エイムボット"})
AimTab:AddToggle({Name="エイムボット v1", Callback=function(v) aimbotOn = v end})
AimTab:AddToggle({Name="エイムボット v2 (滑らか)", Callback=function(v) aimbotV2On = v end})
AimTab:AddToggle({Name="エイムボット v3 (最短距離)", Callback=function(v) aimbotV3On = v end})
AimTab:AddToggle({Name="チームチェック", Callback=function(v) aimIgnoreTeam = v end})
AimTab:AddDropdown({Name="エイム部位", Options={"Head", "Body", "Both"}, Default="Head", Callback=function(v) aimTargetPart = v end})
AimTab:AddSlider({Name="感度", Min=1, Max=100, Default=20, Callback=function(v) aimSensitivity = v/100 end})
AimTab:AddSection({Name = "FOV"})
AimTab:AddSlider({Name = "カメラ FOV", Min = 30, Max = 150, Default = 70, Callback = function(v) Camera.FieldOfView = v end})
AimTab:AddToggle({Name="FOVサークルを表示", Callback=function(v) showFov = v end})
AimTab:AddSlider({Name="FOVサイズ", Min=10, Max=800, Default=150, Callback=function(v) fovRadius = v end})
AimTab:AddColorpicker({Name="FOVカラー", Default=Color3.new(1,1,1), Callback=function(v) fovColor = v end})
AimTab:AddSection({Name = "クロスヘア"})
AimTab:AddToggle({Name="クロスヘアを表示", Callback=function(v) showLines = v end})
AimTab:AddSlider({Name="長さ", Min=1, Max=100, Default=15, Callback=function(v) retSize = v end})
AimTab:AddSlider({Name="太さ", Min=1, Max=10, Default=2, Callback=function(v) retLineThick = v end})
AimTab:AddToggle({Name="センタードット", Callback=function(v) showDot = v end})
AimTab:AddSlider({Name="ドットサイズ", Min=1, Max=20, Default=2, Callback=function(v) retDotSize = v end})
AimTab:AddToggle({Name="回転アニメ", Callback=function(v) rotating = v end})
AimTab:AddToggle({Name="パルスアニメ", Callback=function(v) pulsing = v end})
AimTab:AddToggle({Name="RGB同期", Callback=function(v) retRgb = v end})
AimTab:AddColorpicker({Name="カラー", Default=Color3.new(0,1,0), Callback=function(v) retColor = v end})
AimTab:AddSection({Name = "ネームタグ"})
AimTab:AddToggle({Name="自分の名前を表示", Callback=function(v) showMyName = v; if not v then MyNameTag.Visible = false end end})
AimTab:AddSlider({Name="フォントサイズ", Min=10, Max=50, Default=14, Callback=function(v) myNameSize = v end})

local ESPTab = Window:MakeTab({Name="ESP (透過)", Icon="rbxassetid://4483345998"})
ESPTab:AddToggle({Name="ハイライト ESP", Callback=function(v) normalEspOn = v if not v then for _, p in ipairs(Players:GetPlayers()) do if p.Character then local hl = p.Character:FindFirstChild("K_HL") if hl then hl:Destroy() end end end end end})
ESPTab:AddToggle({Name="チームチェック", Callback=function(v) teamEspOn = v end})
ESPTab:AddToggle({Name="FPS表示(色変化) ESP", Callback=function(v) fpsEspOn = v end})
ESPTab:AddToggle({Name="RGB ESP", Callback=function(v) rgbEspOn = v end})
ESPTab:AddToggle({Name="トレーサー (線)", Callback=function(v) tracerEspOn = v if not v then for _, d in pairs(DrawingCache) do d.Tracer.Visible = false end end end})
ESPTab:AddToggle({Name="詳細ネーム表示", Callback=function(v) detailNameOn = v if not v then for _, d in pairs(DrawingCache) do d.Name.Visible = false end end end})
ESPTab:AddToggle({Name="体力バー", Callback=function(v) healthBarOn = v if not v then for _, p in ipairs(Players:GetPlayers()) do if p.Character then local bb = p.Character:FindFirstChild("K_HealthBar") if bb then bb:Destroy() end end end end end})
ESPTab:AddToggle({Name="X-ray (壁透過)", Callback=function(v) toggleXray(v) end})
ESPTab:AddColorpicker({Name="ESPカラー", Default=Color3.fromRGB(255,255,255), Callback=function(v) normalEspColor = v end})

local TrollTab = Window:MakeTab({Name="トロール", Icon="rbxassetid://4483345998"})
TrollTab:AddSection({Name = "ヒットボックス拡張"})
TrollTab:AddToggle({Name="全員を拡張", Callback=function(v) TrollConfig.Enabled = v end})
TrollTab:AddSlider({Name="ヒットボックスサイズ", Min=2, Max=100, Default=20, Callback=function(v) TrollConfig.Size = v end})
TrollTab:AddColorpicker({Name="カラー", Default=Color3.fromRGB(255, 0, 0), Callback=function(v) TrollConfig.Color = v end})
TrollTab:AddSection({Name = "ターゲット設定"})
TrollTab:AddToggle({Name="ターゲットのみ拡張", Callback=function(v) TrollConfig.IndivEnabled = v end})
local trollTargetSelect = TrollTab:AddDropdown({Name="ターゲット選択", Options={}, Callback=function(v) TrollConfig.TargetPlayer = v:match("@([^%)]+)") or "" end})
TrollTab:AddButton({Name="ホワイトリスト 追加/削除", Callback=function()
    if TrollConfig.TargetPlayer ~= "" then
        if TrollConfig.Whitelist[TrollConfig.TargetPlayer] then
            TrollConfig.Whitelist[TrollConfig.TargetPlayer] = nil
        else
            TrollConfig.Whitelist[TrollConfig.TargetPlayer] = true
        end
    end
end})

local UtilityTab = Window:MakeTab({Name="ユーティリティ", Icon="rbxassetid://4483345998"})
UtilityTab:AddToggle({Name="RTAタイマー", Callback=function(v) RTGui.Enabled = v end})
UtilityTab:AddToggle({Name="即時インタラクト", Callback=function(v) instantInteractOn = v if v then for _, p in ipairs(workspace:GetDescendants()) do if p:IsA("ProximityPrompt") then p.HoldDuration = 0 end end else for _, p in ipairs(workspace:GetDescendants()) do if p:IsA("ProximityPrompt") then p.HoldDuration = p:GetAttribute("OriginalHold") or 1 end end end end})
UtilityTab:AddToggle({Name="フルブライト", Callback=function(v) fullBrightOn = v if not v then Lighting.Brightness = 1; Lighting.ClockTime = 12; Lighting.FogEnd = 10000; Lighting.GlobalShadows = true; Lighting.OutdoorAmbient = Color3.fromRGB(127, 127, 127) end end})
UtilityTab:AddSection({Name = "画面の向き"})
UtilityTab:AddDropdown({
    Name = "画面モード",
    Options = {"Sensor", "LandscapeRight", "LandscapeLeft", "Portrait"},
    Default = "LandscapeRight",
    Callback = function(Value)
        LocalPlayer.PlayerGui.ScreenOrientation = Enum.ScreenOrientation[Value]
    end
})

local ScriptsTab = Window:MakeTab({Name="スクリプト集", Icon="rbxassetid://4483345998"})
ScriptsTab:AddButton({Name="Fly GUI v3 実行", Callback=function() loadstring(game:HttpGet("https://raw.githubusercontent.com/XNEOFF/FlyGuiV3/main/FlyGuiV3.txt"))() end})
ScriptsTab:AddButton({Name="VFLY パネル表示", Callback=function()
    local lp = game:GetService("Players").LocalPlayer; local ControlModule = require(lp.PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("ControlModule"))
    local main = Instance.new("ScreenGui", lp:WaitForChild("PlayerGui")); main.Name = "VFLY_GUI_V3"; main.ResetOnSpawn = false
    local Frame = Instance.new("Frame", main); Frame.BackgroundTransparency = 1; Frame.Position = UDim2.new(0.1, 0, 0.38, 0); Frame.Size = UDim2.new(0, 190, 0, 57); Frame.Active = true; Frame.Draggable = true
    local close = Instance.new("TextButton", Frame); close.BackgroundColor3 = Color3.fromRGB(225, 25, 0); close.Size = UDim2.new(0, 45, 0, 28); close.Text = "X"; close.Position = UDim2.new(0, 0, -1, 27)
    local mini = Instance.new("TextButton", Frame); mini.BackgroundColor3 = Color3.fromRGB(192, 150, 230); mini.Size = UDim2.new(0, 45, 0, 28); mini.Text = "-"; mini.Position = UDim2.new(0, 44, -1, 27)
    local mini2 = Instance.new("TextButton", Frame); mini2.BackgroundColor3 = Color3.fromRGB(192, 150, 230); mini2.Size = UDim2.new(0, 45, 0, 28); mini2.Text = "+"; mini2.Visible = false
    local title = Instance.new("TextLabel", Frame); title.BackgroundColor3 = Color3.fromRGB(242, 60, 255); title.Size = UDim2.new(0, 100, 0, 28); title.Position = UDim2.new(0.47, 0, 0, 0); title.Text = "VFLY GUI V3"; title.TextScaled = true
    local up = Instance.new("TextButton", Frame); up.BackgroundColor3 = Color3.fromRGB(79, 255, 152); up.Size = UDim2.new(0, 44, 0, 28); up.Text = "Up"; up.Position = UDim2.new(0,0,0,0)
    local down = Instance.new("TextButton", Frame); down.BackgroundColor3 = Color3.fromRGB(215, 255, 121); down.Size = UDim2.new(0, 44, 0, 28); down.Text = "Down"; down.Position = UDim2.new(0,0,0.5,0)
    local plus = Instance.new("TextButton", Frame); plus.BackgroundColor3 = Color3.fromRGB(133, 145, 255); plus.Size = UDim2.new(0, 45, 0, 28); plus.Text = "+"; plus.Position = UDim2.new(0.23,0,0,0)
    local mine = Instance.new("TextButton", Frame); mine.BackgroundColor3 = Color3.fromRGB(123, 255, 247); mine.Size = UDim2.new(0, 45, 0, 28); mine.Text = "-"; mine.Position = UDim2.new(0.23,0,0.5,0)
    local speedLabel = Instance.new("TextLabel", Frame); speedLabel.BackgroundColor3 = Color3.fromRGB(255, 85, 0); speedLabel.Size = UDim2.new(0, 44, 0, 28); speedLabel.Text = "1"; speedLabel.Position = UDim2.new(0.47,0,0.5,0)
    local onof = Instance.new("TextButton", Frame); onof.BackgroundColor3 = Color3.fromRGB(255, 249, 74); onof.Size = UDim2.new(0, 56, 0, 28); onof.Text = "fly"; onof.Position = UDim2.new(0.7,0,0.5,0)
    local vflyEnabled = false; local bv, bg; local vDir = 0
    onof.MouseButton1Down:Connect(function()
        vflyEnabled = not vflyEnabled; onof.Text = vflyEnabled and "ON" or "fly"; local char = lp.Character
        if vflyEnabled then
            if char:FindFirstChild("Animate") then char.Animate.Disabled = true end
            task.spawn(function()
                while vflyEnabled do
                    local root = char:FindFirstChild("HumanoidRootPart")
                    if root then
                        if not bv or bv.Parent ~= root then bv = Instance.new("BodyVelocity", root); bv.MaxForce = Vector3.new(9e9, 9e9, 9e9); bg = Instance.new("BodyGyro", root); bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9) end
                        local cam = workspace.CurrentCamera; local moveDir = ControlModule:GetMoveVector(); local speed = (tonumber(speedLabel.Text) or 1) * 50
                        local velocity = (cam.CFrame.LookVector * -moveDir.Z) + (cam.CFrame.RightVector * moveDir.X) + (cam.CFrame.UpVector * (moveDir.Y + vDir))
                        bv.Velocity = (moveDir.Magnitude > 0 or vDir ~= 0) and (velocity.Unit * speed) or Vector3.new(0,0,0); bg.CFrame = cam.CFrame
                    end RunService.Heartbeat:Wait()
                end
                if bv then bv:Destroy() bg:Destroy() bv, bg = nil, nil end; if char:FindFirstChild("Animate") then char.Animate.Disabled = false end
            end)
        end
    end)
    mini.MouseButton1Click:Connect(function() up.Visible = false; down.Visible = false; plus.Visible = false; mine.Visible = false; speedLabel.Visible = false; onof.Visible = false; mini.Visible = false; mini2.Visible = true; close.Position = UDim2.new(0, 0, 0, 0); mini2.Position = UDim2.new(0, 45, 0, 0); title.Position = UDim2.new(0, 90, 0, 0) end)
    mini2.MouseButton1Click:Connect(function() up.Visible = true; down.Visible = true; plus.Visible = true; mine.Visible = true; speedLabel.Visible = true; onof.Visible = true; mini.Visible = true; mini2.Visible = false; close.Position = UDim2.new(0, 0, -1, 27); mini.Position = UDim2.new(0, 44, -1, 27); title.Position = UDim2.new(0.47, 0, 0, 0) end)
    up.MouseButton1Down:Connect(function() vDir = 1 end); up.MouseButton1Up:Connect(function() vDir = 0 end); down.MouseButton1Down:Connect(function() vDir = -1 end); down.MouseButton1Up:Connect(function() vDir = 0 end)
    plus.MouseButton1Down:Connect(function() speedLabel.Text = tostring((tonumber(speedLabel.Text) or 0) + 1) end); mine.MouseButton1Down:Connect(function() local s = tonumber(speedLabel.Text) or 0; if s > 1 then speedLabel.Text = tostring(s - 1) end end); close.MouseButton1Click:Connect(function() main:Destroy() end)
end})

local ServerTab = Window:MakeTab({Name="サーバー", Icon="rbxassetid://4483345998"})
ServerTab:AddSection({Name = "サーバー情報"})
ServerTab:AddLabel("ゲーム名: " .. game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name)
ServerTab:AddLabel("JobId: " .. game.JobId)
ServerTab:AddLabel("PlaceId: " .. game.PlaceId)
local playerCountLabel = ServerTab:AddLabel("プレイヤー数: " .. #Players:GetPlayers() .. "/" .. Players.MaxPlayers)
ServerTab:AddSection({Name = "サーバー操作"})
ServerTab:AddButton({Name = "再接続 (Rejoin)", Callback = function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end})
ServerTab:AddButton({Name = "サーバーホップ", Callback = function() 
    local servers = {} 
    local success, res = pcall(function() return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")) end) 
    if success then 
        for _, v in pairs(res.data) do if v.playing < v.maxPlayers and v.id ~= game.JobId then table.insert(servers, v.id) end end 
        if #servers > 0 then TeleportService:TeleportToPlaceInstance(game.PlaceId, servers[math.random(1, #servers)]) end 
    end 
end})

local DiscordTab = Window:MakeTab({Name="Discord コミュニティ", Icon="rbxassetid://4483345998"})
DiscordTab:AddParagraph("コミュニティ説明", "アップデート情報の取得、バグ報告、フィードバックはこちらから。新しい機能をお楽しみに！")
DiscordTab:AddButton({Name = "OmniCat Community (https://discord.gg/xDC9Tve4kx)", Callback = function() 
    setclipboard("https://discord.gg/xDC9Tve4kx") 
    OrionLib:MakeNotification({Name = "Discord", Content = "リンクをコピーしました！", Time = 3}) 
end})
DiscordTab:AddSection({Name = "☝️ スクリプトをご利用いただきありがとうございます！"})

RunService.RenderStepped:Connect(function()
    playerCountLabel:Set("プレイヤー数: " .. #Players:GetPlayers() .. "/" .. Players.MaxPlayers)
    local center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    local curRGB = Color3.fromHSV(tick()%5/5, 0.8, 1)

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            pcall(function()
                local char = plr.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                if root then
                    local isWhitelisted = TrollConfig.Whitelist[plr.Name]
                    if (TrollConfig.Enabled and not isWhitelisted) or (TrollConfig.IndivEnabled and plr.Name == TrollConfig.TargetPlayer) then
                        root.Size = Vector3.new(TrollConfig.Size, TrollConfig.Size, TrollConfig.Size)
                        root.Transparency = 0.7; root.Color = TrollConfig.Color; root.Material = Enum.Material.Neon; root.CanCollide = false
                    else
                        root.Size = Vector3.new(2, 2, 1); root.Transparency = 1; root.CanCollide = true; root.Material = Enum.Material.Plastic
                    end
                end
            end)
        end
    end

    if spectateOn then updateCamera() end
    if noclip and Character then for _, part in pairs(Character:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = false end end end
    if fullBrightOn then Lighting.Brightness = 2; Lighting.ClockTime = 14; Lighting.FogEnd = 100000; Lighting.GlobalShadows = false; Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128) end
    if thirdPersonEnabled then LocalPlayer.CameraMinZoomDistance = 0.5; LocalPlayer.CameraMaxZoomDistance = maxZoomVal; LocalPlayer.CameraMode = Enum.CameraMode.Classic
    elseif shiftLockOn then if HRP and Humanoid then local _, y = Camera.CFrame:ToEulerAnglesYXZ(); HRP.CFrame = CFrame.new(HRP.Position) * CFrame.Angles(0, y, 0); Humanoid.CameraOffset = Humanoid.CameraOffset:Lerp(Vector3.new(1.7, 0, 0), 0.1) end UIS.MouseBehavior = Enum.MouseBehavior.LockCenter; LocalPlayer.CameraMaxZoomDistance = maxZoomVal
    elseif lockFirstPersonOn then LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson; LocalPlayer.CameraMaxZoomDistance = 0.5; LocalPlayer.CameraMinZoomDistance = 0.5
    else UIS.MouseBehavior = Enum.MouseBehavior.Default; if Humanoid then Humanoid.CameraOffset = Humanoid.CameraOffset:Lerp(Vector3.new(0,0,0), 0.1) end end

    local anyEspEnabled = (fpsEspOn or normalEspOn or rgbEspOn or teamEspOn)
    for _, plr in ipairs(Players:GetPlayers()) do 
        if plr ~= LocalPlayer then 
            local draw = getDrawingObjects(plr) 
            local character = plr.Character 
            local root = character and character:FindFirstChild("HumanoidRootPart") 
            local hum = character and character:FindFirstChild("Humanoid") 
            local finalEspColor = normalEspColor 
            if teamEspOn then 
                if not plr.Team then finalEspColor = Color3.fromRGB(255, 255, 0) 
                elseif plr.Team == LocalPlayer.Team then finalEspColor = Color3.fromRGB(0, 0, 255) 
                else finalEspColor = Color3.fromRGB(255, 0, 0) end 
            elseif rgbEspOn then finalEspColor = curRGB end 
            
            if character and root and hum and hum.Health > 0 then 
                if anyEspEnabled then 
                    local hl = character:FindFirstChild("K_HL") 
                    if not hl then 
                        hl = Instance.new("Highlight")
                        hl.Name = "K_HL"
                        hl.Parent = character 
                    end 
                    hl.Adornee = character
                    hl.Enabled = true
                    hl.FillTransparency = 1
                    hl.OutlineTransparency = 0
                    local hlColor = finalEspColor 
                    if fpsEspOn then hlColor = isVisibleLegacy(root, character) and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0) end 
                    hl.OutlineColor = hlColor 
                else 
                    local hl = character:FindFirstChild("K_HL") 
                    if hl then hl:Destroy() end 
                end 
                
                local bb = character:FindFirstChild("K_HealthBar") 
                if healthBarOn then 
                    local head = character:FindFirstChild("Head") 
                    if head then 
                        if not bb then 
                            bb = Instance.new("BillboardGui")
                            bb.Name = "K_HealthBar"
                            bb.Size = UDim2.new(4,0,0.5,0)
                            bb.AlwaysOnTop = true
                            bb.ExtentsOffset = Vector3.new(0,3,0)
                            bb.Adornee = head
                            local bk = Instance.new("Frame", bb)
                            bk.Name = "Back"
                            bk.Size = UDim2.new(1,0,1,0)
                            bk.BackgroundColor3 = Color3.new(0,0,0)
                            local br = Instance.new("Frame", bk)
                            br.Name = "Bar"
                            br.Size = UDim2.new(1,0,1,0)
                            br.BorderSizePixel = 0
                            bb.Parent = character 
                        end 
                        bb.Enabled = true
                        local hpP = math.clamp(hum.Health/hum.MaxHealth, 0, 1)
                        bb.Back.Bar.Size = UDim2.new(hpP, 0, 1, 0)
                        bb.Back.Bar.BackgroundColor3 = Color3.fromHSV(hpP*0.3, 1, 1) 
                    end 
                else 
                    if bb then bb.Enabled = false end 
                end 
                
                local vector, onScreen = Camera:WorldToViewportPoint(root.Position) 
                if onScreen then 
                    if tracerEspOn then 
                        draw.Tracer.Visible = true
                        draw.Tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                        draw.Tracer.To = Vector2.new(vector.X, vector.Y)
                        draw.Tracer.Color = finalEspColor 
                    else 
                        draw.Tracer.Visible = false 
                    end 
                    if detailNameOn then 
                        draw.Name.Visible = true
                        draw.Name.Position = Vector2.new(vector.X, vector.Y - 25)
                        draw.Name.Text = plr.DisplayName
                        draw.Name.Color = finalEspColor 
                    else 
                        draw.Name.Visible = false 
                    end 
                else 
                    draw.Tracer.Visible = false; draw.Name.Visible = false 
                end 
            else 
                draw.Tracer.Visible = false; draw.Name.Visible = false
                local hl = character and character:FindFirstChild("K_HL") 
                if hl then hl:Destroy() end 
            end 
        end 
    end
    
    if Humanoid and HRP then if spinOn then HRP.CFrame = HRP.CFrame * CFrame.Angles(0, math.rad(spinSpeed), 0) end if speedOn and not physicsSpeedOn then Humanoid.WalkSpeed = speedVal end if jumpOn then Humanoid.UseJumpPower = true; Humanoid.JumpPower = jumpVal end if autoJump and Humanoid:GetState() ~= Enum.HumanoidStateType.Jumping and Humanoid:GetState() ~= Enum.HumanoidStateType.Freefall then Humanoid.Jump = true end if follow and targetUser ~= "" then local t = Players:FindFirstChild(targetUser) if t and t.Character and t.Character:FindFirstChild("HumanoidRootPart") then local tHRP = t.Character.HumanoidRootPart; if dir == "オービット" then orbAngle = orbAngle + math.rad(orbSpeed/10); HRP.CFrame = tHRP.CFrame * CFrame.Angles(0, orbAngle, 0) * CFrame.new(0, 0, followDist) else local offset = (dir=="前方" and Vector3.new(0,0,-followDist)) or (dir=="後方" and Vector3.new(0,0,followDist)) or (dir=="左" and Vector3.new(-followDist,0,0)) or (dir=="右" and Vector3.new(followDist,0,0)) or (dir=="上空" and Vector3.new(0,followDist,0)) or Vector3.new(0,0,0); HRP.CFrame = tHRP.CFrame * CFrame.new(offset) end end end end
    local cRet = retRgb and curRGB or retColor; FOVCircle.Visible = showFov; FOVCircle.Position = center; FOVCircle.Radius = fovRadius; FOVCircle.Color = retRgb and curRGB or fovColor; CenterDot.Visible = showDot; CenterDot.Position = center; CenterDot.Color = cRet; CenterDot.Radius = retDotSize; if showMyName then MyNameTag.Visible = true; MyNameTag.Text = LocalPlayer.DisplayName..".win"; MyNameTag.Size = myNameSize; MyNameTag.Position = center + Vector2.new(0, retGap+retSize+10); MyNameTag.Color = cRet end; if rotating then curAngle = curAngle + math.rad(rotSpeed) end; local finalSize = pulsing and (retSize + math.sin(tick()*5)*5) or retSize; for i, l in pairs(Lines) do l.Visible = showLines; if showLines then l.Thickness = retLineThick; local a = curAngle+math.rad((i-1)*90); local d = Vector2.new(math.cos(a), math.sin(a)); l.From = center+(d*retGap); l.To = center+(d*(retGap+finalSize)); l.Color = cRet end end
    
    if aimbotOn or aimbotV2On or aimbotV3On then 
        local target, minD = nil, math.huge
        for _, p in ipairs(Players:GetPlayers()) do 
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then 
                if aimIgnoreTeam and p.Team == LocalPlayer.Team then continue end
                local pt = (aimTargetPart == "Head" and p.Character:FindFirstChild("Head")) or p.Character:FindFirstChild("HumanoidRootPart")
                if pt then 
                    local sP, onS = Camera:WorldToViewportPoint(pt.Position)
                    local fD = (Vector2.new(sP.X, sP.Y) - center).Magnitude
                    local worldDist = (HRP.Position - pt.Position).Magnitude
                    if aimbotV3On then 
                        if worldDist < minD and isTargetVisible(pt, p.Character) then 
                            minD = worldDist
                            target = pt 
                        end 
                    else 
                        if onS and fD <= fovRadius and worldDist < minD then 
                            if not aimbotV2On or isTargetVisible(pt, p.Character) then 
                                minD = worldDist
                                target = pt 
                            end 
                        end 
                    end 
                end 
            end 
        end 
        if target then Camera.CFrame = Camera.CFrame:Lerp(CFrame.lookAt(Camera.CFrame.Position, target.Position), aimSensitivity) end 
    end
end)

workspace.DescendantAdded:Connect(function(p) if instantInteractOn and p:IsA("ProximityPrompt") then p:SetAttribute("OriginalHold", p.HoldDuration); p.HoldDuration = 0 end end)
Players.PlayerRemoving:Connect(function(plr) if DrawingCache[plr] then DrawingCache[plr].Tracer:Remove(); DrawingCache[plr].Name:Remove(); DrawingCache[plr] = nil end end)
RunService.Heartbeat:Connect(function() if physicsSpeedOn and Humanoid and HRP then Humanoid.WalkSpeed = speedVal; if Humanoid.MoveDirection.Magnitude > 0 then HRP.CFrame = HRP.CFrame + (Humanoid.MoveDirection * ((speedVal-16)/55)) end end if RTATimer.Running then local now = os.clock(); RTATimer.Time = RTATimer.Time + (now - RTATimer.LastUpdate); RTATimer.LastUpdate = now; local minutes = math.floor(RTATimer.Time / 60); local seconds = math.floor(RTATimer.Time % 60); local cents = math.floor((RTATimer.Time * 100) % 100); TimeLabel.Text = string.format("%02d:%02d.%02d", minutes, seconds, cents) end end)
task.spawn(function() while task.wait(3) do local p = {}; for _, plr in pairs(Players:GetPlayers()) do if plr ~= LocalPlayer then table.insert(p, plr.DisplayName .. " (@" .. plr.Name .. ")") end end pcall(function() targetDropdown:Refresh(p, true); trollTargetSelect:Refresh(p, true) end) end end)
UIS.JumpRequest:Connect(function() if infJump and Humanoid then Humanoid:ChangeState(3) end end)

local ToggleGui = Instance.new("ScreenGui", SafeParent); ToggleGui.Name = "KnyzxToggle"; ToggleGui.ResetOnSpawn = false; ToggleGui.DisplayOrder = 2147483647
local MainBtn = Instance.new("ImageButton", ToggleGui); MainBtn.Name = "KButton"; MainBtn.Size = UDim2.fromOffset(55, 55); MainBtn.Position = UDim2.new(0, 15, 0.5, -25); MainBtn.BackgroundColor3 = Color3.fromRGB(0, 0, 0); MainBtn.BackgroundTransparency = 0.6; MainBtn.ClipsDescendants = true
MainBtn.Image = "https://www.roblox.com/asset-thumbnail/image?assetId=9142678957&width=420&height=420&format=png"
local UICorner = Instance.new("UICorner", MainBtn); UICorner.CornerRadius = UDim.new(0.3, 0)
local BtnStroke = Instance.new("UIStroke", MainBtn); BtnStroke.Thickness = 2.5; BtnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
RunService.RenderStepped:Connect(function() BtnStroke.Color = Color3.fromHSV(tick() % 5 / 5, 0.8, 1) end)

local dragging, dragInput, dragStart, startPos
MainBtn.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = true; dragStart = input.Position; startPos = MainBtn.Position end end)
UIS.InputChanged:Connect(function(input) if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then local delta = input.Position - dragStart; MainBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y) end end)
UIS.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end end)
MainBtn.MouseButton1Click:Connect(function() OrionLib:ToggleUi() end)

OrionLib:Init()
