-- UNICRASE PING OPTIMIZER — network-only edition based on v2.2.1 Mobile Audited
-- Сетевые метрики, настройки задержки и поиск сервера с минимальным доступным ping; без FPS unlock и графических изменений.
-- Запуск: loadstring(game:HttpGet("..."))()

if not game:IsLoaded() then
	pcall(function() game.Loaded:Wait() end)
end

do
	local okG, genv = pcall(function() return type(getgenv) == "function" and getgenv() or nil end)
	local stopFn = (okG and type(genv) == "table" and type(genv.UnicraseFPS_Stop) == "function" and genv.UnicraseFPS_Stop)
		or (type(_G.UnicraseFPS_Stop) == "function" and _G.UnicraseFPS_Stop)
		or nil
	-- Ensure previous FPS/graphics settings are restored before starting the ping-only utility.
	if stopFn then pcall(stopFn, true) end
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")

local okCoreSvc, CoreGui = pcall(function() return game:GetService("CoreGui") end)
if not okCoreSvc then CoreGui = nil end

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	LocalPlayer = Players.LocalPlayer
end

-- ============================================================================
-- Определение реальных возможностей окружения (без фиктивных API)
-- ============================================================================
local Env = {}
do
	local okGenv, genv = pcall(function()
		return type(getgenv) == "function" and getgenv() or nil
	end)
	local g = (okGenv and type(genv) == "table") and genv or _G

	local function pickFn(...)
		local names = {...}
		for i = 1, #names do
			local n = names[i]
			local fn = g[n]
			if type(fn) ~= "function" then fn = rawget(_G, n) end
			if type(fn) ~= "function" then
				local ok, v = pcall(function()
					if n == "setfpscap" then return setfpscap
					elseif n == "set_fps_cap" then return set_fps_cap
					elseif n == "SetFPSCap" then return SetFPSCap
					elseif n == "getfpscap" then return getfpscap
					elseif n == "get_fps_cap" then return get_fps_cap
					elseif n == "GetFPSCap" then return GetFPSCap
					elseif n == "setfflag" then return setfflag
					elseif n == "set_fflag" then return set_fflag
					elseif n == "getfflag" then return getfflag
					elseif n == "get_fflag" then return get_fflag
					elseif n == "sethiddenproperty" then return sethiddenproperty
					elseif n == "set_hidden_property" then return set_hidden_property
					elseif n == "gethiddenproperty" then return gethiddenproperty
					elseif n == "get_hidden_property" then return get_hidden_property
					elseif n == "gethui" then return gethui
					elseif n == "get_hidden_ui" then return get_hidden_ui
					elseif n == "writefile" then return writefile
					elseif n == "readfile" then return readfile
					elseif n == "isfile" then return isfile
					elseif n == "delfile" then return delfile
					elseif n == "request" then return request
					elseif n == "http_request" then return http_request
					elseif n == "queue_on_teleport" then return queue_on_teleport
					elseif n == "queueonteleport" then return queueonteleport
					end
					return nil
				end)
				if ok and type(v) == "function" then fn = v end
			end
			if type(fn) == "function" then return fn end
		end
		return nil
	end

	Env.setfpscap = pickFn("setfpscap", "set_fps_cap", "SetFPSCap")
	Env.getfpscap = pickFn("getfpscap", "get_fps_cap", "GetFPSCap")
	Env.setfflag = pickFn("setfflag", "set_fflag")
	Env.getfflag = pickFn("getfflag", "get_fflag")
	Env.sethiddenproperty = pickFn("sethiddenproperty", "set_hidden_property")
	Env.gethiddenproperty = pickFn("gethiddenproperty", "get_hidden_property")
	Env.gethui = pickFn("gethui", "get_hidden_ui")
	Env.writefile = pickFn("writefile")
	Env.readfile = pickFn("readfile")
	Env.isfile = pickFn("isfile")
	Env.delfile = pickFn("delfile")
	Env.protectGui = (type(syn) == "table" and type(syn.protect_gui) == "function") and syn.protect_gui or nil
	Env.canFile = Env.writefile ~= nil and Env.readfile ~= nil and Env.isfile ~= nil
	Env.memRoot = g

	Env.queueOnTeleport = pickFn("queue_on_teleport", "queueonteleport")
		or (type(syn) == "table" and type(syn.queue_on_teleport) == "function" and syn.queue_on_teleport)
		or (type(fluxus) == "table" and type(fluxus.queue_on_teleport) == "function" and fluxus.queue_on_teleport)
		or nil

	Env.httpRequest = pickFn("request", "http_request")
		or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
		or (type(http) == "table" and type(http.request) == "function" and http.request)
		or (type(fluxus) == "table" and type(fluxus.request) == "function" and fluxus.request)
		or nil

	local okRend, rend = pcall(function() return settings().Rendering end)
	Env.rendering = okRend and rend or nil

	local okNet, netS = pcall(function() return settings().Network end)
	Env.networkSettings = okNet and netS or nil

	local okHb, hbVal = pcall(function() return Stats.HeartbeatTimeMs end)
	Env.hasHbTime = okHb and type(hbVal) == "number"

	local okPingItem, pingItem = pcall(function()
		return Stats.Network.ServerStatsItem["Data Ping"]
	end)
	Env.dataPingItem = (okPingItem and pingItem) or nil

	Env.isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

-- ============================================================================
-- Локализация (RU / EN)
-- ============================================================================
local L = {
	ru = {
		title = "ОПТИМИЗАЦИЯ ПИНГА",
		subtitle = "Сеть · Пинг · Подбор сервера",
		tabFps = "FPS",
		tabNet = "Сеть",
		tabBoost = "Графика",
		tabHud = "HUD",

		masterUnlock = "Разблокировка FPS",
		masterUnlockDesc = "Снимает лимит 60 FPS через setfpscap и FFlags",
		turboBtn = "Режим 120 FPS + Мин. задержка (1 тап)",
		turboActive = "Применено: 120 FPS + оптимизация задержки",
		targetTitle = "ЦЕЛЕВОЙ ЛИМИТ FPS (120 ГЦ РЕКОМЕНДОВАНО)",
		maxLabel = "MAX",
		statCurFps = "ТЕК. FPS",
		statAvgFps = "СР. FPS",
		statLow = "1% LOW",
		statMs = "КАДР мс",
		statJitterFt = "±МС / ЛАГ",
		statInput = "ВВОД→КАДР",
		statHb = "HB мс",
		statRam = "ОЗУ МБ",
		graphTitle = "ГРАФИК FPS (РЕАЛЬНОЕ ВРЕМЯ)",
		autoReapply = "Авто-удержание лимита",
		autoReapplyDesc = "Возвращает лимит после сворачивания и сбросов",
		vsyncHeadroom = "Буфер под VSync (+6 FPS, опц.)",
		vsyncHeadroomDesc = "Опциональный запас +6 (120→126) для теста VSync; выключено по умолчанию",
		smoothPacing = "Анти-фриз стабилизатор кадров",
		smoothPacingDesc = "Опционально снижает лимит при >15 с сильных просадок (пол 60 FPS для 120 Гц)",
		adaptiveBoost = "Адаптивный авто-буст",
		adaptiveBoostDesc = "Усиливает оптимизацию при длительных просадках",
		afkMode = "AFK режим (выкл. 3D рендер)",
		afkModeDesc = "Снижает нагрев и расход батареи почти до 0",
		afkWakeTitle = "3D РЕНДЕР ОТКЛЮЧЁН",
		afkWakeSub = "Охлаждение активно · Коснись экрана чтобы вернуться",
		afkWakeBtn = "Вернуть 3D рендер",

		benchTitle = "A/B БЕНЧМАРК (10 СЕК · ЧЕСТНЫЕ ЗАМЕРЫ)",
		benchBtnA = "Замер A (До)",
		benchBtnB = "Замер B (После)",
		benchRunning = "Идёт замер: %d с...",
		benchIdle = "Сделай замер A до настроек и B после в одной сцене",

		netMaster = "Клиентская оптимизация задержки",
		netMasterDesc = "Уменьшает локальную очередь пакетов и фоновый трафик",
		netStatPing = "ПИНГ мс",
		netStatJitter = "ДЖИТТЕР",
		netStatSpikes = "СКАЧКИ",
		netStatIn = "ВХОД КБ/с",
		netStatOut = "ИСХ КБ/с",
		netGraphTitle = "ГРАФИК ПИНГА (ОТДЕЛЬНО ОТ FPS)",
		netNote = "Важно: скрипт не меняет маршрут до сервера. В списке ниже показан средний пинг игроков сервера из публичного API Roblox (НЕ твой личный пинг) — твой реальный пинг измеряется в поле ПИНГ мс после входа.",
		netPacketDrain = "Пакетный буфер (эксперим. FFlag)",
		netPacketDrainDesc = "Опционально, выкл. по умолч.: меняет лимиты пакетов (эффект не доказан, риск нагрузки CPU)",
		netAntiTelem = "Отключить фоновую телеметрию Roblox",
		netAntiTelemDesc = "Убирает фоновые HTTP-запросы телеметрии (FFlag)",
		netZeroLag = "Нулевая искусственная задержка",
		netZeroLagDesc = "Удерживает settings().Network.IncomingReplicationLag = 0",
		serverFinderTitle = "ПОИСК СЕРВЕРА (API СР. ПИНГ + FPS)",
		serverMinLbl = "Мин. игроков:",
		serverAny = "Любой",
		scanServersBtn = "Найти лучший сервер",
		hopBestBtn = "Прыгнуть в лучший",
		rejoinBtn = "Перезайти",
		serverIdle = "Запрос идёт только по кнопке (без фонового спама)",
		serverScanning = "Запрос списка серверов...",
		serverCooldown = "Подожди %d с перед новым сканированием",
		serverNone = "Подходящих открытых серверов не найдено",
		serverNoneMin = "Нет открытых серверов с %d+ игроками",
		serverErr = "Список серверов недоступен (лимит запросов Roblox)",
		serverFound = "Найдено: %d · API ср.: ~%d мс · %d/%d игр.",
		serverFoundMin = "Найдено (%d+): %d · API ср.: ~%d мс · %d/%d",
		serverJoin = "Войти",
		serverJoining = "Переход: API ~%d мс · %d/%d игроков...",
		netBannerOk = "Клиент оптимизирован · %d FFlags активно",
		netBannerNoFlag = "Только IncomingReplicationLag (нет setfflag)",
		netBannerOff = "Клиентская сетевая оптимизация выключена",

		presetsTitle = "ПРЕСЕТЫ ОПТИМИЗАЦИИ ГРАФИКИ",
		pOff = "Выкл",
		pBalanced = "Баланс",
		pUltra = "Ультра",
		pPotato = "Макс FPS",
		frmTitle = "ДАЛЬНОСТЬ И КАЧЕСТВО РЕНДЕРА (FRM)",
		frmAuto = "Авто",
		rescan = "Пересканировать",
		scanning = "Оптимизация: %d%%",
		scanReady = "Обработано объектов: %d",
		togglesTitle = "ТОНКАЯ НАСТРОЙКА (100% ОБРАТИМО)",
		noShadows = "Отключить тени (+ FFlag)",
		noShadowsDesc = "GlobalShadows + CastShadow + RenderShadowIntensity=0",
		noPostFx = "Убрать пост-эффекты (+ FFlag)",
		noPostFxDesc = "Отключает Bloom, Blur, SunRays, Clouds и проход PostFX",
		lowLighting = "Упростить освещение (Voxel)",
		lowLightingDesc = "Лёгкий рендер Voxel + отключение отражений среды",
		noGrassWater = "Убрать 3D траву, ветер и волны",
		noGrassWaterDesc = "Отключает Terrain траву, GlobalWind и анимацию воды",
		noParticles = "Убрать частицы и трейлы",
		noParticlesDesc = "ParticleEmitter, Trail, Beam, Fire, Smoke, Sparkles",
		simpleMaterials = "Простые материалы",
		simpleMaterialsDesc = "SmoothPlastic + Reflectance = 0 на деталях",
		noTextures = "Убрать декали + мин. текстуры",
		noTexturesDesc = "Скрывает Decal/Texture и снижает качество мипмапов",
		hideAccessories = "Скрыть аксессуары других игроков",
		hideAccessoriesDesc = "Скрывает тяжёлые 3D-аксессуары чужих персонажей",
		noDynamicLights = "Убрать динамический свет",
		noDynamicLightsDesc = "Отключает PointLight, SpotLight, SurfaceLight",
		lowQuality = "Мин. качество рендера",
		lowQualityDesc = "QualityLevel = 1 (снижает нагрузку на GPU)",
		noMsaa = "Отключить MSAA (1.5K/2K экраны)",
		noMsaaDesc = "FIntDebugForceMSAASamples=1 — снижает нагрузку GPU и нагрев",
		antiFreezeFlags = "Анти-фриз рендера (FFlags)",
		antiFreezeFlagsDesc = "Убирает микрофризы стриминга, LOD, композитора текстур и FIB3",
		watchNew = "Авто-оптимизация новых объектов",
		watchNewDesc = "Ленивая пакетная обработка спавна без фризов",

		hudTitle = "НАСТРОЙКИ ПЛАВАЮЩЕГО HUD",
		showHud = "Показывать HUD-капсулу",
		showHudDesc = "Компактный счётчик FPS и пинга поверх игры",
		hudExtra = "Подробный HUD (ms + пинг)",
		hudExtraDesc = "Показывать время кадра и пинг рядом с FPS",
		showGraph = "Живые графики в меню",
		showGraphDesc = "Отключи для минимальной нагрузки на UI",
		uiAnim = "Плавные анимации меню",
		uiAnimDesc = "Выключи для минимальной задержки отклика меню",
		hudScale = "МАСШТАБ HUD",
		resetHudPos = "Сбросить позицию HUD",
		diagTitle = "ДИАГНОСТИКА API И ОГРАНИЧЕНИЯ",
		tipMobile = "Ограничения Luau: ВВОД→КАДР измеряет ТОЛЬКО локальный шаг InputBegan→RenderStepped (не включает логику игры, тач-контроллер ОС и задержку матрицы экрана). OS CPU % недоступен. Без getfflag точный откат FFlag не гарантирован.",
		unloadBtn = "Выгрузить и восстановить всё",
		unloadConfirm = "Нажми ещё раз для выгрузки",

		statusConfirmed = "Подтверждено: %d FPS (цель %s) · %s",
		statusMeasuring = "Измеряю реальный FPS...",
		statusChecking = "Задано %s · проверяю реальный FPS (%d)...",
		statusStabilized = "Стаб. %d (цель %s) · реально %d FPS · %s",
		statusPending = "Цель %s · измерено %d FPS (проверь 120 Гц / VSync)",
		statusStock = "Лимит 60 · измерено %d FPS",
		statusNoApi = "Нет setfpscap/setfflag (только оптимизация)",
		toastCap = "Целевой лимит FPS: %s",
		toastPacing = "Анти-фриз стабилизатор: %d FPS",
		toastPreset = "Пресет: %s",
		toastHudReset = "Позиция HUD сброшена",
		toastAdaptive = "Авто-буст: пресет %s",
		toastRescan = "Сканирование карты...",
		toastNetOn = "Сетевая оптимизация включена",
		toastNetOff = "Сетевая оптимизация выключена",
		toastFrm = "Качество FRM: %s",
		toastBenchDone = "Замер %s завершён: %.1f FPS",
		showHints = "Подсказки функций (?)",
		showHintsDesc = "Показывает кнопку ? рядом с каждой настройкой",
		memTitle = "ПАМЯТЬ И ПРОФИЛИ",
		memStatusFile = "Память: файл активен · Телепорт: %s",
		memStatusRam = "Память: только сессия (нет writefile) · Телепорт: %s",
		autoSave = "Автосохранение памяти",
		autoSaveDesc = "Запоминает все настройки, вкладку, HUD и замер A",
		autoExecHop = "Автозапуск при переходе на сервер",
		autoExecHopDesc = "Перезапускает скрипт после «Прыгнуть в лучший» (queue_on_teleport)",
		slotLabel = "Профиль %d",
		slotEmpty = "пусто",
		slotSave = "Сохр.",
		slotLoad = "Загр.",
		saveNowBtn = "Сохранить память",
		resetMemBtn = "Сбросить память",
		resetMemConfirm = "Нажми ещё раз для сброса",
		hintClose = "Понятно",
		toastSaved = "Настройки сохранены в память",
		toastReset = "Память сброшена к заводским",
		toastSlotSaved = "Профиль %d сохранён",
		toastSlotLoaded = "Профиль %d загружен",
		toastSlotEmpty = "Профиль %d пуст",
		yes = "Да",
		no = "Нет",
	},
	en = {
		title = "PING OPTIMIZER",
		subtitle = "Network · Live ping · Server finder",
		tabFps = "FPS",
		tabNet = "Network",
		tabBoost = "Graphics",
		tabHud = "HUD",

		masterUnlock = "FPS Unlocker",
		masterUnlockDesc = "Removes 60 FPS cap via setfpscap & FFlags",
		turboBtn = "120 FPS + Low Latency Preset (1 Tap)",
		turboActive = "Applied: 120 FPS + Low Latency",
		targetTitle = "TARGET FPS CAP (120 HZ RECOMMENDED)",
		maxLabel = "MAX",
		statCurFps = "CUR FPS",
		statAvgFps = "AVG FPS",
		statLow = "1% LOW",
		statMs = "FRAME ms",
		statJitterFt = "±MS / STUT",
		statInput = "IN→FRAME",
		statHb = "HB ms",
		statRam = "RAM MB",
		graphTitle = "LIVE FPS GRAPH",
		autoReapply = "Auto Re-Apply Cap",
		autoReapplyDesc = "Re-applies cap after app switch or resets",
		vsyncHeadroom = "VSync Headroom (+6 FPS, Opt-in)",
		vsyncHeadroomDesc = "Optional +6 margin (120→126) for VSync testing; OFF by default",
		smoothPacing = "Anti-Freeze Frame Pacer",
		smoothPacingDesc = "Optional step-down after >15s severe drops (60 FPS floor for 120Hz)",
		adaptiveBoost = "Adaptive Auto-Boost",
		adaptiveBoostDesc = "Steps up optimization during sustained drops",
		afkMode = "AFK Mode (Disable 3D Render)",
		afkModeDesc = "Cuts GPU heat & battery drain near zero",
		afkWakeTitle = "3D RENDERING PAUSED",
		afkWakeSub = "Cooling saver active · Tap anywhere to resume",
		afkWakeBtn = "Resume 3D Render",

		benchTitle = "A/B BENCHMARK (10s · MEASURED)",
		benchBtnA = "Run A (Before)",
		benchBtnB = "Run B (After)",
		benchRunning = "Benchmarking: %ds...",
		benchIdle = "Run A before tweaks and B after in the same scene",

		netMaster = "Client Latency Optimization",
		netMasterDesc = "Reduces local packet queueing & background traffic",
		netStatPing = "PING ms",
		netStatJitter = "JITTER",
		netStatSpikes = "SPIKES",
		netStatIn = "IN KB/s",
		netStatOut = "OUT KB/s",
		netGraphTitle = "LIVE PING GRAPH (SEPARATE FROM FPS)",
		netNote = "Important: client scripts cannot alter ISP routing. Server list shows Roblox Public API server-wide average ping (NOT your personal ping) — your real ping is measured in PING ms after joining.",
		netPacketDrain = "Packet Queue Flags (Experimental)",
		netPacketDrainDesc = "Opt-in, OFF by default: alters packet FFlags (unverified benefit, CPU risk)",
		netAntiTelem = "Disable Roblox Telemetry",
		netAntiTelemDesc = "Disables background telemetry HTTP bursts (FFlag)",
		netZeroLag = "Zero Artificial Replication Lag",
		netZeroLagDesc = "Keeps settings().Network.IncomingReplicationLag = 0",
		serverFinderTitle = "SERVER FINDER (API AVG PING + FPS)",
		serverMinLbl = "Min players:",
		serverAny = "Any",
		scanServersBtn = "Scan Best Servers",
		hopBestBtn = "Hop to Best",
		rejoinBtn = "Rejoin",
		serverIdle = "On-demand only (no background HTTP polling)",
		serverScanning = "Fetching public servers...",
		serverCooldown = "Wait %ds before scanning again",
		serverNone = "No suitable open servers found",
		serverNoneMin = "No open servers with %d+ players",
		serverErr = "Server list unavailable (Roblox rate limit)",
		serverFound = "Found: %d · API Avg: ~%d ms · %d/%d",
		serverFoundMin = "Found (%d+): %d · API Avg: ~%d ms · %d/%d",
		serverJoin = "Join",
		serverJoining = "Joining: API ~%d ms · %d/%d players...",
		netBannerOk = "Client optimized · %d FFlags active",
		netBannerNoFlag = "IncomingReplicationLag only (no setfflag)",
		netBannerOff = "Client network optimization disabled",

		presetsTitle = "GRAPHICS PRESETS",
		pOff = "Off",
		pBalanced = "Balanced",
		pUltra = "Ultra",
		pPotato = "Potato",
		frmTitle = "RENDER DISTANCE & QUALITY (FRM)",
		frmAuto = "Auto",
		rescan = "Re-Scan Map",
		scanning = "Optimizing: %d%%",
		scanReady = "Processed objects: %d",
		togglesTitle = "GRANULAR TWEAKS (100% REVERSIBLE)",
		noShadows = "Disable Shadows (+ FFlag)",
		noShadowsDesc = "GlobalShadows + CastShadow + RenderShadowIntensity=0",
		noPostFx = "Disable Post-FX (+ FFlag)",
		noPostFxDesc = "Disables Bloom, Blur, SunRays, Clouds & PostFX pass",
		lowLighting = "Voxel Lighting",
		lowLightingDesc = "Fast Voxel shader + zero environment reflections",
		noGrassWater = "Disable 3D Grass, Wind & Waves",
		noGrassWaterDesc = "Disables Terrain grass, GlobalWind & water waves",
		noParticles = "Disable Particles & Trails",
		noParticlesDesc = "ParticleEmitter, Trail, Beam, Fire, Smoke, Sparkles",
		simpleMaterials = "Simple Materials",
		simpleMaterialsDesc = "SmoothPlastic + Reflectance = 0 on parts",
		noTextures = "Hide Decals + Low Textures",
		noTexturesDesc = "Hides Decal/Texture & lowers engine texture mipmaps",
		hideAccessories = "Hide Other Players' Accessories",
		hideAccessoriesDesc = "Hides heavy 3D accessories on other characters",
		noDynamicLights = "Disable Dynamic Lights",
		noDynamicLightsDesc = "Disables PointLight, SpotLight, SurfaceLight",
		lowQuality = "Min Render Quality",
		lowQualityDesc = "QualityLevel = 1 (reduces mobile GPU load)",
		noMsaa = "Disable MSAA (1.5K/2K Displays)",
		noMsaaDesc = "FIntDebugForceMSAASamples=1 — cuts GPU load & heat",
		antiFreezeFlags = "Anti-Freeze Render Flags (FFlags)",
		antiFreezeFlagsDesc = "Reduces texture compositor, CSG LOD, terrain & FIB3 stalls",
		watchNew = "Auto-Optimize New Objects",
		watchNewDesc = "Lazy batched spawn hook with zero idle overhead",

		hudTitle = "FLOATING HUD SETTINGS",
		showHud = "Show Floating HUD Pill",
		showHudDesc = "Compact live FPS & ping counter overlay",
		hudExtra = "Detailed HUD (ms + ping)",
		hudExtraDesc = "Show frame time and ping next to FPS",
		showGraph = "Live Graphs in Menu",
		showGraphDesc = "Disable for minimum UI overhead",
		uiAnim = "Smooth UI Animations",
		uiAnimDesc = "Turn off for instant zero-delay UI response",
		hudScale = "HUD SCALE",
		resetHudPos = "Reset HUD Position",
		diagTitle = "API DIAGNOSTICS & LIMITATIONS",
		tipMobile = "Luau limits: IN→FRAME measures ONLY InputBegan→RenderStepped (excludes game action processing, OS touch digitizer lag & physical display scanout). OS CPU % is unavailable. Without getfflag, exact FFlag restore cannot be guaranteed.",
		unloadBtn = "Unload & Restore Everything",
		unloadConfirm = "Tap again to confirm unload",

		statusConfirmed = "Confirmed: %d FPS (target %s) · %s",
		statusMeasuring = "Measuring real FPS...",
		statusChecking = "Target %s set · verifying real FPS (%d)...",
		statusStabilized = "Paced %d (target %s) · real %d FPS · %s",
		statusPending = "Target %s · measured %d FPS (check 120Hz / VSync)",
		statusStock = "60 FPS Cap · measured %d FPS",
		statusNoApi = "No setfpscap/setfflag (graphics only)",
		toastCap = "Target FPS Cap: %s",
		toastPacing = "Anti-Freeze Frame Pacer: %d FPS",
		toastPreset = "Preset: %s",
		toastHudReset = "HUD position reset",
		toastAdaptive = "Auto-Boost: %s",
		toastRescan = "Scanning workspace...",
		toastNetOn = "Network optimization enabled",
		toastNetOff = "Network optimization disabled",
		toastFrm = "FRM Quality: %s",
		toastBenchDone = "Run %s done: %.1f FPS",
		showHints = "Function Hints (?)",
		showHintsDesc = "Shows a ? button next to each setting",
		memTitle = "MEMORY & PROFILES",
		memStatusFile = "Memory: file active · Teleport hook: %s",
		memStatusRam = "Memory: session only (no writefile) · Teleport: %s",
		autoSave = "Auto-Save Memory",
		autoSaveDesc = "Remembers all settings, tab, HUD state & Run A",
		autoExecHop = "Auto-Launch After Server Hop",
		autoExecHopDesc = "Re-runs script after Hop/Rejoin (queue_on_teleport)",
		slotLabel = "Profile %d",
		slotEmpty = "empty",
		slotSave = "Save",
		slotLoad = "Load",
		saveNowBtn = "Save Memory Now",
		resetMemBtn = "Reset Memory",
		resetMemConfirm = "Tap again to reset memory",
		hintClose = "Got it",
		toastSaved = "Settings saved to memory",
		toastReset = "Memory reset to defaults",
		toastSlotSaved = "Profile %d saved",
		toastSlotLoaded = "Profile %d loaded",
		toastSlotEmpty = "Profile %d is empty",
		yes = "Yes",
		no = "No",
	},
}

