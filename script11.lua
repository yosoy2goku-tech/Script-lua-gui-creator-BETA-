-- BLACK HOLE: REALITY COLLAPSE v7 (un solo LocalScript, todo local)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local AssetService = game:GetService("AssetService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

---------------------------------------------------------------- AJUSTES
local QUALITY = "AUTO"   -- "AUTO", "LOW", "MEDIUM", "HIGH", "ULTRA"
local FLASHES = true     -- false = sin destellos (recomendado si molestan o por fotosensibilidad)
local VOLUME = 1         -- volumen general
local SHADER = true      -- lente gravitacional, color de cine, destellos y grano
-- Opcional: tus IDs, ej. "rbxassetid://123". Suenan ENCIMA de los sonidos incluidos.
local AUDIO_IDS = {Ambient = "", Particles = "", Charge = "", Collapse = "", Explosion = "", Restore = ""}

local PROFILES = {
	LOW = {particles = 900, trails = 90, stars = 250, warp = 350, tiles = 8, tex = 128, sparks = 70, rays = 16, lines = 30, gather = 40},
	MEDIUM = {particles = 1600, trails = 180, stars = 450, warp = 700, tiles = 10, tex = 192, sparks = 130, rays = 24, lines = 44, gather = 60},
	HIGH = {particles = 2400, trails = 350, stars = 650, warp = 1100, tiles = 12, tex = 256, sparks = 220, rays = 34, lines = 60, gather = 90},
	ULTRA = {particles = 3500, trails = 600, stars = 900, warp = 1700, tiles = 14, tex = 384, sparks = 320, rays = 44, lines = 80, gather = 120},
}
if QUALITY == "AUTO" then
	QUALITY = (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled) and "MEDIUM" or "ULTRA"
end

local ORIGIN = Vector3.new(0, 6000, 0)
local CHAR_POS = ORIGIN + Vector3.new(0, 3, 60)
local HOLE = ORIGIN + Vector3.new(0, 26, -30)
local R = 18
local TILT = CFrame.new(HOLE) * CFrame.Angles(math.rad(28), 0, math.rad(16))
local START = {0, 8, 21, 30, 42, 55, 64}
local TOTAL, BOOM = 75, 55
local SUMMON, RELEASE, ARRIVE = 3, 6.9, 7.35 -- sacar el núcleo, lanzarlo, llegada al vacío
local INTRO, SWITCH, LAND = 7.2, 4.2, 6 -- transición desde tu mapa
local HITSTOP = 0.45 -- congelado estilo anime justo antes de explotar
local TAU = math.pi * 2
local PARKED = CFrame.new(0, -8000, 0)

local WHITE = Color3.fromRGB(235, 245, 255)
local CYAN = Color3.fromRGB(70, 230, 255)
local VIOLET = Color3.fromRGB(165, 80, 255)
local BLUE = Color3.fromRGB(50, 110, 255)
local GOLD = Color3.fromRGB(255, 195, 90)
local ORANGE = Color3.fromRGB(255, 130, 50)
local BLACK = Color3.new(0, 0, 0)
local BANDS = {{1.45, GOLD}, {1.85, ORANGE}, {2.35, CYAN}, {3.0, BLUE}, {3.75, VIOLET}}

local rng = Random.new()
local running, state = false, nil

local function clamp01(x) return math.clamp(x, 0, 1) end
local function smooth(x) x = clamp01(x) return x * x * (3 - 2 * x) end
local function span(t, a, b) return smooth((t - a) / (b - a)) end
local function easeOut(x) return 1 - (1 - clamp01(x)) ^ 3 end
local function between(a, b) return rng:NextNumber(a, b) end
local function pick(list) return list[rng:NextInteger(1, #list)] end

local function make(class, props, parent)
	local object = Instance.new(class)
	for key, value in pairs(props) do object[key] = value end
	object.Parent = parent
	return object
end

local function neon(parent, size, color, transparency, shape)
	return make("Part", {
		Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false,
		CastShadow = false, Material = Enum.Material.Neon, Size = size, Color = color,
		Transparency = transparency or 0, Shape = shape or Enum.PartType.Block, CFrame = PARKED,
	}, parent)
end

local function cube(d) return Vector3.new(d, d, d) end

-- nada de partículas pegadas a la cámara ni detrás del personaje
local function clearView(point, eye)
	if (point - eye).Magnitude < 38 then return false end
	return not (point.Z > CHAR_POS.Z - 18 and math.abs(point.X - ORIGIN.X) < 70 and math.abs(point.Y - CHAR_POS.Y) < 55)
end

local function beam(folder, color0, color1, transparency)
	local anchor = neon(folder, Vector3.one, WHITE, 1)
	anchor.CFrame = CFrame.new(HOLE)
	local a0 = make("Attachment", {}, anchor)
	local a1 = make("Attachment", {}, anchor)
	local b = make("Beam", {Attachment0 = a0, Attachment1 = a1, Color = ColorSequence.new(color0, color1),
		LightEmission = 1, LightInfluence = 0, FaceCamera = true, Segments = 30,
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, transparency), NumberSequenceKeypoint.new(1, 1)}),
		Width0 = 0, Width1 = 0}, anchor)
	return {beam = b, a0 = a0, a1 = a1}
end

---------------------------------------------------------------- COLAS
local function addTrail(part, color0, color1, width, lifetime, axis)
	local a0 = make("Attachment", {Position = axis * width / 2}, part)
	local a1 = make("Attachment", {Position = -axis * width / 2}, part)
	local trail = make("Trail", {Attachment0 = a0, Attachment1 = a1, Enabled = false, Lifetime = lifetime,
		FaceCamera = true, LightEmission = 1, LightInfluence = 0, Brightness = 3, MinLength = 0.05,
		Color = ColorSequence.new(color0, color1), Transparency = NumberSequence.new(0.2, 1),
		WidthScale = NumberSequence.new(1, 0)}, part)
	return {trail = trail, count = 0}
end

-- enciende la cola solo cuando la partícula ya lleva unos frames colocada (evita rayas falsas)
local function tail(tr, position, on)
	if not on or (tr.last and (position - tr.last).Magnitude > 120) then
		tr.count = 0
		if tr.trail.Enabled then
			tr.trail.Enabled = false
			tr.trail:Clear()
		end
	else
		tr.count += 1
		if tr.count == 3 then tr.trail.Enabled = true end
	end
	tr.last = position
end

-- estira la partícula hacia atrás según su velocidad: cola en TODAS, casi gratis
local function streak(o, point, dt, thickness, maxLength, move)
	local last = o.last
	o.last = point
	if not last or (point - last).Magnitude > 150 then
		move(o.part, CFrame.new(point))
		return
	end
	local delta = point - last
	local distance = delta.Magnitude
	if distance < 0.02 then return end
	local length = math.clamp(distance / dt * 0.07, thickness, maxLength)
	if math.abs(length - o.length) > 0.3 then
		o.length = length
		o.part.Size = Vector3.new(thickness, thickness, length)
	end
	move(o.part, CFrame.lookAt(point, point + delta) * CFrame.new(0, 0, o.length / 2))
end

local function starSpeed(t)
	if t < BOOM then
		local p = clamp01((t - START[3]) / (BOOM - START[3]))
		return 35 + 75 * span(t, 4, START[3]) + 950 * p * p
	end
	return 1200 - 1120 * span(t, BOOM + 0.5, START[7] + 5)
end

---------------------------------------------------------------- SONIDO
local SFX = {
	fall = "rbxasset://sounds/action_falling.mp3",
	land = "rbxasset://sounds/action_jump_land.mp3",
	jump = "rbxasset://sounds/action_jump.mp3",
	splash = "rbxasset://sounds/impact_water.mp3",
	swim = "rbxasset://sounds/action_swim.mp3",
	ping = "rbxasset://sounds/electronicpingshort.wav",
}
-- elige la variante de cada sonido que de verdad cargue en este cliente
local function checkSounds()
	for name, id in pairs(SFX) do
		local base = id:match("^(.*)%.%w+$")
		local found = false
		for _, candidate in ipairs({id, base .. ".mp3", base .. ".ogg", base .. ".wav"}) do
			local test = make("Sound", {SoundId = candidate}, SoundService)
			local limit = os.clock() + 0.5
			while test.TimeLength <= 0 and os.clock() < limit do task.wait() end
			found = test.TimeLength > 0
			test:Destroy()
			if found then
				SFX[name] = candidate
				break
			end
		end
		if not found then warn("BlackHole: no cargó el sonido " .. name) end
	end
end

local SPACE = {{"ReverbSoundEffect", {DecayTime = 6, Density = 1, Diffusion = 1, DryLevel = -4, WetLevel = 0}}}
local ECHO = {{"EchoSoundEffect", {Delay = 0.22, Feedback = 0.45, DryLevel = 0, WetLevel = -5}}, SPACE[1]}
local HUGE = {SPACE[1],
	{"EqualizerSoundEffect", {LowGain = 10, MidGain = 0, HighGain = -16}},
	{"DistortionSoundEffect", {Level = 0.6}}}
local SWIRL = {SPACE[1], {"FlangeSoundEffect", {Depth = 0.8, Mix = 0.8, Rate = 1.5}}}

local function sound(s, id, volume, speed, effects, looped)
	if id == "" then return nil end
	local snd = make("Sound", {SoundId = id, Volume = volume * VOLUME, PlaybackSpeed = speed,
		Looped = looped or false}, s.sounds)
	for _, effect in ipairs(effects or {}) do make(effect[1], effect[2], snd) end
	if not looped then snd.Ended:Connect(function() snd:Destroy() end) end
	snd:Play()
	return snd
end

-- sonidos espaciales creados por el propio script (necesita writefile y getcustomasset)
local CUSTOM = {}
local RATE = 22050

local function writeWav(name, seconds, loop, gen)
	local n = math.floor(RATE * seconds)
	local samples, peak = table.create(n, 0), 0.001
	for i = 1, n do
		local x = (i - 1) / RATE
		local v = gen(x, x / seconds)
		samples[i] = v
		peak = math.max(peak, math.abs(v))
	end
	local data = buffer.create(44 + n * 2)
	buffer.writestring(data, 0, "RIFF")
	buffer.writeu32(data, 4, 36 + n * 2)
	buffer.writestring(data, 8, "WAVEfmt ")
	buffer.writeu32(data, 16, 16)
	buffer.writeu16(data, 20, 1)
	buffer.writeu16(data, 22, 1)
	buffer.writeu32(data, 24, RATE)
	buffer.writeu32(data, 28, RATE * 2)
	buffer.writeu16(data, 32, 2)
	buffer.writeu16(data, 34, 16)
	buffer.writestring(data, 36, "data")
	buffer.writeu32(data, 40, n * 2)
	for i = 1, n do
		local edge = loop and 1 or math.min(1, i / 150, (n - i) / 150)
		buffer.writei16(data, 44 + (i - 1) * 2, math.floor(samples[i] / peak * 0.9 * 32767 * edge))
	end
	local file = "BH_" .. name .. ".wav"
	writefile(file, buffer.tostring(data))
	CUSTOM[name] = getcustomasset(file)
end

local function noise()
	local v = 0
	return function(cut)
		v += (math.random() * 2 - 1 - v) * (1 - math.exp(-TAU * cut / RATE))
		return v
	end
end

local function osc()
	local phase = 0
	return function(freq)
		phase += TAU * freq / RATE
		return phase
	end
end

