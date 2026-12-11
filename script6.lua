-- boba.cc full version. Client side only.
-- Menu and HUD are parented to CoreGui (fallback gethui(), then PlayerGui). ESP is drawn with the executor's Drawing API.
-- Silent Aim is tied to one weapon: it redirects the Mouse.Hit read made by the tool script that owns the "fire" and
-- "showBeam" children. It needs hookmetamethod, newcclosure and checkcaller from the executor, plus the MatchState module.
-- Silent Offset (X/Y, studs, camera-relative) shifts the silent shot off the exact target point. The triggerbot redirects its
-- own shot to the point it detected (needs the same hook functions, but not MatchState).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local lp = Players.LocalPlayer

-- A previous run of this script is torn down first so its GUI, drawings and connections do not pile up.
local genv = (getgenv and getgenv()) or _G
if type(genv.BobaUnload) == "function" then pcall(genv.BobaUnload) end
local alive = true
local conns = {} -- every long-lived connection, disconnected by unload()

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
	MenuKey = Enum.KeyCode.RightControl, Watermark = true, Notifs = true, ConfigName = "default",
}
local DEFAULTS = {}
for k, v in pairs(S) do DEFAULTS[k] = v end

-- toggle {kind, text, key} | slider {kind, text, min, max, default, key, suffix} | drop {kind, text, options, key}
-- bind {kind, text, key} | color {kind, text, key, paletteIndex} | button {kind, text}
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
		  { "Method", { "drop", "Aim Method", { "Raycast", "Mouse" }, "AimMethod" }, { "toggle", "Only On Shot", "ShotOnly" },
			{ "toggle", "Log Weapon Calls", "Probe" } } },
		{ { "FOV Circle", { "toggle", "Show Circle", "FovShow" }, { "slider", "Radius", 20, 400, 120, "FovRadius", " px" },
			{ "toggle", "Filled", "FovFill" }, { "color", "Color", "FovColor", 4 } },
		  { "Targeting", { "drop", "Priority", { "Distance", "Health", "Crosshair" }, "Priority" },
			{ "toggle", "Team Check", "AimTeam" }, { "toggle", "Ignore Friends", "AimFriends" }, { "toggle", "Target NPCs", "AimNPCs" },
			{ "toggle", "Match: Hide Teammates", "AimMatchTeam" }, { "toggle", "Match: Same Game Only", "AimMatchGame" } },
		  { "Silent Offset", { "slider", "X Offset", -3, 3, 0, "SilentOffX", " st", 0.05 },
			{ "slider", "Y Offset", -3, 3, 0, "SilentOffY", " st", 0.05 },
			{ "slider", "Spread", 0, 1.5, 0.3, "SilentSpread", " st", 0.05 }, { "button", "Zero Offset" } },
		  { "Preview", { "preview" } } } },
	{ "Visuals",
		{ { "ESP", { "toggle", "Enable ESP", "Esp" }, { "toggle", "Boxes", "Box" }, { "toggle", "Tracers", "Tracer" },
			{ "drop", "Tracer Origin", { "Bottom", "Center", "Top" }, "TracerOrigin" }, { "toggle", "Names", "Name" },
			{ "toggle", "Health", "Health" }, { "toggle", "Distance", "Dist" } } },
		{ { "Filters", { "slider", "Max Distance", 100, 5000, 1500, "MaxDist", " st" }, { "toggle", "Team Check", "EspTeam" },
			{ "toggle", "Hide Dead", "HideDead" },
			{ "toggle", "Match: Hide Teammates", "EspMatchTeam" }, { "toggle", "Match: Same Game Only", "EspMatchGame" } },
		  { "Colors", { "color", "Box Color", "EspColor" }, { "color", "Tracer Color", "EspTracerColor" },
			{ "color", "Text Color", "EspTextColor" } } } },
	{ "Misc",
		{ { "Interface", { "bind", "Menu Key", "MenuKey" }, { "toggle", "Watermark", "Watermark" },
			{ "toggle", "Notifications", "Notifs" } } },
		{ { "Config", { "drop", "Config", { "default", "legit", "rage" }, "ConfigName" }, { "toggle", "Auto Load On Start", "AutoLoad" }, { "toggle", "Auto Save Changes", "AutoSave" }, { "button", "Save Config" },
			{ "button", "Load Config" }, { "button", "Reset Settings" } } } },
}