-- ============================================================================
-- Подробные и честные подсказки для каждой функции (RU / EN)
-- ============================================================================
local HINTS = {
	ru = {
		masterUnlock = {
			title = "Разблокировка FPS",
			body = "Снимает встроенное ограничение 60 FPS через setfpscap и FFlags (TaskSchedulerTargetFps). Работает, если твой экран поддерживает 90/120/144 Гц и не ограничен энергосбережением Android.\n\nВлияние: главный источник роста FPS и снижения задержки кадра.",
		},
		targetTitle = {
			title = "Целевой лимит FPS",
			body = "Задаёт верхний предел кадров. На 120 Гц телефоне лучше ставить 120, а не MAX: экран всё равно покажет 120 кадров, но процессор не будет тратить лишнюю энергию и меньше нагреется.\n\n30 / 45 — для экономии батареи. 90 / 120 / 144 — под частоту дисплея. MAX — без лимита.",
		},
		benchTitle = {
			title = "A/B Бенчмарк (10 секунд)",
			body = "Замеряет реальные средний/мин/макс FPS, 1% Low, стабильность времени кадра (±мс), количество микрофризов (>25 мс), средний Ping и пиковое ОЗУ.\n\nКак пользоваться: встань в одну точку → «Замер A (До)» → поменяй настройки → «Замер B (После)». Замер A запоминается в памяти!",
		},
		autoReapply = {
			title = "Авто-удержание лимита",
			body = "На телефонах при сворачивании Roblox, уведомлениях или смене качества графики исполнитель иногда сбрасывает лимит обратно на 60 FPS. Функция возвращает твой лимит при возврате в игру и проверяет его раз в 3 секунды.",
		},
		adaptiveBoost = {
			title = "Адаптивный авто-буст",
			body = "Следит за средним FPS. Если кадры держатся ниже 72% от цели дольше 5 секунд подряд, автоматически повышает пресет графики (Выкл → Баланс → Ультра → Макс FPS), чтобы убрать просадки.",
		},
		afkMode = {
			title = "AFK режим (выкл. 3D рендер)",
			body = "Полностью отключает отрисовку 3D-мира через RunService:Set3dRenderingEnabled(false) и выводит чёрный OLED-экран. Игра продолжает работать, а нагрев и расход батареи падают почти до нуля. Возврат в 1 касание.",
		},
		serverFinderTitle = {
			title = "Поиск сервера (API ср. пинг + FPS)",
			body = "Список берётся из публичного Roblox Games API. Поле ping в этом API — это средний пинг всех текущих игроков сервера, а НЕ твой личный пинг до сервера.\n\nСкрипт фильтрует сервера с просевшим серверным FPS (<58) и даёт возможность проверить свой реальный личный пинг в поле «ПИНГ мс» сразу после входа. Запрос идёт только по кнопке.",
		},
		netMaster = {
			title = "Клиентская оптимизация задержки",
			body = "Общий выключатель локальных сетевых настроек. Не меняет маршрут провайдера и не снижает физический Ping, но позволяет отключить фоновую телеметрию и удерживать IncomingReplicationLag = 0.",
		},
		netPacketDrain = {
			title = "Пакетный буфер (эксперим. FFlag)",
			body = "Выключено по умолчанию. Меняет клиентские FFlags обработки пакетов (DFIntMaxProcessPacketsSteps*, DFIntClientPacketMaxDelayMs=1).\n\nВнимание: реальная польза не подтверждена во всех сборках Roblox, флаги не снижают пинг провайдера и на загруженных серверах могут увеличивать нагрузку на CPU и частоту пакетов.",
		},
		netAntiTelem = {
			title = "Отключить телеметрию Roblox",
			body = "Отключает 7 фоновых флагов аналитики/телеметрии Roblox (DFFlagDebugDisableTelemetry*). Убирает лишние фоновые HTTP-запросы, которые могут вызывать мелкие скачки пинга и расходовать CPU.",
		},
		netZeroLag = {
			title = "Нулевая искусственная задержка",
			body = "Удерживает settings().Network.IncomingReplicationLag = 0, гарантируя, что движок не добавляет искусственную задержку при приёме обновлений от сервера.",
		},
		presetsTitle = {
			title = "Пресеты оптимизации графики",
			body = "• Выкл — оригинальная графика игры.\n• Баланс — убирает тени, пост-эффекты, 3D-траву и волны, сохраняя красивую картинку.\n• Ультра — дополнительно убирает частицы, упрощает материалы и скрывает 3D-аксессуары других игроков.\n• Макс FPS — отключает всё тяжёлое (декали, текстуры, динамический свет) для слабых телефонов.",
		},
		frmTitle = {
			title = "Дальность и качество рендера (FRM)",
			body = "Управляет внутренним уровнем качества движка Roblox (DFIntDebugFRMQualityLevelOverride). L1 — минимальная дальность прорисовки и максимальный FPS на телефоне; L2–L5 — больше дальность; Авто — стандартное управление игры.",
		},
		noShadows = {
			title = "Отключить тени (+ FFlag)",
			body = "Выключает GlobalShadows, CastShadow на деталях и ставит FIntRenderShadowIntensity=0. Один из самых сильных способов поднять FPS и снизить нагрев мобильного GPU. 100% обратимо.",
		},
		noPostFx = {
			title = "Убрать пост-эффекты (+ FFlag)",
			body = "Отключает Bloom, Blur, SunRays, DepthOfField, Clouds, Atmosphere и весь проход PostFX (FFlagDisablePostFx=True). Уменьшает время кадра и задержку вывода на экран.",
		},
		lowLighting = {
			title = "Упростить освещение (Voxel)",
			body = "Переводит освещение на лёгкий рендер Voxel (через sethiddenproperty) и обнуляет отражения среды (EnvironmentDiffuse/Specular). Сильно ускоряет GPU в играх с Future/ShadowMap.",
		},
		noGrassWater = {
			title = "Убрать 3D траву, ветер и волны",
			body = "Отключает 3D-траву Terrain.Decoration, шейдер ветра (FFlagGlobalWindRendering=False) и анимацию волн воды. Даёт большой прирост на открытых картах с природой.",
		},
		noParticles = {
			title = "Убрать частицы и трейлы",
			body = "Выключает ParticleEmitter, Trail, Beam, Fire, Smoke и Sparkles. Убирает резкие просадки FPS во время взрывов, перестрелок и спецэффектов.",
		},
		simpleMaterials = {
			title = "Простые материалы",
			body = "Заменяет сложные материалы деталей на SmoothPlastic и обнуляет Reflectance. Снижает нагрузку на шейдеры GPU, особенно в детализированных картах. Полностью обратимо.",
		},
		noTextures = {
			title = "Убрать декали + мин. текстуры",
			body = "Скрывает Decal и Texture и снижает уровень мипмапов движка (DFIntTextureQualityOverride=0). Сильно экономит видеопамять и ОЗУ телефона (полезно при >1200 МБ ОЗУ).",
		},
		hideAccessories = {
			title = "Скрыть аксессуары других игроков",
			body = "Скрывает тяжёлые 3D-аксессуары и многослойную одежду других игроков через LocalTransparencyModifier=1 (не удаляет и не ломает модели). Помогает на серверах с 15+ игроками.",
		},
		noDynamicLights = {
			title = "Убрать динамический свет",
			body = "Выключает PointLight, SpotLight и SurfaceLight на карте. Ускоряет рендер на тёмных картах с десятками ламп/фонарей (выключай осторожно, если на карте слишком темно).",
		},
		lowQuality = {
			title = "Мин. качество рендера",
			body = "Устанавливает settings().Rendering.QualityLevel = Level01 (если разрешено исполнителем), снижая геометрическую сложность и дальность отрисовки.",
		},
		antiFreezeFlags = {
			title = "Анти-фриз рендера (FFlags)",
			body = "Применяет обратимые мобильные FFlags против микрофризов:\n• ограничивает потоки композитора текстур (DFIntTextureCompositorActiveJobs=1), чтобы загрузка скинов не вешала кадры;\n• убирает рывки смены LOD у Union (DFIntCSGLevelOfDetailSwitchingDistance=0);\n• ограничивает скачки пересчёта динамической сетки освещения (FIntRenderLocalLightUpdatesMax=1);\n• уменьшает размер атласа текстур Terrain (256px) и отключает тяжёлую компиляцию FIB3/Bloom на низком FRM.\n\n100% обратимо при отключении или выгрузке.",
		},
		vsyncHeadroom = {
			title = "Буфер под VSync (+6 FPS, опц.)",
			body = "Выключено по умолчанию: точный лимит 120 FPS приоритетен для стабильного фреймпейсинга и меньшего нагрева.\n\nВключай только для теста, если на 120 Гц экране жёсткий аппаратный VSync вызывает плавание 90–120 из-за погрешности таймера: добавляет консервативный запас +6 (90→96, 120→126, 144→150; не трогает 30/45/60). Если VSync не держит частоту экрана, может ухудшить ровность кадров.",
		},
		noMsaa = {
			title = "Отключить MSAA (1.5K/2K экраны)",
			body = "Ставит FIntDebugForceMSAASamples=1 (убирает сглаживание MSAA). На чётких 1.5K/2K экранах (как 2712×1220 на POCO X7 Pro) сглаживание почти незаметно глазу, но сильно нагружает GPU, греет чип и запускает троттлинг.\n\n100% обратимо.",
		},
		smoothPacing = {
			title = "Анти-фриз стабилизатор кадров",
			body = "Выключено по умолчанию, чтобы никогда неожиданно не снижать твой целевой лимит (например 120 FPS).\n\nПри включении следит за реальным FPS, разбросом времени кадра (±мс) и фризами: понижает лимит на 1 шаг только после 15 сек сильных просадок (<72% цели), держит минимальный пол 60 FPS для целей ≥90 и использует кулдаун 30–60 сек против циклических скачков 120↔90.",
		},
		watchNew = {
			title = "Авто-оптимизация новых объектов",
			body = "Лениво отслеживает новые объекты на карте (выстрелы, эффекты, чанки карты) и оптимизирует их пачками до 1.8 мс за кадр. Если ничего не спавнится, обработчик отключается и тратит 0% CPU.",
		},
		showHud = {
			title = "Плавающая HUD-капсула",
			body = "Компактный счётчик FPS поверх игры. Короткое нажатие открывает/сворачивает меню, удержание и перетаскивание перемещает капсулу. Позиция запоминается автоматически.",
		},
		hudExtra = {
			title = "Подробный HUD (ms + пинг)",
			body = "Показывает рядом с FPS время кадра (мс) и сетевой пинг (мс) с отдельной цветовой индикацией.",
		},
		showGraph = {
			title = "Живые графики в меню",
			body = "Включает графики стабильности FPS и Ping в реальном времени. Обновляются только когда открыта соответствующая вкладка.",
		},
		uiAnim = {
			title = "Плавные анимации меню",
			body = "Плавные переходы переключателей и кнопок. Выключи, чтобы элементы меню реагировали мгновенно без анимации.",
		},
		showHints = {
			title = "Подсказки функций (?)",
			body = "Показывает или скрывает кнопки «?» рядом с настройками. Удобно выключить, когда уже запомнил все функции.",
		},
		memTitle = {
			title = "Память и профили",
			body = "Сохраняет все твои настройки, выбранный пресет, минимум игроков, вкладку, позицию HUD и базовый замер A в файл на устройстве (или в память сессии, если writefile недоступен).\n\n3 слота профилей позволяют быстро переключаться между своими сборками (например: PvP 120 FPS / Батарея 60 FPS / Макс FPS).",
		},
		autoSave = {
			title = "Автосохранение памяти",
			body = "Автоматически сохраняет любые изменения через 0.45 сек (с защитой от лишних записей на диск), чтобы при следующем запуске всё восстановилось само.",
		},
		autoExecHop = {
			title = "Автозапуск при переходе на сервер",
			body = "Перед телепортом («Прыгнуть в лучший» или «Перезайти») автоматически ставит скрипт в очередь запуска через queue_on_teleport — на новом сервере он откроется сам с твоими сохранёнными настройками.",
		},
		togglesTitle = {
			title = "Точечная графика",
			body = "Позволяет включать и отключать каждую графическую оптимизацию отдельно, не привязываясь к готовым пресетам. Нажми «?» рядом с любым пунктом ниже, чтобы узнать его эффект.",
		},
		hudTitle = {
			title = "HUD и интерфейс",
			body = "Настройки плавающего счётчика FPS поверх экрана, графиков, анимаций и подсказок «?». Все параметры автоматически запоминаются.",
		},
		hudScale = {
			title = "Размер плавающего HUD",
			body = "Меняет масштаб компактной HUD-капсулы от 85% до 130%, чтобы было удобно читать на маленьком или большом экране телефона.",
		},
		diagTitle = {
			title = "Диагностика API исполнителя",
			body = "Честно показывает поддерживаемые API: setfpscap, setfflag, getfflag (подтверждение записи и точный откат оригинальных FFlag), sethiddenproperty, HTTP, файловую память и queue_on_teleport.\n\nЕсли getfflag недоступен, скрипт НЕ подставляет выдуманные дефолты при сбросе FFlag. ВВОД→КАДР измеряет только InputBegan→RenderStepped (без логики игры, тач-контроллера и экрана). OS CPU% недоступен из Luau.",
		},
	},
	en = {
		masterUnlock = {
			title = "FPS Unlocker",
			body = "Removes Roblox's built-in 60 FPS cap using setfpscap and FFlags (TaskSchedulerTargetFps). Works when your display supports 90/120/144Hz and Android power saver isn't capping refresh rate.\n\nImpact: primary way to unlock higher FPS and lower frame time.",
		},
		targetTitle = {
			title = "Target FPS Cap",
			body = "Sets maximum frame rate. On a 120Hz phone, capping at 120 instead of MAX gives the same smoothness while generating less heat and throttling during long sessions.\n\n30/45 = battery saver. 90/120/144 = match screen Hz. MAX = uncapped.",
		},
		benchTitle = {
			title = "A/B Benchmark (10 seconds)",
			body = "Measures real Avg/Min/Max FPS, 1% Low, Frame Time stability (±ms), micro-stutters (>25ms), avg Ping, and peak RAM.\n\nHow to use: stand in one spot → Run A (Before) → change settings → Run B (After). Run A is saved in memory!",
		},
		autoReapply = {
			title = "Auto Re-Apply Cap",
			body = "On mobile, switching apps or changing Roblox settings can reset FPS cap back to 60. This re-applies your target on WindowFocused and checks every 3 seconds.",
		},
		adaptiveBoost = {
			title = "Adaptive Auto-Boost",
			body = "Watches your average FPS. If FPS stays below 72% of target for 5 continuous seconds, it automatically steps up the graphics preset (Off → Balanced → Ultra → Potato).",
		},
		afkMode = {
			title = "AFK Mode (Disable 3D Render)",
			body = "Turns off 3D rendering via RunService:Set3dRenderingEnabled(false) and displays a black OLED screen. Game stays connected while phone heat and battery drain drop near zero. Tap anywhere to resume.",
		},
		serverFinderTitle = {
			title = "Server Finder (API Avg Ping + FPS)",
			body = "Server list comes from Roblox's public Games API. Its ping field is the server-wide average across currently connected players — NOT your personal ping to that server.\n\nServers with poor server FPS (<58) are penalized, and your real personal ping is measured in PING ms after joining. Requests run on-demand only.",
		},
		netMaster = {
			title = "Client Latency Optimization",
			body = "Master toggle for local client network settings. Does not change ISP routing or physical ping, but lets you disable background telemetry and keep IncomingReplicationLag = 0.",
		},
		netPacketDrain = {
			title = "Packet Queue Flags (Experimental)",
			body = "OFF by default. Modifies client packet-processing FFlags (DFIntMaxProcessPacketsSteps*, DFIntClientPacketMaxDelayMs=1).\n\nWarning: benefit is unverified across Roblox builds, does not reduce ISP ping, and may increase CPU load or packet frequency on crowded servers.",
		},
		netAntiTelem = {
			title = "Disable Roblox Telemetry",
			body = "Disables 7 Roblox background telemetry FFlags (DFFlagDebugDisableTelemetry*) to stop periodic background HTTP uploads and save CPU.",
		},
		netZeroLag = {
			title = "Zero Artificial Replication Lag",
			body = "Keeps settings().Network.IncomingReplicationLag = 0 so no artificial delay is added to incoming replication.",
		},
		presetsTitle = {
			title = "Graphics Presets",
			body = "• Off — restores original game visuals.\n• Balanced — disables shadows, post-FX, 3D grass & water waves while keeping clean visuals.\n• Ultra — also disables particles, simplifies materials & hides other players' 3D accessories.\n• Potato — maximum FPS & lowest RAM for weak phones.",
		},
		frmTitle = {
			title = "Render Distance & Quality (FRM)",
			body = "Controls Roblox's internal FRM quality override (DFIntDebugFRMQualityLevelOverride). L1 = shortest draw distance & max mobile FPS; L2–L5 = higher detail; Auto = game default.",
		},
		noShadows = {
			title = "Disable Shadows (+ FFlag)",
			body = "Disables GlobalShadows, part CastShadow, and sets FIntRenderShadowIntensity=0. One of the biggest mobile GPU and thermal wins. 100% reversible.",
		},
		noPostFx = {
			title = "Disable Post-FX (+ FFlag)",
			body = "Disables Bloom, Blur, SunRays, DepthOfField, Clouds, Atmosphere, and skips the engine PostFX pass (FFlagDisablePostFx=True). Cuts frame time & render latency.",
		},
		lowLighting = {
			title = "Voxel Lighting",
			body = "Switches Lighting.Technology to fast Voxel (via sethiddenproperty) and zeroes environment diffuse/specular reflections. Big GPU win in Future/ShadowMap games.",
		},
		noGrassWater = {
			title = "Disable 3D Grass, Wind & Waves",
			body = "Disables Terrain.Decoration 3D grass, GlobalWind vertex shader, and water wave animation. Huge FPS boost on outdoor maps.",
		},
		noParticles = {
			title = "Disable Particles & Trails",
			body = "Disables ParticleEmitter, Trail, Beam, Fire, Smoke, and Sparkles. Prevents FPS drops during explosions and heavy VFX.",
		},
		simpleMaterials = {
			title = "Simple Materials",
			body = "Sets parts to SmoothPlastic with 0 reflectance to reduce mobile fragment shader load. Completely reversible.",
		},
		noTextures = {
			title = "Hide Decals + Low Textures",
			body = "Hides Decal/Texture instances and drops engine texture mipmap quality (DFIntTextureQualityOverride=0). Saves significant RAM & VRAM.",
		},
		hideAccessories = {
			title = "Hide Other Players' Accessories",
			body = "Hides heavy 3D accessories on other characters via LocalTransparencyModifier=1 without deleting or breaking rigs. Great on crowded 15+ player servers.",
		},
		noDynamicLights = {
			title = "Disable Dynamic Lights",
			body = "Disables PointLight, SpotLight, and SurfaceLight in Workspace. Helps on maps with many dynamic lights (leave off if map becomes too dark).",
		},
		lowQuality = {
			title = "Min Render Quality",
			body = "Sets settings().Rendering.QualityLevel = Level01 (when supported) to lower geometry and rendering cost.",
		},
		antiFreezeFlags = {
			title = "Anti-Freeze Render Flags (FFlags)",
			body = "Applies reversible mobile FFlags that target frame-time spikes:\n• limits texture compositor worker jobs (DFIntTextureCompositorActiveJobs=1) so loading avatars doesn't stall frames;\n• removes Union CSG LOD pop-in stalls;\n• caps local light-grid CPU update spikes (FIntRenderLocalLightUpdatesMax=1);\n• reduces Terrain texture atlas size (256px) and skips heavy FIB3/low-FRM bloom spikes.\n\n100% reversible on disable or unload.",
		},
		vsyncHeadroom = {
			title = "VSync Headroom (+6 FPS, Opt-in)",
			body = "OFF by default: exact 120 FPS cap is prioritized for stable frame pacing and lower heat.\n\nEnable only to test if strict hardware 120Hz VSync causes 90–120 wobble from timer slack: adds a conservative +6 margin (90→96, 120→126, 144→150; never alters 30/45/60). May worsen frame pacing if VSync does not lock display refresh rate.",
		},
		noMsaa = {
			title = "Disable MSAA (1.5K/2K Displays)",
			body = "Sets FIntDebugForceMSAASamples=1 to turn off MSAA antialiasing. On crisp high-PPI 1.5K/2K phone screens, MSAA is barely visible yet burns major GPU bandwidth and triggers thermal throttling faster.\n\n100% reversible.",
		},
		smoothPacing = {
			title = "Anti-Freeze Frame Pacer",
			body = "OFF by default so your target FPS (e.g. 120 FPS) is never lowered unexpectedly.\n\nWhen enabled, it watches real FPS, frametime jitter (±ms), and stutters: steps down by 1 tier only after 15s of severe instability (<72% of goal), enforces a 60 FPS minimum floor for ≥90 targets, and uses a 30–60s anti-oscillation cooldown to prevent 120↔90 flapping.",
		},
		watchNew = {
			title = "Auto-Optimize New Objects",
			body = "Lazily watches newly spawned parts/effects and processes them in small 1.8ms batches. Disconnects itself automatically when nothing is queued (0% idle CPU).",
		},
		showHud = {
			title = "Floating HUD Pill",
			body = "Compact FPS overlay on top of the game. Short tap toggles menu; drag to move anywhere. Position is remembered automatically.",
		},
		hudExtra = {
			title = "Detailed HUD (ms + ping)",
			body = "Shows frame time (ms) and color-coded network ping alongside FPS on the floating pill.",
		},
		showGraph = {
			title = "Live Graphs in Menu",
			body = "Shows real-time FPS and Ping sparklines inside the menu. Only updates when that tab is visible.",
		},
		uiAnim = {
			title = "Smooth UI Animations",
			body = "Smooth button & toggle transitions. Turn off for instant zero-animation UI updates.",
		},
		showHints = {
			title = "Function Hints (?)",
			body = "Shows or hides the '?' info buttons next to every setting.",
		},
		memTitle = {
			title = "Memory & Profiles",
			body = "Remembers all your settings, min players filter, last tab, HUD position, menu state, and Benchmark Run A in a persistent file (or session memory if writefile is unavailable).\n\nUse the 3 profile slots to quickly save & switch between your favorite setups.",
		},
		autoSave = {
			title = "Auto-Save Memory",
			body = "Automatically saves changes after 0.45s (debounced to avoid disk stutters) so everything restores automatically next launch.",
		},
		autoExecHop = {
			title = "Auto-Launch After Server Hop",
			body = "Automatically queues this script via queue_on_teleport before hopping or rejoining so it reloads automatically with your saved settings on the new server.",
		},
		togglesTitle = {
			title = "Fine-Grained Graphics",
			body = "Lets you toggle each graphics optimization individually without being locked to presets. Tap '?' next to any switch below for details.",
		},
		hudTitle = {
			title = "HUD & Interface",
			body = "Controls the floating FPS pill overlay, live graphs, UI animations, and '?' hint buttons. All choices are saved automatically.",
		},
		hudScale = {
			title = "Floating HUD Scale",
			body = "Resizes the floating HUD pill between 85% and 130% for comfortable reading on any mobile screen size.",
		},
		diagTitle = {
			title = "Executor API Diagnostics",
			body = "Honestly reports which APIs your executor supports: setfpscap, setfflag, getfflag (write verification & exact original FFlag restore), sethiddenproperty, HTTP, file storage, and queue_on_teleport.\n\nIf getfflag is unavailable, unknown original FFlags are NOT overwritten with guessed defaults. IN→FRAME measures only InputBegan→RenderStepped (not game action processing, OS touch latency, or display scanout). OS CPU% is unavailable in Luau.",
		},
	},
}

-- ============================================================================
-- Конфигурация и полная память (файл + резервная память сессии + 3 профиля)
-- ============================================================================
local CONFIG_FILE = "unicrase_fps_mobile_v21.json"
local SCRIPT_URL = "https://raw.githubusercontent.com/Unicrase/unicrase/arena/28748f86-unicrase/FPS_Unlocker_Mobile_v2_2.lua"

local DEFAULT_CFG = {
	Enabled = true,
	TargetFps = 120,
	AutoReapply = true,
	VsyncHeadroom = false,
	SmoothPacing = false,
	AdaptiveBoost = false,
	Preset = "off",

	NetEnabled = true,
	NetPacketDrain = false,
	NetAntiTelemetry = true,
	NetZeroReplicationLag = true,
	ServerMinPlayers = 0,

	FrmLevel = 0,
	NoShadows = false,
	NoPostFx = false,
	LowLighting = false,
	NoGrassWater = false,
	NoParticles = false,
	SimpleMaterials = false,
	NoTextures = false,
	HideAccessories = false,
	NoDynamicLights = false,
	LowRenderQuality = false,
	NoMsaa = false,
	AntiFreezeFlags = false,
	WatchNewObjects = true,

	ShowHud = true,
	HudExtra = true,
	ShowGraph = true,
	Animations = true,
	ShowHints = true,
	HudScale = 1.0,
	HudPosX = 0.03,
	HudPosY = 0.10,
	Lang = "ru",

	AutoSave = true,
	AutoExecOnHop = true,
	LastTab = "fps",
	MenuOpen = true,
}

local PROFILE_KEYS = {
	"Enabled", "TargetFps", "AutoReapply", "VsyncHeadroom", "SmoothPacing", "AdaptiveBoost", "Preset",
	"NetEnabled", "NetPacketDrain", "NetAntiTelemetry", "NetZeroReplicationLag", "ServerMinPlayers",
	"FrmLevel", "NoShadows", "NoPostFx", "LowLighting", "NoGrassWater",
	"NoParticles", "SimpleMaterials", "NoTextures", "HideAccessories",
	"NoDynamicLights", "LowRenderQuality", "NoMsaa", "AntiFreezeFlags", "WatchNewObjects",
}

local CFG = {}
for k, v in pairs(DEFAULT_CFG) do CFG[k] = v end

local MemData = {
	profiles = {},
	benchA = nil,
}

local function tr(key)
	local tbl = L[CFG.Lang] or L.ru
	return tbl[key] or L.ru[key] or key
end

local function getHint(key)
	local tbl = HINTS[CFG.Lang] or HINTS.ru
	return tbl[key] or HINTS.ru[key]
end

local function applyLoadedData(data)
	if type(data) ~= "table" then return end
	local srcCfg = type(data.cfg) == "table" and data.cfg or data
	for k, def in pairs(DEFAULT_CFG) do
		local v = srcCfg[k]
		if v ~= nil and type(v) == type(def) then
			CFG[k] = v
		end
	end
	if CFG.Lang ~= "ru" and CFG.Lang ~= "en" then CFG.Lang = "ru" end
	if CFG.LastTab ~= "fps" and CFG.LastTab ~= "net" and CFG.LastTab ~= "boost" and CFG.LastTab ~= "hud" then
		CFG.LastTab = "fps"
	end
	if type(data.profiles) == "table" then
		MemData.profiles = data.profiles
	end
	if type(data.benchA) == "table" and type(data.benchA.avgFps) == "number" then
		MemData.benchA = data.benchA
	end
end

local function loadConfig()
	-- 1. Приоритет: постоянный файл на устройстве
	if Env.canFile then
		local okEx, exists = pcall(Env.isfile, CONFIG_FILE)
		if okEx and exists then
			local okRd, raw = pcall(Env.readfile, CONFIG_FILE)
			if okRd and type(raw) == "string" and #raw > 0 then
				local okDec, data = pcall(HttpService.JSONDecode, HttpService, raw)
				if okDec and type(data) == "table" then
					applyLoadedData(data)
					return
				end
			end
		end
	end
	-- 2. Резерв: память текущей сессии (getgenv/_G)
	if type(Env.memRoot) == "table" and type(Env.memRoot.UnicraseFPS_Mem) == "table" then
		applyLoadedData(Env.memRoot.UnicraseFPS_Mem)
	end
end

local saveScheduled = false
local function saveConfigNow(force)
	saveScheduled = false
	if not force and not CFG.AutoSave then return end
	local payload = {
		cfg = CFG,
		profiles = MemData.profiles,
		benchA = MemData.benchA,
	}
	if type(Env.memRoot) == "table" then
		pcall(function() Env.memRoot.UnicraseFPS_Mem = payload end)
	end
	if not Env.canFile then return end
	local okEnc, raw = pcall(HttpService.JSONEncode, HttpService, payload)
	if okEnc and type(raw) == "string" then
		pcall(Env.writefile, CONFIG_FILE, raw)
	end