local function synthSounds()
	if not (writefile and getcustomasset) then return end
	local function build(name, seconds, loop, factory)
		local ok, problem = pcall(function() writeWav(name, seconds, loop, factory()) end)
		if not ok then warn("BlackHole: " .. name .. ": " .. tostring(problem)) end
		task.wait()
	end
	build("boom", 3.5, false, function()
		local low, sub = noise(), osc()
		return function(x)
			local v = math.sin(sub(28 + 95 * math.exp(-x * 3))) * math.exp(-x * 1.1)
				+ low(120 + 2600 * math.exp(-x * 6)) * 2.4 * math.exp(-x * 1.5)
			if x < 0.05 then v += (math.random() * 2 - 1) * (1 - x / 0.05) end
			return math.tanh(v * 1.7)
		end
	end)
	build("whoosh", 1.2, false, function()
		local low = noise()
		return function(_, p)
			local e = math.max(0, math.sin(math.pi * p))
			return low(200 + 5200 * e ^ 3) * e * e
		end
	end)
	build("riser", 5.4, false, function()
		local low, a, b, c = noise(), osc(), osc(), osc()
		return function(_, p)
			local f = 80 * 2 ^ (p * 3.8)
			local saws = (a(f) / TAU % 1) + (b(f * 1.012) / TAU % 1) - 1
			local tremolo = 0.6 + 0.4 * math.sin(c(4 + 22 * p))
			return (saws * 0.45 * tremolo + low(300 + 6000 * p * p) * 1.1) * p ^ 1.4
		end
	end)
	build("suck", 1.4, false, function()
		local low, a = noise(), osc()
		return function(_, p)
			return (low(100 + 7500 * p ^ 3) * 2 + math.sin(a(60 + 600 * p ^ 3)) * 0.4) * p ^ 3.5
		end
	end)
	build("zap", 0.35, false, function()
		local a = osc()
		return function(x)
			local phase = a(2600 * math.exp(-x * 12) + 120)
			return (math.sin(phase + 3 * math.sin(phase * 2.7)) + (math.random() * 2 - 1) * 0.5) * math.exp(-x * 11)
		end
	end)
	build("shimmer", 2.5, false, function()
		return function(x, p)
			local v = 0
			for k, f in ipairs({880, 1318.5, 1760, 2637, 3520}) do
				local q = clamp01(p * 1.6 - (k - 1) * 0.14)
				v += math.sin(TAU * f * x) * math.max(0, math.sin(math.pi * q)) * (0.6 + 0.4 * math.sin(x * 13 + k)) / k ^ 0.5
			end
			return v * (1 - p)
		end
	end)
	build("heart", 0.6, false, function()
		local function thump(d)
			if d < 0 then return 0 end
			return math.sin(TAU * (48 * d + 2 * (1 - math.exp(-d * 20)))) * math.exp(-d * 13)
		end
		return function(x) return thump(x) + 0.7 * thump(x - 0.22) end
	end)
	build("drone", 4, true, function() -- frecuencias con ciclos enteros: se repite sin cortes
		return function(x)
			return (math.sin(TAU * 40 * x) + 0.5 * math.sin(TAU * 60.5 * x) + 0.3 * math.sin(TAU * 80.25 * x))
				* (0.75 + 0.25 * math.sin(TAU * 0.5 * x))
		end
	end)
end

-- respaldo con sonidos incluidos en Roblox si no se pueden crear archivos
local FALLBACK = {
	boom = {"land", 0.15, HUGE}, whoosh = {"fall", 1.7, SPACE}, riser = {"fall", 0.55, SWIRL},
	suck = {"swim", 0.3, SWIRL}, zap = {"splash", 3, ECHO}, shimmer = {"ping", 1.5, ECHO},
	heart = {"land", 0.3, HUGE},
}

local function fx(s, name, volume, speed)
	if CUSTOM[name] then
		return sound(s, CUSTOM[name], volume, speed or 1, name ~= "heart" and SPACE or nil)
	end
	local f = FALLBACK[name]
	return sound(s, SFX[f[1]], volume, f[2] * (speed or 1), f[3])
end

local function bigBoom(s, strength)
	fx(s, "boom", 3 * strength, 0.85 + (1 - strength) * 0.5)
	sound(s, SFX.splash, 3 * strength, 0.18, HUGE)
	sound(s, SFX.land, 3 * strength, 0.12, HUGE)
	sound(s, SFX.splash, 2 * strength, 0.45, HUGE)
	sound(s, SFX.fall, 1.5 * strength, 0.1, HUGE)
end

local function buildAudio(s)
	s.drone = sound(s, CUSTOM.drone or SFX.fall, 0, CUSTOM.drone and 1 or 0.22, SPACE, true)
	s.rumble = sound(s, SFX.swim, 0, 0.18, HUGE, true)
	s.riser = sound(s, SFX.fall, 0, 0.4, SWIRL, true)

	local events = {}
	local function at(time, fn) table.insert(events, {time = time, fn = fn}) end
	local function custom(time, name, volume, looped)
		at(time, function() sound(s, AUDIO_IDS[name], volume, 1, nil, looped) end)
	end
	custom(0, "Ambient", 0.5, true)
	custom(START[2], "Particles", 0.5)
	custom(START[3], "Charge", 0.6)
	custom(START[4], "Collapse", 0.8)
	custom(BOOM + HITSTOP, "Explosion", 1)
	custom(START[7], "Restore", 0.6)

	for i = 1, 4 do
		at(START[3] + i, function() sound(s, SFX.jump, 1.2, 0.18 + i * 0.04, ECHO) end)
	end
	at(START[4], function() bigBoom(s, 0.4) end)
	at(START[5], function() sound(s, SFX.ping, 1, 0.2, ECHO) end)
	at(BOOM, function() -- "shiiing" del frame de impacto
		sound(s, SFX.ping, 2, 0.3, SPACE)
		sound(s, SFX.ping, 1, 3, ECHO)
	end)
	at(BOOM + HITSTOP, function() bigBoom(s, 1) end)
	at(BOOM + HITSTOP + 0.9, function() bigBoom(s, 0.6) end)
	at(BOOM + HITSTOP + 2.3, function() bigBoom(s, 0.35) end)
	for i, speed in ipairs({0.5, 0.63, 0.75, 1, 1.26, 1.5}) do
		at(START[7] + i * 0.4, function() sound(s, SFX.ping, 0.6, speed, ECHO) end)
	end
	at(START[3], function() fx(s, "suck", 2, 0.7) end)
	at(START[3] + 2, function() fx(s, "shimmer", 1.2, 0.6) end)
	at(BOOM - 6, function() fx(s, "riser", 2.2) end)
	at(BOOM - 2, function() fx(s, "suck", 3) end)
	for i = 0, 3 do
		at(START[7] + i * 1.6, function() fx(s, "shimmer", 1.3, 0.8 + i * 0.15) end)
	end
	at(SUMMON, function() fx(s, "shimmer", 1.4, 1.5) end)
	at(SUMMON + 0.6, function() fx(s, "heart", 2, 1.4) end)
	at(RELEASE - 1.4, function() fx(s, "suck", 2.4) end)
	at(RELEASE, function()
		fx(s, "whoosh", 3, 1.8)
		fx(s, "zap", 1.5, 0.8)
	end)
	at(ARRIVE, function()
		fx(s, "zap", 1.8, 0.5)
		bigBoom(s, 0.3)
	end)
	table.sort(events, function(a, b) return a.time < b.time end)
	s.events, s.nextEvent = events, 1
end

local function updateAudio(s, real, t)
	while s.events[s.nextEvent] and real >= s.events[s.nextEvent].time do
		s.events[s.nextEvent].fn()
		s.nextEvent += 1
	end

	-- silencio total justo antes de explotar
	local duck = real < BOOM + HITSTOP and 1 - span(real, BOOM - 0.7, BOOM - 0.3) or 1
	local fade = 1 - span(t, START[7] + 4, TOTAL - 1)
	local before = t < BOOM and 1 or 0
	s.drone.Volume = 0.7 * span(t, 0, 4) * fade * duck * VOLUME
	s.rumble.Volume = 1.4 * span(t, START[3], START[4]) * (1 - span(t, BOOM, BOOM + 4)) * duck * VOLUME
	s.riser.Volume = 1.6 * span(t, START[4], BOOM - 2) * before * duck * VOLUME
	s.riser.PlaybackSpeed = 0.4 + span(t, START[4], BOOM) ^ 2 * 2.4

	-- estrellas que pasan: cada vez más seguidas y agudas
	local quiet = (real > BOOM - 0.8 and real < BOOM + HITSTOP + 1)
	local rush = clamp01((starSpeed(t) - 60) / 900)
	if t > START[2] and t < TOTAL - 6 and not quiet and real - (s.lastPass or 0) > 1.8 - 1.55 * rush then
		s.lastPass = real
		fx(s, "whoosh", 0.3 + 0.7 * rush, between(0.8, 1.15) + rush * 0.8)
	end
	-- piezas del suelo despegando
	if t > START[4] and t < START[4] + 8 and real - (s.lastTile or 0) > 0.35 then
		s.lastTile = real
		fx(s, "whoosh", 0.7, between(0.45, 0.75))
	end
	-- campanitas mientras nacen las partículas
	if t > ARRIVE and t < START[4] and real - (s.lastPing or 0) > 0.17 then
		s.lastPing = real
		sound(s, SFX.ping, 0.12, pick({0.75, 1, 1.12, 1.5, 2, 2.25}), ECHO)
	end
	-- rayos
	if t > START[4] and t < BOOM - 0.8 and real - (s.lastZap or 0) > between(0.3, 0.9) then
		s.lastZap = real
		fx(s, "zap", 0.6, between(0.8, 1.4))
	end
	-- latido
	local index = math.floor((t * 3.4 - math.pi / 2) / TAU)
	if index ~= s.beatIndex then
		s.beatIndex = index
		if t > START[4] + 3 and t < BOOM - 0.8 then fx(s, "heart", 2.8) end
	end
end

---------------------------------------------------------------- TEXTURAS
local function paint(size, shader)
	local ok, image = pcall(function()
		local img = AssetService:CreateEditableImage({Size = Vector2.new(size, size)})
		local data = buffer.create(size * size * 4)
		for y = 0, size - 1 do
			for x = 0, size - 1 do
				local u, v = (x + 0.5) / size * 2 - 1, (y + 0.5) / size * 2 - 1
				local color, alpha = shader(math.sqrt(u * u + v * v), math.atan2(v, u))
				local i = (y * size + x) * 4
				buffer.writeu8(data, i, math.floor(color.R * 255))
				buffer.writeu8(data, i + 1, math.floor(color.G * 255))
				buffer.writeu8(data, i + 2, math.floor(color.B * 255))
				buffer.writeu8(data, i + 3, math.floor(clamp01(alpha) * 255))
			end
		end
		img:WritePixelsBuffer(Vector2.zero, img.Size, data)
		return img
	end)
	return ok and image or nil
end

local function imageLabel(image, parent)
	local label = make("ImageLabel", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1)}, parent)
	label.ImageContent = Content.fromObject(image)
	return label
end