----------------------------------------------------------------------------------------------------
-- UI helpers
----------------------------------------------------------------------------------------------------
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

-- CoreGui first. gethui() and PlayerGui are only used when the executor refuses the earlier parent.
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

----------------------------------------------------------------------------------------------------
-- HUD layer: FOV circle, watermark, ESP
----------------------------------------------------------------------------------------------------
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

----------------------------------------------------------------------------------------------------
-- Targeting helpers (shared by ESP, aim assist and triggerbot)
----------------------------------------------------------------------------------------------------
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
local matchAllows -- defined after notify(): (player, hideTeammates, sameGameOnly) -> boolean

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

local function targetOK(t)
	local hum = t.char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return nil end
	local p = t.player
	if p then
		if S.AimTeam and sameTeam(p) then return nil end
		if not matchAllows(p, S.AimMatchTeam, S.AimMatchGame) then return nil end
		if S.AimFriends and isFriend(p) then return nil end
	end
	return hum
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local function visible(cam, part, char)
	local ignore = { char }
	if lp.Character then table.insert(ignore, lp.Character) end
	rayParams.FilterDescendantsInstances = ignore
	return workspace:Raycast(cam.CFrame.Position, part.Position - cam.CFrame.Position, rayParams) == nil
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

----------------------------------------------------------------------------------------------------
-- Silent aim targeting. Mirrors what the weapon script does at fire time: the ray starts at the local
-- HumanoidRootPart, skips teammates, other matches and Transparency 1 parts of ActiveMaps[matchId], and the kill
-- is only sent for a player where MatchState.sameGame(target, me) and not MatchState.sameTeam(target, me).
----------------------------------------------------------------------------------------------------
local silent = { armed = false, hooked = { index = false, namecall = false }, matchState = nil }
-- Triggerbot state. force = { pos, untilT }: for a short window after the trigger activates the tool, Mouse.Hit reads from the
-- weapon script return pos, so the shot goes where the trigger saw its target.
local trig = { target = nil, since = 0, allowed = false, last = 0, force = nil, hookFailed = {}, nextScan = 0 }
-- Fire window: opened by a click or tap, by Tool.Activated, and while the left mouse button is held. Silent Aim only redirects
-- weapon rays inside it, so the weapon script's other rays (anything it casts while you are not shooting) are left alone.
local fireWatch = { tool = nil, conn = nil, untilT = 0, held = false, weapon = nil, root = nil } -- weapon and root are refreshed once per frame
-- Silent Aim picks its target and rolls its spread once per SHOT_WINDOW, so every ray of one shot gets the same point.
local SHOT_WINDOW = 0.08
local shot = { start = -1, rx = 0, ry = 0 }
local aim = { part = nil, t = -1, nextScan = 0 } -- last Silent Aim pick, refreshed from RenderStepped, never inside a hook
local function bell() return (math.random() + math.random() + math.random() - 1.5) / 1.5 end -- -1..1, centre-weighted
local ensureHook -- defined after notify(); ensureHook("index") or ensureHook("namecall")
local function methodKind() return S.AimMethod == "Raycast" and "namecall" or "index" end
-- The triggerbot always redirects through the Raycast hook and only falls back to the Mouse hook when that can't be installed.
local function triggerKind() return trig.hookFailed.namecall and "index" or "namecall" end

local probeCount, probeStamp = 0, 0
local function probeLog(text) -- console only, at most 12 lines per second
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

local function clearShot(origin, part, targetChar)
	local ms = silent.matchState
	local okId, matchId = pcall(ms.getMatchId, lp)
	local maps = workspace:FindFirstChild("ActiveMaps")
	local map = okId and type(matchId) == "string" and maps and maps:FindFirstChild(matchId) or nil
	local ignore = { lp.Character }
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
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
			if silentEligible(owner) then return false end -- another enemy stands in the line
			table.insert(ignore, model) -- teammate or other match: the weapon filters these too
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
		if hum and hum.Health > 0 and silentEligible(p) and not (S.AimFriends and isFriend(p)) then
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