end

local function saveConfig()
	if not CFG.AutoSave or saveScheduled then return end
	saveScheduled = true
	task.delay(0.45, function()
		if State.alive then saveConfigNow(false) else saveScheduled = false end
	end)
end

local function saveProfileSlot(slot)
	local snap = {}
	for i = 1, #PROFILE_KEYS do
		local k = PROFILE_KEYS[i]
		snap[k] = CFG[k]
	end
	MemData.profiles[tostring(slot)] = snap
	saveConfigNow(true)
end

local function loadProfileSlot(slot)
	local snap = MemData.profiles[tostring(slot)]
	if type(snap) ~= "table" then return false end
	for i = 1, #PROFILE_KEYS do
		local k = PROFILE_KEYS[i]
		local v = snap[k]
		if v ~= nil and type(v) == type(DEFAULT_CFG[k]) then
			CFG[k] = v
		end
	end
	saveConfigNow(false)
	return true
end

local function resetMemory()
	for k, v in pairs(DEFAULT_CFG) do CFG[k] = v end
	table.clear(MemData.profiles)
	MemData.benchA = nil
	if type(Env.memRoot) == "table" then
		pcall(function() Env.memRoot.UnicraseFPS_Mem = nil end)
	end
	if Env.delfile and Env.isfile then
		local okEx, ex = pcall(Env.isfile, CONFIG_FILE)
		if okEx and ex then pcall(Env.delfile, CONFIG_FILE) end
	elseif Env.canFile then
		saveConfigNow(true)
	end
end

loadConfig()

-- This build intentionally retains only network/ping tools. Ignore old saved FPS and graphics toggles.
CFG.Enabled, CFG.TargetFps, CFG.VsyncHeadroom = false, 60, false
CFG.NetEnabled, CFG.NetZeroReplicationLag = true, true
CFG.SmoothPacing, CFG.AdaptiveBoost, CFG.Preset = false, false, "off"
CFG.FrmLevel, CFG.NoShadows, CFG.NoPostFx, CFG.LowLighting = 0, false, false, false
CFG.NoGrassWater, CFG.NoParticles, CFG.SimpleMaterials, CFG.NoTextures = false, false, false, false
CFG.HideAccessories, CFG.NoDynamicLights, CFG.LowRenderQuality = false, false, false
CFG.NoMsaa, CFG.AntiFreezeFlags = false, false
CFG.ShowHud = false
CFG.NetAntiTelemetry = false -- telemetry flags do not improve server ping
CFG.AutoExecOnHop = false -- never queue upstream's full FPS Unlocker after a server hop
CFG.MenuOpen = true
CFG.LastTab = "net"

-- ============================================================================
-- Общее состояние и менеджер FFlags (с точным откатом)
-- ============================================================================
local State = {
	alive = true,
	menuOpen = CFG.MenuOpen,
	activeTab = "net",
	afk3dOff = false,
	workingUncapped = nil,
	activeMethod = "none",
	lastAppliedValue = nil,
	capAppliedAt = 0,
	pacingCap = nil,
	pacingBadTime = 0,
	pacingGoodTime = 0,
	pacingCooldownUntil = 0,
	pacingLastStepUpAt = 0,
	ignoreSpikeUntil = 0,
	activeNetFlags = 0,
	activeGfxFlags = 0,
	lastBannerSig = "",
	scanGen = 0,
	scanning = false,
	scanProgress = 100,
	processedCount = 0,
	adaptiveLowTime = 0,
	serverScanning = false,
	lastServerScan = 0,
	allServers = {},
	servers = {},
	conns = {},
	serverConns = {},
	camConn = nil,
	dragMoveConn = nil,
	dragEndConn = nil,
}

