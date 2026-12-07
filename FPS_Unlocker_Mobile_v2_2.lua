-- UNICRASE FPS — Bounded FPS cap and mobile frame-pacing tools (v2.3.0)
-- Лимит FPS до 60, локальные графические настройки, телеметрия и A/B замер (мобильный интерфейс)
-- Запуск: loadstring(game:HttpGet("..."))()

if not game:IsLoaded() then
	pcall(function() game.Loaded:Wait() end)
end

do
	local okG, genv = pcall(function() return type(getgenv) == "function" and getgenv() or nil end)
	local stopFn = (okG and type(genv) == "table" and type(genv.UnicraseFPS_Stop) == "function" and genv.UnicraseFPS_Stop)
		or (type(_G.UnicraseFPS_Stop) == "function" and _G.UnicraseFPS_Stop)
		or nil
	if stopFn then pcall(stopFn, false) end
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")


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
					elseif n == "writefile" then return writefile
					elseif n == "readfile" then return readfile
					elseif n == "isfile" then return isfile
					elseif n == "delfile" then return delfile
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
	Env.writefile = pickFn("writefile")
	Env.readfile = pickFn("readfile")
	Env.isfile = pickFn("isfile")
	Env.delfile = pickFn("delfile")
	Env.canFile = Env.writefile ~= nil and Env.readfile ~= nil and Env.isfile ~= nil
	Env.memRoot = g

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
		title = "UNICRASE FPS",
		subtitle = "FPS · Стабильность кадров",
		tabFps = "FPS",
		tabBoost = "Графика",
		tabHud = "HUD",

		masterUnlock = "Лимит FPS",
		masterUnlockDesc = "Применяет выбранный лимит через доступный FPS-сеттер; фактическая частота зависит от устройства и игры",
		turboBtn = "Режим 60 FPS + стабильный кадр (1 тап)",
		turboActive = "Применён cap 60 FPS + оптимизация кадров",
		targetTitle = "ВЫБЕРИ ЛИМИТ FPS (ДО 60)",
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
		autoReapplyDesc = "Повторяет выбранный cap при расхождении с читаемым значением API; без getter результат не подтверждается",
		smoothPacing = "Анти-фриз стабилизатор кадров",
		smoothPacingDesc = "Опционально снижает выбранный лимит при длительных просадках; не повышает его выше выбранного значения",
		adaptiveBoost = "Адаптивный авто-буст",
		adaptiveBoostDesc = "Усиливает оптимизацию при длительных просадках",
		afkMode = "AFK режим (выкл. 3D рендер)",
		afkModeDesc = "Приостанавливает локальную 3D-отрисовку в AFK режиме",
		afkWakeTitle = "3D РЕНДЕР ОТКЛЮЧЁН",
		afkWakeSub = "Охлаждение активно · Коснись экрана чтобы вернуться",
		afkWakeBtn = "Вернуть 3D рендер",

		benchTitle = "A/B БЕНЧМАРК (10 СЕК · ЧЕСТНЫЕ ЗАМЕРЫ)",
		benchBtnA = "Замер A (До)",
		benchBtnB = "Замер B (После)",
		benchRunning = "Идёт замер: %d с...",
		benchIdle = "Сделай замер A до настроек и B после в одной сцене",


		presetsTitle = "ПРЕСЕТЫ ОПТИМИЗАЦИИ ГРАФИКИ",
		pOff = "Выкл",
		pBalanced = "Баланс",
		pUltra = "Ультра",
		pPotato = "Низкая графика",
		rescan = "Пересканировать",
		scanning = "Оптимизация: %d%%",
		scanReady = "Обработано объектов: %d",
		togglesTitle = "ТОНКАЯ НАСТРОЙКА (100% ОБРАТИМО)",
		noShadows = "Отключить тени",
		noShadowsDesc = "Sets documented Lighting and part shadow properties where writable.",
		noPostFx = "Убрать пост-эффекты",
		noPostFxDesc = "Отключает доступные Bloom, Blur, SunRays и Clouds",
		lowLighting = "Упростить освещение (Voxel)",
		lowLightingDesc = "Уменьшает отражения среды через доступные документированные свойства.",
		noGrassWater = "Убрать 3D траву, ветер и волны",
		noGrassWaterDesc = "Отключает Terrain траву, GlobalWind и анимацию воды",
		noParticles = "Убрать частицы и трейлы",
		noParticlesDesc = "ParticleEmitter, Trail, Beam, Fire, Smoke, Sparkles",
		simpleMaterials = "Простые материалы",
		simpleMaterialsDesc = "SmoothPlastic + Reflectance = 0 на деталях",
		noTextures = "Убрать декали + мин. текстуры",
		noTexturesDesc = "Локально скрывает доступные Decal/Texture объекты; FPS прирост не гарантируется.",
		hideAccessories = "Скрыть аксессуары других игроков",
		hideAccessoriesDesc = "Скрывает тяжёлые 3D-аксессуары чужих персонажей",
		noDynamicLights = "Убрать динамический свет",
		noDynamicLightsDesc = "Отключает PointLight, SpotLight, SurfaceLight",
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
		tipMobile = "Ограничения Luau: ВВОД→КАДР измеряет ТОЛЬКО локальный шаг InputBegan→RenderStepped (не включает логику игры, тач-контроллер ОС и задержку матрицы экрана). OS CPU % недоступен. No undocumented engine flags are modified.",
		unloadBtn = "Выгрузить и восстановить всё",
		unloadConfirm = "Нажми ещё раз для выгрузки",

		statusConfirmed = "Setter вызван для цели %s · измерено %d FPS · %s",
		statusMeasuring = "Измеряю реальный FPS...",
		statusChecking = "Задано %s · проверяю реальный FPS (%d)...",
		statusStabilized = "Стаб. %d (цель %s) · реально %d FPS · %s",
		statusPending = "Цель %s · измерено %d FPS (проверь 120 Гц / VSync)",
		statusStock = "Лимит выключен · измерено %d FPS",
		statusNoApi = "FPS setter недоступен; лимит не изменён",
		toastCap = "Целевой лимит FPS: %s",
		toastPacing = "Анти-фриз стабилизатор: %d FPS",
		toastPreset = "Пресет: %s",
		toastHudReset = "Позиция HUD сброшена",
		toastAdaptive = "Авто-буст: пресет %s",
		toastRescan = "Сканирование карты...",
		toastBenchDone = "Замер %s завершён: %.1f FPS",
		showHints = "Подсказки функций (?)",
		showHintsDesc = "Показывает кнопку ? рядом с каждой настройкой",
		memTitle = "ПАМЯТЬ И ПРОФИЛИ",
		memStatusFile = "Память: файл активен",
		memStatusRam = "Память: только сессия (нет writefile)",
		autoSave = "Автосохранение памяти",
		autoSaveDesc = "Запоминает все настройки, вкладку, HUD и замер A",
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
		title = "UNICRASE FPS",
		subtitle = "FPS · Frame pacing",
		tabFps = "FPS",
		tabBoost = "Graphics",
		tabHud = "HUD",

		masterUnlock = "FPS Cap",
		masterUnlockDesc = "Applies the selected cap through an available FPS setter; actual frame rate depends on the device and game",
		turboBtn = "60 FPS Frame Pacing Preset (1 Tap)",
		turboActive = "Applied 60 FPS cap + frame pacing",
		targetTitle = "CHOOSE FPS CAP (UP TO 60)",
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
		autoReapplyDesc = "Re-applies the selected cap when a readable API reports a mismatch; without a getter the result cannot be verified",
		smoothPacing = "Anti-Freeze Frame Pacer",
		smoothPacingDesc = "Optionally steps down the selected cap after sustained drops; never raises above the selected cap",
		adaptiveBoost = "Adaptive Auto-Boost",
		adaptiveBoostDesc = "Steps up optimization during sustained drops",
		afkMode = "AFK Mode (Disable 3D Render)",
		afkModeDesc = "Pauses local 3D rendering while AFK mode is active",
		afkWakeTitle = "3D RENDERING PAUSED",
		afkWakeSub = "Cooling saver active · Tap anywhere to resume",
		afkWakeBtn = "Resume 3D Render",

		benchTitle = "A/B BENCHMARK (10s · MEASURED)",
		benchBtnA = "Run A (Before)",
		benchBtnB = "Run B (After)",
		benchRunning = "Benchmarking: %ds...",
		benchIdle = "Run A before tweaks and B after in the same scene",


		presetsTitle = "GRAPHICS PRESETS",
		pOff = "Off",
		pBalanced = "Balanced",
		pUltra = "Ultra",
		pPotato = "Potato",
		rescan = "Re-Scan Map",
		scanning = "Optimizing: %d%%",
		scanReady = "Processed objects: %d",
		togglesTitle = "GRANULAR TWEAKS (RESTORE WHEN AVAILABLE)",
		noShadows = "Disable Shadows",
		noShadowsDesc = "Sets documented Lighting and part shadow properties where writable.",
		noPostFx = "Disable Post-FX",
		noPostFxDesc = "Disables Bloom, Blur, SunRays, Clouds & PostFX pass",
		lowLighting = "Voxel Lighting",
		lowLightingDesc = "Reduces environment reflections through available documented properties.",
		noGrassWater = "Disable 3D Grass, Wind & Waves",
		noGrassWaterDesc = "Disables available terrain water wave properties; wind/grass controls may not be exposed.",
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
		tipMobile = "Luau limits: IN→FRAME measures ONLY InputBegan→RenderStepped (excludes game action processing, OS touch digitizer lag & physical display scanout). OS CPU % is unavailable. No hidden engine flags are modified.",
		unloadBtn = "Unload & Restore Everything",
		unloadConfirm = "Tap again to confirm unload",

		statusConfirmed = "Setter called for target %s · measured %d FPS · %s",
		statusMeasuring = "Measuring real FPS...",
		statusChecking = "Target %s set · verifying real FPS (%d)...",
		statusStabilized = "Paced %d (target %s) · real %d FPS · %s",
		statusPending = "Target %s · measured %d FPS (check 120Hz / VSync)",
		statusStock = "Cap disabled · measured %d FPS",
		statusNoApi = "FPS setter unavailable; cap was not changed",
		toastCap = "Target FPS Cap: %s",
		toastPacing = "Anti-Freeze Frame Pacer: %d FPS",
		toastPreset = "Preset: %s",
		toastHudReset = "HUD position reset",
		toastAdaptive = "Auto-Boost: %s",
		toastRescan = "Scanning workspace...",
		toastBenchDone = "Run %s done: %.1f FPS",
		showHints = "Function Hints (?)",
		showHintsDesc = "Shows a ? button next to each setting",
		memTitle = "MEMORY & PROFILES",
		memStatusFile = "Memory: file active",
		memStatusRam = "Memory: session only (no writefile)",
		autoSave = "Auto-Save Memory",
		autoSaveDesc = "Remembers all settings, tab, HUD state & Run A",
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
			title = "Лимит кадров",
			body = "Устанавливает выбранный лимит 30–60 через доступный setfpscap. Не меняет скрытые параметры и не обещает частоту выше возможностей экрана, устройства или игры.",
		},
		targetTitle = {
			title = "Целевой лимит FPS",
			body = "Выбирает ограничитель до 60 FPS через доступный setter. Скрипт не запрашивает значения выше стандартного лимита Roblox; фактическая частота зависит от игры и устройства.\n\n30 / 45 — ниже лимит. 60 — стандартный лимит.",
		},
		benchTitle = {
			title = "A/B Бенчмарк (10 секунд)",
			body = "Замеряет реальные средний/мин/макс FPS, 1% Low, стабильность времени кадра (±мс), количество микрофризов (>25 мс), средний Ping и пиковое ОЗУ.\n\nКак пользоваться: встань в одну точку → «Замер A (До)» → поменяй настройки → «Замер B (После)». Замер A запоминается в памяти!",
		},
		autoReapply = {
			title = "Авто-удержание лимита",
			body = "Периодически проверяет cap через доступный getter и повторно отправляет выбранное значение при расхождении. Если getter отсутствует, повторное применение происходит реже и фактический cap не подтверждается.",
		},
		adaptiveBoost = {
			title = "Адаптивный авто-буст",
			body = "Следит за локально измеренной частотой кадров. Если среднее значение остаётся ниже 72% выбранной цели более 5 секунд, переключает графический пресет вниз по качеству. Результат зависит от сцены и устройства.",
		},
		afkMode = {
			title = "AFK режим (выкл. 3D рендер)",
			body = "Полностью отключает отрисовку 3D-мира через RunService:Set3dRenderingEnabled(false) и выводит чёрный OLED-экран. Игра остаётся подключённой, а локальная 3D-отрисовка приостанавливается. Вернуться можно касанием экрана.",
		},
		presetsTitle = {
			title = "Пресеты оптимизации графики",
			body = "• Выкл — исходные визуальные свойства.\n• Баланс — уменьшает часть эффектов, теней и растительности.\n• Ультра — также упрощает материалы и отключает дополнительные визуальные эффекты.\n• Potato — максимально упрощённый локальный вид. Влияние на FPS зависит от опыта и устройства.",
		},
		noShadows = {
			title = "Отключить тени",
			body = "Отключает GlobalShadows и CastShadow у деталей; дополнительный engine flag может быть недоступен или измениться. Визуальный и производительный эффект зависит от игры. Исходные читаемые значения восстанавливаются при отключении.",
		},
		noPostFx = {
			title = "Убрать пост-эффекты",
			body = "Отключает видимые пост-эффекты, если объекты доступны. Дополнительный engine flag может быть недоступен; влияние на кадры зависит от игры.",
		},
		lowLighting = {
			title = "Упростить освещение (Voxel)",
			body = "Пробует переключить Lighting.Technology на Voxel через доступный API и уменьшает отражения среды. Свойство может быть запрещено; влияние зависит от игры.",
		},
		noGrassWater = {
			title = "Убрать 3D траву, ветер и волны",
			body = "Отключает доступные локальные визуальные свойства растительности и волн; engine flags могут быть недоступны. Прирост FPS не гарантируется.",
		},
		noParticles = {
			title = "Убрать частицы и трейлы",
			body = "Отключает доступные локальные ParticleEmitter, Trail, Beam, Fire, Smoke и Sparkles. Может уменьшить визуальную нагрузку; прирост FPS зависит от сцены.",
		},
		simpleMaterials = {
			title = "Простые материалы",
			body = "Заменяет локальные материалы на SmoothPlastic и обнуляет Reflectance. Визуальный эффект заметен; нагрузка и FPS зависят от сцены. Исходные доступные значения восстанавливаются при отключении.",
		},
		noTextures = {
			title = "Убрать декали + мин. текстуры",
			body = "Скрывает доступные Decal/Texture; дополнительное снижение качества через engine flag может быть недоступно. Изменение использования RAM/VRAM не гарантируется.",
		},
		hideAccessories = {
			title = "Скрыть аксессуары других игроков",
			body = "Локально скрывает аксессуары других персонажей через LocalTransparencyModifier, не удаляя объекты. Влияние на производительность зависит от сцены.",
		},
		noDynamicLights = {
			title = "Убрать динамический свет",
			body = "Отключает доступные PointLight, SpotLight и SurfaceLight в Workspace. Это меняет освещение; производительный эффект зависит от карты.",
		},
		smoothPacing = {
			title = "Анти-фриз стабилизатор кадров",
			body = "Выключено по умолчанию, чтобы никогда неожиданно не снижать выбранный лимит.\n\nПри включении следит за реальным FPS, разбросом времени кадра (±мс) и фризами: понижает лимит на 1 шаг только после 15 сек сильных просадок (<72% цели), не повышает лимит выше выбора и использует кулдаун против частых переключений.",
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
			body = "Сохраняет все твои настройки, выбранный пресет, минимум игроков, вкладку, позицию HUD и базовый замер A в файл на устройстве (или в память сессии, если writefile недоступен).\n\n3 слота профилей позволяют быстро переключаться между своими сборками (например: Качество / Сбалансированный / Батарея).",
		},
		autoSave = {
			title = "Автосохранение памяти",
			body = "Автоматически сохраняет любые изменения через 0.45 сек (с защитой от лишних записей на диск), чтобы при следующем запуске всё восстановилось само.",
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
			body = "Показывает доступность FPS setter/getter и дополнительных API отдельно. FPS cap использует только setfpscap и ограниченный список значений. Если API чтения cap отсутствует, фактический лимит не подтверждается. ВВОД→КАДР измеряет InputBegan→RenderStepped, а не задержку игры/ОС/экрана. OS CPU% недоступен из Luau.",
		},
	},
	en = {
		masterUnlock = {
			title = "FPS Cap Utility",
			body = "Applies a selected 30–60 FPS cap through an available setfpscap API. It does not modify undocumented settings or promise a rate beyond the device, display, or game limits.",
		},
		targetTitle = {
			title = "Target FPS Cap",
			body = "Selects a frame cap up to 60 FPS through an available setter. The script does not request values above Roblox's standard cap; actual frame rate depends on the game and device.\n\n30/45 = lower cap. 60 = standard cap.",
		},
		benchTitle = {
			title = "A/B Benchmark (10 seconds)",
			body = "Measures real Avg/Min/Max FPS, 1% Low, Frame Time stability (±ms), micro-stutters (>25ms), avg Ping, and peak RAM.\n\nHow to use: stand in one spot → Run A (Before) → change settings → Run B (After). Run A is saved in memory!",
		},
		autoReapply = {
			title = "Auto Re-Apply Cap",
			body = "Periodically checks the cap through an available getter and reapplies the selected value on mismatch. Without a getter, retries are less frequent and the actual cap cannot be verified.",
		},
		adaptiveBoost = {
			title = "Adaptive Auto-Boost",
			body = "Watches locally measured frame rate. If its average stays below 72% of the selected target for over 5 seconds, it steps down graphics quality. Results depend on the scene and device.",
		},
		afkMode = {
			title = "AFK Mode (Disable 3D Render)",
			body = "Turns off 3D rendering via RunService:Set3dRenderingEnabled(false) and displays a black OLED screen. The game stays connected while local 3D rendering is paused. Tap anywhere to resume.",
		},
		presetsTitle = {
			title = "Graphics Presets",
			body = "• Off — restores original game visuals.\n• Balanced — disables shadows, post-FX, 3D grass & water waves while keeping clean visuals.\n• Ultra — also disables particles, simplifies materials & hides other players' 3D accessories.\n• Potato — most reduced visual preset; performance and memory effects vary by scene/device.",
		},
		noShadows = {
			title = "Disable Shadows",
			body = "Disables GlobalShadows and part CastShadow where writable. Visual and performance impact varies; original values are restored when available.",
		},
		noPostFx = {
			title = "Disable Post-FX",
			body = "Disables available local post-processing effects; impact varies by game and client.",
		},
		lowLighting = {
			title = "Voxel Lighting",
			body = "Switches Lighting.Technology to fast Voxel (through the standard client property) and zeroes environment diffuse/specular reflections. The effect depends on the experience and client settings.",
		},
		noGrassWater = {
			title = "Disable 3D Grass, Wind & Waves",
			body = "Changes only exposed local water-wave properties; grass and wind controls are not modified. No frame-rate gain is guaranteed.",
		},
		noParticles = {
			title = "Disable Particles & Trails",
			body = "Disables ParticleEmitter, Trail, Beam, Fire, Smoke, and Sparkles. May reduce local visual workload during particle-heavy scenes; no frame-rate gain is guaranteed.",
		},
		simpleMaterials = {
			title = "Simple Materials",
			body = "Sets parts to SmoothPlastic with 0 reflectance to reduce mobile fragment shader load. Original readable values are restored on disable.",
		},
		noTextures = {
			title = "Hide Decals + Low Textures",
			body = "Hides Decal/Texture instances and drops engine texture mipmap quality (DFIntTextureQualityOverride=0). May reduce local texture workload; RAM/VRAM changes are not guaranteed.",
		},
		hideAccessories = {
			title = "Hide Other Players' Accessories",
			body = "Hides heavy 3D accessories on other characters via LocalTransparencyModifier=1 without deleting or breaking rigs. Visual and performance effects vary by scene and device.",
		},
		noDynamicLights = {
			title = "Disable Dynamic Lights",
			body = "Disables PointLight, SpotLight, and SurfaceLight in Workspace. Can reduce local lighting work on some maps; it may make scenes darker.",
		},
		smoothPacing = {
			title = "Anti-Freeze Frame Pacer",
			body = "OFF by default so your selected cap is never lowered unexpectedly.\n\nWhen enabled, it watches real FPS, frametime jitter (±ms), and stutters: steps down by 1 tier only after 15s of severe instability (<72% of goal), never raises the cap above your selection and uses a cooldown to prevent frequent changes.",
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
			body = "Reports available FPS setter/getter and other APIs separately. FPS cap uses only setfpscap and a bounded list of targets. Without a cap getter, the actual cap cannot be verified. IN→FRAME measures InputBegan→RenderStepped, not game/OS/display latency. OS CPU% is unavailable in Luau.",
		},
	},
}