-- Target point plus the Silent Offset and this shot's spread roll. The offset is a fixed bias and the spread is a random,
-- centre-weighted extra of up to Spread studs per axis, both along the camera's right and up axes (+X screen-right, +Y
-- screen-up). Only applied while Silent Aim is on.
local function shotPoint(part, cam)
	local pos = part.Position
	if S.SilentAim and cam then
		local cf = cam.CFrame
		local sp = math.clamp(S.SilentSpread, 0, 1.5)
		local x = math.clamp(S.SilentOffX, -3, 3) + shot.rx * sp
		local y = math.clamp(S.SilentOffY, -3, 3) + shot.ry * sp
		pos += cf.RightVector * x + cf.UpVector * y
	end
	return pos
end

-- World position the weapon should fire at, or nil to leave the real mouse position alone
local function silentPoint()
	local part = silentPart()
	return part and shotPoint(part, workspace.CurrentCamera) or nil
end

-- True while a shot is being fired: from the press, tap or Tool.Activated until RedirectMs after it, and for as long as the fire
-- button stays down. Plain field reads only, because it runs inside the hooks.
local function windowOpen(now)
	return fireWatch.held or now <= fireWatch.untilT
end

-- Where the weapon's shot should go right now, for a call made by `caller` (see callerOf). Calls from other scripts are never
-- touched. The triggerbot's forced point wins while its window is open. Otherwise Silent Aim's point applies inside the fire
-- window and, with Only On Shot off, also to calls verified to come from the weapon script. Calls the executor can't attribute
-- always need the fire window. One pick and one spread roll are shared by every ray of a shot (SHOT_WINDOW).
local function overridePoint(caller)
	if caller == "other" then return nil end
	local now = os.clock()
	local f = trig.force
	if f then
		if now <= f.untilT then
			if not f.used then
				f.used = true
				f.untilT = math.min(f.untilT, now + 0.06) -- the rest of this shot's rays, then the window closes
			end
			return f.pos
		end
		trig.force = nil
	end
	if S.SilentAim and silent.armed and (windowOpen(now) or (caller == "weapon" and not S.ShotOnly)) then
		local part = aim.part
		if part and part.Parent and now - aim.t < 0.15 then
			if now - shot.start > SHOT_WINDOW then
				shot.start = now
				shot.rx, shot.ry = bell(), bell()
			end
			return shotPoint(part, workspace.CurrentCamera)
		end
	end
	return nil
end

-- Silent Aim's target pick runs here, from RenderStepped about every 33 ms, and never inside a hook: the pick makes namecalls of
-- its own, and a namecall hook that makes namecalls can leave the namecall state of the call it wraps wrong. A wrong state
-- hands the caller (the default camera, the weapon script) the result of a different method, which can stop that script.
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
	if isPointer(i) then
		fireWatch.held = true
		fireWatch.untilT = os.clock() + S.RedirectMs / 1000
	end