---------------------------------------------------------------- ESCENA
local function buildScene(s, profile)
	local folder = s.folder

	for _, axis in ipairs({Vector3.xAxis, Vector3.yAxis, Vector3.zAxis}) do
		for _, sign in ipairs({-1, 1}) do
			local wall = neon(folder, cube(2048) * (Vector3.one - axis) + axis * 4, BLACK)
			wall.Material = Enum.Material.SmoothPlastic
			wall.CFrame = CFrame.new(ORIGIN + axis * sign * 1000)
		end
	end

	s.twinkle = {}
	for i = 1, profile.stars do
		local size = between(0.6, 2.4)
		local part = neon(folder, cube(size), WHITE:Lerp(BLUE, rng:NextNumber()), 0, Enum.PartType.Ball)
		part.CFrame = CFrame.new(ORIGIN + rng:NextUnitVector() * between(450, 900))
		if i % 3 == 0 then
			table.insert(s.twinkle, {part = part, size = size, phase = between(0, TAU), speed = between(2, 7)})
		end
	end

	s.warp = {}
	for i = 1, profile.warp do
		local color = pick({WHITE, WHITE, CYAN, VIOLET, BLUE})
		local w = {part = neon(folder, Vector3.new(1, 0.2, 0.2), color, 1),
			x = between(0, 1100), y = between(-190, 340), z = between(-520, -100), speed = between(0.5, 1.6),
			thick = between(0.18, 0.5)}
		if i % 9 == 0 then w.tail = addTrail(w.part, color, VIOLET, 0.6, 0.3, Vector3.yAxis) end
		table.insert(s.warp, w)
	end

	s.meteors = {}
	for _ = 1, 16 do
		local color = pick({WHITE, CYAN, GOLD})
		local part = neon(folder, Vector3.new(26, 0.7, 0.7), color, 1)
		table.insert(s.meteors, {part = part, offset = rng:NextNumber(), rate = between(0.12, 0.3),
			y = between(60, 320), z = between(-420, -150),
			tail = addTrail(part, color, VIOLET, 2.5, 0.9, Vector3.yAxis)})
	end

	s.auroras = {}
	for i = 1, 6 do
		local a = beam(folder, pick({CYAN, VIOLET, BLUE}), pick({VIOLET, BLUE}), 0.82)
		local y, z = 20 + i * 32, -260 - i * 25
		a.a0.CFrame = CFrame.new(-420, y, z) * CFrame.Angles(0, 0, math.pi / 2)
		a.a1.CFrame = CFrame.new(420, y + between(-60, 60), z) * CFrame.Angles(0, 0, math.pi / 2)
		a.beam.Width0, a.beam.Width1 = 45, 45
		table.insert(s.auroras, a)
	end

	s.tiles = {}
	local n, total = profile.tiles, 220
	local w = total / n
	for i = 0, n - 1 do
		for j = 0, n - 1 do
			local home = CFrame.new(ORIGIN + Vector3.new((i + 0.5) * w - total / 2, -2, (j + 0.5) * w - total / 2))
			local part = neon(folder, Vector3.new(w - 0.15, 3, w - 0.15), Color3.fromRGB(28, 26, 40))
			part.Material = Enum.Material.Slate
			part.CFrame = home
			local glow = neon(folder, Vector3.new(w, 0.2, w), VIOLET, 1)
			glow.CFrame = home * CFrame.new(0, -0.5, 0)
			local distance = (home.Position - HOLE).Magnitude
			local index = #s.tiles
			local tile = {part = part, glow = glow, home = home, size = part.Size, distance = distance,
				small = Vector3.new(between(1.4, 2.8), 0.7, between(1.4, 2.8)), color = part.Color,
				ring = 2 + index % 3, angle = index * 2.399963, offR = between(-2.5, 2.5), offY = between(-1.2, 1.2),
				leave = START[4] + clamp01((distance - 30) / 180) * 6 + between(0, 1.5),
				ret = START[7] + between(0, 2.2), out = rng:NextUnitVector() * between(110, 380),
				spin = rng:NextUnitVector()}
			if index % 2 == 0 then tile.tail = addTrail(part, VIOLET, CYAN, 1.3, 0.45, Vector3.xAxis) end
			table.insert(s.tiles, tile)
		end
	end

	s.rocks = {}
	for i = 1, 100 do
		local side = i % 2 == 0 and 1 or -1
		local part = neon(folder, Vector3.new(between(1, 7), between(1, 5), between(1, 6)), Color3.fromRGB(45, 36, 65))
		part.Material = Enum.Material.Slate
		local rock = {part = part, spin = rng:NextUnitVector(), phase = between(0, TAU),
			home = Vector3.new(side * between(45, 170), between(-15, 90), between(-70, 30))}
		if i % 3 == 0 then rock.tail = addTrail(part, VIOLET, BLUE, 2, 1, Vector3.yAxis) end
		table.insert(s.rocks, rock)
	end

	s.core = neon(folder, Vector3.one, BLACK, 0, Enum.PartType.Ball)
	s.core.Material = Enum.Material.SmoothPlastic

	local diskImage = paint(profile.tex, function(r, a)
		local q = r * 4
		local swirl = math.noise(math.cos(a + q * 1.7) * 2.2, math.sin(a + q * 1.7) * 2.2, q * 3.1)
		local fine = math.noise(math.cos(a + q) * 7, math.sin(a + q) * 7, q * 8)
		local lanes = 0.55 + 0.45 * math.sin(q * 19 + swirl * 6)
		local color = q < 1.8 and WHITE:Lerp(GOLD, clamp01((q - 1.1) / 0.7))
			or q < 2.7 and GOLD:Lerp(CYAN, (q - 1.8) / 0.9)
			or CYAN:Lerp(VIOLET, clamp01((q - 2.7) / 1.1))
		return color, clamp01((q - 1.12) * 5) * clamp01((4 - q) / 1.3) * lanes * (0.75 + swirl * 0.7 + fine * 0.5)
	end)
	s.disks = {}
	if diskImage then
		for layer = 1, 2 do
			local plate = neon(folder, Vector3.new(R * 8, 0.05, R * 8), WHITE, 1)
			local labels = {}
			for _, face in ipairs({Enum.NormalId.Top, Enum.NormalId.Bottom}) do
				local gui = make("SurfaceGui", {Face = face, LightInfluence = 0, Brightness = 3,
					SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(1024, 1024)}, plate)
				table.insert(labels, imageLabel(diskImage, gui))
			end
			table.insert(s.disks, {part = plate, labels = labels, speed = layer == 1 and 0.55 or -0.2, height = layer * 0.35})
		end
	end

	local haloImage = paint(profile.tex, function(r, a)
		local ring = math.exp(-((r - 0.5) / 0.022) ^ 2)
		local glow = math.exp(-((r - 0.55) / 0.17) ^ 2) * (0.55 + 0.25 * math.sin(a * 3 + r * 20))
		return WHITE:Lerp(VIOLET, clamp01((r - 0.48) * 3)), (ring + glow) * clamp01((1 - r) * 4) * clamp01((r - 0.43) * 30)
	end)
	s.halo = make("BillboardGui", {Adornee = s.core, LightInfluence = 0, Brightness = 3, Size = UDim2.new()}, s.core)
	if haloImage then imageLabel(haloImage, s.halo) end

	s.nebulae = {}
	local cloud = paint(128, function(r, a)
		return WHITE, clamp01(1 - r) * (0.6 + math.noise(r * 4, math.cos(a) * 2, math.sin(a) * 2))
	end)
	if cloud then
		for i = 1, 10 do
			local anchor = neon(folder, Vector3.one, WHITE, 1)
			anchor.CFrame = CFrame.new(HOLE + Vector3.new(between(-280, 280), between(-60, 220), between(-320, -90)))
			local gui = make("BillboardGui", {Size = UDim2.fromScale(230, 170), LightInfluence = 0, Brightness = 2}, anchor)
			local label = imageLabel(cloud, gui)
			label.ImageColor3 = ({CYAN, VIOLET, BLUE})[i % 3 + 1]
			label.ImageTransparency = 1
			table.insert(s.nebulae, label)
		end
	end

	local function segments(count, color, thickness, length)
		local list = {}
		for k = 1, count do
			table.insert(list, {part = neon(folder, Vector3.new(thickness, thickness, length), color, 1), angle = k / count * TAU})
		end
		return list
	end

	s.rings = {}
	for i, info in ipairs({{1.3, 1.6, 0, 0}, {2.1, -0.9, 0.12, 0.05}, {2.8, 0.6, -0.18, 0.1}, {3.6, -0.35, 0.3, -0.2}}) do
		local radius = info[1] * R
		table.insert(s.rings, {radius = radius, speed = info[2], tilt = CFrame.Angles(info[3], 0, info[4]),
			parts = segments(72, BANDS[i + 1][2], 0.22, TAU * radius / 72 * 0.8)})
	end

	s.blasts = {}
	for i, color in ipairs({WHITE, CYAN, VIOLET, GOLD, BLUE}) do
		table.insert(s.blasts, {parts = segments(90, color, 1, 1), delay = (i - 1) * 0.38,
			tilt = CFrame.Angles((i - 3) * 0.45, 0, ((i % 3) - 1) * 0.6)})
	end

	s.arms = {}
	for i = 1, 6 do
		table.insert(s.arms, beam(folder, pick({CYAN, BLUE, VIOLET}), pick({WHITE, GOLD}), 0.35))
	end

	s.jets = {}
	for _, sign in ipairs({1, -1}) do
		local jet = beam(folder, CYAN, VIOLET, 0.25)
		jet.a1.Position = (TILT * CFrame.new(0, sign * 180, 0)).Position - HOLE
		table.insert(s.jets, jet)
	end

	s.bolts = {}
	for _ = 1, 9 do
		local bolt = {}
		for _ = 1, 7 do
			table.insert(bolt, neon(folder, Vector3.one, pick({WHITE, CYAN, VIOLET}), 1))
		end
		table.insert(s.bolts, bolt)
	end

	s.particles = {}
	local every = math.max(1, math.floor(profile.particles / profile.trails))
	for i = 1, profile.particles do
		local band = pick(BANDS)
		local size = between(0.08, 0.26)
		local color = rng:NextNumber() < 0.15 and WHITE or band[2]
		local part = neon(folder, cube(size), color, 1)
		local birth = ARRIVE + 0.1 + (i / profile.particles) * 10.3 + between(0, 0.8)
		local p = {part = part, size = size, length = size, angle = between(0, TAU), birth = birth,
			arrive = birth + between(2.6, 3.8), band = band[1] * R + between(-3.5, 3.5),
			speed = 2.6 / band[1] ^ 0.8 * between(0.9, 1.1),
			from = HOLE + Vector3.new((i % 2 == 0 and 1 or -1) * between(240, 430), between(-50, 150), between(-60, 30)),
			lift = between(-1.2, 1.2), out = rng:NextUnitVector() * between(100, 420), alpha = 1}
		if i % every == 0 then p.tail = addTrail(part, color, VIOLET, size * 3.5, 0.45, Vector3.xAxis) end
		table.insert(s.particles, p)
	end

	-- luz suave fija sobre el personaje (sin partículas visibles)
	local rimPart = neon(folder, Vector3.one, WHITE, 1)
	rimPart.CFrame = CFrame.new(CHAR_POS + Vector3.new(-3, 4, -6))
	s.rim = make("PointLight", {Color = CYAN, Range = 18, Brightness = 0, Shadows = true}, rimPart)

	s.shock = neon(folder, Vector3.one, CYAN, 1, Enum.PartType.Ball)
	s.shock.Material = Enum.Material.ForceField
	s.wave = neon(folder, Vector3.one, VIOLET, 1, Enum.PartType.Ball)
	s.wave.Material = Enum.Material.ForceField
end

---------------------------------------------------------------- EXPLOSIÓN ANIME
local function buildFX(s, profile)
	local folder = s.folder

	s.sparks = {}
	for _ = 1, profile.sparks do
		local color = pick({WHITE, GOLD, CYAN, VIOLET, ORANGE})
		local thick = between(0.3, 0.9)
		local part = neon(folder, cube(thick), color, 1)
		table.insert(s.sparks, {part = part, thick = thick, length = thick, dir = rng:NextUnitVector(),
			speed = between(120, 420), drag = between(0.6, 1.4), delay = between(0, 0.6),
			tail = addTrail(part, color, VIOLET, thick * 2.2, between(0.4, 0.9), Vector3.xAxis)})
	end

	s.rays = {}
	for i = 1, profile.rays do
		local a = i / profile.rays * TAU + between(-0.1, 0.1)
		table.insert(s.rays, {part = neon(folder, Vector3.one, pick({WHITE, WHITE, CYAN, VIOLET, GOLD}), 1),
			dir = Vector3.new(math.cos(a), math.sin(a), between(-0.5, 0.1)).Unit, width = between(1, 6)})
	end

	s.pillars = {}
	for _, info in ipairs({{WHITE, 14, 0}, {CYAN, 34, 0.55}}) do
		local part = neon(folder, Vector3.one, info[1], 1, Enum.PartType.Cylinder)
		table.insert(s.pillars, {part = part, width = info[2], alpha = info[3]})
	end

	s.fireballs = {}
	for _, info in ipairs({{WHITE, 0, 0.7, 70}, {GOLD, 0.12, 1.3, 100}, {VIOLET, 0.3, 2.2, 130}}) do
		table.insert(s.fireballs, {part = neon(folder, Vector3.one, info[1], 1, Enum.PartType.Ball),
			delay = info[2], life = info[3], size = info[4]})
	end

	s.bursts = {}
	for i = 1, 14 do
		local color = pick({CYAN, VIOLET, GOLD, ORANGE})
		local ball = neon(folder, Vector3.one, color, 1, Enum.PartType.Ball)
		local ring = neon(folder, Vector3.one, color, 1, Enum.PartType.Ball)
		ring.Material = Enum.Material.ForceField
		table.insert(s.bursts, {ball = ball, ring = ring, delay = 0.5 + i * 0.27, size = between(18, 42),
			position = HOLE + Vector3.new(between(-110, 110), between(-35, 80), between(-70, 10))})
	end

	-- energía que se concentra antes de explotar
	s.gather = {}
	for _ = 1, profile.gather do
		table.insert(s.gather, {part = neon(folder, Vector3.one, pick({WHITE, CYAN, VIOLET}), 1),
			dir = rng:NextUnitVector(), rate = between(0.8, 1.8), offset = rng:NextNumber()})
	end

	-- silueta del frame de impacto
	s.highlight = make("Highlight", {Adornee = s.double, Enabled = false, FillTransparency = 0,
		OutlineTransparency = 0, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop}, folder)

	-- líneas de velocidad de anime
	local function overlay(zindex)
		return make("Frame", {BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = WHITE, BackgroundTransparency = 1, ZIndex = zindex}, s.gui)
	end
	s.lines = {}
	for _ = 1, profile.lines do
		local line = overlay(2)
		make("UIGradient", {Transparency = NumberSequence.new(1, 0)}, line)
		table.insert(s.lines, line)
	end
	s.cross = {}
	for _, angle in ipairs({0, 90, 45, -45}) do
		local bar = overlay(3)
		bar.Rotation = angle
		make("UIGradient", {Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1)})}, bar)
		table.insert(s.cross, bar)
	end
	s.flash = make("Frame", {BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE,
		BackgroundTransparency = 1, ZIndex = 3}, s.gui)
end

local function drawLines(s, center, power, time)
	if time - (s.lastLines or -1) < 0.06 then return end
	s.lastLines = time
	local reach = workspace.CurrentCamera.ViewportSize.Magnitude
	for _, line in ipairs(s.lines) do
		if power > 0.03 and center then
			local angle = between(0, TAU)
			local length = between(0.1, 0.35) * reach
			local distance = between(0.18, 0.4) * reach + length / 2
			line.Position = UDim2.fromOffset(center.X + math.cos(angle) * distance, center.Y + math.sin(angle) * distance)
			line.Size = UDim2.fromOffset(length, between(1, 5))
			line.Rotation = math.deg(angle)
			line.BackgroundTransparency = 1 - power * between(0.4, 1)
		else
			line.BackgroundTransparency = 1
		end
	end