-- ============================================================================
-- Конфигурация и полная память (файл + резервная память сессии + 3 профиля)
-- ============================================================================
local CONFIG_FILE = "unicrase_fps_mobile_v21.json"

local DEFAULT_CFG = {
	Enabled = true,
	TargetFps = 60,
	AutoReapply = true,
		SmoothPacing = false,
	AdaptiveBoost = false,
	Preset = "off",


	NoShadows = false,
	NoPostFx = false,
	LowLighting = false,
	NoGrassWater = false,
	NoParticles = false,
	SimpleMaterials = false,
	NoTextures = false,
	HideAccessories = false,
	NoDynamicLights = false,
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
		LastTab = "fps",
	MenuOpen = true,
}

local FPS_CAPS = {30, 45, 60}
local function normalizeFpsCap(value)
	local n = tonumber(value)
	for i = 1, #FPS_CAPS do
		if n == FPS_CAPS[i] then return FPS_CAPS[i] end
	end
	return 60
end

local PROFILE_KEYS = {
	"Enabled", "TargetFps", "AutoReapply", "SmoothPacing", "AdaptiveBoost", "Preset",
	"NoShadows", "NoPostFx", "LowLighting", "NoGrassWater",
	"NoParticles", "SimpleMaterials", "NoTextures", "HideAccessories",
	"NoDynamicLights", "WatchNewObjects",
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
	CFG.TargetFps = normalizeFpsCap(CFG.TargetFps)
	if CFG.Lang ~= "ru" and CFG.Lang ~= "en" then CFG.Lang = "ru" end
	if CFG.LastTab ~= "fps" and CFG.LastTab ~= "boost" and CFG.LastTab ~= "hud" then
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
	CFG.TargetFps = normalizeFpsCap(CFG.TargetFps)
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

-- Runtime state and a single connection registry for deterministic unload cleanup.
local State = {
	alive = true,
	menuOpen = CFG.MenuOpen,
	activeTab = CFG.LastTab,
	afk3dOff = false,
	activeMethod = "none",
	lastAppliedValue = nil,
	lastApplyOK = false,
	observedCap = nil,
	capVerified = false,
	capApplyResult = "unverified",
	restoreExact = false,
	capAppliedAt = 0,
	pacingCap = nil,
	pacingBadTime = 0,
	pacingGoodTime = 0,
	pacingCooldownUntil = 0,
	pacingLastStepUpAt = 0,
	ignoreSpikeUntil = 0,
	lastBannerSig = "",
	scanGen = 0,
	scanning = false,
	scanProgress = 100,
	processedCount = 0,
	adaptiveLowTime = 0,
	conns = {},
	camConn = nil,
	dragMoveConn = nil,
	dragEndConn = nil,
}

local function bind(signal, fn)
	local connection = signal:Connect(fn)
	State.conns[#State.conns + 1] = connection
	return connection
end

-- ============================================================================
-- FPS setter/getter state machine: target, attempted write, read-back and restore stay distinct.
-- BEGIN FPS CAP CORE (behavior-tested by tests/test_fps_cap_behavior.py)
local function newFpsCapController(setter, getter, allowedCaps)
	local originalCap = nil
	local function read()
		if type(getter) ~= "function" then return nil end
		local ok, value = pcall(getter)
		if not ok or type(value) ~= "number" or value ~= value or value == math.huge or value == -math.huge then return nil end
		return value
	end
	local function allowed(target)
		for i = 1, #allowedCaps do if allowedCaps[i] == target then return true end end
		return false
	end
	local function write(target)
		if type(setter) ~= "function" then return false, nil, nil, "unavailable" end
		if not allowed(target) then return false, nil, nil, "unsupported" end
		if originalCap == nil then originalCap = read() end
		local ok, result = pcall(setter, target)
		if not ok or result == false then return false, nil, read(), "error" end
		local observed = read()
		return true, target, observed, observed == nil and "unverified" or (observed == target and "verified" or "mismatch")
	end
	local function restore()
		if type(setter) ~= "function" then return false, nil, nil, false, "unavailable" end
		local exact = originalCap ~= nil
		local target = originalCap or 60
		local ok, result = pcall(setter, target)
		if not ok or result == false then return false, target, read(), exact, "error" end
		local observed = read()
		return true, target, observed, exact, observed == nil and "unverified" or (observed == target and "verified" or "mismatch")
	end
	return {read = read, write = write, restore = restore}
end
-- END FPS CAP CORE

local CapController = newFpsCapController(Env.setfpscap, Env.getfpscap, FPS_CAPS)
local Unlocker = {}
function Unlocker.readCap() return CapController.read() end

function Unlocker.effectiveTarget()
	if not CFG.Enabled then return 60 end
	if CFG.SmoothPacing and State.pacingCap ~= nil then
		return normalizeFpsCap(State.pacingCap)
	end
	return normalizeFpsCap(CFG.TargetFps)
end

-- Target remains the selected supported cap; no headroom or uncapped sentinel is applied.
function Unlocker.scheduledCap()
	return Unlocker.effectiveTarget()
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
	if not CFG.Enabled then
		Unlocker.restore()
		State.activeMethod = State.lastApplyOK and "setfpscap restore" or "none"
		State.capAppliedAt = os.clock()
		return
	end
	local target = normalizeFpsCap(Unlocker.scheduledCap())
	local ok, requested, observed, result = CapController.write(target)
	State.lastApplyOK = ok
	State.lastAppliedValue = requested
	State.observedCap = observed
	State.capVerified = ok and observed ~= nil and observed == target
	State.capApplyResult = result
	State.activeMethod = ok and "setfpscap" or "none"
	State.capAppliedAt = os.clock()
end

function Unlocker.restore()
	local ok, requested, observed, exact, result = CapController.restore()
	State.lastApplyOK = ok
	State.lastAppliedValue = requested
	State.observedCap = observed
	State.capVerified = ok and observed ~= nil and observed == requested
	State.restoreExact = exact
	State.capApplyResult = result
	return ok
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

local function captureGlobals()
	if not Orig.lighting then
		Orig.lighting = {
			GlobalShadows = Lighting.GlobalShadows,
			ShadowSoftness = Lighting.ShadowSoftness,
			EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
			EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
		}
	end
	local terr = workspace:FindFirstChildOfClass("Terrain")
	if terr and not Orig.terrain then
		Orig.terrain = {
			WaterWaveSize = terr.WaterWaveSize,
			WaterWaveSpeed = terr.WaterWaveSpeed,
			WaterReflectance = terr.WaterReflectance,
			WaterTransparency = terr.WaterTransparency,
		}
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
			else
				Lighting.EnvironmentDiffuseScale = Orig.lighting.EnvironmentDiffuseScale
				Lighting.EnvironmentSpecularScale = Orig.lighting.EnvironmentSpecularScale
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
			else
				terr.WaterWaveSize = Orig.terrain.WaterWaveSize
				terr.WaterWaveSpeed = Orig.terrain.WaterWaveSpeed
				terr.WaterReflectance = Orig.terrain.WaterReflectance
				terr.WaterTransparency = Orig.terrain.WaterTransparency
			end
		end)
		for _, d in ipairs(terr:GetChildren()) do
			if d:IsA("Clouds") then pcall(processInstance, d) end
		end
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

	CFG.NoShadows = false
	CFG.NoPostFx = false
	CFG.LowLighting = false
	CFG.NoGrassWater = false
	CFG.NoParticles = false
	CFG.SimpleMaterials = false
	CFG.NoTextures = false
	CFG.HideAccessories = false
	CFG.NoDynamicLights = false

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
	if type(Env.memRoot) == "table" then
		pcall(function()
			Env.memRoot.UnicraseFPS_OrigGfx = nil
			end)
	end
end

local PRESETS = {
	off = {NoShadows = false, NoPostFx = false, LowLighting = false, NoGrassWater = false, NoParticles = false, SimpleMaterials = false, NoTextures = false, HideAccessories = false, NoDynamicLights = false},
	balanced = {NoShadows = true, NoPostFx = true, LowLighting = true, NoGrassWater = true, NoParticles = false, SimpleMaterials = false, NoTextures = false, HideAccessories = false, NoDynamicLights = false},
	ultra = {NoShadows = true, NoPostFx = true, LowLighting = true, NoGrassWater = true, NoParticles = true, SimpleMaterials = true, NoTextures = false, HideAccessories = true, NoDynamicLights = false},
	potato = {NoShadows = true, NoPostFx = true, LowLighting = true, NoGrassWater = true, NoParticles = true, SimpleMaterials = true, NoTextures = true, HideAccessories = true, NoDynamicLights = true},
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

		-- Полный расчёт окна запускаем только когда нужен меню/стабилизатору/бенчмарку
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
	local ref = CFG.Enabled and CFG.TargetFps or 60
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
	capBtns = {},
	presetBtns = {},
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
	local targetW = math.clamp(math.floor(vp.X * 0.94), 200, 430)
	local targetH = math.clamp(math.floor(vp.Y * 0.90), 180, 520)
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
	if not UI.pages[id] then id = "fps" end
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
		{id = "fps", key = "tabFps", order = 1},
		{id = "boost", key = "tabBoost", order = 3},
		{id = "hud", key = "tabHud", order = 4},
	}
	for i = 1, #tabDefs do
		local td = tabDefs[i]
		local b = mk("TextButton", {
			Size = UDim2.new(0.25, -3, 1, 0),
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

local updateApiBanner, paintCapButtons, paintPresets, paintScaleBtns, updateDiagCard, updateMemStatus, paintSlots

-- ============================================================================
-- ВКЛАДКА 1: FPS CAP + локальный мониторинг + A/B бенчмарк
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

	-- Display measured FPS and the requested cap; do not infer that the setter changed Roblox limits.
	updateApiBanner = function()
		if State.activeMethod == "none" and CFG.Enabled then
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
		if not CFG.Enabled then
			apiDot.BackgroundColor3 = C.Yellow
			setTxt(apiLbl, string.format(tr("statusStock"), measured))
			return
		end
		local eff = Unlocker.effectiveTarget()
		local capTxt = tostring(CFG.TargetFps)
		if CFG.SmoothPacing and State.pacingCap ~= nil and State.pacingCap ~= CFG.TargetFps then
			apiDot.BackgroundColor3 = C.Accent
			setTxt(apiLbl, string.format(tr("statusStabilized"), State.pacingCap, capTxt, measured, State.activeMethod))
			return
		end
		apiDot.BackgroundColor3 = C.Accent
		setTxt(apiLbl, string.format(tr("statusConfirmed"), capTxt, measured, State.activeMethod))
	end

	-- One-tap preset: standard 60 FPS cap plus optional frame-pacing controls.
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
		CFG.TargetFps = 60
		CFG.AutoReapply = true
		Unlocker.resetPacing()
		if CFG.Preset == "off" then Boost.applyPreset("balanced") else Boost.applyAll() end
		Unlocker.apply()
		saveConfig()
		if paintCapButtons then paintCapButtons() end
		if paintPresets then paintPresets() end
		updateApiBanner()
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
		showToast(string.format(tr("toastCap"), val and tostring(CFG.TargetFps) or "60"))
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
		CellSize = UDim2.new(1 / 3, -5, 0, 40),
		CellPadding = UDim2.new(0, 6, 0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, capGrid)

	local FPS_OPTIONS = FPS_CAPS
	paintCapButtons = function()
		for i = 1, #FPS_OPTIONS do
			local val = FPS_OPTIONS[i]
			local b = UI.capBtns[val]
			if b then
				local sel = (CFG.TargetFps == val)
				b.Text = tostring(val)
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
			Text = tostring(val),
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
			showToast(string.format(tr("toastCap"), tostring(val)))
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
			refreshAllControls()
			showToast(string.format(tr("toastPreset"), tr(pd.key)))
		end)
	end
	paintPresets()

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
		memDot.BackgroundColor3 = Env.canFile and C.Green or C.Yellow
		setTxt(memStatusLbl, tr(Env.canFile and "memStatusFile" or "memStatusRam"))
	end
	updateMemStatus()

	addToggleCard(page, "autoSave", "autoSaveDesc", 12, function()
		return CFG.AutoSave
	end, function(val)
		CFG.AutoSave = val
		saveConfigNow(true)
	end)

	local function applyAllFromConfig()
		Unlocker.resetPacing()
		Unlocker.apply()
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
		if paintPresets then paintPresets() end
		if paintScaleBtns then paintScaleBtns() end
		if updateApiBanner then updateApiBanner() end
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
					local capTxt = tostring(normalizeFpsCap(snap.TargetFps or 120))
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
		local current = Metrics.curFps and math.floor(Metrics.curFps + 0.5) or nil
		local selected = CFG.Enabled and tostring(CFG.TargetFps) or "Off"
		local applied = State.lastAppliedValue and tostring(State.lastAppliedValue) or "None"
		local readback = capRead ~= nil and tostring(capRead) or "Unavailable"
		State.capVerified = State.lastApplyOK == true and capRead ~= nil and capRead == State.lastAppliedValue
		local verification = State.capVerified and "Verified" or (capRead ~= nil and "Mismatch / not verified" or "Unavailable")
		setTxt(diagLbl, table.concat({
			"Selected cap: " .. selected .. " | Applied request: " .. applied,
			"Read-back: " .. readback .. " (" .. verification .. ") | Measured FPS: " .. (current and tostring(current) or "N/A"),
			"FPS setter: " .. yn(Env.setfpscap ~= nil) .. " | FPS getter: " .. yn(Env.getfpscap ~= nil),
			"Config storage: " .. (Env.canFile and "File" or "Session RAM"),
			string.format("Viewport: %dx%d | OS CPU: unavailable in Luau", math.floor(vp.X), math.floor(vp.Y)),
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

buildFpsTab()
buildBoostTab()
buildHudTab()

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
	if paintSlots then paintSlots() end
	if updateApiBanner then updateApiBanner() end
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
	for i = 1, #State.conns do
		pcall(function() State.conns[i]:Disconnect() end)
	end
	table.clear(State.conns)

	if restoreVisuals ~= false then
		Unlocker.restore()
		Boost.restoreAll()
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
			.. ":" .. tostring(State.pacingCap or 0)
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
				local scaleTop = math.max(65, Metrics.maxFps * 1.15, eff)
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
	elseif State.activeTab == "hud" then
		local now = os.clock()
		if updateDiagCard and (now - UI.lastDiagAt >= 1.0) then
			UI.lastDiagAt = now
			updateDiagCard()
		end
	end
end

task.spawn(function()
	local PACING_TIERS = {30, 45, 60}
	local elapsedWatchdog = 0
	local elapsedNoRead = 0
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
				local expected = sched
				if math.abs(cur - expected) > 1.5 then Unlocker.apply() end
			end
		end


		-- Анти-фриз стабилизатор фреймпейсинга (консервативный: 15с триггер, пол 60 FPS для ≥90, кулдаун 30–60с против осцилляции)
		if CFG.SmoothPacing and CFG.Enabled and not State.afk3dOff and not State.scanning and not Bench.active and Metrics.avgFps ~= nil and Metrics.ringFilled >= MIN_LOW1_SAMPLES then
			local nowP = os.clock()
			local eff = Unlocker.effectiveTarget()
			local userMax = CFG.TargetFps
			local activeGoal = eff
			local minFloor = 30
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
							State.pacingCap = (nextUp >= userMax) and nil or nextUp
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
			local goal = CFG.Enabled and eff or 60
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
Unlocker.apply()
Boost.applyAll()
if updateApiBanner then updateApiBanner() end
if updateDiagCard then updateDiagCard() end
if updateMemStatus then updateMemStatus() end
selectTab(CFG.LastTab or "fps", true)
if CFG.MenuOpen == false and not CFG.ShowHud and not C.HasMainTheme then
	CFG.ShowHud = true
	UI.hudPill.Visible = true
	refreshAllControls()
end
setMenuOpen(CFG.MenuOpen ~= false, true)