end)
conns[#conns + 1] = UserInputService.InputEnded:Connect(function(i)
	if isPointer(i) then
		fireWatch.held = false
		fireWatch.untilT = os.clock() + S.RedirectMs / 1000
	end
end)
conns[#conns + 1] = UserInputService.WindowFocusReleased:Connect(function() fireWatch.held = false end)

local function equippedWeapon()
	local char = lp.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	if tool and tool:FindFirstChild("fire") and tool:FindFirstChild("showBeam") then return tool end
	return nil
end

-- Once per frame: the equipped weapon and the held state of the fire button are cached here, so the hooks, which run on every
-- ray the game casts, never have to look them up.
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

-- Rules for everything below that runs inside a hook (callerOf, looksLikeShot, redirectRay, prepareRedirect, overridePoint,
-- shotPoint, probeLog): property reads and plain functions only, never a method call. Every `obj:Method()` call, Vector3:Dot() and
-- CFrame:Lerp() included, overwrites the namecall state that the original __namecall dispatches on, and the call being wrapped
-- (the default camera's occlusion ray, the weapon's ray) then runs as the wrong method. The state is also written back right
-- before every call to the original, and the whole redirect decision runs inside pcall so an error here falls through to the
-- untouched call instead of breaking the caller.

-- Who is making this call? "weapon": the calling script sits inside the equipped tool. "other": some other script, such as the
-- default camera or the game's own aim code. "unknown": the executor can't name the calling script.
local function callerOf(tool)
	if not getcallingscript then return "unknown" end
	local ok, cs = pcall(getcallingscript)
	if not ok or typeof(cs) ~= "Instance" then return "unknown" end
	local a = cs -- walk up by property reads; IsDescendantOf would be a namecall
	for _ = 1, 6 do
		if a == tool then return "weapon" end
		a = a.Parent
		if a == nil then break end
	end
	return "other"
end

-- Method "Mouse": the weapon script's reads of Mouse.Hit and Mouse.UnitRay (the ray origin stays the real one)
local function installIndexHook()
	local mouse = lp:GetMouse()
	local original
	original = hookmetamethod(game, "__index", newcclosure(function(self, key)
		if self == mouse and alive and (key == "Hit" or key == "UnitRay" or key == "Target") and not checkcaller() then
			local redirect = (S.SilentAim and S.AimMethod == "Mouse") or (trig.force ~= nil and trig.hookFailed.namecall == true)
			local tool = fireWatch.weapon
			if tool and (redirect or S.Probe) then
				local caller = callerOf(tool)
				if S.Probe then probeLog("Mouse." .. key .. " read, caller=" .. caller) end
				if redirect and caller ~= "other" and key ~= "Target" then
					local ok, pos = pcall(overridePoint, caller)
					if ok and pos then
						if key == "Hit" then return CFrame.new(pos) end
						local ur = original(self, key)
						local d = pos - ur.Origin
						if d.Magnitude > 0.01 then return Ray.new(ur.Origin, d.Unit) end
					end
				end
			end
		end
		return original(self, key)
	end))
end

-- Method "Raycast": the weapon script's own ray. Rays that start within 8 studs of the local HumanoidRootPart or within 4 studs
-- of the camera, and point the way the camera looks, are turned toward the target; the ray length is kept.
local RAY_METHODS = { Raycast = true, FindPartOnRay = true, FindPartOnRayWithIgnoreList = true, FindPartOnRayWithWhitelist = true }
local function describeRay(method, origin, caller, shotLike)
	local root, cam = fireWatch.root, workspace.CurrentCamera
	return string.format("workspace:%s origin %.1f st from root, %.1f st from camera, caller=%s, %s, MouseBehavior=%s", method,
		root and (origin - root.Position).Magnitude or -1, cam and (origin - cam.CFrame.Position).Magnitude or -1,
		caller or "not checked", shotLike and "shot-like" or "not shot-like, left alone", UserInputService.MouseBehavior.Name)
end

local function rayShape(method, a1, a2)
	if method == "Raycast" then
		if typeof(a1) == "Vector3" and typeof(a2) == "Vector3" then return a1, a2 end
		return nil
	end
	if typeof(a1) == "Ray" then return a1.Origin, a1.Direction end
	return nil
end

-- Cheap test: does this ray look like the weapon's shot rather than the default camera's occlusion ray? A shot points the way
-- the camera looks and starts within 8 studs of the root or 4 of the camera; the camera's rays point backward.
local function looksLikeShot(origin, dir)
	local mag = dir.Magnitude
	if mag < 0.01 then return false end
	local cam = workspace.CurrentCamera
	if cam then
		local look = cam.CFrame.LookVector
		-- dot product written out: Vector3:Dot() is a method call
		if (dir.X * look.X + dir.Y * look.Y + dir.Z * look.Z) / mag < 0.2 then return false end
	end
	local root = fireWatch.root
	local dRoot = root and (origin - root.Position).Magnitude or math.huge
	local dCam = cam and (origin - cam.CFrame.Position).Magnitude or math.huge
	return dRoot <= 8 or dCam <= 4
end

local function redirectRay(method, args, origin, dir, caller)
	local pos = overridePoint(caller)
	if not pos then return false end
	local d = pos - origin
	if d.Magnitude < 0.01 then return false end
	local nd = d.Unit * dir.Magnitude
	if method == "Raycast" then args[2] = nd else args[1] = Ray.new(origin, nd) end
	return true
end

-- Decides whether this workspace ray gets redirected. Returns the packed (changed) arguments, or nil to leave the call alone.
local function prepareRedirect(method, ...)
	local origin, dir = rayShape(method, ...)
	if not origin or checkcaller() then return nil end
	local redirect = trig.force ~= nil or (S.SilentAim and S.AimMethod == "Raycast")
	local shotLike = looksLikeShot(origin, dir)
	local caller
	if (shotLike and redirect) or S.Probe then caller = callerOf(fireWatch.weapon) end
	if S.Probe then probeLog(describeRay(method, origin, caller, shotLike)) end
	if not (shotLike and redirect) or caller == "other" then return nil end
	local args = table.pack(...)
	if redirectRay(method, args, origin, dir, caller) then return args end
	return nil
end

local function logFire(remote, ...)
	if typeof(remote) ~= "Instance" or remote.Parent ~= fireWatch.weapon or checkcaller() then return end
	local args = table.pack(...)
	local parts = {}
	for i = 1, args.n do parts[i] = typeof(args[i]) .. ":" .. string.sub(tostring(args[i]), 1, 48) end
	probeLog(remote.Name .. ":FireServer(" .. table.concat(parts, ", ") .. ")")
end

local function installNamecallHook()
	local original
	original = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
		-- Every namecall in the game passes through here. Unless the weapon is equipped and the call is a workspace ray, this is
		-- two comparisons and a few field reads, and the first function call is getnamecallmethod().
		if alive and fireWatch.weapon ~= nil then
			if self == workspace and (trig.force ~= nil or S.SilentAim or S.Probe) then
				local method = getnamecallmethod()
				if RAY_METHODS[method] then
					local ok, args = pcall(prepareRedirect, method, ...)
					if setnamecallmethod then setnamecallmethod(method) end
					if ok and args then return original(self, table.unpack(args, 1, args.n)) end
				end
			elseif S.Probe then
				local method = getnamecallmethod()
				if method == "FireServer" then pcall(logFire, self, ...) end
				if setnamecallmethod then setnamecallmethod(method) end
			end
		end
		return original(self, ...)
	end))