end

local function updateFX(s, t, eye, move)
	local real, dt = s.real, s.dt
	local boom = t - BOOM
	local hit = real >= BOOM and real < BOOM + HITSTOP
	local after = real - BOOM - HITSTOP
	local camera = workspace.CurrentCamera

	local charge = span(t, BOOM - 7, BOOM - 4) * (t < BOOM - 0.3 and 1 or 0)
	for _, g in ipairs(s.gather) do
		local k = (t * g.rate + g.offset) % 1
		local point = HOLE + g.dir * (R * 0.6 + (1 - k) ^ 2 * 140)
		g.part.Transparency = clearView(point, eye) and 1 - charge * k or 1
		if charge > 0 then
			g.part.Size = Vector3.new(0.3, 0.3, 3 + k * 16)
			move(g.part, CFrame.lookAt(point, HOLE))
		end
	end

	for _, p in ipairs(s.sparks) do
		local age = boom - p.delay
		if age > 0 and age < 6 then
			local point = HOLE + p.dir * p.speed * (1 - math.exp(-p.drag * age)) / p.drag
			local visible = clearView(point, eye)
			p.part.Transparency = visible and clamp01((age - 3.5) / 2.5) or 1
			streak(p, point, dt, p.thick, 16, move)
			tail(p.tail, point, visible and age < 5)
		elseif p.last then
			p.last = nil
			p.part.Transparency = 1
			move(p.part, PARKED)
			tail(p.tail, PARKED.Position, false)
		end
	end

	local k = boom / 2.8
	for _, ray in ipairs(s.rays) do
		local active = after > 0 and k < 1
		ray.part.Transparency = active and 0.15 + k * 0.85 or 1
		if active then
			local length = 60 + easeOut(k) * 500
			local width = math.max(0.05, ray.width * (1 - k) ^ 2)
			ray.part.Size = Vector3.new(width, width, length)
			move(ray.part, CFrame.lookAt(HOLE + ray.dir * length / 2, HOLE + ray.dir * length))
		end
	end

	for _, pillar in ipairs(s.pillars) do
		local q = boom / 4
		local active = after > 0 and q < 1
		pillar.part.Transparency = active and pillar.alpha + (1 - pillar.alpha) * q or 1
		if active then
			local width = math.max(0.05, pillar.width * (1 - q) ^ 1.5 * (1 + math.sin(real * 40) * 0.12))
			pillar.part.Size = Vector3.new(1400, width, width)
			move(pillar.part, TILT * CFrame.Angles(0, 0, math.pi / 2))
		end
	end

	for _, ball in ipairs(s.fireballs) do
		local q = (boom - ball.delay) / ball.life
		local active = after > 0 and q > 0 and q < 1
		ball.part.Transparency = active and 0.1 + q * 0.9 or 1
		if active then
			ball.part.Size = cube(R + easeOut(q) * ball.size)
			move(ball.part, CFrame.new(HOLE))
		end
	end

	for _, burst in ipairs(s.bursts) do
		local q = (boom - burst.delay) / 1.1
		local active = q > 0 and q < 1
		burst.ball.Transparency = active and q or 1
		burst.ring.Transparency = active and q or 1
		if active then
			local size = 4 + easeOut(q) * burst.size
			burst.ball.Size = cube(size)
			burst.ring.Size = cube(size * 1.7)
			move(burst.ball, CFrame.new(burst.position))
			move(burst.ring, CFrame.new(burst.position))
			if not burst.played then
				burst.played = true
				sound(s, SFX.splash, 0.8, between(0.35, 0.7), HUGE)
			end
		end
	end

	-- frame de impacto: silueta y contraste, solo dos cambios
	s.highlight.Enabled = hit and FLASHES
	if hit then
		s.blur.Size = 0
		if FLASHES then
			local first = real - BOOM < 0.22
			s.highlight.FillColor = first and BLACK or WHITE
			s.highlight.OutlineColor = first and WHITE or BLACK
			s.color.Saturation = -1
			s.color.Contrast = first and 1 or 1.6
			s.color.Brightness = first and 0.35 or -0.15
			s.color.TintColor = WHITE
		end
	end
	s.flash.BackgroundTransparency = (FLASHES and after > 0) and 1 - 0.85 * math.exp(-after * 4) or 1

	-- líneas de velocidad y estrella de luz
	local screen, front = camera:WorldToViewportPoint(HOLE)
	local view = camera.ViewportSize
	local reach = view.Magnitude
	local power = math.max(charge * 0.45, (real >= BOOM and boom < 5) and math.exp(-boom * 0.6) or 0)
	drawLines(s, front and Vector2.new(screen.X, screen.Y) or nil, power, real)
	local shine = (after > 0 and after < 1.6) and 1 - after / 1.6 or 0
	for i, bar in ipairs(s.cross) do
		bar.Position = UDim2.fromOffset(screen.X, screen.Y)
		bar.Size = UDim2.fromOffset(reach * (i < 3 and 1.8 or 0.9) * easeOut(after * 5), 2 + shine * (i < 3 and 14 or 6))
		bar.BackgroundTransparency = front and 1 - shine or 1
	end
end

local function buildDouble(s, character)
	local previous = character.Archivable
	character.Archivable = true
	local model = character:Clone()
	character.Archivable = previous
	for _, item in ipairs(model:GetDescendants()) do
		if item:IsA("LuaSourceContainer") or item:IsA("Highlight") or item:IsA("Light")
			or item:IsA("Sound") or item:IsA("ForceField") then
			item:Destroy()
		elseif item:IsA("BasePart") then
			item.Anchored = item.Name == "HumanoidRootPart"
			item.CanCollide, item.CanQuery, item.CanTouch = false, false, false
		end
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.EvaluateStateMachine = false
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
	model:PivotTo(character:GetPivot())
	model.Parent = s.actor
	s.double = model
	s.joints = {}
	for _, joint in ipairs(model:GetDescendants()) do
		local target, property
		if joint:IsA("Motor6D") then
			target, property = joint, "C0"
			joint.Transform = CFrame.identity
		elseif joint:IsA("AnimationConstraint") and joint.Attachment0 then
			target, property = joint.Attachment0, "CFrame"
		end
		if target then
			local name = joint.Name:gsub(" ", "")
			table.insert(s.joints, {name = name, target = target, property = property, c0 = target[property]})
		end
	end
	s.r6 = humanoid ~= nil and humanoid.RigType == Enum.HumanoidRigType.R6
end

---------------------------------------------------------------- ANIMACIÓN
-- cuadros clave: {segundo, altura, {articulación = {x, y, z} en grados}, golpe}
-- x+ = brazo/pierna hacia delante · y+ = girar a la izquierda · z+ = abrir el brazo derecho
local ANIM_R15 = {
	{1.2, 0, {}},
	{3.2, 0, {RightShoulder = {70, 0, 12}, RightElbow = {35, 0, 0}, RightWrist = {25, 0, 0}, LeftShoulder = {10, 0, -22},
		Neck = {-14, -12, 0}, Waist = {-4, -6, 0}}},
	{5.2, -0.35, {RightShoulder = {55, 0, 18}, RightElbow = {80, 0, 0}, LeftShoulder = {68, 0, 20}, LeftElbow = {62, 0, 0},
		Neck = {-20, 0, 0}, Waist = {-12, -10, 0}, RightHip = {18, 0, 6}, LeftHip = {18, 0, -6},
		RightKnee = {-30, 0, 0}, LeftKnee = {-30, 0, 0}}},
	{6.6, -0.2, {RightShoulder = {-65, 0, 62}, RightElbow = {85, 0, 0}, RightWrist = {20, 0, 0}, LeftShoulder = {82, 0, -8},
		LeftElbow = {8, 0, 0}, Waist = {10, -48, 0}, Neck = {-4, 40, 0}, LeftHip = {32, 0, -4}, LeftKnee = {-18, 0, 0},
		RightHip = {-22, 0, 6}, RightKnee = {-42, 0, 0}}},
	{6.9, -0.35, {RightShoulder = {106, 0, 0}, RightElbow = {0, 0, 0}, RightWrist = {0, 0, 0}, LeftShoulder = {-38, 0, -30},
		LeftElbow = {35, 0, 0}, Waist = {-18, 22, 0}, Neck = {14, -18, 0}, LeftHip = {42, 0, -4}, LeftKnee = {-48, 0, 0},
		RightHip = {-34, 0, 4}, RightKnee = {-14, 0, 0}}, true},
	{7.45, -0.35, {RightShoulder = {106, 0, 0}, RightElbow = {0, 0, 0}, RightWrist = {0, 0, 0}, LeftShoulder = {-38, 0, -30},
		LeftElbow = {35, 0, 0}, Waist = {-18, 22, 0}, Neck = {14, -18, 0}, LeftHip = {42, 0, -4}, LeftKnee = {-48, 0, 0},
		RightHip = {-34, 0, 4}, RightKnee = {-14, 0, 0}}},
	{7.8, -0.3, {RightShoulder = {45, 0, -38}, RightElbow = {22, 0, 0}, LeftShoulder = {-28, 0, -28}, LeftElbow = {30, 0, 0},
		Waist = {-30, 42, 0}, Neck = {22, -30, 0}, LeftHip = {36, 0, -4}, LeftKnee = {-42, 0, 0}, RightHip = {-28, 0, 4},
		RightKnee = {-20, 0, 0}}},
	{9.8, 0, {RightShoulder = {8, 0, 18}, LeftShoulder = {8, 0, -18}, RightElbow = {18, 0, 0}, LeftElbow = {18, 0, 0},
		Neck = {16, 0, 0}, Waist = {6, 0, 0}}},
	{12.5, 0, {}},
}
-- R6: sin codos, así que es más de anime: brazo al cielo, salto con giro y lanzamiento
local ANIM_R6 = {
	{1.2, 0, {}},
	{3.1, 0, {RightShoulder = {92, 0, 8}, LeftShoulder = {0, 0, -18}, Neck = {-10, -15, 0}}},
	{4.6, 0.4, {RightShoulder = {176, 0, 8}, LeftShoulder = {-12, 0, -48}, Neck = {28, 0, 0}, RootJoint = {6, 0, 0},
		RightHip = {0, 0, 8}, LeftHip = {0, 0, -8}}},
	{5.5, -0.3, {RightShoulder = {110, 0, 70}, LeftShoulder = {55, 0, -30}, RootJoint = {-14, -45, 0}, Neck = {0, 30, 0},
		RightHip = {-18, 0, 8}, LeftHip = {24, 0, -8}}},
	{6.6, 3.2, {RightShoulder = {-75, 0, 48}, LeftShoulder = {88, 0, -10}, RootJoint = {12, 305, 0}, Neck = {-6, 35, 0},
		RightHip = {-32, 0, 6}, LeftHip = {42, 0, -6}}},
	{6.9, 2.4, {RightShoulder = {108, 0, 0}, LeftShoulder = {-52, 0, -26}, RootJoint = {-18, 378, 0}, Neck = {16, -16, 0},
		RightHip = {30, 0, 4}, LeftHip = {-28, 0, -4}}, true},
	{7.45, 2.1, {RightShoulder = {108, 0, 0}, LeftShoulder = {-52, 0, -26}, RootJoint = {-18, 378, 0}, Neck = {16, -16, 0},
		RightHip = {30, 0, 4}, LeftHip = {-28, 0, -4}}},
	{7.9, 0, {RightShoulder = {38, 0, -42}, LeftShoulder = {-38, 0, -24}, RootJoint = {-28, 402, 0}, Neck = {24, -28, 0},
		RightHip = {-24, 0, 4}, LeftHip = {34, 0, -4}}},
	{9.8, 0, {RightShoulder = {0, 0, 22}, LeftShoulder = {0, 0, -22}, RootJoint = {0, 360, 0}, Neck = {16, 0, 0}}},
	{12.5, 0, {RootJoint = {0, 360, 0}}},
}
local ZERO = {0, 0, 0}

local function sample(keys, t)
	for i = 1, #keys - 1 do
		local a, b = keys[i], keys[i + 1]
		if t >= a[1] and t < b[1] then
			local x = (t - a[1]) / (b[1] - a[1])
			local k = b[4] and x ^ 2.4 or smooth(x) -- el golpe del lanzamiento acelera
			local result = {}
			for _, source in ipairs({a[3], b[3]}) do
				for name in pairs(source) do
					local u, v = a[3][name] or ZERO, b[3][name] or ZERO
					result[name] = {u[1] + (v[1] - u[1]) * k, u[2] + (v[2] - u[2]) * k, u[3] + (v[3] - u[3]) * k}
				end
			end
			return result, a[2] + (b[2] - a[2]) * k
		end
	end
	return nil, 0
