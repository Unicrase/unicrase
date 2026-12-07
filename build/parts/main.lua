-- ЧАСТЬ: главное окно и запуск. Отдельный кусок — свой лимит 200.
return {run = function(env)
	local gui, stop = env.gui, env.stop
	local function startMain()
		local PW, PH = DEF.UI.PanelW, DEF.UI.PanelH
		local HDR, RAIL, TABH, TGAP = Skin.Header, Skin.Rail, Skin.Tab, 2
		local CY = HDR + 40
		local PAGE_SIZE = U(1 - RAIL, -Skin.RailBase - 26, 1, -(CY + 9))
		local function pagePos(dx) return U(RAIL, Skin.RailBase + Skin.Inset + (dx or 0), 0, CY) end
		-- Один каталог определяет порядок, подписи, старые поисковые термины и имена пиктограмм.
		-- Порядок папок повторяет путь игрока: что подсвечивать → по кому → как целиться → чем стрелять → круг → хитбоксы → цвета.
		-- Похожие настройки всегда стоят рядом внутри своей папки (Speed + Smoothness + Sticker, Triggerbot + его ползунки и т.д.).
		local folders = {
			{id = "Main", title = "ESP", keywords = "ESP targets display sizes opacity limits filters friends distance"},
			{id = "Targets", keywords = "AIM targets players NPC team teams exclude exclusion wall priority checks models filter friends"},
			{id = "Aim", keywords = "AIM assist smoothness sticky predict lock silent radius aim point diagnostics trigger триггер keybinds бинды кнопки", ownScroll = true},
			{id = "FOV", keywords = "AIM circle look size position dynamic animation"},
			{id = "Hitbox", keywords = "AIM hitbox head size ESP visual preset body part priority"},
			{id = "Color", keywords = "ESP palette team colors for every element"},
			{id = "Players", keywords = "ESP mark hide per-player look", ownScroll = true},
			{id = "Visual", title = "Performance", keywords = "SETTINGS update rate effects low-end preset"},
			{id = "Appearance", keywords = "SETTINGS window transparency theme accent reset"},
		}
		local repaints = {}
		local closeDetail
		local applyUIAll
		local dialog -- модальное окно справки и подтверждений (собирается ниже)
		local bgFrames = {}
		local curTab = "Main"
		-- Поиск: функции объявлены ниже (после сборки страниц), но нужны обработчику папок.
		local searchTerms, nearestIn, showHit

		-- кнопка-логотип (когда меню свёрнуто)
		local openBtn = new("TextButton", {
			Size = O(44, 44), AnchorPoint = V2(1, 0),
			Position = U(1, -16, 0, 80), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Visible = false,
		}, gui)
		GLB.floatScales[new("UIScale", {Scale = UICFG.UIScale}, openBtn)] = true
		local _, openStroke = logo(44, openBtn)
		hoverable(openBtn, openStroke, {base = OUT.Window})
		UIPlus.enhanceOpenBtn(openBtn)
		GLB.FPSLaunchBtn = new("TextButton", {
			Name = "FPSUtilityLauncher", Size = O(54, 40), AnchorPoint = V2(1, 0),
			Position = U(1, -70, 0, 82), BackgroundColor3 = C.Acc, Text = "FPS", TextColor3 = C.AccTx,
			FontFace = GB, TextSize = 12, AutoButtonColor = false, Visible = false, ZIndex = 10,
		}, gui)
		rr(GLB.FPSLaunchBtn, 12)
		hoverable(GLB.FPSLaunchBtn, outline(GLB.FPSLaunchBtn))
		GLB.floatScales[new("UIScale", {Scale = UICFG.UIScale}, GLB.FPSLaunchBtn)] = true

		-- окно (CanvasGroup: Menu Transparency = GroupTransparency, плавное появление)
		local panel = new("CanvasGroup", {
			Name = "MainWindow", Size = O(UICFG.PanelW, UICFG.PanelH), AnchorPoint = V2(0.5, 0.5), GroupTransparency = 1,
			Position = U(0.5, 0, 0.5, 0), BackgroundColor3 = C.Win, ClipsDescendants = true, Visible = false, Active = true, ZIndex = 20,
		}, gui)
		rr(panel, 16)
		-- Контур окна живёт по своим ползункам (Appearance > Menu outline), отдельно от кнопок
		local panelStroke = stroke(panel, PURE, math.clamp(OUT.Window * ((UICFG.MenuStrokeAlpha or 89) / 89), 0, 1), UICFG.MenuStroke or 1)
		GLB.menuStroke = panelStroke
		table.insert(bgFrames, panel)
		local scale = new("UIScale", {}, panel)
		-- фон-картинка: лежит под всем содержимым (ZIndex 0), обрезается скруглением окна
		local FIT_TYPES = {Crop = Enum.ScaleType.Crop, Fit = Enum.ScaleType.Fit, Stretch = Enum.ScaleType.Stretch}
		local bgImg = new("ImageLabel", {
			Name = "BgImage", Size = S(1, 1), BackgroundTransparency = 1, Image = "", Visible = false, Active = false, ZIndex = 0,
			ScaleType = FIT_TYPES[UICFG.BgImgFit] or Enum.ScaleType.Crop, ImageTransparency = UICFG.BgImgAlpha,
		}, panel)

		local titleBar = Skin.header(panel)
		table.insert(bgFrames, titleBar)
		local espDot
		do
			local _, es
			espDot, _, es = Skin.badge(titleBar, "ESP", 136, 44, true, function()
				CFG.On = not CFG.On
				updAll()
				if GLB.espRefresh then GLB.espRefresh() end
				KB.refresh()
				saveSoon()
				espDot.BackgroundColor3 = CFG.On and C.On or C.Mut
				UIPlus.paintStatus()
				UIPlus.toast("ESP " .. (CFG.On and "ON" or "OFF"), CFG.On and "Подсветка целей активна" or "Подсветка отключена", CFG.On and "on" or "off")
			end)
			UIPlus.espStroke = es
		end
		local aimDot
		do
			local _, as
			aimDot, _, as = Skin.badge(titleBar, "AIM", 184, 44, true, function()
				AIMCFG.Enabled = not AIMCFG.Enabled
				if GLB.aimRefresh then GLB.aimRefresh() end
				KB.refresh()
				saveSoon()
				aimDot.BackgroundColor3 = AIMCFG.Enabled and C.On or C.Mut
				UIPlus.paintStatus()
				UIPlus.toast("Aim Assist " .. (AIMCFG.Enabled and "ON" or "OFF"), AIMCFG.Enabled and "Наведение активно" or "Наведение отключено", AIMCFG.Enabled and "on" or "off")
			end)
			UIPlus.aimStroke = as
		end
		do
			local td, _, ts = Skin.badge(titleBar, "TB", 232, 40, true, function()
				AIMCFG.TbEnabled = not AIMCFG.TbEnabled
				if not AIMCFG.TbEnabled then pcall(TB.release) end
				if TB.refreshUI then pcall(TB.refreshUI) else pcall(TB.drawPad); pcall(TB.updateHoldBtn) end
				if GLB.aimRefresh then GLB.aimRefresh() end
				KB.refresh()
				saveSoon()
				UIPlus.paintStatus()
				UIPlus.toast("Triggerbot " .. (AIMCFG.TbEnabled and "ON" or "OFF"), AIMCFG.TbEnabled and "Автовыстрел активен" or "Автовыстрел отключён", AIMCFG.TbEnabled and "on" or "off")
			end)
			UIPlus.tbDot, UIPlus.tbStroke = td, ts
		end
		Skin.badge(titleBar, "v" .. GLB.BUILD, 276, 58)
		local chrome = {}
		chrome.min = Skin.iconButton(titleBar, "Min", 66)
		chrome.max, chrome.maxIcon = Skin.iconButton(titleBar, "Max", 36)
		chrome.restoreIcon = icon("Restore", chrome.max, 14)
		chrome.restoreIcon.Visible = false
		chrome.close = Skin.iconButton(titleBar, "Close", 6)

		-- Сначала ужимаем раскладку до минимального рабочего размера и только затем
		-- масштабируем её целиком. На телефоне широкий макет не превращается в миниатюру.
		local function fit()
			local a = gui.AbsoluteSize
			return math.max(0.1, math.min(UICFG.MenuScale, (a.X - 16) / WIN_MIN_W, (a.Y - 16) / WIN_MIN_H))
		end
		-- ===== Размер и положение окна: растягивание за правый нижний угол =====
		-- Размер хранится в UICFG.PanelW/H (логические px до UIScale), центр — в долях экрана PanelCX/CY.
		-- winW/winH — фактический размер с учётом экрана (при повороте/малом экране окно сжимается, но выбранный размер не теряется).
		local winW, winH = UICFG.PanelW, UICFG.PanelH
		local function sizeLimits()
			local a, k = gui.AbsoluteSize, fit()
			local hiW = math.min(WIN_MAX_W, math.floor((a.X - 16) / k))
			local hiH = math.min(WIN_MAX_H, math.floor((a.Y - 16) / k))
			return math.min(WIN_MIN_W, hiW), math.min(WIN_MIN_H, hiH), hiW, hiH
		end
		local function readCenter()
			local gs, p = gui.AbsoluteSize, panel.Position
			return p.X.Scale + p.X.Offset / gs.X, p.Y.Scale + p.Y.Offset / gs.Y
		end
		local function writeCenter(fx, fy, anim)
			local pos = U(fx, 0, fy, 0)
			if anim and CFG.Anim then tween(panel, GLB.TWEEN.smooth, {Position = pos}) else panel.Position = pos end
		end
		local function saveCenter()
			if gui.AbsoluteSize.X < 50 then return end
			UICFG.PanelCX, UICFG.PanelCY = readCenter()
		end
		-- положение: сохранённое или «справа по центру»; окно всегда целиком на экране
		local function clampPanel(anim)
			local gs = gui.AbsoluteSize
			if gs.X < 50 or gs.Y < 50 then return end
			local k = fit()
			local w, h = winW * k, winH * k
			local fx, fy
			if chrome.maximized then
				fx, fy = 0.5, 0.5
			elseif UICFG.PanelCX < 0 then
				fx, fy = 1 - (16 + w / 2) / gs.X, 0.5
			else
				fx, fy = UICFG.PanelCX, UICFG.PanelCY
			end
			local cx, cy = fx * gs.X, fy * gs.Y
			local mx, my = 6 + w / 2, 6 + h / 2
			cx = gs.X - 12 < w and gs.X / 2 or math.clamp(cx, mx, gs.X - mx)
			cy = gs.Y - 12 < h and gs.Y / 2 or math.clamp(cy, my, gs.Y - my)
			writeCenter(cx / gs.X, cy / gs.Y, anim)
		end
		local function commitPanel() saveCenter(); clampPanel(); saveCenter() end
		local function updateCols()
			local cw = winW * (1 - RAIL) - Skin.RailBase - 36
			applyGridCols(cw >= 600 and 2 or 1)
		end
		local function applySize(anim)
			if gui.AbsoluteSize.X < 50 or gui.AbsoluteSize.Y < 50 then return end
			local loW, loH, hiW, hiH = sizeLimits()
			winW = chrome.maximized and hiW or math.clamp(math.floor(UICFG.PanelW + 0.5), loW, hiW)
			winH = chrome.maximized and hiH or math.clamp(math.floor(UICFG.PanelH + 0.5), loH, hiH)
			local sz = O(winW, winH)
			if anim and CFG.Anim then tween(panel, GLB.TWEEN.smooth, {Size = sz}) else panel.Size = sz end
			updateCols()
			clampPanel(anim)
		end

		-- ручка в правом нижнем углу (зона касания 36x36, рисунок — треугольник из точек) и плашка с размером
		local grip = new("TextButton", {
			Name = "ResizeGrip", Size = O(36, 36), AnchorPoint = V2(1, 1), Position = U(1, 0, 1, 0),
			BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 30,
		}, panel)
		function chrome.maximize(state, anim)
			chrome.maximized = state
			chrome.maxIcon.Visible, chrome.restoreIcon.Visible, grip.Visible = not state, state, not state
			applySize(anim) -- сохранённый размер/центр не меняются при разворачивании
		end
		on(chrome.max.Activated, function() chrome.maximize(not chrome.maximized, true) end)
		local gripDots = {}
		for _, d in {{26, 26}, {20, 26}, {14, 26}, {26, 20}, {20, 20}, {26, 14}} do
			local f = new("Frame", {
				Size = O(3, 3), Position = O(d[1], d[2]), BackgroundColor3 = C.Mut, BackgroundTransparency = 0.25,
				BorderSizePixel = 0, Active = false,
			}, grip)
			round(f, 2)
			table.insert(gripDots, f)
		end
		local function paintGrip(hot)
			for _, f in gripDots do
				put(f, {BackgroundColor3 = hot and C.Acc or C.Mut, BackgroundTransparency = hot and 0 or 0.25}, true)
			end
		end
		local sizeChip = new("TextLabel", {
			AnchorPoint = V2(0.5, 1), Position = U(0.5, 0, 1, -48), Size = O(0, 24), AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = C.Card, Text = "", TextColor3 = C.W, FontFace = GB, TextSize = 11, Visible = false, Active = false, ZIndex = 29,
		}, panel)
		new("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}, sizeChip)
		rr(sizeChip, 14)
		outline(sizeChip, OUT.Soft)

		local rs, lastGripTap = {}, 0
		local function rsMove(i)
			if not rs.act or not move(i) or not (i == rs.act or i.UserInputType == UT.MouseMovement) then return end
			local k, gs = fit(), gui.AbsoluteSize
			local d = V2(i.Position.X, i.Position.Y) - rs.s0
			if not rs.moved then
				if d.Magnitude < 5 then return end
				rs.moved = true
				sizeChip.Visible = true
			end
			local loW, loH, hiW, hiH = sizeLimits()
			local w = math.clamp(math.floor(rs.w0 + d.X / k + 0.5), loW, hiW)
			local h = math.clamp(math.floor(rs.h0 + d.Y / k + 0.5), loH, hiH)
			-- «магнит»: рядом с размером по умолчанию окно прилипает к нему
			if math.abs(w - PW) <= 8 and PW >= loW and PW <= hiW then w = PW end
			if math.abs(h - PH) <= 8 and PH >= loH and PH <= hiH then h = PH end
			winW, winH = w, h
			UICFG.PanelW, UICFG.PanelH = w, h
			panel.Size = O(w, h)
			-- левый верхний угол стоит на месте: центр смещается на половину прироста экранного размера
			local fx = (rs.c0.X + (w - rs.w0) * k / 2) / gs.X
			local fy = (rs.c0.Y + (h - rs.h0) * k / 2) / gs.Y
			writeCenter(fx, fy)
			UICFG.PanelCX, UICFG.PanelCY = fx, fy
			sizeChip.Text = w .. " × " .. h
			updateCols()
		end
		local function rsEnd(i)
			if not rs.act or not (i == rs.act or i.UserInputType == UT.MouseButton1) then return end
			local moved = rs.moved
			rs.act = nil
			dragMoves[rsMove], dragEnds[rsEnd] = nil, nil
			paintGrip(false)
			sizeChip.Visible = false
			tween(panelStroke, fast, {Transparency = math.clamp(OUT.Window * ((UICFG.MenuStrokeAlpha or 89) / 89), 0, 1)})
			if moved then
				commitPanel()
			else
				-- двойное касание по углу = размер и положение по умолчанию
				local now = os.clock()
				if now - lastGripTap < 0.4 then
					lastGripTap = 0
					UICFG.PanelW, UICFG.PanelH, UICFG.PanelCX, UICFG.PanelCY = PW, PH, -1, -1
					applySize(true)
				else
					lastGripTap = now
				end
			end
		end
		on(grip.InputBegan, function(i)
			if rs.act or not press(i) then return end
			local gs = gui.AbsoluteSize
			if gs.X < 50 then return end
			local fx, fy = readCenter()
			rs.act, rs.moved, rs.s0 = i, false, V2(i.Position.X, i.Position.Y)
			rs.w0, rs.h0, rs.c0 = winW, winH, V2(fx * gs.X, fy * gs.Y)
			dragMoves[rsMove], dragEnds[rsEnd] = true, true
			paintGrip(true)
			sizeChip.Text = winW .. " × " .. winH
			tween(panelStroke, fast, {Transparency = OUT.Active})
		end)
		on(grip.MouseEnter, function() if not rs.act then paintGrip(true) end end)
		on(grip.MouseLeave, function() if not rs.act then paintGrip(false) end end)

		local isOpen = false
		local function setOpen(s)
			isOpen = s
			GLB.menuOpen = s and true or false
			if GLB.FPSLaunchBtn then GLB.FPSLaunchBtn.Visible = not s end
			chrome.openGen = (chrome.openGen or 0) + 1
			local myGen = chrome.openGen
			if not s then saveNow() end -- сворачивание окна = сохранить сразу, не дожидаясь кадра ESP
			local k = fit()
			if s then
				applySize(false)
				pcall(TB.updateStatus, true)
			end
			if aim then aim.preview(s and curTab == "FOV") end
			if s then
				openBtn.Visible, panel.Visible = false, true
				if CFG.Anim then
					local targetPos = panel.Position
					scale.Scale, panel.GroupTransparency = k * 0.90, 1
					panel.Position = U(targetPos.X.Scale, targetPos.X.Offset, targetPos.Y.Scale, targetPos.Y.Offset + 14)
					tween(scale, GLB.TWEEN.spring, {Scale = k})
					tween(panel, GLB.TWEEN.smooth, {GroupTransparency = UICFG.MenuAlpha, Position = targetPos})
				else
					scale.Scale, panel.GroupTransparency = k, UICFG.MenuAlpha
				end
			else
				if CFG.Anim then
					local curPos = panel.Position
					tween(scale, GLB.TWEEN.exit, {Scale = k * 0.92})
					tween(panel, GLB.TWEEN.exit, {
						GroupTransparency = 1,
						Position = U(curPos.X.Scale, curPos.X.Offset, curPos.Y.Scale, curPos.Y.Offset + 10),
					})
					task.delay(0.19, function()
						if chrome.openGen == myGen and not isOpen and panel.Parent then
							panel.Visible, openBtn.Visible = false, true
							panel.Position = curPos
							GLB.TWEEN.pulse(openBtn, 0.80, GLB.TWEEN.spring)
						end
					end)
				else
					panel.Visible, openBtn.Visible = false, true
				end
			end
		end
		on(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
			if panel.Visible and isOpen then scale.Scale = fit() end
			applySize()
			clampGui(openBtn)
		end)

		-- Полный мобильный FPS Utility из отдельного модуля: всё его меню можно скрыть,
		-- а включённые FPS/графика/сеть продолжают работать и сохраняются самим модулем.
		GLB.FPSUtilityURL = "https://raw.githubusercontent.com/Unicrase/unicrase/arena/28748f86-unicrase/FPS_Unlocker_Mobile_v2_2.lua"
		function GLB.openFPSUtility()
			local currentMenuController = _G.UnicraseFPS_SetMenuOpen
			if type(currentMenuController) == "function" then
				local okVisible, isAlive = pcall(currentMenuController, true)
				if okVisible and isAlive then
					setOpen(false)
					return true
				end
			end
			if CFG.FpsUnlock then
				CFG.FpsUnlock = false
				pcall(fpsFflagSet, 60)
				applyFps()
				saveSoon()
			end
			local okSource, source = pcall(function() return game:HttpGet(GLB.FPSUtilityURL) end)
			if not okSource or type(source) ~= "string" or #source < 50000 then
				okSource, source = pcall(function() return HttpService:GetAsync(GLB.FPSUtilityURL) end)
			end
			if not okSource or type(source) ~= "string" or #source < 50000 then
				UIPlus.toast("FPS Utility", "Не удалось загрузить полный FPS Unlocker", "info")
				return false
			end
			local compiler
			pcall(function() compiler = loadstring end)
			if type(compiler) ~= "function" then
				pcall(function() compiler = getfenv().loadstring end)
			end
			if type(compiler) ~= "function" then
				UIPlus.toast("FPS Utility", "В этом окружении недоступен loadstring", "info")
				return false
			end
			local okCompile, chunk = pcall(compiler, source)
			if not okCompile or type(chunk) ~= "function" then
				UIPlus.toast("FPS Utility", "Не удалось скомпилировать FPS Utility", "info")
				return false
			end
			local previousFpsTheme = _G.UnicraseFPS_MainTheme
			_G.UnicraseFPS_MainTheme = {
				Win = C.Win, Side = C.Side, Card = C.Card, Input = C.Input, Line = C.Line, Sel = C.Sel,
				Hi = C.Hi, Mut = C.Mut, W = C.W, On = C.On, Mid = C.Mid, Acc = C.Acc, AccTx = C.AccTx,
				Danger = C.Danger, DangerBg = C.DangerBg, Outline = C.Line,
				Bg = C.Win, CardAlt = C.Sel, Stroke = C.Line, Accent = C.Acc, AccentDim = C.Hi,
				Green = C.On, Yellow = C.Mid, Red = C.Danger, Text = C.W, Sub = C.Mut,
				PillBg = C.Side, Off = C.Hi, DarkText = C.AccTx,
			}
			local okRun, runErr = pcall(chunk)
			_G.UnicraseFPS_MainTheme = previousFpsTheme
			if not okRun then
				UIPlus.toast("FPS Utility", "Ошибка запуска FPS Utility: " .. tostring(runErr):sub(1, 90), "info")
				return false
			end
			local startedMenuController = _G.UnicraseFPS_SetMenuOpen
			if type(startedMenuController) == "function" then pcall(startedMenuController, true) end
			setOpen(false)
			return true
		end

		-- Плоский список папок, как у референса: плитка со знаком слева и одна выделенная строка.
		-- Поиск и телеметрия закреплены снизу; на коротком экране прокручиваются только папки.
		local side = new("Frame", {Name = "Sidebar", Size = U(RAIL, Skin.RailBase, 1, -HDR), Position = O(0, HDR), BackgroundColor3 = mapBg(C.Side)}, panel)
		GLB.side[side] = true
		table.insert(bgFrames, side)
		new("Frame", {Size = U(0, 1, 1, 0), Position = U(1, -1, 0, 0), BackgroundColor3 = C.Line}, side)
		local tabsHolder = new("ScrollingFrame", {
			Name = "Folders", Size = U(1, -10, 1, -93), Position = O(6, 10), BackgroundTransparency = 1,
			ScrollBarThickness = 2, ScrollBarImageColor3 = C.Mut, ScrollBarImageTransparency = 0.65,
			CanvasSize = O(0, #folders * (TABH + TGAP)), ScrollingDirection = Enum.ScrollingDirection.Y,
			ElasticBehavior = Enum.ElasticBehavior.Never,
		}, side)
		local search = new("TextBox", {
			Name = "Search", Size = U(1, -20, 0, 28), Position = U(0, 10, 1, -77), BackgroundColor3 = C.Card,
			Text = "", PlaceholderText = "Поиск", TextColor3 = C.W, PlaceholderColor3 = C.Mut,
			FontFace = GM, TextSize = 12, TextXAlignment = XL, ClearTextOnFocus = false,
		}, side)
		Skin.field(search)
		new("UIPadding", {PaddingLeft = UDim.new(0, 29), PaddingRight = UDim.new(0, 26)}, search)
		UIPlus.enhanceSearch(side, search)
		local searchIcon = icon("Search", side, 13)
		searchIcon.Position = U(0, 25, 1, -63)
		local empty = new("TextLabel", {Size = U(1, -8, 0, 38), Position = O(4, 0), BackgroundTransparency = 1, TextWrapped = true,
			Text = "Ничего не найдено", TextColor3 = C.Mut, FontFace = GR, TextSize = 12, Visible = false}, tabsHolder)

		local pTitle = new("TextLabel", {
			Size = U(1 - RAIL, -Skin.RailBase - 148, 0, 24), Position = U(RAIL, Skin.RailBase + 42, 0, HDR + 9), BackgroundTransparency = 1, Text = "",
			TextColor3 = C.W, FontFace = GB, TextSize = 18, TextXAlignment = XL, TextTruncate = Enum.TextTruncate.AtEnd,
		}, panel)
		UIPlus.enhanceHeader(panel, HDR, RAIL)
		local pages, ptabs = {}, {}
		local function paintTab(t, sel, anim)
			t.selected = sel
			t.headIcon.Visible = sel
			t.h.locked, t.h.over, t.h.pressed = sel, false, false
			put(t.button, {BackgroundTransparency = sel and 0 or 1}, anim)
			put(t.st, {Transparency = sel and OUT.Idle or 1}, anim)
			if t.bar then
				put(t.bar, {
					BackgroundTransparency = sel and 0 or 1,
					BackgroundColor3 = C.Acc,
					Size = sel and O(3, 18) or O(3, 4),
				}, anim)
			end
			-- «Dim inactive folders»: неактивные папки гаснут, открытая остаётся яркой.
			local dim = UICFG.DimTabs and not sel
			put(t.label, {TextColor3 = sel and C.W or C.Mut, TextTransparency = dim and 0.35 or 0}, anim)
			put(t.tile, {BackgroundTransparency = dim and 0.35 or 0}, anim)
			put(t.tile, {BackgroundColor3 = sel and C.Acc or C.Card}, anim)
			if anim and sel and CFG.Anim then GLB.TWEEN.pulse(t.tile, 0.86, GLB.TWEEN.pop) end
			t.paintIcon(sel and C.AccTx or C.Mut, anim)
		end
		local function show(n)
			if not ptabs[n] then n = "Main" end
			local changed = curTab ~= n
			curTab, UICFG.Tab = n, n
			pTitle.Text = ptabs[n].label.Text
			if changed and CFG.Anim then
				pTitle.Position = U(RAIL, Skin.RailBase + 50, 0, HDR + 9)
				pTitle.TextTransparency = 0.45
				tween(pTitle, GLB.TWEEN.ui, {Position = U(RAIL, Skin.RailBase + 42, 0, HDR + 9), TextTransparency = 0})
			else
				pTitle.Position = U(RAIL, Skin.RailBase + 42, 0, HDR + 9)
				pTitle.TextTransparency = 0
			end
			if aim then aim.preview(isOpen and n == "FOV") end
			local tab = ptabs[n].button
			local y = tab.AbsolutePosition.Y - tabsHolder.AbsolutePosition.Y
			local overflow = y + tab.AbsoluteSize.Y - tabsHolder.AbsoluteSize.Y
			if y < 0 or overflow > 0 then
				tabsHolder.CanvasPosition = V2(0, math.max(0, tabsHolder.CanvasPosition.Y + (y < 0 and y or overflow)))
			end
			for k, f in pages do
				local sel = k == n
				if sel and not f.Visible and CFG.Anim then
					f.Position, f.Visible = pagePos(12), true
					tween(f, GLB.TWEEN.smooth, {Position = pagePos()})
				else
					f.Visible = sel
					if sel then f.Position = pagePos() end
				end
				local t = ptabs[k]
				if t.selected ~= sel then paintTab(t, sel, t.selected ~= nil) end
			end
		end
		for i, folder in folders do
			local n = folder.id
			local tb = new("TextButton", {
				Name = n, Size = U(1, -5, 0, TABH), Position = O(2, (i-1) * (TABH + TGAP)), BackgroundColor3 = C.Sel,
				BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
			}, tabsHolder)
			rr(tb, 11)
			local st = outline(tb, 1)
			local bar = new("Frame", {Size = O(3, 16), AnchorPoint = V2(0, 0.5), Position = U(0, 2, 0.5, 0),
				BackgroundColor3 = C.Acc, BackgroundTransparency = 1, Active = false}, tb)
			round(bar, 2)
			local tile = new("Frame", {Size = O(24, 24), Position = U(0, 8, 0.5, 0), AnchorPoint = V2(0, 0.5), BackgroundColor3 = C.Card}, tb)
			rr(tile, 8, 12)
			local _, icPaint = icon(n, tile, 15)
			local headIcon = icon(n, panel, 18, C.W)
			headIcon.Position, headIcon.Visible = U(RAIL, Skin.RailBase + 24, 0, HDR + 21), false
			local lbl = new("TextLabel", {
				Size = U(1, -50, 1, 0), Position = O(40, 0), BackgroundTransparency = 1, Text = folder.title or n, TextColor3 = C.Mut,
				FontFace = GM, TextSize = 13, TextXAlignment = XL, TextTruncate = Enum.TextTruncate.AtEnd, Active = false,
			}, tb)
			local dot = new("Frame", {Size = O(5, 5), AnchorPoint = V2(1, 0.5), Position = U(1, -6, 0.5, 0),
				BackgroundColor3 = C.On, BackgroundTransparency = 1, Active = false}, tb)
			round(dot, 3)
			ptabs[n] = {button = tb, st = st, bar = bar, tile = tile, label = lbl, dot = dot, headIcon = headIcon, paintIcon = icPaint, h = hoverable(tb, st, {base = 1})}
			local pg
			if not folder.ownScroll then
				pg = new("ScrollingFrame", {
					Name = n .. "Page", Size = PAGE_SIZE, Position = pagePos(), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
					ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 2, ScrollBarImageColor3 = C.Mut, ScrollBarImageTransparency = 0.6,
					CanvasSize = U(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
				}, panel)
				-- отступы, чтобы тонкие обводки карточек не обрезались краем прокрутки
				new("UIPadding", {
					PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2), PaddingRight = UDim.new(0, 8),
				}, pg)
			else
				pg = new("Frame", {Name = n .. "Page", Size = PAGE_SIZE, Position = pagePos(), BackgroundTransparency = 1, Visible = false}, panel)
			end
			local listLay = new("UIListLayout", {Padding = UDim.new(0, rowGap()), SortOrder = Enum.SortOrder.LayoutOrder}, pg)
			GLB.lists[listLay] = true
			pages[n] = pg
			on(tb.Activated, function()
				-- при активном поиске папка ведёт к ближайшему совпадению в ней, а не к началу страницы
				show(n)
				if searchTerms and #searchTerms() > 0 then
					local i = nearestIn(n)
					if i then showHit(i) end
				end
			end)
		end

		table.insert(repaints, function()
			for n, t in ptabs do paintTab(t, n == curTab, false) end
		end)

		-- индикаторы «включено»: шапка (ESP / AIM) и точки на вкладках; обновляются из frame() раз в 0.1 с, только при изменении
		local stCache = {}
		local function flag(key, v, apply)
			v = v and true or false
			if stCache[key] == v then return end
			stCache[key] = v
			apply(v)
		end
		statusFn = function()
			flag("hESP", CFG.On, function(o) espDot.BackgroundColor3 = o and C.On or C.Mut; UIPlus.paintStatus() end)
			flag("hAIM", AIMCFG.Enabled, function(o) aimDot.BackgroundColor3 = o and C.On or C.Mut; UIPlus.paintStatus() end)
			flag("hTB", AIMCFG.TbEnabled, function() UIPlus.paintStatus() end)
			flag("hRCS", AIMCFG.Rcs, function() UIPlus.paintStatus() end)
			flag("tMain", CFG.On, function(o) ptabs.Main.dot.BackgroundTransparency = o and 0 or 1 end)
			flag("tAim", AIMCFG.Enabled or AIMCFG.TbEnabled, function(o) ptabs.Aim.dot.BackgroundTransparency = o and 0 or 1 end)
			flag("tFOV", AIMCFG.Enabled and AIMCFG.ShowFOV, function(o) ptabs.FOV.dot.BackgroundTransparency = o and 0 or 1 end)
			flag("tHitbox", AIMCFG.Hitbox or AIMCFG.HeadHitbox or AIMCFG.HbVis, function(o)
				if ptabs.Hitbox then ptabs.Hitbox.dot.BackgroundTransparency = o and 0 or 1 end
			end)
		end
		UIPlus.paintStatus()

		new("Frame", {Size = U(1, -20, 0, 1), Position = U(0, 10, 1, -41), BackgroundColor3 = C.Line}, side)
		counterLbl = new("TextLabel", {Size = U(1, -20, 0, 16), Position = U(0, 12, 1, -38), BackgroundTransparency = 1,
			Text = "Players: 0 • NPC: 0", TextColor3 = C.Mut, FontFace = GM, TextSize = 11, TextXAlignment = XL}, side)
		statsCard = new("Frame", {Size = U(1, -20, 0, 15), Position = U(0, 12, 1, -21), BackgroundTransparency = 1, Visible = CFG.ShowStats}, side)
		statsFps = new("TextLabel", {Size = U(0.5, 0, 1, 0), BackgroundTransparency = 1,
			Text = "-- FPS", TextColor3 = C.Mut, FontFace = GM, TextSize = 10, TextXAlignment = XL}, statsCard)
		statsPing = new("TextLabel", {Size = U(0.5, 0, 1, 0), Position = S(0.5, 0), BackgroundTransparency = 1,
			Text = "-- ms", TextColor3 = C.Mut, FontFace = GM, TextSize = 10, TextXAlignment = XL}, statsCard)

		-- ===== Папка ESP (Main): что подсвечивать, как выглядит подсветка и какие цели фильтровать =====
		-- Сначала включение, затем цели, затем внешний вид, затем фильтры: папка читается сверху вниз без прыжков.
		local pm = pages.Main
		sectionLabel(pm, "ESP", 0)
		local _, paintToggle = toggleCard(pm, "Enable ESP", 1, function() return CFG.On end, function(v)
			CFG.On = v
			updAll()
			KB.refresh()
		end)
		GLB.espRefresh = function()
			updAll()
			for _, fn in repaints do fn() end
		end
		table.insert(repaints, function() paintToggle(false); KB.refresh() end)

		sectionLabel(pm, "ЦЕЛИ ПОДСВЕТКИ", 2)
		-- сегментированный переключатель: выбранный сегмент светлее и с тонким контуром
		local segTrack = new("Frame", {Size = U(1, 0, 0, 40), BackgroundColor3 = C.Card, LayoutOrder = 3}, pm)
		rr(segTrack, 11)
		outline(segTrack)
		local segInd = new("Frame", {Size = U(1 / 3, -6, 1, -6), Position = U(0, 3, 0, 3), BackgroundColor3 = C.Sel, Active = false}, segTrack)
		rr(segInd, 9)
		outline(segInd, OUT.Hover)
		local segBtns = {}
		local function paintSeg(anim)
			local idx = table.find(MODES, CFG.Mode) or 1
			local pos = U((idx - 1) / 3, 3, 0, 3)
			if anim then tween(segInd, GLB.TWEEN.pop, {Position = pos}) else segInd.Position = pos end
			for i, b in segBtns do
				if anim then tween(b, fast, {TextColor3 = i == idx and C.W or C.Mut}) else b.TextColor3 = i == idx and C.W or C.Mut end
			end
		end
		table.insert(repaints, function() paintSeg(false) end)
		for i, m in MODES do
			segBtns[i] = new("TextButton", {
				Size = U(1 / 3, 0, 1, 0), Position = U((i - 1) / 3, 0, 0, 0), BackgroundTransparency = 1,
				Text = m, FontFace = GB, TextSize = 12, TextColor3 = C.Mut, AutoButtonColor = false, ZIndex = 2,
			}, segTrack)
			on(segBtns[i].Activated, function()
				CFG.Mode = m
				paintSeg(true)
				updAll()
				saveSoon()
			end)
		end

		-- список переключателей из CFG: {название, ключ, колбэк}
		local function makeChips(parent, list)
			for i, d in list do
				local key, cb = d[2], d[3]
				local _, paint = toggleCard(parent, d[1], i, function() return CFG[key] end, function(v)
					CFG[key] = v
					if cb then cb() end
				end)
				table.insert(repaints, function() paint(false) end)
			end
		end
		sectionLabel(pm, "ОТОБРАЖЕНИЕ", 4)
		makeChips(chipGrid(pm, 5), {
			{"Highlight", "Hl"}, {"Names", "Names"}, {"HP bar", "HP"}, {"HP %", "Pct"},
			{"Team check", "TeamCheck", updAll}, {"Hide dead", "HideDead"},
			{"Rainbow", "Rainbow", refreshHL}, {"Display name", "Disp"},
		})

		-- размеры и прозрачность подсветки: раньше жили в отдельной папке, теперь рядом с самим ESP
		sectionLabel(pm, "РАЗМЕР И ПРОЗРАЧНОСТЬ", 6)
		local sOrd = 6
		local function slider(title, key, min, max, pct, fmt)
			sOrd += 1
			local _, paint = sliderCard(pm, title, sOrd, min, max,
				function() return CFG[key] end,
				function(v)
					CFG[key] = pct and v or math.floor(v + 0.5)
					refreshHL()
				end,
				function(v)
					if fmt then return fmt(v) end
					if pct then return math.floor(v * 100 + 0.5) .. "%" end
					return tostring(v)
				end,
				not pct and 1 or nil)
			table.insert(repaints, function() paint() end)
		end
		slider("Fill strength", "Fill", 0, 1, true)
		slider("Outline opacity", "Outline", 0, 1, true)
		slider("Name size", "NameSize", 10, 30)
		slider("Name length", "NameLen", 3, 20)
		slider("ESP max distance", "MaxDist", 50, DIST_MAX, false, function(v) return v >= DIST_MAX and "∞" or v .. "m" end)
		slider("Limit count", "LimitN", 1, 31)
		-- маркер далёких целей: на дистанции Highlight почти не виден, рамка держит цель на виду
		slider("Marker from", "MarkerFrom", 30, 600, false, function(v) return v .. "m" end)

		-- фильтры целей: рядом с размерами, потому что тоже влияют только на подсветку
		sectionLabel(pm, "ФИЛЬТРЫ", 13)
		local _, paintMarker = toggleCard(pm, "Far marker", 14, function() return CFG.Marker end, function(v) CFG.Marker = v end,
			"Рамка вокруг далёкой цели: подсветка вдали почти не видна, маркер виден всегда")
		table.insert(repaints, function() paintMarker(false) end)
		makeChips(chipGrid(pm, 15), {
			{"Distance", "Dist"}, {"HP color", "HPColor", refreshHL}, {"Limit nearest", "Limit"}, {"Hide native", "HideNative"},
		})
		local _, paintFriend = cycleCard(pm, "Friends", 15, function() return CFG.FriendMode end, function()
			local order = {"Off", "Color", "Hide"}
			CFG.FriendMode = order[(table.find(order, CFG.FriendMode) or 1) % 3 + 1]
			updAll()
		end, function() return CFG.FriendMode ~= "Off" end)
		table.insert(repaints, paintFriend)
		new("TextLabel", {
			Size = U(1, 0, 0, 28), BackgroundTransparency = 1, TextWrapped = true, LayoutOrder = 16,
			Text = "Friends: Off — как обычные цели, Color — цвет друзей (выбирается ниже), Hide — не показывать.",
			TextColor3 = C.Mut, FontFace = GM, TextSize = 10, TextXAlignment = XL, TextYAlignment = Enum.TextYAlignment.Top,
		}, pm)
		buildFriendColor(pm, 17, repaints)

		-- ===== Страница Color =====
		local refreshPicker
		sectionLabel(pages.Color, "PALETTE", 0)
		local ctabRow = row(pages.Color, 30, 5, 1)
		local ctab = {}
		local function tabsPaint()
			for n, t in ctab do
				t.dot.BackgroundColor3 = hsv(col[n])
				colorTabSel(t, n == cur)
			end
		end
		for i, n in {"Fill", "Outline", "Name", "NPC", "Friend"} do
			ctab[n] = colorTab(ctabRow, n, U(1 / 5, -4, 1, 0), i, function() cur = n; refreshPicker() end)
		end
		local _card
		_card, refreshPicker = makePicker(pages.Color, 2, function() return col[cur] end, function()
			refreshHL()
			if GLB.refreshFriendColor then GLB.refreshFriendColor() end
		end, tabsPaint)
		GLB.refreshPalette = refreshPicker
		table.insert(repaints, function() refreshPicker() end)

		-- ===== v4.1: TEAM COLORS (страница Color) =====
		do
			local pc, ord, paints, pickRefresh = pages.Color, 9, {}, nil
			local function nx() ord += 1 return ord end
			local function repaintAll()
				for _, fn in paints do fn() end
				if pickRefresh then pickRefresh() end
			end
			table.insert(repaints, repaintAll)
			local function apply() refreshHL() repaintAll() end
			local function nextOf(list, v) return list[(table.find(list, v) or 0) % #list + 1] end

			sectionLabel(pc, "TEAM COLORS", nx())
			local function tog(text, key, desc)
				local _, p = toggleCard(pc, text, nx(), function() return CFG[key] end, function(v) CFG[key] = v refreshHL() end, desc)
				table.insert(paints, p)
			end
			tog("Enable Friendly Color", "TcFriend", "Союзники (виден при Team check = OFF)")
			tog("Enable Enemy Color", "TcEnemy", "Игроки из других команд")
			tog("Enable NPC Color", "TcNPC", "Нейтральные NPC")
			tog("Apply colors to all elements", "TcAll", "Всё цветом Team: заливка, бокс, имя, скелет, трасса")
			tog("Show Tracers", "Tracers", "Линии к целям (цвет Tracer)")
			tog("Show Skeleton", "Skeleton", "Скелет целей (цвет Skeleton)")

			local function cyc(text, getv, nextv)
				local _, p = cycleCard(pc, text, nx(), getv, function() nextv() apply() end)
				table.insert(paints, p)
			end
			cyc("Team color preset", function() return CFG.TcPair end, function()
				local n = nextOf(TC.PairOrder, CFG.TcPair)
				local p = TC.Pairs[n]
				if p then
					CFG.TcFP, CFG.TcEP = p[1], p[2]
					TC.put("Friend", TC.FP[p[1]]) TC.put("Enemy", TC.EP[p[2]])
				else
					CFG.TcFP, CFG.TcEP = "Custom", "Custom"
				end
				CFG.TcPair = n
			end)
			cyc("Friendly color preset", function() return CFG.TcFP end, function()
				CFG.TcFP = nextOf(TC.FPOrder, CFG.TcFP)
				if TC.FP[CFG.TcFP] then TC.put("Friend", TC.FP[CFG.TcFP]) end
				TC.sync()
			end)
			cyc("Enemy color preset", function() return CFG.TcEP end, function()
				CFG.TcEP = nextOf(TC.EPOrder, CFG.TcEP)
				if TC.EP[CFG.TcEP] then TC.put("Enemy", TC.EP[CFG.TcEP]) end
				TC.sync()
			end)

			sectionLabel(pc, "CUSTOM COLOR PICKER  (Box = обводка, при Apply to all берётся Team)", nx())
			local sideSel, elemSel, stabs, etabs = "Friend", "Team", {}, {}
			local function tabsPaint()
				for n, t in stabs do
					t.dot.BackgroundColor3 = hsv(col["TC" .. n .. elemSel])
					colorTabSel(t, n == sideSel)
				end
				for n, t in etabs do
					t.dot.BackgroundColor3 = hsv(col["TC" .. sideSel .. n])
					colorTabSel(t, n == elemSel)
				end
			end
			local sRow = row(pc, 30, 5, nx())
			for i, n in TC.Sides do
				stabs[n] = colorTab(sRow, TC.Label[n], U(1 / 3, -4, 1, 0), i, function() sideSel = n pickRefresh() end)
			end
			local eRow = row(pc, 30, 5, nx())
			for i, n in TC.Elems do
				etabs[n] = colorTab(eRow, n, U(1 / 4, -4, 1, 0), i, function() elemSel = n pickRefresh() end)
			end
			local _pk
			_pk, pickRefresh = makePicker(pc, nx(), function() return col["TC" .. sideSel .. elemSel] end, function()
				if sideSel == "Friend" then CFG.TcFP = "Custom" elseif sideSel == "Enemy" then CFG.TcEP = "Custom" end
				TC.sync()
				refreshHL()
				for _, fn in paints do fn() end
			end, tabsPaint)
			local resetTC = button(pc, "Reset Team Colors", {Size = U(1, 0, 0, 40), LayoutOrder = nx()})
			on(resetTC.Activated, function() TC.reset() apply() end)
			pickRefresh()
		end

		-- ===== Страница Players =====
		local pp = pages.Players
		local pl = pp:FindFirstChildOfClass("UIListLayout")
		if pl then pl:Destroy() end
		local listView = new("Frame", {Size = S(1, 1), BackgroundTransparency = 1}, pp)
		new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, listView)
		local head = row(listView, 26, 6, 1)
		new("TextLabel", {
			Size = U(1, -66, 1, 0), BackgroundTransparency = 1, Text = "Tap: Mark / Hide • □: select",
			TextColor3 = C.Mut, FontFace = GM, TextSize = 11, TextXAlignment = XL, LayoutOrder = 1,
		}, head)
		local clearBtn = button(head, "Clear", {Size = O(60, 26), TextSize = 11, TextColor3 = C.Mut, LayoutOrder = 2})
		local listUI = new("ScrollingFrame", {
			Size = U(1, 0, 1, -104), LayoutOrder = 4, BackgroundTransparency = 1, BorderSizePixel = 0,
			ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 2, ScrollBarImageColor3 = C.Mut, ScrollBarImageTransparency = 0.6,
			CanvasSize = U(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		}, listView)
		new("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.Name}, listUI)
		new("UIPadding", {
			PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2), PaddingRight = UDim.new(0, 8),
		}, listUI)

		-- --- экран настроек одного игрока ---
		local detail = new("ScrollingFrame", {
			Size = S(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
			ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 2, ScrollBarImageColor3 = C.Mut, ScrollBarImageTransparency = 0.6,
			CanvasSize = U(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		}, pp)
		new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, detail)
		new("UIPadding", {
			PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2), PaddingRight = UDim.new(0, 8),
		}, detail)
		local selP, pcur = nil, "Fill"
		local paintDetail, pickRefresh

		local dHead = row(detail, 28, 6, 1)
		local backBtn = button(dHead, "‹ Back", {Size = O(64, 28), TextSize = 11, LayoutOrder = 1})
		local dName = new("TextLabel", {
			Size = U(1, -70, 1, 0), BackgroundTransparency = 1, Text = "", TextColor3 = C.W, FontFace = GB,
			TextSize = 12, TextXAlignment = XL, TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 2,
		}, dHead)
		sectionLabel(detail, "ЭЛЕМЕНТЫ (Auto = как в общих настройках)", 2)
		local dgrid = chipGrid(detail, 3)
		local TRI = {
			{"Nickname", "Name"}, {"Highlight", "Hl"}, {"Fill", "Fill"},
			{"Outline", "Outline"}, {"HP bar", "HP"}, {"Distance", "Dist"},
		}
		local triLbl = {}
		for i, d in TRI do
			local b = Skin.setting(dgrid, i, true)
			new("TextLabel", {
				Size = U(1, -88, 1, 0), Position = O(Skin.Inset, 0), BackgroundTransparency = 1, Text = d[1],
				TextColor3 = C.W, FontFace = GM, TextSize = 12, TextXAlignment = XL, TextTruncate = Enum.TextTruncate.AtEnd, Active = false,
			}, b)
			triLbl[d[2]] = new("TextLabel", {
				Size = O(46, 24), AnchorPoint = V2(1, 0.5), Position = U(1, -Skin.Inset, 0.5, 0), BackgroundColor3 = C.Sel,
				FontFace = GM, TextSize = 12, Text = "Auto", TextColor3 = C.Mut, Active = false,
			}, b)
			rr(triLbl[d[2]], 9)
			on(b.Activated, function()
				if not selP then return end
				local id = tostring(selP.UserId)
				local e = pset[id] or {}
				local v = e[d[2]]
				e[d[2]] = v == nil and "On" or v == "On" and "Off" or nil
				pset[id] = e
				GLB.cleanPs(id)
				paintDetail()
				upd(selP.Character, selP)
				refreshHL()
				saveSoon()
			end)
		end
		sectionLabel(detail, "ЦВЕТА ИГРОКА", 6)
		local ctabs = row(detail, 30, 5, 7)
		local pctab = {}
		local function ctabPaint()
			local e = selP and pset[tostring(selP.UserId)]
			for n, t in pctab do
				local c = e and e.cols and e.cols[n] or col[n]
				t.dot.BackgroundColor3 = hsv(c)
				colorTabSel(t, n == pcur)
			end
		end
		for i, n in PCOLS do
			pctab[n] = colorTab(ctabs, n, U(1 / 3, -4, 1, 0), i, function() pcur = n; pickRefresh() end)
		end
		local function getPC(edit)
			if not selP then return col[pcur] end
			local id = tostring(selP.UserId)
			local e = pset[id]
			local c = e and e.cols and e.cols[pcur]
			if c then return c end
			if not edit then return col[pcur] end
			e = e or {}
			pset[id] = e
			e.cols = e.cols or {}
			local g = col[pcur]
			c = {h = g.h, s = g.s, v = g.v}
			e.cols[pcur] = c
			return c
		end
		local _pc
		_pc, pickRefresh = makePicker(detail, 8, getPC, refreshHL, ctabPaint)
		local rrow = row(detail, 32, 6, 9)
		local useGlobal = button(rrow, "Use global color", {Size = U(0.5, -3, 1, 0), TextSize = 11, LayoutOrder = 1})
		local resetP = button(rrow, "Reset player", {Size = U(0.5, -3, 1, 0), TextSize = 11, LayoutOrder = 2}, {danger = true})
		on(useGlobal.Activated, function()
			if not selP then return end
			local id = tostring(selP.UserId)
			local e = pset[id]
			if e and e.cols then e.cols[pcur] = nil end
			GLB.cleanPs(id)
			refreshHL()
			paintDetail()
			saveSoon()
		end)
		on(resetP.Activated, function()
			if not selP then return end
			pset[tostring(selP.UserId)] = nil
			upd(selP.Character, selP)
			refreshHL()
			paintDetail()
			saveSoon()
		end)
		paintDetail = function()
			if not selP then return end
			dName.Text = selP.DisplayName .. "  @" .. selP.Name
			local e = pset[tostring(selP.UserId)]
			for k, lbl in triLbl do
				local v = e and e[k]
				lbl.Text = v or "Auto"
				put(lbl, {TextColor3 = v == "On" and C.W or v == "Off" and C.Off or C.Mut}, CFG.Anim)
			end
			pickRefresh()
			if GLB.paintPlayerTargetDetail then GLB.paintPlayerTargetDetail() end
		end
		GLB.buildPlayerTargetDetail(detail, function() return selP end, function(p)
			upd(p.Character, p)
			refreshHL()
		end)
		closeDetail = function()
			selP = nil
			detail.Visible = false
			listView.Visible = true
			if CFG.Anim then
				listView.Position = O(-14, 0)
				tween(listView, GLB.TWEEN.smooth, {Position = O(0, 0)})
			else
				listView.Position = O(0, 0)
			end
		end
		local function openDetail(p)
			selP, pcur = p, "Fill"
			listView.Visible = false
			detail.Visible = true
			detail.CanvasPosition = V2(0, 0)
			if CFG.Anim then
				detail.Position = O(18, 0)
				tween(detail, GLB.TWEEN.smooth, {Position = O(0, 0)})
			else
				detail.Position = O(0, 0)
			end
			paintDetail()
		end
		on(backBtn.Activated, closeDetail)

		-- --- список игроков ---
		local rowsUI = {}
		local RING = Color3.fromRGB(90, 90, 100)
		local function paintRow(p)
			local r = rowsUI[p]
			if not r then return end
			local st = marks[p.UserId]
			r.tag.Text = st == "Mark" and "Marked" or st == "Hide" and "Hidden" or "Visible"
			local tc = st == "Mark" and hsv(col.Mark) or st == "Hide" and C.Off or C.Mut
			tween(r.tag, fast, {TextColor3 = tc})
			tween(r.btn, fast, {BackgroundColor3 = st == "Mark" and C.Sel
				or st == "Hide" and Color3.fromRGB(34, 24, 26) or C.Card})
			put(r.acc, {BackgroundColor3 = tc, BackgroundTransparency = st and 0 or 1}, CFG.Anim)
			put(r.ring, {Color = (CFG.TeamColors and p.Team and p.Team.TeamColor) and p.Team.TeamColor.Color or RING}, CFG.Anim)
			r.sub.Text = p.Team and p.Team.Name or ("@" .. p.Name)
			local selected = GLB.PlayerSelection and GLB.PlayerSelection[p.UserId] ~= nil
			r.select.Text = selected and "✓" or "○"
			r.select.TextColor3 = selected and C.On or C.Mut
			r.select.BackgroundColor3 = selected and C.Sel or C.Card
		end
		local function refreshRows() for p in rowsUI do paintRow(p) end end
		GLB.buildPlayerBulkToolbar(listView, rowsUI, refreshRows, function() updAll(); refreshHL() end)
		plrHook = paintRow
		table.insert(repaints, function() refreshRows(); paintDetail() end)
		local function addRow(p)
			if p == LP or rowsUI[p] then return end
			local b = button(listUI, "", {Size = U(1, 0, 0, 48), BackgroundColor3 = C.Card, Name = p.Name:lower()})
			local acc = new("Frame", {Size = O(3, 20), Position = O(6, 14), BackgroundColor3 = C.W, BackgroundTransparency = 1, BorderSizePixel = 0, Active = false}, b)
			round(acc, 2)
			local av = new("ImageLabel", {Size = O(30, 30), Position = O(14, 9), BackgroundColor3 = C.Input, Active = false}, b)
			rr(av, 10, 18)
			local ring = stroke(av, RING, 0, 1.5)
			new("TextLabel", {
				Size = U(1, -140, 0, 18), Position = O(54, 6), BackgroundTransparency = 1, Text = p.DisplayName,
				TextColor3 = C.W, FontFace = GB, TextSize = 12, TextXAlignment = XL, TextTruncate = Enum.TextTruncate.AtEnd, Active = false,
			}, b)
			local sub = new("TextLabel", {
				Size = U(1, -150, 0, 14), Position = O(54, 25), BackgroundTransparency = 1, Text = "",
				TextColor3 = C.Mut, FontFace = GM, TextSize = 10, TextXAlignment = XL, TextTruncate = Enum.TextTruncate.AtEnd, Active = false,
			}, b)
			local tag = new("TextLabel", {
				Size = O(46, 48), AnchorPoint = V2(1, 0), Position = U(1, -68, 0, 0), BackgroundTransparency = 1,
				Text = "Visible", TextColor3 = C.Mut, FontFace = GB, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Right, Active = false,
			}, b)
			local selectBtn = new("TextButton", {
				Name = "SelectPlayer", Size = O(24, 24), AnchorPoint = V2(1, 0.5), Position = U(1, -38, 0.5, 0),
				BackgroundColor3 = C.Card, Text = "○", TextColor3 = C.Mut, FontFace = GB, TextSize = 16,
				AutoButtonColor = false, ZIndex = 2,
			}, b)
			rr(selectBtn, 7)
			outline(selectBtn)
			-- кнопка справа: персональные настройки подсветки
			local gear = Skin.iconAction(b, "Next", 0, {
				Name = "PlayerDetail", Size = O(28, 28), AnchorPoint = V2(1, 0.5), Position = U(1, -5, 0.5, 0), TextSize = 18, ZIndex = 2,
			})
			rowsUI[p] = {btn = b, tag = tag, acc = acc, ring = ring, sub = sub, select = selectBtn}
			task.spawn(function()
				local ok, img = pcall(Players.GetUserThumbnailAsync, Players, p.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
				if ok and av.Parent then av.Image = img end
			end)
			paintRow(p)
			on(b.Activated, function()
				local st = marks[p.UserId]
				marks[p.UserId] = st == nil and "Mark" or st == "Mark" and "Hide" or nil
				paintRow(p)
				upd(p.Character, p)
				refreshHL()
			end)
			on(selectBtn.Activated, function()
				GLB.PlayerSelection = GLB.PlayerSelection or {}
				if GLB.PlayerSelection[p.UserId] then GLB.PlayerSelection[p.UserId] = nil else GLB.PlayerSelection[p.UserId] = p end
				paintRow(p)
				if GLB.PlayerBulkRefresh then GLB.PlayerBulkRefresh() end
			end)
			on(gear.Activated, function() openDetail(p) end)
		end
		on(clearBtn.Activated, function()
			table.clear(marks)
			refreshRows()
			updAll()
			saveSoon()
			UIPlus.toast("Player marks cleared", "Все метки игроков сброшены", "info")
		end)
		for _, p in Players:GetPlayers() do addRow(p) end
		on(Players.PlayerAdded, addRow)
		on(Players.PlayerRemoving, function(p)
			if selP == p then closeDetail() end
			if GLB.PlayerSelection then GLB.PlayerSelection[p.UserId] = nil end
			if rowsUI[p] then rowsUI[p].btn:Destroy() rowsUI[p] = nil end
			if GLB.PlayerBulkRefresh then GLB.PlayerBulkRefresh() end
		end)

		-- ===== Страница Performance =====
		local pv2 = pages.Visual
		sectionLabel(pv2, "PERFORMANCE", 0)
		local perfChips = {
			{"Team colors", "TeamColors", function() refreshHL(); refreshRows() end},
			{"Size by dist", "DistScale"},
			{"Animations", "Anim"},
			{"FPS / ping", "ShowStats", function() statsCard.Visible = CFG.ShowStats end},
		}
		makeChips(chipGrid(pv2, 1), perfChips)
		on(button(pv2, "Открыть полное FPS-меню", {
			Size = U(1, 0, 0, 42), LayoutOrder = 2,
		}, {primary = true}).Activated, function()
			GLB.openFPSUtility()
		end)
		-- частота обновления ESP (подписи, HP-бары, ранги): чем ниже, тем меньше нагрузка на слабых телефонах
		local HZ_STEPS = {60, 30, 20, 10}
		local _, paintHz = cycleCard(pv2, "ESP update rate", 3, function() return CFG.EspHz .. " Hz" end, function()
			CFG.EspHz = HZ_STEPS[(table.find(HZ_STEPS, CFG.EspHz) or 0) % #HZ_STEPS + 1]
		end)
		table.insert(repaints, paintHz)
		local lowBtn = button(pv2, "Low-end preset", {Size = U(1, 0, 0, 40), LayoutOrder = 4})
		on(lowBtn.Activated, function()
			CFG.Anim, CFG.DistScale, CFG.Limit, CFG.LimitN, CFG.EspHz = false, false, true, 12, 20
			for _, fn in repaints do fn() end
			saveSoon()
			UIPlus.toast("Low-end preset", "Анимации выкл • 12 целей • ESP 20 Hz", "on")
		end)
		new("TextLabel", {
			Size = U(1, 0, 0, 40), BackgroundTransparency = 1, TextWrapped = true, LayoutOrder = 5,
			Text = "Low-end: без анимаций, 12 ближайших целей, ESP 20 Гц. Чем ниже частота ESP, тем реже обновляются подписи и HP-бары.",
			TextColor3 = C.Mut, FontFace = GM, TextSize = 10, TextXAlignment = XL, TextYAlignment = Enum.TextYAlignment.Top,
		}, pv2)

		-- ===== Страница Appearance (настройки интерфейса) =====
		-- Всё применяется в реальном времени. Menu Scale / Transparency / Background — само окно;
		-- UI Scale — плавающие элементы (кнопка AIM, кнопка меню и HUD).
		local pa = pages.Appearance
		-- Одна перекраска вида для Appearance: HUD + подписи, ряды и яркость панели.
		-- Определяется внутри startMain: живёт рядом со страницей, ползунки которой её дёргают.
		local function liveLook()
			if GLB.hudStyle then GLB.hudStyle() end
			applyLook2()
		end
		local ao = 0
		local function nextA() ao += 1 return ao end
		local function pct(v) return string.format("%d%%", math.floor(v * 100 + 0.5)) end

		local function applyGlass()
			local t = (bgImg.Visible and bgImg.Image ~= "") and UICFG.CardAlpha or 0
			glassNow = t
			for o in glass do
				if o.Parent then
					o.BackgroundTransparency = o:IsDescendantOf(panel) and t or 0
				else
					glass[o] = nil
				end
			end
		end
		local function applyLook()
			if isOpen then
				panel.GroupTransparency = UICFG.MenuAlpha
				scale.Scale = fit()
			end
			applySize()
			for _, f in bgFrames do f.BackgroundTransparency = UICFG.BgAlpha end
			bgImg.ImageTransparency = UICFG.BgImgAlpha
			bgImg.ScaleType = FIT_TYPES[UICFG.BgImgFit] or Enum.ScaleType.Crop
			applyGlass()
			applyRadius()
			-- контуры: ползунки Appearance живые, поэтому уже созданные обводки красим здесь.
			-- Ключ — сам UIStroke; толщина и прозрачность берутся из настроек.
			for st, base in GLB.strokes do
				if st.Parent then
					-- толщина — только у кнопок (поле и обводка карточек остаются тонкой линией),
					-- прозрачность — у всех: «контуры меню» это единая настройка
					if st:GetAttribute("BtnStroke") then st.Thickness = UICFG.BtnStroke or 1 end
					st.Transparency = math.clamp(base * ((UICFG.BtnStrokeAlpha or 95) / 95), 0, 1)
				else
					GLB.strokes[st] = nil
				end
			end
			-- поле ввода: своя толщина, чтобы рамка не распухала вместе с кнопками
			for st in GLB.fields do
				if st.Parent then st.Thickness = UICFG.FieldStroke or 1 else GLB.fields[st] = nil end
			end
			if GLB.menuStroke and GLB.menuStroke.Parent then
				GLB.menuStroke.Thickness = UICFG.MenuStroke or 1
				GLB.menuStroke.Transparency = math.clamp(OUT.Window * ((UICFG.MenuStrokeAlpha or 89) / 89), 0, 1)
			end
			for s in GLB.floatScales do
				if not s.Parent then
					GLB.floatScales[s] = nil
				else
					s.Scale = UICFG.UIScale -- масштабом больше не владеет ни одна анимация
				end
			end
		end
		local function paintAccents()
			applyAccent()
			for inst, props in GLB.accents do
				if inst.Parent then
					for prop, token in props do inst[prop] = C[token] end
				else
					GLB.accents[inst] = nil
				end
			end
		end
		local pend = false
		local function accentLive() -- во время перетаскивания палитры: быстро красим акценты, переключатели — раз в 0.12 с
			paintAccents()
			if pend then return end
			pend = true
			task.delay(0.12, function()
				pend = false
				if alive then
					for _, fn in repaints do fn() end
				end
			end)
		end

		local themeTabs = {}
		local function paintThemeTabs()
			for name, t in themeTabs do
				if name == "Custom" then
					-- «своя» тема показывает четыре текущих цвета палитры, чтобы её было видно в списке
					t.dot.BackgroundColor3 = palColor(UICFG.Pal.Hi, defaultPal("Hi"))
				else
					local h = THEMES[name].Hi
					t.dot.BackgroundColor3 = Color3.fromRGB(h[1], h[2], h[3])
				end
				colorTabSel(t, UICFG.Theme == name)
			end
		end
		local function setTheme(name)
			if name ~= "Custom" and not THEMES[name] then return end
			local old = {}
			for _, k in GLB.PAL do old[C[k]:ToHex()] = k end
			UICFG.Theme = name
			applyPalette(name)
			local function swap(inst, prop)
				local k = old[inst[prop]:ToHex()]
				if k then inst[prop] = C[k] end
			end
			local roots = {gui}
			if aim and aim.overlay then table.insert(roots, aim.overlay) end
			for _, root in roots do
				for _, d in root:GetDescendants() do
					if d:IsA("GuiObject") then swap(d, "BackgroundColor3") end
					if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then swap(d, "TextColor3") end
					if d:IsA("TextBox") then swap(d, "PlaceholderColor3") end
					if d:IsA("ScrollingFrame") then swap(d, "ScrollBarImageColor3") end
					if d:IsA("UIStroke") then swap(d, "Color") end
				end
			end
			paintAccents()
			for _, fn in repaints do fn() end
			paintThemeTabs()
			if KB and KB.refresh then KB.refresh() end
			UIPlus.paintStatus()
		end
		applyUIAll = function()
			chrome.maximize(false)
			setTheme(UICFG.Theme)
			applyLook()
			paintAccents()
			for _, fn in repaints do fn() end
		end

		-- ===== Полный сброс: выключается абсолютно всё, значения и цвета возвращаются к заводским =====
		-- Запускается только из подтверждения (раздел RESET внизу Appearance), поэтому случайно не срабатывает.
		local function fullReset()
			-- 1. ESP и общие настройки: каждый флаг OFF, числа / строки / таблицы — к значениям по умолчанию
			for k, v in DEF.CFG do
				if type(v) == "boolean" then CFG[k] = false
				elseif type(v) == "table" then CFG[k] = deepCopy(v)
				else CFG[k] = v end
			end
			-- 2. Aim целиком: наводка, Target Lock, Silent, Triggerbot, Hitbox, Dynamic FOV, анимация, HUD — OFF
			for k, v in DEF.AIM do
				if type(v) == "boolean" then AIMCFG[k] = false
				elseif type(v) == "table" then AIMCFG[k] = deepCopy(v)
				else AIMCFG[k] = v end
			end
			AIMCFG.Rpx = true -- радиус FOV в пикселях (не пересчитывать как старые % при следующем загрузке)
			V4.normalizeParts(AIMCFG) -- очередь частей тела как после установки: основная = первая включённая
			-- 3. Цвета подсветки и Team Colors — заводские
			for n, t in DEF.col do
				for k, v in t do col[n][k] = v end
			end
			TC.reset()
			-- 4. Оформление окна как при первом запуске: тема, акцент, размер, фон-картинка, вкладка
			for k, v in DEF.UI do
				UICFG[k] = type(v) == "table" and deepCopy(v) or v
			end
			-- 5. Сессионные данные: метки игроков, фильтры имён моделей, редактор точки наведения, триггер, IRTERCore, Keybinds
			table.clear(pset)
			table.clear(marks)
			cur = "Fill"
			if aim and aim.cancelEdit then aim.cancelEdit() end
			if TB.setMoving then TB.setMoving(false) end
			if TB.release then TB.release() end
			if TB.stats then TB.stats.shots, TB.stats.fires, TB.stats.lastShotT = 0, {}, 0 end
			if TB.refreshUI then pcall(TB.refreshUI) else
				if TB.drawPad then TB.drawPad() end
				if TB.updateHoldBtn then TB.updateHoldBtn() end
			end
			if IRTERCore then
				if IRTERCore.SetDisplayOrder then pcall(function() IRTERCore:SetDisplayOrder(0) end) end
				if IRTERCore.SetTriggerDisplayOrder then pcall(function() IRTERCore:SetTriggerDisplayOrder(0) end) end
				if IRTERCore.SetAllModes then IRTERCore:SetAllModes("TopOverlay", true) end
			end
			if KB.rebuildRows then KB.rebuildRows() end
			if KB.refresh then KB.refresh() end
			parseWords()
			pruneModels()
			scanModels()
			if applyUIAll then applyUIAll() end
			statsCard.Visible = CFG.ShowStats
			if closeDetail then closeDetail() end
			for _, fn in repaints do fn() end
			updAll()
			UIPlus.paintStatus()
			UIPlus.toast("Сброс выполнен", "Все настройки возвращены к заводским", "on")
			saveNow()
			pcall(function()
				game:GetService("StarterGui"):SetCore("SendNotification",
					{Title = "Enkaisy", Text = "Все настройки сброшены: все функции выключены.", Duration = 3})
			end)
		end

		-- Ползунки, которым мало пересчёта окна: они меняют размеры и цвета уже созданных карточек.
		local LIVE_SLIDERS = {LabelScale = true, RowDensity = true, SideBright = true}
		local function aSlider(title, key, min, max, step, fmt)
			local _, paint = sliderCard(pa, title, nextA(), min, max,
				function() return UICFG[key] end,
				function(v)
					UICFG[key] = math.clamp(tonumber(string.format("%.3f", v)), min, max)
					applyLook()
					if LIVE_SLIDERS[key] then liveLook() end -- подписи/ряды/яркость: и уже созданные элементы
				end,
				fmt, step)
			table.insert(repaints, paint)
		end
		sectionLabel(pa, "FPS UNLOCKER MENU", nextA())
		on(button(pa, "Открыть меню FPS Unlocker", {
			Size = U(1, 0, 0, 40), LayoutOrder = nextA(),
		}, {primary = true}).Activated, function()
			GLB.openFPSUtility()
		end)
		on(button(pa, "Скрыть всё меню FPS", {
			Size = U(1, 0, 0, 40), LayoutOrder = nextA(),
		}).Activated, function()
			local hideMenu = _G.UnicraseFPS_SetMenuOpen
			if type(hideMenu) == "function" and hideMenu(false) then
				UIPlus.toast("FPS Unlocker", "Весь интерфейс скрыт; включённые функции продолжают работать", "on")
			else
				UIPlus.toast("FPS Unlocker", "FPS Utility ещё не запущен", "info")
			end
		end)
		sectionLabel(pa, "WINDOW", nextA())
		aSlider("Menu Scale (zoom)", "MenuScale", 0.7, 1.2, 0.05, function(v) return string.format("%.2fx", v) end)
		aSlider("Menu Transparency", "MenuAlpha", 0, 0.6, 0.05, pct)
		aSlider("Background Transparency", "BgAlpha", 0, 0.8, 0.05, pct)
		local winReset = button(pa, "Reset window size & position", {Size = U(1, 0, 0, 40), LayoutOrder = nextA()})
		on(winReset.Activated, function()
			UICFG.PanelW, UICFG.PanelH, UICFG.PanelCX, UICFG.PanelCY = PW, PH, -1, -1
			chrome.maximize(false, true)
		end)
		new("TextLabel", {
			Size = U(1, 0, 0, 28), BackgroundTransparency = 1, TextWrapped = true, LayoutOrder = nextA(),
			Text = "Размер окна: тяни за правый нижний угол. Двойное касание угла — сброс.",
			TextColor3 = C.Mut, FontFace = GM, TextSize = 10, TextXAlignment = XL, TextYAlignment = Enum.TextYAlignment.Top,
		}, pa)
		-- ----- фон окна: любая картинка по ссылке или ID -----
		-- ID / rbxassetid:// / ссылка roblox.com работают везде. Прямая ссылка (png/jpg) скачивается через request/HttpGet,
		-- сохраняется writefile и показывается через getcustomasset — это есть только в окружениях, где эти функции доступны.
		local bgToken, bgApplied, bgAsset, bgLoading = 0, UICFG.BgImage, nil, false
		local bgStatus, applyBg
		local function setBgStatus(msg, ok)
			if bgStatus then
				bgStatus.Text = msg
				bgStatus.TextColor3 = ok == true and C.W or ok == false and C.Danger or C.Mut
			end
		end
		applyBg = function(src, quiet)
			src = GLB.trimS(src)
			bgToken += 1
			local my = bgToken
			if src == "" then
				bgApplied, bgAsset, bgLoading = "", nil, false
				UICFG.BgImage = ""
				_G.TH_BgImage = nil
				bgImg.Visible, bgImg.Image = false, ""
				setBgStatus("Фон не задан", nil)
				applyLook()
				return
			end
			bgApplied, bgLoading = src, true
			setBgStatus("Загрузка…", nil)
			task.spawn(function()
				local asset, err = GLB.bgFetch(src)
				if my ~= bgToken or not alive then return end
				local prev, loaded = bgAsset, false
				if asset then
					bgImg.Image, bgImg.Visible = asset, true
					pcall(GLB.CP.PreloadAsync, GLB.CP, {bgImg})
					if my ~= bgToken or not alive then return end
					loaded = bgImg.IsLoaded
					if not loaded then err = "Картинка не загрузилась: проверь ID или ссылку" end
				end
				bgLoading = false
				if loaded then
					bgAsset = asset
					UICFG.BgImage = src
					_G.TH_BgImage = src
					local first = prev == nil and not quiet
					if first and UICFG.BgAlpha < 0.3 then
						UICFG.BgAlpha = 0.4 -- иначе шапка/бок/подвал закрывают картинку
					end
					applyLook()
					for _, fn in repaints do fn() end
					setBgStatus(first and "Фон применён (прозрачность окна поднята, чтобы было видно)" or "Фон применён", true)
				else
					bgApplied = UICFG.BgImage
					bgImg.Image, bgImg.Visible = prev or "", prev ~= nil
					applyLook()
					setBgStatus(err or "Ошибка", false)
				end
			end)
		end

		sectionLabel(pa, "BACKGROUND IMAGE", nextA())
		local bgBox = new("TextBox", {
			Size = U(1, 0, 0, 40), BackgroundColor3 = C.Input, LayoutOrder = nextA(), Text = UICFG.BgImage,
			PlaceholderText = "ссылка на картинку или ID", TextColor3 = C.W, PlaceholderColor3 = C.Mut, FontFace = GM, TextSize = 12,
			ClearTextOnFocus = false, TextXAlignment = XL, TextTruncate = Enum.TextTruncate.AtEnd,
		}, pa)
		Skin.field(bgBox)
		new("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}, bgBox)
		on(bgBox.FocusLost, function()
			-- вставил ссылку и ушёл с поля — применяется сразу (Enter / Apply не обязательны)
			if GLB.trimS(bgBox.Text) ~= GLB.trimS(UICFG.BgImage) then applyBg(bgBox.Text) end
		end)
		local bgRow = row(pa, 40, 6, nextA())
		local bgApplyBtn = button(bgRow, "Apply", {Size = U(0.5, -3, 1, 0), LayoutOrder = 1}, {primary = true})
		local bgClearBtn = button(bgRow, "Clear", {Size = U(0.5, -3, 1, 0), LayoutOrder = 2}, {danger = true})
		on(bgApplyBtn.Activated, function() applyBg(bgBox.Text) end)
		on(bgClearBtn.Activated, function() bgBox.Text = ""; applyBg("") end)
		bgStatus = new("TextLabel", {
			Size = U(1, 0, 0, 14), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, TextWrapped = true, LayoutOrder = nextA(),
			Text = UICFG.BgImage ~= "" and "Загрузка сохранённого фона…" or "Вставь ссылку на PNG/JPG или ID картинки и нажми Apply.",
			TextColor3 = C.Mut, FontFace = GM, TextSize = 10, TextXAlignment = XL, TextYAlignment = Enum.TextYAlignment.Top,
		}, pa)
		aSlider("Image Transparency", "BgImgAlpha", 0, 0.95, 0.05, pct)
		aSlider("Card Transparency (with image)", "CardAlpha", 0, 0.9, 0.05, pct)
		local _, paintFit = cycleCard(pa, "Image fit", nextA(), function() return UICFG.BgImgFit end, function()
			local order = {"Crop", "Fit", "Stretch"}
			UICFG.BgImgFit = order[(table.find(order, UICFG.BgImgFit) or 0) % #order + 1]
			applyLook()
		end)
		table.insert(repaints, paintFit)
		-- после сброса настроек / внешней смены UICFG.BgImage окно и поле догоняют конфиг (дёшево: без повторной загрузки)
		table.insert(repaints, function()
			if not bgBox:IsFocused() then bgBox.Text = UICFG.BgImage end
			if not bgLoading and bgApplied ~= UICFG.BgImage then applyBg(UICFG.BgImage, true) end
		end)

		sectionLabel(pa, "SCALE AND SHAPE", nextA())
		aSlider("UI Scale (buttons, HUD)", "UIScale", 0.8, 1.3, 0.05, function(v) return string.format("%.2fx", v) end)
		aSlider("Corner Radius", "Corner", 0, 16, 1, function(v) return string.format("%d px", math.floor(v + 0.5)) end)
		aSlider("Text size (labels)", "LabelScale", 0.85, 1.25, 0.05, function(v) return string.format("%.2fx", v) end)
		aSlider("Row spacing (list density)", "RowDensity", 1, 3, 1, function(v)
			if v >= 3 then return "Airy" end
			if v <= 1 then return "Compact" end
			return "Normal"
		end)
		aSlider("Side panel brightness", "SideBright", 0.4, 1, 0.05, function(v)
			return string.format("%d%%", math.floor(v * 100 + 0.5))
		end)

		local dimCard, dimPaint = toggleCard(pa, "Dim inactive folders", nextA(), function()
			return UICFG.DimTabs
		end, function(v)
			UICFG.DimTabs = v and true or false
			for n, t in ptabs do paintTab(t, n == curTab, true) end
		end, "Приглушает неактивные папки, чтобы открытая была заметнее.")
		table.insert(repaints, function() dimPaint(false) end)
		table.insert(repaints, function() liveLook() end) -- тема/акцент меняют панель и подписи

		sectionLabel(pa, "UI THEME", nextA())
		local themeGrid = chipGrid(pa, nextA())
		local themeList = {}
		for _, n in GLB.THEME_ORDER do table.insert(themeList, n) end
		table.insert(themeList, "Custom") -- своя палитра: любые цвета в любых местах меню
		for i, name in themeList do
			themeTabs[name] = colorTab(themeGrid, name == "Custom" and "Custom / Своя" or name, U(1, 0, 1, 0), i, function()
				setTheme(name)
			end)
		end
		paintThemeTabs()
		table.insert(repaints, paintThemeTabs)

		-- ----- своя палитра: каждая поверхность меню красится отдельно -----
		-- Тот же выборщик, что у Accent (квадрат S/V, полоса оттенка и поле HEX), но цвет
		-- сохраняется в UICFG.Pal как HEX: его видно глазами и он не «плывёт» при перезаписи файла.
		sectionLabel(pa, "CUSTOM PALETTE / СВОЯ ПАЛИТРА", nextA())
		new("TextLabel", {
			Size = U(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = nextA(), TextWrapped = true,
			Text = "Выбери поверхность и покрась её: RGB-квадрат, полоса оттенка или впиши HEX. Тема сама станет Custom.",
			TextColor3 = C.Mut, FontFace = GM, TextSize = 10, TextXAlignment = XL, TextYAlignment = Enum.TextYAlignment.Center,
		}, pa)
		local palRow = row(pa, 34, 6, nextA())
		local palTabs, palSwatch = {}, {}
		local palSel = GLB.PAL_ALL[1]
		-- Одна рабочая таблица HSV для выборщика: makePicker меняет её поля на месте,
		-- а HEX-строка в UICFG.Pal обновляется по событию (getC не создаёт новые таблицы).
		local palHSV = {h = 0, s = 0, v = 0}
		local palRefresh
		local function loadPalHSV()
			local h, sa, v = palColor(UICFG.Pal[palSel], defaultPal(palSel)):ToHSV()
			palHSV.h, palHSV.s, palHSV.v = h, sa, v
		end
		local function paintPalTabs()
			for k, t in palTabs do colorTabSel(t, k == palSel) end
			for k in palTabs do
				local sw = palSwatch[k]
				if sw then sw.BackgroundColor3 = palColor(UICFG.Pal[k], defaultPal(k)) end
			end
		end
		local function palApply()
			-- выборщик отдаёт HSV, храним HEX: палитру видно глазами и она не «плывёт»
			UICFG.Pal[palSel] = "#" .. Color3.fromHSV(palHSV.h, palHSV.s, palHSV.v):ToHex():upper()
			UICFG.Theme = "Custom"
			setTheme("Custom")
		end
		for i, k in GLB.PAL_ALL do
			local t = colorTab(palRow, GLB.PAL_RU[k] or GLB.EXTRA_RU[k] or k, U(1, 0, 1, 0), i, function()
				palSel = k
				loadPalHSV()
				if palRefresh then palRefresh() end
				paintPalTabs()
			end)
			palTabs[k] = t
			-- точка у каждой поверхности — её текущий цвет: видно всю палитру сразу
			local sw = new("Frame", {Size = O(12, 12), AnchorPoint = V2(0.5, 0.5), Position = S(1, -10), ZIndex = 3,
				BackgroundColor3 = palColor(UICFG.Pal[k], defaultPal(k)), Active = false}, t.btn)
			round(sw, 6)
			outline(sw, OUT.Hover)
			palSwatch[k] = sw
		end
		local palPicker
		palPicker, palRefresh = makePicker(pa, nextA(), function() return palHSV end, palApply)
		do
			local inner = palRefresh
			palRefresh = function()
				inner()
				paintPalTabs()
			end
		end
		loadPalHSV()
		palRefresh()
		task.defer(function() -- первый кадр: квадрат и полоса должны получить цвет выбранной поверхности
			if alive and palRefresh then loadPalHSV(); palRefresh() end
		end)

		-- ----- контуры: толщина и прозрачность обводок -----
		sectionLabel(pa, "OUTLINES / КОНТУРЫ", nextA())
		aSlider("Button outline (px)", "BtnStroke", 0, 3, 1, function(v) return string.format("%d px", math.floor(v + 0.5)) end)
		aSlider("Button outline transparency", "BtnStrokeAlpha", 0, 100, 1, function(v) return string.format("%d%%", math.floor(v + 0.5)) end)
		aSlider("Field outline (px)", "FieldStroke", 0, 3, 1, function(v) return string.format("%d px", math.floor(v + 0.5)) end)
		aSlider("Menu outline (px)", "MenuStroke", 0, 3, 1, function(v) return string.format("%d px", math.floor(v + 0.5)) end)
		aSlider("Menu outline transparency", "MenuStrokeAlpha", 0, 100, 1, function(v) return string.format("%d%%", math.floor(v + 0.5)) end)

		-- ----- строка диагностики на экране: где стоит и каким цветом -----
		-- Раньше её место и цвет были зашиты в модуле наводки; теперь это настройки Appearance.
		sectionLabel(pa, "HUD ON SCREEN / СТРОКА ДИАГНОСТИКИ", nextA())
		-- Все контролы HUD строит файловая функция: в startMain жёсткий лимит 200 локалей.
		buildHudSettings(pa, nextA, aSlider, pct, liveLook, repaints)

		sectionLabel(pa, "ACCENT COLOR", nextA())
		local ACC_PRESETS = {{0, 0, 0.94}, {0.55, 0.7, 1}, {0.38, 0.7, 0.9}, {0.75, 0.6, 1}, {0.08, 0.85, 1}, {0, 0.8, 0.95}}
		local accRow = row(pa, 40, 8, nextA())
		local accPicker, accRefresh
		for i, p in ACC_PRESETS do
			local b = Skin.swatch(accRow, i, #ACC_PRESETS, Color3.fromHSV(p[1], p[2], p[3]))
			on(b.Activated, function()
				UICFG.Accent = {h = p[1], s = p[2], v = p[3]}
				accRefresh()
				accentLive()
			end)
		end
		accPicker, accRefresh = makePicker(pa, nextA(), function() return UICFG.Accent end, accentLive, nil)
		accRefresh()
		table.insert(repaints, accRefresh)

		-- ----- сброс: сначала оформление, затем полный сброс всех настроек (с подтверждением) -----
		sectionLabel(pa, "RESET / СБРОС", nextA())
		local appReset = button(pa, "Reset appearance", {Size = U(1, 0, 0, 40), LayoutOrder = nextA()}, {danger = true})
		on(appReset.Activated, function()
			for k, v in DEF.UI do UICFG[k] = type(v) == "table" and deepCopy(v) or v end
			applyUIAll()
		end)
		local fullBtn = button(pa, "Полный сброс — выключить всё", {
			Size = U(1, 0, 0, 44), LayoutOrder = nextA(), BackgroundColor3 = C.DangerBg, TextColor3 = C.W,
		}, {danger = true})
		on(fullBtn.Activated, function()
			if not dialog then return end
			dialog.confirm("Сбросить все настройки?",
				"Абсолютно все функции будут выключены: ESP, Aim, Target Lock, Multipoint, Hitbox и Hitbox ESP, "
					.. "Dynamic FOV, Target Animation, HUD, трассы, скелет, Team Colors, FPS unlock — всё станет OFF. "
					.. "Цвета, тема, акцент, фон-картинка, размер окна и метки игроков вернутся к заводским. Отменить это нельзя.",
				"Да, сбросить всё", true, fullReset)
		end)
		new("TextLabel", {
			Size = U(1, 0, 0, 46), BackgroundTransparency = 1, TextWrapped = true, LayoutOrder = nextA(),
			Text = "Полный сброс сначала спросит подтверждение. После него все переключатели выключены — включай только то, что нужно.",
			TextColor3 = C.Mut, FontFace = GM, TextSize = 10, TextXAlignment = XL, TextYAlignment = Enum.TextYAlignment.Top,
		}, pa)


		-- ===== Папки Aim / Targets / Hitbox / FOV =====
		-- Aim и FOV дополнительно несут оверлеи, а Targets и Hitbox — обычные страницы,
		-- в которые модуль наводки складывает свои разделы (см. buildAim).
		local okA, resA = pcall(buildAim, pages.Aim, {
			menu = function(s) setOpen(s) end,
			fovPage = pages.FOV, targetsPage = pages.Targets, hitboxPage = pages.Hitbox,
		})
		if okA then
			aim = resA
			table.insert(repaints, aim.refresh)
		else
			warn("[Enkaisy] Aim init error: " .. tostring(resA))
		end

		dialog = helpUI.mount(panel, stop)
		on(chrome.close.Activated, dialog.unload)
		-- Подсказки статичны после сборки страниц. Индекс строится только один раз,
		-- поэтому набор текста на телефоне не обходит все карточки на каждую букву.
		local function fold(s)
			s = string.lower(s)
			return (s:gsub("[\208\209][\128-\191]", function(c)
				local n = utf8.codepoint(c)
				if n == 0x401 then return "ё" end
				if n >= 0x410 and n <= 0x42F then return utf8.char(n + 32) end
				return c
			end))
		end
		local searchIndex = {}
		for _, folder in folders do
			local n = folder.id
			local words = {n, folder.title or n, folder.keywords}
			for _, item in helpUI.items do
				if item.card:IsDescendantOf(pages[n]) then
					table.insert(words, item.title)
					if item.desc then table.insert(words, item.desc) end
					local info = helpUI.info[item.title]
					if info then table.insert(words, info[1]); table.insert(words, info[2]) end
				end
			end
			searchIndex[n] = fold(table.concat(words, " "))
		end
		-- Слова запроса ищутся по отдельности: "дистанция esp" находит папки с обоими словами,
		-- даже если они стоят в разном порядке и не рядом.
		function searchTerms()
			local out = {}
			for w in fold(search.Text):gmatch("%S+") do table.insert(out, w) end
			return out
		end
		local function matchAll(hay, terms)
			for _, w in terms do
				if not string.find(hay, w, 1, true) then return false end
			end
			return true
		end

		-- ===== Переход к совпадению и стрелки справа от страницы =====
		-- Поиск не только прячет папки без совпадений: клик по папке открывает её страницу и
		-- прокручивает к ближайшей подходящей настройке. Дальше совпадения листаются стрелками ▲▼
		-- справа от страницы (как счётчик в поиске Telegram) — они не зависят от прокрутки папок.
		local hits, hitStep = {}, 1 -- hits: {папка, карточка} в порядке обхода, hitStep: текущее совпадение
		local navUp, navDn, navCount, setNavOpen

		-- прокрутка страницы к карточке; у Aim и Players прокрутка своя, внутри страницы
		local function scrollPage(pg, card)
			if not pg or not card or not card.Parent then return end
			local target = pg
			if not pg:IsA("ScrollingFrame") then
				for _, d in pg:GetDescendants() do if d:IsA("ScrollingFrame") then target = d break end end
			end
			task.defer(function()
				if not card.Parent or not target.Parent then return end
				local y = card.AbsolutePosition.Y - target.AbsolutePosition.Y + target.CanvasPosition.Y
				-- элемент встаёт в верхнюю треть видимой области: видно и подпись, и что идёт дальше
				tween(target, fast, {CanvasPosition = V2(0, math.max(0, y - target.AbsoluteSize.Y * 0.28))})
			end)
		end
		-- короткая вспышка контура: видно, к какой именно карточке привёл поиск
		local flashes = setmetatable({}, {__mode = "k"})
		local function flash(card)
			if not card or not card.Parent then return end
			local ring = flashes[card]
			if not (ring and ring.Parent) then
				ring = new("UIStroke", {Color = C.Acc, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					LineJoinMode = Enum.LineJoinMode.Round, Transparency = 0.15}, card)
				flashes[card] = ring
			end
			ring.Transparency = 0.15
			task.delay(1.1, function()
				if ring.Parent and ring.Transparency < 1 then
					tween(ring, slow, {Transparency = 1})
				end
			end)
		end
		-- счётчик на стрелках: "3/12"; кнопки видны, только пока есть несколько совпадений
		local function paintNav()
			if not (navUp and navDn) then return end
			local any = #hits > 1
			setNavOpen(any) -- страница уступает полосу справа под стрелки
			navUp.Visible, navDn.Visible = any, any
			if navCount then navCount.Visible = any end
			if any then
				local newText = hitStep .. "/" .. #hits
				if navCount.Text ~= newText then navCount.Text = newText end
			end
		end
		function showHit(i)
			if #hits == 0 then return end
			hitStep = (i - 1) % #hits + 1
			local sig = hits[hitStep]
			if curTab ~= sig[1] then show(sig[1]) end
			scrollPage(pages[sig[1]], sig[2])
			flash(sig[2])
			paintNav()
		end
		-- ближайшее к видимой области совпадение на открытой странице (для клика по папке)
		function nearestIn(folder)
			local pg = pages[folder]
			if not pg then return nil end
			local sf = pg
			if not pg:IsA("ScrollingFrame") then
				for _, d in pg:GetDescendants() do if d:IsA("ScrollingFrame") then sf = d break end end
			end
			local mid = sf and (sf.AbsolutePosition.Y + sf.AbsoluteSize.Y * 0.35) or nil
			local best, bestD, first = nil, math.huge, nil
			for i, sig in hits do
				if sig[1] == folder then
					first = first or i
					if mid and sig[2].Parent then
						local d = math.abs(sig[2].AbsolutePosition.Y - mid)
						if d < bestD then best, bestD = i, d end
					end
				end
			end
			return best or first
		end
		-- пересчёт совпадений под запрос (список папок фильтруется отдельно, в filterTabs)
		local function refreshSearch()
			local terms = searchTerms()
			table.clear(hits)
			if #terms > 0 then
				for _, folder in folders do
					for _, it in helpUI.items do
						if it.title and it.card and it.card.Parent and it.card:IsDescendantOf(pages[folder.id]) then
							if matchAll(fold(it.title .. " " .. (it.desc or "")), terms) then
								table.insert(hits, {folder.id, it.card})
							end
						end
					end
				end
			end
			hitStep = 1
			-- текущая папка могла исчезнуть из списка: открываем первую оставшуюся
			if #terms > 0 and not (ptabs[curTab] and ptabs[curTab].button.Visible) then
				for _, folder in folders do
					if ptabs[folder.id].button.Visible then show(folder.id) break end
				end
			end
			-- во время набора по странице не прыгаем: к совпадению ведёт клик по папке или Enter
			paintNav()
		end

		-- Две стрелки и счётчик справа от страницы: ▲ предыдущее совпадение, ▼ следующее.
		-- Страница сужается на полосу, поэтому стрелки не закрывают переключатели у правого края карточек.
		local NAV_GUTTER = 32
		local navOpen = false
		setNavOpen = function(on_)
			if navOpen == on_ then return end
			navOpen = on_
			for _, pg in pages do
				pg.Size = U(1 - RAIL, -Skin.RailBase - 26 - (on_ and NAV_GUTTER or 0), 1, -(CY + 9))
			end
		end
		do
			local navW = 24
			local function navBtn(glyph, name, order)
				local b = new("TextButton", {Name = name, Size = O(navW, 24), AnchorPoint = V2(1, 0),
					Position = U(1, -5, 0, CY + 4 + order * 28), BackgroundColor3 = C.Card, Text = "",
					AutoButtonColor = false, Visible = false, ZIndex = 26}, panel)
				rr(b, 10)
				local st = outline(b)
				icon(glyph, b, 12, C.W)
				hoverable(b, st, {bg = C.Card, bgHover = C.Sel})
				return b
			end
			navUp = navBtn("Up", "SearchPrev", 0)
			navDn = navBtn("Down", "SearchNext", 1)
			navCount = new("TextLabel", {Name = "SearchCount", Size = O(NAV_GUTTER, 14), AnchorPoint = V2(1, 0),
				Position = U(1, -7, 0, CY + 4 + 2 * 28), BackgroundTransparency = 1, Text = "", TextColor3 = C.Mut,
				FontFace = GM, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Center, Visible = false,
				ZIndex = 26, Active = false}, panel)
			on(navUp.Activated, function() showHit(hitStep - 1) end)
			on(navDn.Activated, function() showHit(hitStep + 1) end)
		end

		-- Папки: при запросе остаются только те, где есть совпадения (как и раньше).
		local function filterTabs()
			local terms = searchTerms()
			local y = 0
			for _, folder in folders do
				local n = folder.id
				local tab = ptabs[n].button
				local visible = #terms == 0
				if not visible then
					visible = true
					for _, w in terms do
						if not string.find(searchIndex[n], w, 1, true) then visible = false break end
					end
				end
				tab.Visible = visible
				if visible then
					tab.Position = O(2, y)
					y += TABH + TGAP
				end
			end
			empty.Visible = y == 0
			tabsHolder.CanvasSize, tabsHolder.CanvasPosition = O(0, y), V2(0, 0)
		end

		-- новое совпадение по мере ввода — к нему и ведём (после того как список папок ужался)
		local function onQueryChanged()
			filterTabs()
			refreshSearch()
		end
		on(search:GetPropertyChangedSignal("Text"), onQueryChanged)
		-- Enter на клавиатуре телефона = следующее совпадение
		on(search.FocusLost, function(enter)
			if enter and #hits > 0 then
				-- первый Enter — к ближайшему совпадению, следующие — по кругу
				showHit(hitStep > 1 and hitStep + 1 or 1)
			end
		end)
		paintNav()

		-- ===== События =====
		movable(openBtn, openBtn, function() show("Visual"); setOpen(true) end, function() clampGui(openBtn) end)
		movable(GLB.FPSLaunchBtn, GLB.FPSLaunchBtn, function() GLB.openFPSUtility() end,
			function() clampGui(GLB.FPSLaunchBtn) end)
		movable(titleBar, panel, nil, commitPanel, function() return not chrome.maximized end)
		on(chrome.min.Activated, function() setOpen(false); saveNow() end)
		on(LP:GetPropertyChangedSignal("Team"), function()
			if CFG.TeamCheck or next(CFG.TeamExclusions) then updAll() else refreshHL() end
		end)
		on(RS.Heartbeat, frame)
		-- Автосохранение не зависит от ESP: ниже пишем при закрытии и сворачивании меню.
		-- Раньше запись жила только в кадровом цикле ESP и при выключенном ESP не происходила.
		on(Players.PlayerAdded, track)
		on(Players.PlayerRemoving, untrack)
		on(Workspace.DescendantAdded, function(d)
	        if d:IsA("Model") or d:IsA("Humanoid") or d:IsA("AnimationController")
	            or d:IsA("BasePart") or d:IsA("NumberValue") or d:IsA("IntValue") then
	            addNpc(d)
	        end
	    end)
	    local modelTags = game:GetService("CollectionService")
	    for _, tagName in ipairs(RIG.ENTITY_TAGS) do
	        on(modelTags:GetInstanceAddedSignal(tagName), function(d) if d:IsA("Model") then addNpc(d) end end)
	        on(modelTags:GetInstanceRemovedSignal(tagName), pruneModels)
	    end

		paintToggle(false)
		paintSeg(false)
		if aim and aim.paintInstant then aim.paintInstant() end
		refreshPicker()
		show(UICFG.Tab)
		applyLook()
		if UICFG.BgImage ~= "" then applyBg(UICFG.BgImage, true) end
		for _, p in Players:GetPlayers() do track(p) end
		setOpen(true)
		task.spawn(function()
			local n = 0
			for _, d in Workspace:GetDescendants() do
				if not alive then return end
				if d:IsA("Model") then addNpc(d) end
				n += 1
				if n % 400 == 0 then task.wait() end
			end
		end)
	end

	local stopped = false
	stop = function()
		if stopped then return end
		stopped = true
		alive = false
		pcall(saveNow)
		pcall(GLB.TWEEN.stopAll)
		pcall(unlockSF)
		table.clear(dragMoves)
		table.clear(dragEnds)
		if aim then pcall(aim.destroy) aim = nil end
		pcall(function() TB.stop() end)
		pcall(function() KB.stop() end)
		pcall(function() IRTERCore:Stop() end)
		pcall(UIPlus.stop)
		GLB.menuOpen = false
		pcall(GLB.TWEEN.stopAll)
		if GLB.clearUiRegistries then GLB.clearUiRegistries() end
		if RIG._partCache then table.clear(RIG._partCache) end
		if RIG._skelCache then table.clear(RIG._skelCache) end
		_G.TH_Stop = nil
		_G.IRTERCore = nil
		plrHook = nil
		statusFn = nil
		GLB.aimRefresh = nil
		GLB.hud = nil
		-- Выгружаем интегрированный FPS Utility целиком: его Stop вернёт сохранённые FFlags/графику.
		local utilityStopped = false
		if type(_G.UnicraseFPS_Stop) == "function" then
			utilityStopped = pcall(_G.UnicraseFPS_Stop, true)
		end
		-- Если отдельный модуль не запускался, сохраняем прежний безопасный откат FPS-функции Enkaisy.
		if not utilityStopped then
			if canFps then pcall(fpsSetter, 60) end
			pcall(function() fpsFflagSet(60) end)
		end
		for _, c in conns do pcall(function() c:Disconnect() end) end
		table.clear(conns)
		for _, c in npcConn do pcall(function() c:Disconnect() end) end
		table.clear(npcConn)
		table.clear(npcs)
		local pList = {}
		for p in pconn do table.insert(pList, p) end
		for _, p in ipairs(pList) do pcall(untrack, p) end
		local eList = {}
		for ch in esp do table.insert(eList, ch) end
		for _, ch in ipairs(eList) do pcall(unhl, ch) end
		if TC.gui then pcall(TC.gui.Destroy, TC.gui); TC.gui = nil end
		if gui and gui.Parent then pcall(gui.Destroy, gui) end
		pcall(Brand.release)
	end
	_G.TH_Stop = stop
	if script then on(script.Destroying, stop) end
	local ok, e = pcall(startMain)
	if not ok then
		pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", {Title = "Enkaisy error", Text = tostring(e):sub(1, 120), Duration = 15}) end)
	end
end}