end

-- On-screen hold button so the aimbot also works without a keyboard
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
	if S.Predict then pos += part.AssemblyLinearVelocity * 0.1 end -- 0.1 s lead, not calibrated to any weapon
	local alpha = math.clamp(1 - S.Smooth / 100, 0.02, 1)
	cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, pos), alpha)
end)

-- True when a shot from the weapon's origin (the local HumanoidRootPart) to point reaches the model unobstructed. The camera
-- ray the trigger aims with and the weapon's ray start at different places, so a target seen by the camera can be behind a wall
-- for the weapon.
local function weaponClear(point, model)
	local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	if not root then return true end
	local delta = point - root.Position
	if delta.Magnitude < 0.05 then return true end
	rayParams.FilterDescendantsInstances = { lp.Character }
	local hit = workspace:Raycast(root.Position, delta.Unit * (delta.Magnitude + 2), rayParams)
	return hit == nil or hit.Instance:IsDescendantOf(model)
end

-- Character worth shooting right now plus the world point the shot should go to. With Silent Aim armed that is the silent pick
-- (offset included). Otherwise it is whatever the ray through the cursor hits; the cursor, not the screen centre, because
-- Mouse.Hit is read at the cursor. They only coincide while the mouse is locked to the centre.
local function triggerShot(cam)
	if S.SilentAim and silent.armed then
		local part = freshAimPart(os.clock())
		if not part then return nil end
		return part.Parent, shotPoint(part, cam)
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
	-- The crosshair only has to be on the character; the shot goes to the selected Target Part (Aim At Target Part), not to
	-- whichever limb happened to be under the crosshair.
	local point = hit.Position
	if S.TrigPart then
		local okP, part = pcall(aimPartOf, model, cam, c) -- an NPC without Head or torso parts makes aimPartOf error
		if okP and part then point = shotPoint(part, cam) end
	end
	if S.VisCheck and not weaponClear(point, model) then return nil end
	return model, point
end

local function trigger(now)
	local cam = workspace.CurrentCamera
	if not (S.TrigEnabled and cam) then
		trig.target = nil
		return
	end
	if now < trig.nextScan then return end -- target scan at about 30 Hz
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
				shot.rx, shot.ry = bell(), bell() -- a fresh spread roll for this shot
				local _, fresh = triggerShot(cam)
				local fp = fresh or point
				if fp then trig.force = { pos = fp, untilT = now + S.RedirectMs / 1000 } end
			end
			tool:Activate()
			trig.last = now
		end
	end
end

----------------------------------------------------------------------------------------------------
-- ESP (Drawing API)
----------------------------------------------------------------------------------------------------
local TEXT_SIZE = 13

-- Delta documents Destroy() on drawing objects, Synapse-style executors use Remove(); try both.
local function dispose(d)
	if not pcall(d.Destroy, d) then pcall(d.Remove, d) end
end

local hasDrawing = false
do
	local okProbe, probed = pcall(function()
		local d = Drawing.new("Square")
		dispose(d)
		return true
	end)
	hasDrawing = okProbe and probed == true