end

local function pose(s, float, t, act)
	for i, j in ipairs(s.joints) do
		local name = j.name
		local angles = act and act[name] or ZERO
		local x, y, z = math.rad(angles[1]), math.rad(angles[2]), math.rad(angles[3])
		if name:find("Shoulder") or name:find("Hip") then
			local side = name:find("Left") and -1 or 1
			local amount = name:find("Shoulder") and 0.55 or 0.18
			z += side * float * (amount + math.sin(t * 1.7 + i) * 0.12)
		end
		j.target[j.property] = CFrame.new(j.c0.Position) * CFrame.fromEulerAnglesYXZ(x, y, z) * j.c0.Rotation
	end
end

---------------------------------------------------------------- NÚCLEO
local function buildThrow(s)
	local folder = s.folder
	s.hand = s.double:FindFirstChild(s.r6 and "Right Arm" or "RightHand")
	s.palm = CFrame.new(0, s.r6 and -1.35 or -0.5, 0)
	local orb = neon(folder, cube(0.2), WHITE, 1, Enum.PartType.Ball)
	s.orb = {part = orb, light = make("PointLight", {Color = WHITE, Range = 22, Brightness = 0, Shadows = true}, orb),
		tail = addTrail(orb, WHITE, CYAN, 1.6, 0.8, Vector3.yAxis)}
	s.orbAura = neon(folder, Vector3.one, CYAN, 1, Enum.PartType.Ball)
	s.orbAura.Material = Enum.Material.ForceField
	s.orbWave = neon(folder, Vector3.one, WHITE, 1, Enum.PartType.Ball)
	s.orbWave.Material = Enum.Material.ForceField
	s.motes = {}
	for _ = 1, 28 do
		table.insert(s.motes, {part = neon(folder, cube(0.07), pick({WHITE, WHITE, CYAN, VIOLET}), 1), length = 0.07,
			dir = rng:NextUnitVector(), rate = between(1, 2.2), offset = rng:NextNumber(), k = 0})
	end
end

local function updateThrow(s, t, move)
	local hand = s.hand and (s.hand.CFrame * s.palm).Position or CHAR_POS + Vector3.new(1.5, 1, -1)
	local point = hand
	local size = 0.15 + span(t, SUMMON, 5.6) * 1.1
	if t >= RELEASE then
		s.throwFrom = s.throwFrom or hand
		local k = clamp01((t - RELEASE) / (ARRIVE - RELEASE))
		point = s.throwFrom:Lerp(HOLE, k) -- línea recta
		size = 1.25 + span(t, RELEASE, ARRIVE) * 0.8 + span(t, ARRIVE, START[3]) * 5.5
	end
	s.orbPos = point

	local visible = t > SUMMON and t < START[3] + 3
	local shrink = 1 - span(t, START[3], START[3] + 3)
	local pulse = 1 + math.sin(s.real * 14) * 0.09
	local diameter = math.max(0.05, size * pulse * shrink)
	local orb = s.orb
	orb.part.Transparency = visible and 0 or 1
	orb.part.Size = cube(diameter)
	orb.light.Brightness = visible and 3 * shrink or 0
	move(orb.part, visible and CFrame.new(point) or PARKED)
	tail(orb.tail, point, visible and t > RELEASE and t < ARRIVE)
	s.orbAura.Size = cube(diameter * (2.1 + math.sin(s.real * 9) * 0.3))
	s.orbAura.Transparency = visible and 1 - 0.7 * shrink or 1
	move(s.orbAura, visible and CFrame.new(point) or PARKED)

	local q = (t - ARRIVE) / 1.3
	local active = q > 0 and q < 1
	s.orbWave.Transparency = active and q or 1
	if active then
		s.orbWave.Size = cube(2 + easeOut(q) * 55)
		move(s.orbWave, CFrame.new(HOLE))
	end

	-- motas diminutas que se juntan en la mano
	local gathering = t > SUMMON - 0.6 and t < RELEASE - 0.2
	for _, o in ipairs(s.motes) do
		local k = (t * o.rate + o.offset) % 1
		if k < o.k then o.last = nil end
		o.k = k
		o.part.Transparency = gathering and 1 - k or 1
		if gathering then
			streak(o, hand + o.dir * (1 - k) * 3.2, s.dt, 0.07, 0.9, move)
		end
	end
end

