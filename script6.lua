local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local lp = Players.LocalPlayer
local genv = (getgenv and getgenv()) or _G
if type(genv.BobaUnload) == "function" then pcall(genv.BobaUnload) end
local alive = true
local conns = {}
local T = {
Bg = Color3.fromRGB(17, 17, 24), Side = Color3.fromRGB(22, 22, 31), Panel = Color3.fromRGB(27, 27, 38),
Line = Color3.fromRGB(50, 48, 68), Text = Color3.fromRGB(232, 228, 245), Muted = Color3.fromRGB(135, 130, 160),
Accent = Color3.fromRGB(236, 112, 196), Accent2 = Color3.fromRGB(150, 110, 255),
}
local PALETTE = {
{ "Pink", Color3.fromRGB(255, 80, 140) }, { "Violet", Color3.fromRGB(170, 120, 255) },
{ "Mint", Color3.fromRGB(90, 230, 160) }, { "White", Color3.fromRGB(255, 255, 255) },
{ "Yellow", Color3.fromRGB(255, 210, 90) },
}
local S = {
AimEnabled = false, AimMode = "Hold", AimNPCs = false, SilentAim = false, VisCheck = true, TargetPart = "Head", AimKey = Enum.KeyCode.E,
Smooth = 35, Predict = false, TrigEnabled = false, TrigDelay = 60, HitChance = 80,
SilentOffX = 0, SilentOffY = 0, AimMethod = "Raycast", SilentSpread = 0.3, ShotOnly = false, RedirectMs = 300, TrigPart = true, AutoLoad = false, AutoSave = false, Probe = false,
FovShow = true, FovRadius = 120, FovFill = false, FovColor = PALETTE[4][2],
Priority = "Crosshair", AimTeam = false, AimFriends = false, AimMatchTeam = false, AimMatchGame = false,
Esp = true, Box = true, Tracer = true, TracerOrigin = "Bottom", Name = true, Health = true, Dist = true,
MaxDist = 1500, EspTeam = false, EspMatchTeam = false, EspMatchGame = false, HideDead = true, EspColor = PALETTE[1][2], EspTracerColor = PALETTE[1][2], EspTextColor = PALETTE[1][2],
Skeleton = false, EspSkelColor = PALETTE[4][2], TargetName = "",
BoxStyle = "Full", BoxFill = false, EspFillColor = PALETTE[1][2], EspFillTrans = 0.75,
WorldSky = false, WorldSkyAll = "", WorldSkyBk = "", WorldSkyDn = "", WorldSkyFt = "", WorldSkyLf = "", WorldSkyRt = "", WorldSkyUp = "",
WorldSounds = false, WorldSoundFind = false, WorldShotId = "rbxassetid://5859316293", WorldKillId = "rbxassetid://7361085557", WorldShotVol = 2.5, WorldKillVol = 2.5,
AutoFire = false, AutoIgnoreFov = true, AutoVis = true, AutoRange = 300, AutoDelay = 0, AutoEquip = true, AutoAim = "Smart",
Fly = false, FlySpeed = 80, FlyKey = Enum.KeyCode.F, ClickTP = false, TPWalk = false, TPWalkSpeed = 40, FlyPanel = false, TPWalkPanel = false,
Hitbox = false, HitboxSize = 8, HbEnemiesOnly = true, Chams = true, ChamsFill = Color3.fromRGB(170, 50, 255),
ChamsOutline = Color3.new(1, 1, 1), ChamsTrans = 0.35, ChamsThick = 0.05,
EspChams = false, EspChamsFill = Color3.fromRGB(105, 205, 255), EspChamsTrans = 0.22,
MenuKey = Enum.KeyCode.RightControl, Watermark = true, Notifs = true, ConfigName = "default",
}
local DEFAULTS = {}
for k, v in pairs(S) do DEFAULTS[k] = v end
local TABS = {
{ "Aimbot",
{ { "Aimbot", { "toggle", "Enable Aimbot", "AimEnabled" }, { "toggle", "Silent Aim", "SilentAim" },
{ "toggle", "Visible Check", "VisCheck" }, { "drop", "Target Part", { "Head", "Torso", "Closest" }, "TargetPart" },
{ "drop", "Aim Mode", { "Hold", "Always" }, "AimMode" }, { "bind", "Aim Key", "AimKey" }, { "slider", "Smoothness", 0, 100, 35, "Smooth", "%" },
{ "toggle", "Prediction", "Predict" } },
{ "Triggerbot", { "toggle", "Enable Triggerbot", "TrigEnabled" }, { "slider", "Delay", 0, 500, 60, "TrigDelay", " ms" },
{ "slider", "Hit Chance", 1, 100, 80, "HitChance", "%" },
{ "toggle", "Aim At Target Part", "TrigPart" },
{ "slider", "Redirect Window", 50, 800, 300, "RedirectMs", " ms" } },
{ "Auto Fire", { "toggle", "Enable Auto Fire", "AutoFire" }, { "toggle", "Auto Equip Gun", "AutoEquip" },
{ "drop", "Fire At", { "Smart", "Selected Part", "Focus Point" }, "AutoAim" }, { "toggle", "Ignore FOV", "AutoIgnoreFov" },
{ "toggle", "Visible Only", "AutoVis" }, { "slider", "Range", 50, 1500, 300, "AutoRange", " st", 10 },
{ "slider", "Delay", 0, 500, 0, "AutoDelay", " ms" } },
{ "Method", { "drop", "Aim Method", { "Raycast", "Mouse" }, "AimMethod" }, { "toggle", "Only On Shot", "ShotOnly" },
{ "toggle", "Log Weapon Calls", "Probe" } } },
{ { "FOV Circle", { "toggle", "Show Circle", "FovShow" }, { "slider", "Radius", 20, 400, 120, "FovRadius", " px" },
{ "toggle", "Filled", "FovFill" }, { "color", "Color", "FovColor", 4 } },
{ "Targeting", { "drop", "Priority", { "Distance", "Health", "Crosshair" }, "Priority" },
{ "toggle", "Team Check", "AimTeam" }, { "toggle", "Ignore Friends", "AimFriends" }, { "toggle", "Target NPCs", "AimNPCs" },
{ "textbox", "Target Player", "TargetName", "name (optional)" },
{ "toggle", "Match: Hide Teammates", "AimMatchTeam" }, { "toggle", "Match: Same Game Only", "AimMatchGame" } },
{ "Silent Offset", { "slider", "X Offset", -3, 3, 0, "SilentOffX", " st", 0.05 },
{ "slider", "Y Offset", -3, 3, 0, "SilentOffY", " st", 0.05 },
{ "slider", "Spread", 0, 1.5, 0.3, "SilentSpread", " st", 0.05 }, { "button", "Zero Offset" } },
{ "Preview", { "preview" } } } },
{ "Visuals",
{ { "ESP", { "toggle", "Enable ESP", "Esp" }, { "toggle", "Boxes", "Box" }, { "drop", "Box Style", { "Full", "Corner" }, "BoxStyle" },
{ "toggle", "Box Fill", "BoxFill" }, { "slider", "Fill Transparency", 0, 1, 0.75, "EspFillTrans", "", 0.05 }, { "toggle", "Tracers", "Tracer" },
{ "drop", "Tracer Origin", { "Bottom", "Center", "Top" }, "TracerOrigin" }, { "toggle", "Names", "Name" },
{ "toggle", "Health", "Health" }, { "toggle", "Distance", "Dist" }, { "toggle", "Skeleton", "Skeleton" } } },
{ { "Filters", { "slider", "Max Distance", 100, 5000, 1500, "MaxDist", " st" }, { "toggle", "Team Check", "EspTeam" },
{ "toggle", "Match: Hide Teammates", "EspMatchTeam" }, { "toggle", "Match: Same Game Only", "EspMatchGame" } },
{ "Player Chams", { "toggle", "Enable Player Chams", "EspChams" }, { "color", "Chams Color", "EspChamsFill" },
{ "slider", "Chams Transparency", 0, 1, 0.22, "EspChamsTrans", "", 0.05 } },
{ "Colors", { "color", "Box Color", "EspColor" }, { "color", "Fill Color", "EspFillColor" }, { "color", "Tracer Color", "EspTracerColor" },
{ "color", "Text Color", "EspTextColor" },
{ "color", "Skeleton Color", "EspSkelColor" } } } },
{ "Hitbox",
{ { "Hitbox Expander", { "toggle", "Enable Hitbox Expander", "Hitbox" }, { "slider", "Size", 2, 40, 8, "HitboxSize", " st" },
{ "toggle", "Enemies Only", "HbEnemiesOnly" } } },
{ { "Chams", { "toggle", "Show Chams", "Chams" }, { "color", "Fill Color", "ChamsFill" }, { "color", "Outline Color", "ChamsOutline" },
{ "slider", "Fill Transparency", 0, 1, 0.35, "ChamsTrans", "", 0.05 },
{ "slider", "Outline Thickness", 0.01, 0.15, 0.05, "ChamsThick", " st", 0.01 } } } },
{ "Movement",
{ { "Fly", { "toggle", "Enable Fly", "Fly" }, { "slider", "Fly Speed", 20, 500, 80, "FlySpeed", " st/s", 10 },
{ "bind", "Fly Key", "FlyKey" }, { "toggle", "Click TP", "ClickTP" }, { "button", "Toggle Fly Menu" } } },
{ { "TPWalk", { "toggle", "Enable TPWalk", "TPWalk" }, { "slider", "TPWalk Speed", 10, 200, 40, "TPWalkSpeed", " st/s", 5 },
{ "button", "Toggle TPWalk Menu" } } } },
{ "World",
{ { "Skybox", { "toggle", "Custom Skybox", "WorldSky" }, { "textbox", "All Faces", "WorldSkyAll", "asset id" },
{ "textbox", "Back", "WorldSkyBk", "asset id" }, { "textbox", "Down", "WorldSkyDn", "asset id" },
{ "textbox", "Front", "WorldSkyFt", "asset id" }, { "textbox", "Left", "WorldSkyLf", "asset id" },
{ "textbox", "Right", "WorldSkyRt", "asset id" }, { "textbox", "Up", "WorldSkyUp", "asset id" } } },
{ { "Gun Sounds", { "toggle", "Custom Gun Sounds", "WorldSounds" }, { "textbox", "Gunshot Sound", "WorldShotId", "asset id" },
{ "slider", "Gunshot Volume", 0, 10, 2.5, "WorldShotVol", "", 0.1 }, { "textbox", "Gunkill Sound", "WorldKillId", "asset id" },
{ "slider", "Gunkill Volume", 0, 10, 2.5, "WorldKillVol", "", 0.1 }, { "toggle", "Find Playing Sounds", "WorldSoundFind" } } } },
{ "Misc",
{ { "Interface", { "bind", "Menu Key", "MenuKey" }, { "toggle", "Watermark", "Watermark" },
{ "toggle", "Notifications", "Notifs" } } },
{ { "Config", { "drop", "Config", { "default", "legit", "rage" }, "ConfigName" }, { "toggle", "Auto Load On Start", "AutoLoad" }, { "toggle", "Auto Save Changes", "AutoSave" }, { "button", "Save Config" },
{ "button", "Load Config" }, { "button", "Reset Settings" } } } },
}
local orders = setmetatable({}, { __mode = "k" })
local function new(class, props, parent)
local o = Instance.new(class)
for k, v in pairs(props) do o[k] = v end
if parent then
if o:IsA("GuiObject") and props.LayoutOrder == nil then
orders[parent] = (orders[parent] or 0) + 1
o.LayoutOrder = orders[parent]
end
o.Parent = parent
end
return o
end
local function round(o, r) return new("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function stroke(o, color, thickness)
return new("UIStroke", { Color = color, Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end
local function tween(o, props, t)
TweenService:Create(o, TweenInfo.new(t or 0.15, Enum.EasingStyle.Quad), props):Play()
end
local function isPointer(i)
return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local function isMove(i)
return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end
local function vlist(o, pad)
return new("UIListLayout", { Padding = UDim.new(0, pad), SortOrder = Enum.SortOrder.LayoutOrder }, o)
end
local playerGui = lp:WaitForChild("PlayerGui")
local function mount(gui)
local sources = {
function() return game:GetService("CoreGui") end,
function() return gethui and gethui() end,
function() return playerGui end,
}
for _, source in ipairs(sources) do
local okGet, parent = pcall(source)
if okGet and typeof(parent) == "Instance" and pcall(function() gui.Parent = parent end) and gui.Parent == parent then
return parent
end
end
return nil
end
local hud = new("ScreenGui", { Name = "BobaHud", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 50 })
local home = mount(hud)
if not home then error("boba.cc: no GUI parent accepted the HUD") end
local fov = new("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, BorderSizePixel = 0,
}, hud)
round(fov, 999)
local fovStroke = stroke(fov, S.FovColor, 1.5)
local function applyFov()
fov.Visible = S.FovShow
fov.Size = UDim2.fromOffset(S.FovRadius * 2, S.FovRadius * 2)
fov.BackgroundColor3 = S.FovColor
fov.BackgroundTransparency = S.FovFill and 0.88 or 1
fovStroke.Color = S.FovColor
end
applyFov()
local wm = new("Frame", {
Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X,
BackgroundColor3 = T.Bg, BorderSizePixel = 0,
}, hud)
round(wm, 4)
stroke(wm, T.Line)
new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, wm)
local wmText = new("TextLabel", {
Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = "boba.cc",
Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = T.Text,
}, wm)
local wmLine = new("Frame", { Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = T.Accent, BorderSizePixel = 0 }, wm)
new("UIGradient", { Color = ColorSequence.new(T.Accent, T.Accent2) }, wmLine)
local function humanoidOf(p)
local char = p.Character
return char and char:FindFirstChildOfClass("Humanoid")
end
local function sameTeam(p)
return lp.Team ~= nil and p.Team == lp.Team
end
local friendCache = {}
local function isFriend(p)
local v = friendCache[p]
if v == nil then
friendCache[p] = false
task.spawn(function()
local ok, res = pcall(lp.IsFriendsWith, lp, p.UserId)
friendCache[p] = ok and res == true
end)
return false
end
return v
end
local npcCache, npcStamp = {}, 0
local matchAllows
local function targets()
local list = {}
for _, p in ipairs(Players:GetPlayers()) do
if p ~= lp and p.Character then table.insert(list, { player = p, char = p.Character }) end
end
if S.AimNPCs then
if os.clock() - npcStamp > 1 then
npcStamp = os.clock()
table.clear(npcCache)
for _, d in ipairs(workspace:GetDescendants()) do
local m = d:IsA("Humanoid") and d.Parent
if m and m:IsA("Model") and m ~= lp.Character and not Players:GetPlayerFromCharacter(m) then
table.insert(npcCache, m)
end
end
end
for _, m in ipairs(npcCache) do
if m.Parent then table.insert(list, { char = m }) end
end
end
return list
end
local function lockedOut(p)
local q = S.TargetName
if q == "" then return false end
q = string.lower(q)
return not (string.find(string.lower(p.Name), q, 1, true) or string.find(string.lower(p.DisplayName), q, 1, true))
end
local function targetOK(t)
local hum = t.char:FindFirstChildOfClass("Humanoid")
if not hum or hum.Health <= 0 then return nil end
local p = t.player
if p then
if S.AimTeam and sameTeam(p) then return nil end
if not matchAllows(p, S.AimMatchTeam, S.AimMatchGame) then return nil end
if S.AimFriends and isFriend(p) then return nil end
if lockedOut(p) then return nil end
elseif S.TargetName ~= "" then
return nil
end
return hum
end
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local visParams = RaycastParams.new()
visParams.FilterType = Enum.RaycastFilterType.Exclude
local visFor = { char = nil, me = nil, second = RaycastParams.new() }
visFor.second.FilterType = Enum.RaycastFilterType.Exclude
local function visible(cam, part, char)
local me = lp.Character
if visFor.char ~= char or visFor.me ~= me then
visFor.char, visFor.me = char, me
visParams.FilterDescendantsInstances = me and { char, me } or { char }
end
local root = me and me:FindFirstChild("HumanoidRootPart")
local from = root and root.Position or cam.CFrame.Position
local delta = part.Position - from
local hit = workspace:Raycast(from, delta, visParams)
if not hit then return true end
local list
for _ = 1, 4 do
local inst = hit.Instance
if inst.ClassName == "Terrain" or inst.Transparency < 1 then return false end
list = list or (me and { char, me } or { char })
list[#list + 1] = inst
visFor.second.FilterDescendantsInstances = list
hit = workspace:Raycast(from, delta, visFor.second)
if not hit then return true end
end
return false
end
local function aimPartOf(char, cam, center)
local head = char:FindFirstChild("Head")
local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
if S.TargetPart == "Head" then return head or torso end
if S.TargetPart == "Torso" then return torso or head end
local best, bestD
for _, part in ipairs({ head or torso, torso or head }) do
local v = cam:WorldToViewportPoint(part.Position)
local d = (Vector2.new(v.X, v.Y) - center).Magnitude
if not bestD or d < bestD then best, bestD = part, d end
end
return best
end
local function pickTarget(cam)
local center = cam.ViewportSize / 2
local best, bestScore
for _, t in ipairs(targets()) do
local hum = targetOK(t)
local part = hum and aimPartOf(t.char, cam, center)
if part then
local v = cam:WorldToViewportPoint(part.Position)
if v.Z > 0 then
local d2 = (Vector2.new(v.X, v.Y) - center).Magnitude
if d2 <= S.FovRadius and (not S.VisCheck or visible(cam, part, t.char)) then
local score = d2
if S.Priority == "Distance" then
score = v.Z
elseif S.Priority == "Health" then
score = hum.Health
end
if not bestScore or score < bestScore then best, bestScore = part, score end
end
end
end
end
return best
end
local silent = { armed = false, hooked = { index = false, namecall = false }, matchState = nil }
local findMatchState
local trig = { target = nil, since = 0, allowed = false, last = 0, force = nil, hookFailed = {}, nextScan = 0 }
local fireWatch = { tool = nil, conn = nil, untilT = 0, weapon = nil, root = nil }
local SHOT_WINDOW = 0.08
local shot = { start = -1, rx = 0, ry = 0 }
local aim = { part = nil, t = -1, nextScan = 0 }
local function bell() return (math.random() + math.random() + math.random() - 1.5) / 1.5 end
local ensureHook
local function methodKind() return S.AimMethod == "Raycast" and "namecall" or "index" end
local function triggerKind() return trig.hookFailed.namecall and "index" or "namecall" end
local probeCount, probeStamp = 0, 0
local function probeLog(text)
if not S.Probe then return end
local now = os.clock()
if now - probeStamp > 1 then probeStamp, probeCount = now, 0 end
probeCount += 1
if probeCount <= 12 then print("[boba probe] " .. text) end
end
local function silentCenter(cam)
if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter or not UserInputService.MouseEnabled then
return cam.ViewportSize / 2
end
return UserInputService:GetMouseLocation()
end
local function silentEligible(p)
local ms = silent.matchState
if not ms then return false end
local ok, res = pcall(function() return ms.sameGame(p, lp) and not ms.sameTeam(p, lp) end)
return ok and res == true
end
silent.clearParams = RaycastParams.new()
silent.clearParams.FilterType = Enum.RaycastFilterType.Exclude
local function clearShot(origin, part, targetChar)
local ms = silent.matchState
local okId, matchId = pcall(ms.getMatchId, lp)
local maps = workspace:FindFirstChild("ActiveMaps")
local map = okId and type(matchId) == "string" and maps and maps:FindFirstChild(matchId) or nil
local ignore = { lp.Character }
local params = silent.clearParams
local delta = part.Position - origin
for _ = 1, 12 do
params.FilterDescendantsInstances = ignore
local hit = workspace:Raycast(origin, delta, params)
if not hit then return true end
local inst = hit.Instance
if inst:IsDescendantOf(targetChar) then return true end
local model = inst:FindFirstAncestorOfClass("Model")
local owner = model and Players:GetPlayerFromCharacter(model)
if owner then
if silentEligible(owner) then return false end
table.insert(ignore, model)
elseif map and inst:IsDescendantOf(map) and inst.Transparency >= 1 then
table.insert(ignore, inst)
else
return false
end
end
return false
end
local function pickSilentTarget(cam, origin, center)
local best, bestScore
for _, p in ipairs(Players:GetPlayers()) do
local char = p ~= lp and p.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
if hum and hum.Health > 0 and silentEligible(p) and not (S.AimFriends and isFriend(p)) and not lockedOut(p) then
local part = aimPartOf(char, cam, center)
if part then
local v = cam:WorldToViewportPoint(part.Position)
local d2 = (Vector2.new(v.X, v.Y) - center).Magnitude
if v.Z > 0 and d2 <= S.FovRadius then
local score = d2
if S.Priority == "Distance" then
score = (part.Position - origin).Magnitude
elseif S.Priority == "Health" then
score = hum.Health
end
if (not bestScore or score < bestScore) and (not S.VisCheck or clearShot(origin, part, char)) then
best, bestScore = part, score
end
end
end
end
end
return best
end
local function silentPart()
local cam = workspace.CurrentCamera
local char = lp.Character
local root = char and char:FindFirstChild("HumanoidRootPart")
if not (cam and root) then return nil end
return pickSilentTarget(cam, root.Position, silentCenter(cam))
end
local function shotPoint(part, cam, legit)
local pos = part.Position
if legit and S.SilentAim and cam then
local cf = cam.CFrame
local sp = math.clamp(S.SilentSpread, 0, 1.5)
local x = math.clamp(S.SilentOffX, -3, 3) + shot.rx * sp
local y = math.clamp(S.SilentOffY, -3, 3) + shot.ry * sp
pos += cf.RightVector * x + cf.UpVector * y
end
return pos
end
local function silentPoint()
local part = silentPart()
return part and shotPoint(part, workspace.CurrentCamera, true) or nil
end
local isMouseDown = UserInputService.IsMouseButtonPressed
local function firingNow()
if not S.ShotOnly then return true end
if isMouseDown(UserInputService, Enum.UserInputType.MouseButton1) then return true end
return os.clock() <= fireWatch.untilT
end
local function liveFire()
if trig.force ~= nil then return true end
if isMouseDown(UserInputService, Enum.UserInputType.MouseButton1) then return true end
return os.clock() <= fireWatch.untilT
end
local function overridePoint()
local now = os.clock()
local f = trig.force
if f then
if now <= f.untilT then
if f.hold then
local part = f.part
if part and part.Parent then return part.CFrame * f.offset end
return f.pos
end
if not f.used then
f.used = true
f.untilT = math.min(f.untilT, now + 0.06)
end
return f.pos
end
trig.force = nil
end
if S.SilentAim and silent.armed and firingNow() then
local part = aim.part
if part and part.Parent and now - aim.t < 0.15 then
if now - shot.start > SHOT_WINDOW then
shot.start = now
shot.rx, shot.ry = bell(), bell()
end
return shotPoint(part, workspace.CurrentCamera, true)
end
end
return nil
end
local function scanAim(now)
if not (S.SilentAim and silent.armed and fireWatch.weapon) then
aim.part = nil
return
end
if now < aim.nextScan then return end
aim.nextScan = now + 0.033
aim.part, aim.t = silentPart(), now
end
local function freshAimPart(now)
local part = aim.part
if part and part.Parent and now - aim.t < 0.15 then return part end
return nil
end
conns[#conns + 1] = UserInputService.InputBegan:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
fireWatch.untilT = os.clock() + S.RedirectMs / 1000
end
end)
local function equippedWeapon()
local char = lp.Character
local tool = char and char:FindFirstChildOfClass("Tool")
if tool and tool:FindFirstChild("fire") and tool:FindFirstChild("showBeam") then return tool end
return nil
end
local function watchTool()
fireWatch.weapon = equippedWeapon()
local char = lp.Character
fireWatch.root = char and char:FindFirstChild("HumanoidRootPart")
local tool = lp.Character and lp.Character:FindFirstChildOfClass("Tool")
if tool == fireWatch.tool then return end
if fireWatch.conn then fireWatch.conn:Disconnect() end
fireWatch.tool, fireWatch.conn = tool, nil
if tool then
fireWatch.conn = tool.Activated:Connect(function() fireWatch.untilT = os.clock() + S.RedirectMs / 1000 end)
end
end
local function weaponScript(tool)
if not getcallingscript then return true, false end
local ok, cs = pcall(getcallingscript)
cs = ok and cs or nil
if cs == nil then return true, false end
local a = cs
for _ = 1, 6 do
if a == tool then return true, true end
a = a.Parent
if a == nil then break end
end
return false, true
end
local function sharedHook(kind, handler)
local hooks = genv.BobaHooks
if not hooks then
hooks = {}
genv.BobaHooks = hooks
end
local box = hooks[kind]
if not box then
box = {}
box.original = hookmetamethod(game, kind == "namecall" and "__namecall" or "__index", newcclosure(function(...)
local h = box.handler
if h then return h(box.original, ...) end
return box.original(...)
end))
hooks[kind] = box
end
box.handler = handler
end
local function installIndexHook()
local mouse = lp:GetMouse()
sharedHook("index", function(original, self, key)
if alive and self == mouse and (key == "Hit" or key == "UnitRay" or key == "Target") and not checkcaller() then
local redirect = (S.SilentAim and S.AimMethod == "Mouse") or (trig.force ~= nil and trig.hookFailed.namecall == true)
if redirect or S.Probe then
local tool = fireWatch.weapon
if tool and weaponScript(tool) then
probeLog("weapon read Mouse." .. key)
if redirect and key ~= "Target" then
local ok, pos = pcall(overridePoint)
if ok and pos then
if key == "Hit" then return CFrame.new(pos) end
local ur = original(self, key)
local d = pos - ur.Origin
if d.Magnitude > 0.01 then return Ray.new(ur.Origin, d.Unit) end
end
end
end
end
end
return original(self, key)
end)
end
local RAY_METHODS = { Raycast = true, FindPartOnRay = true, FindPartOnRayWithIgnoreList = true, FindPartOnRayWithWhitelist = true }
local function describeRay(method, args)
local origin = method == "Raycast" and args[1] or (typeof(args[1]) == "Ray" and args[1].Origin or nil)
if typeof(origin) ~= "Vector3" then return "workspace:" .. method .. " (origin is not a Vector3)" end
local root, cam = fireWatch.root, workspace.CurrentCamera
return string.format("workspace:%s origin %.1f st from root, %.1f st from camera, MouseBehavior=%s", method,
root and (origin - root.Position).Magnitude or -1, cam and (origin - cam.CFrame.Position).Magnitude or -1,
UserInputService.MouseBehavior.Name)
end
local function rayShape(method, a1, a2)
if method == "Raycast" then
if typeof(a1) == "Vector3" and typeof(a2) == "Vector3" then return a1, a2 end
return nil
end
if typeof(a1) == "Ray" then return a1.Origin, a1.Direction end
return nil
end
local function looksLikeShot(origin, dir, loose)
if dir.Magnitude < 0.01 then return false, false end
local cam = workspace.CurrentCamera
if cam then
local u, lv = dir.Unit, cam.CFrame.LookVector
if u.X * lv.X + u.Y * lv.Y + u.Z * lv.Z < (loose and -0.6 or 0.2) then return false, false end
end
local root = fireWatch.root
local nearRoot = root ~= nil and (origin - root.Position).Magnitude <= 8
local nearCam = cam ~= nil and (origin - cam.CFrame.Position).Magnitude <= 4
return nearRoot, nearCam
end
local function redirectRay(method, args, origin, dir)
local pos = overridePoint()
if not pos then return false end
local d = pos - origin
if d.Magnitude < 0.01 then return false end
local nd = d.Unit * dir.Magnitude
if method == "Raycast" then args[2] = nd else args[1] = Ray.new(origin, nd) end
return true
end
local function decideRay(method, ...)
local redirect = trig.force ~= nil or (S.SilentAim and S.AimMethod == "Raycast")
local origin, dir = rayShape(method, ...)
if origin == nil then return nil end
local forced = trig.force
local nearRoot, nearCam = looksLikeShot(origin, dir, forced ~= nil and forced.loose == true)
local shotLike = nearRoot or nearCam
if not ((shotLike and redirect) or S.Probe) then return nil end
if checkcaller() then return nil end
local isWeapon, known = weaponScript(fireWatch.weapon)
if not isWeapon then return nil end
local args = table.pack(...)
if S.Probe then
probeLog(describeRay(method, args) .. (shotLike and (known and " [shot-like, weapon script]" or " [shot-like, caller unknown]") or " [not shot-like, left alone]"))
end
if not (shotLike and redirect) then return nil end
local firing = liveFire()
if nearRoot then
if not firing and (not known or S.ShotOnly) then return nil end
elseif not (known and firing) then
return nil
end
if redirectRay(method, args, origin, dir) then return args end
return nil
end
local function installNamecallHook()
sharedHook("namecall", function(original, self, ...)
local method = getnamecallmethod()
if RAY_METHODS[method] then
if self == workspace and alive and fireWatch.weapon and (trig.force ~= nil or S.Probe or (S.SilentAim and S.AimMethod == "Raycast")) then
local ok, args = pcall(decideRay, method, ...)
if setnamecallmethod then setnamecallmethod(method) end
if ok and args then return original(self, table.unpack(args, 1, args.n)) end
end
elseif S.Probe and method == "FireServer" and alive and fireWatch.weapon then
pcall(function(...)
if not checkcaller() and typeof(self) == "Instance" and self.Parent == fireWatch.weapon then
local args = table.pack(...)
local parts = {}
for i = 1, args.n do parts[i] = typeof(args[i]) .. ":" .. string.sub(tostring(args[i]), 1, 48) end
probeLog(self.Name .. ":FireServer(" .. table.concat(parts, ", ") .. ")")
end
end, ...)
if setnamecallmethod then setnamecallmethod(method) end
end
return original(self, ...)
end)
end
local aimHeld = false
local aimBtn = new("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -24, 0.5, 0), Size = UDim2.fromOffset(64, 64),
BackgroundColor3 = T.Bg, BackgroundTransparency = 0.15, Text = "AIM", Font = Enum.Font.GothamBold, TextSize = 14,
TextColor3 = T.Accent, AutoButtonColor = false, BorderSizePixel = 0, Visible = false,
}, hud)
round(aimBtn, 32)
stroke(aimBtn, T.Accent, 1.5)
aimBtn.InputBegan:Connect(function(i)
if isPointer(i) then
aimHeld = true
aimBtn.BackgroundColor3 = T.Accent
aimBtn.TextColor3 = T.Bg
end
end)
conns[#conns + 1] = UserInputService.InputEnded:Connect(function(i)
if isPointer(i) and aimHeld then
aimHeld = false
aimBtn.BackgroundColor3 = T.Bg
aimBtn.TextColor3 = T.Accent
end
end)
RunService:BindToRenderStep("BobaAim", Enum.RenderPriority.Camera.Value + 1, function()
aimBtn.Visible = S.AimEnabled and S.AimMode == "Hold"
if not S.AimEnabled then return end
if not (S.AimMode == "Always" or aimHeld or UserInputService:IsKeyDown(S.AimKey)) then return end
local cam = workspace.CurrentCamera
if not cam then return end
local part = pickTarget(cam)
if not part then return end
local pos = part.Position
if S.Predict then pos += part.AssemblyLinearVelocity * 0.1 end
local alpha = math.clamp(1 - S.Smooth / 100, 0.02, 1)
cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, pos), alpha)
end)
local function weaponClear(point, model)
local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
if not root then return true end
local delta = point - root.Position
if delta.Magnitude < 0.05 then return true end
rayParams.FilterDescendantsInstances = { lp.Character }
local hit = workspace:Raycast(root.Position, delta.Unit * (delta.Magnitude + 2), rayParams)
return hit == nil or hit.Instance:IsDescendantOf(model)
end
local BODY_PARTS = {
"Head", "UpperTorso", "Torso", "LowerTorso", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand",
"Left Arm", "Right Arm", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot", "Left Leg", "Right Leg",
}
local function visibleDist(cam, d, char, center)
if not (d:IsA("BasePart") and d.CanQuery ~= false and d.Transparency < 1) then return nil end
if not visible(cam, d, char) then return nil end
local v = cam:WorldToViewportPoint(d.Position)
if v.Z <= 0 then return nil end
return (Vector2.new(v.X, v.Y) - center).Magnitude
end
local function anyVisiblePart(char, cam, center, firstOnly)
local best, bestD, haveBody = nil, nil, false
for _, name in ipairs(BODY_PARTS) do
local d = char:FindFirstChild(name)
if d then
haveBody = true
local dist = visibleDist(cam, d, char, center)
if dist then
if firstOnly then return d end
if not bestD or dist < bestD then best, bestD = d, dist end
end
end
end
if haveBody then return best end
for _, d in ipairs(char:GetDescendants()) do
local dist = visibleDist(cam, d, char, center)
if dist then
if firstOnly then return d end
if not bestD or dist < bestD then best, bestD = d, dist end
end
end
return best
end
local function intelligentPart(char, cam, center)
local part = aimPartOf(char, cam, center)
if part and visible(cam, part, char) then return part end
return anyVisiblePart(char, cam, center, true) or part
end
local function triggerShot(cam)
if S.SilentAim and silent.armed then
local part = freshAimPart(os.clock())
if not part then return nil end
return part.Parent, shotPoint(part, cam, true)
end
local c = silentCenter(cam)
local ray = cam:ViewportPointToRay(c.X, c.Y)
rayParams.FilterDescendantsInstances = lp.Character and { lp.Character } or {}
local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, rayParams)
local model = hit and hit.Instance:FindFirstAncestorOfClass("Model")
local p = model and Players:GetPlayerFromCharacter(model)
local t
if model then
if p then
if p ~= lp then t = { player = p, char = model } end
elseif S.AimNPCs and model:FindFirstChildOfClass("Humanoid") then
t = { char = model }
end
end
if not (t and targetOK(t)) then return nil end
local point = hit.Position
if S.TrigPart then
local okP, part = pcall(intelligentPart, model, cam, c)
if okP and part then point = shotPoint(part, cam, false) end
end
if S.VisCheck and not weaponClear(point, model) then return nil end
return model, point
end
local auto = { nextScan = 0, target = nil, since = 0, weapon = nil, readyAt = 0, msStamp = -10 }
local focusParams = RaycastParams.new()
focusParams.FilterType = Enum.RaycastFilterType.Include
local function autoAimPoint(char, cam, center)
if S.AutoAim == "Selected Part" then
local part = aimPartOf(char, cam, center)
return part, part and part.Position
elseif S.AutoAim == "Focus Point" then
focusParams.FilterDescendantsInstances = { char }
local ray = cam:ViewportPointToRay(center.X, center.Y)
local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, focusParams)
if hit and hit.Instance.Name ~= "ExpandedHitbox" then return hit.Instance, hit.Position end
local part = anyVisiblePart(char, cam, center) or aimPartOf(char, cam, center)
return part, part and part.Position
end
local part = intelligentPart(char, cam, center)
return part, part and part.Position
end
local equipStamp = 0
local function equipGun(now)
local backpack = lp:FindFirstChildOfClass("Backpack")
local hum = humanoidOf(lp)
if not (backpack and hum and hum.Health > 0) then return false end
for _, item in ipairs(backpack:GetChildren()) do
if item:IsA("Tool") and item:FindFirstChild("fire") and item:FindFirstChild("showBeam") then
if now - equipStamp >= 0.5 then
equipStamp = now
hum:EquipTool(item)
end
return true
end
end
return false
end
local function autoMatchState()
if silent.matchState then return silent.matchState end
local now = os.clock()
if now - auto.msStamp < 2 then return nil end
auto.msStamp = now
silent.matchState = findMatchState()
return silent.matchState
end
local function autoEligible(p)
if autoMatchState() then return silentEligible(p) end
return matchAllows(p, true, true)
end
local function autoClear(point, part, char)
local ms = autoMatchState()
local root = fireWatch.root
if ms and root and part then
local ok, res = pcall(clearShot, root.Position, part, char)
if ok then return res end
end
return weaponClear(point, char)
end
local function autoFireShot(cam)
local root = fireWatch.root
if not root then return nil end
local origin = root.Position
local center = silentCenter(cam)
local bestChar, bestPart, bestPoint, bestScore
for _, t in ipairs(targets()) do
local hum = targetOK(t)
local theirRoot = hum and hum.RootPart
if theirRoot and (theirRoot.Position - origin).Magnitude > S.AutoRange + 12 then hum = nil end
local okP, part, point = false, nil, nil
if hum then okP, part, point = pcall(autoAimPoint, t.char, cam, center) end
if okP and part and point and (not t.player or autoEligible(t.player)) then
local d = (point - origin).Magnitude
local score = t.char == auto.target and d - 4 or d
if d <= S.AutoRange and (not bestScore or score < bestScore) then
local inFov = true
if not S.AutoIgnoreFov then
local v = cam:WorldToViewportPoint(point)
inFov = v.Z > 0 and (Vector2.new(v.X, v.Y) - center).Magnitude <= S.FovRadius
end
if inFov and (not S.AutoVis or autoClear(point, part, t.char)) then
bestChar, bestPart, bestPoint, bestScore = t.char, part, point, score
end
end
end
end
return bestChar, bestPoint, bestPart
end
local function autoFire(now)
local cam = workspace.CurrentCamera
if not (S.AutoFire and cam) then
auto.target = nil
return false
end
if now < auto.nextScan then return auto.target ~= nil end
auto.nextScan = now + 0.03
local me = humanoidOf(lp)
if not (me and me.Health > 0) then
auto.target = nil
return false
end
local char, point, part = autoFireShot(cam)
if not char then
auto.target = nil
return false
end
if auto.target ~= char then auto.target, auto.since = char, now end
local gun = equippedWeapon()
if gun ~= auto.weapon then auto.weapon, auto.readyAt = gun, now + 0.3 end
if S.AutoEquip and not gun and equipGun(now) then return true end
if now >= auto.readyAt and now - auto.since >= S.AutoDelay / 1000 and now - trig.last >= 0.12 then
local tool = gun or (lp.Character and lp.Character:FindFirstChildOfClass("Tool"))
if tool then
if not ensureHook(triggerKind()) then return true end
trig.force = {
pos = point, part = part, offset = part.CFrame:PointToObjectSpace(point), hold = true, loose = true,
untilT = now + S.RedirectMs / 1000,
}
tool:Activate()
trig.last = now
end
end
return true
end
local function trigger(now)
local cam = workspace.CurrentCamera
if not (S.TrigEnabled and cam) then
trig.target = nil
return
end
if now < trig.nextScan then return end
trig.nextScan = now + 0.03
local model, point = triggerShot(cam)
if not model then
trig.target = nil
return
end
if trig.target ~= model then
trig.target, trig.since = model, now
trig.allowed = math.random(100) <= S.HitChance
end
if trig.allowed and now - trig.since >= S.TrigDelay / 1000 and now - trig.last >= 0.12 then
local tool = lp.Character and lp.Character:FindFirstChildOfClass("Tool")
if tool then
if ensureHook(triggerKind()) then
shot.rx, shot.ry = bell(), bell()
local _, fresh = triggerShot(cam)
local fp = fresh or point
if fp then trig.force = { pos = fp, untilT = now + S.RedirectMs / 1000 } end
end
tool:Activate()
trig.last = now
end
end
end
local TEXT_SIZE = 13
local ESP_LINE = 1.5
local atan2 = math.atan2 or math.atan
local entries = {}
local function boxRects(style, w, h, t)
if style == "Corner" then
local c = math.clamp(math.min(w, h) * 0.25, 4, 40)
return {
{ 0, 0, c, t }, { 0, 0, t, c }, { w - c, 0, c, t }, { w - t, 0, t, c },
{ 0, h - t, c, t }, { 0, h - c, t, c }, { w - c, h - t, c, t }, { w - t, h - c, t, c },
}
end
return { { 0, 0, w, t }, { 0, 0, t, h }, false, { w - t, 0, t, h }, { 0, h - t, w, t }, false, false, false }
end
local function lineSegment(a, b)
local d = b - a
return (a + b) / 2, d.Magnitude, math.deg(atan2(d.Y, d.X))
end
local function setLine(frame, a, b, color, thickness)
local mid, length, angle = lineSegment(a, b)
frame.Position = UDim2.fromOffset(mid.X, mid.Y)
frame.Size = UDim2.fromOffset(length, thickness)
frame.Rotation = angle
frame.BackgroundColor3 = color
frame.Visible = true
end
local function newLine(parent)
return new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, Visible = false }, parent)
end
local function newEntry()
local root = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false }, hud)
local fill = new("Frame", { BorderSizePixel = 0, Visible = false }, root)
local box = new("Frame", { BackgroundTransparency = 1, BorderSizePixel = 0 }, root)
local edges = {}
for i = 1, 8 do edges[i] = new("Frame", { BorderSizePixel = 0, Visible = false }, box) end
return {
root = root, fill = fill, box = box, edges = edges, tracer = newLine(root),
info = new("TextLabel", {
AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(260, TEXT_SIZE + 2), BackgroundTransparency = 1,
Font = Enum.Font.GothamMedium, TextSize = TEXT_SIZE, TextStrokeTransparency = 0, TextStrokeColor3 = Color3.new(0, 0, 0),
TextColor3 = S.EspColor, Text = "", Visible = false,
}, root),
}
end
local function hideRoot(root)
if root.Visible then root.Visible = false end
end
local function hide(e)
e.shown = false
pcall(hideRoot, e.root)
end
local function track(p)
if p ~= lp and not entries[p] then entries[p] = newEntry() end
end
local function untrack(p)
friendCache[p] = nil
local e = entries[p]
if not e then return end
entries[p] = nil
pcall(e.root.Destroy, e.root)
end
local R15_BONES = {
{ "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
{ "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
{ "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
{ "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
{ "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
}
local R6_BONES = {
{ "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" }, { "Torso", "Left Leg" }, { "Torso", "Right Leg" },
}
local function jointOnScreen(char, name, cam)
local part = char:FindFirstChild(name)
if not part then return nil end
local v = cam:WorldToViewportPoint(part.Position)
if v.Z <= 0 then return nil end
return Vector2.new(v.X, v.Y)
end
local function drawSkeleton(e, char, cam)
local list = char:FindFirstChild("UpperTorso") and R15_BONES or R6_BONES
e.bones = e.bones or {}
local pts, used = {}, 0
for _, b in ipairs(list) do
local a, c = pts[b[1]], pts[b[2]]
if a == nil then
a = jointOnScreen(char, b[1], cam) or false
pts[b[1]] = a
end
if c == nil then
c = jointOnScreen(char, b[2], cam) or false
pts[b[2]] = c
end
if a and c then
used += 1
local line = e.bones[used]
if not line then
line = newLine(e.root)
e.bones[used] = line
end
setLine(line, a, c, S.EspSkelColor, 1)
end
end
for i = used + 1, #e.bones do e.bones[i].Visible = false end
end
local function resetCache(e)
e.x, e.y, e.w, e.h, e.style, e.col, e.fillCol, e.fillTr = nil, nil, nil, nil, nil, nil, nil, nil
e.tx, e.ty, e.ox, e.oy, e.tcol = nil, nil, nil, nil, nil
e.text, e.textCol, e.ix, e.iy = nil, nil, nil, nil
end
local espReport
local espState = { reportAt = 0, retryAt = 0 }
local function isFiniteNumber(n)
return n == n and n > -1e6 and n < 1e6
end
local function rebuildEntry(e)
local ok, fresh = pcall(newEntry)
if not ok then return end
local oldRoot = e.root
for k, v in pairs(fresh) do e[k] = v end
e.shown, e.bones, e.bonesOn = false, nil, nil
resetCache(e)
pcall(oldRoot.Destroy, oldRoot)
end
local function isDead(hum)
local hp = hum.Health
if not (hp > 0) then return true end
if hum:GetState() == Enum.HumanoidStateType.Dead then return true end
return not hum:IsDescendantOf(workspace)
end
local function drawPlayer(player, e, cam, vp, origin, ox, oy)
local hum = humanoidOf(player)
local root = hum and (hum.RootPart or hum.Parent:FindFirstChild("HumanoidRootPart") or hum.Parent.PrimaryPart)
if not (S.Esp and root and not isDead(hum)) or (S.EspTeam and sameTeam(player))
or not matchAllows(player, S.EspMatchTeam, S.EspMatchGame) then
hide(e)
return
end
local rootPos = root.Position
local dist = (rootPos - cam.CFrame.Position).Magnitude
local top = cam:WorldToViewportPoint(rootPos + Vector3.new(0, 2.8, 0))
local bottom = cam:WorldToViewportPoint(rootPos - Vector3.new(0, 3.2, 0))
if not (dist <= S.MaxDist and top.Z > 0 and bottom.Z > 0) or not (isFiniteNumber(top.X) and isFiniteNumber(top.Y)
and isFiniteNumber(bottom.X) and isFiniteNumber(bottom.Y)) then
hide(e)
return
end
if not e.shown then
e.shown = true
resetCache(e)
end
if not e.root.Visible then e.root.Visible = true end
local h = math.floor(bottom.Y - top.Y)
local w = math.floor(h * 0.55)
local x, y = math.floor(top.X - w / 2), math.floor(top.Y)
local onScreen = h > 0 and h < 8000 and x + w >= 0 and x <= vp.X and y + h >= 0 and y <= vp.Y
local box, fill, info, tracer = e.box, e.fill, e.info, e.tracer
local showBox = onScreen and S.Box
if box.Visible ~= showBox then box.Visible = showBox end
local showFill = onScreen and S.BoxFill
if fill.Visible ~= showFill then fill.Visible = showFill end
if onScreen then
if e.x ~= x or e.y ~= y then
local pos = UDim2.fromOffset(x, y)
fill.Position, box.Position = pos, pos
e.x, e.y = x, y
end
if e.w ~= w or e.h ~= h or e.style ~= S.BoxStyle then
local size = UDim2.fromOffset(w, h)
fill.Size, box.Size = size, size
local rects = boxRects(S.BoxStyle, w, h, ESP_LINE)
for i, edge in ipairs(e.edges) do
local r = rects[i]
edge.Visible = r ~= false
if r then
edge.Position = UDim2.fromOffset(r[1], r[2])
edge.Size = UDim2.fromOffset(r[3], r[4])
end
end
e.w, e.h, e.style = w, h, S.BoxStyle
end
if e.col ~= S.EspColor then
for _, edge in ipairs(e.edges) do edge.BackgroundColor3 = S.EspColor end
e.col = S.EspColor
end
if showFill then
if e.fillCol ~= S.EspFillColor then
fill.BackgroundColor3 = S.EspFillColor
e.fillCol = S.EspFillColor
end
if e.fillTr ~= S.EspFillTrans then
fill.BackgroundTransparency = S.EspFillTrans
e.fillTr = S.EspFillTrans
end
end
elseif e.w then
resetCache(e)
end
if S.Tracer then
local tx, ty = math.floor(bottom.X), math.floor(bottom.Y)
if not tracer.Visible or e.tx ~= tx or e.ty ~= ty or e.ox ~= ox or e.oy ~= oy or e.tcol ~= S.EspTracerColor then
setLine(tracer, origin, Vector2.new(bottom.X, bottom.Y), S.EspTracerColor, 1)
e.tx, e.ty, e.ox, e.oy, e.tcol = tx, ty, ox, oy, S.EspTracerColor
end
elseif tracer.Visible then
tracer.Visible = false
end
local text = ""
if S.Name then text = player.DisplayName end
if S.Dist then text = (text ~= "" and text .. "  |  " or "") .. math.floor(dist) .. " st" end
if S.Health then text = (text ~= "" and text .. "  |  " or "") .. math.ceil(hum.Health) .. " hp" end
local showInfo = onScreen and text ~= ""
if info.Visible ~= showInfo then info.Visible = showInfo end
if showInfo then
if e.text ~= text then
info.Text = text
e.text = text
end
if e.textCol ~= S.EspTextColor then
info.TextColor3 = S.EspTextColor
e.textCol = S.EspTextColor
end
local ix, iy = math.floor(top.X), math.floor(top.Y) - 3
if e.ix ~= ix or e.iy ~= iy then
info.Position = UDim2.fromOffset(ix, iy)
e.ix, e.iy = ix, iy
end
end
if S.Skeleton and onScreen and player.Character then
e.bonesOn = true
drawSkeleton(e, player.Character, cam)
elseif e.bonesOn then
e.bonesOn = false
for _, l in ipairs(e.bones) do l.Visible = false end
end
end
local function update()
local cam = workspace.CurrentCamera
if not cam then return end
wm.Visible = S.Watermark
local vp = cam.ViewportSize
local fovAt = S.SilentAim and silentCenter(cam) or vp / 2
fov.Position = UDim2.fromOffset(fovAt.X, fovAt.Y)
local origin = Vector2.new(vp.X / 2, vp.Y)
if S.TracerOrigin == "Center" then origin = vp / 2 elseif S.TracerOrigin == "Top" then origin = Vector2.new(vp.X / 2, 0) end
local ox, oy = math.floor(origin.X), math.floor(origin.Y)
local now = os.clock()
for player, e in pairs(entries) do
if player.Parent ~= Players then
untrack(player)
elseif not (e.skipUntil and now < e.skipUntil) then
local ok, err = pcall(drawPlayer, player, e, cam, vp, origin, ox, oy)
if ok then
e.fails = nil
else
hide(e)
e.fails = (e.fails or 0) + 1
if e.fails >= 3 then
e.fails, e.skipUntil = nil, now + 1
rebuildEntry(e)
end
if espReport and now - espState.reportAt > 5 then
espState.reportAt = now
espReport(tostring(err))
end
end
end
end
end
local gui = new("ScreenGui", { Name = "BobaMenu", ResetOnSpawn = false, DisplayOrder = 100 })
if not mount(gui) then
hud:Destroy()
error("boba.cc: no GUI parent accepted the menu")
end
local main = new("Frame", {
Size = UDim2.fromOffset(560, 360), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
BackgroundColor3 = T.Bg, BorderSizePixel = 0, Visible = false, ClipsDescendants = true,
}, gui)
round(main, 8)
stroke(main, T.Line)
local scale = new("UIScale", { Scale = 0.94 }, main)
local topLine = new("Frame", { Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = T.Accent, BorderSizePixel = 0, ZIndex = 5 }, main)
new("UIGradient", { Color = ColorSequence.new(T.Accent, T.Accent2) }, topLine)
local bar = new("Frame", { Position = UDim2.fromOffset(0, 2), Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1 }, main)
new("TextLabel", {
Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -50, 1, 0), BackgroundTransparency = 1, RichText = true,
Text = '<font color="rgb(236,112,196)"><b>boba</b></font>.cc   <font color="rgb(135,130,160)">v1.4.2</font>',
Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
}, bar)
local closeBtn = new("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(22, 22),
BackgroundColor3 = T.Panel, Text = "X", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.Muted,
AutoButtonColor = false, BorderSizePixel = 0,
}, bar)
round(closeBtn, 4)
do
local dragging, dragStart, startPos
bar.InputBegan:Connect(function(i)
if isPointer(i) then
dragging, dragStart, startPos = true, i.Position, main.Position
i.Changed:Connect(function()
if i.UserInputState == Enum.UserInputState.End then dragging = false end
end)
end
end)
conns[#conns + 1] = UserInputService.InputChanged:Connect(function(i)
if dragging and isMove(i) then
local d = i.Position - dragStart
main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
end
end)
end
local toastBox = new("Frame", {
AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16), Size = UDim2.fromOffset(230, 300), BackgroundTransparency = 1,
}, gui)
new("UIListLayout", {
Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Bottom,
}, toastBox)
local function notify(text)
if not S.Notifs then return end
local f = new("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = T.Panel, BorderSizePixel = 0 }, toastBox)
round(f, 5)
stroke(f, T.Line)
new("Frame", { Position = UDim2.fromOffset(5, 5), Size = UDim2.new(0, 3, 1, -10), BackgroundColor3 = T.Accent, BorderSizePixel = 0 }, f)
new("TextLabel", {
Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -20, 1, 0), BackgroundTransparency = 1, Text = text,
Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
}, f)
task.delay(2.4, function() f:Destroy() end)
end
local startupErrors = 0
espReport = function(msg) notify("ESP error: " .. string.sub(msg, 1, 90)) end
local function safely(name, fn)
local ok, err = pcall(fn)
if ok then return true end
warn("[boba.cc] " .. name .. " failed: " .. tostring(err))
startupErrors += 1
new("TextLabel", {
Position = UDim2.new(0.5, 0, 0, 40 + startupErrors * 18), AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(0, 16),
AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = T.Bg, BackgroundTransparency = 0.2, BorderSizePixel = 0,
Text = " boba.cc: " .. name .. " failed: " .. string.sub(tostring(err), 1, 140) .. " ", Font = Enum.Font.Gotham, TextSize = 12,
TextColor3 = Color3.fromRGB(255, 110, 110), ZIndex = 100,
}, hud)
return false
end
local bindings = {}
local previewHooks = {}
local writeAutoMeta
local markDirty
local refreshFlyPanel
local hitboxShutdown
local applyWorld
local function refreshPreviews()
for _, f in ipairs(previewHooks) do f() end
end
local function setState(key, value)
S[key] = value
if bindings[key] then bindings[key](value) end
applyFov()
refreshPreviews()
if refreshFlyPanel then refreshFlyPanel() end
markDirty()
end
findMatchState = function()
local client = game:GetService("ReplicatedStorage"):FindFirstChild("Client")
local modules = client and client:FindFirstChild("Modules")
local inst = modules and modules:FindFirstChild("MatchState")
if not inst then return nil end
local ok, mod = pcall(require, inst)
if ok and type(mod) == "table" and type(mod.sameGame) == "function" and type(mod.sameTeam) == "function"
and type(mod.getMatchId) == "function" then
return mod
end
return nil
end
local matchMod, matchStamp, matchWarned = nil, -10, false
local idCache = setmetatable({}, { __mode = "k" })
local function matchModule()
if matchMod then return matchMod end
local now = os.clock()
if now - matchStamp < 2 then return nil end
matchStamp = now
local client = game:GetService("ReplicatedStorage"):FindFirstChild("Client")
local modules = client and client:FindFirstChild("Modules")
local globals = modules and modules:FindFirstChild("ClientGlobals")
if globals then pcall(require, globals) end
local inst = modules and modules:FindFirstChild("MatchState")
local ok, mod = false, nil
if inst then ok, mod = pcall(require, inst) end
if ok and type(mod) == "table" and type(mod.getGameId) == "function" and type(mod.sameTeam) == "function" then
matchMod = mod
end
return matchMod
end
local function identify(p)
if p == lp then return "LocalPlayer" end
local now = os.clock()
local hit = idCache[p]
if hit and now - hit.t < (hit.v == "Unknown" and 0.1 or 0.5) then return hit.v end
local mod = matchModule()
local v = "Unknown"
if mod then
local okG, gameId = pcall(mod.getGameId, p)
if okG and gameId ~= nil then
local okL, localId = pcall(mod.getGameId, lp)
if okL and gameId ~= localId then
v = "OtherGame"
elseif okL then
local okT, same = pcall(mod.sameTeam, p, lp)
if okT then v = same and "Teammate" or "Enemy" end
end
end
end
idCache[p] = { t = now, v = v }
return v
end
matchAllows = function(p, hideTeammates, sameGameOnly)
if not (hideTeammates or sameGameOnly) then return true end
if not matchModule() then
if not matchWarned then
matchWarned = true
notify("Match check: MatchState not found, filter off")
end
return true
end
local id = identify(p)
if sameGameOnly and (id == "OtherGame" or id == "Unknown") then return false end
if hideTeammates and id == "Teammate" then return false end
return true
end
ensureHook = function(kind)
if silent.hooked[kind] then return true end
if trig.hookFailed[kind] then return false end
local installer = kind == "namecall" and installNamecallHook or installIndexHook
local have = hookmetamethod and newcclosure and checkcaller and (kind ~= "namecall" or getnamecallmethod)
if not have or not pcall(installer) then
trig.hookFailed[kind] = true
notify("Hook unavailable: " .. kind)
return false
end
silent.hooked[kind] = true
return true
end
local function armSilentAim()
silent.matchState = silent.matchState or findMatchState()
if not silent.matchState then
notify("Silent: MatchState not found")
return false
end
if not ensureHook(methodKind()) then return false end
if not silent.armed then
silent.armed = true
notify("Silent Aim armed")
end
return true
end
local function commit(key, value)
if not key then return end
S[key] = value
applyFov()
refreshPreviews()
if refreshFlyPanel then refreshFlyPanel() end
if key == "AutoLoad" or key == "AutoSave" or (key == "ConfigName" and (S.AutoLoad or S.AutoSave)) then
writeAutoMeta()
if key == "AutoLoad" then notify(value and ("Auto load on: " .. S.ConfigName) or "Auto load off") end
if key == "AutoSave" then
notify(value and ("Auto save on: " .. S.ConfigName) or "Auto save off")
if value then markDirty() end
end
elseif key ~= "ConfigName" then
markDirty()
end
if key == "AimMethod" and (S.SilentAim or S.TrigEnabled) then ensureHook(methodKind()) end
if key == "Probe" and value then
local a, b = ensureHook("index"), ensureHook("namecall")
if a or b then
notify("Probe on: shoot once, read the console")
else
task.defer(setState, "Probe", false)
end
end
if key == "SilentAim" and value and not armSilentAim() then
task.defer(setState, "SilentAim", false)
end
if applyWorld and string.sub(key, 1, 5) == "World" then applyWorld(key) end
end
local function row(p, h, asButton)
local props = { Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, BorderSizePixel = 0 }
if asButton then props.Text = "" props.AutoButtonColor = false end
return new(asButton and "TextButton" or "Frame", props, p)
end
local function label(p, text, h, reserve)
return new("TextLabel", {
Size = UDim2.new(1, -(reserve or 24), 0, h or 20), BackgroundTransparency = 1, Text = text, Font = Enum.Font.Gotham,
TextSize = 12, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
}, p)
end
local function pill(r, width, text)
local b = new("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(width, 20),
BackgroundColor3 = T.Side, Text = text, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.Muted,
AutoButtonColor = false, BorderSizePixel = 0,
}, r)
round(b, 4)
stroke(b, T.Line)
return b
end
local listening
local build = {}
local ACTIONS = {}
function build.toggle(p, it)
local key = it[3]
local r = row(p, 20, true)
label(r, it[2])
local box = new("Frame", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(14, 14), BorderSizePixel = 0,
}, r)
round(box, 3)
local st = stroke(box, T.Line)
local on = S[key] == true
local function paint(animate)
local c = on and T.Accent or T.Side
if animate then tween(box, { BackgroundColor3 = c }) else box.BackgroundColor3 = c end
st.Color = on and T.Accent or T.Line
end
paint(false)
bindings[key] = function(v)
on = v == true
paint(true)
end
r.Activated:Connect(function()
on = not on
commit(key, on)
paint(true)
end)
end
function build.slider(p, it)
local lo, hi, key, suffix, step = it[3], it[4], it[6], it[7] or "", it[8] or 1
local decimals = step < 1
local function fmt(v)
if decimals then return string.format("%.2f", v) .. suffix end
return v .. suffix
end
local def = S[key]
local r = row(p, 32)
label(r, it[2], 16, 70)
local val = new("TextLabel", {
AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(66, 16),
BackgroundTransparency = 1, Text = fmt(def), Font = Enum.Font.GothamMedium, TextSize = 11,
TextColor3 = T.Accent, TextXAlignment = Enum.TextXAlignment.Right,
}, r)
local track = new("Frame", { Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = T.Side, BorderSizePixel = 0 }, r)
round(track, 2)
local fill = new("Frame", { Size = UDim2.fromScale((def - lo) / (hi - lo), 1), BackgroundColor3 = T.Accent, BorderSizePixel = 0 }, track)
round(fill, 2)
bindings[key] = function(v)
fill.Size = UDim2.fromScale(math.clamp((v - lo) / (hi - lo), 0, 1), 1)
val.Text = fmt(v)
end
local function setFrom(x)
local a = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
local v = lo + math.floor((hi - lo) * a / step + 0.5) * step
if decimals then v = tonumber(string.format("%.4f", v)) end
fill.Size = UDim2.fromScale((v - lo) / (hi - lo), 1)
val.Text = fmt(v)
commit(key, v)
end
local hit = new("TextButton", { Position = UDim2.fromOffset(0, 14), Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = "" }, r)
local active = false
hit.InputBegan:Connect(function(i)
if isPointer(i) then
active = true
setFrom(i.Position.X)
end
end)
conns[#conns + 1] = UserInputService.InputChanged:Connect(function(i)
if active and isMove(i) then setFrom(i.Position.X) end
end)
conns[#conns + 1] = UserInputService.InputEnded:Connect(function(i)
if isPointer(i) then active = false end
end)
end
function build.drop(p, it)
local opts, key = it[3], it[4]
local idx = 1
for i, o in ipairs(opts) do
if o == S[key] then idx = i end
end
local r = row(p, 22)
label(r, it[2], 22, 92)
local b = pill(r, 84, opts[idx])
b.Activated:Connect(function()
idx = idx % #opts + 1
b.Text = opts[idx]
commit(key, opts[idx])
end)
end
function build.bind(p, it)
local key = it[3]
local r = row(p, 22)
label(r, it[2], 22, 92)
local b = pill(r, 84, "[" .. S[key].Name .. "]")
b.Activated:Connect(function()
b.Text = "[...]"
listening = function(kc)
b.Text = "[" .. kc.Name .. "]"
commit(key, kc)
end
end)
end
local function pickerChannel(parent, name, onChange)
local r = row(parent, 20)
new("TextLabel", {
Size = UDim2.fromOffset(14, 20), BackgroundTransparency = 1, Text = name, Font = Enum.Font.GothamMedium, TextSize = 10,
TextColor3 = T.Muted,
}, r)
local track = new("Frame", {
Position = UDim2.new(0, 18, 0.5, -4), Size = UDim2.new(1, -18, 0, 8), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
}, r)
round(track, 4)
local grad = new("UIGradient", {}, track)
local knob = new("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(6, 14), BackgroundColor3 = T.Text,
BorderSizePixel = 0, ZIndex = 3,
}, track)
round(knob, 3)
stroke(knob, T.Bg)
local hit = new("TextButton", { Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -18, 1, 0), BackgroundTransparency = 1, Text = "" }, r)
local active = false
local function setFrom(x)
onChange(math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1))
end
hit.InputBegan:Connect(function(i)
if isPointer(i) then
active = true
setFrom(i.Position.X)
end
end)
conns[#conns + 1] = UserInputService.InputChanged:Connect(function(i)
if active and isMove(i) then setFrom(i.Position.X) end
end)
conns[#conns + 1] = UserInputService.InputEnded:Connect(function(i)
if isPointer(i) then active = false end
end)
return { grad = grad, knob = knob }
end
function build.color(p, it)
local key = it[3]
local r = row(p, 22)
label(r, it[2], 22, 40)
local sw = new("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(30, 14),
BackgroundColor3 = S[key], Text = "", AutoButtonColor = false, BorderSizePixel = 0,
}, r)
round(sw, 3)
stroke(sw, T.Line)
local panel = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = false }, p)
vlist(panel, 4)
local h, sat, val = S[key]:ToHSV()
local chH, chS, chV
local function paint()
local c = Color3.fromHSV(h, sat, val)
sw.BackgroundColor3 = c
chH.knob.Position = UDim2.fromScale(h, 0.5)
chS.knob.Position = UDim2.fromScale(sat, 0.5)
chV.knob.Position = UDim2.fromScale(val, 0.5)
chS.grad.Color = ColorSequence.new(Color3.fromHSV(h, 0, val), Color3.fromHSV(h, 1, val))
chV.grad.Color = ColorSequence.new(Color3.new(0, 0, 0), Color3.fromHSV(h, sat, 1))
return c
end
chH = pickerChannel(panel, "H", function(a) h = a commit(key, paint()) end)
chS = pickerChannel(panel, "S", function(a) sat = a commit(key, paint()) end)
chV = pickerChannel(panel, "V", function(a) val = a commit(key, paint()) end)
local rainbow = {}
for i = 0, 6 do table.insert(rainbow, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1))) end
chH.grad.Color = ColorSequence.new(rainbow)
local presets = row(panel, 18)
new("UIListLayout", {
FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), VerticalAlignment = Enum.VerticalAlignment.Center,
SortOrder = Enum.SortOrder.LayoutOrder,
}, presets)
for _, c in ipairs(PALETTE) do
local b = new("TextButton", {
Size = UDim2.fromOffset(22, 14), BackgroundColor3 = c[2], Text = "", AutoButtonColor = false, BorderSizePixel = 0,
}, presets)
round(b, 3)
b.Activated:Connect(function()
h, sat, val = c[2]:ToHSV()
commit(key, paint())
end)
end
paint()
sw.Activated:Connect(function() panel.Visible = not panel.Visible end)
end
function build.textbox(p, it)
local key = it[3]
local r = row(p, 26)
label(r, it[2], 26, 126)
local box = new("TextBox", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(116, 20),
BackgroundColor3 = T.Side, BorderSizePixel = 0, Text = S[key], PlaceholderText = it[4] or "", PlaceholderColor3 = T.Muted,
TextColor3 = T.Text, Font = Enum.Font.GothamMedium, TextSize = 11, ClearTextOnFocus = false, ClipsDescendants = true,
}, r)
round(box, 4)
stroke(box, T.Line)
box.FocusLost:Connect(function()
local v = string.sub(box.Text, 1, 24)
box.Text = v
commit(key, v)
end)
bindings[key] = function(v) box.Text = v end
end
function build.button(p, it)
local b = new("TextButton", {
Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = T.Side, Text = it[2], Font = Enum.Font.GothamMedium, TextSize = 12,
TextColor3 = T.Text, AutoButtonColor = false, BorderSizePixel = 0,
}, p)
round(b, 4)
stroke(b, T.Line)
b.Activated:Connect(function()
b.BackgroundColor3 = T.Accent
tween(b, { BackgroundColor3 = T.Side }, 0.3)
local action = ACTIONS[it[2]]
if action then action() end
end)
end
function build.preview(p, it)
local PX, TOP = 18, 56
local box = new("Frame", { Size = UDim2.new(1, 0, 0, 172), BackgroundColor3 = T.Bg, BorderSizePixel = 0, ClipsDescendants = true }, p)
round(box, 5)
stroke(box, T.Line)
local rects = {
{ "head", -0.5, 0, 0.5, 1 }, { "torso", -1, 1, 1, 3 }, { "larm", -2, 1, -1, 3 }, { "rarm", 1, 1, 2, 3 },
{ "lleg", -1, 3, 0, 5 }, { "rleg", 0, 3, 1, 5 },
}
for _, r in ipairs(rects) do
local isHead = r[1] == "head"
local f = new("Frame", {
AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, (r[2] + r[4]) / 2 * PX, 0, TOP + r[3] * PX),
Size = UDim2.fromOffset((r[4] - r[2]) * PX - 1, (r[5] - r[3]) * PX - 1),
BackgroundColor3 = isHead and T.Muted or T.Line, BorderSizePixel = 0,
}, box)
round(f, isHead and 999 or 3)
end
local ch = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1, ZIndex = 5 }, box)
local ring = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 4 }, box)
round(ring, 999)
local ringStroke = stroke(ring, T.Accent)
local bits = {
new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, ZIndex = 5 }, ch),
new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 1, 1, 0), BorderSizePixel = 0, ZIndex = 5 }, ch),
new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(4, 4), BorderSizePixel = 0, ZIndex = 6 }, ch),
}
local info = new("TextLabel", {
AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 6, 1, -4), Size = UDim2.new(1, -12, 0, 14), BackgroundTransparency = 1,
Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = T.Muted, TextXAlignment = Enum.TextXAlignment.Left, Text = "", ZIndex = 7,
}, box)
local function refresh()
local baseY = S.TargetPart == "Torso" and 2 or 0.5
local x, y = S.SilentOffX, baseY - S.SilentOffY
ch.Position = UDim2.new(0.5, x * PX, 0, TOP + y * PX)
ring.Position = ch.Position
ring.Size = UDim2.fromOffset(2 * S.SilentSpread * PX, 2 * S.SilentSpread * PX)
ring.Visible = S.SilentSpread > 0
ringStroke.Transparency = S.SilentAim and 0.35 or 0.8
local inside = x * x + (y - 0.5) ^ 2 <= 0.25
for _, r in ipairs(rects) do
if r[1] ~= "head" and x >= r[2] and x <= r[4] and y >= r[3] and y <= r[5] then inside = true end
end
for _, f in ipairs(bits) do
f.BackgroundColor3 = inside and T.Accent or Color3.fromRGB(255, 90, 90)
f.BackgroundTransparency = S.SilentAim and 0 or 0.6
end
info.Text = string.format("x%+.2f y%+.2f ±%.2f st %s%s", S.SilentOffX, S.SilentOffY, S.SilentSpread,
inside and "on body" or "off body", S.SilentAim and "" or " (off)")
end
previewHooks[#previewHooks + 1] = refresh
refresh()
end
local function addSection(col, sec)
local f = new("Frame", {
Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = T.Panel, BorderSizePixel = 0,
}, col)
round(f, 6)
stroke(f, T.Line)
new("UIPadding", {
PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
}, f)
vlist(f, 6)
new("TextLabel", {
Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, Text = sec[1], Font = Enum.Font.GothamBold, TextSize = 12,
TextColor3 = T.Accent, TextXAlignment = Enum.TextXAlignment.Left,
}, f)
for i = 2, #sec do build[sec[i][1]](f, sec[i]) end
end
local sidebar = new("Frame", {
Position = UDim2.fromOffset(0, 30), Size = UDim2.new(0, 120, 1, -30), BackgroundColor3 = T.Side, BorderSizePixel = 0,
}, main)
new("UIPadding", { PaddingTop = UDim.new(0, 8) }, sidebar)
vlist(sidebar, 2)
new("TextLabel", {
AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -8), Size = UDim2.new(1, -20, 0, 14), BackgroundTransparency = 1,
Text = lp.DisplayName, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.Muted, TextXAlignment = Enum.TextXAlignment.Left,
}, sidebar)
local content = new("Frame", { Position = UDim2.fromOffset(128, 38), Size = UDim2.new(1, -136, 1, -46), BackgroundTransparency = 1 }, main)
local pages, tabBtns, currentTab = {}, {}, 1
local function selectTab(n)
currentTab = n
for i, page in ipairs(pages) do
page.Visible = i == n
tabBtns[i].bar.Visible = i == n
tween(tabBtns[i].btn, {
BackgroundTransparency = i == n and 0 or 1,
TextColor3 = i == n and T.Accent or T.Muted,
})
end
end
local function buildPages()
for _, pg in ipairs(pages) do pg:Destroy() end
pages = {}
table.clear(bindings)
table.clear(previewHooks)
listening = nil
for n, tab in ipairs(TABS) do
local page = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, content)
for c = 1, 2 do
local col = new("ScrollingFrame", {
Position = UDim2.new(c == 1 and 0 or 0.5, c == 1 and 0 or 4, 0, 0), Size = UDim2.new(0.5, -4, 1, 0),
BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = T.Accent,
CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, page)
vlist(col, 8)
for _, sec in ipairs(tab[c + 1]) do addSection(col, sec) end
end
pages[n] = page
end
selectTab(currentTab)
end
for n, tab in ipairs(TABS) do
local btn = new("TextButton", {
Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = T.Panel, BackgroundTransparency = 1, Text = tab[1],
Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = T.Muted, TextXAlignment = Enum.TextXAlignment.Left,
AutoButtonColor = false, BorderSizePixel = 0,
}, sidebar)
new("UIPadding", { PaddingLeft = UDim.new(0, 16) }, btn)
local accentBar = new("Frame", {
Size = UDim2.new(0, 2, 1, -8), Position = UDim2.fromOffset(-16, 4), BackgroundColor3 = T.Accent, BorderSizePixel = 0, Visible = false,
}, btn)
btn.Activated:Connect(function() selectTab(n) end)
tabBtns[n] = { btn = btn, bar = accentBar }
end
local canFile = writefile ~= nil and readfile ~= nil and isfile ~= nil
local NOT_SAVED = { ConfigName = true, AutoLoad = true, AutoSave = true, Fly = true, ClickTP = true, Probe = true, WorldSkyAll = true, WorldSoundFind = true }
local function snapshot()
local out = {}
for k, v in pairs(S) do
if not NOT_SAVED[k] then
local tv = typeof(v)
if tv == "EnumItem" then
out[k] = { kc = v.Name }
elseif tv == "Color3" then
out[k] = { rgb = { math.floor(v.R * 255 + 0.5), math.floor(v.G * 255 + 0.5), math.floor(v.B * 255 + 0.5) } }
else
out[k] = v
end
end
end
return out
end
local function applySnapshot(data)
for k, v in pairs(data) do
local cur = S[k]
if cur ~= nil and not NOT_SAVED[k] then
if typeof(cur) == "EnumItem" and type(v) == "table" and type(v.kc) == "string" then
local ok, kc = pcall(function() return Enum.KeyCode[v.kc] end)
if ok and kc then S[k] = kc end
elseif typeof(cur) == "Color3" and type(v) == "table" then
local c = v.rgb
if type(c) == "table" and type(c[1]) == "number" and type(c[2]) == "number" and type(c[3]) == "number" then
S[k] = Color3.fromRGB(math.clamp(c[1], 0, 255), math.clamp(c[2], 0, 255), math.clamp(c[3], 0, 255))
elseif PALETTE[v.pal] then
S[k] = PALETTE[v.pal][2]
end
elseif type(v) == type(cur) then
S[k] = v
end
end
end
end
local function refreshAll()
if S.SilentAim and not armSilentAim() then S.SilentAim = false end
if S.Probe then ensureHook("index") ensureHook("namecall") end
if refreshFlyPanel then refreshFlyPanel() end
if applyWorld then applyWorld() end
buildPages()
applyFov()
end
local AUTO_FILE = "boba_autoload.json"
writeAutoMeta = function()
if not canFile then return end
pcall(writefile, AUTO_FILE, HttpService:JSONEncode({ enabled = S.AutoLoad == true, autosave = S.AutoSave == true, name = S.ConfigName }))
end
local saveQueued = false
markDirty = function()
if not (S.AutoSave and canFile) or saveQueued then return end
saveQueued = true
task.delay(1.5, function()
saveQueued = false
if alive and S.AutoSave then
pcall(writefile, "boba_" .. S.ConfigName .. ".json", HttpService:JSONEncode(snapshot()))
end
end)
end
local function loadConfigFile(name)
local file = "boba_" .. name .. ".json"
local okFile, exists = pcall(isfile, file)
if not (okFile and exists) then return false, "No saved config" end
local ok, data = pcall(function() return HttpService:JSONDecode(readfile(file)) end)
if not ok or type(data) ~= "table" then return false, "Config unreadable" end
applySnapshot(data)
return true
end
ACTIONS["Save Config"] = function()
if not canFile then
notify("No file access in this environment")
return
end
local ok = pcall(writefile, "boba_" .. S.ConfigName .. ".json", HttpService:JSONEncode(snapshot()))
if ok and S.AutoLoad then writeAutoMeta() end
notify(ok and "Config saved" or "Save failed")
end
ACTIONS["Load Config"] = function()
if not canFile then
notify("No file access in this environment")
return
end
local ok, err = loadConfigFile(S.ConfigName)
if not ok then
notify(err)
return
end
refreshAll()
notify("Config loaded")
end
local function autoLoad()
if not canFile then return end
local okF, exists = pcall(isfile, AUTO_FILE)
if not (okF and exists) then return end
local ok, meta = pcall(function() return HttpService:JSONDecode(readfile(AUTO_FILE)) end)
if not ok or type(meta) ~= "table" then return end
if meta.name ~= "default" and meta.name ~= "legit" and meta.name ~= "rage" then return end
S.ConfigName = meta.name
S.AutoSave = meta.autosave == true
S.AutoLoad = meta.enabled == true
if not (S.AutoLoad or S.AutoSave) then return end
local loaded, err = loadConfigFile(meta.name)
if loaded then
refreshAll()
notify("Auto-loaded config: " .. meta.name)
else
notify("Auto load: " .. err)
end
end
ACTIONS["Zero Offset"] = function()
setState("SilentOffX", 0)
setState("SilentOffY", 0)
end
ACTIONS["Reset Settings"] = function()
for k, v in pairs(DEFAULTS) do S[k] = v end
writeAutoMeta()
refreshAll()
notify("Settings reset")
end
local isOpen = false
local function setOpen(v)
if v == isOpen then return end
isOpen = v
if v then
main.Visible = true
scale.Scale = 0.94
tween(scale, { Scale = 1 }, 0.18)
else
tween(scale, { Scale = 0.94 }, 0.14)
task.delay(0.15, function()
if not isOpen then main.Visible = false end
end)
end
end
local openBtn = new("TextButton", {
AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(46, 24),
BackgroundColor3 = T.Bg, Text = "boba", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.Accent,
AutoButtonColor = false, BorderSizePixel = 0,
}, gui)
round(openBtn, 5)
stroke(openBtn, T.Line)
openBtn.Activated:Connect(function() setOpen(not isOpen) end)
closeBtn.Activated:Connect(function() setOpen(false) end)
conns[#conns + 1] = UserInputService.InputBegan:Connect(function(input, processed)
if listening then
if input.UserInputType == Enum.UserInputType.Keyboard then
local done = listening
listening = nil
done(input.KeyCode)
end
return
end
if processed then return end
if input.KeyCode == S.MenuKey then setOpen(not isOpen) end
end)
for _, p in ipairs(Players:GetPlayers()) do track(p) end
conns[#conns + 1] = Players.PlayerAdded:Connect(track)
conns[#conns + 1] = Players.PlayerRemoving:Connect(untrack)
local frames = 0
conns[#conns + 1] = RunService.RenderStepped:Connect(function()
frames += 1
local nowU = os.clock()
if nowU >= espState.retryAt then
local okUpdate, errUpdate = pcall(update)
if not okUpdate then
espState.retryAt = nowU + 0.5
for _, e in pairs(entries) do hide(e) end
if espReport and nowU - espState.reportAt > 5 then
espState.reportAt = nowU
espReport(tostring(errUpdate))
end
end
end
watchTool()
scanAim(os.clock())
local nowT = os.clock()
if not autoFire(nowT) then trigger(nowT) end
end)
task.spawn(function()
while hud.Parent do
task.wait(1)
local ping = math.floor(lp:GetNetworkPing() * 1000 + 0.5)
wmText.Text = string.format("boba.cc  |  %s  |  %d fps  |  %d ms", lp.Name, frames, ping)
frames = 0
end
end)
local function unload()
if S.AutoSave and canFile then
pcall(writefile, "boba_" .. S.ConfigName .. ".json", HttpService:JSONEncode(snapshot()))
end
alive = false
S.SilentAim, S.AutoFire, S.Fly, S.TPWalk, S.Hitbox = false, false, false, false, false
if hitboxShutdown then hitboxShutdown() end
trig.force = nil
if fireWatch.conn then pcall(function() fireWatch.conn:Disconnect() end) end
for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
table.clear(conns)
pcall(RunService.UnbindFromRenderStep, RunService, "BobaAim")
for p in pairs(entries) do untrack(p) end
hud:Destroy()
gui:Destroy()
if genv.BobaUnload == unload then genv.BobaUnload = nil end
end
genv.BobaUnload = unload
local function initMovement()
local GuiService = game:GetService("GuiService")
local fly = { active = false, pos = nil, flat = Vector3.new(0, 0, -1), up = false, down = false }
local function charParts()
local char = lp.Character
return char and char:FindFirstChild("HumanoidRootPart"), char and char:FindFirstChildOfClass("Humanoid")
end
local panelGrads = {}
local function movementStep(dt)
for _, pg in ipairs(panelGrads) do
if pg.frame.Visible then pg.grad.Rotation = (pg.grad.Rotation + dt * 90) % 360 end
end
local root, hum = charParts()
if S.Fly then
local cam = workspace.CurrentCamera
if not (root and hum and hum.Health > 0 and cam) then
setState("Fly", false)
return
end
if not fly.active then fly.active, fly.pos = true, root.Position end
local look = cam.CFrame.LookVector
local flatLook = Vector3.new(look.X, 0, look.Z)
if flatLook.Magnitude > 0.01 then fly.flat = flatLook.Unit end
local flat = CFrame.lookAt(Vector3.zero, fly.flat)
local dir = cam.CFrame:VectorToWorldSpace(flat:VectorToObjectSpace(hum.MoveDirection))
local typing = UserInputService:GetFocusedTextBox() ~= nil
if fly.up or (not typing and UserInputService:IsKeyDown(Enum.KeyCode.E)) then dir += Vector3.yAxis end
if fly.down or (not typing and UserInputService:IsKeyDown(Enum.KeyCode.Q)) then dir -= Vector3.yAxis end
if dir.Magnitude > 0 then fly.pos += dir.Unit * S.FlySpeed * dt end
root.AssemblyLinearVelocity = Vector3.zero
root.AssemblyAngularVelocity = Vector3.zero
root.CFrame = CFrame.lookAt(fly.pos, fly.pos + fly.flat)
return
end
fly.active = false
if S.TPWalk and root and hum and hum.Health > 0 and hum.MoveDirection.Magnitude > 0 then
root.CFrame += hum.MoveDirection * S.TPWalkSpeed * dt
end
end
local function clickTeleport(x, y)
if not S.ClickTP then return end
local root = charParts()
local cam = workspace.CurrentCamera
if not (root and cam) then return end
local ray = cam:ScreenPointToRay(x, y)
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = { lp.Character }
local hit = workspace:Raycast(ray.Origin, ray.Direction * 2000, params)
if hit then
local p = hit.Position + Vector3.new(0, 4, 0)
if fly.active then fly.pos = p end
root.CFrame = root.CFrame.Rotation + p
end
end
conns[#conns + 1] = RunService.Heartbeat:Connect(movementStep)
conns[#conns + 1] = UserInputService.InputBegan:Connect(function(i, processed)
if processed then return end
if i.KeyCode == S.FlyKey and UserInputService:GetFocusedTextBox() == nil then
setState("Fly", not S.Fly)
elseif i.UserInputType == Enum.UserInputType.MouseButton1 then
local m = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
clickTeleport(m.X, m.Y)
end
end)
conns[#conns + 1] = UserInputService.TouchTapInWorld:Connect(function(pos, processed)
if not processed then clickTeleport(pos.X, pos.Y) end
end)
conns[#conns + 1] = lp.CharacterAdded:Connect(function()
fly.up, fly.down = false, false
setState("Fly", false)
end)
local CREAM, BTN, BTN_ON = Color3.fromRGB(255, 240, 246), Color3.fromRGB(56, 40, 66), T.Accent
local function makePanel(title, w, h, pos, openKey)
local f = new("Frame", {
Size = UDim2.fromOffset(w, h), Position = pos, BackgroundColor3 = Color3.fromRGB(32, 23, 40), ClipsDescendants = true,
Active = true, Visible = S[openKey],
}, gui)
round(f, 14)
local st = stroke(f, Color3.new(1, 1, 1), 1.5)
local grad = new("UIGradient", {
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, T.Accent), ColorSequenceKeypoint.new(0.5, T.Accent2), ColorSequenceKeypoint.new(1, T.Accent),
}),
}, st)
table.insert(panelGrads, { grad = grad, frame = f })
local function btn(text, x, y, bw, bh)
local b = new("TextButton", {
Text = text, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(bw, bh), BackgroundColor3 = BTN, TextColor3 = CREAM,
Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = true, BorderSizePixel = 0,
}, f)
round(b, 10)
return b
end
local bar = new("TextLabel", {
Text = title, Size = UDim2.new(1, -56, 0, 26), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
TextColor3 = T.Accent, Font = Enum.Font.GothamBlack, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Active = true,
}, f)
local mini = btn("–", w - 50, 4, 20, 18)
local close = btn("×", w - 26, 4, 20, 18)
local folded = false
mini.Activated:Connect(function()
folded = not folded
mini.Text = folded and "+" or "–"
tween(f, { Size = UDim2.fromOffset(w, folded and 26 or h) }, 0.25)
end)
close.Activated:Connect(function() setState(openKey, false) end)
local dragging, dragStart, startPos
bar.InputBegan:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
dragging, dragStart, startPos = true, i.Position, f.Position
i.Changed:Connect(function()
if i.UserInputState == Enum.UserInputState.End then dragging = false end
end)
end
end)
conns[#conns + 1] = UserInputService.InputChanged:Connect(function(i)
if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
local d = i.Position - dragStart
f.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
end
end)
return f, btn
end
local flyPanel, flyMake = makePanel("🧋 boba fly", 170, 140, UDim2.new(0, 16, 0.5, -90), "FlyPanel")
local flyBtn = flyMake("", 10, 30, 150, 28)
local speedMinus = flyMake("−", 10, 62, 32, 24)
local speedLabel = flyMake("", 46, 62, 78, 24)
local speedPlus = flyMake("+", 128, 62, 32, 24)
local clickBtn = flyMake("", 10, 90, 150, 24)
speedLabel.AutoButtonColor = false
local hint = new("TextLabel", {
Position = UDim2.fromOffset(10, 118), Size = UDim2.fromOffset(150, 16), BackgroundTransparency = 1, TextColor3 = T.Muted,
Font = Enum.Font.Gotham, TextSize = 10,
}, flyPanel)
local tpwPanel, tpwMake = makePanel("🧋 boba tpwalk", 170, 98, UDim2.new(0, 16, 0.5, 60), "TPWalkPanel")
local tpwBtn = tpwMake("", 10, 30, 150, 28)
local tpwMinus = tpwMake("−", 10, 62, 32, 24)
local tpwLabel = tpwMake("", 46, 62, 78, 24)
local tpwPlus = tpwMake("+", 128, 62, 32, 24)
tpwLabel.AutoButtonColor = false
local function holdButton(text, y, setter)
local b = new("TextButton", {
Text = text, Position = UDim2.new(1, -66, 0.5, y), Size = UDim2.fromOffset(48, 48), BackgroundColor3 = BTN, TextColor3 = CREAM,
Font = Enum.Font.GothamBold, TextSize = 18, Visible = false, BorderSizePixel = 0,
}, gui)
round(b, 24)
stroke(b, T.Accent, 2)
b.InputBegan:Connect(function(i)
if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
setter(true)
i.Changed:Connect(function()
if i.UserInputState == Enum.UserInputState.End then setter(false) end
end)
end
end)
return b
end
local upBtn = holdButton("▲", -80, function(v) fly.up = v end)
local downBtn = holdButton("▼", -26, function(v) fly.down = v end)
refreshFlyPanel = function()
flyPanel.Visible = S.FlyPanel
tpwPanel.Visible = S.TPWalkPanel
local keyName = S.FlyKey.Name
flyBtn.Text = S.Fly and ("🫧 fly: on [" .. keyName .. "]") or ("fly: off [" .. keyName .. "]")
tween(flyBtn, { BackgroundColor3 = S.Fly and BTN_ON or BTN }, 0.2)
speedLabel.Text = "speed " .. S.FlySpeed
clickBtn.Text = S.ClickTP and "click tp: on" or "click tp: off"
tween(clickBtn, { BackgroundColor3 = S.ClickTP and BTN_ON or BTN }, 0.2)
hint.Text = "E up · Q down 🌸"
tpwBtn.Text = S.TPWalk and "tpwalk: on" or "tpwalk: off"
tween(tpwBtn, { BackgroundColor3 = S.TPWalk and BTN_ON or BTN }, 0.2)
tpwLabel.Text = "speed " .. S.TPWalkSpeed
upBtn.Visible = S.Fly and UserInputService.TouchEnabled
downBtn.Visible = upBtn.Visible
if not S.Fly then fly.up, fly.down = false, false end
end
flyBtn.Activated:Connect(function() setState("Fly", not S.Fly) end)
speedMinus.Activated:Connect(function() setState("FlySpeed", math.clamp(S.FlySpeed - 10, 20, 500)) end)
speedPlus.Activated:Connect(function() setState("FlySpeed", math.clamp(S.FlySpeed + 10, 20, 500)) end)
clickBtn.Activated:Connect(function() setState("ClickTP", not S.ClickTP) end)
tpwBtn.Activated:Connect(function() setState("TPWalk", not S.TPWalk) end)
tpwMinus.Activated:Connect(function() setState("TPWalkSpeed", math.clamp(S.TPWalkSpeed - 5, 10, 200)) end)
tpwPlus.Activated:Connect(function() setState("TPWalkSpeed", math.clamp(S.TPWalkSpeed + 5, 10, 200)) end)
ACTIONS["Toggle Fly Menu"] = function() setState("FlyPanel", not S.FlyPanel) end
ACTIONS["Toggle TPWalk Menu"] = function() setState("TPWalkPanel", not S.TPWalkPanel) end
refreshFlyPanel()
end
safely("Movement", initMovement)
local function initHitbox()
local hitboxes = {}
local visuals = {}
local chamsGui, chamsWorld, chamsCam
local EDGE_PAIRS = { { 1, 2 }, { 1, 3 }, { 1, 5 }, { 2, 4 }, { 2, 6 }, { 3, 4 }, { 3, 7 }, { 4, 8 }, { 5, 6 }, { 5, 7 }, { 6, 8 }, { 7, 8 } }
local function ensureChams()
if chamsGui then return end
chamsGui = new("ScreenGui", { Name = "BobaChams", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 40 })
if not mount(chamsGui) then
chamsGui:Destroy()
chamsGui = nil
return
end
local viewport = new("ViewportFrame", {
Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Ambient = Color3.new(1, 1, 1),
LightColor = Color3.new(1, 1, 1),
}, chamsGui)
chamsWorld = Instance.new("WorldModel")
chamsWorld.Parent = viewport
chamsCam = Instance.new("Camera")
chamsCam.Parent = viewport
viewport.CurrentCamera = chamsCam
end
local function makeHitbox(char, root)
local old = char:FindFirstChild("ExpandedHitbox")
if old then old:Destroy() end
local hb = Instance.new("Part")
hb.Name = "ExpandedHitbox"
hb.Size = Vector3.one * S.HitboxSize
hb.Transparency = 1
hb.Anchored = false
hb.CanCollide = false
hb.CanTouch = false
hb.CanQuery = true
hb.Massless = true
hb.CFrame = root.CFrame
hb.Parent = char
local weld = Instance.new("WeldConstraint")
weld.Part0, weld.Part1 = root, hb
weld.Parent = hb
return hb
end
local function layoutVisual(v)
local size, t = S.HitboxSize, S.ChamsThick
local h = size / 2
local c = {
Vector3.new(-h, -h, -h), Vector3.new(h, -h, -h), Vector3.new(-h, h, -h), Vector3.new(h, h, -h),
Vector3.new(-h, -h, h), Vector3.new(h, -h, h), Vector3.new(-h, h, h), Vector3.new(h, h, h),
}
v.fill.Size = Vector3.one * size
v.fill.CFrame = CFrame.identity
for i, pair in ipairs(EDGE_PAIRS) do
local a, b = c[pair[1]], c[pair[2]]
local e = v.edges[i]
e.Size = Vector3.new(t, t, (b - a).Magnitude)
e.CFrame = CFrame.lookAt((a + b) / 2, b)
end
v.size, v.thick = size, t
end
local function paintVisual(v)
v.fill.Color, v.fill.Transparency = S.ChamsFill, S.ChamsTrans
for _, e in ipairs(v.edges) do e.Color = S.ChamsOutline end
v.fc, v.oc, v.ft = S.ChamsFill, S.ChamsOutline, S.ChamsTrans
end
local function chamPart(name, parent)
local p = Instance.new("Part")
p.Name = name
p.Anchored = true
p.CanCollide = false
p.CanTouch = false
p.CanQuery = false
p.Material = Enum.Material.Neon
p.Parent = parent
return p
end
local function createVisual(player)
local model = Instance.new("Model")
model.Name = player.Name .. "_Chams"
local fill = chamPart("Fill", model)
local edges = {}
for i = 1, 12 do edges[i] = chamPart("Outline", model) end
model.PrimaryPart = fill
local v = { model = model, fill = fill, edges = edges }
layoutVisual(v)
paintVisual(v)
visuals[player] = v
end
local function dropPlayerHitbox(player)
local hb = hitboxes[player]
if hb then pcall(function() hb:Destroy() end) end
hitboxes[player] = nil
local v = visuals[player]
if v then pcall(function() v.model:Destroy() end) end
visuals[player] = nil
end
local nextManage = 0
local function manageHitboxes(now)
if now < nextManage then return end
nextManage = now + 0.1
for _, player in ipairs(Players:GetPlayers()) do
if player ~= lp then
local char = player.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
local root = char and char:FindFirstChild("HumanoidRootPart")
local want = S.Hitbox and hum ~= nil and root ~= nil and hum.Health > 0
and (not S.HbEnemiesOnly or matchAllows(player, true, true))
local hb = hitboxes[player]
if want then
if not (hb and hb.Parent == char) then
hb = makeHitbox(char, root)
hitboxes[player] = hb
end
if hb.Size.X ~= S.HitboxSize then hb.Size = Vector3.one * S.HitboxSize end
if S.Chams and not visuals[player] then
ensureChams()
if chamsGui then createVisual(player) end
end
elseif hb then
hb:Destroy()
hitboxes[player] = nil
end
end
end
end
local function chamsFrame()
local cam = workspace.CurrentCamera
if not (chamsGui and cam) then return end
chamsCam.CFrame = cam.CFrame
chamsCam.FieldOfView = cam.FieldOfView
for player, v in pairs(visuals) do
local hb = hitboxes[player]
if S.Hitbox and S.Chams and hb and hb.Parent then
if v.size ~= S.HitboxSize or v.thick ~= S.ChamsThick then layoutVisual(v) end
if v.fc ~= S.ChamsFill or v.oc ~= S.ChamsOutline or v.ft ~= S.ChamsTrans then paintVisual(v) end
v.model.Parent = chamsWorld
v.model:PivotTo(hb.CFrame)
else
v.model.Parent = nil
end
end
end
conns[#conns + 1] = RunService.RenderStepped:Connect(function()
manageHitboxes(os.clock())
chamsFrame()
end)
conns[#conns + 1] = Players.PlayerRemoving:Connect(dropPlayerHitbox)
hitboxShutdown = function()
for player in pairs(hitboxes) do dropPlayerHitbox(player) end
for player in pairs(visuals) do dropPlayerHitbox(player) end
if chamsGui then chamsGui:Destroy() end
chamsGui = nil
end
end
safely("Hitbox", initHitbox)
local function initEspChams()
local UPDATE_INTERVAL = 1 / 24
local States = {}
local chamsGui, viewCam, world
local paintedFill, paintedTrans
local accumulator, nextManage = 0, 0
local function ensureGui()
if chamsGui then return true end
chamsGui = new("ScreenGui", { Name = "BobaEspChams", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 30,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
if not mount(chamsGui) then
chamsGui:Destroy()
chamsGui = nil
return false
end
local viewport = new("ViewportFrame", {
Name = "ChamsViewport", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Active = false,
Selectable = false, Ambient = Color3.new(1, 1, 1), LightColor = Color3.new(1, 1, 1), LightDirection = Vector3.new(-1, -1, -1),
}, chamsGui)
viewCam = Instance.new("Camera")
viewCam.Name = "ChamsCamera"
viewCam.Parent = viewport
viewport.CurrentCamera = viewCam
world = Instance.new("WorldModel")
world.Name = "ChamsWorld"
world.Parent = viewport
paintedFill, paintedTrans = nil, nil
return true
end
local function paint(copy)
copy.Material = Enum.Material.SmoothPlastic
copy.Color = S.EspChamsFill
copy.Transparency = S.EspChamsTrans
end
local function createPartCopy(state, source)
if not source:IsA("BasePart") or source.Name == "HumanoidRootPart" or source.Transparency >= 1 or state.parts[source] then return end
local okClone, copy = pcall(function() return source:Clone() end)
if not okClone or not copy then return end
for _, child in ipairs(copy:GetChildren()) do
if child:IsA("DataModelMesh") then
pcall(function() child.TextureId = "" end)
else
child:Destroy()
end
end
copy.Name = "ChamsPart"
copy.Anchored = true
copy.CanCollide = false
copy.CanTouch = false
copy.CanQuery = false
copy.CastShadow = false
copy.Massless = true
copy.Reflectance = 0
copy.LocalTransparencyModifier = 0
pcall(function() copy.TextureID = "" end)
paint(copy)
copy.CFrame = source.CFrame
copy.Size = source.Size
copy.Parent = state.folder
state.parts[source] = copy
end
local function removePart(state, source)
local copy = state.parts[source]
if copy then copy:Destroy() end
state.parts[source] = nil
end
local function cleanup(player)
local state = States[player]
if not state then return end
for _, c in ipairs(state.connections) do c:Disconnect() end
if state.folder then state.folder:Destroy() end
States[player] = nil
end
local function setup(player, character)
cleanup(player)
local folder = Instance.new("Folder")
folder.Name = player.Name .. "_Chams"
folder.Parent = world
local state = { character = character, folder = folder, parts = {}, connections = {} }
States[player] = state
state.connections[1] = character.DescendantAdded:Connect(function(object) createPartCopy(state, object) end)
state.connections[2] = character.DescendantRemoving:Connect(function(object)
if object:IsA("BasePart") then removePart(state, object) end
end)
for _, object in ipairs(character:GetDescendants()) do createPartCopy(state, object) end
end
local function clearAll()
for player in pairs(States) do cleanup(player) end
if chamsGui then chamsGui:Destroy() end
chamsGui, viewCam, world = nil, nil, nil
end
local function wanted(player)
if player == lp then return false end
local char = player.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not hum then return false end
if isDead(hum) then return false end
if S.EspTeam and sameTeam(player) then return false end
if not matchAllows(player, S.EspMatchTeam, S.EspMatchGame) then return false end
return true, char
end
conns[#conns + 1] = RunService.RenderStepped:Connect(function()
local camera = workspace.CurrentCamera
if viewCam and camera then
viewCam.CFrame = camera.CFrame
viewCam.Focus = camera.Focus
viewCam.FieldOfView = camera.FieldOfView
end
end)
conns[#conns + 1] = RunService.Heartbeat:Connect(function(deltaTime)
if not alive then return end
accumulator += deltaTime
if accumulator < UPDATE_INTERVAL then return end
accumulator = 0
if not S.EspChams then
if chamsGui or next(States) ~= nil then clearAll() end
return
end
if not ensureGui() then return end
local now = os.clock()
if now >= nextManage then
nextManage = now + 0.1
for _, player in ipairs(Players:GetPlayers()) do
local want, char = wanted(player)
local state = States[player]
if want then
if not state or state.character ~= char then setup(player, char) end
elseif state then
cleanup(player)
end
end
end
local repaint = paintedFill ~= S.EspChamsFill or paintedTrans ~= S.EspChamsTrans
paintedFill, paintedTrans = S.EspChamsFill, S.EspChamsTrans
for player, state in pairs(States) do
if not state.character.Parent then
cleanup(player)
else
for source, copy in pairs(state.parts) do
if source.Parent and copy.Parent then
local cf = source.CFrame
if copy.CFrame ~= cf then copy.CFrame = cf end
if copy.Size ~= source.Size then copy.Size = source.Size end
if repaint then paint(copy) end
else
removePart(state, source)
end
end
end
end
end)
conns[#conns + 1] = Players.PlayerRemoving:Connect(cleanup)
local previousShutdown = hitboxShutdown
hitboxShutdown = function()
if previousShutdown then previousShutdown() end
clearAll()
end
end
safely("Player Chams", initEspChams)
local function initWorld()
local Lighting = game:GetService("Lighting")
local FACES = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" }
local FACE_KEYS = { "WorldSkyBk", "WorldSkyDn", "WorldSkyFt", "WorldSkyLf", "WorldSkyRt", "WorldSkyUp" }
local function assetUrl(text)
text = string.match(tostring(text), "^%s*(.-)%s*$")
if string.match(text, "^%d+$") then return "rbxassetid://" .. text end
if string.match(text, "^rbxassetid://%d+$") or string.match(text, "^rbxasset://") or string.match(text, "^https?://") then return text end
return ""
end
local skyOriginal = {}
local skyConns = {}
local createdSky
local function paintSky(sky)
if not skyOriginal[sky] and sky ~= createdSky then
local orig = {}
for _, face in ipairs(FACES) do orig[face] = sky[face] end
skyOriginal[sky] = orig
end
for i, face in ipairs(FACES) do
local id = assetUrl(S[FACE_KEYS[i]])
if id ~= "" and sky[face] ~= id then sky[face] = id end
end
end
local function watchSky(sky)
if skyConns[sky] then return end
local list = {}
for _, face in ipairs(FACES) do
list[#list + 1] = sky:GetPropertyChangedSignal(face):Connect(function()
if alive and S.WorldSky then paintSky(sky) end
end)
end
skyConns[sky] = list
end
local function restoreSky()
for _, list in pairs(skyConns) do
for _, c in ipairs(list) do c:Disconnect() end
end
table.clear(skyConns)
for sky, orig in pairs(skyOriginal) do
if sky.Parent then
for face, id in pairs(orig) do sky[face] = id end
end
end
table.clear(skyOriginal)
if createdSky then
createdSky:Destroy()
createdSky = nil
end
end
local function applySky()
if not (alive and S.WorldSky) then
if next(skyConns) ~= nil or next(skyOriginal) ~= nil or createdSky then restoreSky() end
return
end
local sky = Lighting:FindFirstChildOfClass("Sky")
if not sky then
createdSky = Instance.new("Sky")
createdSky.Name = "BobaSky"
createdSky.Parent = Lighting
sky = createdSky
end
paintSky(sky)
watchSky(sky)
end
local soundState = {}
local found = {}
local soundConn, pollConn, scanToken, killVariant = nil, nil, 0, 1
local function wanted(kind)
if kind == "shot" then return assetUrl(S.WorldShotId), S.WorldShotVol end
return assetUrl(S.WorldKillId), S.WorldKillVol
end
local function paintSound(sound, st)
local id, vol = wanted(st.kind)
if id ~= "" and sound.SoundId ~= id then sound.SoundId = id end
if sound.Volume ~= vol then sound.Volume = vol end
end
local function onKillPlayed(sound)
local st = soundState[sound]
if not (alive and S.WorldSounds and st and sound.Parent) then return end
local now = os.clock()
if now - (st.lastAt or -1) < 0.2 then return end
st.lastAt = now
local variant = killVariant
killVariant += 1
if killVariant > 3 then killVariant = 1 end
local start = variant == 1 and 0.80 or variant == 2 and 2.00 or 3.00
st.playToken = (st.playToken or 0) + 1
local token = st.playToken
if S.WorldSoundFind then notify("Gunkill played: slice " .. variant) end
pcall(function() sound.TimePosition = start end)
if not sound.IsLoaded then
local c
c = sound.Loaded:Connect(function()
c:Disconnect()
if st.playToken == token and sound.Parent and sound.TimePosition < start then
pcall(function() sound.TimePosition = start end)
end
end)
task.delay(5, function()
if c.Connected then c:Disconnect() end
end)
end
if variant ~= 3 then
task.delay(1.00, function()
if st.playToken == token and sound.Parent and sound.IsPlaying then sound:Stop() end
end)
end
end
local function setupSound(sound)
if not (alive and S.WorldSounds) or not sound:IsA("Sound") or soundState[sound] then return end
local name = string.lower(sound.Name)
local kind = name == "gunshot" and "shot" or name == "gunkill" and "kill" or nil
if not kind then return end
local st = { kind = kind, id0 = sound.SoundId, vol0 = sound.Volume, conns = {} }
soundState[sound] = st
paintSound(sound, st)
if not found[kind] then
found[kind] = true
notify("Gun sounds: " .. (kind == "kill" and "gunkill" or "gunshot") .. " found in " .. (sound.Parent and sound.Parent.Name or "?"))
end
local conns2 = st.conns
conns2[#conns2 + 1] = sound:GetPropertyChangedSignal("SoundId"):Connect(function()
local id = wanted(kind)
if alive and S.WorldSounds and sound.Parent and id ~= "" and sound.SoundId ~= id then sound.SoundId = id end
end)
if kind == "kill" then
conns2[#conns2 + 1] = sound:GetPropertyChangedSignal("Volume"):Connect(function()
if alive and S.WorldSounds and sound.Parent and sound.Volume ~= S.WorldKillVol then sound.Volume = S.WorldKillVol end
end)
conns2[#conns2 + 1] = sound.Played:Connect(function() onKillPlayed(sound) end)
conns2[#conns2 + 1] = sound:GetPropertyChangedSignal("Playing"):Connect(function()
if sound.Playing then onKillPlayed(sound) end
end)
if sound.IsPlaying then onKillPlayed(sound) end
end
conns2[#conns2 + 1] = sound.Destroying:Connect(function()
for _, c in ipairs(conns2) do c:Disconnect() end
soundState[sound] = nil
end)
end
local function scanExisting()
scanToken += 1
local token = scanToken
task.spawn(function()
for i, obj in ipairs(game:GetDescendants()) do
if token ~= scanToken or not (alive and S.WorldSounds) then return end
setupSound(obj)
if i % 2000 == 0 then task.wait() end
end
if token == scanToken and alive and S.WorldSounds and not found.kill then
notify("Gun sounds: no gunkill sound yet, it is caught when the game creates it")
end
end)
end
local function pollKills()
for sound, st in pairs(soundState) do
if st.kind == "kill" then
local playing = sound.IsPlaying
if playing and not st.wasPlaying then onKillPlayed(sound) end
st.wasPlaying = playing
end
end
end
local function restoreSounds()
scanToken += 1
if soundConn then
soundConn:Disconnect()
soundConn = nil
end
if pollConn then
pollConn:Disconnect()
pollConn = nil
end
for sound, st in pairs(soundState) do
for _, c in ipairs(st.conns) do c:Disconnect() end
if sound.Parent then pcall(function() sound.SoundId, sound.Volume = st.id0, st.vol0 end) end
end
table.clear(soundState)
table.clear(found)
end
local function applySounds()
if not (alive and S.WorldSounds) then
if soundConn or next(soundState) ~= nil then restoreSounds() end
return
end
if not soundConn then
soundConn = game.DescendantAdded:Connect(setupSound)
pollConn = RunService.Heartbeat:Connect(function()
if alive and S.WorldSounds then pollKills() end
end)
scanExisting()
end
for sound, st in pairs(soundState) do
if sound.Parent then paintSound(sound, st) end
end
end
local findToken = 0
local function applyFinder()
findToken += 1
if not (alive and S.WorldSoundFind) then return end
local token = findToken
task.spawn(function()
local SoundService = game:GetService("SoundService")
local seen = setmetatable({}, { __mode = "k" })
local first = true
while token == findToken and alive and S.WorldSoundFind do
local shown = 0
for _, root in ipairs({ workspace, SoundService, lp }) do
for i, obj in ipairs(root:GetDescendants()) do
if obj:IsA("Sound") then
if obj.IsPlaying then
if not seen[obj] then
seen[obj] = true
if not first and shown < 3 then
shown += 1
notify("Playing: " .. obj.Name .. " (" .. (obj.Parent and obj.Parent.Name or "?") .. ")")
end
end
else
seen[obj] = nil
end
end
if i % 3000 == 0 then task.wait() end
end
end
first = false
task.wait(0.25)
end
end)
end
applyWorld = function(key)
if key == "WorldSkyAll" and S.WorldSkyAll ~= "" then
for _, k in ipairs(FACE_KEYS) do
S[k] = S.WorldSkyAll
if bindings[k] then bindings[k](S[k]) end
end
S.WorldSkyAll = ""
if bindings.WorldSkyAll then bindings.WorldSkyAll("") end
end
applySky()
applySounds()
if key == nil or key == "WorldSoundFind" then applyFinder() end
end
conns[#conns + 1] = Lighting.ChildAdded:Connect(function()
if alive and S.WorldSky then task.defer(applySky) end
end)
local previousShutdown = hitboxShutdown
hitboxShutdown = function()
if previousShutdown then previousShutdown() end
restoreSky()
restoreSounds()
findToken += 1
end
end
safely("World", initWorld)
safely("Auto load", autoLoad)
S.Hitbox = false
safely("Menu pages", buildPages)
safely("Open menu", function() setOpen(true) end)
notify("Loaded boba.cc v1.4.2 (" .. home.Name .. ")")
notify("hiiii :3")