local function bind(signal, fn)
	local c = signal:Connect(fn)
	State.conns[#State.conns + 1] = c
	return c
end

local FFLAG_UNKNOWN = "__UNKNOWN__"
local sharedOrigFlags = (type(Env.memRoot) == "table" and type(Env.memRoot.UnicraseFPS_OrigFlags) == "table")
	and Env.memRoot.UnicraseFPS_OrigFlags or {}
local sharedAppliedFlags = (type(Env.memRoot) == "table" and type(Env.memRoot.UnicraseFPS_AppliedFlags) == "table")
	and Env.memRoot.UnicraseFPS_AppliedFlags or {}
if type(Env.memRoot) == "table" then
	pcall(function()
		Env.memRoot.UnicraseFPS_OrigFlags = sharedOrigFlags
		Env.memRoot.UnicraseFPS_AppliedFlags = sharedAppliedFlags
	end)
end

local FFlagMgr = {
	saved = sharedOrigFlags,
	applied = sharedAppliedFlags,
	verified = {},
	unrestorable = {},
}

local function fflagValuesMatch(a, b)
	local sa = string.lower(tostring(a))
	local sb = string.lower(tostring(b))
	if sa == sb then return true end
	local na, nb = tonumber(sa), tonumber(sb)
	return (na ~= nil and nb ~= nil and na == nb)
end

function FFlagMgr.set(name, value)
	if not Env.setfflag then return false, false end
	local strVal = tostring(value)
	if FFlagMgr.applied[name] == strVal then
		return true, FFlagMgr.verified[name] == true
	end
	if FFlagMgr.saved[name] == nil then
		if Env.getfflag then
			local okOld, old = pcall(Env.getfflag, name)
			if okOld and old ~= nil then
				FFlagMgr.saved[name] = tostring(old)
			else
				FFlagMgr.saved[name] = FFLAG_UNKNOWN
			end
		else
			FFlagMgr.saved[name] = FFLAG_UNKNOWN
		end
	end
	local ok = pcall(Env.setfflag, name, strVal)
	if not ok then return false, false end

	local isVerified = false
	if Env.getfflag then
		local okRd, cur = pcall(Env.getfflag, name)
		if okRd and cur ~= nil and fflagValuesMatch(cur, strVal) then
			isVerified = true
		end
	end
	FFlagMgr.applied[name] = strVal
	FFlagMgr.verified[name] = isVerified
	FFlagMgr.unrestorable[name] = nil
	return true, isVerified
end

function FFlagMgr.reset(name)
	if not Env.setfflag or FFlagMgr.applied[name] == nil then return false end
	local orig = FFlagMgr.saved[name]
	FFlagMgr.applied[name] = nil
	FFlagMgr.verified[name] = nil
	if orig ~= nil and orig ~= FFLAG_UNKNOWN then
		local ok = pcall(Env.setfflag, name, tostring(orig))
		return ok
	else
		-- Оригинальное значение неизвестно (нет getfflag или nil): НЕ подставляем выдуманный дефолт!
		FFlagMgr.unrestorable[name] = true
		return false
	end
end

function FFlagMgr.resetAll()
	if not Env.setfflag then return end
	for name in pairs(FFlagMgr.applied) do
		local orig = FFlagMgr.saved[name]
		if orig ~= nil and orig ~= FFLAG_UNKNOWN then
			pcall(Env.setfflag, name, tostring(orig))
		else
			FFlagMgr.unrestorable[name] = true
		end
	end
	table.clear(FFlagMgr.applied)
	table.clear(FFlagMgr.verified)
	local hasUnrestorable = next(FFlagMgr.unrestorable) ~= nil
	if not hasUnrestorable then
		table.clear(FFlagMgr.saved)
		if type(Env.memRoot) == "table" then
			pcall(function()
				Env.memRoot.UnicraseFPS_OrigFlags = nil
				Env.memRoot.UnicraseFPS_AppliedFlags = nil
			end)
		end
	end
end

function FFlagMgr.stats()
	local app, ver, unr = 0, 0, 0
	for name in pairs(FFlagMgr.applied) do
		app += 1
		if FFlagMgr.verified[name] then ver += 1 end
	end
	for _ in pairs(FFlagMgr.unrestorable) do unr += 1 end
	return app, ver, unr
end

-- ============================================================================
-- Ядро FPS Unlocker (честная верификация без ложных статусов)
-- ============================================================================
local Unlocker = {}

function Unlocker.readCap()
	if not Env.getfpscap then return nil end
	local ok, val = pcall(Env.getfpscap)
	return (ok and type(val) == "number") and val or nil
end

function Unlocker.effectiveTarget()
	if not CFG.Enabled then return 60 end
	if CFG.SmoothPacing and State.pacingCap ~= nil then
		return State.pacingCap
	end
	return CFG.TargetFps
end

-- Точный целевой лимит по умолчанию (120→120); опциональный консервативный +6 буфер только для 90/120/144 при явном включении
function Unlocker.scheduledCap()
	local target = Unlocker.effectiveTarget()
	if CFG.Enabled and CFG.VsyncHeadroom and (target == 90 or target == 120 or target == 144) then
		return target + 6
	end
	return target
end

function Unlocker.resetPacing()
	State.pacingCap = nil
	State.pacingBadTime = 0
	State.pacingGoodTime = 0
	State.pacingCooldownUntil = 0
	State.pacingLastStepUpAt = 0
end

function Unlocker.apply()
	if not State.alive then return end
	local target = Unlocker.scheduledCap()
	local usedCap, usedFlag = false, false
	local appliedNum = target

	if Env.setfpscap then
		if target == 0 then
			if State.workingUncapped ~= nil then
				usedCap = pcall(Env.setfpscap, State.workingUncapped)
				appliedNum = State.workingUncapped
			else
				local ok0 = pcall(Env.setfpscap, 0)
				usedCap = ok0
				appliedNum = 0
				local cur = Unlocker.readCap()
				if cur ~= nil and cur > 0 and cur <= 65 then
					local candidates = {9999, 1000, 360, 240}
					for i = 1, #candidates do
						pcall(Env.setfpscap, candidates[i])
						local check = Unlocker.readCap()
						if check == nil or check > 65 or check == 0 then
							State.workingUncapped = candidates[i]
							appliedNum = candidates[i]
							break
						end
					end
				elseif ok0 then
					State.workingUncapped = 0
				end
			end
		else
			usedCap = pcall(Env.setfpscap, target)
			appliedNum = target
		end
	end

	if Env.setfflag then
		if target == 0 or target > 240 then
			FFlagMgr.set("FFlagTaskSchedulerLimitTargetFpsTo2402", "False")
		else
			FFlagMgr.reset("FFlagTaskSchedulerLimitTargetFpsTo2402")
		end
		local flagVal = tostring(target == 0 and 9999 or target)
		local ok1 = FFlagMgr.set("TaskSchedulerTargetFps", flagVal)
		local ok2 = FFlagMgr.set("DFIntTaskSchedulerTargetFps", flagVal)
		usedFlag = ok1 or ok2
	end

	if usedCap and usedFlag then State.activeMethod = "setfpscap + fflag"
	elseif usedCap then State.activeMethod = "setfpscap"
	elseif usedFlag then State.activeMethod = "setfflag"
	else State.activeMethod = "none" end

	State.lastAppliedValue = appliedNum
	State.capAppliedAt = os.clock()
end

function Unlocker.restore()
	if Env.setfpscap then pcall(Env.setfpscap, 60) end
	FFlagMgr.reset("TaskSchedulerTargetFps")
	FFlagMgr.reset("DFIntTaskSchedulerTargetFps")
	FFlagMgr.reset("FFlagTaskSchedulerLimitTargetFpsTo2402")
end

-- ============================================================================
-- Клиентская сетевая оптимизация + Поиск ближайшего сервера (без вмешательства в протокол)
-- ============================================================================
local NetOpt = {origReplLag = nil}

local TELEMETRY_FLAGS = {
	"DFFlagDebugDisableTelemetryEphemeralCounter",
	"DFFlagDebugDisableTelemetryEphemeralStat",
	"DFFlagDebugDisableTelemetryEventIngest",
	"DFFlagDebugDisableTelemetryPoint",
	"DFFlagDebugDisableTelemetryV2Counter",
	"DFFlagDebugDisableTelemetryV2Event",
	"DFFlagDebugDisableTelemetryV2Stat",
}

local function setReplLag(val)
	Env.networkSettings.IncomingReplicationLag = val
end

function NetOpt.apply()
	local count = 0

	if Env.networkSettings then
		if NetOpt.origReplLag == nil and type(Env.memRoot) == "table" and type(Env.memRoot.UnicraseFPS_OrigReplLag) == "number" then
			NetOpt.origReplLag = Env.memRoot.UnicraseFPS_OrigReplLag
		end
		if NetOpt.origReplLag == nil then
			local ok, v = pcall(function() return Env.networkSettings.IncomingReplicationLag end)
			if ok and type(v) == "number" then
				NetOpt.origReplLag = v
				if type(Env.memRoot) == "table" then
					pcall(function() Env.memRoot.UnicraseFPS_OrigReplLag = v end)
				end
			end
		end
		if CFG.NetEnabled and CFG.NetZeroReplicationLag then
			pcall(setReplLag, 0)
		elseif NetOpt.origReplLag ~= nil then
			pcall(setReplLag, NetOpt.origReplLag)
		end
	end

	-- Экспериментальные опциональные FFlags обработки пакетов (ВЫКЛ. по умолчанию; эффект не гарантирован)
	if CFG.NetEnabled and CFG.NetPacketDrain then
		if FFlagMgr.set("DFIntMaxProcessPacketsStepsPerCyclic", "5000") then count += 1 end
		if FFlagMgr.set("DFIntMaxProcessPacketsStepsAccumulated", "0") then count += 1 end
		if FFlagMgr.set("DFIntMaxProcessPacketsJobScaling", "10000") then count += 1 end
		if FFlagMgr.set("DFIntClientPacketMaxDelayMs", "1") then count += 1 end
	else
		FFlagMgr.reset("DFIntMaxProcessPacketsStepsPerCyclic")
		FFlagMgr.reset("DFIntMaxProcessPacketsStepsAccumulated")
		FFlagMgr.reset("DFIntMaxProcessPacketsJobScaling")
		FFlagMgr.reset("DFIntClientPacketMaxDelayMs")
	end

	-- Отключение фоновых HTTP-запросов телеметрии клиента
	if CFG.NetEnabled and CFG.NetAntiTelemetry then
		for i = 1, #TELEMETRY_FLAGS do
			if FFlagMgr.set(TELEMETRY_FLAGS[i], "True") then count += 1 end
		end
	else
		for i = 1, #TELEMETRY_FLAGS do
			FFlagMgr.reset(TELEMETRY_FLAGS[i])
		end
	end

	State.activeNetFlags = count
end

function NetOpt.restore()
	local prev = CFG.NetEnabled
	CFG.NetEnabled = false
	NetOpt.apply()
	CFG.NetEnabled = prev
end

local function httpGetJson(url)
	if Env.httpRequest then
		local ok, res = pcall(Env.httpRequest, {
			Url = url,
			Method = "GET",
			Headers = {["Accept"] = "application/json"},
		})
		if ok and type(res) == "table" then
			local code = res.StatusCode or res.status_code or 200
			local body = res.Body or res.body
			if code == 200 and type(body) == "string" then
				local okDec, data = pcall(HttpService.JSONDecode, HttpService, body)
				if okDec and type(data) == "table" then return data, nil end
			end
			return nil, code
		end
	end
	local ok2, body2 = pcall(function() return game:HttpGet(url) end)
	if ok2 and type(body2) == "string" then
		local okDec, data = pcall(HttpService.JSONDecode, HttpService, body2)
		if okDec and type(data) == "table" then return data, nil end
	end
	return nil, "http_fail"
end

function NetOpt.filterServers(minPlayers)
	local minP = math.max(0, math.floor(tonumber(minPlayers) or 0))
	local out = {}
	for i = 1, #State.allServers do
		local s = State.allServers[i]
		if s.playing >= minP then
			out[#out + 1] = s
		end
	end
	State.servers = out
	return out
end

function NetOpt.scanBestServers(onDone)
	if State.serverScanning then return end
	local now = os.clock()
	local cd = 10 - (now - State.lastServerScan)
	if State.lastServerScan > 0 and cd > 0 then
		if onDone then onDone(NetOpt.filterServers(CFG.ServerMinPlayers), "cooldown", math.ceil(cd)) end
		return
	end
	State.serverScanning = true
	State.lastServerScan = now
	task.spawn(function()
		local minP = math.max(0, math.floor(CFG.ServerMinPlayers or 0))
		local baseUrl = string.format(
			"https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Desc&excludeFullGames=true&limit=100",
			game.PlaceId
		)
		local seen = {}
		local all = {}
		local lastErr = nil
		local cursor = nil
		local matchedCount = 0

		for pageIdx = 1, 2 do
			local url = cursor and (baseUrl .. "&cursor=" .. HttpService:UrlEncode(cursor)) or baseUrl
			local data, err = httpGetJson(url)
			if err then lastErr = err end
			if not (data and type(data.data) == "table") then break end

			local lowestPlayingOnPage = 9999
			for i = 1, #data.data do
				local s = data.data[i]
				if type(s) == "table" and s.id and s.id ~= game.JobId and not seen[s.id] then
					seen[s.id] = true
					local playing = tonumber(s.playing) or 0
					local maxP = tonumber(s.maxPlayers) or 0
					local ping = tonumber(s.ping)
					local sfps = tonumber(s.fps) or 60
					if playing < lowestPlayingOnPage then lowestPlayingOnPage = playing end
					if maxP > 0 and playing < maxP and ping and ping > 0 then
						local score = ping + math.max(0, 58 - sfps) * 3
						all[#all + 1] = {
							id = s.id,
							ping = math.floor(ping + 0.5),
							fps = math.floor(sfps + 0.5),
							playing = playing,
							maxPlayers = maxP,
							score = score,
						}
						if playing >= minP then matchedCount += 1 end
					end
				end
			end

			cursor = (type(data.nextPageCursor) == "string" and #data.nextPageCursor > 0) and data.nextPageCursor or nil
			-- Вторую страницу запрашиваем только если нужен фильтр по онлайну и на 1-й странице мало совпадений
			if pageIdx == 1 and (not cursor or minP <= 0 or matchedCount >= 8 or lowestPlayingOnPage < minP) then
				break
			end
		end

		table.sort(all, function(a, b)
			if a.score ~= b.score then return a.score < b.score end
			return a.ping < b.ping
		end)
		State.allServers = all
		local filtered = NetOpt.filterServers(CFG.ServerMinPlayers)
		State.serverScanning = false
		if State.alive and onDone then onDone(filtered, lastErr, 0) end
	end)
end

local function prepareTeleportMemory()
	saveConfigNow(false)
	if CFG.AutoExecOnHop and Env.queueOnTeleport then
		pcall(Env.queueOnTeleport, 'loadstring(game:HttpGet("' .. SCRIPT_URL .. '"))()')
	end
end

function NetOpt.joinServer(jobId)
	if not jobId then return end
	prepareTeleportMemory()
	pcall(TeleportService.TeleportToPlaceInstance, TeleportService, game.PlaceId, jobId, LocalPlayer)
end

function NetOpt.rejoin()
	prepareTeleportMemory()
	if #Players:GetPlayers() <= 1 then
		pcall(TeleportService.Teleport, TeleportService, game.PlaceId, LocalPlayer)
	else
		pcall(TeleportService.TeleportToPlaceInstance, TeleportService, game.PlaceId, game.JobId, LocalPlayer)
	end
end

-- ============================================================================
-- Обратимый пакетный оптимизатор графики (Ленивые события = 0 нагрузки в простое)
-- ============================================================================
local Boost = {}
local Orig = (type(Env.memRoot) == "table" and type(Env.memRoot.UnicraseFPS_OrigGfx) == "table")
	and Env.memRoot.UnicraseFPS_OrigGfx
	or {
		lighting = nil,
		terrain = nil,
		quality = nil,
		postFx = setmetatable({}, {__mode = "k"}),
		atmo = setmetatable({}, {__mode = "k"}),
		parts = setmetatable({}, {__mode = "k"}),
		accParts = setmetatable({}, {__mode = "k"}),
		decals = setmetatable({}, {__mode = "k"}),
		fx = setmetatable({}, {__mode = "k"}),
		lights = setmetatable({}, {__mode = "k"}),
	}
if type(Env.memRoot) == "table" then
	pcall(function() Env.memRoot.UnicraseFPS_OrigGfx = Orig end)
end

local pendingQueue = {}
local pendingHead = 1
local pendingTail = 0
local queueHbConn = nil
local wsAddedConn = nil
local lightAddedConn = nil
local onScanStatusChanged = nil
local cachedLocalChar = LocalPlayer.Character

local function setHidden(inst, prop, val)
	if Env.sethiddenproperty then
		if pcall(Env.sethiddenproperty, inst, prop, val) then return true end
	end
	return pcall(function() inst[prop] = val end)
end

local function getHidden(inst, prop)
	if Env.gethiddenproperty then
		local ok, v = pcall(Env.gethiddenproperty, inst, prop)
		if ok then return v end
	end
	local ok, v = pcall(function() return inst[prop] end)
	return ok and v or nil
end

local function captureGlobals()
	if not Orig.lighting then
		Orig.lighting = {
			GlobalShadows = Lighting.GlobalShadows,
			ShadowSoftness = Lighting.ShadowSoftness,
			EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
			EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
			Technology = getHidden(Lighting, "Technology"),
		}
	end
	local terr = workspace:FindFirstChildOfClass("Terrain")
	if terr and not Orig.terrain then
		Orig.terrain = {
			WaterWaveSize = terr.WaterWaveSize,
			WaterWaveSpeed = terr.WaterWaveSpeed,
			WaterReflectance = terr.WaterReflectance,
			WaterTransparency = terr.WaterTransparency,
			Decoration = getHidden(terr, "Decoration"),
		}
	end
	if Env.rendering and Orig.quality == nil then
		local ok, q = pcall(function() return Env.rendering.QualityLevel end)
		if ok then Orig.quality = q end
	end
end

-- O(1) таблица классов вместо 15 последовательных C++ вызовов :IsA() на каждый объект
Boost.CLASS_KIND = {
	Part = 1, MeshPart = 1, WedgePart = 1, CornerWedgePart = 1,
	TrussPart = 1, UnionOperation = 1, VehicleSeat = 1, Seat = 1, SpawnLocation = 1,
	ParticleEmitter = 2, Trail = 2, Beam = 2, Fire = 2, Smoke = 2, Sparkles = 2,
	Decal = 3, Texture = 3,
	PointLight = 4, SpotLight = 4, SurfaceLight = 4,
	BloomEffect = 5, BlurEffect = 5, ColorCorrectionEffect = 5,
	DepthOfFieldEffect = 5, SunRaysEffect = 5, Clouds = 5,
	Atmosphere = 6,
}

-- Быстрая проверка O(1) вместо подъёма по всей иерархии карты
local function isOtherPlayerAccessoryPart(inst)
	local p1 = inst.Parent
	if not p1 then return false end
	local acc = p1.ClassName == "Accessory" and p1 or (p1.Parent and p1.Parent.ClassName == "Accessory" and p1.Parent) or nil
	if not acc then return false end
	local char = acc.Parent
	if not char or char == cachedLocalChar then return false end
	return Players:GetPlayerFromCharacter(char) ~= nil
end

local function processInstance(inst)
	if not inst or not inst.Parent then return false end
	local kind = Boost.CLASS_KIND[inst.ClassName]
	if not kind then return false end

	if kind == 1 then
		local changed = false
		if CFG.HideAccessories and isOtherPlayerAccessoryPart(inst) then
			if Orig.accParts[inst] == nil then
				Orig.accParts[inst] = inst.LocalTransparencyModifier
			end
			if inst.LocalTransparencyModifier ~= 1 then
				inst.LocalTransparencyModifier = 1
			end
			changed = true
		elseif Orig.accParts[inst] ~= nil then
			inst.LocalTransparencyModifier = Orig.accParts[inst]
			Orig.accParts[inst] = nil
			changed = true
		end

		if CFG.NoShadows or CFG.SimpleMaterials then
			local o = Orig.parts[inst]
			local needShadow = CFG.NoShadows and inst.CastShadow
			local needMat = CFG.SimpleMaterials and (inst.Material ~= Enum.Material.SmoothPlastic or inst.Reflectance ~= 0)
			if not o and not needShadow and not needMat then
				return changed
			end
			if not o then
				o = {cs = inst.CastShadow, mat = inst.Material, ref = inst.Reflectance}
				Orig.parts[inst] = o
			end
			if CFG.NoShadows then
				if inst.CastShadow then inst.CastShadow = false end
			elseif inst.CastShadow ~= o.cs then
				inst.CastShadow = o.cs
			end
			if CFG.SimpleMaterials then
				if inst.Material ~= Enum.Material.SmoothPlastic then inst.Material = Enum.Material.SmoothPlastic end
				if inst.Reflectance ~= 0 then inst.Reflectance = 0 end
			else
				if inst.Material ~= o.mat then inst.Material = o.mat end
				if inst.Reflectance ~= o.ref then inst.Reflectance = o.ref end
			end
			return true
		elseif Orig.parts[inst] then
			local o = Orig.parts[inst]
			inst.CastShadow = o.cs
			inst.Material = o.mat
			inst.Reflectance = o.ref
			Orig.parts[inst] = nil
			return true
		end
		return changed
	end

	if kind == 2 then
		if CFG.NoParticles then
			if Orig.fx[inst] == nil then Orig.fx[inst] = inst.Enabled end
			if inst.Enabled then inst.Enabled = false end
			return true
		elseif Orig.fx[inst] ~= nil then
			inst.Enabled = Orig.fx[inst]
			Orig.fx[inst] = nil
			return true
		end
		return false
	end

	if kind == 3 then
		if CFG.NoTextures then
			if Orig.decals[inst] == nil then Orig.decals[inst] = inst.Transparency end
			if inst.Transparency ~= 1 then inst.Transparency = 1 end
			return true
		elseif Orig.decals[inst] ~= nil then
			inst.Transparency = Orig.decals[inst]
			Orig.decals[inst] = nil
			return true
		end
		return false
	end

	if kind == 4 then
		if CFG.NoDynamicLights then
			if Orig.lights[inst] == nil then Orig.lights[inst] = inst.Enabled end
			if inst.Enabled then inst.Enabled = false end
			return true
		elseif Orig.lights[inst] ~= nil then
			inst.Enabled = Orig.lights[inst]
			Orig.lights[inst] = nil
			return true
		end
		return false
	end

	if kind == 5 then
		if CFG.NoPostFx then
			if Orig.postFx[inst] == nil then Orig.postFx[inst] = inst.Enabled end
			if inst.Enabled then inst.Enabled = false end
			return true
		elseif Orig.postFx[inst] ~= nil then
			inst.Enabled = Orig.postFx[inst]
			Orig.postFx[inst] = nil
			return true
		end
		return false
	end

	if kind == 6 then
		if CFG.NoPostFx then
			if not Orig.atmo[inst] then
				Orig.atmo[inst] = {Density = inst.Density, Glare = inst.Glare, Haze = inst.Haze}
			end
			inst.Density = 0
			inst.Glare = 0
			inst.Haze = 0
			return true
		elseif Orig.atmo[inst] then
			local o = Orig.atmo[inst]
			inst.Density = o.Density
			inst.Glare = o.Glare
			inst.Haze = o.Haze
			Orig.atmo[inst] = nil
			return true
		end
		return false
	end

	return false
end

local function drainPendingQueue()
	if not State.alive or pendingHead > pendingTail then
		if queueHbConn then
			queueHbConn:Disconnect()
			queueHbConn = nil
		end
		pendingHead, pendingTail = 1, 0
		return
	end
	cachedLocalChar = LocalPlayer.Character
	local eff = Unlocker.effectiveTarget()
	local budget = (eff == 0 or eff >= 90) and 0.0009 or 0.0015
	local t0 = os.clock()
	local count = 0
	while pendingHead <= pendingTail and count < 40 do
		local inst = pendingQueue[pendingHead]
		pendingQueue[pendingHead] = nil
		pendingHead += 1
		if inst and inst.Parent then pcall(processInstance, inst) end
		count += 1
		if (count % 8 == 0) and (os.clock() - t0 > budget) then break end
	end
	if pendingHead > pendingTail then
		pendingHead, pendingTail = 1, 0
		if queueHbConn then
			queueHbConn:Disconnect()
			queueHbConn = nil
		end
	end
end

local function isRelevantSpawn(inst)
	local kind = Boost.CLASS_KIND[inst.ClassName]
	if not kind then return false end
	if kind == 1 then return CFG.NoShadows or CFG.SimpleMaterials or CFG.HideAccessories end
	if kind == 2 then return CFG.NoParticles end
	if kind == 3 then return CFG.NoTextures end
	if kind == 4 then return CFG.NoDynamicLights end
	return false
end

function Boost.syncWatchers()
	local needWs = State.alive and CFG.WatchNewObjects and (
		CFG.NoShadows or CFG.NoParticles or CFG.SimpleMaterials
		or CFG.NoTextures or CFG.HideAccessories or CFG.NoDynamicLights
	)
	if needWs and not wsAddedConn then
		wsAddedConn = workspace.DescendantAdded:Connect(function(inst)
			if not State.alive or not isRelevantSpawn(inst) then return end
			if (pendingTail - pendingHead) > 3000 then return end
			pendingTail += 1
			pendingQueue[pendingTail] = inst
			if not queueHbConn then
				queueHbConn = RunService.Heartbeat:Connect(drainPendingQueue)
			end
		end)
	elseif not needWs and wsAddedConn then
		wsAddedConn:Disconnect()
		wsAddedConn = nil
	end

	local needLight = State.alive and CFG.NoPostFx
	if needLight and not lightAddedConn then
		lightAddedConn = Lighting.DescendantAdded:Connect(function(inst)
			if not State.alive or not CFG.NoPostFx then return end
			if inst:IsA("PostEffect") or inst:IsA("Atmosphere") or inst:IsA("Clouds") then
				task.defer(function()
					if State.alive and CFG.NoPostFx then pcall(processInstance, inst) end
				end)
			end
		end)
	elseif not needLight and lightAddedConn then
		lightAddedConn:Disconnect()
		lightAddedConn = nil
	end
end

function Boost.applyGlobals()
	captureGlobals()

	local gCount = 0
	if CFG.NoShadows then
		if FFlagMgr.set("FIntRenderShadowIntensity", "0") then gCount += 1 end
	else
		FFlagMgr.reset("FIntRenderShadowIntensity")
	end
	if CFG.NoPostFx then
		if FFlagMgr.set("FFlagDisablePostFx", "True") then gCount += 1 end
	else
		FFlagMgr.reset("FFlagDisablePostFx")
	end
	if CFG.NoGrassWater then
		if FFlagMgr.set("FFlagGlobalWindRendering", "False") then gCount += 1 end
		if FFlagMgr.set("FIntFRMMinGrassDistance", "0") then gCount += 1 end
		if FFlagMgr.set("FIntFRMMaxGrassDistance", "0") then gCount += 1 end
		if FFlagMgr.set("FIntRenderGrassDetailStrands", "0") then gCount += 1 end
	else
		FFlagMgr.reset("FFlagGlobalWindRendering")
		FFlagMgr.reset("FIntFRMMinGrassDistance")
		FFlagMgr.reset("FIntFRMMaxGrassDistance")
		FFlagMgr.reset("FIntRenderGrassDetailStrands")
	end
	if CFG.NoTextures then
		if FFlagMgr.set("DFFlagTextureQualityOverrideEnabled", "True") then gCount += 1 end
		if FFlagMgr.set("DFIntTextureQualityOverride", "0") then gCount += 1 end
	else
		FFlagMgr.reset("DFFlagTextureQualityOverrideEnabled")
		FFlagMgr.reset("DFIntTextureQualityOverride")
	end
	if CFG.NoMsaa then
		if FFlagMgr.set("FIntDebugForceMSAASamples", "1") then gCount += 1 end
	else
		FFlagMgr.reset("FIntDebugForceMSAASamples")
	end

	-- Обратимые мобильные FFlags против микрофризов (композитор текстур, LOD Union, сетка света, атлас Terrain, FIB3)
	if CFG.AntiFreezeFlags then
		if FFlagMgr.set("DFIntTextureCompositorActiveJobs", "1") then gCount += 1 end
		if FFlagMgr.set("FFlagDebugForceFutureIsBrightPhase3", "False") then gCount += 1 end
		if FFlagMgr.set("DFIntCSGLevelOfDetailSwitchingDistance", "0") then gCount += 1 end
		if FFlagMgr.set("DFIntCSGLevelOfDetailSwitchingDistanceL12", "0") then gCount += 1 end
		if FFlagMgr.set("FIntRenderLocalLightUpdatesMax", "1") then gCount += 1 end
		if FFlagMgr.set("FIntRenderLocalLightUpdatesMin", "1") then gCount += 1 end
		if FFlagMgr.set("FIntTerrainOTAMaxTextureSize", "256") then gCount += 1 end
		if FFlagMgr.set("FFlagRenderNoLowFrmBloom", "True") then gCount += 1 end
	else
		FFlagMgr.reset("DFIntTextureCompositorActiveJobs")
		FFlagMgr.reset("FFlagDebugForceFutureIsBrightPhase3")
		FFlagMgr.reset("DFIntCSGLevelOfDetailSwitchingDistance")
		FFlagMgr.reset("DFIntCSGLevelOfDetailSwitchingDistanceL12")
		FFlagMgr.reset("FIntRenderLocalLightUpdatesMax")
		FFlagMgr.reset("FIntRenderLocalLightUpdatesMin")
		FFlagMgr.reset("FIntTerrainOTAMaxTextureSize")
		FFlagMgr.reset("FFlagRenderNoLowFrmBloom")
	end

	-- Разделено с LowRenderQuality: FRM override срабатывает ТОЛЬКО когда пользователь выбрал конкретный уровень FRM (L1..L5)
	local targetFrm = CFG.FrmLevel
	if targetFrm > 0 then
		if FFlagMgr.set("DFIntDebugFRMQualityLevelOverride", tostring(targetFrm)) then gCount += 1 end
	else
		FFlagMgr.reset("DFIntDebugFRMQualityLevelOverride")
	end
	State.activeGfxFlags = gCount

	if Orig.lighting then
		pcall(function()
			if CFG.NoShadows then
				Lighting.GlobalShadows = false
				Lighting.ShadowSoftness = 0
			else
				Lighting.GlobalShadows = Orig.lighting.GlobalShadows
				Lighting.ShadowSoftness = Orig.lighting.ShadowSoftness
			end
			if CFG.LowLighting then
				Lighting.EnvironmentDiffuseScale = 0
				Lighting.EnvironmentSpecularScale = 0
				setHidden(Lighting, "Technology", Enum.Technology.Voxel)
			else
				Lighting.EnvironmentDiffuseScale = Orig.lighting.EnvironmentDiffuseScale
				Lighting.EnvironmentSpecularScale = Orig.lighting.EnvironmentSpecularScale
				if Orig.lighting.Technology ~= nil then
					setHidden(Lighting, "Technology", Orig.lighting.Technology)
				end
			end
		end)
	end

	for _, d in ipairs(Lighting:GetDescendants()) do
		if d:IsA("PostEffect") or d:IsA("Atmosphere") or d:IsA("Clouds") then
			pcall(processInstance, d)
		end
	end
	local cam = workspace.CurrentCamera
	if cam then
		for _, d in ipairs(cam:GetDescendants()) do
			if d:IsA("PostEffect") then pcall(processInstance, d) end
		end
	end

	local terr = workspace:FindFirstChildOfClass("Terrain")
	if terr and Orig.terrain then
		pcall(function()
			if CFG.NoGrassWater then
				terr.WaterWaveSize = 0
				terr.WaterWaveSpeed = 0
				terr.WaterReflectance = 0
				terr.WaterTransparency = 0
				setHidden(terr, "Decoration", false)
			else
				terr.WaterWaveSize = Orig.terrain.WaterWaveSize
				terr.WaterWaveSpeed = Orig.terrain.WaterWaveSpeed
				terr.WaterReflectance = Orig.terrain.WaterReflectance
				terr.WaterTransparency = Orig.terrain.WaterTransparency
				if Orig.terrain.Decoration ~= nil then
					setHidden(terr, "Decoration", Orig.terrain.Decoration)
				end
			end
		end)
		for _, d in ipairs(terr:GetChildren()) do
			if d:IsA("Clouds") then pcall(processInstance, d) end
		end
	end

	if Env.rendering and Orig.quality ~= nil then
		pcall(function()
			Env.rendering.QualityLevel = CFG.LowRenderQuality and Enum.QualityLevel.Level01 or Orig.quality
		end)
	end

	Boost.syncWatchers()
end

function Boost.applyAll()
	Boost.applyGlobals()

	local needWorkspaceScan = CFG.NoShadows or CFG.NoParticles or CFG.SimpleMaterials
		or CFG.NoTextures or CFG.HideAccessories or CFG.NoDynamicLights
		or next(Orig.parts) ~= nil or next(Orig.accParts) ~= nil
		or next(Orig.fx) ~= nil or next(Orig.decals) ~= nil or next(Orig.lights) ~= nil

	State.scanGen += 1
	local myGen = State.scanGen

	if not needWorkspaceScan then
		State.scanning = false
		State.scanProgress = 100
		State.processedCount = 0
		if onScanStatusChanged then onScanStatusChanged() end
		return
	end

	State.scanning = true
	State.scanProgress = 0
	if onScanStatusChanged then onScanStatusChanged() end

	task.spawn(function()
		-- Инкрементальный обход дерева без синхронного workspace:GetDescendants() (убирает фриз 40-180мс на больших картах)
		local stack = workspace:GetChildren()
		local top = #stack
		local visited = 0
		local discovered = top
		local touched = 0
		local lastNotify = 0

		while top > 0 do
			if not State.alive or State.scanGen ~= myGen then return end
			cachedLocalChar = LocalPlayer.Character
			local eff = Unlocker.effectiveTarget()
			local budget = (eff == 0 or eff >= 90) and 0.0011 or 0.0018
			local t0 = os.clock()
			local steps = 0

			while top > 0 and steps < 180 do
				local inst = stack[top]
				stack[top] = nil
				top -= 1
				visited += 1
				if inst and inst.Parent then
					local kind = Boost.CLASS_KIND[inst.ClassName]
					if kind then
						local ok, changed = pcall(processInstance, inst)
						if ok and changed then touched += 1 end
					end
					local children = inst:GetChildren()
					local nc = #children
					if nc > 0 then
						discovered += nc
						for c = 1, nc do
							top += 1
							stack[top] = children[c]
						end
					end
				end
				steps += 1
				if (steps % 20 == 0) and (os.clock() - t0 > budget) then break end
			end

			State.scanProgress = math.min(99, discovered > 0 and math.floor(visited * 100 / discovered) or 99)
			local now = os.clock()
			if onScanStatusChanged and (now - lastNotify > 0.22) then
				lastNotify = now
				onScanStatusChanged()
			end
			RunService.Heartbeat:Wait()
		end

		if State.alive and State.scanGen == myGen then
			State.scanning = false
			State.scanProgress = 100
			State.processedCount = touched
			if onScanStatusChanged then onScanStatusChanged() end
		end
	end)
end

local function restorePart(part, o)
	part.CastShadow = o.cs
	part.Material = o.mat
	part.Reflectance = o.ref
end
local function setProp(inst, prop, val)
	inst[prop] = val
end
local function restoreAtmo(at, o)
	at.Density = o.Density
	at.Glare = o.Glare
	at.Haze = o.Haze
end

function Boost.restoreAll()
	State.scanGen += 1
	State.scanning = false
	if queueHbConn then queueHbConn:Disconnect(); queueHbConn = nil end
	if wsAddedConn then wsAddedConn:Disconnect(); wsAddedConn = nil end
	if lightAddedConn then lightAddedConn:Disconnect(); lightAddedConn = nil end
	table.clear(pendingQueue)
	pendingHead, pendingTail = 1, 0

	CFG.FrmLevel = 0
	CFG.NoShadows = false
	CFG.NoPostFx = false
	CFG.LowLighting = false
	CFG.NoGrassWater = false
	CFG.NoParticles = false
	CFG.SimpleMaterials = false
	CFG.NoTextures = false
	CFG.HideAccessories = false
	CFG.NoDynamicLights = false
	CFG.LowRenderQuality = false
	CFG.NoMsaa = false
	CFG.AntiFreezeFlags = false

	Boost.applyGlobals()

	for part, o in pairs(Orig.parts) do
		if part and part.Parent then pcall(restorePart, part, o) end
	end
	table.clear(Orig.parts)
	for part, m in pairs(Orig.accParts) do
		if part and part.Parent then pcall(setProp, part, "LocalTransparencyModifier", m) end
	end
	table.clear(Orig.accParts)
	for dec, t in pairs(Orig.decals) do
		if dec and dec.Parent then pcall(setProp, dec, "Transparency", t) end
	end
	table.clear(Orig.decals)
	for fx, en in pairs(Orig.fx) do
		if fx and fx.Parent then pcall(setProp, fx, "Enabled", en) end
	end
	table.clear(Orig.fx)
	for lt, en in pairs(Orig.lights) do
		if lt and lt.Parent then pcall(setProp, lt, "Enabled", en) end
	end
	table.clear(Orig.lights)
	for fx, en in pairs(Orig.postFx) do
		if fx and fx.Parent then pcall(setProp, fx, "Enabled", en) end
	end
	table.clear(Orig.postFx)
	for at, o in pairs(Orig.atmo) do
		if at and at.Parent then pcall(restoreAtmo, at, o) end
	end
	table.clear(Orig.atmo)
	Orig.lighting = nil
	Orig.terrain = nil
	Orig.quality = nil
	if type(Env.memRoot) == "table" then
		pcall(function()
			Env.memRoot.UnicraseFPS_OrigGfx = nil
			Env.memRoot.UnicraseFPS_OrigReplLag = nil
		end)
	end
end

local PRESETS = {
	off = {
		FrmLevel = 0, NoShadows = false, NoPostFx = false, LowLighting = false,
		NoGrassWater = false, NoParticles = false, SimpleMaterials = false,
		NoTextures = false, HideAccessories = false, NoDynamicLights = false,
		LowRenderQuality = false, NoMsaa = false, AntiFreezeFlags = false,
	},
	balanced = {
		FrmLevel = 0, NoShadows = true, NoPostFx = true, LowLighting = true,
		NoGrassWater = true, NoParticles = false, SimpleMaterials = false,
		NoTextures = false, HideAccessories = false, NoDynamicLights = false,
		LowRenderQuality = true, NoMsaa = true, AntiFreezeFlags = true,
	},
	ultra = {
		FrmLevel = 1, NoShadows = true, NoPostFx = true, LowLighting = true,
		NoGrassWater = true, NoParticles = true, SimpleMaterials = true,
		NoTextures = false, HideAccessories = true, NoDynamicLights = false,
		LowRenderQuality = true, NoMsaa = true, AntiFreezeFlags = true,
	},
	potato = {
		FrmLevel = 1, NoShadows = true, NoPostFx = true, LowLighting = true,
		NoGrassWater = true, NoParticles = true, SimpleMaterials = true,
		NoTextures = true, HideAccessories = true, NoDynamicLights = true,
		LowRenderQuality = true, NoMsaa = true, AntiFreezeFlags = true,
	},
}

function Boost.applyPreset(name)
	local p = PRESETS[name]
	if not p then return end
	CFG.Preset = name
	for k, v in pairs(p) do CFG[k] = v end
	saveConfig()
	Boost.applyAll()
end

-- ============================================================================
-- Точная 100% реальная телеметрия (Zero-Alloc в RenderStepped) + A/B Бенчмарк
-- ============================================================================
local BUF_SIZE = 600
local MIN_LOW1_SAMPLES = 100
local GRAPH_POINTS = 36

local Metrics = {
	ring = table.create(BUF_SIZE, 0),
	sortBuf = table.create(BUF_SIZE),
	ringIdx = 0,
	ringFilled = 0,

	fpsHist = table.create(GRAPH_POINTS, 0),
	pingHist = table.create(GRAPH_POINTS, 0),
	histIdx = 0,
	fpsHistFilled = 0,
	pingHistFilled = 0,

	curFps = nil,
	avgFps = nil,
	low1Fps = nil,
	p99Ms = nil,
	minFps = nil,
	maxFps = nil,
	frameMs = nil,
	frameStdMs = 0,
	stutters = 0,

	-- Реальная задержка ТОЛЬКО от InputBegan до ближайшего RenderStepped (мс)
	pendingInputClock = nil,
	inputToFrameMs = nil,
	lastInputAt = 0,

	-- Сеть (полностью отделена от FPS и FrameTime; nil если API недоступен)
	pingMs = nil,
	prevPing = nil,
	jitterMs = 0,
	pingSpikes = 0,
	minPing = nil,
	maxPing = nil,
	recvKbps = nil,
	sendKbps = nil,

	-- Память и Heartbeat (реальные API Stats)
	ramMb = nil,
	lastRamAt = 0,
	hbMs = nil,
}

local Bench = {
	active = false,
	slot = nil,
	endClock = 0,
	frames = 0,
	sumDt = 0,
	sumDtSq = 0,
	minDt = 10,
	maxDt = 0,
	dts = table.create(4000),
	dtsCount = 0,
	stutters = 0,
	pingSum = 0,
	pingCount = 0,
	maxRam = 0,
	runA = MemData.benchA,
	runB = nil,
	onUpdate = nil,
}

local function getPingItemVal()
	return Env.dataPingItem:GetValue()
end
local function getNetPingFallback()
	return LocalPlayer:GetNetworkPing() * 1000
end
local function getTotalMemMb()
	return Stats:GetTotalMemoryUsageMb()
end
local function getHbTimeMs()
	return Stats.HeartbeatTimeMs
end

local function readPingMs()
	if Env.dataPingItem then
		local ok, v = pcall(getPingItemVal)
		if ok and type(v) == "number" and v >= 0 and v < 60000 then return v end
	end
	local ok2, np = pcall(getNetPingFallback)
	if ok2 and type(np) == "number" and np >= 0 and np < 60000 then return np end
	return nil
end

local function readNetTraffic()
	local r, s = Stats.DataReceiveKbps, Stats.DataSendKbps
	return (type(r) == "number" and r >= 0 and r or nil), (type(s) == "number" and s >= 0 and s or nil)
end

-- Лёгкая отметка времени начала касания (НЕ InputChanged — 0 нагрузки при движении камеры!)
bind(UserInputService.InputBegan, function(input)
	if input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Keyboard then
		Metrics.pendingInputClock = os.clock()
	end
end)

-- Сбор реального dt каждый кадр: минимум операций, 0 аллокаций, без сокрытия реальных фризов (до 5с)
bind(RunService.RenderStepped, function(dt)
	if not State.alive then return end
	local now = os.clock()
	if Metrics.pendingInputClock ~= nil then
		local lat = (now - Metrics.pendingInputClock) * 1000
		Metrics.pendingInputClock = nil
		if lat >= 0 and lat < 250 then
			Metrics.inputToFrameMs = Metrics.inputToFrameMs and (Metrics.inputToFrameMs * 0.7 + lat * 0.3) or lat
			Metrics.lastInputAt = now
		end
	end
	if dt <= 0.0001 or dt > 5.0 then return end
	if now < State.ignoreSpikeUntil and dt > 0.25 then return end

	local idx = (Metrics.ringIdx % BUF_SIZE) + 1
	Metrics.ring[idx] = dt
	Metrics.ringIdx = idx
	if Metrics.ringFilled < BUF_SIZE then Metrics.ringFilled += 1 end

	if Bench.active then
		local f = Bench.frames + 1
		Bench.frames = f
		if f <= 4000 then
			Bench.dts[f] = dt
			Bench.dtsCount = f
		end
		Bench.sumDt += dt
		Bench.sumDtSq += dt * dt
		if dt < Bench.minDt then Bench.minDt = dt end
		if dt > Bench.maxDt then Bench.maxDt = dt end
		if dt > 0.025 then Bench.stutters += 1 end
	end
end)

function Bench.start(slot)
	if Bench.active then return end
	Bench.active = true
	Bench.slot = slot
	Bench.endClock = os.clock() + 10.0
	Bench.frames, Bench.sumDt, Bench.sumDtSq = 0, 0, 0
	Bench.minDt, Bench.maxDt = 10, 0
	Bench.dtsCount = 0
	table.clear(Bench.dts)
	Bench.stutters, Bench.pingSum, Bench.pingCount, Bench.maxRam = 0, 0, 0, 0
	if Bench.onUpdate then Bench.onUpdate() end
end

local function finishBench()
	Bench.active = false
	local n = math.max(Bench.frames, 1)
	local avgDt = Bench.sumDt / n
	local var = math.max(0, (Bench.sumDtSq / n) - avgDt * avgDt)

	-- Точный статистический 1% Low и P99 по отсортированным реальным кадрам (0 приближений)
	local count = math.min(Bench.dtsCount, #Bench.dts)
	local lowDt = avgDt
	local p99Ms = avgDt * 1000
	if count > 0 then
		table.sort(Bench.dts)
		local k = math.max(1, math.ceil(count * 0.01))
		local sumWorst = 0
		for i = count - k + 1, count do
			sumWorst += Bench.dts[i]
		end
		lowDt = sumWorst / k
		p99Ms = Bench.dts[math.max(1, math.min(count, math.ceil(count * 0.99)))] * 1000
	end
	table.clear(Bench.dts)
	Bench.dtsCount = 0

	local res = {
		avgFps = 1 / math.max(avgDt, 1e-4),
		minFps = 1 / math.max(Bench.maxDt, 1e-4),
		maxFps = 1 / math.max(Bench.minDt, 1e-4),
		low1Fps = math.min(1 / math.max(avgDt, 1e-4), 1 / math.max(lowDt, 1e-4)),
		avgMs = avgDt * 1000,
		stdMs = math.sqrt(var) * 1000,
		p99Ms = p99Ms,
		stutters = Bench.stutters,
		avgPing = Bench.pingCount > 0 and (Bench.pingSum / Bench.pingCount) or 0,
		maxRam = Bench.maxRam,
	}
	if Bench.slot == "A" then
		Bench.runA = res
		MemData.benchA = res
		saveConfig()
	else
		Bench.runB = res
	end
	if Bench.onUpdate then Bench.onUpdate(res) end
end

local function recomputeMetrics()
	local nowClock = os.clock()
	if Metrics.inputToFrameMs ~= nil and (nowClock - Metrics.lastInputAt) > 15.0 then
		Metrics.inputToFrameMs = nil
	end

	local n = Metrics.ringFilled
	if n >= 3 then
		-- Текущий FPS (короткое окно ~0.25с реальных кадров)
		local sShort, cShort = 0, 0
		local idx = Metrics.ringIdx
		for _ = 1, n do
			local d = Metrics.ring[idx]
			sShort += d
			cShort += 1
			if sShort >= 0.25 and cShort >= 6 then break end
			idx -= 1
			if idx < 1 then idx = BUF_SIZE end
		end
		local shortDt = sShort / math.max(cShort, 1)
		Metrics.curFps = 1 / math.max(shortDt, 1e-4)

		-- Полный расчёт окна (600 кадров = ~5с при 120 FPS) запускаем только когда нужен меню/стабилизатору/бенчмарку
		local needFull = State.menuOpen or Bench.active or CFG.SmoothPacing or CFG.AdaptiveBoost or CFG.HudExtra
		if needFull then
			local sumAll, sumSq = 0, 0
			for i = 1, n do
				local d = Metrics.ring[i]
				sumAll += d
				sumSq += d * d
			end
			local avgDt = sumAll / n
			local var = math.max(0, (sumSq / n) - avgDt * avgDt)
			local stut = 0
			local stutThresh = math.max(avgDt * 2.0, 0.025)
			for i = 1, n do
				if Metrics.ring[i] > stutThresh then stut += 1 end
			end
			Metrics.avgFps = 1 / math.max(avgDt, 1e-4)
			Metrics.frameMs = avgDt * 1000
			Metrics.frameStdMs = math.sqrt(var) * 1000
			Metrics.stutters = stut

			-- Математически точный 1% Low по полному распределению времён кадра (единая формула с A/B Бенчмарком).
			-- Считается только при n >= 100 (не путается с Min FPS!) и только когда открыт экран FPS.
			if n >= MIN_LOW1_SAMPLES and State.menuOpen and State.activeTab == "fps" then
				local sb = Metrics.sortBuf
				for i = 1, n do sb[i] = Metrics.ring[i] end
				table.sort(sb)
				local k = math.max(1, math.ceil(n * 0.01))
				local sumWorst = 0
				for i = n - k + 1, n do
					sumWorst += sb[i]
				end
				local lowDt = sumWorst / k
				Metrics.low1Fps = math.min(Metrics.avgFps, 1 / math.max(lowDt, 1e-4))
				Metrics.p99Ms = sb[math.max(1, math.min(n, math.ceil(n * 0.99)))] * 1000
			elseif n < MIN_LOW1_SAMPLES then
				Metrics.low1Fps = nil
				Metrics.p99Ms = nil
			end
		else
			Metrics.avgFps = Metrics.curFps
			Metrics.frameMs = shortDt * 1000
		end
	end

	local pg = readPingMs()
	if pg ~= nil then
		if Metrics.prevPing ~= nil then
			local diff = math.abs(pg - Metrics.prevPing)
			Metrics.jitterMs = Metrics.jitterMs + (diff - Metrics.jitterMs) * 0.25
			if (pg - Metrics.prevPing) > 30 then
				Metrics.pingSpikes += 1
			end
		end
		Metrics.prevPing = pg
	end
	Metrics.pingMs = pg

	if State.menuOpen and State.activeTab == "net" then
		local okT, r, s = pcall(readNetTraffic)
		if okT then Metrics.recvKbps, Metrics.sendKbps = r, s end
	end

	if (State.menuOpen or State.afk3dOff or Bench.active) and (Metrics.ramMb == nil or (nowClock - Metrics.lastRamAt) >= 2.0) then
		Metrics.lastRamAt = nowClock
		local okM, mb = pcall(getTotalMemMb)
		if okM and type(mb) == "number" and mb > 0 then Metrics.ramMb = mb end
	end

	if Env.hasHbTime and State.menuOpen and State.activeTab == "fps" then
		local okH, hb = pcall(getHbTimeMs)
		if okH and type(hb) == "number" and hb >= 0 then Metrics.hbMs = hb end
	end

	if Bench.active then
		if pg ~= nil and pg > 0 then
			Bench.pingSum += pg
			Bench.pingCount += 1
		end
		if Metrics.ramMb and Metrics.ramMb > Bench.maxRam then Bench.maxRam = Metrics.ramMb end
		if os.clock() >= Bench.endClock then
			finishBench()
		elseif Bench.onUpdate then
			Bench.onUpdate()
		end
	end

	local hIdx = (Metrics.histIdx % GRAPH_POINTS) + 1
	Metrics.histIdx = hIdx
	if Metrics.curFps ~= nil then
		Metrics.fpsHist[hIdx] = Metrics.curFps
		if Metrics.fpsHistFilled < GRAPH_POINTS then Metrics.fpsHistFilled += 1 end
	else
		Metrics.fpsHist[hIdx] = 0
	end
	if pg ~= nil then
		Metrics.pingHist[hIdx] = pg
		if Metrics.pingHistFilled < GRAPH_POINTS then Metrics.pingHistFilled += 1 end
	else
		Metrics.pingHist[hIdx] = 0
	end

	local mnF, mxF = 99999, 0
	local hasF = false
	for i = 1, GRAPH_POINTS do
		local vf = Metrics.fpsHist[i]
		if vf > 0 then
			hasF = true
			if vf < mnF then mnF = vf end
			if vf > mxF then mxF = vf end
		end
	end
	if hasF then
		Metrics.minFps, Metrics.maxFps = mnF, mxF
	else
		Metrics.minFps, Metrics.maxFps = nil, nil
	end

	local mnP, mxP = 99999, 0
	local hasP = false
	for i = 1, GRAPH_POINTS do
		local vp = Metrics.pingHist[i]
		if vp > 0 then
			hasP = true
			if vp < mnP then mnP = vp end
			if vp > mxP then mxP = vp end
		end
	end
	if hasP then
		Metrics.minPing, Metrics.maxPing = mnP, mxP
	else
		Metrics.minPing, Metrics.maxPing = pg, pg
	end
end

-- ============================================================================
-- Палитра Enkaisy (поддержка _G.UnicraseFPS_MainTheme + автономный Dark fallback)
-- ============================================================================
local C = {
	-- Автономный fallback в стиле основного меню Enkaisy (THEMES.Dark)
	Bg = Color3.fromRGB(14, 14, 16),
	Side = Color3.fromRGB(12, 12, 14),
	Card = Color3.fromRGB(25, 25, 28),
	CardAlt = Color3.fromRGB(30, 30, 34),
	Sel = Color3.fromRGB(36, 36, 40),
	Line = Color3.fromRGB(33, 33, 37),
	Stroke = Color3.fromRGB(38, 38, 44),
	Outline = Color3.new(1, 1, 1),
	Accent = Color3.fromHSV(0, 0, 0.94),
	AccentDim = Color3.fromRGB(48, 48, 54),
	Green = Color3.fromRGB(120, 225, 155),
	Yellow = Color3.fromRGB(214, 190, 120),
	Red = Color3.fromRGB(215, 85, 85),
	Danger = Color3.fromRGB(226, 159, 159),
	DangerBg = Color3.fromRGB(70, 43, 46),
	Text = Color3.fromRGB(240, 240, 243),
	Sub = Color3.fromRGB(158, 158, 167),
	Mut = Color3.fromRGB(132, 132, 142),
	PillBg = Color3.fromRGB(12, 12, 14),
	Off = Color3.fromRGB(47, 47, 53),
	DarkText = Color3.new(0, 0, 0),
	OUT = {Idle = 0.93, Hover = 0.84, Active = 0.74, Soft = 0.95, Window = 0.88},
	CornerDelta = 0,
	HasMainTheme = false,
}

-- Применение переданной палитры основного меню Enkaisy (_G.UnicraseFPS_MainTheme)
do
	local mt = (type(_G.UnicraseFPS_MainTheme) == "table" and _G.UnicraseFPS_MainTheme)
		or (type(Env.memRoot) == "table" and type(Env.memRoot.UnicraseFPS_MainTheme) == "table" and Env.memRoot.UnicraseFPS_MainTheme)
		or nil

	local function toColor(v)
		if typeof(v) == "Color3" then return v end
		if type(v) == "table" then
			if type(v[1]) == "number" and type(v[2]) == "number" and type(v[3]) == "number" then
				return Color3.fromRGB(v[1], v[2], v[3])
			end
			if type(v.h) == "number" and type(v.s) == "number" and type(v.v) == "number" then
				return Color3.fromHSV(math.clamp(v.h, 0, 1), math.clamp(v.s, 0, 1), math.clamp(v.v, 0, 1))
			end
		end
		return nil
	end

	local function pickColor(tbl, fallback, ...)
		if not tbl then return fallback end
		local keys = {...}
		for i = 1, #keys do
			local c = toColor(tbl[keys[i]])
			if c then return c end
		end
		return fallback
	end

	local function contrastOn(bg)
		local function lin(x) return x <= 0.04045 and x / 12.92 or ((x + 0.055) / 1.055) ^ 2.4 end
		local lum = 0.2126 * lin(bg.R) + 0.7152 * lin(bg.G) + 0.0722 * lin(bg.B)
		return ((lum + 0.05) / 0.05 >= 1.05 / (lum + 0.05)) and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)
	end

	if mt then
		C.HasMainTheme = true
		C.Bg = pickColor(mt, C.Bg, "Win", "Bg", "Window")
		C.Side = pickColor(mt, C.Side, "Side", "Header", "PillBg")
		C.PillBg = pickColor(mt, C.Side, "PillBg", "Side", "Win")
		C.Card = pickColor(mt, C.Card, "Card")
		C.CardAlt = pickColor(mt, C.CardAlt, "Input", "CardAlt")
		C.Sel = pickColor(mt, C.Sel, "Sel", "Selected", "Input")
		C.Line = pickColor(mt, C.Line, "Line", "Divider", "Stroke")
		C.Off = pickColor(mt, C.Off, "Hi", "Off", "TrackOff")
		C.Text = pickColor(mt, C.Text, "W", "Text")
		C.Sub = pickColor(mt, C.Sub, "Mut", "Sub", "Muted")
		C.Mut = C.Sub:Lerp(C.Card, 0.16)
		C.Accent = pickColor(mt, C.Accent, "Acc", "Accent")
		C.DarkText = pickColor(mt, contrastOn(C.Accent), "AccTx", "DarkText", "OnAccent")
		C.AccentDim = pickColor(mt, C.Card:Lerp(C.Accent, 0.16), "AccDim", "AccentDim")
		C.Green = pickColor(mt, C.Green, "On", "Green", "Good")
		C.Yellow = pickColor(mt, C.Yellow, "Mid", "Yellow", "Warn")
		C.Red = pickColor(mt, C.Red, "Red", "Bad", "Off")
		C.Danger = pickColor(mt, C.Danger, "Danger", "Red")
		C.DangerBg = pickColor(mt, C.DangerBg, "DangerBg")
		C.Outline = pickColor(mt, C.Outline, "Outline", "Border")
		if type(mt.Corner) == "number" then
			C.CornerDelta = math.clamp(math.floor(mt.Corner + 0.5) - 8, -8, 8)
		end
	else
		C.DarkText = contrastOn(C.Accent)
		C.AccentDim = C.Card:Lerp(C.Accent, 0.14)
	end
end

local FONT_BOLD = Enum.Font.Roboto
local FONT_MED = Enum.Font.Roboto
local FONT_REG = Enum.Font.Roboto
local FONT_MONO = Enum.Font.RobotoMono

do
	local okFace, fReg = pcall(function() return Font.fromEnum(Enum.Font.Roboto) end)
	if okFace and fReg then
		local okB, fBold = pcall(Font.new, fReg.Family, Enum.FontWeight.Bold)
		local okM, fMed = pcall(Font.new, fReg.Family, Enum.FontWeight.Medium)
		C.FaceReg = fReg
		C.FaceBold = (okB and fBold) or fReg
		C.FaceMed = (okM and fMed) or fReg
	end
	FONT_BOLD = "EnkaisyBold"
	FONT_MED = "EnkaisyMed"
	FONT_REG = "EnkaisyReg"
end

local TI_FAST = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TI_MED = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local function mk(className, props, parent)
	local inst = Instance.new(className)
	if inst:IsA("GuiObject") then inst.BorderSizePixel = 0 end
	if className == "TextButton" and props.AutoButtonColor == nil then
		inst.AutoButtonColor = false
	end
	for k, v in pairs(props) do
		if k == "Font" and type(v) == "string" then
			if C.FaceReg then
				if v == FONT_BOLD then inst.FontFace = C.FaceBold
				elseif v == FONT_MED then inst.FontFace = C.FaceMed
				else inst.FontFace = C.FaceReg end
			else
				inst.Font = Enum.Font.Roboto
			end
		else
			inst[k] = v
		end
	end
	if parent then inst.Parent = parent end
	return inst
end

local function addCorner(parent, px)
	local r = math.clamp(px + C.CornerDelta, 0, px + 8)
	return mk("UICorner", {CornerRadius = UDim.new(0, r)}, parent)
end

local function addStroke(parent, col, thick, trans)
	local isOutline = (col == nil or col == C.Stroke)
	local finalCol = isOutline and C.Outline or col
	local finalTrans = trans
	if isOutline then
		if trans == nil or trans <= 0.2 then
			finalTrans = C.OUT.Window
		elseif trans <= 0.31 then
			finalTrans = C.OUT.Idle
		else
			finalTrans = C.OUT.Soft
		end
	elseif finalTrans == nil then
		finalTrans = C.OUT.Active
	end
	return mk("UIStroke", {
		Color = finalCol,
		Thickness = isOutline and 1 or (thick or 1),
		Transparency = finalTrans,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	}, parent)
end

local function tw(inst, fast, props)
	if not CFG.Animations or fast == nil then
		for k, v in pairs(props) do inst[k] = v end
		return
	end
	TweenService:Create(inst, fast and TI_FAST or TI_MED, props):Play()
end

-- Dirty-check: не перезаписывает TextLabel.Text без изменения (убирает лишний релейаут UI)
local function setTxt(lbl, text, col)
	if lbl.Text ~= text then lbl.Text = text end
	if col and lbl.TextColor3 ~= col then lbl.TextColor3 = col end
end

local function fpsColor(val)
	local ref = (CFG.Enabled and CFG.TargetFps > 0) and CFG.TargetFps or 60
	if val >= ref * 0.82 or val >= 55 then return C.Green
	elseif val >= 35 then return C.Yellow end
	return C.Red
end

local function pingColor(ms)
	if ms <= 70 then return C.Green
	elseif ms <= 130 then return C.Yellow end
	return C.Red
end

local function mountGui(g)
	local function clearDupes(parent)
		if not parent then return end
		local ok, children = pcall(parent.GetChildren, parent)
		if not ok or type(children) ~= "table" then return end
		for i = 1, #children do
			local ch = children[i]
			if ch ~= g and ch.Name == g.Name and ch:IsA("ScreenGui") then
				pcall(ch.Destroy, ch)
			end
		end
	end
	if Env.gethui then
		local ok, hui = pcall(Env.gethui)
		if ok and hui then
			clearDupes(hui)
			local okP = pcall(function() g.Parent = hui end)
			if okP and g.Parent then return end
		end
	end
	if Env.protectGui then pcall(Env.protectGui, g) end
	if CoreGui then
		clearDupes(CoreGui)
		local okCore = pcall(function() g.Parent = CoreGui end)
		if okCore and g.Parent then return end
	end
	local pg = LocalPlayer:WaitForChild("PlayerGui")
	clearDupes(pg)
	g.Parent = pg
end

local UI = {
	refreshFns = {},
	textBindings = {},
	fpsBars = {},
	fpsBarH = table.create(GRAPH_POINTS, -1),
	fpsBarCol = {},
	pingBars = {},
	pingBarH = table.create(GRAPH_POINTS, -1),
	pingBarCol = {},
	capBtns = {},
	minPlayerBtns = {},
	presetBtns = {},
	frmBtns = {},
	scaleBtns = {},
	hintBtns = {},
	slotDescLbls = {},
	pages = {},
	tabBtns = {},
	unloadArmed = false,
	resetArmed = false,
	toastSeq = 0,
	activeHintKey = nil,
	lastHudFps = nil,
	lastHudMs10 = nil,
	lastHudPing = -2,
	lastDiagAt = 0,
}

local showHint -- forward declaration

local function setHintsVisible(vis)
	for i = 1, #UI.hintBtns do
		UI.hintBtns[i].Visible = vis
	end
end

local function makeHintBtn(parent, hintKey, sizePx, pos, zIdx)
	local b = mk("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = pos,
		Size = UDim2.new(0, sizePx, 0, sizePx),
		BackgroundColor3 = C.Sel,
		Font = FONT_BOLD,
		TextSize = 11,
		TextColor3 = C.Sub,
		Text = "?",
		Visible = CFG.ShowHints,
		ZIndex = zIdx,
	}, parent)
	addCorner(b, math.floor(sizePx * 0.5))
	addStroke(b, C.Outline, 1, C.OUT.Soft)
	UI.hintBtns[#UI.hintBtns + 1] = b
	bind(b.Activated, function()
		if showHint then showHint(hintKey) end
	end)
	return b
end

local function bindText(lbl, key)
	UI.textBindings[#UI.textBindings + 1] = {lbl = lbl, key = key}
	lbl.Text = tr(key)
end

local function refreshAllControls()
	for i = 1, #UI.refreshFns do UI.refreshFns[i]() end
end

local function addSectionHeader(parent, key, order)
	if HINTS.ru[key] then
		local wrap = mk("Frame", {
			Size = UDim2.new(1, 0, 0, 22),
			BackgroundTransparency = 1,
			LayoutOrder = order,
			ZIndex = 22,
		}, parent)
		local lbl = mk("TextLabel", {
			Position = UDim2.new(0, 2, 0, 0),
			Size = UDim2.new(1, -30, 1, 0),
			BackgroundTransparency = 1,
			Font = FONT_BOLD,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Bottom,
			TextColor3 = C.Sub,
			ZIndex = 22,
		}, wrap)
		bindText(lbl, key)
		makeHintBtn(wrap, key, 20, UDim2.new(1, 0, 0.5, 0), 24)
		return lbl
	end
	local lbl = mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Font = FONT_BOLD,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Bottom,
		TextColor3 = C.Sub,
		LayoutOrder = order,
		ZIndex = 22,
	}, parent)
	bindText(lbl, key)
	return lbl
end

local function addToggleCard(parent, titleKey, descKey, order, getter, onToggle)
	local hasHint = HINTS.ru[titleKey] ~= nil
	local textPadRight = hasHint and 98 or 72

	local row = mk("TextButton", {
		AutoButtonColor = false,
		Text = "",
		Size = UDim2.new(1, 0, 0, 56),
		BackgroundColor3 = C.Card,
		LayoutOrder = order,
		ZIndex = 22,
	}, parent)
	addCorner(row, 11)
	local stroke = addStroke(row, C.Outline, 1, C.OUT.Idle)

	local tLbl = mk("TextLabel", {
		Position = UDim2.new(0, 14, 0, 7),
		Size = UDim2.new(1, -textPadRight, 0, 20),
		BackgroundTransparency = 1,
		Font = FONT_MED,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = C.Text,
		ZIndex = 23,
	}, row)
	bindText(tLbl, titleKey)

	local dLbl = mk("TextLabel", {
		Position = UDim2.new(0, 14, 0, 28),
		Size = UDim2.new(1, -textPadRight, 0, 23),
		BackgroundTransparency = 1,
		Font = FONT_REG,
		TextSize = 11,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextColor3 = C.Sub,
		ZIndex = 23,
	}, row)
	bindText(dLbl, descKey)

	if hasHint then
		makeHintBtn(row, titleKey, 24, UDim2.new(1, -62, 0.5, 0), 25)
	end

	local track = mk("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.new(0, 40, 0, 22),
		BackgroundColor3 = C.Off,
		ZIndex = 23,
	}, row)
	mk("UICorner", {CornerRadius = UDim.new(0, 11)}, track)

	local knob = mk("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.new(0, 16, 0, 16),
		BackgroundColor3 = C.Sub,
		ZIndex = 24,
	}, track)
	mk("UICorner", {CornerRadius = UDim.new(0, 8)}, knob)

	local function paint(instant)
		local on = getter()
		local mode = instant and nil or true
		tw(track, mode, {BackgroundColor3 = on and C.Accent or C.Off})
		tw(knob, mode, {
			Position = on and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
			BackgroundColor3 = on and C.DarkText or C.Sub,
		})
		tw(stroke, mode, {Transparency = on and C.OUT.Active or C.OUT.Idle})
	end
	paint(true)
	UI.refreshFns[#UI.refreshFns + 1] = function() paint(false) end

	bind(row.Activated, function()
		onToggle(not getter())
		paint(false)
	end)
	return row
end

local function makeStatTile(parent, key, order, widthScale)
	local tile = mk("Frame", {
		Size = UDim2.new(widthScale or 0.2, -4, 1, 0),
		BackgroundColor3 = C.Card,
		LayoutOrder = order,
		ZIndex = 22,
	}, parent)
	addCorner(tile, 9)
	addStroke(tile, C.Stroke, 1, 0.35)
	local valLbl = mk("TextLabel", {
		Position = UDim2.new(0, 2, 0, 6),
		Size = UDim2.new(1, -4, 0, 21),
		BackgroundTransparency = 1,
		Font = FONT_MONO,
		TextSize = 13,
		TextColor3 = C.Text,
		Text = "--",
		ZIndex = 23,
	}, tile)
	local nameLbl = mk("TextLabel", {
		Position = UDim2.new(0, 2, 0, 29),
		Size = UDim2.new(1, -4, 0, 15),
		BackgroundTransparency = 1,
		Font = FONT_MED,
		TextSize = 9,
		TextColor3 = C.Sub,
		ZIndex = 23,
	}, tile)
	bindText(nameLbl, key)
	return valLbl
end

-- ============================================================================
-- ScreenGui, Toast, Плавающая HUD-капсула (динамический drag = 0 лага ввода!)
-- ============================================================================
UI.gui = mk("ScreenGui", {
	Name = "UnicraseFPS_Mobile",
	ResetOnSpawn = false,
	IgnoreGuiInset = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = C.HasMainTheme and 102 or 999,
})
pcall(function() UI.gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets end)
mountGui(UI.gui)

local function showToast(msg)
	UI.toastSeq += 1
	local seq = UI.toastSeq
	UI.toastLbl.Text = msg
	UI.toastFrame.Visible = true
	tw(UI.toastFrame, false, {BackgroundTransparency = 0.05})
	tw(UI.toastStroke, false, {Transparency = C.OUT.Window})
	tw(UI.toastLbl, false, {TextTransparency = 0})
	task.delay(2.0, function()
		if not State.alive or UI.toastSeq ~= seq then return end
		tw(UI.toastFrame, false, {BackgroundTransparency = 1})
		tw(UI.toastStroke, false, {Transparency = 1})
		tw(UI.toastLbl, false, {TextTransparency = 1})
		task.delay(0.22, function()
			if State.alive and UI.toastSeq == seq then UI.toastFrame.Visible = false end
		end)
	end)
end

do
	UI.toastFrame = mk("Frame", {
		Name = "Toast",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -22),
		Size = UDim2.new(0, 220, 0, 36),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = C.Card,
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 60,
	}, UI.gui)
	addCorner(UI.toastFrame, 9)
	UI.toastStroke = addStroke(UI.toastFrame, C.Outline, 1, 1)
	mk("UIPadding", {PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14)}, UI.toastFrame)
	UI.toastLbl = mk("TextLabel", {
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Font = FONT_MED,
		TextSize = 12,
		TextColor3 = C.Text,
		TextTransparency = 1,
		Text = "",
		ZIndex = 61,
	}, UI.toastFrame)