end
if not hasDrawing then S.Esp = false end

local entries = {} -- [Player] = { box, tracer, info }, all Drawing objects

local function drawing(class, props)
	local d = Drawing.new(class)
	for k, v in pairs(props) do pcall(function() d[k] = v end) end
	return d
end

local function newEntry()
	return {
		box = drawing("Square", { Filled = false, Thickness = 1.5, Transparency = 1, Color = S.EspColor, Visible = false }),
		tracer = drawing("Line", { Thickness = 1, Transparency = 1, Color = S.EspColor, Visible = false }),
		info = drawing("Text", {
			Size = TEXT_SIZE, Center = true, Outline = true, OutlineColor = Color3.new(0, 0, 0), Transparency = 1,
			Color = S.EspColor, Visible = false,
		}),
	}
end
local function hide(e)
	e.box.Visible, e.tracer.Visible, e.info.Visible = false, false, false
end
local function track(p)
	if hasDrawing and p ~= lp and not entries[p] then entries[p] = newEntry() end
end
local function untrack(p)
	friendCache[p] = nil
	local e = entries[p]
	if not e then return end
	for _, d in pairs(e) do dispose(d) end
	entries[p] = nil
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

	for player, e in pairs(entries) do
		local hum = humanoidOf(player)
		local root = hum and hum.RootPart
		if not (S.Esp and root and (hum.Health > 0 or not S.HideDead)) or (S.EspTeam and sameTeam(player))
			or not matchAllows(player, S.EspMatchTeam, S.EspMatchGame) then
			hide(e)
			continue
		end
		local dist = (root.Position - cam.CFrame.Position).Magnitude
		local top = cam:WorldToViewportPoint(root.Position + Vector3.new(0, 2.8, 0))
		local bottom = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 3.2, 0))
		if dist > S.MaxDist or top.Z <= 0 or bottom.Z <= 0 then
			hide(e)
			continue
		end

		local h = bottom.Y - top.Y
		local w = h * 0.55
		e.box.Visible = S.Box
		e.box.Position = Vector2.new(math.floor(top.X - w / 2), math.floor(top.Y))
		e.box.Size = Vector2.new(math.floor(w), math.floor(h))
		e.box.Color = S.EspColor

		e.tracer.Visible = S.Tracer
		e.tracer.Color = S.EspTracerColor
		e.tracer.From = origin
		e.tracer.To = Vector2.new(bottom.X, bottom.Y)

		local parts = {}
		if S.Name then table.insert(parts, player.DisplayName) end
		if S.Dist then table.insert(parts, math.floor(dist) .. " st") end
		if S.Health then table.insert(parts, math.ceil(hum.Health) .. " hp") end
		e.info.Visible = #parts > 0
		e.info.Color = S.EspTextColor
		e.info.Position = Vector2.new(top.X, top.Y - TEXT_SIZE - 3)
		e.info.Text = table.concat(parts, "  |  ")
	end
end

----------------------------------------------------------------------------------------------------
-- Menu window
----------------------------------------------------------------------------------------------------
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

do -- dragging by the title bar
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

----------------------------------------------------------------------------------------------------
-- State changes
----------------------------------------------------------------------------------------------------
local bindings = {} -- [key] = function(value) that repaints that row's control
local previewHooks = {} -- repaint functions of the Silent Offset preview, rebuilt with the pages
local writeAutoMeta -- defined with the config code
local markDirty -- auto save, defined with the config code
local function refreshPreviews()
	for _, f in ipairs(previewHooks) do f() end
end

local function setState(key, value)
	S[key] = value
	if bindings[key] then bindings[key](value) end
	applyFov()
	refreshPreviews()
	markDirty()
end

local function findMatchState()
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

-- Match team check. Classification follows the snippet you gave: MatchState.getGameId decides "same game", MatchState.sameTeam
-- decides teammate or enemy. Unknown means getGameId failed or returned nil for that player.
local matchMod, matchStamp, matchWarned = nil, -10, false
local idCache = setmetatable({}, { __mode = "k" }) -- [Player] = { t, v }, re-read every 0.5 s

local function matchModule()
	if matchMod then return matchMod end
	local now = os.clock()
	if now - matchStamp < 2 then return nil end -- retry twice a second at most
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
	if hit and now - hit.t < 0.5 then return hit.v end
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