local function updateScene(s, t)
	local parts, frames = {}, {}
	local function move(part, cf)
		table.insert(parts, part)
		table.insert(frames, cf)
	end
	local real, dt = s.real, s.dt

	local form = span(t, START[3], START[3] + 6)
	local boom = t - BOOM
	local gone = span(boom, 0, 0.7)
	local impact = boom > 0 and math.exp(-boom * 0.8) or 0
	local restore = span(t, START[7], START[7] + 7)
	local fade = 1 - span(t, START[7] + 4, TOTAL - 1)
	local tension = span(t, START[4], BOOM - 1) * (1 - span(t, BOOM, BOOM + 1))
	local grow = 1 + span(t, START[5], BOOM - 2) * 0.35 - span(t, BOOM - 1.5, BOOM) * 0.8
	local alive = form * (1 - gone)
	local radius = math.max(0.05, R * grow * alive)
	local pulse = 1 + math.sin(t * 5) * 0.015
	local beat = math.max(0, math.sin(t * 3.4)) ^ 12 * tension

	-- personaje
	local float = span(t, START[4], START[4] + 4) * (1 - span(t, START[7] + 2, TOTAL - 2))
	local position = CHAR_POS + Vector3.new(0, float * (2 + math.sin(t * 1.3) * 0.4), 0)
	local act, lift = sample(s.r6 and ANIM_R6 or ANIM_R15, t)
	local body = position + Vector3.new(0, lift, 0)
	s.double:PivotTo(CFrame.lookAt(body, Vector3.new(HOLE.X, body.Y, HOLE.Z))
		* CFrame.Angles(float * 0.18, 0, float * math.sin(t) * 0.07))
	pose(s, float, t, act)
	updateThrow(s, t, move)

	-- cámara
	local camera = workspace.CurrentCamera
	local aspect = camera.ViewportSize.X / math.max(1, camera.ViewportSize.Y)
	local narrow = math.clamp(1.4 / aspect, 1, 1.6)
	local intro = 1 - span(t, 0, 8)
	local wide = span(boom, 0, 1.5) * (1 - span(t, START[7], TOTAL - 3))
	local offset = Vector3.new(4.5 + math.sin(t * 0.23) * 1.2 + intro * 5 + wide * 5,
		2.4 + intro * 2 + wide * 3, 9 * narrow + intro * 7 + wide * 14)
	local power = (0.1 + span(t, START[3], START[4]) * 0.25 + tension * 0.9 + impact * 4) * fade
	local jitter = Vector3.new(math.noise(real * 9, 1), math.noise(real * 9, 2), math.noise(real * 9, 3)) * power * 0.35
	local eye = position + offset + jitter
	local focus = position:Lerp(HOLE, 0.85) + jitter * 3
	-- planos de la invocación: primer plano lateral y luego por encima del hombro
	local shot = span(t, 1.6, 3.4) * (1 - span(t, ARRIVE + 0.2, ARRIVE + 2.6))
	if shot > 0 then
		local behind = span(t, 5.6, 6.7)
		local side = position + Vector3.new(7 * narrow, 1.8, -5.5 * narrow)
		local shoulder = position + Vector3.new(5.5 * narrow, 3.2, 10 * narrow)
		local arc = Vector3.new(math.sin(behind * math.pi) * 5, 0, 0)
		local aim = (position + Vector3.new(0.6, 1.4, -0.5)):Lerp(s.orbPos, span(t, RELEASE - 0.2, RELEASE + 0.5) * 0.85)
		eye = eye:Lerp(side:Lerp(shoulder, behind) + arc + jitter, shot)
		focus = focus:Lerp(aim, shot)
	end
	s.eye = eye
	local yaw = math.sin(t * 0.21) * 0.13 * fade + math.noise(real * 13, 11) * power * 0.025
	local pitch = math.sin(t * 0.16) * 0.05 * fade + math.noise(real * 15, 23) * power * 0.022
	local roll = math.sin(t * 0.3) * 0.03 * fade + math.noise(real * 9, 37) * power * 0.045
	local wobble = tension * 0.055 + impact * 0.16
	local sx = 1 + math.sin(t * 6) * wobble + beat * 0.06
	local sy = 1 - math.sin(t * 6) * wobble * 0.7
	local shear = math.sin(t * 4.3) * wobble * 0.6
	local implode = span(t, BOOM - 1.5, BOOM) * (1 - gone)
	camera.CameraType = Enum.CameraType.Scriptable
	-- la matriz estirada es experimental
	camera.CFrame = CFrame.lookAt(eye, focus) * CFrame.Angles(pitch, yaw, roll)
		* CFrame.new(0, 0, 0, sx, shear, 0, 0, sy, 0, 0, 0, 1)
	camera.FieldOfView = math.clamp((72 + tension * 5 - implode * 22 + impact * 32 + beat * 5) * narrow ^ 0.5, 20, 115)

	-- agujero y disco
	s.core.Size = cube(radius * 2 * pulse)
	s.core.CFrame = alive > 0 and CFrame.new(HOLE) or PARKED
	s.halo.Size = UDim2.fromScale(radius * 4 * pulse, radius * 4 * pulse)
	s.halo.StudsOffset = Vector3.new(0, 0, radius * 1.05)
	s.halo.Enabled = alive > 0.02
	for _, disk in ipairs(s.disks) do
		disk.part.CFrame = alive > 0.02 and TILT * CFrame.new(0, disk.height, 0) * CFrame.Angles(0, -t * disk.speed, 0) or PARKED
		disk.part.Size = Vector3.new(radius * 8, 0.05, radius * 8)
		for _, label in ipairs(disk.labels) do label.ImageTransparency = 1 - alive end
	end

	for i, ring in ipairs(s.rings) do
		local frame = TILT * ring.tilt * CFrame.Angles(0, -t * ring.speed, 0)
		local visible = alive * span(t, START[3] + i, START[3] + i + 3)
		ring.frame = frame
		for _, seg in ipairs(ring.parts) do
			seg.part.Transparency = 1 - visible * (0.5 + 0.4 * math.sin(seg.angle * 3 + t * 2))
			move(seg.part, visible > 0 and frame * CFrame.Angles(0, seg.angle, 0)
				* CFrame.new(ring.radius * grow, math.sin(seg.angle * 5 + t * 3) * 0.7, 0) or PARKED)
		end
	end

	for _, blast in ipairs(s.blasts) do
		local k = (boom - blast.delay) / 3.5
		local active = k > 0 and k < 1
		local size = R + easeOut(k) * 340
		local frame = TILT * blast.tilt
		local thick = 0.4 + 3.5 * (1 - clamp01(k))
		for _, seg in ipairs(blast.parts) do
			seg.part.Transparency = active and k or 1
			if active then
				seg.part.Size = Vector3.new(thick, thick, TAU * size / 90)
				local cf = frame * CFrame.Angles(0, seg.angle, 0) * CFrame.new(size, 0, 0)
				if not clearView(cf.Position, eye) then seg.part.Transparency = 1 end
				move(seg.part, cf)
			end
		end
	end

	for i, arm in ipairs(s.arms) do
		local angle = i / 6 * TAU + t * 0.5
		local outer = (TILT * CFrame.Angles(0, -angle, 0) * CFrame.new(R * 5.5, 0, 0)).Position
		local inner = (TILT * CFrame.Angles(0, -angle - 2, 0) * CFrame.new(R * 1.2, 0, 0)).Position
		arm.a0.WorldCFrame = CFrame.lookAt(outer, inner)
		arm.a1.WorldCFrame = CFrame.lookAt(inner, HOLE)
		arm.beam.CurveSize0 = 30
		arm.beam.CurveSize1 = -30
		arm.beam.Width0 = 9 * alive
		arm.beam.Width1 = 2 * alive
	end

	local jetPower = span(t, START[4], START[5]) * (1 - gone)
	for _, jet in ipairs(s.jets) do
		jet.beam.Width0 = jetPower * 5 * pulse
		jet.beam.Width1 = jetPower * 30
	end

	if real - (s.lastBolt or 0) > 0.09 and not (real >= BOOM and real < BOOM + HITSTOP) then
		s.lastBolt = real
		for _, bolt in ipairs(s.bolts) do
			local active = alive > 0.5 and rng:NextNumber() < 0.15 + tension * 0.6
			local angle = between(0, TAU)
			local last = (TILT * CFrame.new(math.cos(angle) * radius * 1.1, 0, math.sin(angle) * radius * 1.1)).Position
			local direction = (last - HOLE).Unit
			for _, part in ipairs(bolt) do
				local nextPoint = last + direction * 5 + rng:NextUnitVector() * 4
				part.Size = Vector3.new(0.25, 0.25, (nextPoint - last).Magnitude)
				part.Transparency = active and 0.1 or 1
				part.CFrame = CFrame.lookAt((last + nextPoint) / 2, nextPoint)
				last = nextPoint
			end
		end
	end

	-- miles de partículas, todas con cola
	for _, p in ipairs(s.particles) do
		local alpha = 1
		local point
		if t >= p.birth and restore < 1 then
			local entry = math.clamp(p.band * 1.5, R * 3, R * 4)
			if t < p.arrive then
				local k = smooth((t - p.birth) / (p.arrive - p.birth))
				local goal = (TILT * CFrame.new(math.cos(p.angle) * entry, p.lift * 8, math.sin(p.angle) * entry)).Position
				-- vienen de los lados y se curvan hasta entrar en órbita
				local tangent = TILT:VectorToWorldSpace(Vector3.new(-math.sin(p.angle), 0, math.cos(p.angle)))
				local bend = goal - tangent * 70
				point = p.from:Lerp(bend, k):Lerp(bend:Lerp(goal, k), k)
			else
				local age = t - p.arrive
				local k = smooth(age / 5)
				local rad = (entry + (p.band - entry) * k) * (1 - span(t, BOOM - 2, BOOM) * 0.6)
				local angle = p.angle + p.speed * age + span(t, START[5], BOOM) * p.speed * 5
				point = (TILT * CFrame.new(math.cos(angle) * rad, p.lift * (8 * (1 - k) + 0.6), math.sin(angle) * rad)).Position
			end
			if boom > 0 then
				point = point:Lerp(HOLE + p.out, easeOut(boom / 4))
			end
			if clearView(point, eye) then alpha = restore end
			streak(p, point, dt, p.size, (boom > 0 and 18) or (t < p.arrive and 13) or 7, move)
		end
		if alpha ~= p.alpha then
			p.alpha = alpha
			p.part.Transparency = alpha
		end
		if p.tail then tail(p.tail, point or PARKED.Position, point ~= nil and alpha < 0.9) end
	end

	-- cielo en movimiento
	local warp = span(t, 4, 10) * fade
	local speed = starSpeed(t)
	s.travel = (s.travel or 0) + speed * math.max(0, t - (s.lastT or t))
	s.lastT = t
	local stretch = math.floor(3 + speed * 0.045)
	local clear = math.floor((1 - warp * 0.85) * 20) / 20
	local resize, refade = stretch ~= s.stretch, clear ~= s.starAlpha
	s.stretch, s.starAlpha = stretch, clear
	for _, w in ipairs(s.warp) do
		if resize then w.part.Size = Vector3.new(stretch * w.speed, w.thick, w.thick) end
		if refade then w.part.Transparency = clear end
		local point = HOLE + Vector3.new((w.x - s.travel * w.speed) % 1100 - 550, w.y, w.z)
		move(w.part, CFrame.new(point))
		if w.tail then tail(w.tail, point, warp > 0.1) end
	end
	for _, m in ipairs(s.meteors) do
		local k = (t * m.rate + m.offset) % 1
		m.part.Transparency = 1 - math.sin(k * math.pi) * warp
		local point = HOLE + Vector3.new(500 - k * 1000, m.y - k * 160, m.z)
		move(m.part, CFrame.new(point) * CFrame.Angles(0, 0, math.rad(9)))
		tail(m.tail, point, warp > 0.1)
	end
	for _, star in ipairs(s.twinkle) do
		local k = math.max(0, math.sin(t * star.speed + star.phase))
		star.part.Size = cube(star.size * (0.4 + k * 1.2))
	end
	for i, a in ipairs(s.auroras) do
		a.beam.CurveSize0 = math.sin(t * 0.5 + i) * 140
		a.beam.CurveSize1 = math.cos(t * 0.4 + i * 2) * 140
		a.beam.Enabled = fade > 0.05
	end

	-- baseplate: se encoge, se une a los aros, explota y se reconstruye
	for _, tile in ipairs(s.tiles) do
		local k = smooth((t - tile.leave) / 6.5)
		local back = smooth((t - tile.ret) / 4.5)
		local crack = span(t, START[4] - 1, START[4] + 2) * (1 - back)
		tile.glow.Transparency = 1 - crack * 0.6 * (1 - span(t, START[4] + 2, START[4] + 8))
		local wave = Vector3.new(0, math.sin(tile.distance * 0.09 - t * 5) * (tension * 2.5 + impact * 7), 0)
		local flying = k > 0 and back < 1
		local cf = tile.home + wave
		local hidden = false
		local shrink = flying and k * (1 - back) or 0
		if flying then
			local ring = s.rings[tile.ring]
			local slot = ring.frame * CFrame.Angles(0, tile.angle, 0)
				* CFrame.new(ring.radius * grow + tile.offR, tile.offY, 0)
			local start = tile.home.Position
			local lift = start + Vector3.new(0, 30, 0)
			local point = start:Lerp(lift, k):Lerp(lift:Lerp(slot.Position, k), k) + wave * (1 - k)
			local rotation = tile.home.Rotation:Lerp(slot.Rotation, k)
			if boom > 0 then
				point = point:Lerp(HOLE + tile.out, easeOut(boom / 4))
				rotation = rotation * CFrame.fromAxisAngle(tile.spin, boom * 3 * math.exp(-boom * 0.12))
			end
			if back > 0 then
				local mid = point:Lerp(start, 0.5) + Vector3.new(0, 35, 0)
				point = point:Lerp(mid, back):Lerp(mid:Lerp(start, back), back)
				rotation = rotation:Lerp(tile.home.Rotation, back)
			end
			cf = CFrame.new(point) * rotation
			hidden = shrink > 0.3 and (point - s.eye).Magnitude < 24
		end
		if flying or tile.dirty then
			tile.dirty = flying
			local size = tile.size:Lerp(tile.small, shrink)
			if not flying or (size - tile.part.Size).Magnitude > 0.08 then tile.part.Size = size end
			tile.part.Color = tile.color:Lerp(BANDS[tile.ring + 1][2], shrink)
			tile.part.Material = shrink > 0.55 and Enum.Material.Neon or Enum.Material.Slate
			tile.part.Transparency = hidden and 1 or 0
		end
		if tile.tail then tail(tile.tail, cf.Position, flying and not hidden and k > 0.05) end
		move(tile.part, cf)
	end
	local pull = span(t, START[4], BOOM) * (1 - restore)
	for _, rock in ipairs(s.rocks) do
		local home = rock.home + Vector3.new(0, math.sin(t * 0.8 + rock.phase) * 5, 0)
		local swirl = CFrame.fromAxisAngle(Vector3.yAxis, pull * math.sin(rock.phase) * 1.2)
		local point = HOLE + swirl:VectorToWorldSpace(home) * (1 - pull * 0.55)
		move(rock.part, CFrame.new(point) * CFrame.fromAxisAngle(rock.spin, t * 0.5 + rock.phase))
		if rock.tail then tail(rock.tail, point, pull > 0.15) end
	end

	s.rim.Brightness = span(t, 3, 6) * fade * (1.2 + math.sin(t * 0.8) * 0.4)
	s.rim.Color = CYAN:Lerp(VIOLET, 0.5 + math.sin(t * 0.5) * 0.5)

	local shock = clamp01(boom / 4)
	s.shock.Size = cube(math.max(1, shock * 700))
	s.shock.Transparency = boom > 0 and shock or 1
	s.shock.CFrame = CFrame.new(HOLE)
	local wave = (t % 3) / 3
	s.wave.Size = cube(R * 2 + wave * R * 9)
	s.wave.Transparency = 1 - (1 - wave) * alive * 0.5
	s.wave.CFrame = CFrame.new(HOLE)

	local mist = 0.18 * span(t, 10, BOOM) + 0.55 * span(boom, 0, 2) * (1 - restore)
	for _, label in ipairs(s.nebulae) do label.ImageTransparency = 1 - mist * fade end

	-- luces de pantalla suaves
	for i, frame in ipairs(s.leaks) do
		frame.Position = UDim2.fromScale(1.3 - ((t * (0.07 + i * 0.025) + i * 0.33) % 1) * 1.6, 0.5)
		frame.BackgroundTransparency = 1 - (0.08 + tension * 0.05 + impact * 0.12) * warp
	end
	local screen, front = camera:WorldToViewportPoint(HOLE)
	s.flare.Visible = front and alive > 0.1
	s.flare.Position = UDim2.fromOffset(screen.X, screen.Y)
	s.flare.BackgroundTransparency = 0.82 - beat * 0.25 - tension * 0.1

	s.bloom.Intensity = 0.7 + alive * 0.35 + impact * 1.6
	s.color.Brightness = FLASHES and impact * 0.25 or 0
	s.color.Contrast = 0.12 + tension * 0.12
	s.color.Saturation = 0.15 + tension * 0.15 + impact * 0.3
	s.color.TintColor = WHITE:Lerp(Color3.fromRGB(215, 200, 255), tension)
	s.blur.Size = impact * 9 + beat * 3
	s.dof.FocusDistance = (eye - HOLE).Magnitude * 0.5

	updateFX(s, t, eye, move)
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

---------------------------------------------------------------- SISTEMA
local function createEffects(s)
	s.saved, s.moved = {}, {}
	s.bloom = make("BloomEffect", {Intensity = 0.4, Size = 40, Threshold = 0.9}, Lighting)
	s.color = make("ColorCorrectionEffect", {}, Lighting)
	s.dof = make("DepthOfFieldEffect", {FarIntensity = 0.1, NearIntensity = 0, InFocusRadius = 120, Enabled = false}, Lighting)
	s.blur = make("BlurEffect", {Size = 0}, Lighting)
	s.grade = make("ColorCorrectionEffect", {}, Lighting)
end

local function applyLighting(s)
	for _, key in ipairs({"Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "FogEnd", "FogStart",
		"EnvironmentDiffuseScale", "EnvironmentSpecularScale", "ExposureCompensation"}) do
		s.saved[key] = Lighting[key]
	end
	for _, child in ipairs(Lighting:GetChildren()) do
		local ours = child == s.bloom or child == s.color or child == s.dof or child == s.blur or child == s.grade
		if not ours and (child:IsA("Atmosphere") or child:IsA("PostEffect") or child:IsA("Sky")) then
			table.insert(s.moved, child)
			child.Parent = nil
		end
	end
	Lighting.Ambient = Color3.fromRGB(38, 30, 70)
	Lighting.OutdoorAmbient = Color3.fromRGB(30, 26, 60)
	Lighting.Brightness = 0.4
	Lighting.ClockTime = 0
	Lighting.FogStart, Lighting.FogEnd = 0, 100000
	Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = 0, 0.2
	Lighting.ExposureCompensation = 0
end

local function buildScreen(s)
	local function frame(props)
		props.BorderSizePixel = 0
		return make("Frame", props, s.gui)
	end
	local function gradient(target, rotation, a, b, c)
		make("UIGradient", {Rotation = rotation, Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, a), NumberSequenceKeypoint.new(0.5, b), NumberSequenceKeypoint.new(1, c)})}, target)
	end
	s.leaks = {}
	for _, color in ipairs({VIOLET, CYAN, BLUE}) do
		local leak = frame({Size = UDim2.fromScale(0.6, 1.4), AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = color, BackgroundTransparency = 1, Rotation = 14, ZIndex = 1})
		gradient(leak, 0, 1, 0, 1)
		table.insert(s.leaks, leak)
	end
	s.flare = frame({Size = UDim2.new(1.2, 0, 0, 3), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = CYAN, Visible = false, ZIndex = 2})
	gradient(s.flare, 0, 1, 0, 1)
	-- viñeta
	for _, v in ipairs({{0, 0, 0.3, 1, 0}, {0.7, 0, 0.3, 1, 180}, {0, 0, 1, 0.3, 90}, {0, 0.7, 1, 0.3, 270}}) do
		local edge = frame({Position = UDim2.fromScale(v[1], v[2]), Size = UDim2.fromScale(v[3], v[4]),
			BackgroundColor3 = BLACK, ZIndex = 3})
		gradient(edge, v[5], 0.35, 0.8, 1)
	end
	s.bars = {}
	for _, y in ipairs({0, 0.93}) do
		table.insert(s.bars, frame({Size = UDim2.fromScale(1, 0), AnchorPoint = Vector2.new(0, y > 0 and 1 or 0),
			Position = UDim2.fromScale(0, y > 0 and 1 or 0), BackgroundColor3 = BLACK, ZIndex = 5}))
	end
	s.fade = frame({Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 1, ZIndex = 4})
	s.title = make("TextLabel", {Size = UDim2.fromScale(1, 0.08), Position = UDim2.fromScale(0, 0.12),
		BackgroundTransparency = 1, TextColor3 = WHITE, Font = Enum.Font.Gotham, TextScaled = true,
		TextTransparency = 1, Text = "BLACK HOLE  ·  REALITY COLLAPSE", ZIndex = 6}, s.gui)
	return make("TextButton", {Size = UDim2.fromOffset(110, 34), Position = UDim2.new(1, -130, 0.93, -44),
		BackgroundTransparency = 0.5, BackgroundColor3 = BLACK, TextColor3 = WHITE,
		Font = Enum.Font.Gotham, TextSize = 14, Text = "Omitir (X)", ZIndex = 6}, s.gui)