end

-- Модальная карточка-подсказка для мобильного экрана (закрывается тапом вне карточки или кнопкой)
do
	UI.hintOverlay = mk("TextButton", {
		Name = "HintOverlay",
		AutoButtonColor = false,
		Text = "",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.45,
		Visible = false,
		ZIndex = 75,
	}, UI.gui)

	local hintCard = mk("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0.86, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.Card,
		Active = true,
		ZIndex = 76,
	}, UI.hintOverlay)
	mk("UISizeConstraint", {MaxSize = Vector2.new(360, 420)}, hintCard)
	addCorner(hintCard, 12)
	addStroke(hintCard, C.Outline, 1, C.OUT.Window)
	mk("UIPadding", {
		PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14),
		PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14),
	}, hintCard)
	mk("UIListLayout", {Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder}, hintCard)

	UI.hintTitleLbl = mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Font = FONT_BOLD,
		TextSize = 14,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = C.Text,
		LayoutOrder = 1,
		ZIndex = 77,
	}, hintCard)

	UI.hintBodyLbl = mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Font = FONT_REG,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = C.Sub,
		LayoutOrder = 2,
		ZIndex = 77,
	}, hintCard)

	local hintCloseBtn = mk("TextButton", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = C.Accent,
		Font = FONT_BOLD,
		TextSize = 12,
		TextColor3 = C.DarkText,
		LayoutOrder = 3,
		ZIndex = 77,
	}, hintCard)
	addCorner(hintCloseBtn, 8)
	addStroke(hintCloseBtn, C.Outline, 1, C.OUT.Active)
	bindText(hintCloseBtn, "hintClose")

	local function closeHint()
		UI.activeHintKey = nil
		UI.hintOverlay.Visible = false
	end

	showHint = function(key)
		local h = getHint(key)
		if not h then return end
		UI.activeHintKey = key
		UI.hintTitleLbl.Text = h.title
		UI.hintBodyLbl.Text = h.body
		UI.hintOverlay.Visible = true
	end

	bind(UI.hintOverlay.Activated, closeHint)
	bind(hintCloseBtn.Activated, closeHint)
end

local setMenuOpen
local function clampHudPosition()
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(800, 400)
	local w = math.max(UI.hudPill.AbsoluteSize.X, 96)
	local h = math.max(UI.hudPill.AbsoluteSize.Y, 32)
	local maxX = math.max(0.02, (vp.X - w - 8) / math.max(vp.X, 1))
	local maxY = math.max(0.02, (vp.Y - h - 8) / math.max(vp.Y, 1))
	CFG.HudPosX = math.clamp(CFG.HudPosX, 0.01, maxX)
	CFG.HudPosY = math.clamp(CFG.HudPosY, 0.01, maxY)
	UI.hudPill.Position = UDim2.new(CFG.HudPosX, 0, CFG.HudPosY, 0)
end

do
	UI.hudPill = mk("TextButton", {
		Name = "HudPill",
		AutoButtonColor = false,
		Text = "",
		Size = UDim2.new(0, 148, 0, 32),
		AutomaticSize = Enum.AutomaticSize.X,
		Position = UDim2.new(CFG.HudPosX, 0, CFG.HudPosY, 0),
		BackgroundColor3 = C.PillBg,
		BackgroundTransparency = 0.08,
		Visible = CFG.ShowHud,
		ZIndex = 40,
	}, UI.gui)
	addCorner(UI.hudPill, 11)
	UI.hudStroke = addStroke(UI.hudPill, C.Outline, 1, C.OUT.Window)
	UI.hudScaleObj = mk("UIScale", {Scale = CFG.HudScale}, UI.hudPill)
	mk("UIPadding", {
		PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 12),
		PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5),
	}, UI.hudPill)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 7),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, UI.hudPill)

	UI.hudDot = mk("Frame", {
		Size = UDim2.new(0, 8, 0, 8),
		BackgroundColor3 = C.Green,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 41,
	}, UI.hudPill)
	addCorner(UI.hudDot, 4)

	UI.hudFpsLbl = mk("TextLabel", {
		Size = UDim2.new(0, 56, 1, 0),
		BackgroundTransparency = 1,
		Font = FONT_MONO,
		TextSize = 13,
		TextColor3 = C.Sub,
		Text = "-- FPS",
		LayoutOrder = 2,
		ZIndex = 41,
	}, UI.hudPill)

	UI.hudMsLbl = mk("TextLabel", {
		Size = UDim2.new(0, 44, 1, 0),
		BackgroundTransparency = 1,
		Font = FONT_MONO,
		TextSize = 11,
		TextColor3 = C.Sub,
		Text = "--ms",
		Visible = CFG.HudExtra,
		LayoutOrder = 3,
		ZIndex = 41,
	}, UI.hudPill)

	UI.hudPingLbl = mk("TextLabel", {
		Size = UDim2.new(0, 38, 1, 0),
		BackgroundTransparency = 1,
		Font = FONT_MONO,
		TextSize = 11,
		TextColor3 = C.Sub,
		Text = "--ms",
		Visible = CFG.HudExtra,
		LayoutOrder = 4,
		ZIndex = 41,
	}, UI.hudPill)

	-- Динамический drag: InputChanged/InputEnded подключаются ТОЛЬКО на время перетаскивания!
	bind(UI.hudPill.InputBegan, function(input)
		if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
		if State.dragMoveConn then return end
		local dragInput = input
		local startMouse = Vector2.new(input.Position.X, input.Position.Y)
		local startPos = UI.hudPill.AbsolutePosition
		local moved = false

		State.dragMoveConn = UserInputService.InputChanged:Connect(function(inp)
			if inp ~= dragInput then return end
			local delta = Vector2.new(inp.Position.X, inp.Position.Y) - startMouse
			if not moved and delta.Magnitude > 9 then moved = true end
			if moved then
				local cam = workspace.CurrentCamera
				local vp = cam and cam.ViewportSize or Vector2.new(800, 400)
				CFG.HudPosX = (startPos.X + delta.X) / math.max(vp.X, 1)
				CFG.HudPosY = (startPos.Y + delta.Y) / math.max(vp.Y, 1)
				clampHudPosition()
			end
		end)
		State.dragEndConn = UserInputService.InputEnded:Connect(function(inp)
			if inp ~= dragInput then return end
			if State.dragMoveConn then State.dragMoveConn:Disconnect(); State.dragMoveConn = nil end
			if State.dragEndConn then State.dragEndConn:Disconnect(); State.dragEndConn = nil end
			if moved then saveConfig()
			elseif setMenuOpen then setMenuOpen(not State.menuOpen) end
		end)
	end)
end

-- Экран AFK
local function setAfk3d(off)
	State.afk3dOff = off
	pcall(RunService.Set3dRenderingEnabled, RunService, not off)
	UI.afkOverlay.Visible = off
	refreshAllControls()
end

do
	UI.afkOverlay = mk("TextButton", {
		Name = "AfkOverlay",
		AutoButtonColor = false,
		Text = "",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		Visible = false,
		ZIndex = 90,
	}, UI.gui)

	local afkBox = mk("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0.86, 0, 0, 190),
		BackgroundColor3 = C.Card,
		ZIndex = 91,
	}, UI.afkOverlay)
	mk("UISizeConstraint", {MaxSize = Vector2.new(380, 220)}, afkBox)
	addCorner(afkBox, 14)
	addStroke(afkBox, C.Outline, 1, C.OUT.Window)
	mk("UIPadding", {
		PaddingTop = UDim.new(0, 20), PaddingBottom = UDim.new(0, 18),
		PaddingLeft = UDim.new(0, 20), PaddingRight = UDim.new(0, 20),
	}, afkBox)
	mk("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, afkBox)

	local afkTitle = mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		Font = FONT_BOLD,
		TextSize = 16,
		TextColor3 = C.Accent,
		LayoutOrder = 1,
		ZIndex = 92,
	}, afkBox)
	bindText(afkTitle, "afkWakeTitle")

	UI.afkStatsLbl = mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Font = FONT_MONO,
		TextSize = 13,
		TextColor3 = C.Text,
		Text = "60 FPS · 0 ms · 0 MB",
		LayoutOrder = 2,
		ZIndex = 92,
	}, afkBox)

	local afkSub = mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		Font = FONT_REG,
		TextSize = 12,
		TextWrapped = true,
		TextColor3 = C.Sub,
		LayoutOrder = 3,
		ZIndex = 92,
	}, afkBox)
	bindText(afkSub, "afkWakeSub")

	local afkWakeBtn = mk("TextButton", {
		Size = UDim2.new(0.85, 0, 0, 42),
		BackgroundColor3 = C.Accent,
		Font = FONT_BOLD,
		TextSize = 14,
		TextColor3 = C.DarkText,
		LayoutOrder = 4,
		ZIndex = 92,
	}, afkBox)
	addCorner(afkWakeBtn, 10)
	bindText(afkWakeBtn, "afkWakeBtn")

	bind(UI.afkOverlay.Activated, function() setAfk3d(false) end)
	bind(afkWakeBtn.Activated, function() setAfk3d(false) end)
