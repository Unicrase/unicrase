-- ЧАСТЬ: интерфейс (карточки, папки, поиск, HUD). Отдельный кусок — свой лимит 200.
return function(env)
	local gui, new, C, S, U, O = env.gui, env.new, env.C, env.S, env.U, env.O
	-- ===== Главное меню =====
	local stop
	-- Одно модальное окно для справки и подтверждения выгрузки. Подложка перехватывает
	-- касания: прокрутка, переключатели и ручка размера под диалогом не активируются.
	function helpUI.mount(panel, unload)
		local shade = new("Frame", {Name = "DialogLayer", Size = S(1, 1), BackgroundColor3 = C.B, BackgroundTransparency = 0.38,
			Active = true, Visible = false, ZIndex = 50}, panel)
		local box = new("Frame", {Size = U(1, -48, 0, 180), AnchorPoint = V2(0.5, 0.5), Position = S(0.5, 0.5),
			BackgroundColor3 = C.Win, Active = true}, shade)
		local boxScale = new("UIScale", {Scale = 1}, box)
		new("UISizeConstraint", {MaxSize = V2(406, 180)}, box)
		rr(box, 15)
		outline(box, OUT.Window)
		local head = new("Frame", {Size = U(1, -24, 0, 42), Position = O(12, 2), BackgroundTransparency = 1}, box)
		local glyph = icon("Info", head, 17, C.W)
		glyph.Position = U(0, 9, 0.5, 0)
		local title = new("TextLabel", {Size = U(1, -60, 1, 0), Position = O(25, 0), BackgroundTransparency = 1,
			Text = "", TextColor3 = C.W, FontFace = GB, TextSize = 16, TextXAlignment = XL, TextTruncate = Enum.TextTruncate.AtEnd}, head)
		local close = Skin.iconButton(head, "Close", 0)
		new("Frame", {Size = U(1, 0, 0, 1), Position = O(0, 44), BackgroundColor3 = C.Line}, box)
		local body = new("ScrollingFrame", {Size = U(1, -28, 1, -60), Position = O(14, 54), BackgroundTransparency = 1,
			ScrollBarThickness = 2, ScrollBarImageColor3 = C.Mut, CanvasSize = O(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y}, box)
		local copy = new("TextLabel", {Size = U(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
			Text = "", TextColor3 = C.W, FontFace = GR, TextSize = 14, TextWrapped = true, TextXAlignment = XL, TextYAlignment = Enum.TextYAlignment.Top}, body)
		local actions = row(box, 36, 8)
		actions.Size, actions.Position = U(1, -28, 0, 36), U(0, 14, 1, -50)
		local cancel = button(actions, "Отмена", {Size = U(0.5, -4, 1, 0), LayoutOrder = 1})
		-- два варианта одной правой кнопки: обычное действие (акцент) и опасное (красное)
		local confirm = button(actions, "Подтвердить", {Size = U(0.5, -4, 1, 0), LayoutOrder = 2}, {primary = true})
		local danger = button(actions, "Сбросить всё", {Size = U(0.5, -4, 1, 0), LayoutOrder = 2,
			BackgroundColor3 = C.DangerBg, TextColor3 = C.W, Visible = false}, {danger = true})
		local pending -- что выполнить после подтверждения; nil у справочных окон
		local dlgGen = 0
		local function hide(instant)
			dlgGen += 1
			local myGen = dlgGen
			pending = nil
			if instant or not CFG.Anim or not shade.Visible then
				GLB.TWEEN.cancelAll(shade)
				GLB.TWEEN.cancelAll(box)
				GLB.TWEEN.cancelAll(boxScale)
				shade.Visible = false
				shade.BackgroundTransparency = 0.38
				boxScale.Scale = 1
				box.Position = S(0.5, 0.5)
				return
			end
			tween(shade, GLB.TWEEN.exit, {BackgroundTransparency = 1})
			tween(boxScale, GLB.TWEEN.exit, {Scale = 0.92})
			tween(box, GLB.TWEEN.exit, {Position = U(0.5, 0, 0.5, 8)})
			task.delay(0.19, function()
				if dlgGen == myGen and shade.Parent then
					shade.Visible = false
					shade.BackgroundTransparency = 0.38
					boxScale.Scale = 1
					box.Position = S(0.5, 0.5)
				end
			end)
		end
		local function complete()
			local fn = pending
			hide(true)
			if fn then fn() end
		end
		on(close.Activated, function() hide(false) end)
		on(cancel.Activated, function() hide(false) end)
		on(shade.InputBegan, function(i)
			if shade.Visible and not actions.Visible and press(i) then hide(false) end
		end)
		on(confirm.Activated, function() if shade.Visible and actions.Visible and not danger.Visible then complete() end end)
		on(danger.Activated, function() if shade.Visible and actions.Visible and danger.Visible then complete() end end)
		-- ask = false: обычная справка без кнопок; danger = true: красная кнопка для необратимых действий
		local function open(name, text, ask, okText, isDanger, onOk)
			dlgGen += 1
			title.Text, copy.Text = name, text
			actions.Visible = ask and true or false
			confirm.Visible = actions.Visible and not isDanger
			danger.Visible = actions.Visible and isDanger and true or false
			if ask then
				if isDanger then danger.Text = okText or "Сбросить всё" else confirm.Text = okText or "Подтвердить" end
				pending = onOk
			else
				pending = nil
			end
			body.Size = U(1, -28, 1, ask and -110 or -64)
			body.CanvasPosition = V2(0, 0)
			shade.Visible = true
			if CFG.Anim then
				shade.BackgroundTransparency = 1
				boxScale.Scale = 0.89
				box.Position = U(0.5, 0, 0.5, 12)
				tween(shade, GLB.TWEEN.ui, {BackgroundTransparency = 0.38})
				tween(boxScale, GLB.TWEEN.spring, {Scale = 1})
				tween(box, GLB.TWEEN.smooth, {Position = S(0.5, 0.5)})
			else
				shade.BackgroundTransparency = 0.38
				boxScale.Scale = 1
				box.Position = S(0.5, 0.5)
			end
		end
		local api = {}
		api.help = function(name, desc)
			local info = helpUI.info[name]
			local ru = info and info[1] or desc or "Описание пока недоступно."
			local en = info and info[2] or "Description not available yet."
			open(name, "RU: " .. ru .. "\n\nEN: " .. en, false)
		end
		helpUI.open = api.help
		api.confirm = function(name, text, okText, isDanger, onOk)
			open(name, text, true, okText, isDanger, onOk)
		end
		api.unload = function()
			open("Выгрузить Enkaisy?", "Меню и плавающие элементы будут закрыты. Чтобы просто свернуть окно, нажмите минус в шапке.", true, "Выгрузить", false, unload)
		end
		return api
	end

	-- Настройки строки диагностики (Appearance > HUD ON SCREEN). Вынесены из startMain:
	-- в этой функции уже ~192 локали из 200, а замыкания внутри тела тоже считаются.
	-- Порядок аргументов: страница, счётчик порядка, фабрика ползунка, формат процентов, перекраска.
	function buildHudSettings(page, nextOrder, slider, pct, repaint, list)
		slider("HUD horizontal position", "HudX", 0, 1, 0.05, pct)
		slider("HUD top offset (px)", "HudY", 0, 240, 2, function(v) return string.format("%d px", math.floor(v + 0.5)) end)
		local _, paint = cycleCard(page, "HUD text color", nextOrder(), function() return UICFG.HudTone end, function()
			if UICFG.HudTone == "Auto" then UICFG.HudTone = "Accent"
			elseif UICFG.HudTone == "Accent" then UICFG.HudTone = "Custom"
			else UICFG.HudTone = "Auto" end
			repaint()
		end, function() return UICFG.HudTone ~= "Auto" end)
		table.insert(list, paint)
		local _, refresh = makePicker(page, nextOrder(), function() return UICFG.HudCustom end, repaint)
		refresh()
		table.insert(list, refresh)
	end

	-- Выбор цвета друзей прямо в папке ESP → Friends (синхронизирован с Color → PALETTE → Friend).
	-- Вынесено из startMain, чтобы не тратить локали в главной функции.
	function buildFriendColor(page, order, list)
		sectionLabel(page, "FRIEND COLOR", order)
		local presets = {
			{0.33, 0.8, 0.95}, {0.52, 0.8, 1}, {0.6, 0.8, 1},
			{0.14, 0.85, 1}, {0.78, 0.7, 1}, {0.92, 0.75, 1},
		}
		local srow = row(page, 40, 8, order + 1)
		local refresh
		local function applyCol()
			refreshHL()
			if GLB.refreshPalette then GLB.refreshPalette() end
		end
		for i, p in presets do
			local b = Skin.swatch(srow, i, #presets, Color3.fromHSV(p[1], p[2], p[3]))
			on(b.Activated, function()
				col.Friend.h, col.Friend.s, col.Friend.v = p[1], p[2], p[3]
				applyCol()
				if refresh then refresh() end
				saveSoon()
			end)
		end
		local _, pkRefresh = makePicker(page, order + 2, function() return col.Friend end, applyCol, nil)
		refresh = pkRefresh
		refresh()
		GLB.refreshFriendColor = refresh
		table.insert(list, refresh)
	end

	-- UI раздела FOV → DISPLAY MODE (IRTERCORE): переключение TopOverlay / InGameUI / InWorld3D.
	function IRTERCore.buildUI(page, nextOrder, refreshers)
		local A = AIMCFG
		local paints = {}
		local uiOrderCard, anchorCard, distCard, scaleCard, pinBtn

		local function paintVisibility()
			local mode = IRTERCore:GetMode()
			if uiOrderCard then uiOrderCard.Visible = (mode == "InGameUI") end
			local is3D = (mode == "InWorld3D")
			if anchorCard then anchorCard.Visible = is3D end
			if distCard then distCard.Visible = is3D and (A.FovWorldAnchor == "Camera") end
			if scaleCard then scaleCard.Visible = is3D end
			if pinBtn then pinBtn.Visible = is3D end
		end

		local function repaint()
			for _, fn in paints do fn() end
			paintVisibility()
			IRTERCore:UpdateStatus()
		end
		IRTERCore.refreshUI = repaint

		sectionLabel(page, "DISPLAY MODE (IRTERCORE)", nextOrder())

		local _, paintMode = cycleCard(page, "Circle render mode", nextOrder(), function()
			return IRTERCore:GetMode()
		end, function()
			IRTERCore:CycleMode()
			saveSoon()
		end)
		table.insert(paints, paintMode)

		local oCard, paintOrder = sliderCard(page, "In-Game UI DisplayOrder", nextOrder(), -100, 200,
			function() return A.FovUiOrder end,
			function(v) IRTERCore:SetDisplayOrder(v); saveSoon() end,
			function(v) return string.format("%d", math.floor(v + 0.5)) end, 1)
		uiOrderCard = oCard
		table.insert(paints, paintOrder)

		local aCard, paintAnchor = cycleCard(page, "3D world anchor", nextOrder(), function()
			return A.FovWorldAnchor or "Character"
		end, function()
			local order = IRTERCore.ANCHORS
			local nextA = order[(table.find(order, A.FovWorldAnchor) or 1) % #order + 1]
			IRTERCore:SetWorldAnchor(nextA)
			paintVisibility()
			saveSoon()
		end)
		anchorCard = aCard
		table.insert(paints, paintAnchor)

		local dCard, paintDist = sliderCard(page, "3D circle distance (studs)", nextOrder(), 2, 80,
			function() return A.FovWorldDist end,
			function(v) A.FovWorldDist = math.clamp(v, 2, 80); saveSoon() end,
			function(v) return string.format("%d st", math.floor(v + 0.5)) end, 1)
		distCard = dCard
		table.insert(paints, paintDist)

		local sCard, paintScale = sliderCard(page, "3D circle scale", nextOrder(), 0.2, 3,
			function() return A.FovWorldScale end,
			function(v) A.FovWorldScale = math.clamp(v, 0.2, 3); saveSoon() end,
			function(v) return string.format("%.1fx", v) end, 0.1)
		scaleCard = sCard
		table.insert(paints, paintScale)

		pinBtn = button(page, "Pin 3D circle here", {Size = U(1, 0, 0, 38), LayoutOrder = nextOrder()})
		on(pinBtn.Activated, function()
			IRTERCore:SetWorldPoint()
			repaint()
			saveSoon()
		end)

		IRTERCore.statusLbl = new("TextLabel", {
			Size = U(1, 0, 0, 18), BackgroundTransparency = 1, LayoutOrder = nextOrder(),
			Text = "", TextColor3 = C.Mut, FontFace = GM, TextSize = 10, TextXAlignment = XL,
		}, page)

		table.insert(refreshers, repaint)
		repaint()
	end

	-- UI раздела Aim → KEYBINDS — БЫСТРЫЙ ДОСТУП (вынесен из buildAim из-за лимита 200 локалей).
	function KB.buildUI(page, nextOrder, refreshers)
		sectionLabel(page, "KEYBINDS — БЫСТРЫЙ ДОСТУП", nextOrder())
		local _, paintShow = toggleCard(page, "Keybinds menu", nextOrder(), function() return UICFG.KbShow end, function(v)
			UICFG.KbShow = v
			KB.refresh()
			saveSoon()
		end, "Плавающая панель поверх игры: добавляй/убирай любые функции и включай их одним нажатием")

		local _, paintScale = sliderCard(page, "Keybinds scale", nextOrder(), 0.65, 1.6,
			function() return UICFG.KbScale end,
			function(v) UICFG.KbScale = math.clamp(tonumber(string.format("%.2f", v)) or 1, 0.65, 1.6); KB.refresh() end,
			function(v) return string.format("%d%%", math.floor(v * 100 + 0.5)) end, 0.05)

		local _, paintW = sliderCard(page, "Keybinds width (px)", nextOrder(), 130, 340,
			function() return UICFG.KbW end,
			function(v) UICFG.KbW = math.clamp(math.floor(v + 0.5), 130, 340); KB.refresh() end,
			function(v) return string.format("%d px", math.floor(v + 0.5)) end, 4)

		local _, paintH = sliderCard(page, "Keybinds height (px)", nextOrder(), 0, 460,
			function() return UICFG.KbH end,
			function(v) UICFG.KbH = v < 60 and 0 or math.clamp(math.floor(v + 0.5), 60, 460); KB.refresh() end,
			function(v) local n = math.floor(v + 0.5); return n < 60 and "Auto" or (n .. " px") end, 10)

		local resetPos = button(page, "Reset keybinds pos & size", {Size = U(1, 0, 0, 38), LayoutOrder = nextOrder()})
		on(resetPos.Activated, function()
			UICFG.KbX, UICFG.KbY, UICFG.KbCollapsed = 0.025, 0.16, false
			UICFG.KbW, UICFG.KbH, UICFG.KbScale = 176, 0, 1
			KB.refresh()
			saveSoon()
		end)

		-- Сетка 2 колонки: выбор какие функции показывать в плавающей панели KEYBINDS
		sectionLabel(page, "ФУНКЦИИ В KEYBINDS (ДОБАВИТЬ / УБРАТЬ)", nextOrder())
		local pickBtns = {}
		for i = 1, #KB.ITEMS, 2 do
			local r = row(page, 34, 6, nextOrder())
			for j = 0, 1 do
				local item = KB.ITEMS[i + j]
				if item then
					local b = new("TextButton", {
						Size = U(0.5, -3, 1, 0), BackgroundColor3 = C.Card, Text = "+ " .. item.label,
						TextColor3 = C.Mut, FontFace = GM, TextSize = 11, AutoButtonColor = false,
						LayoutOrder = j + 1,
					}, r)
					rr(b, 11)
					local bSt = outline(b)
					pickBtns[item.id] = {btn = b, stroke = bSt}
					on(b.Activated, function()
						KB.toggleInMenu(item.id)
					end)
				end
			end
		end

		-- Горячие клавиши (показываются только для функций, добавленных в KEYBINDS)
		sectionLabel(page, "ГОРЯЧИЕ КЛАВИШИ (КЛАВИАТУРА)", nextOrder())
		local bindBtns = {}
		for _, item in ipairs(KB.ITEMS) do
			local b = button(page, item.label .. " key: —", {Size = U(1, 0, 0, 34), TextSize = 11, LayoutOrder = nextOrder()})
			bindBtns[item.id] = b
			on(b.Activated, function()
				if KB.listening == item.id then
					KB.listening = nil
				else
					KB.listening = item.id
				end
				KB.refresh()
			end)
		end

		KB.refreshSettings = function()
			paintShow(false)
			paintScale()
			paintW()
			paintH()
			for _, item in ipairs(KB.ITEMS) do
				local added = KB.has(item.id)
				local pb = pickBtns[item.id]
				if pb and pb.btn and pb.btn.Parent then
					pb.btn.Text = (added and "✓ " or "+ ") .. item.label
					pb.btn.BackgroundColor3 = added and C.Sel or C.Card
					pb.btn.TextColor3 = added and C.On or C.Mut
					if pb.stroke then pb.stroke.Color = added and C.On or C.Line end
				end
				local b = bindBtns[item.id]
				if b and b.Parent then
					b.Visible = added
					if KB.listening == item.id then
						b.Text = item.label .. " key: [нажми клавишу… Esc/Backspace — убрать]"
					else
						local k = KB.getKey(item.id)
						b.Text = item.label .. " key: " .. (k ~= "" and k or "— (только тач)")
					end
				end
			end
		end

		new("TextLabel", {
			Size = U(1, 0, 0, 52), BackgroundTransparency = 1, TextWrapped = true, LayoutOrder = nextOrder(),
			Text = "На самой плавающей панели: нажимай на функцию чтобы включить/выключить её, «+» добавляет/убирает функции, «−» сворачивает панель, правый нижний угол меняет ширину и высоту (двойное касание — сброс).",
			TextColor3 = C.Mut, FontFace = GM, TextSize = 10, TextXAlignment = XL, TextYAlignment = Enum.TextYAlignment.Top,
		}, page)

		table.insert(refreshers, function() KB.refresh() end)
		KB.refreshSettings()
	end

	-- Shared per-player targeting controls are file-scope helpers so startMain stays under Luau's local limit.
	function GLB.buildPlayerTargetDetail(detail, getPlayer, onChanged)
		sectionLabel(detail, "TARGETING ДЛЯ ЭТОГО ИГРОКА (AUTO = ОБЩИЕ НАСТРОЙКИ)", 4)
		local grid = chipGrid(detail, 5)
		local specs = {{"Aim", "TargetAim"}, {"WH / ESP", "TargetWH"}}
		local labels = {}
		for i, spec in ipairs(specs) do
			local card = Skin.setting(grid, i, true)
			new("TextLabel", {
				Size = U(1, -78, 1, 0), Position = O(Skin.Inset, 0), BackgroundTransparency = 1,
				Text = spec[1], TextColor3 = C.W, FontFace = GM, TextSize = 11,
				TextXAlignment = XL, TextTruncate = Enum.TextTruncate.AtEnd, Active = false,
			}, card)
			local state = new("TextLabel", {
				Size = O(52, 24), AnchorPoint = V2(1, 0.5), Position = U(1, -Skin.Inset, 0.5, 0),
				BackgroundColor3 = C.Sel, FontFace = GM, TextSize = 11, Text = "Auto", TextColor3 = C.Mut, Active = false,
			}, card)
			rr(state, 9)
			labels[spec[2]] = state
			on(card.Activated, function()
				local plr = getPlayer()
				if not plr then return end
				local id = tostring(plr.UserId)
				local entry = pset[id] or {}
				local value = entry[spec[2]]
				entry[spec[2]] = value == nil and "On" or value == "On" and "Off" or nil
				pset[id] = entry
				GLB.cleanPs(id)
				if onChanged then onChanged(plr) end
				GLB.paintPlayerTargetDetail()
				if GLB.PlayerBulkRefresh then GLB.PlayerBulkRefresh() end
				saveSoon()
			end)
		end
		GLB.paintPlayerTargetDetail = function()
			local plr = getPlayer()
			local entry = plr and pset[tostring(plr.UserId)]
			for _, spec in ipairs(specs) do
				local state = labels[spec[2]]
				local value = entry and entry[spec[2]]
				state.Text = value or "Auto"
				state.TextColor3 = value == "On" and C.On or value == "Off" and C.Off or C.Mut
				state.BackgroundColor3 = value == "On" and C.Sel or C.Card
			end
		end
		GLB.paintPlayerTargetDetail()
	end

	function GLB.buildPlayerBulkToolbar(parent, rowsUI, repaintRows, refreshWorld)
		GLB.PlayerSelection = GLB.PlayerSelection or {}
		local selected = GLB.PlayerSelection
		local head = row(parent, 26, 5, 2)
		local countLbl = new("TextLabel", {
			Size = U(1, -146, 1, 0), BackgroundTransparency = 1, Text = "Selected: 0",
			TextColor3 = C.Mut, FontFace = GM, TextSize = 11, TextXAlignment = XL, LayoutOrder = 1,
		}, head)
		local allBtn = button(head, "All", {Size = O(66, 26), TextSize = 10, LayoutOrder = 2})
		local noneBtn = button(head, "None", {Size = O(66, 26), TextSize = 10, LayoutOrder = 3})
		local bulk = row(parent, 32, 5, 3)
		local specs = {{"Aim", "TargetAim"}, {"WH", "TargetWH"}}
		local buttons = {}
		local function paint()
			local count = 0
			for id, plr in pairs(selected) do
				if plr and plr.Parent == Players then count += 1 else selected[id] = nil end
			end
			countLbl.Text = "Selected: " .. tostring(count)
			for _, spec in ipairs(specs) do
				local common, mixed, first = nil, false, true
				for _, plr in pairs(selected) do
					if plr and plr.Parent == Players then
						local entry = pset[tostring(plr.UserId)]
						local value = entry and entry[spec[2]] or "Auto"
						if first then common, first = value, false elseif common ~= value then mixed = true end
					end
				end
				local value = count == 0 and "—" or mixed and "Mixed" or common or "Auto"
				local b = buttons[spec[2]]
				b.Text = spec[1] .. ": " .. value
				b.TextColor3 = value == "On" and C.On or value == "Off" and C.Off or C.W
				b.BackgroundColor3 = count > 0 and C.Sel or C.Card
			end
		end
		for i, spec in ipairs(specs) do
			local b = new("TextButton", {
				Size = U(1 / 2, -4, 1, 0), BackgroundColor3 = C.Card, Text = spec[1] .. ": Auto",
				TextColor3 = C.W, FontFace = GM, TextSize = 10, AutoButtonColor = false, LayoutOrder = i,
			}, bulk)
			rr(b, 9)
			outline(b)
			buttons[spec[2]] = b
			on(b.Activated, function()
				local count, common, mixed, first = 0, nil, false, true
				for _, plr in pairs(selected) do
					if plr and plr.Parent == Players then
						count += 1
						local entry = pset[tostring(plr.UserId)]
						local value = entry and entry[spec[2]] or "Auto"
						if first then common, first = value, false elseif common ~= value then mixed = true end
					end
				end
				if count == 0 then
					UIPlus.toast("Select players", "Отметь одного или нескольких игроков", "info")
					return
				end
				-- Кнопка применяется к включённому режиму; смешанная группа синхронизируется как On.
				local nextValue = "On"
				if not mixed and common == "On" then nextValue = "Off"
				elseif not mixed and common == "Off" then nextValue = "Auto" end
				for _, plr in pairs(selected) do
					if plr and plr.Parent == Players then
						local id = tostring(plr.UserId)
						local entry = pset[id] or {}
						entry[spec[2]] = nextValue ~= "Auto" and nextValue or nil
						pset[id] = entry
						GLB.cleanPs(id)
					end
				end
				if repaintRows then repaintRows() end
				if refreshWorld then refreshWorld() end
				paint()
				saveSoon()
			end)
		end
		on(allBtn.Activated, function()
			for _, plr in ipairs(Players:GetPlayers()) do if plr ~= LP then selected[plr.UserId] = plr end end
			if repaintRows then repaintRows() end
			paint()
		end)
		on(noneBtn.Activated, function()
			table.clear(selected)
			if repaintRows then repaintRows() end
			paint()
		end)
		GLB.PlayerBulkRefresh = paint
		paint()
	end

	function GLB.buildTeamExclusionUI(parent, nextOrder, onChanged)
		local teamService = game:GetService("Teams")
		local specs = {{"Aim", "AIM"}, {"WH", "WH"}}
		local search = new("TextBox", {
			Size = U(1, 0, 0, 36), BackgroundColor3 = C.Input, LayoutOrder = nextOrder(),
			Text = "", PlaceholderText = "Search teams…", TextColor3 = C.W,
			PlaceholderColor3 = C.Mut, FontFace = GM, TextSize = 12, ClearTextOnFocus = false,
		}, parent)
		Skin.field(search)
		new("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}, search)
		local list = new("Frame", {
			Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1, LayoutOrder = nextOrder(),
		}, parent)
		new("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, list)
		local empty = new("TextLabel", {
			Size = U(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = nextOrder(),
			Text = "No teams found", TextColor3 = C.Mut, FontFace = GM, TextSize = 11,
			TextXAlignment = XL, TextWrapped = true,
		}, parent)
		local cards = {}
		local function paintRecord(record)
			local flags = CFG.TeamExclusions[record.name]
			for _, spec in ipairs(specs) do
				local excluded = flags and flags[spec[1]] == true
				local b = record.buttons[spec[1]]
				b.Text = spec[2] .. (excluded and " OFF" or " ON")
				b.TextColor3 = excluded and C.Off or C.On
				b.BackgroundColor3 = excluded and C.DangerBg or C.Input
			end
		end
		local function filterRows()
			local query = string.lower(search.Text or ""):match("^%s*(.-)%s*$")
			local shown = 0
			for _, record in ipairs(cards) do
				local visible = query == "" or string.find(string.lower(record.name), query, 1, true) ~= nil
				record.card.Visible = visible
				if visible then
					shown += 1
					record.card.LayoutOrder = shown
				end
			end
			empty.Visible = shown == 0
			empty.Text = #cards == 0 and "No teams found in this game" or "No teams match this search"
		end
		local function rebuild()
			for _, record in ipairs(cards) do if record.card.Parent then record.card:Destroy() end end
			table.clear(cards)
			local ok, teams = pcall(function() return teamService:GetTeams() end)
			if not ok or type(teams) ~= "table" then teams = {} end
			table.sort(teams, function(a, b) return string.lower(a.Name) < string.lower(b.Name) end)
			for _, team in ipairs(teams) do
				local teamName = team.Name
				local card = new("Frame", {
					Size = U(1, 0, 0, 74), BackgroundColor3 = C.Card, LayoutOrder = #cards + 1,
				}, list)
				rr(card, 10)
				outline(card)
				local record = {card = card, name = teamName, buttons = {}}
				table.insert(cards, record)
				local dotColor = C.Mut
				pcall(function() dotColor = team.TeamColor.Color end)
				local dot = new("Frame", {
					Size = O(10, 10), Position = U(0, 8, 0, 10), BackgroundColor3 = dotColor, BorderSizePixel = 0,
				}, card)
				rr(dot, 5)
				new("TextLabel", {
					Size = U(1, -34, 0, 24), Position = O(26, 3), BackgroundTransparency = 1,
					Text = teamName, TextColor3 = C.W, FontFace = GB, TextSize = 12,
					TextXAlignment = XL, TextTruncate = Enum.TextTruncate.AtEnd,
				}, card)
				local controls = new("Frame", {
					Size = U(1, -12, 0, 36), Position = O(6, 34), BackgroundTransparency = 1,
				}, card)
				new("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}, controls)
				for i, spec in ipairs(specs) do
					local feature, short = spec[1], spec[2]
					local b = new("TextButton", {
						Size = U(1 / 2, -4, 1, 0), LayoutOrder = i,
						TextColor3 = C.On, FontFace = GB, TextSize = 11, AutoButtonColor = false,
					}, controls)
					rr(b, 8)
					outline(b)
					record.buttons[feature] = b
					on(b.Activated, function()
						local entry = CFG.TeamExclusions[teamName] or {}
						if entry[feature] == true then entry[feature] = nil else entry[feature] = true end
						if next(entry) then CFG.TeamExclusions[teamName] = entry else CFG.TeamExclusions[teamName] = nil end
						paintRecord(record)
						if onChanged then onChanged(teamName, feature) end
						saveSoon()
					end)
				end
				paintRecord(record)
			end
			filterRows()
		end
		on(search:GetPropertyChangedSignal("Text"), filterRows)
		on(teamService.ChildAdded, rebuild)
		on(teamService.ChildRemoved, rebuild)
		GLB.refreshTeamExclusions = rebuild
		rebuild()
	end

	return {mid = true}
end