end

---------------------------------------------------------------- SHADER
local function lensShader(seed)
	return function(r, a)
		local up, left = -math.sin(a), -math.cos(a)
		local turb = math.noise(math.cos(a) * 5 + seed, math.sin(a) * 5, r * 26)
		local photon = math.exp(-((r - 0.236) / 0.006) ^ 2)
		-- la luz del disco doblada por la gravedad: gruesa arriba, fina abajo
		local width = 0.028 + 0.08 * math.max(0, up) ^ 1.5 + 0.022 * math.max(0, -up) ^ 2
		local arc = math.exp(-((r - 0.258 - width * 0.8) / width) ^ 2) * (0.3 + 0.7 * math.abs(up))
			* (0.72 + 0.28 * math.sin(r * 230 + turb * 8)) * math.max(0, 1 + turb * 1.4)
		local glow = math.exp(-((r - 0.3) / 0.22) ^ 2) * 0.2
		local heat = clamp01((r - 0.236) / 0.22)
		local color = heat < 0.35 and WHITE:Lerp(GOLD, heat / 0.35)
			or heat < 0.7 and GOLD:Lerp(ORANGE, (heat - 0.35) / 0.35)
			or ORANGE:Lerp(VIOLET, (heat - 0.7) / 0.3)
		color = color:Lerp(WHITE, math.max(0, left) * 0.35) -- el lado que se acerca brilla más
		local alpha = (photon + arc * (1 + left * 0.45) + glow) * clamp01((1 - r) * 3) * clamp01((r - 0.224) * 110)
		return color, alpha
	end
end

local function buildShader(s, profile)
	if not SHADER then return end
	local function ui(parent, props)
		props.BorderSizePixel = 0
		props.AnchorPoint = Vector2.new(0.5, 0.5)
		return make("Frame", props, parent)
	end
	local function round(frame) make("UICorner", {CornerRadius = UDim.new(1, 0)}, frame) end
	local function fadeEnds(frame, rotation)
		make("UIGradient", {Rotation = rotation, Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1)})}, frame)
	end

	-- lente gravitacional
	s.lens = make("BillboardGui", {Adornee = s.core, LightInfluence = 0, Brightness = 4, Size = UDim2.new(), Enabled = false}, s.core)
	s.lensLayers = {}
	for i = 1, 2 do
		local image = paint(profile.tex, lensShader(i * 7.3))
		if image then
			local label = imageLabel(image, s.lens)
			label.Rotation = -16
			table.insert(s.lensLayers, label)
		end
	end
	if #s.lensLayers == 0 then -- sin EditableImage: anillos hechos con interfaz
		for _, info in ipairs({{0.236, 3, WHITE}, {0.275, 7, GOLD}, {0.32, 4, ORANGE}}) do
			local ring = ui(s.lens, {Size = UDim2.fromScale(info[1], info[1]), Position = UDim2.fromScale(0.5, 0.5),
				BackgroundTransparency = 1})
			round(ring)
			make("UIStroke", {Thickness = info[2], Color = info[3], Transparency = 0.15}, ring)
		end
	end

	-- reflejos de lente, como en una cámara real
	s.ghosts = {}
	for _, info in ipairs({{0.45, 0.05, CYAN}, {0.8, 0.018, WHITE}, {1.25, 0.11, VIOLET}, {1.55, 0.035, GOLD}, {1.9, 0.18, BLUE}}) do
		local ghost = ui(s.gui, {BackgroundColor3 = info[3], BackgroundTransparency = 1, ZIndex = 2})
		round(ghost)
		local stroke = make("UIStroke", {Thickness = 1.5, Color = info[3], Transparency = 1}, ghost)
		table.insert(s.ghosts, {frame = ghost, stroke = stroke, along = info[1], size = info[2]})
	end
	s.streaks = {}
	for _, info in ipairs({{-0.035, 0.7, BLUE}, {0, 1.5, CYAN}, {0.045, 0.5, VIOLET}}) do
		local bar = ui(s.gui, {BackgroundColor3 = info[3], BackgroundTransparency = 1, ZIndex = 2})
		fadeEnds(bar, 0)
		table.insert(s.streaks, {frame = bar, offset = info[1], width = info[2]})
	end

	-- aberración de color en los bordes
	s.fringes = {}
	for i, color in ipairs({Color3.fromRGB(255, 40, 90), Color3.fromRGB(0, 210, 255)}) do
		local edge = ui(s.gui, {Size = UDim2.fromScale(0.16, 1), Position = UDim2.fromScale(i == 1 and 0.08 or 0.92, 0.5),
			BackgroundColor3 = color, BackgroundTransparency = 1, ZIndex = 3})
		make("UIGradient", {Rotation = i == 1 and 0 or 180, Transparency = NumberSequence.new(0, 1)}, edge)
		table.insert(s.fringes, edge)
	end

	-- grano de película
	local grain = paint(256, function()
		return rng:NextNumber() < 0.5 and BLACK or WHITE, rng:NextNumber() * 0.5
	end)
	if grain then
		s.grain = imageLabel(grain, s.gui)
		s.grain.Size = UDim2.fromScale(1.2, 1.2)
		s.grain.ImageTransparency = 1
		s.grain.ZIndex = 3
	end

	-- luz cálida del disco sobre el personaje
	local anchor = neon(s.folder, Vector3.one, WHITE, 1)
	anchor.CFrame = CFrame.new(CHAR_POS + Vector3.new(2, 2, -7))
	s.diskLight = make("PointLight", {Color = ORANGE, Range = 20, Brightness = 0, Shadows = true}, anchor)
end

-- color según el momento: {tiempo, tinte, contraste, saturación}
local GRADE = {
	{0, Color3.fromRGB(205, 225, 255), 0.04, -0.08},
	{21, Color3.fromRGB(255, 236, 218), 0.1, 0.08},
	{42, Color3.fromRGB(232, 214, 255), 0.18, 0.18},
	{55, Color3.fromRGB(255, 232, 210), 0.2, 0.22},
	{64, Color3.fromRGB(212, 244, 255), 0.07, 0.05},
	{75, Color3.fromRGB(255, 255, 255), 0, 0},
}

local function updateShader(s, t)
	if not SHADER then return end
	for i = 1, #GRADE - 1 do
		local a, b = GRADE[i], GRADE[i + 1]
		if t >= a[1] and t <= b[1] then
			local k = span(t, a[1], b[1])
			s.grade.TintColor = a[2]:Lerp(b[2], k)
			s.grade.Contrast = a[3] + (b[3] - a[3]) * k
			s.grade.Saturation = a[4] + (b[4] - a[4]) * k
		end
	end
	s.bloom.Size = 56
	s.bloom.Threshold = 0.85

	local camera = workspace.CurrentCamera
	local boom = t - BOOM
	local alive = span(t, START[3], START[3] + 6) * (1 - span(boom, 0, 0.7))
	local impact = boom > 0 and math.exp(-boom * 0.8) or 0

	local radius = s.core.Size.X / 2
	local distance = math.max((camera.CFrame.Position - HOLE).Magnitude, radius * 2)
	local offset = radius * 1.12
	local width = radius * 9 * (distance - offset) / math.sqrt(distance * distance - radius * radius)
	s.lens.Enabled = alive > 0.02
	s.lens.Size = UDim2.fromScale(width, width)
	s.lens.StudsOffset = Vector3.new(0, 0, offset)
	local mix = 0.5 + 0.5 * math.sin(s.real * 2.2)
	for i, label in ipairs(s.lensLayers) do
		local amount = i == 1 and 1 - mix * 0.6 or 0.25 + mix * 0.6
		label.ImageTransparency = 1 - alive * amount
	end

	local view = camera.ViewportSize
	local screen, front = camera:WorldToViewportPoint(HOLE)
	local light = front and math.max(alive * 0.7, impact) or 0
	local center = view / 2
	local hole = Vector2.new(screen.X, screen.Y)
	for _, g in ipairs(s.ghosts) do
		local point = hole:Lerp(center, g.along)
		local size = view.Y * g.size
		g.frame.Position = UDim2.fromOffset(point.X, point.Y)
		g.frame.Size = UDim2.fromOffset(size, size)
		g.frame.BackgroundTransparency = 1 - light * 0.07
		g.stroke.Transparency = 1 - light * 0.16
	end
	for i, bar in ipairs(s.streaks) do
		local flicker = 0.85 + math.noise(s.real * 6, i) * 0.3
		bar.frame.Position = UDim2.fromOffset(hole.X, hole.Y + view.Y * bar.offset)
		bar.frame.Size = UDim2.fromOffset(view.X * bar.width * (1 + impact), i == 2 and 3 or 1.5)
		bar.frame.BackgroundTransparency = 1 - clamp01(light * flicker * 0.5)
	end
	local tension = span(t, START[4], BOOM - 1) * (1 - span(t, BOOM, BOOM + 1))
	local fringe = tension * 0.12 + impact * 0.3
	for _, edge in ipairs(s.fringes) do edge.BackgroundTransparency = 1 - fringe end

	if s.grain then
		if s.real - (s.lastGrain or 0) > 0.05 then
			s.lastGrain = s.real
			s.grain.Position = UDim2.fromScale(-between(0, 0.2), -between(0, 0.2))
		end
		s.grain.ImageTransparency = 0.82
	end
	s.diskLight.Brightness = alive * (1.3 + math.noise(s.real * 5, 2) * 0.6) + impact * 4
end

---------------------------------------------------------------- TRANSICIÓN
local function buildIntro(s)
	local fx = make("Folder", {Name = "Intro"}, s.actor)
	local intro = {folder = fx, swirl = {}, rings = {}}
	for _ = 1, 60 do
		table.insert(intro.swirl, {part = neon(fx, cube(0.12), pick({CYAN, VIOLET, WHITE}), 1), length = 0.12,
			angle = between(0, TAU), phase = rng:NextNumber(), k = 0, radius = between(2.5, 5.5), speed = between(0.35, 0.8)})
	end
	for _, color in ipairs({WHITE, CYAN, VIOLET}) do
		local ring = {}
		for k = 1, 40 do
			table.insert(ring, {part = neon(fx, Vector3.new(0.15, 0.15, 1), color, 1), angle = k / 40 * TAU})
		end
		table.insert(intro.rings, ring)
	end
	intro.column = neon(fx, Vector3.one, VIOLET, 1, Enum.PartType.Cylinder)
	s.intro = intro
end

-- el viaje: aquí se cambia a la escena espacial, tapado por el destello
local function arrive(s)
	s.arrived = true
	applyLighting(s)
	s.folder.Parent = workspace
	s.dof.Enabled = true
	s.intro.column:Destroy()
	for _, o in ipairs(s.intro.swirl) do o.part:Destroy() end
	if s.wind then s.wind:Destroy() end
	sound(s, SFX.splash, 2.5, 0.25, HUGE)
	sound(s, SFX.ping, 0.8, 0.5, ECHO)
end