end

-- ============================================================================
-- Главное окно, шапка и панель вкладок
-- ============================================================================
local function clampMainWinPosition()
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(800, 400)
	local w = UI.mainWin.Size.X.Offset
	local h = UI.mainWin.Size.Y.Offset
	local halfW, halfH = w * 0.5, h * 0.5
	local curX = UI.mainWin.Position.X.Scale * vp.X + UI.mainWin.Position.X.Offset
	local curY = UI.mainWin.Position.Y.Scale * vp.Y + UI.mainWin.Position.Y.Offset
	local minX = math.min(vp.X * 0.5, math.max(halfW - w * 0.35, 40))
	local maxX = math.max(vp.X * 0.5, vp.X - math.max(halfW - w * 0.35, 40))
	local minY = math.min(vp.Y * 0.5, halfH + 6)
	local maxY = math.max(vp.Y * 0.5, vp.Y - 40)
	UI.mainWin.Position = UDim2.new(0, math.floor(math.clamp(curX, minX, maxX) + 0.5), 0, math.floor(math.clamp(curY, minY, maxY) + 0.5))
end

local function updateWindowSize()
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(800, 400)
	local targetW = math.clamp(math.floor(vp.X * 0.90), 305, 430)
	local targetH = math.clamp(math.floor(vp.Y * 0.85), 290, 520)
	UI.mainWin.Size = UDim2.new(0, targetW, 0, targetH)
	UI.mainWin.Position = UDim2.new(0.5, 0, 0.5, 0)
	clampHudPosition()
end

local function makePage(id)
	local sc = mk("ScrollingFrame", {
		Name = "Page_" .. id,
		Position = UDim2.new(0, 0, 0, 104),
		Size = UDim2.new(1, 0, 1, -104),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.Sub,
		ScrollBarImageTransparency = 0.45,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = (id == State.activeTab),
		ZIndex = 21,
	}, UI.mainWin)
	mk("UIPadding", {
		PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14),
		PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 14),
	}, sc)
	mk("UIListLayout", {
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, sc)
	UI.pages[id] = sc
	return sc
end

local function selectTab(id, silent)
	if not UI.pages[id] then id = "net" end
	State.activeTab = id
	CFG.LastTab = id
	if not silent then saveConfig() end
	for tid, pg in pairs(UI.pages) do pg.Visible = (tid == id) end
	for tid, btn in pairs(UI.tabBtns) do
		local active = (tid == id)
		tw(btn, true, {
			BackgroundColor3 = active and C.Accent or C.Side,
			BackgroundTransparency = active and 0 or 1,
			TextColor3 = active and C.DarkText or C.Sub,
		})
	end
end

do
	UI.mainWin = mk("Frame", {
		Name = "MainWindow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 390, 0, 460),
		BackgroundColor3 = C.Bg,
		Active = true,
		ClipsDescendants = true,
		ZIndex = 20,
	}, UI.gui)
	addCorner(UI.mainWin, 14)
	addStroke(UI.mainWin, C.Outline, 1, C.OUT.Window)
	updateWindowSize()

	local function hookCam()
		if State.camConn then State.camConn:Disconnect(); State.camConn = nil end
		local cam = workspace.CurrentCamera
		if cam then
			State.camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateWindowSize)
		end
	end
	hookCam()
	bind(workspace:GetPropertyChangedSignal("CurrentCamera"), hookCam)

	local header = mk("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 54),
		BackgroundColor3 = C.Side,
		BorderSizePixel = 0,
		ZIndex = 22,
	}, UI.mainWin)
	mk("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.Line,
		BorderSizePixel = 0,
		ZIndex = 23,
	}, header)

	local brandMark = mk("TextLabel", {
		Position = UDim2.new(0, 12, 0.5, -15),
		Size = UDim2.new(0, 30, 0, 30),
		BackgroundColor3 = C.Card,
		Font = FONT_BOLD,
		TextSize = 13,
		TextColor3 = C.Accent,
		Text = "U",
		ZIndex = 23,
	}, header)
	addCorner(brandMark, 8)
	addStroke(brandMark, C.Outline, 1, C.OUT.Idle)

	local titleLbl = mk("TextLabel", {
		Position = UDim2.new(0, 50, 0, 9),
		Size = UDim2.new(1, -182, 0, 19),
		BackgroundTransparency = 1,
		Font = FONT_BOLD,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = C.Text,
		ZIndex = 23,
	}, header)
	bindText(titleLbl, "title")

	local subLbl = mk("TextLabel", {
		Position = UDim2.new(0, 50, 0, 29),
		Size = UDim2.new(1, -182, 0, 14),
		BackgroundTransparency = 1,
		Font = FONT_MED,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = C.Sub,
		ZIndex = 23,
	}, header)
	bindText(subLbl, "subtitle")

	local headerBtns = mk("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.new(0, 0, 0, 28),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 23,
	}, header)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, headerBtns)

	UI.headerFpsBadge = mk("TextLabel", {
		Size = UDim2.new(0, 44, 0, 26),
		BackgroundColor3 = C.Sel,
		Font = FONT_MONO,
		TextSize = 12,
		TextColor3 = C.Sub,
		Text = "--",
		LayoutOrder = 1,
		ZIndex = 24,
	}, headerBtns)
	addCorner(UI.headerFpsBadge, 7)
	addStroke(UI.headerFpsBadge, C.Outline, 1, C.OUT.Soft)

	UI.langBtn = mk("TextButton", {
		Size = UDim2.new(0, 34, 0, 26),
		BackgroundColor3 = C.CardAlt,
		Font = FONT_MED,
		TextSize = 11,
		TextColor3 = C.Text,
		Text = string.upper(CFG.Lang),
		LayoutOrder = 2,
		ZIndex = 24,
	}, headerBtns)
	addCorner(UI.langBtn, 7)
	addStroke(UI.langBtn, C.Outline, 1, C.OUT.Idle)

	UI.minBtn = mk("TextButton", {
		Size = UDim2.new(0, 28, 0, 26),
		BackgroundColor3 = C.CardAlt,
		Font = FONT_BOLD,
		TextSize = 15,
		TextColor3 = C.Text,
		Text = "−",
		LayoutOrder = 3,
		ZIndex = 24,
	}, headerBtns)
	addCorner(UI.minBtn, 7)
	addStroke(UI.minBtn, C.Outline, 1, C.OUT.Idle)

	-- Динамический drag шапки (0 нагрузки в обычной игре)
	bind(header.InputBegan, function(input)
		if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
		if State.dragMoveConn then return end
		local dragInput = input
		local startMouse = Vector2.new(input.Position.X, input.Position.Y)
		local startPos = UI.mainWin.Position
		State.dragMoveConn = UserInputService.InputChanged:Connect(function(inp)
			if inp ~= dragInput then return end
			local delta = Vector2.new(inp.Position.X, inp.Position.Y) - startMouse
			UI.mainWin.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			clampMainWinPosition()
		end)
		State.dragEndConn = UserInputService.InputEnded:Connect(function(inp)
			if inp ~= dragInput then return end
			if State.dragMoveConn then State.dragMoveConn:Disconnect(); State.dragMoveConn = nil end
			if State.dragEndConn then State.dragEndConn:Disconnect(); State.dragEndConn = nil end
		end)
	end)

	local tabBar = mk("Frame", {
		Position = UDim2.new(0, 14, 0, 62),
		Size = UDim2.new(1, -28, 0, 34),
		BackgroundColor3 = C.Side,
		ZIndex = 22,
	}, UI.mainWin)
	addCorner(tabBar, 9)
	addStroke(tabBar, C.Outline, 1, C.OUT.Idle)
	mk("UIPadding", {
		PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4),
		PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4),
	}, tabBar)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, tabBar)

	local tabDefs = {
		{id = "net", key = "tabNet", order = 1},
	}
	for i = 1, #tabDefs do
		local td = tabDefs[i]
		local b = mk("TextButton", {
			Size = UDim2.new(1, -8, 1, 0),
			BackgroundColor3 = (td.id == State.activeTab) and C.Accent or C.Side,
			BackgroundTransparency = (td.id == State.activeTab) and 0 or 1,
			Font = FONT_MED,
			TextSize = 12,
			TextColor3 = (td.id == State.activeTab) and C.DarkText or C.Sub,
			LayoutOrder = td.order,
			ZIndex = 23,
		}, tabBar)
		addCorner(b, 6)
		bindText(b, td.key)
		UI.tabBtns[td.id] = b
		bind(b.Activated, function() selectTab(td.id) end)
	end
end

local updateApiBanner, updateNetBanner, paintCapButtons, paintMinPlayerBtns, paintPresets, paintFrmButtons, paintScaleBtns, updateDiagCard, updateMemStatus, paintSlots

-- ============================================================================
-- ВКЛАДКА 1: FPS UNLOCKER + ЧЕСТНЫЙ МОНИТОРИНГ + A/B БЕНЧМАРК
-- ============================================================================
local function buildFpsTab()
	local page = makePage("fps")

	local apiBanner = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = C.CardAlt,
		LayoutOrder = 1,
		ZIndex = 22,
	}, page)
	addCorner(apiBanner, 9)
	addStroke(apiBanner, C.Stroke, 1, 0.35)
	local apiDot = mk("Frame", {
		Position = UDim2.new(0, 10, 0.5, -4),
		Size = UDim2.new(0, 8, 0, 8),
		BackgroundColor3 = C.Green,
		ZIndex = 23,
	}, apiBanner)
	addCorner(apiDot, 4)
	local apiLbl = mk("TextLabel", {
		Position = UDim2.new(0, 24, 0, 0),
		Size = UDim2.new(1, -34, 1, 0),
		BackgroundTransparency = 1,
		Font = FONT_MED,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = C.Text,
		ZIndex = 23,
	}, apiBanner)

	-- Честный статус: подтверждает >60 FPS ТОЛЬКО когда реальные измерения превысили 63 FPS!
	updateApiBanner = function()
		if State.activeMethod == "none" then
			apiDot.BackgroundColor3 = C.Red
			setTxt(apiLbl, tr("statusNoApi"))
			return
		end
		if Metrics.avgFps == nil or Metrics.ringFilled < 6 then
			apiDot.BackgroundColor3 = C.Yellow
			setTxt(apiLbl, tr("statusMeasuring"))
			return
		end
		local measured = math.floor(Metrics.avgFps + 0.5)
		local peak = math.floor((Metrics.maxFps or Metrics.avgFps) + 0.5)
		if not CFG.Enabled then
			apiDot.BackgroundColor3 = C.Yellow
			setTxt(apiLbl, string.format(tr("statusStock"), measured))
			return
		end
		local eff = Unlocker.effectiveTarget()
		local sched = Unlocker.scheduledCap()
		local capTxt = CFG.TargetFps == 0 and tr("maxLabel")
			or ((sched > eff) and (tostring(CFG.TargetFps) .. "→" .. tostring(sched)) or tostring(CFG.TargetFps))
		if CFG.SmoothPacing and State.pacingCap ~= nil and State.pacingCap ~= CFG.TargetFps then
			apiDot.BackgroundColor3 = C.Accent
			setTxt(apiLbl, string.format(tr("statusStabilized"), State.pacingCap, capTxt, measured, State.activeMethod))
			return
		end
		local wantsHigh = (CFG.TargetFps == 0 or CFG.TargetFps > 60)
		local elapsed = os.clock() - State.capAppliedAt
		if wantsHigh and peak <= 63 then
			apiDot.BackgroundColor3 = C.Yellow
			if elapsed > 2.5 then
				setTxt(apiLbl, string.format(tr("statusPending"), capTxt, measured))
			else
				setTxt(apiLbl, string.format(tr("statusChecking"), capTxt, measured))
			end
		else
			apiDot.BackgroundColor3 = C.Green
			setTxt(apiLbl, string.format(tr("statusConfirmed"), measured, capTxt, State.activeMethod))
		end
	end

	-- 1-тап пресет: 120 FPS (без перегрева выше частоты экрана) + анти-фриз + низкая задержка
	local turboBtn = mk("TextButton", {
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundColor3 = C.Accent,
		Font = FONT_BOLD,
		TextSize = 12,
		TextColor3 = C.DarkText,
		LayoutOrder = 2,
		ZIndex = 22,
	}, page)
	addCorner(turboBtn, 8)
	addStroke(turboBtn, C.Outline, 1, C.OUT.Active)
	bindText(turboBtn, "turboBtn")

	bind(turboBtn.Activated, function()
		CFG.Enabled = true
		CFG.TargetFps = 120
		CFG.AutoReapply = true
		CFG.NoMsaa = true
		CFG.AntiFreezeFlags = true
		CFG.NetEnabled = true
		CFG.NetAntiTelemetry = true
		CFG.NetZeroReplicationLag = true
		Unlocker.resetPacing()
		if CFG.Preset == "off" then Boost.applyPreset("balanced") else Boost.applyAll() end
		Unlocker.apply()
		NetOpt.apply()
		saveConfig()
		if paintCapButtons then paintCapButtons() end
		if paintPresets then paintPresets() end
		if paintFrmButtons then paintFrmButtons() end
		updateApiBanner()
		if updateNetBanner then updateNetBanner() end
		refreshAllControls()
		showToast(tr("turboActive"))
	end)

	addToggleCard(page, "masterUnlock", "masterUnlockDesc", 3, function()
		return CFG.Enabled
	end, function(val)
		CFG.Enabled = val
		Unlocker.resetPacing()
		saveConfig()
		Unlocker.apply()
		updateApiBanner()
		showToast(string.format(tr("toastCap"), val and (CFG.TargetFps == 0 and tr("maxLabel") or tostring(CFG.TargetFps)) or "60"))
	end)

	-- Ряд 1 метрик: Текущий FPS / Средний FPS / 1% Low / Кадр мс
	local statsRow1 = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundTransparency = 1,
		LayoutOrder = 4,
		ZIndex = 22,
	}, page)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 5),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, statsRow1)
	UI.tileCurFps = makeStatTile(statsRow1, "statCurFps", 1, 0.25)
	UI.tileAvgFps = makeStatTile(statsRow1, "statAvgFps", 2, 0.25)
	UI.tileLow = makeStatTile(statsRow1, "statLow", 3, 0.25)
	UI.tileMs = makeStatTile(statsRow1, "statMs", 4, 0.25)

	-- Ряд 2 метрик: Стабильность кадра (±мс/лаг) / Ввод→Кадр / HB мс / ОЗУ МБ
	local statsRow2 = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundTransparency = 1,
		LayoutOrder = 5,
		ZIndex = 22,
	}, page)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 5),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, statsRow2)
	UI.tileStdMs = makeStatTile(statsRow2, "statJitterFt", 1, 0.25)
	UI.tileInput = makeStatTile(statsRow2, "statInput", 2, 0.25)
	UI.tileHb = makeStatTile(statsRow2, "statHb", 3, 0.25)
	UI.tileRam = makeStatTile(statsRow2, "statRam", 4, 0.25)

	-- График FPS
	UI.fpsGraphCard = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 86),
		BackgroundColor3 = C.Card,
		Visible = CFG.ShowGraph,
		LayoutOrder = 6,
		ZIndex = 22,
	}, page)
	addCorner(UI.fpsGraphCard, 11)
	addStroke(UI.fpsGraphCard, C.Stroke, 1, 0.3)

	local graphHead = mk("TextLabel", {
		Position = UDim2.new(0, 10, 0, 6),
		Size = UDim2.new(0.6, 0, 0, 15),
		BackgroundTransparency = 1,
		Font = FONT_BOLD,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = C.Mut,
		ZIndex = 23,
	}, UI.fpsGraphCard)
	bindText(graphHead, "graphTitle")

	UI.fpsRangeLbl = mk("TextLabel", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 6),
		Size = UDim2.new(0.4, 0, 0, 15),
		BackgroundTransparency = 1,
		Font = FONT_MONO,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = C.Sub,
		Text = "--",
		ZIndex = 23,
	}, UI.fpsGraphCard)

	local graphPlot = mk("Frame", {
		Position = UDim2.new(0, 10, 0, 24),
		Size = UDim2.new(1, -20, 0, 52),
		BackgroundColor3 = C.Bg,
		ClipsDescendants = true,
		ZIndex = 23,
	}, UI.fpsGraphCard)
	addCorner(graphPlot, 7)

	UI.fpsRefLine = mk("Frame", {
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.Stroke,
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		ZIndex = 24,
	}, graphPlot)

	for i = 1, GRAPH_POINTS do
		local bar = mk("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new((i - 1) / GRAPH_POINTS, 1, 1, 0),
			Size = UDim2.new(1 / GRAPH_POINTS, -2, 0.06, 0),
			BackgroundColor3 = C.Green,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 25,
		}, graphPlot)
		addCorner(bar, 2)
		UI.fpsBars[i] = bar
	end

	-- Сетка целей FPS
	addSectionHeader(page, "targetTitle", 7)

	local capGrid = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 86),
		BackgroundTransparency = 1,
		LayoutOrder = 8,
		ZIndex = 22,
	}, page)
	mk("UIGridLayout", {
		CellSize = UDim2.new(0.25, -5, 0, 40),
		CellPadding = UDim2.new(0, 6, 0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, capGrid)

	local FPS_OPTIONS = {30, 45, 60, 90, 120, 144, 240, 0}
	paintCapButtons = function()
		for i = 1, #FPS_OPTIONS do
			local val = FPS_OPTIONS[i]
			local b = UI.capBtns[val]
			if b then
				local sel = (CFG.TargetFps == val)
				b.Text = (val == 0) and tr("maxLabel") or tostring(val)
				tw(b, true, {
					BackgroundColor3 = sel and C.Accent or C.Card,
					TextColor3 = sel and C.DarkText or C.Text,
				})
				local st = b:FindFirstChildOfClass("UIStroke")
				if st then st.Transparency = sel and C.OUT.Active or C.OUT.Idle end
			end
		end
	end

	for i = 1, #FPS_OPTIONS do
		local val = FPS_OPTIONS[i]
		local b = mk("TextButton", {
			BackgroundColor3 = C.Card,
			Font = FONT_BOLD,
			TextSize = 13,
			TextColor3 = C.Text,
			Text = (val == 0) and tr("maxLabel") or tostring(val),
			LayoutOrder = i,
			ZIndex = 23,
		}, capGrid)
		addCorner(b, 9)
		addStroke(b, C.Stroke, 1, 0.25)
		UI.capBtns[val] = b

		bind(b.Activated, function()
			CFG.TargetFps = val
			if not CFG.Enabled then CFG.Enabled = true end
			Unlocker.resetPacing()
			saveConfig()
			Unlocker.apply()
			paintCapButtons()
			updateApiBanner()
			refreshAllControls()
			showToast(string.format(tr("toastCap"), val == 0 and tr("maxLabel") or tostring(val)))
		end)
	end
	paintCapButtons()

	-- Встроенный A/B Бенчмарк (До / После на реальном устройстве)
	addSectionHeader(page, "benchTitle", 9)

	local benchCard = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.Card,
		LayoutOrder = 10,
		ZIndex = 22,
	}, page)
	addCorner(benchCard, 11)
	addStroke(benchCard, C.Stroke, 1, 0.3)
	mk("UIPadding", {
		PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
		PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
	}, benchCard)
	mk("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, benchCard)

	local benchBtns = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 23,
	}, benchCard)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, benchBtns)

	local btnA = mk("TextButton", {
		Size = UDim2.new(0.5, -3, 1, 0),
		BackgroundColor3 = C.CardAlt,
		Font = FONT_BOLD,
		TextSize = 11,
		TextColor3 = C.Text,
		LayoutOrder = 1,
		ZIndex = 24,
	}, benchBtns)
	addCorner(btnA, 8)
	addStroke(btnA, C.Stroke, 1, 0.3)
	bindText(btnA, "benchBtnA")

	local btnB = mk("TextButton", {
		Size = UDim2.new(0.5, -3, 1, 0),
		BackgroundColor3 = C.Accent,
		Font = FONT_BOLD,
		TextSize = 11,
		TextColor3 = C.DarkText,
		LayoutOrder = 2,
		ZIndex = 24,
	}, benchBtns)
	addCorner(btnB, 8)
	addStroke(btnB, C.Outline, 1, C.OUT.Active)
	bindText(btnB, "benchBtnB")

	local benchOut = mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Font = FONT_MONO,
		TextSize = 10,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = C.Sub,
		LayoutOrder = 2,
		ZIndex = 23,
	}, benchCard)
	bindText(benchOut, "benchIdle")

	Bench.onUpdate = function(doneRes)
		if doneRes then
			showToast(string.format(tr("toastBenchDone"), Bench.slot or "", doneRes.avgFps))
		end
		if Bench.active then
			local rem = math.max(1, math.ceil(Bench.endClock - os.clock()))
			setTxt(benchOut, string.format(tr("benchRunning"), rem), C.Accent)
			return
		end
		local lines = {}
		if Bench.runA then
			local a = Bench.runA
			local p99a = a.p99Ms and string.format(" · P99 %.1fms", a.p99Ms) or ""
			lines[#lines + 1] = string.format(
				"A: %.1f FPS (min %.0f / max %.0f / 1%% %.0f) · %.1f±%.1fms%s · %d stut · %.0fms ping · %.0fMB",
				a.avgFps, a.minFps, a.maxFps, a.low1Fps, a.avgMs, a.stdMs, p99a, a.stutters, a.avgPing, a.maxRam
			)
		end
		if Bench.runB then
			local b = Bench.runB
			local p99b = b.p99Ms and string.format(" · P99 %.1fms", b.p99Ms) or ""
			lines[#lines + 1] = string.format(
				"B: %.1f FPS (min %.0f / max %.0f / 1%% %.0f) · %.1f±%.1fms%s · %d stut · %.0fms ping · %.0fMB",
				b.avgFps, b.minFps, b.maxFps, b.low1Fps, b.avgMs, b.stdMs, p99b, b.stutters, b.avgPing, b.maxRam
			)
		end
		if Bench.runA and Bench.runB then
			local dFps = Bench.runB.avgFps - Bench.runA.avgFps
			local dLow = Bench.runB.low1Fps - Bench.runA.low1Fps
			local dMs = Bench.runB.avgMs - Bench.runA.avgMs
			local dStut = Bench.runB.stutters - Bench.runA.stutters
			lines[#lines + 1] = string.format(
				"Δ(B-A): %+.1f FPS | 1%%Low %+.1f | Frame %+.1fms | Stut %+d",
				dFps, dLow, dMs, dStut
			)
		end
		if #lines > 0 then
			setTxt(benchOut, table.concat(lines, "\n"), C.Text)
		else
			setTxt(benchOut, tr("benchIdle"), C.Sub)
		end
	end

	bind(btnA.Activated, function() Bench.start("A") end)
	bind(btnB.Activated, function() Bench.start("B") end)
	if Bench.runA then Bench.onUpdate() end

	addToggleCard(page, "autoReapply", "autoReapplyDesc", 11, function()
		return CFG.AutoReapply
	end, function(val)
		CFG.AutoReapply = val
		saveConfig()
	end)

	addToggleCard(page, "vsyncHeadroom", "vsyncHeadroomDesc", 12, function()
		return CFG.VsyncHeadroom
	end, function(val)
		CFG.VsyncHeadroom = val
		Unlocker.apply()
		updateApiBanner()
		saveConfig()
	end)

	addToggleCard(page, "smoothPacing", "smoothPacingDesc", 13, function()
		return CFG.SmoothPacing
	end, function(val)
		CFG.SmoothPacing = val
		Unlocker.resetPacing()
		Unlocker.apply()
		updateApiBanner()
		saveConfig()
	end)

	addToggleCard(page, "adaptiveBoost", "adaptiveBoostDesc", 14, function()
		return CFG.AdaptiveBoost
	end, function(val)
		CFG.AdaptiveBoost = val
		State.adaptiveLowTime = 0
		saveConfig()
	end)

	addToggleCard(page, "afkMode", "afkModeDesc", 15, function()
		return State.afk3dOff
	end, function(val)
		setAfk3d(val)
	end)
end