-- hideTeammates drops confirmed teammates; sameGameOnly drops everyone not confirmed to be in your game (OtherGame and Unknown).
-- Without a MatchState module both filters do nothing, so ESP and aim keep working outside a match.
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

-- Installs one hook once (shared by Silent Aim, the triggerbot and the probe). Returns false when the executor can't hook.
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

-- Arms Silent Aim. Returns false, and says why, when a requirement is missing.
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
	if key == "Esp" and value and not hasDrawing then
		notify("ESP: Drawing API missing")
		task.defer(setState, "Esp", false)
	end
end

----------------------------------------------------------------------------------------------------
-- Menu rows
----------------------------------------------------------------------------------------------------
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

local listening -- set while a keybind row waits for a key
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
	-- repaints the row when the value is set from code (Zero Offset)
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

-- One hue/saturation/value slider row of the colour picker; returns its gradient and knob so the caller can repaint them.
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

-- Colour row: the swatch opens a picker with hue, saturation and value sliders plus the preset colours.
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

-- Live preview of where the silent shot lands on a drawn character. The figure is a schematic in R6-like proportions
-- (1 stud = 18 px), not read from the game, so "inside body" is only as accurate as that drawing.
function build.preview(p, it)
	local PX, TOP = 18, 56
	local box = new("Frame", { Size = UDim2.new(1, 0, 0, 172), BackgroundColor3 = T.Bg, BorderSizePixel = 0, ClipsDescendants = true }, p)
	round(box, 5)
	stroke(box, T.Line)
	local rects = { -- name, x0, y0, x1, y1 in studs; x right, y down from the top of the head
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
		local baseY = S.TargetPart == "Torso" and 2 or 0.5 -- Closest is drawn on the head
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

----------------------------------------------------------------------------------------------------
-- Button actions and configs
----------------------------------------------------------------------------------------------------
local canFile = writefile ~= nil and readfile ~= nil and isfile ~= nil

local function snapshot()
	local out = {}
	for k, v in pairs(S) do
		if k ~= "ConfigName" and k ~= "AutoLoad" and k ~= "AutoSave" then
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
		if cur ~= nil and k ~= "ConfigName" and k ~= "AutoLoad" and k ~= "AutoSave" then
			if typeof(cur) == "EnumItem" and type(v) == "table" and type(v.kc) == "string" then
				local ok, kc = pcall(function() return Enum.KeyCode[v.kc] end)
				if ok and kc then S[k] = kc end
			elseif typeof(cur) == "Color3" and type(v) == "table" then
				local c = v.rgb
				if type(c) == "table" and type(c[1]) == "number" and type(c[2]) == "number" and type(c[3]) == "number" then
					S[k] = Color3.fromRGB(math.clamp(c[1], 0, 255), math.clamp(c[2], 0, 255), math.clamp(c[3], 0, 255))
				elseif PALETTE[v.pal] then -- configs saved before the colour picker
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
	if S.Esp and not hasDrawing then S.Esp = false end
	buildPages()
	applyFov()
end

local AUTO_FILE = "boba_autoload.json" -- { enabled, name }: which config to load on start

writeAutoMeta = function()
	if not canFile then return end
	pcall(writefile, AUTO_FILE, HttpService:JSONEncode({ enabled = S.AutoLoad == true, autosave = S.AutoSave == true, name = S.ConfigName }))
end

local saveQueued = false
-- Auto Save: settings changes are written to the active config 1.5 s after the first change, one write per burst, so a slider
-- drag doesn't write on every step. Changing the config selector itself never writes.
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

-- Runs once at start. Only the three listed names are accepted, since the name ends up in a file path. With Auto Save on, the
-- config is loaded first even when Auto Load is off, so the first change can't overwrite the saved file with defaults.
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

----------------------------------------------------------------------------------------------------
-- Open / close, input, start
----------------------------------------------------------------------------------------------------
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
	update()
	watchTool()
	scanAim(os.clock())
	trigger(os.clock())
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
	if S.AutoSave and canFile then -- last save, before anything below changes a setting
		pcall(writefile, "boba_" .. S.ConfigName .. ".json", HttpService:JSONEncode(snapshot()))
	end
	alive = false
	S.SilentAim = false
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

autoLoad()
buildPages()
setOpen(true)
notify("Loaded boba.cc v1.4.2 (" .. home.Name .. ")")
if not hasDrawing then notify("ESP off: Drawing API missing") end