local function updateIntro(s, now)
	local camera = workspace.CurrentCamera
	local parts, frames = {}, {}
	local function move(part, cf)
		table.insert(parts, part)
		table.insert(frames, cf)
	end
	camera.CameraType = Enum.CameraType.Scriptable
	local base = s.base
	local floorY = base.Position.Y - s.rootHeight
	local ringCenter = Vector3.new(base.Position.X, floorY + 0.15, base.Position.Z)

	if not s.wind then
		s.wind = sound(s, SFX.fall, 0, 0.4, SWIRL, true)
		sound(s, SFX.ping, 1, 0.25, ECHO)
	end
	for i, time in ipairs({1, 1.9, 2.7, 3.3}) do
		if now >= time and (s.introStep or 0) < i then
			s.introStep = i
			sound(s, SFX.jump, 1, 0.25 + i * 0.12, ECHO)
			fx(s, "whoosh", 1 + i * 0.3, 0.6 + i * 0.2)
			if i == 4 then fx(s, "suck", 2, 1.5) end
		end
	end

	local warp = span(now, 3.1, SWITCH)
	if now < SWITCH then
		local float = span(now, 0.8, SWITCH)
		local position = base.Position + Vector3.new(0, float * float * 7 + float, 0)
		s.double:PivotTo(base.Rotation + position)
		pose(s, float, now)

		local orbit = CFrame.Angles(0, 0.3 + span(now, 0, SWITCH) * 1.5, 0)
		local offset = orbit:VectorToWorldSpace(Vector3.new(0, 2.5 - float, 13 - warp * 5))
		local shake = Vector3.new(math.noise(now * 12, 1), math.noise(now * 12, 2), 0) * warp * 0.6
		local goal = CFrame.lookAt(base.Position + base:VectorToWorldSpace(offset) + shake, position + Vector3.new(0, 0.5, 0))
		camera.CFrame = s.startCF:Lerp(goal, span(now, 0, 1.6))
		camera.FieldOfView = s.fov + (62 - s.fov) * span(now, 0, 3) + warp * 48

		local power = span(now, 0.2, 1.5)
		for _, o in ipairs(s.intro.swirl) do
			o.phase += s.dt * o.speed * (1 + warp * 3)
			local k = o.phase % 1
			if k < o.k then o.last = nil end
			o.k = k
			local angle = o.angle + o.phase * 5
			local radius = o.radius * (1 - k * 0.6)
			o.part.Transparency = 1 - power * math.sin(k * math.pi)
			streak(o, ringCenter + Vector3.new(math.cos(angle) * radius, k * 12, math.sin(angle) * radius), s.dt, 0.12, 2.5, move)
		end
		for r, ring in ipairs(s.intro.rings) do
			local q = (now * 0.7 + r / 3) % 1
			local radius = 1.5 + q * 9
			for _, seg in ipairs(ring) do
				seg.part.Size = Vector3.new(0.15, 0.15, TAU * radius / 48)
				seg.part.Transparency = 1 - power * (1 - q)
				move(seg.part, CFrame.new(ringCenter) * CFrame.Angles(0, seg.angle + now, 0) * CFrame.new(radius, 0, 0))
			end
		end
		local width = 0.2 + span(now, 1.5, SWITCH) * 6.5
		s.intro.column.Size = Vector3.new(80, width, width)
		s.intro.column.Transparency = 1 - 0.15 * power - 0.25 * warp
		move(s.intro.column, CFrame.new(ringCenter + Vector3.new(0, 40, 0)) * CFrame.Angles(0, 0, math.pi / 2))

		if s.wind then
			s.wind.Volume = 1.5 * power * VOLUME
			s.wind.PlaybackSpeed = 0.4 + span(now, 0, SWITCH) ^ 2 * 1.8
		end
		s.bloom.Intensity = 0.4 + warp * 1.6
		s.color.Saturation = 0.3 * span(now, 0, 2)
		s.color.Contrast = 0.15 * span(now, 0, 2)
		s.color.TintColor = WHITE:Lerp(Color3.fromRGB(205, 185, 255), span(now, 0.8, SWITCH))
		s.blur.Size = warp * 14
	else
		if not s.arrived then arrive(s) end
		local position = CHAR_POS + Vector3.new(0, 22 * (1 - easeOut((now - SWITCH) / (LAND - SWITCH))), 0)
		s.double:PivotTo(CFrame.lookAt(position, Vector3.new(HOLE.X, position.Y, HOLE.Z)))
		pose(s, 1 - span(now, LAND - 0.7, LAND), now)

		local aspect = camera.ViewportSize.X / math.max(1, camera.ViewportSize.Y)
		local narrow = math.clamp(1.4 / aspect, 1, 1.6)
		local from = CHAR_POS + Vector3.new(-12, 24, 32)
		local to = CHAR_POS + Vector3.new(9.5, 4.4, 9 * narrow + 7)
		local thud = now > LAND and math.exp(-(now - LAND) * 6) or 0
		local shake = Vector3.new(math.noise(now * 20, 3), math.noise(now * 20, 4), 0) * thud * 1.6
		local focus = position:Lerp(CHAR_POS:Lerp(HOLE, 0.85), span(now, LAND - 0.2, INTRO))
		camera.CFrame = CFrame.lookAt(from:Lerp(to, span(now, SWITCH, INTRO)) + shake, focus + shake)
		local target = math.min(115, 72 * narrow ^ 0.5)
		camera.FieldOfView = 110 + (target - 110) * span(now, SWITCH, SWITCH + 1.6)

		if now >= LAND and not s.landed then
			s.landed = true
			bigBoom(s, 0.35)
		end
		local ground = Vector3.new(CHAR_POS.X, ORIGIN.Y - 0.3, CHAR_POS.Z)
		for r, ring in ipairs(s.intro.rings) do
			local q = (now - LAND - (r - 1) * 0.1) / 0.9
			local active = q > 0 and q < 1
			local radius = 2 + easeOut(q) * 22
			for _, seg in ipairs(ring) do
				seg.part.Transparency = active and q or 1
				if active then
					seg.part.Size = Vector3.new(0.3, 0.3, TAU * radius / 48)
					move(seg.part, CFrame.new(ground) * CFrame.Angles(0, seg.angle, 0) * CFrame.new(radius, 0, 0))
				end
			end
		end
		local settle = span(now, SWITCH, INTRO)
		s.bloom.Intensity = 2 - settle * 1.3
		s.color.Saturation = 0.3 - settle * 0.15
		s.color.Contrast = 0.15 - settle * 0.03
		s.color.TintColor = Color3.fromRGB(205, 185, 255):Lerp(WHITE, settle)
		s.blur.Size = 14 * (1 - span(now, SWITCH, SWITCH + 1))
	end
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)

	local height = 0.07 * span(now, 0, 1.2)
	for _, bar in ipairs(s.bars) do bar.Size = UDim2.fromScale(1, height) end
	local cover = now < SWITCH and span(now, 3.4, SWITCH) or 1 - span(now, SWITCH, SWITCH + 1.2)
	s.flash.BackgroundColor3 = FLASHES and Color3.fromRGB(215, 200, 255) or Color3.fromRGB(20, 8, 40)
	s.flash.BackgroundTransparency = 1 - cover
	local power = now < SWITCH and span(now, 2.3, SWITCH) * 0.8 or math.max(0, 1 - (now - SWITCH) / 1.2) * 0.7
	drawLines(s, camera.ViewportSize / 2, power, now)
end

local function showError(message)
	local gui = make("ScreenGui", {Name = "BlackHoleError", ResetOnSpawn = false, DisplayOrder = 100}, playerGui)
	make("TextLabel", {Size = UDim2.fromScale(0.9, 0.3), Position = UDim2.fromScale(0.05, 0.3),
		BackgroundColor3 = Color3.fromRGB(120, 0, 0), TextColor3 = WHITE, TextWrapped = true,
		TextSize = 16, Font = Enum.Font.Code, Text = tostring(message)}, gui)
end

local play

local function finish()
	local s = state
	if not s then return end
	state = nil
	RunService:UnbindFromRenderStep("BlackHoleCinematic")
	for _, connection in ipairs(s.connections) do connection:Disconnect() end
	s.folder:Destroy()
	s.actor:Destroy()
	for _, item in ipairs(s.hidden) do
		pcall(function() item.LocalTransparencyModifier = 0 end)
	end
	if s.humanoid.Parent then s.humanoid.DisplayDistanceType = s.displayType end
	if s.arrived then -- salida suave de vuelta a tu mapa
		local cover = make("ScreenGui", {Name = "BlackHoleOutro", IgnoreGuiInset = true, DisplayOrder = 60,
			ResetOnSpawn = false}, playerGui)
		local black = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BorderSizePixel = 0}, cover)
		local tween = TweenService:Create(black, TweenInfo.new(1.4), {BackgroundTransparency = 1})
		tween.Completed:Connect(function() cover:Destroy() end)
		tween:Play()
	end
	s.sounds:Destroy()
	s.gui:Destroy()
	for _, effect in ipairs({s.bloom, s.color, s.dof, s.blur, s.grade}) do effect:Destroy() end
	for key, value in pairs(s.saved) do Lighting[key] = value end
	for _, child in ipairs(s.moved) do child.Parent = Lighting end
	if s.root.Parent then s.root.Anchored = s.wasAnchored end
	local camera = workspace.CurrentCamera
	camera.CameraType = s.cameraType
	camera.FieldOfView = s.fov
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then camera.CameraSubject = humanoid end
	running = false

	local old = playerGui:FindFirstChild("BlackHoleReplay")
	if old then old:Destroy() end
	local gui = make("ScreenGui", {Name = "BlackHoleReplay", ResetOnSpawn = false}, playerGui)
	local button = make("TextButton", {Size = UDim2.fromOffset(150, 40), Position = UDim2.new(1, -170, 1, -70),
		BackgroundColor3 = Color3.fromRGB(25, 15, 50), TextColor3 = WHITE, Font = Enum.Font.Gotham,
		TextSize = 16, Text = "Repetir (B)"}, gui)
	button.Activated:Connect(function() play() end)
end

function play()
	if running then return end
	running = true
	local old = playerGui:FindFirstChild("BlackHoleReplay")
	if old then old:Destroy() end
	local character = player.Character or player.CharacterAdded:Wait()
	local root = character:WaitForChild("HumanoidRootPart")
	local humanoid = character:WaitForChild("Humanoid")
	if not player:HasAppearanceLoaded() then player.CharacterAppearanceLoaded:Wait() end

	local camera = workspace.CurrentCamera
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	local s = {root = root, wasAnchored = root.Anchored, cameraType = camera.CameraType,
		fov = camera.FieldOfView, startCF = camera.CFrame, connections = {}, hidden = {}, real = 0, now = 0, dt = 1 / 60,
		humanoid = humanoid, displayType = humanoid.DisplayDistanceType,
		base = CFrame.lookAt(root.Position, root.Position + (look.Magnitude > 0.01 and look or -Vector3.zAxis)),
		rootHeight = humanoid.RigType == Enum.HumanoidRigType.R15 and humanoid.HipHeight + root.Size.Y / 2 or 3}
	CHAR_POS = ORIGIN + Vector3.new(0, -0.5 + s.rootHeight, 60)
	s.folder = make("Folder", {Name = "BlackHoleLocal"}) -- se muestra al llegar
	s.actor = make("Folder", {Name = "BlackHoleActor"}, workspace)
	s.sounds = make("Folder", {Name = "BlackHoleSounds"}, SoundService)
	s.gui = make("ScreenGui", {Name = "BlackHoleUI", ResetOnSpawn = false, IgnoreGuiInset = true,
		DisplayOrder = 50, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, playerGui)
	state = s
	createEffects(s)
	root.Anchored = true

	local ok, problem = pcall(function()
		local skip = buildScreen(s)
		table.insert(s.connections, skip.Activated:Connect(finish))
		local profile = PROFILES[QUALITY]
		buildScene(s, profile)
		buildDouble(s, character)
		buildFX(s, profile)
		buildShader(s, profile)
		buildThrow(s)
		buildAudio(s)
		buildIntro(s)
		for _, item in ipairs(character:GetDescendants()) do
			if item:IsA("BasePart") or item:IsA("Decal") then table.insert(s.hidden, item) end
		end
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end)
	if not ok then
		finish()
		showError(problem)
		return
	end

	table.insert(s.connections, humanoid.Died:Connect(finish))
	table.insert(s.connections, player.CharacterRemoving:Connect(finish))

	s.startCF = camera.CFrame
	local began = os.clock()

	RunService:BindToRenderStep("BlackHoleCinematic", Enum.RenderPriority.Camera.Value + 1, function()
		local now = os.clock() - began
		s.dt = math.clamp(now - s.now, 1 / 240, 0.1)
		s.now = now
		if now < INTRO then
			for _, item in ipairs(s.hidden) do
				pcall(function() item.LocalTransparencyModifier = 1 end)
			end
			local fine, problem = pcall(updateIntro, s, now)
			if not fine then
				finish()
				showError(problem)
			end
			return
		end
		if not s.main then
			s.main = true
			if not s.arrived then arrive(s) end
			s.intro.folder:Destroy()
			s.lastLines = nil
			s.flash.BackgroundColor3 = WHITE
			for _, bar in ipairs(s.bars) do bar.Size = UDim2.fromScale(1, 0.07) end
		end
		local real = now - INTRO
		s.real = real
		-- hit-stop: el tiempo se congela un instante antes de la explosión
		local t = real
		if real >= BOOM then t = math.max(BOOM + 0.001, real - HITSTOP) end
		if t >= TOTAL then
			finish()
			return
		end
		s.fade.BackgroundTransparency = 1 - span(t, TOTAL - 1.5, TOTAL)
		s.title.TextTransparency = 1 - span(t, 2, 4) * (1 - span(t, 7, 9))
		local good, message = pcall(function()
			updateAudio(s, real, t)
			updateScene(s, t)
			updateShader(s, t)
		end)
		if not good then
			finish()
			showError(message)
		end
	end)
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.X then finish() end
	if input.KeyCode == Enum.KeyCode.B then play() end
end)

task.wait(1)
checkSounds()
synthSounds()
play()