-- ============================================================================
-- ВКЛАДКА 2: СЕТЬ И ПИНГ (ЧЕСТНАЯ ДИАГНОСТИКА + ПОИСК ЛУЧШЕГО СЕРВЕРА)
-- ============================================================================
local function buildNetTab()
	local page = makePage("net")

	local netBanner = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = C.CardAlt,
		LayoutOrder = 1,
		ZIndex = 22,
	}, page)
	addCorner(netBanner, 9)
	addStroke(netBanner, C.Stroke, 1, 0.35)
	local netDot = mk("Frame", {
		Position = UDim2.new(0, 10, 0.5, -4),
		Size = UDim2.new(0, 8, 0, 8),
		BackgroundColor3 = C.Green,
		ZIndex = 23,
	}, netBanner)
	addCorner(netDot, 4)
	local netBannerLbl = mk("TextLabel", {
		Position = UDim2.new(0, 24, 0, 0),
		Size = UDim2.new(1, -34, 1, 0),
		BackgroundTransparency = 1,
		Font = FONT_MED,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = C.Text,
		ZIndex = 23,
	}, netBanner)

	updateNetBanner = function()
		if not CFG.NetEnabled then
			netDot.BackgroundColor3 = C.Yellow
			setTxt(netBannerLbl, tr("netBannerOff"))
		elseif State.activeNetFlags > 0 then
			netDot.BackgroundColor3 = C.Green
			setTxt(netBannerLbl, string.format(tr("netBannerOk"), State.activeNetFlags))
		else
			netDot.BackgroundColor3 = C.Accent
			setTxt(netBannerLbl, tr("netBannerNoFlag"))
		end
	end

	-- Чистые сетевые метрики (отделены от FPS и Frame Time!)
	local netStatsRow = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		ZIndex = 22,
	}, page)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 5),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, netStatsRow)

	UI.netTilePing = makeStatTile(netStatsRow, "netStatPing", 1, 0.2)
	UI.netTileJitter = makeStatTile(netStatsRow, "netStatJitter", 2, 0.2)
	UI.netTileSpikes = makeStatTile(netStatsRow, "netStatSpikes", 3, 0.2)
	UI.netTileIn = makeStatTile(netStatsRow, "netStatIn", 4, 0.2)
	UI.netTileOut = makeStatTile(netStatsRow, "netStatOut", 5, 0.2)

	UI.pingGraphCard = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 82),
		BackgroundColor3 = C.Card,
		Visible = CFG.ShowGraph,
		LayoutOrder = 3,
		ZIndex = 22,
	}, page)
	addCorner(UI.pingGraphCard, 11)
	addStroke(UI.pingGraphCard, C.Stroke, 1, 0.3)

	local pGraphHead = mk("TextLabel", {
		Position = UDim2.new(0, 10, 0, 6),
		Size = UDim2.new(0.6, 0, 0, 15),
		BackgroundTransparency = 1,
		Font = FONT_BOLD,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = C.Mut,
		ZIndex = 23,
	}, UI.pingGraphCard)
	bindText(pGraphHead, "netGraphTitle")

	UI.pingRangeLbl = mk("TextLabel", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 6),
		Size = UDim2.new(0.4, 0, 0, 15),
		BackgroundTransparency = 1,
		Font = FONT_MONO,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = C.Sub,
		Text = "--",
		ZIndex = 23,
	}, UI.pingGraphCard)

	local pGraphPlot = mk("Frame", {
		Position = UDim2.new(0, 10, 0, 24),
		Size = UDim2.new(1, -20, 0, 48),
		BackgroundColor3 = C.Bg,
		ClipsDescendants = true,
		ZIndex = 23,
	}, UI.pingGraphCard)
	addCorner(pGraphPlot, 7)

	for i = 1, GRAPH_POINTS do
		local bar = mk("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new((i - 1) / GRAPH_POINTS, 1, 1, 0),
			Size = UDim2.new(1 / GRAPH_POINTS, -2, 0.06, 0),
			BackgroundColor3 = C.Green,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 25,
		}, pGraphPlot)
		addCorner(bar, 2)
		UI.pingBars[i] = bar
	end

	-- Поиск ближайшего сервера (главный честный способ снизить реальный Ping)
	addSectionHeader(page, "serverFinderTitle", 4)

	local serverCard = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.Card,
		LayoutOrder = 5,
		ZIndex = 22,
	}, page)
	addCorner(serverCard, 11)
	addStroke(serverCard, C.Stroke, 1, 0.3)
	mk("UIPadding", {
		PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
		PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
	}, serverCard)
	mk("UIListLayout", {Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder}, serverCard)

	-- Настройка минимума игроков для поиска и «Прыгнуть в лучший»
	local minRow = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 23,
	}, serverCard)

	local minLbl = mk("TextLabel", {
		Size = UDim2.new(1, -132, 1, 0),
		BackgroundTransparency = 1,
		Font = FONT_BOLD,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = C.Text,
		ZIndex = 24,
	}, minRow)
	bindText(minLbl, "serverMinLbl")

	local stepBox = mk("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 126, 0, 28),
		BackgroundTransparency = 1,
		ZIndex = 24,
	}, minRow)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, stepBox)

	local minusBtn = mk("TextButton", {
		Size = UDim2.new(0, 30, 0, 28),
		BackgroundColor3 = C.CardAlt,
		Font = FONT_BOLD,
		TextSize = 15,
		TextColor3 = C.Text,
		Text = "−",
		LayoutOrder = 1,
		ZIndex = 25,
	}, stepBox)
	addCorner(minusBtn, 7)
	addStroke(minusBtn, C.Stroke, 1, 0.3)

	local minValLbl = mk("TextLabel", {
		Size = UDim2.new(0, 56, 0, 28),
		BackgroundColor3 = C.Bg,
		Font = FONT_BOLD,
		TextSize = 11,
		TextColor3 = C.Accent,
		Text = "",
		LayoutOrder = 2,
		ZIndex = 25,
	}, stepBox)
	addCorner(minValLbl, 7)
	addStroke(minValLbl, C.Outline, 1, C.OUT.Active)

	local plusBtn = mk("TextButton", {
		Size = UDim2.new(0, 30, 0, 28),
		BackgroundColor3 = C.CardAlt,
		Font = FONT_BOLD,
		TextSize = 15,
		TextColor3 = C.Text,
		Text = "+",
		LayoutOrder = 3,
		ZIndex = 25,
	}, stepBox)
	addCorner(plusBtn, 7)
	addStroke(plusBtn, C.Stroke, 1, 0.3)

	-- Быстрые пресеты минимума игроков (1 тап)
	local chipRow = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		ZIndex = 23,
	}, serverCard)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, chipRow)

	local MIN_PLAYER_PRESETS = {0, 5, 10, 12, 15, 20}
	local renderServers -- forward declaration

	paintMinPlayerBtns = function()
		local cur = math.max(0, math.floor(CFG.ServerMinPlayers or 0))
		setTxt(minValLbl, cur == 0 and tr("serverAny") or (tostring(cur) .. "+"))
		for i = 1, #MIN_PLAYER_PRESETS do
			local v = MIN_PLAYER_PRESETS[i]
			local b = UI.minPlayerBtns[v]
			if b then
				local sel = (cur == v)
				b.Text = (v == 0) and tr("serverAny") or (tostring(v) .. "+")
				tw(b, true, {
					BackgroundColor3 = sel and C.Accent or C.CardAlt,
					TextColor3 = sel and C.DarkText or C.Sub,
				})
				local st = b:FindFirstChildOfClass("UIStroke")
				if st then st.Transparency = sel and C.OUT.Active or C.OUT.Idle end
			end
		end
	end

	local function setMinPlayers(val)
		CFG.ServerMinPlayers = math.clamp(math.floor(val), 0, 99)
		saveConfig()
		paintMinPlayerBtns()
		if #State.allServers > 0 and renderServers then
			renderServers(NetOpt.filterServers(CFG.ServerMinPlayers), nil, 0)
		end
	end

	for i = 1, #MIN_PLAYER_PRESETS do
		local v = MIN_PLAYER_PRESETS[i]
		local b = mk("TextButton", {
			Size = UDim2.new(1 / #MIN_PLAYER_PRESETS, -3.5, 1, 0),
			BackgroundColor3 = C.CardAlt,
			Font = FONT_BOLD,
			TextSize = 10,
			TextColor3 = C.Sub,
			LayoutOrder = i,
			ZIndex = 24,
		}, chipRow)
		addCorner(b, 7)
		addStroke(b, C.Stroke, 1, 0.3)
		UI.minPlayerBtns[v] = b
		bind(b.Activated, function() setMinPlayers(v) end)
	end

	bind(minusBtn.Activated, function() setMinPlayers((CFG.ServerMinPlayers or 0) - 1) end)
	bind(plusBtn.Activated, function() setMinPlayers((CFG.ServerMinPlayers or 0) + 1) end)
	paintMinPlayerBtns()

	local btnRow = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundTransparency = 1,
		LayoutOrder = 3,
		ZIndex = 23,
	}, serverCard)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, btnRow)

	local scanBtn = mk("TextButton", {
		Size = UDim2.new(0.46, -4, 1, 0),
		BackgroundColor3 = C.Accent,
		Font = FONT_BOLD,
		TextSize = 11,
		TextColor3 = C.DarkText,
		LayoutOrder = 1,
		ZIndex = 24,
	}, btnRow)
	addCorner(scanBtn, 8)
	bindText(scanBtn, "scanServersBtn")

	local hopBestBtn = mk("TextButton", {
		Size = UDim2.new(0.32, -4, 1, 0),
		BackgroundColor3 = C.CardAlt,
		Font = FONT_BOLD,
		TextSize = 11,
		TextColor3 = C.Green,
		LayoutOrder = 2,
		ZIndex = 24,
	}, btnRow)
	addCorner(hopBestBtn, 8)
	addStroke(hopBestBtn, C.Stroke, 1, 0.3)
	bindText(hopBestBtn, "hopBestBtn")

	local rejoinBtn = mk("TextButton", {
		Size = UDim2.new(0.22, -4, 1, 0),
		BackgroundColor3 = C.CardAlt,
		Font = FONT_BOLD,
		TextSize = 11,
		TextColor3 = C.Text,
		LayoutOrder = 3,
		ZIndex = 24,
	}, btnRow)
	addCorner(rejoinBtn, 8)
	addStroke(rejoinBtn, C.Stroke, 1, 0.3)
	bindText(rejoinBtn, "rejoinBtn")

	local serverStatusLbl = mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Font = FONT_REG,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = C.Sub,
		LayoutOrder = 4,
		ZIndex = 23,
	}, serverCard)
	bindText(serverStatusLbl, "serverIdle")

	local serverListBox = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = false,
		LayoutOrder = 5,
		ZIndex = 23,
	}, serverCard)
	mk("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, serverListBox)

	local function clearServerConns()
		for i = 1, #State.serverConns do
			pcall(function() State.serverConns[i]:Disconnect() end)
		end
		table.clear(State.serverConns)
	end

	renderServers = function(list, err, cdSec)
		if err == "cooldown" then
			setTxt(serverStatusLbl, string.format(tr("serverCooldown"), cdSec or 5), C.Yellow)
			return
		end
		clearServerConns()
		for _, ch in ipairs(serverListBox:GetChildren()) do
			if ch:IsA("Frame") then ch:Destroy() end
		end
		if err and #list == 0 then
			serverListBox.Visible = false
			setTxt(serverStatusLbl, tr("serverErr"), C.Red)
			return
		end
		local minP = math.max(0, math.floor(CFG.ServerMinPlayers or 0))
		if #list == 0 then
			serverListBox.Visible = false
			if minP > 0 then
				setTxt(serverStatusLbl, string.format(tr("serverNoneMin"), minP), C.Yellow)
			else
				setTxt(serverStatusLbl, tr("serverNone"), C.Yellow)
			end
			return
		end
		local top = list[1]
		if minP > 0 then
			setTxt(serverStatusLbl, string.format(tr("serverFoundMin"), minP, #list, top.ping, top.playing, top.maxPlayers), C.Green)
		else
			setTxt(serverStatusLbl, string.format(tr("serverFound"), #list, top.ping, top.playing, top.maxPlayers), C.Green)
		end
		serverListBox.Visible = true
		local showN = math.min(4, #list)
		for i = 1, showN do
			local srv = list[i]
			local item = mk("Frame", {
				Size = UDim2.new(1, 0, 0, 34),
				BackgroundColor3 = C.CardAlt,
				LayoutOrder = i,
				ZIndex = 24,
			}, serverListBox)
			addCorner(item, 8)
			addStroke(item, C.Outline, 1, i == 1 and C.OUT.Active or C.OUT.Soft)

			mk("TextLabel", {
				Position = UDim2.new(0, 10, 0, 0),
				Size = UDim2.new(1, -82, 1, 0),
				BackgroundTransparency = 1,
				Font = FONT_MONO,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextColor3 = pingColor(srv.ping),
				Text = string.format("#%d · API ~%dms · %d/%d игроков", i, srv.ping, srv.playing, srv.maxPlayers),
				ZIndex = 25,
			}, item)

			local jBtn = mk("TextButton", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -5, 0.5, 0),
				Size = UDim2.new(0, 66, 0, 24),
				BackgroundColor3 = i == 1 and C.Accent or C.Card,
				Font = FONT_BOLD,
				TextSize = 11,
				TextColor3 = i == 1 and C.DarkText or C.Text,
				Text = tr("serverJoin"),
				ZIndex = 25,
			}, item)
			addCorner(jBtn, 6)
			State.serverConns[#State.serverConns + 1] = jBtn.Activated:Connect(function()
				showToast(string.format(tr("serverJoining"), srv.ping, srv.playing, srv.maxPlayers))
				NetOpt.joinServer(srv.id)
			end)
		end
	end

	bind(scanBtn.Activated, function()
		setTxt(serverStatusLbl, tr("serverScanning"), C.Accent)
		NetOpt.scanBestServers(renderServers)
	end)

	bind(hopBestBtn.Activated, function()
		local filtered = NetOpt.filterServers(CFG.ServerMinPlayers)
		if #filtered > 0 then
			local best = filtered[1]
			showToast(string.format(tr("serverJoining"), best.ping, best.playing, best.maxPlayers))
			NetOpt.joinServer(best.id)
		else
			setTxt(serverStatusLbl, tr("serverScanning"), C.Accent)
			NetOpt.scanBestServers(function(list, err, cd)
				renderServers(list, err, cd)
				if err ~= "cooldown" and #list > 0 then
					local best = list[1]
					showToast(string.format(tr("serverJoining"), best.ping, best.playing, best.maxPlayers))
					NetOpt.joinServer(best.id)
				end
			end)
		end
	end)

	bind(rejoinBtn.Activated, NetOpt.rejoin)

	-- Клиентские сетевые настройки (честные, без вмешательства в протокол)
	addToggleCard(page, "netMaster", "netMasterDesc", 6, function()
		return CFG.NetEnabled
	end, function(val)
		CFG.NetEnabled = val
		saveConfig()
		NetOpt.apply()
		updateNetBanner()
		showToast(tr(val and "toastNetOn" or "toastNetOff"))
	end)

	local function addNetToggle(cfgKey, tKey, dKey, order)
		addToggleCard(page, tKey, dKey, order, function()
			return CFG[cfgKey]
		end, function(val)
			CFG[cfgKey] = val
			saveConfig()
			NetOpt.apply()
			updateNetBanner()
		end)
	end

	addNetToggle("NetPacketDrain", "netPacketDrain", "netPacketDrainDesc", 7)
		addNetToggle("NetZeroReplicationLag", "netZeroLag", "netZeroLagDesc", 9)

	-- Честная пояснительная карточка ограничений
	local noteCard = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.CardAlt,
		LayoutOrder = 10,
		ZIndex = 22,
	}, page)
	addCorner(noteCard, 10)
	addStroke(noteCard, C.Stroke, 1, 0.35)
	mk("UIPadding", {
		PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
	}, noteCard)
	local noteLbl = mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Font = FONT_REG,
		TextSize = 11,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = C.Sub,
		ZIndex = 23,
	}, noteCard)
	bindText(noteLbl, "netNote")
end

-- ============================================================================
-- ВКЛАДКА 3: ОПТИМИЗАТОР ГРАФИКИ
-- ============================================================================
local function buildBoostTab()
	local page = makePage("boost")

	addSectionHeader(page, "presetsTitle", 1)

	local presetRow = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		ZIndex = 22,
	}, page)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, presetRow)

	local PRESET_DEFS = {
		{id = "off", key = "pOff"},
		{id = "balanced", key = "pBalanced"},
		{id = "ultra", key = "pUltra"},
		{id = "potato", key = "pPotato"},
	}

	paintPresets = function()
		for i = 1, #PRESET_DEFS do
			local pd = PRESET_DEFS[i]
			local b = UI.presetBtns[pd.id]
			if b then
				local act = (CFG.Preset == pd.id)
				tw(b, true, {
					BackgroundColor3 = act and C.Accent or C.Card,
					TextColor3 = act and C.DarkText or C.Text,
				})
				local st = b:FindFirstChildOfClass("UIStroke")
				if st then st.Transparency = act and C.OUT.Active or C.OUT.Idle end
			end
		end
	end

	for i = 1, #PRESET_DEFS do
		local pd = PRESET_DEFS[i]
		local b = mk("TextButton", {
			Size = UDim2.new(0.25, -4.5, 1, 0),
			BackgroundColor3 = C.Card,
			Font = FONT_BOLD,
			TextSize = 12,
			TextColor3 = C.Text,
			LayoutOrder = i,
			ZIndex = 23,
		}, presetRow)
		addCorner(b, 9)
		addStroke(b, C.Stroke, 1, 0.25)
		bindText(b, pd.key)
		UI.presetBtns[pd.id] = b

		bind(b.Activated, function()
			Boost.applyPreset(pd.id)
			paintPresets()
			if paintFrmButtons then paintFrmButtons() end
			refreshAllControls()
			showToast(string.format(tr("toastPreset"), tr(pd.key)))
		end)
	end
	paintPresets()

	addSectionHeader(page, "frmTitle", 3)

	local frmRow = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundTransparency = 1,
		LayoutOrder = 4,
		ZIndex = 22,
	}, page)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 5),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, frmRow)

	local FRM_OPTS = {0, 1, 2, 3, 5}
	paintFrmButtons = function()
		for i = 1, #FRM_OPTS do
			local v = FRM_OPTS[i]
			local b = UI.frmBtns[v]
			if b then
				local act = (CFG.FrmLevel == v)
				b.Text = (v == 0) and tr("frmAuto") or ("L" .. tostring(v))
				tw(b, true, {
					BackgroundColor3 = act and C.Accent or C.Card,
					TextColor3 = act and C.DarkText or C.Text,
				})
				local st = b:FindFirstChildOfClass("UIStroke")
				if st then st.Transparency = act and C.OUT.Active or C.OUT.Idle end
			end
		end
	end

	for i = 1, #FRM_OPTS do
		local v = FRM_OPTS[i]
		local b = mk("TextButton", {
			Size = UDim2.new(0.2, -4, 1, 0),
			BackgroundColor3 = C.Card,
			Font = FONT_BOLD,
			TextSize = 12,
			TextColor3 = C.Text,
			LayoutOrder = i,
			ZIndex = 23,
		}, frmRow)
		addCorner(b, 8)
		addStroke(b, C.Stroke, 1, 0.25)
		UI.frmBtns[v] = b
		bind(b.Activated, function()
			CFG.FrmLevel = v
			saveConfig()
			Boost.applyGlobals()
			paintFrmButtons()
			showToast(string.format(tr("toastFrm"), v == 0 and tr("frmAuto") or ("L" .. tostring(v))))
		end)
	end
	paintFrmButtons()

	local scanBar = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = C.CardAlt,
		LayoutOrder = 5,
		ZIndex = 22,
	}, page)
	addCorner(scanBar, 9)
	addStroke(scanBar, C.Stroke, 1, 0.3)

	local scanLbl = mk("TextLabel", {
		Position = UDim2.new(0, 10, 0, 0),
		Size = UDim2.new(1, -134, 1, 0),
		BackgroundTransparency = 1,
		Font = FONT_MED,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = C.Sub,
		ZIndex = 23,
	}, scanBar)

	local rescanBtn = mk("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.new(0, 120, 0, 26),
		BackgroundColor3 = C.Card,
		Font = FONT_BOLD,
		TextSize = 10,
		TextColor3 = C.Accent,
		ZIndex = 23,
	}, scanBar)
	addCorner(rescanBtn, 7)
	addStroke(rescanBtn, C.Outline, 1, C.OUT.Idle)
	bindText(rescanBtn, "rescan")

	onScanStatusChanged = function()
		if State.scanning then
			setTxt(scanLbl, string.format(tr("scanning"), State.scanProgress), C.Accent)
		else
			setTxt(scanLbl, string.format(tr("scanReady"), State.processedCount), C.Sub)
		end
	end
	onScanStatusChanged()

	bind(rescanBtn.Activated, function()
		showToast(tr("toastRescan"))
		Boost.applyAll()
	end)

	addSectionHeader(page, "togglesTitle", 6)

	local function addBoostToggle(cfgKey, titleKey, descKey, order, globalsOnly)
		addToggleCard(page, titleKey, descKey, order, function()
			return CFG[cfgKey]
		end, function(val)
			CFG[cfgKey] = val
			CFG.Preset = "custom"
			paintPresets()
			saveConfig()
			if globalsOnly then Boost.applyGlobals() else Boost.applyAll() end
		end)
	end

	addBoostToggle("NoShadows", "noShadows", "noShadowsDesc", 7, false)
	addBoostToggle("NoPostFx", "noPostFx", "noPostFxDesc", 8, true)
	addBoostToggle("LowLighting", "lowLighting", "lowLightingDesc", 9, true)
	addBoostToggle("NoGrassWater", "noGrassWater", "noGrassWaterDesc", 10, true)
	addBoostToggle("NoParticles", "noParticles", "noParticlesDesc", 11, false)
	addBoostToggle("SimpleMaterials", "simpleMaterials", "simpleMaterialsDesc", 12, false)
	addBoostToggle("NoTextures", "noTextures", "noTexturesDesc", 13, false)
	addBoostToggle("HideAccessories", "hideAccessories", "hideAccessoriesDesc", 14, false)
	addBoostToggle("NoDynamicLights", "noDynamicLights", "noDynamicLightsDesc", 15, false)
	addBoostToggle("LowRenderQuality", "lowQuality", "lowQualityDesc", 16, true)
	addBoostToggle("NoMsaa", "noMsaa", "noMsaaDesc", 17, true)
	addBoostToggle("AntiFreezeFlags", "antiFreezeFlags", "antiFreezeFlagsDesc", 18, true)
	addToggleCard(page, "watchNew", "watchNewDesc", 19, function()
		return CFG.WatchNewObjects
	end, function(val)
		CFG.WatchNewObjects = val
		Boost.syncWatchers()
		saveConfig()
	end)
end

-- ============================================================================
-- ВКЛАДКА 4: HUD, ЧЕСТНАЯ ДИАГНОСТИКА И ВЫГРУЗКА
-- ============================================================================
local stopAll

