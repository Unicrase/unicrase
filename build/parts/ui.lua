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

	-- UI раздела Aim → TRIGGERBOT — FIRE CIRCLE (вынесен из buildAim из-за лимита 200 локалей).
	function TB.buildUI(page, nextOrder, refreshers)
		local A = AIMCFG
		local slaves, paints = {}, {}
		local function paintDim()
			local dim = A.TbEnabled and 0 or 0.55
			for _, card in slaves do
				if card.Parent then
					for _, d in card:GetDescendants() do
						if d:IsA("TextLabel") and d.Name ~= "Value" then d.TextTransparency = dim end
					end
				end
			end
		end
		local function repaintTB()
			for _, fn in paints do fn() end
			paintDim()
			TB.drawPad()
			TB.updateHoldBtn()
			TB.updateStatus(true)
		end
		TB.refreshUI = repaintTB

		sectionLabel(page, "TRIGGERBOT — FIRE CIRCLE", nextOrder())
		local _, paintMaster = toggleCard(page, "Triggerbot", nextOrder(), function() return A.TbEnabled end, function(v)
			A.TbEnabled = v
			if not v then TB.release() end
			paintDim()
			TB.drawPad()
			TB.updateHoldBtn()
			TB.updateStatus(true)
			KB.refresh()
		end, "Опознаёт цель в прицеле и посылает сигнал нажатия в круг выстрела на экране")
		table.insert(paints, function() paintMaster(false) end)

		local showCard, paintShow = toggleCard(page, "Show fire circle", nextOrder(), function() return A.TbShowPad end, function(v)
			A.TbShowPad = v
			TB.drawPad()
		end, "Показывать круг выстрела поверх экрана, пока включён триггербот")
		table.insert(slaves, showCard)
		table.insert(paints, function() paintShow(false) end)

		local toolCard, paintTool = toggleCard(page, "Require weapon (Tool)", nextOrder(), function() return A.TbNeedTool end, function(v)
			A.TbNeedTool = v
			if v then TB.release() end
		end, "Стрелять только когда в руках экипирован Tool (оружие)")
		table.insert(slaves, toolCard)
		table.insert(paints, function() paintTool(false) end)

		local shieldCard, paintShield = toggleCard(page, "Skip ForceField", nextOrder(), function() return A.TbSkipShield end, function(v)
			A.TbSkipShield = v
		end, "Не стрелять по целям под защитным щитом ForceField")
		table.insert(slaves, shieldCard)
		table.insert(paints, function() paintShield(false) end)

		local posRow = row(page, 40, 6, nextOrder())
		local moveBtn = button(posRow, "Move / resize fire circle", {Size = U(0.56, -3, 1, 0), TextSize = 11, LayoutOrder = 1})
		on(moveBtn.Activated, function() TB.setMoving(true) end)
		local snapBtn = button(posRow, "Auto-snap Fire btn", {Size = U(0.44, -3, 1, 0), TextSize = 11, LayoutOrder = 2}, {primary = true})
		on(snapBtn.Activated, function() TB.autoSnap() end)

		local sizeCard, paintSize = sliderCard(page, "Fire circle size (px)", nextOrder(), 24, 220,
			function() return A.TbPadSize end,
			function(v) A.TbPadSize = math.clamp(math.floor(v + 0.5), 24, 220); TB.saveCurrentSlot(); TB.drawPad() end,
			function(v) return string.format("%d px", math.floor(v + 0.5)) end, 2)
		table.insert(slaves, sizeCard)
		table.insert(paints, paintSize)

		local delayCard, paintDelay = sliderCard(page, "Trigger delay (ms)", nextOrder(), 0, 0.5,
			function() return A.TbDelay end,
			function(v) A.TbDelay = math.clamp(tonumber(string.format("%.4f", v)), 0, 0.5) end,
			function(v) return string.format("%d ms", math.floor(v * 1000 + 0.5)) end, 0.01)
		table.insert(slaves, delayCard)
		table.insert(paints, paintDelay)

		local holdCard, paintHold = sliderCard(page, "Fire hold time (ms)", nextOrder(), 0.02, 0.4,
			function() return A.TbHold end,
			function(v) A.TbHold = math.clamp(tonumber(string.format("%.4f", v)), 0.02, 0.4) end,
			function(v) return string.format("%d ms", math.floor(v * 1000 + 0.5)) end, 0.01)
		table.insert(slaves, holdCard)
		table.insert(paints, paintHold)

		local radCard, paintRad = sliderCard(page, "Trigger radius (px)", nextOrder(), 0, 120,
			function() return A.TbRadius end,
			function(v) A.TbRadius = math.clamp(math.floor(v + 0.5), 0, 120) end,
			function(v) local n = math.floor(v + 0.5); return n == 0 and "ray only" or (n .. " px") end, 2)
		table.insert(slaves, radCard)
		table.insert(paints, paintRad)

		local modeCard, paintMode = cycleCard(page, "Trigger mode", nextOrder(), function() return A.TbMode end, function()
			local order = {"Hold", "Tap", "Burst"}
			A.TbMode = order[(table.find(order, A.TbMode) or 1) % #order + 1]
			TB.burstLeft = 0
			TB.release()
			repaintTB()
		end)
		table.insert(slaves, modeCard)
		table.insert(paints, paintMode)

		local sigCard, paintSig = cycleCard(page, "Signal method", nextOrder(), function() return A.TbSignal end, function()
			local order = {"Auto", "Hybrid", "Touch", "Mouse", "Gui", "Tool"}
			A.TbSignal = order[(table.find(order, A.TbSignal) or 1) % #order + 1]
			TB.release()
			TB.updateStatus(true)
			saveSoon()
		end)
		table.insert(slaves, sigCard)
		table.insert(paints, paintSig)

		-- v4.7.43 Triggerbot Pro: пресеты, слоты, Burst, Cooldown, Humanize, фильтры зон/дистанции/ADS/Lock/Lead, Reload, Hold-gate, Hit flash
		TB.buildProUI(page, nextOrder, slaves, paints, repaintTB)

		-- v4.7.40 IRTERCore: режим отображения круга триггербота (TopOverlay / InGameUI / InWorld3D)
		local tbOrderCard, tbAnchorCard, tbDistCard, tbScaleCard, tbPinBtn
		local function paintTbLayerVis()
			local mode = IRTERCore:GetTriggerMode()
			if tbOrderCard then tbOrderCard.Visible = (mode == "InGameUI") end
			local is3D = (mode == "InWorld3D")
			if tbAnchorCard then tbAnchorCard.Visible = is3D end
			if tbDistCard then tbDistCard.Visible = is3D and (A.TbWorldAnchor == "Camera") end
			if tbScaleCard then tbScaleCard.Visible = is3D end
			if tbPinBtn then tbPinBtn.Visible = is3D end
			IRTERCore:UpdateTriggerStatus()
		end

		local tbModeCard, paintTbMode = cycleCard(page, "Trigger display mode", nextOrder(),
			function() return IRTERCore:GetTriggerMode() end,
			function()
				IRTERCore:CycleTriggerMode()
				paintTbLayerVis()
				saveSoon()
			end)
		table.insert(slaves, tbModeCard)
		table.insert(paints, paintTbMode)

		local paintTbOrder
		tbOrderCard, paintTbOrder = sliderCard(page, "Trigger UI order", nextOrder(), -100, 200,
			function() return A.TbUiOrder end,
			function(v) IRTERCore:SetTriggerDisplayOrder(v) end,
			function(v) return tostring(math.floor(v + 0.5)) end, 5)
		table.insert(slaves, tbOrderCard)
		table.insert(paints, paintTbOrder)

		local paintTbAnchor
		tbAnchorCard, paintTbAnchor = cycleCard(page, "Trigger 3D anchor", nextOrder(),
			function() return A.TbWorldAnchor end,
			function()
				local order = IRTERCore.ANCHORS
				local nextA = order[(table.find(order, A.TbWorldAnchor) or 1) % #order + 1]
				IRTERCore:SetTriggerWorldAnchor(nextA)
				paintTbLayerVis()
				saveSoon()
			end)
		table.insert(slaves, tbAnchorCard)
		table.insert(paints, paintTbAnchor)

		local paintTbDist
		tbDistCard, paintTbDist = sliderCard(page, "Trigger 3D dist (st)", nextOrder(), 2, 80,
			function() return A.TbWorldDist end,
			function(v)
				A.TbWorldDist = math.clamp(math.floor(v + 0.5), 2, 80)
				if IRTERCore.tbBound and IRTERCore:GetTriggerMode() == "InWorld3D" then IRTERCore:RenderTrigger(0) end
			end,
			function(v) return string.format("%d st", math.floor(v + 0.5)) end, 1)
		table.insert(slaves, tbDistCard)
		table.insert(paints, paintTbDist)

		local paintTbScale
		tbScaleCard, paintTbScale = sliderCard(page, "Trigger 3D scale", nextOrder(), 0.2, 3.0,
			function() return A.TbWorldScale end,
			function(v)
				A.TbWorldScale = math.clamp(tonumber(string.format("%.2f", v)) or 1, 0.2, 3.0)
				if IRTERCore.tbBound and IRTERCore:GetTriggerMode() == "InWorld3D" then IRTERCore:RenderTrigger(0) end
			end,
			function(v) return string.format("%.2fx", v) end, 0.05)
		table.insert(slaves, tbScaleCard)
		table.insert(paints, paintTbScale)

		tbPinBtn = button(page, "Pin trigger 3D circle", {Size = U(1, 0, 0, 36), TextSize = 11, LayoutOrder = nextOrder()})
		on(tbPinBtn.Activated, function()
			IRTERCore:SetTriggerWorldPoint()
			paintTbAnchor()
			paintTbLayerVis()
			saveSoon()
		end)

		IRTERCore.tbStatusLbl = new("TextLabel", {
			Size = U(1, 0, 0, 18), BackgroundTransparency = 1, LayoutOrder = nextOrder(),
			Text = "IRTERCore (Trigger): TopOverlay",
			TextColor3 = C.Mut, FontFace = GM, TextSize = 10, TextXAlignment = XL,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, page)
		IRTERCore.tbRefreshUI = function()
			paintTbMode()
			paintTbOrder()
			paintTbAnchor()
			paintTbDist()
			paintTbScale()
			paintTbLayerVis()
		end
		table.insert(paints, paintTbLayerVis)

		local actRow = row(page, 40, 6, nextOrder())
		local testBtn = button(actRow, "Test fire signal", {Size = U(0.5, -3, 1, 0), TextSize = 11, LayoutOrder = 1})
		on(testBtn.Activated, function() TB.testSignal() end)
		local resetBtn = button(actRow, "Reset fire circle", {Size = U(0.5, -3, 1, 0), TextSize = 11, LayoutOrder = 2})
		on(resetBtn.Activated, function()
			A.TbPadX, A.TbPadY, A.TbPadSize = 0.86, 0.72, 76
			TB.saveCurrentSlot()
			repaintTB()
			saveSoon()
		end)

		TB.statusLbl = new("TextLabel", {
			Size = U(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = nextOrder(),
			Text = "Статус: выкл · idle · 0.0/s (0) · —",
			TextColor3 = C.Mut, FontFace = GM, TextSize = 10, TextXAlignment = XL,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, page)

		new("TextLabel", {
			Size = U(1, 0, 0, 46), BackgroundTransparency = 1, TextWrapped = true, LayoutOrder = nextOrder(),
			Text = "Нажми «Auto-snap Fire btn» или расставь круг вручную («Move / resize fire circle»), затем «Test fire signal» — увидишь рабочий канал и поверхность под кругом.",
			TextColor3 = C.Mut, FontFace = GM, TextSize = 10, TextXAlignment = XL, TextYAlignment = Enum.TextYAlignment.Top,
		}, page)

		table.insert(refreshers, repaintTB)
		paintDim()
		TB.updateStatus(true)
	end

	-- v4.7.43 Triggerbot Pro UI (вынесено из TB.buildUI для чистоты и запаса локалей)
	function TB.buildProUI(page, nextOrder, slaves, paints, repaintTB)
		local A = AIMCFG
		local burstCountCard, burstGapCard, cdCard, holdKeyCard
		local function paintProVis()
			local isBurst = (A.TbMode == "Burst")
			if burstCountCard then burstCountCard.Visible = isBurst end
			if burstGapCard then burstGapCard.Visible = isBurst end
			if cdCard then cdCard.Visible = (A.TbMode ~= "Hold") end
			if holdKeyCard then holdKeyCard.Visible = (A.TbHoldGate == true) end
		end

		local presetCard, paintPreset = cycleCard(page, "Weapon preset", nextOrder(),
			function() return A.TbPreset end,
			function()
				local ord = TB.PRESET_ORDER
				local nxt = ord[(table.find(ord, A.TbPreset) or 1) % #ord + 1]
				TB.applyPreset(nxt)
			end)
		table.insert(slaves, presetCard)
		table.insert(paints, paintPreset)

		local slotCard, paintSlot = cycleCard(page, "Fire circle slot", nextOrder(),
			function() return "Slot " .. tostring(A.TbSlot or 1) end,
			function()
				local nxt = ((A.TbSlot or 1) % 3) + 1
				TB.selectSlot(nxt)
				UIPlus.toast("Fire circle slot", "Слот " .. tostring(nxt), "accent")
			end)
		table.insert(slaves, slotCard)
		table.insert(paints, paintSlot)

		local paintBC
		burstCountCard, paintBC = sliderCard(page, "Burst shots", nextOrder(), 2, 6,
			function() return A.TbBurstCount end,
			function(v) A.TbBurstCount = math.clamp(math.floor(v + 0.5), 2, 6) end,
			function(v) return string.format("%d shots", math.floor(v + 0.5)) end, 1)
		table.insert(slaves, burstCountCard)
		table.insert(paints, paintBC)

		local paintBG
		burstGapCard, paintBG = sliderCard(page, "Burst gap (ms)", nextOrder(), 0.02, 0.25,
			function() return A.TbBurstGap end,
			function(v) A.TbBurstGap = math.clamp(tonumber(string.format("%.3f", v)) or 0.06, 0.02, 0.25) end,
			function(v) return string.format("%d ms", math.floor(v * 1000 + 0.5)) end, 0.01)
		table.insert(slaves, burstGapCard)
		table.insert(paints, paintBG)

		local paintCD
		cdCard, paintCD = sliderCard(page, "Post-shot cooldown (ms)", nextOrder(), 0, 1.5,
			function() return A.TbCooldown end,
			function(v) A.TbCooldown = math.clamp(tonumber(string.format("%.3f", v)) or 0, 0, 1.5) end,
			function(v) local ms = math.floor(v * 1000 + 0.5); return ms == 0 and "Off" or (ms .. " ms") end, 0.02)
		table.insert(slaves, cdCard)
		table.insert(paints, paintCD)

		local jitCard, paintJit = sliderCard(page, "Humanize jitter (±ms)", nextOrder(), 0, 0.12,
			function() return A.TbJitter end,
			function(v) A.TbJitter = math.clamp(tonumber(string.format("%.3f", v)) or 0, 0, 0.12) end,
			function(v) local ms = math.floor(v * 1000 + 0.5); return ms == 0 and "Off" or ("±" .. ms .. " ms") end, 0.005)
		table.insert(slaves, jitCard)
		table.insert(paints, paintJit)

		local hbCard, paintHb = cycleCard(page, "Trigger hitbox", nextOrder(),
			function() return A.TbHitbox end,
			function()
				local ord = TB.HITBOX_MODES
				A.TbHitbox = ord[(table.find(ord, A.TbHitbox) or 1) % #ord + 1]
			end)
		table.insert(slaves, hbCard)
		table.insert(paints, paintHb)

		local distCard, paintDist = sliderCard(page, "Trigger max dist (st)", nextOrder(), 0, 2000,
			function() return A.TbMaxDist end,
			function(v) A.TbMaxDist = math.clamp(math.floor(v + 0.5), 0, 2000) end,
			function(v) local n = math.floor(v + 0.5); return n == 0 and "Aim max" or (n .. " st") end, 10)
		table.insert(slaves, distCard)
		table.insert(paints, paintDist)

		local aimLockCard, paintAimLock = toggleCard(page, "Only while Aim locked", nextOrder(),
			function() return A.TbOnlyAim end,
			function(v) A.TbOnlyAim = v end,
			"Стрелять только когда Aim Assist активно держит цель")
		table.insert(slaves, aimLockCard)
		table.insert(paints, function() paintAimLock(false) end)

		local tLockCard, paintTLock = toggleCard(page, "Only on Target Lock", nextOrder(),
			function() return A.TbOnlyLocked end,
			function(v) A.TbOnlyLocked = v end,
			"Стрелять только по цели, зафиксированной через Target Lock")
		table.insert(slaves, tLockCard)
		table.insert(paints, function() paintTLock(false) end)

		local adsCard, paintAds = toggleCard(page, "Only while ADS", nextOrder(),
			function() return A.TbOnlyAds end,
			function(v) A.TbOnlyAds = v end,
			"Стрелять только при прицеливании (зажата ПКМ или зум FOV)")
		table.insert(slaves, adsCard)
		table.insert(paints, function() paintAds(false) end)

		local leadCard, paintLead = toggleCard(page, "Lead prediction check", nextOrder(),
			function() return A.TbLeadCheck end,
			function(v) A.TbLeadCheck = v end,
			"Учитывать упреждение по скорости цели в зоне допуска")
		table.insert(slaves, leadCard)
		table.insert(paints, function() paintLead(false) end)

		local relCard, paintRel = toggleCard(page, "Pause on reload", nextOrder(),
			function() return A.TbPauseReload end,
			function(v) A.TbPauseReload = v end,
			"Ставить огонь на паузу при перезарядке или 0 патронах у Tool")
		table.insert(slaves, relCard)
		table.insert(paints, function() paintRel(false) end)

		local hgCard, paintHg = toggleCard(page, "Hold-to-trigger", nextOrder(),
			function() return A.TbHoldGate end,
			function(v)
				A.TbHoldGate = v
				if not v then TB.holdDown = false end
				TB.updateHoldBtn()
				paintProVis()
			end,
			"Стрелять только пока удерживается клавиша или мобильная кнопка HOLD TB")
		table.insert(slaves, hgCard)
		table.insert(paints, function() paintHg(false) end)

		local paintHK
		holdKeyCard, paintHK = cycleCard(page, "Hold trigger key", nextOrder(),
			function() return A.TbHoldKey end,
			function()
				local ord = TB.HOLD_KEYS
				A.TbHoldKey = ord[(table.find(ord, A.TbHoldKey) or 1) % #ord + 1]
				TB.updateHoldBtn()
			end)
		table.insert(slaves, holdKeyCard)
		table.insert(paints, paintHK)

		local followCard, paintFollow = toggleCard(page, "Circle follows crosshair", nextOrder(),
			function() return A.TbFollowAim end,
			function(v) A.TbFollowAim = v; TB.drawPad() end,
			"Привязать круг выстрела к точке прицела (удобно для FPS на ПК)")
		table.insert(slaves, followCard)
		table.insert(paints, function() paintFollow(false) end)

		local flashCard, paintFlash = toggleCard(page, "Fire hit flash", nextOrder(),
			function() return A.TbHitFlash end,
			function(v) A.TbHitFlash = v end,
			"Короткая вспышка круга при каждом выстреле + счётчик SPS")
		table.insert(slaves, flashCard)
		table.insert(paints, function() paintFlash(false) end)

		table.insert(paints, paintProVis)
		paintProVis()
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
		local specs = {{"Aim", "TargetAim"}, {"Triggerbot", "TargetTrigger"}, {"WH / ESP", "TargetWH"}}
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
		local specs = {{"Aim", "TargetAim"}, {"Trigger", "TargetTrigger"}, {"WH", "TargetWH"}}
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
				Size = U(1 / 3, -4, 1, 0), BackgroundColor3 = C.Card, Text = spec[1] .. ": Auto",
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
		local specs = {{"Aim", "AIM"}, {"Trigger", "TRIG"}, {"WH", "WH"}}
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
						Size = U(1 / 3, -4, 1, 0), LayoutOrder = i,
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