local function buildHudTab()
	local page = makePage("hud")

	addSectionHeader(page, "hudTitle", 1)

	addToggleCard(page, "showHud", "showHudDesc", 2, function()
		return CFG.ShowHud
	end, function(val)
		CFG.ShowHud = val
		UI.hudPill.Visible = val
		saveConfig()
	end)

	addToggleCard(page, "hudExtra", "hudExtraDesc", 3, function()
		return CFG.HudExtra
	end, function(val)
		CFG.HudExtra = val
		UI.hudMsLbl.Visible = val
		UI.hudPingLbl.Visible = val
		saveConfig()
	end)

	addToggleCard(page, "showGraph", "showGraphDesc", 4, function()
		return CFG.ShowGraph
	end, function(val)
		CFG.ShowGraph = val
		if UI.fpsGraphCard then UI.fpsGraphCard.Visible = val end
		if UI.pingGraphCard then UI.pingGraphCard.Visible = val end
		saveConfig()
	end)

	addToggleCard(page, "uiAnim", "uiAnimDesc", 5, function()
		return CFG.Animations
	end, function(val)
		CFG.Animations = val
		saveConfig()
	end)

	addToggleCard(page, "showHints", "showHintsDesc", 6, function()
		return CFG.ShowHints
	end, function(val)
		CFG.ShowHints = val
		setHintsVisible(val)
		saveConfig()
	end)

	addSectionHeader(page, "hudScale", 7)

	local scaleRow = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundTransparency = 1,
		LayoutOrder = 8,
		ZIndex = 22,
	}, page)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, scaleRow)

	local SCALES = {0.85, 1.0, 1.15, 1.3}
	paintScaleBtns = function()
		for i = 1, #SCALES do
			local sc = SCALES[i]
			local b = UI.scaleBtns[i]
			local act = math.abs(CFG.HudScale - sc) < 0.02
			tw(b, true, {
				BackgroundColor3 = act and C.Accent or C.Card,
				TextColor3 = act and C.DarkText or C.Text,
			})
		end
	end

	for i = 1, #SCALES do
		local sc = SCALES[i]
		local b = mk("TextButton", {
			Size = UDim2.new(0.25, -4.5, 1, 0),
			BackgroundColor3 = C.Card,
			Font = FONT_BOLD,
			TextSize = 12,
			TextColor3 = C.Text,
			Text = math.floor(sc * 100 + 0.5) .. "%",
			LayoutOrder = i,
			ZIndex = 23,
		}, scaleRow)
		addCorner(b, 9)
		addStroke(b, C.Stroke, 1, 0.25)
		UI.scaleBtns[i] = b
		bind(b.Activated, function()
			CFG.HudScale = sc
			UI.hudScaleObj.Scale = sc
			clampHudPosition()
			paintScaleBtns()
			saveConfig()
		end)
	end
	paintScaleBtns()

	local resetPosBtn = mk("TextButton", {
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundColor3 = C.Card,
		Font = FONT_BOLD,
		TextSize = 12,
		TextColor3 = C.Text,
		LayoutOrder = 9,
		ZIndex = 22,
	}, page)
	addCorner(resetPosBtn, 10)
	addStroke(resetPosBtn, C.Stroke, 1, 0.25)
	bindText(resetPosBtn, "resetHudPos")
	bind(resetPosBtn.Activated, function()
		CFG.HudPosX = 0.03
		CFG.HudPosY = 0.10
		clampHudPosition()
		saveConfig()
		showToast(tr("toastHudReset"))
	end)

	-- ===== ПАМЯТЬ И ПРОФИЛИ =====
	addSectionHeader(page, "memTitle", 10)

	local memStatusBar = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = C.CardAlt,
		LayoutOrder = 11,
		ZIndex = 22,
	}, page)
	addCorner(memStatusBar, 9)
	addStroke(memStatusBar, C.Stroke, 1, 0.35)
	local memDot = mk("Frame", {
		Position = UDim2.new(0, 10, 0.5, -4),
		Size = UDim2.new(0, 8, 0, 8),
		BackgroundColor3 = Env.canFile and C.Green or C.Yellow,
		ZIndex = 23,
	}, memStatusBar)
	addCorner(memDot, 4)
	local memStatusLbl = mk("TextLabel", {
		Position = UDim2.new(0, 24, 0, 0),
		Size = UDim2.new(1, -34, 1, 0),
		BackgroundTransparency = 1,
		Font = FONT_MED,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = C.Text,
		ZIndex = 23,
	}, memStatusBar)

	updateMemStatus = function()
		local tpTxt = Env.queueOnTeleport ~= nil and tr("yes") or tr("no")
		memDot.BackgroundColor3 = Env.canFile and C.Green or C.Yellow
		setTxt(memStatusLbl, string.format(tr(Env.canFile and "memStatusFile" or "memStatusRam"), tpTxt))
	end
	updateMemStatus()

	addToggleCard(page, "autoSave", "autoSaveDesc", 12, function()
		return CFG.AutoSave
	end, function(val)
		CFG.AutoSave = val
		saveConfigNow(true)
	end)

	addToggleCard(page, "autoExecHop", "autoExecHopDesc", 13, function()
		return CFG.AutoExecOnHop
	end, function(val)
		CFG.AutoExecOnHop = val
		saveConfig()
	end)

	local function applyAllFromConfig()
		Unlocker.resetPacing()
		Unlocker.apply()
		NetOpt.apply()
		Boost.applyAll()
		UI.hudPill.Visible = CFG.ShowHud
		UI.hudMsLbl.Visible = CFG.HudExtra
		UI.hudPingLbl.Visible = CFG.HudExtra
		UI.hudScaleObj.Scale = CFG.HudScale
		if UI.fpsGraphCard then UI.fpsGraphCard.Visible = CFG.ShowGraph end
		if UI.pingGraphCard then UI.pingGraphCard.Visible = CFG.ShowGraph end
		setHintsVisible(CFG.ShowHints)
		clampHudPosition()
		if paintCapButtons then paintCapButtons() end
		if paintMinPlayerBtns then paintMinPlayerBtns() end
		if paintPresets then paintPresets() end
		if paintFrmButtons then paintFrmButtons() end
		if paintScaleBtns then paintScaleBtns() end
		if updateApiBanner then updateApiBanner() end
		if updateNetBanner then updateNetBanner() end
		if updateDiagCard then updateDiagCard() end
		refreshAllControls()
	end

	-- 3 слота профилей в памяти
	local slotsCard = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.Card,
		LayoutOrder = 14,
		ZIndex = 22,
	}, page)
	addCorner(slotsCard, 11)
	addStroke(slotsCard, C.Stroke, 1, 0.3)
	mk("UIPadding", {
		PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
	}, slotsCard)
	mk("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, slotsCard)

	paintSlots = function()
		for slot = 1, 3 do
			local lbl = UI.slotDescLbls[slot]
			if lbl then
				local snap = MemData.profiles[tostring(slot)]
				if type(snap) == "table" then
					local capTxt = (snap.TargetFps == 0) and tr("maxLabel") or tostring(snap.TargetFps or 120)
					local pTxt = tostring(snap.Preset or "custom")
					setTxt(lbl, string.format("%s · %s FPS · %s", string.format(tr("slotLabel"), slot), capTxt, pTxt), C.Text)
				else
					setTxt(lbl, string.format("%s · %s", string.format(tr("slotLabel"), slot), tr("slotEmpty")), C.Sub)
				end
			end
		end
	end

	for slot = 1, 3 do
		local row = mk("Frame", {
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundColor3 = C.CardAlt,
			LayoutOrder = slot,
			ZIndex = 23,
		}, slotsCard)
		addCorner(row, 8)
		addStroke(row, C.Stroke, 1, 0.35)

		local infoLbl = mk("TextLabel", {
			Position = UDim2.new(0, 10, 0, 0),
			Size = UDim2.new(1, -132, 1, 0),
			BackgroundTransparency = 1,
			Font = FONT_MED,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = C.Sub,
			ZIndex = 24,
		}, row)
		UI.slotDescLbls[slot] = infoLbl

		local saveB = mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -64, 0.5, 0),
			Size = UDim2.new(0, 56, 0, 24),
			BackgroundColor3 = C.Card,
			Font = FONT_BOLD,
			TextSize = 10,
			TextColor3 = C.Accent,
			ZIndex = 24,
		}, row)
		addCorner(saveB, 6)
		addStroke(saveB, C.Outline, 1, C.OUT.Idle)
		bindText(saveB, "slotSave")

		local loadB = mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -5, 0.5, 0),
			Size = UDim2.new(0, 54, 0, 24),
			BackgroundColor3 = C.Accent,
			Font = FONT_BOLD,
			TextSize = 10,
			TextColor3 = C.DarkText,
			ZIndex = 24,
		}, row)
		addCorner(loadB, 6)
		bindText(loadB, "slotLoad")

		bind(saveB.Activated, function()
			saveProfileSlot(slot)
			paintSlots()
			showToast(string.format(tr("toastSlotSaved"), slot))
		end)
		bind(loadB.Activated, function()
			if loadProfileSlot(slot) then
				applyAllFromConfig()
				showToast(string.format(tr("toastSlotLoaded"), slot))
			else
				showToast(string.format(tr("toastSlotEmpty"), slot))
			end
		end)
	end
	paintSlots()

	local memBtnRow = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundTransparency = 1,
		LayoutOrder = 15,
		ZIndex = 22,
	}, page)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, memBtnRow)

	local saveNowBtn = mk("TextButton", {
		Size = UDim2.new(0.5, -3, 1, 0),
		BackgroundColor3 = C.Accent,
		Font = FONT_BOLD,
		TextSize = 11,
		TextColor3 = C.DarkText,
		LayoutOrder = 1,
		ZIndex = 23,
	}, memBtnRow)
	addCorner(saveNowBtn, 8)
	addStroke(saveNowBtn, C.Outline, 1, C.OUT.Active)
	bindText(saveNowBtn, "saveNowBtn")
	bind(saveNowBtn.Activated, function()
		saveConfigNow(true)
		showToast(tr("toastSaved"))
	end)

	local resetMemBtn = mk("TextButton", {
		Size = UDim2.new(0.5, -3, 1, 0),
		BackgroundColor3 = C.CardAlt,
		Font = FONT_MED,
		TextSize = 11,
		TextColor3 = C.Yellow,
		LayoutOrder = 2,
		ZIndex = 23,
	}, memBtnRow)
	addCorner(resetMemBtn, 8)
	addStroke(resetMemBtn, C.Stroke, 1, 0.3)
	bindText(resetMemBtn, "resetMemBtn")
	bind(resetMemBtn.Activated, function()
		if not UI.resetArmed then
			UI.resetArmed = true
			resetMemBtn.Text = tr("resetMemConfirm")
			resetMemBtn.BackgroundColor3 = C.DangerBg
			task.delay(3.0, function()
				if State.alive and UI.resetArmed then
					UI.resetArmed = false
					resetMemBtn.Text = tr("resetMemBtn")
					resetMemBtn.BackgroundColor3 = C.CardAlt
				end
			end)
			return
		end
		UI.resetArmed = false
		resetMemBtn.Text = tr("resetMemBtn")
		resetMemBtn.BackgroundColor3 = C.CardAlt
		resetMemory()
		Bench.runA, Bench.runB = nil, nil
		if Bench.onUpdate then Bench.onUpdate() end
		paintSlots()
		applyAllFromConfig()
		showToast(tr("toastReset"))
	end)

	addSectionHeader(page, "diagTitle", 16)

	local diagCard = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.Card,
		LayoutOrder = 17,
		ZIndex = 22,
	}, page)
	addCorner(diagCard, 11)
	addStroke(diagCard, C.Stroke, 1, 0.3)
	mk("UIPadding", {
		PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
		PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14),
	}, diagCard)
	mk("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, diagCard)

	local diagLbl = mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Font = FONT_MONO,
		TextSize = 11,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = C.Text,
		LayoutOrder = 1,
		ZIndex = 23,
	}, diagCard)

	local tipLbl = mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Font = FONT_REG,
		TextSize = 11,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = C.Sub,
		LayoutOrder = 2,
		ZIndex = 23,
	}, diagCard)
	bindText(tipLbl, "tipMobile")

	updateDiagCard = function()
		local yn = function(ok) return ok and tr("yes") or tr("no") end
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.zero
		local capRead = Unlocker.readCap()
		local capStr = capRead ~= nil and tostring(capRead) or "N/A"
		local jobShort = type(game.JobId) == "string" and #game.JobId >= 8 and game.JobId:sub(1, 8) or "local"
		local appFlags, verFlags, unrFlags = FFlagMgr.stats()
		local flagInfo
		if Env.setfflag == nil then
			flagInfo = yn(false)
		elseif Env.getfflag ~= nil then
			flagInfo = string.format("%s (%d ver / %d set)", yn(true), verFlags, appFlags)
		else
			flagInfo = string.format("%s (%d unverified · no getfflag)", yn(true), appFlags)
		end
		local restoreStr = (Env.getfflag ~= nil and unrFlags == 0) and "Exact"
			or (unrFlags > 0 and ("Partial (" .. tostring(unrFlags) .. " unknown)") or "Unverified")
		setTxt(diagLbl, table.concat({
			"setfpscap: " .. yn(Env.setfpscap ~= nil) .. "  |  getfpscap: " .. capStr,
			"setfflag: " .. flagInfo .. "  |  Restore: " .. restoreStr,
			"hiddenProp: " .. yn(Env.sethiddenproperty ~= nil) .. "  |  NetAPI: " .. yn(Env.networkSettings ~= nil),
			"HTTP: " .. yn(Env.httpRequest ~= nil) .. "  |  Memory: " .. (Env.canFile and "File" or "RAM") .. "  |  AutoHop: " .. yn(Env.queueOnTeleport ~= nil),
			string.format("Screen: %dx%d  |  Server: %s  |  CPU%%: N/A (Luau)", math.floor(vp.X), math.floor(vp.Y), jobShort),
		}, "\n"))
	end

	local unloadArmedBg = C.DangerBg:Lerp(C.Red, 0.28)
	local unloadBtn = mk("TextButton", {
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundColor3 = C.DangerBg,
		Font = FONT_BOLD,
		TextSize = 13,
		TextColor3 = C.Danger,
		LayoutOrder = 18,
		ZIndex = 22,
	}, page)
	addCorner(unloadBtn, 8)
	addStroke(unloadBtn, C.Outline, 1, C.OUT.Idle)
	bindText(unloadBtn, "unloadBtn")

	bind(unloadBtn.Activated, function()
		if not UI.unloadArmed then
			UI.unloadArmed = true
			unloadBtn.Text = tr("unloadConfirm")
			unloadBtn.BackgroundColor3 = unloadArmedBg
			task.delay(3.0, function()
				if State.alive and UI.unloadArmed then
					UI.unloadArmed = false
					unloadBtn.Text = tr("unloadBtn")
					unloadBtn.BackgroundColor3 = C.DangerBg
				end
			end)
			return
		end
		stopAll(true)
	end)
end

-- This network-only build creates no FPS unlocker, graphics optimizer or FPS HUD pages.
buildNetTab()

-- ============================================================================
-- Управление окном, сменой языка, внешний контроллер и полная очистка ресурсов
-- ============================================================================
setMenuOpen = function(open, silent)
	local isOpen = (open == true)
	State.menuOpen = isOpen
	CFG.MenuOpen = isOpen
	if UI.mainWin then UI.mainWin.Visible = isOpen end
	if UI.hudStroke then
		UI.hudStroke.Color = C.Outline
		UI.hudStroke.Transparency = isOpen and C.OUT.Active or C.OUT.Window
	end
	if isOpen then
		updateWindowSize()
		if updateDiagCard then updateDiagCard() end
		if updateApiBanner then updateApiBanner() end
		if updateNetBanner then updateNetBanner() end
		if updateMemStatus then updateMemStatus() end
	else
		if UI.hintOverlay then
			UI.hintOverlay.Visible = false
			UI.activeHintKey = nil
		end
	end
	if not silent then saveConfig() end
end

-- Контроллер Appearance: скрывает/показывает весь FPS UI, не останавливая модуль и его циклы.
UI.externalSetMenuOpen = function(open)
	if not State.alive then return false end
	local nextOpen = (open == nil) and (not State.menuOpen) or (open == true)
	if nextOpen then
		UI.gui.Enabled = true
		setMenuOpen(true, true)
	else
		setMenuOpen(false, true)
		UI.gui.Enabled = false
	end
	return true
end

UI.externalIsMenuOpen = function()
	return State.alive and State.menuOpen or false
end

bind(UI.minBtn.Activated, function()
	if not C.HasMainTheme and not CFG.ShowHud then
		CFG.ShowHud = true
		UI.hudPill.Visible = true
		refreshAllControls()
	end
	setMenuOpen(false)
end)

bind(UI.langBtn.Activated, function()
	CFG.Lang = (CFG.Lang == "ru") and "en" or "ru"
	UI.langBtn.Text = string.upper(CFG.Lang)
	for i = 1, #UI.textBindings do
		local b = UI.textBindings[i]
		b.lbl.Text = tr(b.key)
	end
	if paintCapButtons then paintCapButtons() end
	if paintMinPlayerBtns then paintMinPlayerBtns() end
	if paintFrmButtons then paintFrmButtons() end
	if paintSlots then paintSlots() end
	if updateApiBanner then updateApiBanner() end
	if updateNetBanner then updateNetBanner() end
	if updateDiagCard then updateDiagCard() end
	if updateMemStatus then updateMemStatus() end
	if onScanStatusChanged then onScanStatusChanged() end
	if Bench.onUpdate then Bench.onUpdate() end
	if UI.hintOverlay and UI.hintOverlay.Visible and UI.activeHintKey then
		showHint(UI.activeHintKey)
	end
	saveConfig()
end)

stopAll = function(restoreVisuals)
	if not State.alive then return end
	State.alive = false
	Bench.active = false
	saveConfigNow()

	if State.afk3dOff then
		pcall(RunService.Set3dRenderingEnabled, RunService, true)
	end
	if State.camConn then State.camConn:Disconnect(); State.camConn = nil end
	if State.dragMoveConn then State.dragMoveConn:Disconnect(); State.dragMoveConn = nil end
	if State.dragEndConn then State.dragEndConn:Disconnect(); State.dragEndConn = nil end
	for i = 1, #State.serverConns do
		pcall(function() State.serverConns[i]:Disconnect() end)
	end
	table.clear(State.serverConns)
	for i = 1, #State.conns do
		pcall(function() State.conns[i]:Disconnect() end)
	end
	table.clear(State.conns)

	if restoreVisuals ~= false then
		-- This network-only build must never alter or reset the user's FPS cap or graphics.
		NetOpt.restore()
		FFlagMgr.resetAll()
	else
		if queueHbConn then queueHbConn:Disconnect(); queueHbConn = nil end
		if wsAddedConn then wsAddedConn:Disconnect(); wsAddedConn = nil end
		if lightAddedConn then lightAddedConn:Disconnect(); lightAddedConn = nil end
	end

	local function clearExports(tbl)
		if type(tbl) ~= "table" then return end
		if tbl.UnicraseFPS_Stop == stopAll then tbl.UnicraseFPS_Stop = nil end
		if tbl.UnicraseFPS_SetMenuOpen == UI.externalSetMenuOpen then tbl.UnicraseFPS_SetMenuOpen = nil end
		if tbl.UnicraseFPS_IsMenuOpen == UI.externalIsMenuOpen then tbl.UnicraseFPS_IsMenuOpen = nil end
		if tbl.UnicraseFPS_Mode == "ping-only" then tbl.UnicraseFPS_Mode = nil end
	end
	clearExports(_G)
	if Env.memRoot ~= _G then clearExports(Env.memRoot) end
	pcall(function() UI.gui:Destroy() end)
end

local function registerExports(tbl)
	if type(tbl) ~= "table" then return end
	tbl.UnicraseFPS_Stop = stopAll
	tbl.UnicraseFPS_SetMenuOpen = UI.externalSetMenuOpen
	tbl.UnicraseFPS_IsMenuOpen = UI.externalIsMenuOpen
	tbl.UnicraseFPS_Mode = "ping-only"
end
registerExports(_G)
if Env.memRoot ~= _G then registerExports(Env.memRoot) end

-- ============================================================================
-- Авто-удержание + Анти-фриз стабилизатор + адаптивный цикл телеметрии
-- ============================================================================
bind(UserInputService.WindowFocused, function()
	if not State.alive then return end
	State.ignoreSpikeUntil = os.clock() + 0.65
	task.defer(function()
		if CFG.Enabled and CFG.AutoReapply then Unlocker.apply() end
		if CFG.NetEnabled then NetOpt.apply() end
	end)
end)

local function renderTelemetry()
	local hasFps = Metrics.curFps ~= nil and Metrics.avgFps ~= nil and Metrics.frameMs ~= nil
	local curInt = hasFps and math.floor(Metrics.curFps + 0.5) or nil
	local avgInt = hasFps and math.floor(Metrics.avgFps + 0.5) or nil
	local lowInt = (hasFps and Metrics.low1Fps) and math.floor(Metrics.low1Fps + 0.5) or nil
	local ms10 = hasFps and math.floor(Metrics.frameMs * 10 + 0.5) or nil
	local pingInt = Metrics.pingMs ~= nil and math.floor(Metrics.pingMs + 0.5) or nil
	local jitterInt = math.floor(Metrics.jitterMs + 0.5)
	local ramInt = Metrics.ramMb ~= nil and math.floor(Metrics.ramMb + 0.5) or nil
	local fCol = hasFps and fpsColor(Metrics.curFps) or C.Sub
	local pCol = pingInt ~= nil and pingColor(Metrics.pingMs) or C.Sub

	if CFG.ShowHud then
		if UI.hudDot.BackgroundColor3 ~= fCol then UI.hudDot.BackgroundColor3 = fCol end
		if UI.lastHudFps ~= curInt then
			UI.lastHudFps = curInt
			setTxt(UI.hudFpsLbl, curInt and (curInt .. " FPS") or "-- FPS", fCol)
		elseif UI.hudFpsLbl.TextColor3 ~= fCol then
			UI.hudFpsLbl.TextColor3 = fCol
		end
		if CFG.HudExtra then
			if UI.lastHudMs10 ~= ms10 then
				UI.lastHudMs10 = ms10
				setTxt(UI.hudMsLbl, ms10 and string.format("%.1fms", ms10 * 0.1) or "--ms")
			end
			local pKey = pingInt or -1
			if UI.lastHudPing ~= pKey then
				UI.lastHudPing = pKey
				setTxt(UI.hudPingLbl, pingInt and (pingInt .. "ms") or "N/A", pCol)
			elseif UI.hudPingLbl.TextColor3 ~= pCol then
				UI.hudPingLbl.TextColor3 = pCol
			end
		end
	end

	if State.afk3dOff then
		setTxt(UI.afkStatsLbl, string.format(
			"%s FPS · %s ms · %s MB",
			curInt and tostring(curInt) or "--",
			pingInt and tostring(pingInt) or "N/A",
			ramInt and tostring(ramInt) or "--"
		))
	end

	if not State.menuOpen then return end

	setTxt(UI.headerFpsBadge, curInt and tostring(curInt) or "--", fCol)

	if State.activeTab == "fps" then
		local bannerSig = (avgInt or -1) .. ":" .. (Metrics.maxFps and math.floor(Metrics.maxFps + 0.5) or -1)
			.. ":" .. (CFG.Enabled and "1" or "0") .. ":" .. tostring(CFG.TargetFps)
			.. ":" .. tostring(State.pacingCap or 0) .. ":" .. (CFG.VsyncHeadroom and "1" or "0")
			.. ":" .. State.activeMethod .. ":" .. CFG.Lang .. ":" .. ((os.clock() - State.capAppliedAt) > 2.5 and "1" or "0")
		if bannerSig ~= State.lastBannerSig then
			State.lastBannerSig = bannerSig
			updateApiBanner()
		end
		setTxt(UI.tileCurFps, curInt and tostring(curInt) or "--", fCol)
		setTxt(UI.tileAvgFps, avgInt and tostring(avgInt) or "--", hasFps and fpsColor(Metrics.avgFps) or C.Sub)
		setTxt(UI.tileLow, lowInt and tostring(lowInt) or "--", (hasFps and Metrics.low1Fps) and fpsColor(Metrics.low1Fps) or C.Sub)
		setTxt(UI.tileMs, hasFps and string.format("%.1f", Metrics.frameMs) or "--")
		setTxt(UI.tileStdMs, hasFps and string.format("±%.1f/%d", Metrics.frameStdMs, Metrics.stutters) or "--",
			not hasFps and C.Sub or (Metrics.stutters == 0 and C.Green or (Metrics.stutters <= 3 and C.Yellow or C.Red)))
		setTxt(UI.tileInput, Metrics.inputToFrameMs and string.format("%.1fms", Metrics.inputToFrameMs) or "--", C.Accent)
		setTxt(UI.tileHb, Metrics.hbMs and string.format("%.1f", Metrics.hbMs) or "N/A", C.Sub)
		setTxt(UI.tileRam, ramInt and tostring(ramInt) or "--")

		if CFG.ShowGraph then
			if Metrics.minFps ~= nil and Metrics.maxFps ~= nil then
				local eff = Unlocker.effectiveTarget()
				local scaleTop = math.max(65, Metrics.maxFps * 1.15, (eff > 0 and eff or 120))
				UI.fpsRefLine.Position = UDim2.new(0, 0, 1 - math.clamp(60 / scaleTop, 0.05, 0.95), 0)
				setTxt(UI.fpsRangeLbl, string.format("min %d · max %d", math.floor(Metrics.minFps + 0.5), math.floor(Metrics.maxFps + 0.5)))

				local hIdx = Metrics.histIdx
				for i = 1, GRAPH_POINTS do
					local sampleIdx = ((hIdx + i - 1) % GRAPH_POINTS) + 1
					local v = Metrics.fpsHist[sampleIdx]
					local bar = UI.fpsBars[i]
					if v > 0 then
						if not bar.Visible then bar.Visible = true end
						local h = math.clamp(v / scaleTop, 0.06, 1)
						local hQ = math.floor(h * 100 + 0.5)
						if UI.fpsBarH[i] ~= hQ then
							UI.fpsBarH[i] = hQ
							bar.Size = UDim2.new(1 / GRAPH_POINTS, -2, h, 0)
						end
						local col = fpsColor(v)
						if UI.fpsBarCol[i] ~= col then
							UI.fpsBarCol[i] = col
							bar.BackgroundColor3 = col
						end
					elseif bar.Visible then
						bar.Visible = false
						UI.fpsBarH[i] = -1
					end
				end
			else
				setTxt(UI.fpsRangeLbl, "--")
			end
		end
	elseif State.activeTab == "net" then
		setTxt(UI.netTilePing, pingInt and tostring(pingInt) or "N/A", pCol)
		setTxt(UI.netTileJitter, pingInt and tostring(jitterInt) or "--",
			not pingInt and C.Sub or (jitterInt <= 12 and C.Green or (jitterInt <= 30 and C.Yellow or C.Red)))
		setTxt(UI.netTileSpikes, tostring(Metrics.pingSpikes), Metrics.pingSpikes == 0 and C.Green or C.Yellow)
		setTxt(UI.netTileIn, Metrics.recvKbps and string.format("%.0f", Metrics.recvKbps) or "--")
		setTxt(UI.netTileOut, Metrics.sendKbps and string.format("%.0f", Metrics.sendKbps) or "--")

		if CFG.ShowGraph then
			if Metrics.minPing ~= nil and Metrics.maxPing ~= nil and Metrics.pingHistFilled > 0 then
				local scaleTop = math.max(120, Metrics.maxPing * 1.15)
				setTxt(UI.pingRangeLbl, string.format("min %d · max %d ms", math.floor(Metrics.minPing + 0.5), math.floor(Metrics.maxPing + 0.5)))
				local hIdx = Metrics.histIdx
				for i = 1, GRAPH_POINTS do
					local sampleIdx = ((hIdx + i - 1) % GRAPH_POINTS) + 1
					local v = Metrics.pingHist[sampleIdx]
					local bar = UI.pingBars[i]
					if v > 0 then
						if not bar.Visible then bar.Visible = true end
						local h = math.clamp(v / scaleTop, 0.06, 1)
						local hQ = math.floor(h * 100 + 0.5)
						if UI.pingBarH[i] ~= hQ then
							UI.pingBarH[i] = hQ
							bar.Size = UDim2.new(1 / GRAPH_POINTS, -2, h, 0)
						end
						local col = pingColor(v)
						if UI.pingBarCol[i] ~= col then
							UI.pingBarCol[i] = col
							bar.BackgroundColor3 = col
						end
					elseif bar.Visible then
						bar.Visible = false
						UI.pingBarH[i] = -1
					end
				end
			else
				setTxt(UI.pingRangeLbl, "--")
			end
		end
	elseif State.activeTab == "hud" then
		local now = os.clock()
		if updateDiagCard and (now - UI.lastDiagAt >= 1.0) then
			UI.lastDiagAt = now
			updateDiagCard()
		end
	end
end

task.spawn(function()
	local PACING_TIERS = {30, 45, 60, 90, 120, 144, 240}
	local elapsedWatchdog = 0
	local elapsedNoRead = 0
	local elapsedRepl = 0
	while State.alive do
		local step = (State.menuOpen or Bench.active) and 0.25 or (CFG.ShowHud and 0.50 or 1.0)
		task.wait(step)
		if not State.alive then break end

		recomputeMetrics()
		renderTelemetry()

		elapsedWatchdog += step
		if CFG.AutoReapply and CFG.Enabled and elapsedWatchdog >= 3.0 then
			elapsedWatchdog = 0
			local cur = Unlocker.readCap()
			if cur == nil then
				elapsedNoRead += 3.0
				if elapsedNoRead >= 15.0 then
					elapsedNoRead = 0
					Unlocker.apply()
				end
			else
				elapsedNoRead = 0
				local sched = Unlocker.scheduledCap()
				local expected = (sched == 0) and (State.workingUncapped or 0) or sched
				if math.abs(cur - expected) > 1.5 then Unlocker.apply() end
			end
		end

		elapsedRepl += step
		if CFG.NetEnabled and CFG.NetZeroReplicationLag and Env.networkSettings and elapsedRepl >= 6.0 then
			elapsedRepl = 0
			pcall(setReplLag, 0)
		end

		-- Анти-фриз стабилизатор фреймпейсинга (консервативный: 15с триггер, пол 60 FPS для ≥90, кулдаун 30–60с против осцилляции)
		if CFG.SmoothPacing and CFG.Enabled and not State.afk3dOff and not State.scanning and not Bench.active and Metrics.avgFps ~= nil and Metrics.ringFilled >= MIN_LOW1_SAMPLES then
			local nowP = os.clock()
			local eff = Unlocker.effectiveTarget()
			local userMax = (CFG.TargetFps == 0) and 240 or CFG.TargetFps
			local activeGoal = (eff == 0) and 240 or eff
			local minFloor = (userMax >= 90) and 60 or 30
			local severeDrop = (Metrics.avgFps < activeGoal * 0.72) or (Metrics.frameStdMs > 7.5 and Metrics.stutters >= 5)

			if severeDrop then
				State.pacingBadTime += step
				State.pacingGoodTime = 0
				if State.pacingBadTime >= 15.0 and activeGoal > minFloor then
					State.pacingBadTime = 0
					local newTier = nil
					-- Понижаем строго на 1 ближайшую ступень, не ниже minFloor
					for i = #PACING_TIERS, 1, -1 do
						local t = PACING_TIERS[i]
						if t < activeGoal and t >= minFloor then
							newTier = t
							break
						end
					end
					if newTier and newTier ~= State.pacingCap then
						local failedFast = (State.pacingLastStepUpAt > 0 and (nowP - State.pacingLastStepUpAt) < 20.0)
						State.pacingCooldownUntil = nowP + (failedFast and 60.0 or 30.0)
						State.pacingCap = newTier
						Unlocker.apply()
						if updateApiBanner then updateApiBanner() end
						showToast(string.format(tr("toastPacing"), newTier))
					end
				end
			else
				State.pacingBadTime = math.max(0, State.pacingBadTime - step * 2)
				if State.pacingCap ~= nil and State.pacingCap < userMax and nowP >= State.pacingCooldownUntil then
					if Metrics.avgFps >= State.pacingCap * 0.96 and Metrics.frameStdMs < 2.2 and Metrics.stutters == 0 then
						State.pacingGoodTime += step
						if State.pacingGoodTime >= 15.0 then
							State.pacingGoodTime = 0
							local nextUp = userMax
							for i = 1, #PACING_TIERS do
								if PACING_TIERS[i] > State.pacingCap then
									nextUp = math.min(userMax, PACING_TIERS[i])
									break
								end
							end
							State.pacingLastStepUpAt = nowP
							State.pacingCap = (nextUp >= userMax and CFG.TargetFps ~= 0) and nil or nextUp
							Unlocker.apply()
							if updateApiBanner then updateApiBanner() end
							showToast(string.format(tr("toastPacing"), Unlocker.effectiveTarget()))
						end
					else
						State.pacingGoodTime = 0
					end
				end
			end
		end

		if CFG.AdaptiveBoost and not State.afk3dOff and not State.scanning and Metrics.avgFps ~= nil then
			local eff = Unlocker.effectiveTarget()
			local goal = (CFG.Enabled and eff > 0) and math.min(eff, 120) or 60
			if Metrics.avgFps < goal * 0.72 then
				State.adaptiveLowTime += step
				if State.adaptiveLowTime >= 5.0 then
					State.adaptiveLowTime = 0
					local nextPreset = nil
					if CFG.Preset == "off" then nextPreset = "balanced"
					elseif CFG.Preset == "balanced" then nextPreset = "ultra"
					elseif CFG.Preset == "ultra" and Metrics.avgFps < 32 then nextPreset = "potato" end
					if nextPreset then
						Boost.applyPreset(nextPreset)
						if paintPresets then paintPresets() end
						if paintFrmButtons then paintFrmButtons() end
						refreshAllControls()
						local pKey = (nextPreset == "balanced" and "pBalanced")
							or (nextPreset == "ultra" and "pUltra") or "pPotato"
						showToast(string.format(tr("toastAdaptive"), tr(pKey)))
					end
				end
			else
				State.adaptiveLowTime = math.max(0, State.adaptiveLowTime - step * 2)
			end
		end
	end
end)

-- ============================================================================
-- Запуск
-- ============================================================================
NetOpt.apply()
if updateNetBanner then updateNetBanner() end
selectTab("net", true)
UI.hudPill.Visible = false
setMenuOpen(CFG.MenuOpen ~= false, true)
