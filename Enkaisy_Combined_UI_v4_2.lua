-- Enkaisy: ESP + Aim Assist (всё в одном скрипте) — для собственной Roblox-игры
-- v4.7.70: FULL FPS UTILITY RESTORED + SAFE SETTINGS PATH — восстановлен полный FPS/Network/Graphics/HUD модуль; загрузка настроек проверяет basename и getworkspace-путь; teardown connection зарегистрирован.
-- v4.7.65: FULL FPS UTILITY INTEGRATION — добавлен отдельный FPS/Network/Graphics/HUD инструмент из Unicrase FPS с плавающей кнопкой; сворачивание окна оставляет выбранные функции работающими.
-- v4.7.64: AIM CAMERA RELEASE — камера непрерывности применяется только при живой текущей цели; при потере/смерти цели Aim полностью отпускает камеру, не продолжая уводить её в фоне.
-- v4.7.63: FPS QUICK MENU — плавающая кнопка FPS открывает полную страницу Performance; сворачивание меню сохраняет настройки и не сбрасывает применённый FPS cap.
-- v4.7.62: TRIGGER RADIUS FALLBACK OPTIMIZATION — reuses the existing eachTarget policy pass and resolved-part routine, reuses one dedupe table per scan, hoists per-part closures, and compares squared screen/world distances; exact radius, part, lead and Wall Check decisions remain unchanged.
-- v4.7.61: RENDER-LOOP CPU REDUCTION — reuses the per-frame local-character alive result in Aim/Triggerbot, removes the per-frame focused-textbox closure and cached-target policy/rig rescans; full trigger eligibility remains on the 25 Hz scan and dead/shield checks stay immediate.
-- v4.7.60: Triggerbot target detection raised to 25 Hz as requested; all existing hitbox, radius, visibility and fire logic is unchanged.
-- v4.7.59: SAFE HOT-PATH ALLOCATION REDUCTION — RIG health/player/tag resolution reuses fixed key/container lists instead of allocating temporary tables; repeated GetPlayerFromCharacter calls and CollectionService lookups are eliminated without changing lookup order. Health, model and tag matching plus all render/scan behavior remain intact.
-- v4.7.58: MOBILE AIM/TRIGGER PERFORMANCE + KEYBINDS SCROLL FIX — throttles expensive Aim target selection to 20 Hz while camera motion remains frame-based; Triggerbot target detection to 15 Hz; enables touch scrolling in the floating Keybinds list and resets its scroll offset after rebuilding rows. Real-device FPS profiling is still required.
-- v4.7.57: Added searchable TeamService-based exclusions with independent Aim / Triggerbot / WH switches per team; settings are saved and re-applied on team changes.
-- v4.7.54: Исправлены ложные цели на моделях окружения: фильтрация предков Map/Walls/Props/Buildings и более строгая проверка generic-tag моделей перед Aim/ESP.
-- v4.7.53: В Players добавлены per-player флаги Aim / Triggerbot / WH (Auto/On/Off) и multi-select с массовым применением к выбранным игрокам.
-- v4.7.52: Triggerbot работает независимо от Aim; радиус не ограничивается FOV, а aim-only фильтры применяются только при включённом Aim. Сканирование целей ограничено 30 Гц для снижения лагов.
-- v4.7.51: AIM ANTI-SNAPBACK (CAMERA CONTINUITY) + INSTANT TRIGGERBOT AUTO STOP — исправлены два критических бага: (1) Aim Assist больше НЕ откидывает прицел назад в старую точку после смерти цели или её выхода из FOV в играх с кастомной камерой (Bloxstrike, Strike Force, ACS и др.): добавлен движок непрерывности камеры NX.camPreStep/camPostStep, который автоматически распознаёт перезапись camera.CFrame контроллером игры и плавно сохраняет накопленный безкреновый (yaw/pitch) сдвиг камеры без потери управления пальцем/мышью и без вмешательства в стандартный CameraModule, а также очищает rcsRef при потере цели; (2) Triggerbot (Auto) больше НЕ продолжает стрелять после смерти цели или её выхода из поля зрения: в TB.sendUiCombo и TB.sendGui при отпускании добавлено полное LIFO-завершение всех нажатых подканалов (SendMouseButtonEvent(false) -> SendTouchEvent(2) -> MouseButton1Up / InputEnded + UIS.InputEnded / UIS.TouchEnded для синтетического InputObject, чтобы игры, слушающие отпускание на UserInputService, останавливали огонь мгновенно за 0 мс!), устранён 3-сторонний конфликт одновременного ввода G+T+M (M не дублирует живой G), TB.GRACE_HOLD обнулён и TB.step освобождает огонь немедленно при target == nil во всех режимах + выполняется ПОСЛЕ обновления камеры и pickTarget, а RIG.alive теперь проверяет кастомные атрибуты здоровья/смерти/ragdoll на модели и Player даже при наличии Humanoid.
-- v4.7.50: REAL MULTI-CHANNEL MOBILE UI PRESS ENGINE (BLOXSTRIKE / STRIKE FORCE / ALL ANDROID & IOS EXECUTORS) — исправлено несрабатывание круга Triggerbot на мобильных кнопках выстрела в Bloxstrike, Strike Force и любых FPS-играх: (1) устранён фундаментальный баг одиночного канала (раньше либо firesignal, либо SendTouchEvent молча возвращал true и блокировал остальные каналы): введён TB.sendUiCombo для UI-кнопок/панелей на телефоне, который без взаимной блокировки объединяет: прямой вызов живых подключений через getconnections (conn:Fire / conn.Function) + firesignal по кнопке и её интерактивному родителю/потомку (MouseButton1Down, InputBegan с полным InputObject-прокси + одноразовые TouchTap/Activated/MouseButton1Click ТОЛЬКО при down, никогда при release), нативный SendTouchEvent(TOUCH_ID=9) строго в точку кнопки И нативный SendMouseButtonEvent(tx, ty, 0, down, game, 0) БЕЗ SendMouseMoveEvent на кнопках без прямого MouseButton1Down (на Android/iOS-экзекьюторах, где SendTouchEvent не прожимает GuiButton/ContextActionGui, именно он пробивает кнопку на уровне движка при gameProcessedEvent=true -> камера свободна!); (2) в TB.findButtonAt добавлен 4-й уровень (любой компактный видимый ImageLabel/Frame HUD-элемент 22..220 px прямо под центром круга — теперь ловятся даже безымянные UIS.TouchStarted-кнопки с Active=false); (3) защита TB.toRawPoint от увода тапа из-за бокового выреза DeviceSafeInsets (если вычисленная точка дальше радиуса круга — жмём ровно в визуальный центр круга); (4) подробная диагностика каналов (ui:G+T+M) в статусе и Test fire signal.
-- v4.7.49: MOBILE FPS BUTTON TRIGGERBOT FIX (BLOXSTRIKE / STRIKE FORCE / CONTEXTACTIONGUI / CUSTOM HUD) — исправлено несрабатывание круга Triggerbot на мобильных кнопках выстрела в Bloxstrike, Strike Force и аналогичных FPS-шутерах (при 100% сохранении свободной камеры на телефоне): (1) на UI-кнопках/сенсорных панелях на телефоне в Auto приоритет №1 переведён на нативный VirtualInputManager:SendTouchEvent(TOUCH_ID=9) строго внутрь кнопки (реальный C++ InputObject, gameProcessedEvent=true -> камера свободна, срабатывают Bloxstrike, Strike Force, ContextActionGui, InputBegan, MouseButton1Down, Activated, TouchTap, UIS.TouchStarted; раньше firesignal с фейковой таблицей возвращал true впустую и блокировал SendTouchEvent!); (2) в TB.sendTool(down, forAuto) добавлена проверка подключений tool.Activated (пустые Tool-маркеры в Bloxstrike/Strike Force больше не перехватывают выстрел!); (3) добавлена точная калибровка TB.getInsetDelta() через EnkaisyProbe (устранён двойной сдвиг GuiInset на 36–58 px мимо кнопки на Android/iOS с вырезом, плюс сохранение точной точки круга внутри кнопки в TB.toRawPoint); (4) многофакторный скоринг в TB.findButtonAt (компактная кнопка огня всегда побеждает большую зону поворота камеры, поддержка глубоко вложенных GuiButton и кастомных ImageLabel/Frame кнопок огня + геометрический fallback при нестандартных ScreenInsets); (5) полноценный InputObject-прокси в TB._makeInput (KeyCode, Delta, IsA, GetPropertyChangedSignal с сигналом End при отпускании) и усиленный мобильно-безопасный Hybrid; (6) улучшенный Auto-snap Fire btn с фильтром исключений (reload/jump/crouch/scope/ads/knife/grenade).
-- v4.7.48: DEEP MODERNIZATION (STABILITY + PERFORMANCE + SILKY UI ANIMATIONS) — комплексная модернизация всего скрипта: (1) Стабильность и исправление багов: устранён конфликт двойного UIScale в GLB.TWEEN.pulse (переиспользует PulseScale/существующий UIScale с учётом UICFG.UIScale/KbScale), все 11 UI-реестров (GLB.corners/accents/floatScales/cards/lists/grids/labels/side/strokes/fields/glass/grids) переведены из weak-таблиц в постоянные с полной очисткой GLB.clearUiRegistries() в stop() (Luau GC больше не ломает Appearance на длинных сессиях), исправлен баг AimMode=Auto на телефонах/планшетах (точка прицела не уезжает в угол последнего тапа), усилена защита findCrosshair() (исключены IRTERCore/KB), добавлена очистка Completed/пустых карт в tween(), закрытие справки по тапу на затемнение; (2) Производительность: TTL-кэш в RIG (skeletonPairs 1.0s без GetDescendants каждый кадр и без строковых аллокаций + head/body/root кэш 0.4s), ленивый TB.updateStatus (0 лишних GetGuiObjectsAtPosition/Raycast при закрытом меню), устранение лишнего JSONEncode в UIS.InputEnded во время игры, защита от двойного рендера IRTERCore в одном кадре, setp на HP-бар ESP; (3) Анимации и UX: плавный въезд/выход MainWindow с вертикальным смещением и упругим масштабом, горизонтальный слайд списка/карточки Players, плавная анимация строк и тапа в Keybinds, упругий iOS-сегмент Modes, тактильный пульс toggleCard/QuickAim, явное сохранение и toast-уведомления.
-- v4.7.47: MENU ROUNDED CORNERS RESTORED & UPGRADED — возвращено и усилено выразительное скругление углов на всех элементах меню и кнопок: (1) GLB.corners переведён из weak-таблицы в постоянный реестр с очисткой при выгрузке (Luau GC больше не выбрасывает UICorner из реестра — ползунок Corner Radius в Appearance теперь надёжно обновляет все кнопки, карточки и окна на лету); (2) усилены базовые радиусы скругления без необходимости сбрасывать сейв: окно меню и экран ключа (16 px, ClipsDescendants = true), карточки настроек/ползунков/переключателей (Skin.Radius = 13 px), кнопки действий и вкладки папок (11 px), логотип/кнопка открытия меню (12 px, cap 22), бейджи шапки ESP/AIM/TB (10 px без тесного cap), кнопки шапки Min/Max/Close и поля ввода (10 px), пилюли cycleCard (10 px), плашки значений slider (8 px), диалоги (15 px), уведомления Toast (12 px), Keybinds (14/10/8 px) и панель круга Triggerbot TB.bar (14 px) переведены на живой rr().
-- v4.7.46: MOBILE CAMERA-SAFE TRIGGERBOT FIX — устранён баг на телефонах (Android/iOS), из-за которого при срабатывании Triggerbot зависал/дёргался экран и нельзя было вращать камеру пальцем: (1) возвращён изолированный виртуальный слот TB.TOUCH_ID = 9 (вместо 1, который совпадал с реальным пальцем поворота камеры!); (2) на сенсорных устройствах (UIS.TouchEnabled) полностью отключены SendMouseMoveEvent / SendMouseButtonEvent в Auto и Hybrid (они переключали движок в режим мыши и ломали свайп камеры); (3) на пустом 3D-экране / полноэкранной зоне на телефоне приоритет №1 — бесконтактный Tool:Activate() и firesignal, а при фоллбэке на Touch используется ультра-короткий безопасный импульс (TB.touchOnWorld, <= 0.025s), чтобы Roblox CameraModule не захватывал виртуальное касание как палец камеры; (4) на UI-кнопках и сенсорных панелях приоритет №1 — бесконтактный firesignal, затем изолированный Touch(id=9) строго внутрь кнопки (gameProcessedEvent = true -> камера 100% свободна).
-- v4.7.45: UNIVERSAL TRIGGERBOT SURFACES + ALL-MODEL RIG ENGINE (AIM & ESP/WH) — (1) Круг Triggerbot на всех типах поверхностей (IgnoreGuiInset/TB.toRawPoint, 13-точечный поиск PlayerGui+CoreGui, 3-уровневый приоритет btn/panel/zone, Hybrid, диагностика 3D/SurfaceGui/UI, 12-шаговый Raycast); (2) Универсальный движок моделей RIG для Aim Assist, Triggerbot, Hitbox и ESP/WH (R6/R15/Rthro/Skinned/AnimationController/вложенные FPS-риги/боты и турели с Health/папки сущностей/17 тегов/кастомные модели игроков).
-- v4.7.44: FULL AUDIT & SILKY ANIMATION ENGINE — (1) Стабильность и аудит: движок твинов теперь отменяет конфликтующие активные твины по свойствам (нет дрожания/залипания при быстрых кликах/hover/смене вкладок) и защищён от уничтоженных объектов; исправлено деление на ноль (NaN) в drag() при нулевом размере виджета; защищён getPing() через pcall; исправлена утечка addNpc() после stop() (проверка alive в task.defer); защищены dragMoves/dragEnds и stop() от двойного вызова/ошибок/зависших ссылок; синхронизирован бейдж TB в шапке, aim.refresh(), fullReset() и updateSpace() (TB.release/updateHoldBtn/refreshUI/IRTERCore TriggerMode); защищён keyScreen от отсутствия OnScreenKeyboardPosition. (2) Новый шелковистый движок анимаций (100% уважает CFG.Anim): Quint/Back кривые (snap/ui/smooth/pop/spring/exit), живой stretch-морфинг бегунка makeSwitch, тактильный scale-отклик кнопок и пилюль cycleCard, подсветка и расширение бегунка sliderCard при перетаскивании, плавный maximize/restore и сброс размера окна, мягкое открытие/закрытие окна с пружинным pop пилюли openBtn, анимированные полоски вкладок и выезд заголовка страницы, слайд-ин тостов с таймер-полоской и мягким исчезновением, плавные модалки helpUI (справка и подтверждение), плавное сворачивание/разворачивание Keybinds и улучшенная анимация экрана ключа.
-- v4.7.43: TRIGGERBOT PRO SUITE — ПОЛНЫЙ НАБОР НОВЫХ ФУНКЦИЙ ТРИГГЕРБОТА: (1) Ритм и режимы стрельбы: добавлен режим Burst (очереди по 2–6 выстрелов с настраиваемой паузой TbBurstGap), пауза после выстрела/очереди (TbCooldown 0…1500 мс) и рандомизация задержки/удержания Humanize / Jitter (±0…120 мс); (2) Фильтры точности: фильтр зон попадания Trigger hitbox (Any / Head / HeadTorso), отдельная макс. дистанция триггера (TbMaxDist), режимы Only while Aim locked, Only on Target Lock, Only while ADS и проверка упреждения цели (Lead check); (3) Удобство круга и диагностика: живой определитель поверхности под кругом в статусе и Test fire signal + счётчик выстрелов/сек (SPS), авто-поиск и привязка к кнопке выстрела Auto-snap to Fire button, 3 сохраняемых слота позиции/размера круга (Slot 1/2/3), режим привязки круга к прицелу (Follow crosshair) и режим удержания Hold-to-trigger (клавиша E/Q/F/Alt/Shift/RMB + мобильная перетаскиваемая кнопка HOLD TB); (4) Безопасность и пресеты: авто-пауза при перезарядке/пустом магазине Tool (Pause on reload), визуальная вспышка круга при выстреле (Hit flash) и быстрые пресеты оружия (Sniper / Rifle / Shotgun / Pistol / Custom).
-- v4.7.42: ИСПРАВЛЕН НЕВИДИМЫЙ КРУГ FOV + УНИВЕРСАЛЬНАЯ РАБОТА КРУГА ТРИГГЕРБОТА НА ВСЕХ ПОВЕРХНОСТЯХ: (1) FOV круг: drawOverlay() теперь синхронизирует видимость, позицию, радиус и экран в IRTERCore:UpdateState(...) и вызывает IRTERCore:Render(dt) без задержки кадра, а при неготовом экране (not updateSpace()) скрывает состояние в IRTERCore — круг FOV снова гарантированно виден во всех 3 режимах (TopOverlay / InGameUI / InWorld3D); (2) Триггербот на всех поверхностях: добавлен точный расчёт центра круга TB.getPadCenter() (по реальному AbsolutePosition/AbsoluteSize), 9-точечный поиск целей под кругом с проверкой с/без GuiInset, поддержкой не только GuiButton, но и активных Frame/ImageLabel сенсорных панелей и отсечением полноэкранных прозрачных перекрытий; TB.sendGui() поддерживает MouseButton1Down/Up и InputBegan/InputEnded без двойного срабатывания и корректно проваливается к VirtualInputManager (Touch/Mouse по найденной точке поверхности) и Tool; TB.detectTarget() расширен до 8 шагов, пропускает полупрозрачные неколлизионные поверхности/аксессуары/трупы и учитывает выключенный WallCheck; в InWorld3D круги FOV и триггера с якорем Character смещаются чуть перед персонажем к камере, чтобы не перекрываться собственным торсом.
-- v4.7.41: КАЧЕСТВО МЕНЮ И КНОПОК + ПОЛНЫЙ АУДИТ СТАБИЛЬНОСТИ: (1) Кнопки и интерфейс: исправлен критический баг button() с неопределёнными TWEEN/spring/isPulsing (теперь объявлены в GLB.TWEEN / GLB.spring / GLB.isPulsing — пружинный отклик работает без ошибок на каждой кнопке), исправлен баг hoverable (уважает пользовательскую прозрачность контура btnStrokeT), обычные и danger-кнопки получили полноценный hover/press фон и подсветку, primary-кнопки и шапка — мягкий световой градиент и верхнюю акцентную линию, Skin.iconButton (Min/Max/Close) — фоновый ховер (красный для Close) и пружинный отклик, Skin.field — акцентную обводку при фокусе, makeSwitch — тонкий контур дорожки, toggleCard — левый индикатор активности ON, Keybinds — точные бейджи TOP/UI/3D для режимов круга; (2) Стабильность и функциональность: исправлен баг fullReset() (сохраняется маркер AIMCFG.Rpx = true и сбрасываются TB/IRTERCore/KB/UIPlus), TB.findButtonAt() исключает все 4 ScreenGui из IRTERCore, панель настройки круга TB.bar поднимается поверх круга в режиме перетаскивания, TB.testSignal() защищён проверкой alive и показывает канал в UIPlus.toast, добавлены nil-проверки Team.TeamColor.
-- v4.7.40: IRTERCore ДЛЯ КРУГА ТРИГГЕРБОТА (TopOverlay / InGameUI / InWorld3D): контроллер IRTERCore теперь управляет не только FOV-кругом, но и кругом выстрела триггербота (TB.pad) в одном цикле RunService.RenderStepped без дубликатов и наложений. Добавлены методы IRTERCore:SetTriggerMode(mode), IRTERCore:GetTriggerMode(), IRTERCore:CycleTriggerMode(), IRTERCore:SetTriggerDisplayOrder(order), IRTERCore:SetTriggerWorldAnchor(anchor), IRTERCore:SetTriggerWorldPoint(pos), IRTERCore:SetAllModes(mode), а в Aim → TRIGGERBOT — FIRE CIRCLE вынесены настройки: Trigger display mode (TopOverlay / InGameUI / InWorld3D), Trigger UI order (-100…200), Trigger 3D anchor (Character / Camera / WorldPoint), Trigger 3D dist (st), Trigger 3D scale, кнопка Pin trigger 3D circle и строка статуса слоя; в Keybinds добавлен быстрый переключатель Trigger Mode.
-- v4.7.39: УЛУЧШЕНИЕ ИНТЕРФЕЙСА (UIPlus): (1) интерактивные бейджи быстрого переключения ESP / AIM / TB прямо в шапке окна (включение в одно касание с зелёным индикатором C.On и подсветкой рамки, без наложения даже при минимальной ширине 440 px); (2) система плавных всплывающих уведомлений UIPlus.toast (показывает смену режима IRTERCore, быстрые переключения из шапки и панели KEYBINDS, не перехватывая клики); (3) кнопка мгновенной очистки «×» внутри строки поиска (удобно на телефоне); (4) боковая панель с акцентной левой полосой активной вкладки и зелёными индикаторами активных разделов (ESP / Aim / FOV / Hitbox); (5) живая статусная точка на свёрнутой кнопке-логотипе, разделитель и сводка активных модулей в шапке страницы; (6) тактильный отклик ползунков (подсвечиваемая пилюля значения + увеличение бегунка при перетаскивании) и тонкие контуры у пилюль cycleCard.
-- v4.7.38: КОМПЛЕКСНОЕ УЛУЧШЕНИЕ СТАБИЛЬНОСТИ И ФУНКЦИОНАЛЬНОСТИ ВСЕХ МОДУЛЕЙ: (1) ESP: исправлен расчёт высоты маркера далёкой цели (раньше b.Y - a.Y уходил в минус и рамка сжималась до 3 px), убрана утечка слотов Highlight при выходе/респавне игрока (полная зачистка esp в untrack и авто-очистка покинувших Workspace моделей в frame), самовосстановление o.root/o.hum, O(1)-раскраска нового персонажа в dohl и повторная проверка друзей через 20 с при сетевом сбое IsFriendsWith; (2) Aim Assist: 3-шаговый пробивной WallCheck (NX.rayVisible + IgnoreWater = true — пропускает невидимые неколлизионные барьеры, аксессуары и трупы, не пробивает стены), сброс цели при смерти игрока, защита камеры от NaN/Inf и очистка rayParams на CharacterRemoving; (3) RCS: истечение импульсов rcsPulses прямо в rcsStep и авто-сброс rcsCorr/rcsRef — отдача больше не «залипает» после последнего выстрела; (4) Hitbox ESP: мгновенное затухание при смерти цели; (5) Keybinds + IRTERCore: добавлена 13-я функция «Circle Mode» для смены режима круга (TopOverlay / InGameUI / InWorld3D) в одно касание или клавишей, плюс чистая выгрузка _G.IRTERCore и отмена отложенного сохранения после stop().
-- v4.7.37: IRTERCore — РЕЖИМЫ ОТОБРАЖЕНИЯ КРУГА: добавлен модульный контроллер IRTERCore (и _G.IRTERCore) с методом IRTERCore:SetMode(mode) и циклом RunService.RenderStepped для чистого переключения круга без наложений и дубликатов между 3 режимами: (1) TopOverlay — поверх всех интерфейсов (ScreenGui с DisplayOrder = 2147483647 и IgnoreGuiInset = true); (2) InGameUI — внутри игрового интерфейса с управляемым DisplayOrder (-100…200, над или под игровыми кнопками); (3) InWorld3D — в 3D-пространстве Workspace (Part + двусторонний SurfaceGui с AlwaysOnTop = false, перекрывается стенами и объектами игры, привязка к Character / Camera / WorldPoint). Настройки вынесены в вкладку FOV → DISPLAY MODE (IRTERCORE).
-- v4.7.36: МАКСИМАЛЬНАЯ СТАБИЛЬНОСТЬ ТРИГГЕРБОТА: (1) многопроходный Raycast (до 4 шагов, пропускает прозрачные невидимые части, аксессуары и трупы, не стреляет сквозь стены) + проверка всех основных частей тела (Head/UpperTorso/LowerTorso/Torso/HumanoidRootPart) в допуске TbRadius; (2) умный поиск кнопки под кругом (проверка всей цепочки Visible/ScreenGui.Enabled, поиск родительского GuiButton у вложенных иконок, 5 точек внутри круга, проверка getconnections чтобы Auto не «проваливался» в пустой сигнал, плюс фоллбэк mouse1press/mouse1release); (3) защита от залипания выстрела (мгновенное отпускание при смерти/исчезновении цели, респавне, фокусе текстового поля/чата, потере окна и таймауте) + анти-дребезг 45 мс только по живой цели; (4) переключатели Require weapon (Tool) и Skip ForceField, кнопка «Test fire signal», индикатор LOCK на круге и строка статуса.
-- v4.7.35: ИЗМЕНЕНИЕ РАЗМЕРА МЕНЮ KEYBINDS: добавлена возможность менять размер плавающей панели KEYBINDS двумя способами — (1) перетаскиванием угловой ручки в правом нижнем углу самой панели (меняет ширину 130…340 px и высоту 60…460 px в реальном времени; двойное касание ручки возвращает размер по умолчанию и автовысоту); (2) ползунками в Aim → KEYBINDS — БЫСТРЫЙ ДОСТУП: Keybinds scale (65…160%), Keybinds width (130…340 px) и Keybinds height (Auto / 60…460 px), плюс сброс позиции и размера. Все размеры сохраняются в настройках.
-- v4.7.34: ЗАЩИТА ИНИЦИАЛИЗАЦИИ AIM + FOV И ИСПРАВЛЕНИЕ ЦВЕТОВ TRIGGERBOT: (1) исправлены оставшиеся несуществующие ключи палитры C.Bg/C.Bdr в панели настройки триггербота TB.init (теперь C.Win/C.Line); (2) циклы Aim (EnkaisyAimAssist) и RCS (EnkaisyRCS) привязываются ДО инициализации дополнительных панелей Triggerbot и Keybinds; (3) TB.buildUI, KB.buildUI, TB.init, KB.init и их перерисовка/выгрузка изолированы в pcall с предупреждением в консоль — любая ошибка в Triggerbot или Keybinds больше никогда не сможет остановить Aim или скрыть круг FOV.
-- v4.7.33: KEYBINDS: НАСТРАИВАЕМЫЙ СПИСОК ФУНКЦИЙ + ИСПРАВЛЕНО НАЖАТИЕ: (1) исправлен баг с несуществующими ключами палитры C.Bg/C.Bdr (теперь C.Win/C.Line), из-за которого панель KEYBINDS падала при отрисовке и нажатии; (2) панель вынесена в отдельный верхний ScreenGui (DisplayOrder = 101) и использует надёжный обработчик касаний/кликов (InputBegan/InputEnded + Activated с защитой от двойного срабатывания), поэтому каждая функция в панели включается/выключается одним нажатием; (3) теперь можно добавлять и убирать любые из 12 функций (Aim, Trigger, ESP, RCS, Instant Aim, Target Lock, FOV Circle, Hitbox, Head Hitbox, Hitbox ESP, Tracers, Skeleton) как прямо на плавающей панели (кнопка «+» в шапке), так и в Aim → KEYBINDS — БЫСТРЫЙ ДОСТУП, с сохранением списка и клавиш.
-- v4.7.32: ИСПРАВЛЕН TRIGGERBOT (не стреляет по мёртвым/пропавшим целям) + KEYBINDS МЕНЮ: (1) в RIG.alive добавлена проверка Workspace, состояния HumanoidStateType.Dead, NaN и атрибутов Dead/IsDead; TB.release отпускает ровно тот же канал, что и нажимал (activeChannel), больше не шлёт лишний Click/Activated при отпускании и мгновенно прекращает стрельбу, если цель убита, пропала или умер сам игрок; (2) добавлена плавающая перетаскиваемая панель KEYBINDS (Aim → KEYBINDS — БЫСТРЫЙ ДОСТУП) для быстрого включения Aim, Trigger, ESP и RCS одним касанием или горячей клавишей на клавиатуре.
-- v4.7.31: TRIGGERBOT (КРУГ ВЫСТРЕЛА): новый триггербот в Aim → TRIGGERBOT — FIRE CIRCLE. Создаёт настраиваемый круг на экране (перемещение пальцем/мышью поверх кнопки выстрела и изменение размера 24…220 px прямо на экране или ползунком). Когда цель попадает в прицел (прямой луч + допуск в пикселях, с учётом Team check / Wall check / Ignore friends), триггербот посылает сигнал нажатия в этот круг (Auto: кнопка под кругом / Touch / Mouse / Tool; режимы Hold и Tap, задержка и удержание в мс).
-- v4.7.30: ESP FRIENDS + AIM FRIENDS: прямо в ESP → Friends добавлен выбор цвета друзей (6 быстрых пресетов + палитра HSV/HEX, синхронизировано с Color → PALETTE → Friend, цвет друзей не перебивается радугой/HP), а в Targets → WHO TO TARGET добавлен переключатель Ignore friends (Aim) — наводка, Target Lock и Hitbox ESP игнорируют друзей из Roblox (проверка друзей работает даже при ESP Friends = Off).
-- v4.7.29: КОМПАКТНЫЕ КНОПКИ В ПАПКАХ: карточки-строки стали ниже — 46 px вместо 56 (текст занимал 45 px, остальное было воздухом), подпись и пояснение подтянуты друг к другу, зазор 4 px, переключатель 40×22 → 36×20, «пилюля» значения 24 → 22. По замеру: страница Aim короче на 16 % (1296 → 1086 px), при этом ни одна строка не выходит за карточку, зона касания ползунка осталась 24 px. Плотность Compact / Normal / Airy в Appearance работает как раньше.
-- v4.7.28: ПАМЯТЬ НАСТРОЕК: файл сохранялся, но при разборе отбрасывался почти весь сейв — таблица «какие ключи читать» хранила true вместо значений по умолчанию, поэтому сравнение типов (number против boolean) не совпадало никогда, а проверка «if aimed[k]» выбрасывала всё, что по умолчанию выключено (Aim, Hitbox, RCS). Теперь настройки наводки и вид (Appearance) читаются полностью; старые сейвы радиусов в процентах переводятся по отметке формата. Запись идёт по действию (общая точка на отпускание пальца, конец перетаскивания ползунка), а не только при сворачивании окна; запись в кадровом цикле убрана; если файл не пишется, в HUD видно причину.
-- v4.7.29: КОМПАКТНЫЕ КНОПКИ В ПАПКАХ. Карточка-строка была 56 px, из них текст занимал 45,
--          а остальное — воздух: подпись стояла на 8 px, пояснение на 29 px. Теперь высота 46 px,
--          подпись на 5 px (кегль 12), пояснение на 23 px (кегль 11), зазор 4 px, переключатель
--          36×20, «пилюля» значения 22 px. Страница Aim стала короче на 16 % (1296 → 1086 px),
--          строки не обрезаются; плотность Compact / Normal / Airy в Appearance по-прежнему работает.
-- v4.7.28: ПАМЯТЬ НАСТРОЕК. Файл сохранялся, но при разборе отбрасывались почти все значения:
--          таблица «какие ключи читать» хранила true вместо значений по умолчанию, поэтому
--          сравнение типов (number против boolean) никогда не совпадало, а проверка «if aimed[k]»
--          дополнительно выбрасывала всё, что по умолчанию выключено (Aim, Hitbox, RCS). Теперь
--          значения наводки и вид (Appearance) читаются полностью; проценты старых сейвов радиусов
--          переводятся по отметке формата (нет отметки или Rpx = false). Сохранение в кадре убрано:
--          пишем при изменении, сворачивании, «Выгрузить» и stop(), и сообщаем, если запись не удалась.
-- v4.7.27: БОЛЬШЕ НАСТРОЕК APPEARANCE (без поломок): размер подписей (0.85-1.25x), плотность списков (Compact/Normal/Airy), яркость панели папок, приглушение неактивных папок, позиция и цвет строки диагностики (HUD: Auto/Accent/Custom). Все настройки применяются к уже созданным элементам через одну перерисовку; ни одно значение не пишется полем на объекте Roblox. Эмулятор стал честнее: настоящий Color3:Lerp, правильные typeof(Color3) и fromHSV — раньше такие ошибки прятались
-- v4.7.26: ОТКАТ К 4.7.18 по просьбе игрока: возвращена сборка до настроек оформления. Папки Aim / Targets / FOV снова полные (эмулятор: Targets 11, Aim 1, FOV 34, Hitbox 32 карточек), сохранение пишется и читается внутри сессии. Тесты, которые стерегли настройки 4.7.19-4.7.25, пропускаются с явной причиной, а инварианты раскладки продолжают проверяться
-- v4.7.18: ИСПРАВЛЕНО сохранение: при каждом запуске ESP принудительно включался, Aim выключался, и сохранённые настройки затирались. Запись теперь не зависит от ESP, есть статус save в HUD
-- v4.7.17: FOV теперь в пикселях, а не в процентах экрана: радиус круга и область выбора цели 5–360 px, то же для радиуса удержания и Dynamic FOV. Старые сейвы переводятся автоматически
-- v4.7.16: FPS unlock снимает лимит клиента по-настоящему: сеттер частоты + FFlag планировщика + настройки игры, «Max» как большое число, честный статус («нет доступа» вместо ложного «включено»), возврат лимита при выгрузке. Убран мёртвый код: CIRCLE_COLORS
-- v4.7.15: Instant aim: угол мгновенного доворота теперь выбирается ползунком (1–180°, по умолчанию 30°). Дальше угла — обычный плавный доворот, камера не щёлкает через пол-экрана
-- v4.7.14: Instant aim — цель в FOV, прицел сразу на ней: без плавного доворота и без перелёта; Скорость и плавность гаснут, Sticker держит.
-- v4.7.13: наводка разделена на три независимых параметра, старые Smoothness и Sticky переезжают сами.
--         Speed — базовая скорость доворота (градусы/с); Smoothness — мягкость кривой, скорость
--         доворота плавно догоняет нужную (нет рывков); Sticker — сила удержания цели: мёртвая зона,
--         сопротивление ручному уводу и порог смены цели. Порядок в меню: Aim speed → Aim smoothness → Sticker.
-- v4.7.12: аудит всех функций. RCS: выстрел уходил по ПРОШЛОМУ прицелу (луч брался из rcsRef),
--         «без отдачи» держалось один кадр (поправка считалась накопительно), импульсы отдачи
--         копились с каждым выстрелом, возврат мог тянуть камеру назад через всю наводку —
--         теперь возвращается ровно снятая отдача и только пока игрок не доворачивает сам.
--         Анимация цели больше не гаснет при RCS strength = 0%. ESP: при респавне снимается
--         подсветка старого персонажа (она висела на трупе и занимала слот Highlight).
--         Color: выключатели Friendly / Enemy / NPC Color теперь реально работают (были мёртвыми).
--         Убраны мёртвые настройки и код: CircleColor, hitboxTarget (от удалённого триггербота).
--         Сохранение настроек на сборках, где writefile ждёт полный путь.
-- v4.7.11: база 4.2 + RCS (4.3) + поиск (4.7.1) + палитра HEX/RGB (4.7.1).
--         Наводка — ровно формула 4.2: упреждение скорость × задержка (до 50 студов, без множителя
--         и без ограничения долей дистанции), доворот angle × alpha, предел 900°/с, мёртвая зона 0.08°.
--         Убраны целиком: Silent aim (и Select radius), триггербот (Trigger delay / Trigger tolerance)
--         и проверки CHECKS в Targets (Invuln / Flash / Smoke). Папки Trigger больше нет: Multipoint
--         с его частями тела переехал в папку Aim. Наводка, ESP, RCS, Hitbox, FOV, цвета и поиск — как были.
--         ИСПРАВЛЕНО «подсвечивает не всех»: у Roblox лимит 31 Highlight на клиенте, и выключенный
--         (Enabled = false) тоже занимает слот. Теперь экземпляр живёт только у видимой цели и
--         удаляется, когда цель скрыта (Limit nearest / MaxDist / HideDead / Hl OFF). Highlight
--         создаётся сразу с нужными цветом и прозрачностью, а не «пустым» кадром.
--         На ДАЛЬНИХ дистанциях подсветка и хитбоксы физически занимают пиксели и пропадают:
--         добавлен маркер далёкой цели (ESP → Far marker / Marker from) и минимальный размер
--         рамок хитбокса на экране, толщина линий больше не схлопывается в ноль.
--
-- УСТАНОВКА: один обычный Script в ServerScriptService (RunContext не трогать).
-- Скрипт создаёт клиентскую копию в PlayerScripts каждого игрока.
--
-- ОРУЖИЕ: любой Tool с атрибутом Damage (number). Необязательно: Range (500), Cooldown (0.15).
-- NPC для Aim: любые модели с Humanoid (их находит ESP) или с тегом AimTarget.
-- КЛЮЧ ДОСТУПА: проверяется в клиенте по хешу (KEY_HASH), сервер ключ не знает и не проверяет.
-- Сменить ключ: пересчитать djb2(ключ без пробелов) и подставить число в KEY_HASH (клиентская часть).
--
-- Интерфейс: только Android / сенсорное управление. Вид (тема, акцент, прозрачность, масштаб) — папка Appearance.
-- Окно: − свернуть в логотип, □ развернуть / вернуть размер, × открыть подтверждение выгрузки.
-- Оформление как на референсе: Appearance → Reset appearance (игровые настройки не сбрасываются).
-- Полный сброс: Appearance → RESET → «Полный сброс — выключить всё». Сначала окно подтверждения,
-- после подтверждения ВСЕ настройки выключаются (все переключатели OFF), цвета и оформление — заводские.
-- Управление: меню Enkaisy (кнопка-логотип), папка Aim, плавающая кнопка AIM, папка FOV для круга.
-- Multipoint и его части тела: папка Aim; модели целей и фильтр NPC: папка Targets; Hitbox: папка Hitbox.
-- Атрибуты Tool: BulletSpeed, BulletGravity.
--
-- ПАПКИ (порядок = порядок настройки): ESP → Targets → Aim → FOV → Hitbox → Color → Players → Performance → Appearance.
-- Правило раскладки: одна папка = одна задача, похожие настройки стоят рядом (Speed + Smoothness + Sticker, Multipoint + части тела,
-- Hitbox + размеры и Hitbox ESP, Dynamic FOV + размер круга). Пояснения — серым текстом прямо под разделом.

-- Target Lock: раздел TARGET LOCK в Aim, кнопка Switch locked target = сменить цель. Лишних разделов у Aim больше нет:гла — на сервере, SILENT_MAX_ANGLE).
-- Aim-координаты: ТОЧКА НАВЕДЕНИЯ (логика, раздел AIM POINT) и КРУГ FOV (визуал, папка FOV) — независимые значения в долях экрана; радиусы — % короткой стороны экрана.
-- Aim: "Edit aim point" (точка наведения), FOV: "Edit circle position" (круг), "Check coordinates" (проверка на устройстве, раздел DIAGNOSTICS).


-- v4.3: Ключ доступа снова проверяется в клиенте по хешу (KEY_HASH), серверной авторизации нет.
--       Кулдаун выстрела — на каждое оружие отдельно (смена пушки больше не съедает выстрел).
--       Head hitbox: размер головы берётся из Head hitbox size (0 = как тело), раньше всегда был max(тело, голова).
--       ESP update rate теперь реально ограничивает частоту (в т.ч. 60 Гц на 120-Гц экране).
--       RCS (Recoil Control System) в папке Aim: возврат камеры к прицелу после отдачи, сила 0–100%,
--       плавность и режим «без отдачи» (отдача не отрисовывается). Пуля летит по прицелу ДО отдачи.
--       Настройки видны всегда, но гаснут, пока RCS выключен.
--       Поиск: запрос ищется по словам (порядок не важен), папки без совпадений скрываются;
--       клик по папке прокручивает страницу к ближайшей настройке, дальше — стрелки ▲▼ справа от страницы.
-- v4.2: Aim: исправлен Sticky (раньше не работал — цель обнулялась перед выбором), сглаживание упреждения (меньше дрожи), мёртвая зона и лимит скорости поворота камеры.
-- v4.0: Dynamic FOV (вкладка FOV): радиус круга и выбора цели зависит от дистанции (Linear / Smooth, мин/макс, дистанции, плавность, текущий радиус).
--       Target Animation (вкладка FOV): индикатор цели - появление, переключение, захват, потеря; стили Ring / Square / Dot, скорость, Preview.
--       Hitbox Visual (вкладка Aim, раздел HITBOX VISUAL): Hitbox ESP, цвета тела / головы / обводки / захваченной цели, прозрачность, заливка, толщина обводки,
--       показ головы / тела, только цель / все цели, лимит дистанции, пресеты Minimal / Clean / Neon / Filled / Outline Only. ТОЛЬКО ВИД: размеры хитбоксов и попадания не затрагиваются.
--       Body Part Priority (вкладка Aim): 8 частей тела, очередь, вкл/выкл, основная часть, автопереход к следующей доступной и возврат к основной.
--       Старая настройка Target part теперь = первая включённая часть очереди (TargetPart синхронизируется сам).
-- v3.4: (триггербот из этой версии удалён в 4.7.9)
--       Hitbox и Head hitbox (вкладка Aim): включение и размер в студах, показ боксов; сервер ограничивает размер (HITBOX_MAX_BODY / HITBOX_MAX_HEAD).
--       Фон-картинка из Appearance теперь применяется и к окну ключа.
-- v3.3: триггер (стреляет и при движущейся цели + наводке), Adv predict (без ложного упреждения на время полёта), стекло карточек над фоном-картинкой.
-- v3.2: переписан предикт (скорость по позиции, трекер ускорения), триггер (допуск, Activate-режим, статусы), фон-картинка в Appearance.
-- v3.1: окно меню растягивается за правый нижний угол (значок из точек). Двойное касание угла — вернуть размер.
-- Размер, положение окна и последняя вкладка сохраняются; карточки переходят во вторую колонку только в широком окне.
local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local GLB = {} -- общие константы и ссылки: вынесены в таблицу, иначе лимит Lua на локали
GLB.BUILD = "4.7.70" -- версия сборки: показывается в меню и на экране ключа
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local REMOTE_NAME = "EnkaisyAimFire"
local CLIENT_NAME = "EnkaisyAimClient"

-- ===== Виртуальные хитбоксы (Hitbox / Head hitbox): общий код клиента и сервера =====
-- Хитбокс = каждая часть тела цели, раздутая на N студов во все стороны (у головы — свой размер).
-- Настоящие парты не меняются: расширенные боксы проверяются математически (луч против повёрнутого бокса).
-- Сервер сам решает, сколько разрешить (HITBOX_MAX_BODY / HITBOX_MAX_HEAD в серверной части).
local HB_BODY_MAX, HB_HEAD_MAX = 6, 4 -- верхние границы ползунков, студы
local function hbSlab(o, d, h, t0, t1)
	if math.abs(d) < 1e-8 then
		if o < -h or o > h then return nil end
		return t0, t1
	end
	local a, b = (-h - o) / d, (h - o) / d
	if a > b then a, b = b, a end
	if a > t0 then t0 = a end
	if b < t1 then t1 = b end
	if t0 > t1 then return nil end
	return t0, t1
end
-- dir — единичный вектор; возвращает расстояние входа в бокс (0, если origin внутри) или nil
local function rayBox(origin, dir, maxDist, cf, size, pad)
	local o, d = cf:PointToObjectSpace(origin), cf:VectorToObjectSpace(dir)
	local t0, t1 = hbSlab(o.X, d.X, size.X / 2 + pad, 0, maxDist)
	if not t0 then return nil end
	t0, t1 = hbSlab(o.Y, d.Y, size.Y / 2 + pad, t0, t1)
	if not t0 then return nil end
	t0, t1 = hbSlab(o.Z, d.Z, size.Z / 2 + pad, t0, t1)
	return t0
end
-- ближайшее пересечение луча с расширенными хитбоксами модели: расстояние и часть тела
-- Голова получает СВОЙ размер (Head hitbox size). Если Head hitbox выключен (0), голова
-- расширяется как тело — иначе обычный Hitbox перестал бы работать по голове.
local HB_HEAD_NAMES = {
	Head = true, head = true, Skull = true, Face = true, Helmet = true, Visor = true,
	HeadHitbox = true, HeadBox = true, HeadCollider = true, Crit = true, CritSpot = true,
	WeakPoint = true, WeakSpot = true, Eye = true, Eyes = true, Brain = true, Turret = true, Cockpit = true,
}
local function rayModelHitbox(origin, dir, maxDist, model, bodyPad, headPad)
	local bestT, bestPart
	local function checkPart(p)
		if not p:IsA("BasePart") or p.Name == "HumanoidRootPart" then return end
		if p:FindFirstAncestorOfClass("Accessory") or p:FindFirstAncestorOfClass("Tool") then return end
		local pad = bodyPad
		if HB_HEAD_NAMES[p.Name] then pad = headPad > 0 and headPad or bodyPad end
		if pad > 0 then
			local t = rayBox(origin, dir, bestT or maxDist, p.CFrame, p.Size, pad)
			if t and (not bestT or t < bestT) then bestT, bestPart = t, p end
		end
	end
	for _, ch in model:GetChildren() do
		if ch:IsA("BasePart") then
			checkPart(ch)
		elseif ch:IsA("Model") or ch:IsA("Folder") then
			if not ch:IsA("Accessory") and not ch:IsA("Tool") then
				for _, sub in ch:GetChildren() do
					if sub:IsA("BasePart") then checkPart(sub) end
				end
			end
		end
	end
	return bestT, bestPart
end
-- модель с Humanoid, к которой относится инстанс (поднимаемся по родителям, в т.ч. из вложенных Model: броня, оружие)
local function humanoidModel(inst)
	local m = inst
	while m do
		if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then return m end
		m = m.Parent
	end
	return nil
end

-- ===== Ключ доступа (проверка в клиенте по хешу) =====
-- В файле лежит только хеш ключа, самого ключа нет. Сравнение — djb2 от введённого текста без пробелов.
local KEY_HASH = 200016687 -- djb2(ключ без пробелов); сменить ключ = пересчитать это число
local function hashKey(s)
	local h = 5381
	for i = 1, #s do h = (h * 33 + s:byte(i)) % 4294967296 end
	return h
end

----------------------------------------------------------------
-- СЕРВЕРНАЯ ЧАСТЬ
----------------------------------------------------------------
if RS:IsServer() then
    local CS = game:GetService("CollectionService")
    local DEFAULT_RANGE = 500
    local DEFAULT_COOLDOWN = 0.15
    local MAX_ORIGIN_OFFSET = 10 -- насколько origin может отличаться от головы
    local TEAM_DAMAGE = false    -- бить своих
    -- Silent Aim как игровая механика: клиент присылает направление "куда целился" (aimDir)
    -- и направление "куда лететь пуле" (direction). Сервер разрешает отклонение не больше этого угла.
    -- У Tool можно задать атрибут SilentAim = false, чтобы запретить механику для конкретного оружия.
    local SILENT_AIM_ALLOWED = true
    local SILENT_MAX_ANGLE = 25  -- градусов
    -- Hitbox / Head hitbox как игровая механика: клиент присылает желаемое расширение (студы), сервер режет его до лимитов.
    -- HITBOX_ALLOWED = false полностью отключает механику; у Tool атрибут Hitbox = false отключает её для конкретного оружия.
    local HITBOX_ALLOWED = true
    local HITBOX_MAX_BODY = HB_BODY_MAX -- максимум расширения тела, студов
    local HITBOX_MAX_HEAD = HB_HEAD_MAX -- максимум расширения головы, студов

    local remote = Instance.new("RemoteEvent")
    remote.Name = REMOTE_NAME
    remote:SetAttribute("SilentMaxAngle", SILENT_MAX_ANGLE) -- клиент подгоняет свой SilentFOV под этот угол
    remote:SetAttribute("HitboxMaxBody", HITBOX_ALLOWED and HITBOX_MAX_BODY or 0) -- клиент ограничивает ползунки хитбоксов
    remote:SetAttribute("HitboxMaxHead", HITBOX_ALLOWED and HITBOX_MAX_HEAD or 0)
    remote.Parent = ReplicatedStorage

    -- Client Scripts не запускаются из ReplicatedStorage: выдаём копию каждому PlayerScripts.
    local function installClient(plr)
        task.spawn(function()
            local scripts = plr:WaitForChild("PlayerScripts", 30)
            if not scripts or plr.Parent ~= Players then return end
            local old = scripts:FindFirstChild(CLIENT_NAME)
            if old then old:Destroy() end
            local copy = script:Clone()
            copy.Name = CLIENT_NAME
            copy.RunContext = Enum.RunContext.Client
            copy.Parent = scripts
        end)
    end
    Players.PlayerAdded:Connect(installClient)
    for _, plr in Players:GetPlayers() do installClient(plr) end

    -- Кулдаун считается ПО ОРУЖИЮ, а не на игрока: своё оружие = свой таймер.
    -- Слабые ключи: инструмент удалили — запись уходит сама.
    local lastShot = setmetatable({}, {__mode = "k"})

    -- NPC (модели с Humanoid, не игроки) для проверки хитбоксов
    local npcModels = setmetatable({}, { __mode = "k" })
    local function trackHumanoid(h)
        if not h:IsA("Humanoid") then return end
        local m = h.Parent
        if m and m:IsA("Model") then npcModels[m] = true end
    end
    workspace.DescendantAdded:Connect(trackHumanoid)
    task.spawn(function()
        local n = 0
        for _, d in workspace:GetDescendants() do
            trackHumanoid(d)
            n += 1
            if n % 500 == 0 then task.wait() end
        end
    end)

    -- кого проверять хитбоксами: все модели с Humanoid рядом (кроме стреляющего)
    local function candidates(shooterChar, origin, range)
        local list, seen = {}, {}
        local function add(m)
            if seen[m] or m == shooterChar or not m.Parent then return end
            seen[m] = true
            local root = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
            if root and (root.Position - origin).Magnitude > range + 40 then return end
            table.insert(list, m)
        end
        for _, p in Players:GetPlayers() do
            if p.Character then add(p.Character) end
        end
        for m in npcModels do add(m) end
        for _, m in CS:GetTagged("AimTarget") do
            if m:IsA("Model") then add(m) end
        end
        return list
    end

    -- ближайший расширенный хитбокс на отрезке a -> a + dir * maxDist; хитбокс не должен "торчать" сквозь стену
    local function sweepHitboxes(list, a, dir, maxDist, bodyPad, headPad, params)
        local bestM, bestT, bestP, lim = nil, nil, nil, maxDist
        for _, m in list do
            local hum = m:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local t, part = rayModelHitbox(a, dir, lim, m, bodyPad, headPad)
                if t then bestM, bestT, bestP, lim = m, t, part, t end
            end
        end
        if not bestM then return nil end
        local p = a + dir * bestT
        local toPart = bestP.Position - p
        if toPart.Magnitude > 0.05 then
            local back = workspace:Raycast(p, toPart, params)
            if back and not back.Instance:IsDescendantOf(bestM) then return nil end
        end
        return bestM
    end

    -- обработка выстрела; возвращает короткий код результата (клиент показывает его в HUD)
    local function handleShot(plr, tool, origin, direction, aimDir, hbB, hbH)
        -- 1. Типы данных
        if typeof(tool) ~= "Instance" or not tool:IsA("Tool") then return "bad data" end
        if typeof(origin) ~= "Vector3" or typeof(direction) ~= "Vector3" then return "bad data" end
        if typeof(aimDir) ~= "Vector3" then return "bad data" end

        -- 2. Игрок жив и держит это оружие
        local character = plr.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local head = character and character:FindFirstChild("Head")

        if not humanoid or humanoid.Health <= 0 or not head then return "dead" end
        if tool.Parent ~= character then return "tool not equipped" end

        -- 3. Параметры оружия из атрибутов
        local damage = tool:GetAttribute("Damage")
        if type(damage) ~= "number" then return "no Damage attr" end

        if damage ~= damage or damage == math.huge or damage <= 0 then return "bad Damage attr" end
        local range = tool:GetAttribute("Range")
        if type(range) ~= "number" or range ~= range or range <= 0 or range == math.huge then range = DEFAULT_RANGE end
        range = math.min(range, 5000)

        local cooldown = tool:GetAttribute("Cooldown")
        if type(cooldown) ~= "number" or cooldown ~= cooldown or cooldown < 0 or cooldown == math.huge then cooldown = DEFAULT_COOLDOWN end
        cooldown = math.max(cooldown, 0.03)

        -- 4. Кулдаун (у каждого оружия свой)
        local now = os.clock()
        if now - (lastShot[tool] or 0) < cooldown * 0.9 then return "cooldown" end -- 10% допуск на джиттер сети
        lastShot[tool] = now

        -- 5. Стрелять можно только из района головы
        if not ((origin - head.Position).Magnitude <= MAX_ORIGIN_OFFSET) then return "origin too far" end
        local toO = origin - head.Position
        if toO.Magnitude > 0.1 then -- между головой и origin не должно быть стены
            local wp = RaycastParams.new()
            wp.FilterType = Enum.RaycastFilterType.Exclude
            wp.FilterDescendantsInstances = { character }
            if workspace:Raycast(head.Position, toO, wp) then return "origin behind wall" end
        end

        -- 6. Направление должно быть единичным вектором
        local m = direction.Magnitude
        if not (m > 0.9 and m < 1.1) then return "bad direction" end
        local am = aimDir.Magnitude
        if not (am > 0.9 and am < 1.1) then return "bad direction" end

        -- 6.1 Silent Aim: ограничиваем, насколько направление пули может отличаться от прицела.
        -- Если механика запрещена или угол слишком большой, пуля летит туда, куда игрок реально целился.
        local angle = math.deg(math.acos(math.clamp(direction.Unit:Dot(aimDir.Unit), -1, 1)))
        if angle > 0.5 then
            local allowed = SILENT_AIM_ALLOWED and tool:GetAttribute("SilentAim") ~= false
            if not allowed or angle > SILENT_MAX_ANGLE then
                direction = aimDir
            end
        end

        -- 6.2 Hitbox / Head hitbox: сколько студов расширения разрешено этому выстрелу
        local bodyPad, headPad = 0, 0
        if HITBOX_ALLOWED and tool:GetAttribute("Hitbox") ~= false then
            if type(hbB) == "number" and hbB > 0 then bodyPad = math.min(hbB, HITBOX_MAX_BODY) end
            if type(hbH) == "number" and hbH > 0 then headPad = math.min(hbH, HITBOX_MAX_HEAD) end
        end

        -- 7. Рейкаст на сервере
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { character }

        local dirU = direction.Unit
        local list = (bodyPad > 0 or headPad > 0) and candidates(character, origin, range) or nil
        local hitModel -- модель, пойманная расширенным хитбоксом (раньше любой стены)

        -- Баллистика: если у Tool заданы атрибуты BulletSpeed (стадов/с) и BulletGravity (стадов/с^2),
        -- пуля летит по дуге и падает. Без них это обычный мгновенный луч.
        local result
        local speed, grav = tool:GetAttribute("BulletSpeed"), tool:GetAttribute("BulletGravity")
        if type(speed) == "number" and speed >= 1 and speed < math.huge and type(grav) == "number" and grav > 0 and grav < math.huge then
            -- Ограничиваем число сегментов и не просчитываем траекторию за пределами Range.
            local tMax = math.min(range / speed, 10)
            local segments = math.clamp(math.ceil(tMax / 0.04), 1, 250)
            local step = tMax / segments
            local prev = origin
            for i = 1, segments do
                local t = i * step
                local pos = origin + dirU * speed * t - Vector3.new(0, 0.5 * grav * t * t, 0)
                local seg = pos - prev
                local segLen = seg.Magnitude
                if segLen > 1e-4 then
                    result = workspace:Raycast(prev, seg, params)
                    if list then
                        local lim = result and result.Distance or segLen
                        hitModel = sweepHitboxes(list, prev, seg / segLen, lim, bodyPad, headPad, params)
                        if hitModel then break end
                    end
                    if result then break end
                end
                prev = pos
            end
        else
            result = workspace:Raycast(origin, dirU * range, params)
            if list then
                local lim = result and result.Distance or range
                hitModel = sweepHitboxes(list, origin, dirU, lim, bodyPad, headPad, params)
            end
        end

        local model = hitModel
        if not model then
            if not result then return "miss" end
            model = humanoidModel(result.Instance)
        end
        local targetHum = model and model:FindFirstChildOfClass("Humanoid")
        if not targetHum then return "miss (wall)" end
        if targetHum.Health <= 0 then return "target dead" end
        if model:GetAttribute("Invulnerable") == true then return "invulnerable" end

        if not TEAM_DAMAGE then
            local victim = Players:GetPlayerFromCharacter(model)
            if victim and victim.Team ~= nil and victim.Team == plr.Team then
                return "team"
            end
        end

        targetHum:TakeDamage(damage)
        return hitModel and "hit (hitbox)" or "hit"
    end

    remote.OnServerEvent:Connect(function(plr, tool, origin, direction, aimDir, hbB, hbH)
        local ok, code = pcall(handleShot, plr, tool, origin, direction, aimDir, hbB, hbH)
        if not ok then
            warn("[Enkaisy] shot error: " .. tostring(code))
            code = "server error"
        end
        pcall(function() remote:FireClient(plr, code) end)
    end)

    return
end

----------------------------------------------------------------
-- КЛИЕНТСКАЯ ЧАСТЬ
----------------------------------------------------------------
if _G.TH_Stop then pcall(_G.TH_Stop) end
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")
local LP = Players.LocalPlayer
local U, S, O, V2 = UDim2.new, UDim2.fromScale, UDim2.fromOffset, Vector2.new
-- Встроенное семейство с кириллицей; используем настоящие начертания, а не обводку букв.
local GR = Font.fromEnum(Enum.Font.Roboto)
local GB, GM, XL = Font.new(GR.Family, Enum.FontWeight.Bold), Font.new(GR.Family, Enum.FontWeight.Medium), Enum.TextXAlignment.Left

local MODES = {"Players", "NPC", "Both"}
local DIST_MAX = 2000
local CFG = {
	On = true, Mode = "Players",
	Hl = true, Names = false, HP = false, Pct = false,
	TeamCheck = false, HideDead = true, Rainbow = false, Disp = false,
	Fill = 0.45, Outline = 1, NameSize = 16, NameLen = 14,
	Dist = false, HPColor = false, Limit = true, LimitN = 30, MaxDist = DIST_MAX,
	-- Далёкая цель занимает на экране пару пикселей, и Highlight физически не виден.
	-- Маркер — рамка вокруг силуэта в экранных координатах: видна на любой дистанции.
	Marker = true, MarkerFrom = 120,
	FriendMode = "Off", NpcFilter = "Off", NpcText = "", ModelNames = "", HideNative = true,
	TeamExclusions = {}, -- [Team.Name] = {Aim=true, Trigger=true, WH=true}
	AllModels = true, CustomPlayers = true,
	TeamColors = true, DistScale = true, Anim = true, ShowStats = true,
	FpsUnlock = false, FpsCap = 0, EspHz = 60,
	-- v4.1 Team Colors: включатели сторон, "всё цветом Team", трассы / скелет, имена пресетов
	TcFriend = false, TcEnemy = false, TcNPC = false, TcAll = false, Tracers = false, Skeleton = false,
	TcFP = "Blue", TcEP = "Red", TcPair = "Blue / Red",
}
local col = {
	Fill = {h = 0, s = 0.75, v = 0.92},
	Outline = {h = 0, s = 0, v = 1},
	Name = {h = 0, s = 0, v = 1},
	NPC = {h = 0.12, s = 0.85, v = 1},
	Friend = {h = 0.33, s = 0.8, v = 0.95},
	Mark = {h = 0.55, s = 0.85, v = 1},
}
-- ===== v4.1 TEAM COLORS =====
-- Цвета лежат в col (ключи TC<Side><Elem>), флаги и пресеты - в CFG: сохраняются вместе с остальными настройками.
-- Команды игроков не трогаем: только читаем LP.Team и plr.Team.
local TC = {
	Sides = {"Friend", "Enemy", "NPC"}, Elems = {"Team", "Box", "Skeleton", "Tracer"},
	Label = {Friend = "Friendly", Enemy = "Enemy", NPC = "NPC"},
	FP = {Blue = Color3.fromRGB(60, 130, 255), Green = Color3.fromRGB(70, 220, 110), Cyan = Color3.fromRGB(60, 225, 255)},
	EP = {Red = Color3.fromRGB(240, 70, 70), Orange = Color3.fromRGB(255, 150, 40)},
	Pairs = {["Blue / Red"] = {"Blue", "Red"}, ["Green / Red"] = {"Green", "Red"}, ["Cyan / Orange"] = {"Cyan", "Orange"}},
	PairOrder = {"Blue / Red", "Green / Red", "Cyan / Orange", "Custom"},
	FPOrder = {"Blue", "Green", "Cyan", "Custom"}, EPOrder = {"Red", "Orange", "Custom"},
	NpcCol = Color3.fromRGB(255, 210, 80),
}
function TC.put(side, c3) -- один цвет на все элементы стороны
	local h, s, v = c3:ToHSV()
	for _, e in TC.Elems do col["TC" .. side .. e] = {h = h, s = s, v = v} end
end
function TC.sync() -- имя пары = Custom, если Friendly / Enemy пресеты не образуют готовую пару
	CFG.TcPair = "Custom"
	for n, p in TC.Pairs do
		if p[1] == CFG.TcFP and p[2] == CFG.TcEP then CFG.TcPair = n end
	end
end
function TC.reset() -- только цвета и пресеты; включатели не трогаем
	CFG.TcFP, CFG.TcEP, CFG.TcPair = "Blue", "Red", "Blue / Red"
	TC.put("Friend", TC.FP.Blue) TC.put("Enemy", TC.EP.Red) TC.put("NPC", TC.NpcCol)
end
TC.reset()
local cur = "Fill"
local AIMCFG = {
	Enabled = false, HoldToAim = false, ShowButton = true, AutoPredict = true,
	TargetPlayers = true, TargetNPCs = false, TeamCheck = true, WallCheck = true, IgnoreFriends = false,
AimMode = "Center", AimX = 0.5, AimY = 0.5,        -- точка наведения (ЛОГИКА): режим + доли экрана 0..1
CircleFollow = true, CircleX = 0.5, CircleY = 0.5, -- круг (ВИЗУАЛ): связан с областью наведения или стоит сам по себе
ShowFOV = true, DebugHUD = true,
-- Наводка = три независимых параметра: Speed (базовая скорость), Smoothness (мягкость
-- кривой и отсутствие рывков), Sticker (сила удержания цели после захвата).
Speed = 0.16, Smoothness = 0.5, Sticker = 0.7, Prediction = 0.1, MaxDistance = 500,
-- Мгновенная наводка: цель в круге → камера сразу встаёт на неё (Speed/Smoothness не работают),
-- но строго на упреждённую точку: перелёта нет. Sticker продолжает удерживать цель.
-- InstantAimMax — предел мгновенного доворота в градусах: дальше этой ошибки доворот идёт
-- обычным плавным путём (сильная отдача/разворот не «щёлкают» камерой через пол-экрана).
InstantAim = false, InstantAimMax = 30,
-- RCS (Recoil Control System): возвращает камеру к точке прицела после отдачи и (по желанию) гасит её
Rcs = false, RcsStrength = 1, RcsSmooth = 0.35, RcsSuppress = false,
-- v4.7.31-43 Triggerbot Pro (круг выстрела): цель в прицеле -> сигнал нажатия в настраиваемый круг на экране
TbEnabled = false, TbShowPad = true, TbPadX = 0.86, TbPadY = 0.72, TbPadSize = 76,
TbDelay = 0.04, TbHold = 0.08, TbRadius = 14, TbMode = "Hold", TbSignal = "Auto",
TbNeedTool = false, TbSkipShield = true,
-- v4.7.43 Triggerbot Pro: Burst, Cooldown, Humanize/Jitter, фильтры зон/дистанции/ADS/Lock/Lead, слоты, Hold-gate, Reload pause, Hit flash, пресеты
TbBurstCount = 3, TbBurstGap = 0.06, TbCooldown = 0, TbJitter = 0,
TbHitbox = "Any", TbMaxDist = 0, TbOnlyAim = false, TbOnlyLocked = false, TbOnlyAds = false,
TbLeadCheck = false, TbPauseReload = true, TbHoldGate = false, TbHoldKey = "E",
TbHoldBtnX = 0.14, TbHoldBtnY = 0.68, TbHitFlash = true, TbFollowAim = false,
	TbPreset = "Custom", TbSlot = 1,
	TbSlot1X = 0.86, TbSlot1Y = 0.72, TbSlot1S = 76,
	TbSlot2X = 0.82, TbSlot2Y = 0.60, TbSlot2S = 84,
	TbSlot3X = 0.50, TbSlot3Y = 0.50, TbSlot3S = 64,
-- v4.7.40 IRTERCore для круга триггербота: режим отображения (TopOverlay / InGameUI / InWorld3D) и параметры слоёв/3D
TbRenderMode = "TopOverlay", TbUiOrder = 0, TbWorldAnchor = "Character", TbWorldDist = 12, TbWorldScale = 1,
	TargetPart = "Head", Priority = "Crosshair", VisFromHead = true,
TargetLock = false,
-- Радиусы областей — в ПИКСЕЛЯХ экрана: FovR — радиус круга (область выбора цели),
-- LockR — радиус удержания цели в Target Lock. Пиксели одинаковы на любом устройстве,
-- поэтому 120 px — это всегда 120 px, а не «сколько получится» от диагонали.
FovR = 120, LockR = 160,
-- Rpx: радиусы в пикселях. В сейвах до 4.7.17 радиусами были проценты, и отличить «5 px»
-- от «5 %» по значению нельзя — поэтому формат помечается явно.
Rpx = true,
	Multipoint = false, AdvPredict = false,
	LeadBias = 40, -- LeadBias: запас авто-предикта, мс
	Hitbox = false, HitboxSize = 1.5, HeadHitbox = false, HeadHitboxSize = 1.5, HitboxShow = false, -- расширение хитбоксов, студы
	MPEdges = true, MPHead = true, MPTorso = true, MPArms = false, MPLegs = false,
StepPx = 10, CircleThick = 1.5,
FovAlpha = 0.35, FovFill = true, FovFillAlpha = 0.94, FovCol = {h = 0, s = 0, v = 0.94}, FovTarget = true,
-- v4.7.37 IRTERCore: режим отображения круга (TopOverlay / InGameUI / InWorld3D) и параметры слоёв/3D
FovRenderMode = "TopOverlay", FovUiOrder = 0, FovWorldAnchor = "Character", FovWorldDist = 12, FovWorldScale = 1,
-- v4.0 Dynamic FOV: радиусы в пикселях (как FovR), дистанции в студах; DynSmooth: 0 = мгновенно, выше = плавнее
DynFov = false, DynInvert = false, DynMode = "Smooth", DynMin = 60, DynMax = 240, DynNear = 25, DynFar = 250, DynSmooth = 0.9,
-- v4.0 Target Animation
TargetAnim = true, AnimLock = true, AnimLose = true, AnimStyle = "Ring", AnimSpeed = 1,
-- v4.0 Body Part Priority: PartOrder - очередь, PartOn - включены ли части; TargetPart всегда = первая включённая
PartOrder = {"Head", "UpperTorso", "LowerTorso", "HumanoidRootPart", "LeftArm", "RightArm", "LeftLeg", "RightLeg"},
PartOn = {Head = true, UpperTorso = true, LowerTorso = true, HumanoidRootPart = true, LeftArm = true, RightArm = true, LeftLeg = true, RightLeg = true},
PartFallback = true, PartReturn = true,
-- v4.0 Hitbox Visual: ТОЛЬКО вид (HitboxShow - главный переключатель Hitbox ESP). Размеры хитбоксов (HitboxSize / HeadHitboxSize) от этих настроек не зависят
HbvBodyCol = {h = 0.4, s = 0.55, v = 0.92}, HbvHeadCol = {h = 0, s = 0.62, v = 0.95}, HbvOutCol = {h = 0, s = 0, v = 1}, HbvLockCol = {h = 0.12, s = 0.8, v = 1},
HbvOutMatch = false, HbvAlpha = 0.05, HbvFillAlpha = 0.86, HbvThick = 1.5, HbvDist = 300,
HbvShowHead = true, HbvShowBody = true, HbvOnlyTarget = false, HbvAll = true, HbvCapture = true,
}

-- ===== v4.0: общие данные Body Part Priority (нужны и загрузке настроек, и модулю Aim) =====
local V4 = {}
V4.SLOTS = {"Head", "UpperTorso", "LowerTorso", "HumanoidRootPart", "LeftArm", "RightArm", "LeftLeg", "RightLeg"}
V4.NAMES = {
	Head = "Head", UpperTorso = "Upper Torso", LowerTorso = "Lower Torso", HumanoidRootPart = "HumanoidRootPart",
	LeftArm = "Left Arm", RightArm = "Right Arm", LeftLeg = "Left Leg", RightLeg = "Right Leg",
}
-- реальные имена частей: R15 и R6 (у R6 одна часть Torso закрывает обе позиции торса)
V4.ALIAS = {
	Head = {
		"Head", "head", "Skull", "Face", "Helmet", "Visor", "HeadHitbox", "HeadBox",
		"HeadCollider", "Crit", "CritSpot", "WeakPoint", "WeakSpot", "Eye", "Eyes",
		"Brain", "Jaw", "Snout", "Beak", "Turret", "Cockpit",
	},
	UpperTorso = {
		"UpperTorso", "Torso", "Chest", "UpperChest", "Body", "Spine", "Spine2",
		"UpperBody", "Hull", "Chassis", "Core", "BodyHitbox", "Hitbox", "Center", "Main", "MainPart",
	},
	LowerTorso = {
		"LowerTorso", "Torso", "Pelvis", "Abdomen", "Stomach", "Waist", "Hips", "LowerBody", "Back", "Base",
	},
	HumanoidRootPart = {
		"HumanoidRootPart", "RootPart", "Root", "Primary", "Core", "Center", "Torso", "UpperTorso", "Body", "Main",
	},
	LeftArm = {
		"LeftUpperArm", "Left Arm", "LeftLowerArm", "LeftHand", "LArm", "LeftArm",
		"ArmL", "Arm_L", "L_Arm", "LeftWing", "LeftClaw", "LeftShoulder",
	},
	RightArm = {
		"RightUpperArm", "Right Arm", "RightLowerArm", "RightHand", "RArm", "RightArm",
		"ArmR", "Arm_R", "R_Arm", "RightWing", "RightClaw", "RightShoulder",
	},
	LeftLeg = {
		"LeftUpperLeg", "Left Leg", "LeftLowerLeg", "LeftFoot", "LLeg", "LeftLeg",
		"LegL", "Leg_L", "L_Leg", "LeftPaw", "LeftThigh",
	},
	RightLeg = {
		"RightUpperLeg", "Right Leg", "RightLowerLeg", "RightFoot", "RLeg", "RightLeg",
		"LegR", "Leg_R", "R_Leg", "RightPaw", "RightThigh",
	},
}
V4.SLOT = {}
for _, n in ipairs(V4.SLOTS) do V4.SLOT[n] = true end
-- приводит PartOrder / PartOn / TargetPart к согласованному виду (вызывается при загрузке, сбросе и любом изменении очереди).
-- fromLegacy = true: только при загрузке - старый TargetPart (до v4.0) становится первым в очереди.
function V4.normalizeParts(A, fromLegacy)
	if A.TargetPart == "Torso" then A.TargetPart = "UpperTorso" end
	local order, seen = {}, {}
	if type(A.PartOrder) == "table" then
		for _, n in ipairs(A.PartOrder) do
			if V4.SLOT[n] and not seen[n] then
				seen[n] = true
				table.insert(order, n)
			end
		end
	end
	for _, n in ipairs(V4.SLOTS) do
		if not seen[n] then table.insert(order, n) end
	end
	local src = type(A.PartOn) == "table" and A.PartOn or {}
	local on, any = {}, false
	for _, n in ipairs(V4.SLOTS) do
		on[n] = src[n] ~= false
		if on[n] then any = true end
	end
	if not any then on.Head = true end -- хотя бы одна часть всегда включена
	local tp = A.TargetPart
	if fromLegacy and V4.SLOT[tp] and on[tp] then
		local first
		for _, n in ipairs(order) do
			if on[n] then first = n; break end
		end
		if first ~= tp then
			table.remove(order, table.find(order, tp))
			table.insert(order, 1, tp)
		end
	end
	for _, n in ipairs(order) do
		if on[n] then A.TargetPart = n; break end
	end
	A.PartOrder, A.PartOn = order, on
end

-- ===== v4.0: Hitbox Visual - общие данные (пресеты и их сравнение). ТОЛЬКО вид; размеры хитбоксов здесь не задаются и не меняются =====
local HBV = {}
HBV.COLORDER = {"Body", "Head", "Outline", "Locked"}
HBV.COLKEYS = {Body = "HbvBodyCol", Head = "HbvHeadCol", Outline = "HbvOutCol", Locked = "HbvLockCol"}
HBV.PRESET_ORDER = {"Minimal", "Clean", "Neon", "Filled", "Outline Only"}
-- body / head / out = {h, s, v}; match = обводка берёт цвет заливки; alpha = общая прозрачность; fill = прозрачность заливки (1 = без заливки); thick = обводка, px
HBV.PRESETS = {
	Minimal = {body = {0.42, 0.2, 0.9}, head = {0.02, 0.4, 0.95}, out = {0, 0, 0.95}, match = true, alpha = 0.15, fill = 0.94, thick = 1},
	Clean = {body = {0.4, 0.55, 0.92}, head = {0, 0.62, 0.95}, out = {0, 0, 1}, match = false, alpha = 0.05, fill = 0.86, thick = 1.5},
	Neon = {body = {0.5, 0.85, 1}, head = {0.88, 0.85, 1}, out = {0, 0, 1}, match = true, alpha = 0, fill = 0.8, thick = 2.5},
	Filled = {body = {0.38, 0.7, 0.85}, head = {0, 0.75, 0.92}, out = {0, 0, 1}, match = true, alpha = 0.05, fill = 0.45, thick = 1},
	["Outline Only"] = {body = {0.4, 0.6, 1}, head = {0, 0.7, 1}, out = {0, 0, 1}, match = true, alpha = 0, fill = 1, thick = 2},
}
function HBV.near(a, b) return type(a) == "number" and type(b) == "number" and math.abs(a - b) < 0.006 end
function HBV.nearHSV(c, t)
	return type(c) == "table" and HBV.near(c.h, t[1]) and HBV.near(c.s, t[2]) and HBV.near(c.v, t[3])
end
-- применяет пресет: меняет только цвета, прозрачность и обводку (цвет захваченной цели, режимы показа и дистанция остаются как есть)
function HBV.apply(A, name)
	local p = HBV.PRESETS[name]
	if not p then return false end
	A.HbvBodyCol = {h = p.body[1], s = p.body[2], v = p.body[3]}
	A.HbvHeadCol = {h = p.head[1], s = p.head[2], v = p.head[3]}
	A.HbvOutCol = {h = p.out[1], s = p.out[2], v = p.out[3]}
	A.HbvOutMatch, A.HbvAlpha, A.HbvFillAlpha, A.HbvThick = p.match, p.alpha, p.fill, p.thick
	return true
end
-- имя пресета, которому сейчас равны настройки вида, иначе "Custom"
function HBV.match(A)
	for _, n in HBV.PRESET_ORDER do
		local p = HBV.PRESETS[n]
		if A.HbvOutMatch == p.match and HBV.near(A.HbvAlpha, p.alpha) and HBV.near(A.HbvFillAlpha, p.fill) and HBV.near(A.HbvThick, p.thick)
			and HBV.nearHSV(A.HbvBodyCol, p.body) and HBV.nearHSV(A.HbvHeadCol, p.head)
			and (p.match or HBV.nearHSV(A.HbvOutCol, p.out)) then
			return n
		end
	end
	return "Custom"
end

-- Внешний вид меню (вкладка Appearance). MenuScale/MenuAlpha/BgAlpha — окно; UIScale — плавающие элементы.
local UICFG = {
	MenuScale = 1, MenuAlpha = 0, BgAlpha = 0, UIScale = 1, Corner = 8,
	Theme = "Custom", Accent = {h = 0, s = 0, v = 0.94},
	-- Своя палитра: Theme = "Custom" включает цвета ниже вместо готовой темы.
	-- Ключи совпадают с GLB.PAL (поверхности меню). Хранится как HEX: цвет читаем глазами,
	-- а восстановление из файла не зависит от округления HSV.
	Pal = {},
	-- Контуры: толщина и прозрачность обводок кнопок/карточек и меню.
	BtnStroke = 1, BtnStrokeAlpha = 95, MenuStroke = 1, MenuStrokeAlpha = 89, FieldStroke = 1,
	-- окно: размер (логические px до UIScale), центр в долях экрана (-1 = по умолчанию: справа по центру), вкладка
	PanelW = 672, PanelH = 448, PanelCX = -1, PanelCY = -1, Tab = "Main",
	BgImage = "", BgImgAlpha = 0.25, BgImgFit = "Crop", CardAlpha = 0.5, -- фон окна: ссылка / ID картинки, прозрачность, режим
	-- Разнообразие вида (4.7.27). Все значения — только на чтение в момент отрисовки и
	-- живут в UICFG, чтобы попадать в сейв и не требовать новых глобальных таблиц.
	LabelScale = 1, RowDensity = 1, DimTabs = false,
	SideBright = 1, HudX = 0.5, HudY = 44, HudTone = "Auto", HudCustom = {h = 0, s = 0, v = 1},
	-- v4.7.32-35 Keybinds: плавающая панель быстрого включения (настраиваемый список, размер, масштаб и клавиши)
	KbShow = false, KbCollapsed = false, KbX = 0.025, KbY = 0.16,
	KbW = 176, KbH = 0, KbScale = 1,
	KbItems = {"Aim", "Trigger", "ESP", "RCS"}, KbKeys = {},
	KbAimKey = "", KbTrigKey = "", KbEspKey = "", KbRcsKey = "",
}
local WIN_MIN_W, WIN_MIN_H, WIN_MAX_W, WIN_MAX_H = 440, 320, 900, 700

-- Общая геометрия панели, окна ключа и оверлеев (логические px, до UIScale).
-- Цвета поверхностей задаются только в THEMES; цвета мира / палитр игроков независимы.
-- Row — базовая высота карточки-строки в папке. Подпись стоит на 6 px от верха, пояснение —
-- на 23 px: текст кончается на 37 px. Было 56 px при смещении текста на 8/29 (кончался на
-- 45): карточки стали ниже на 10 px, а на экран помещается на ~18 % больше настроек.
local Skin = {Header = 54, Rail = 0.125, RailBase = 88, Tab = 30, Gap = 6, Inset = 14, Row = 46, Radius = 13}
local C = {B = Color3.new()}
local PURE = Color3.new(1, 1, 1)
-- Статусы FPS/пинга — тоже токены палитры (Good / Mid / Bad), объявлены до applyPalette
local GOOD, MID, BAD
-- Остальные цвета интерфейса тоже живут в палитре: раньше это были фиксированные константы,
-- теперь их можно красить в Appearance. Значения по умолчанию совпадают с прежними.
GLB.EXTRA = {
	On = {120, 225, 155}, Off = {215, 85, 85}, Danger = {226, 159, 159}, DangerBg = {70, 43, 46},
	Good = {226, 226, 230}, Mid = {214, 190, 120}, Bad = {222, 100, 100},
}
GLB.EXTRA_RU = {
	On = "Включено (ON)", Off = "Выключено (OFF)", Danger = "Текст ошибки", DangerBg = "Фон ошибки",
	Good = "FPS: хорошо", Mid = "FPS: средне", Bad = "FPS: плохо",
}
-- Палитры тем (Dark / Midnight / Amoled / Forest / Crimson). Win всегда равен Dark (тёмный текст на акценте).
local THEMES = {
	Dark = {Win = {14, 14, 16}, Side = {12, 12, 14}, Card = {25, 25, 28}, Input = {30, 30, 34}, Line = {33, 33, 37}, Sel = {36, 36, 40}, Hi = {47, 47, 53}, Mut = {158, 158, 167}, W = {240, 240, 243}},
	Midnight = {Win = {8, 11, 20}, Side = {12, 16, 28}, Card = {18, 24, 40}, Input = {24, 32, 52}, Line = {34, 44, 70}, Sel = {30, 40, 66}, Hi = {48, 62, 96}, Mut = {133, 145, 177}, W = {234, 240, 252}},
	Amoled = {Win = {0, 0, 0}, Side = {6, 6, 7}, Card = {13, 13, 15}, Input = {21, 21, 24}, Line = {31, 31, 35}, Sel = {27, 27, 31}, Hi = {46, 46, 52}, Mut = {136, 136, 144}, W = {244, 244, 246}},
	Forest = {Win = {9, 14, 12}, Side = {12, 19, 16}, Card = {18, 28, 23}, Input = {24, 37, 30}, Line = {34, 52, 43}, Sel = {30, 46, 38}, Hi = {48, 72, 60}, Mut = {135, 157, 144}, W = {236, 245, 239}},
	Crimson = {Win = {14, 9, 10}, Side = {20, 12, 14}, Card = {30, 18, 21}, Input = {40, 24, 28}, Line = {58, 34, 40}, Sel = {52, 30, 36}, Hi = {80, 48, 56}, Mut = {160, 137, 146}, W = {247, 238, 240}},
}
GLB.THEME_ORDER = {"Dark", "Midnight", "Amoled", "Forest", "Crimson"}
GLB.PAL = {"Win", "Side", "Card", "Input", "Line", "Sel", "Hi", "Mut", "W"}
-- Полный список токенов, которые можно покрасить: поверхности меню + служебные цвета
GLB.PAL_ALL = {}
for _, k in GLB.PAL do table.insert(GLB.PAL_ALL, k) end
for k in GLB.EXTRA do table.insert(GLB.PAL_ALL, k) end
-- Человеческие подписи поверхностей: в палитре видно, что красишь, а не «Card»/«Hi».
GLB.PAL_RU = {
	Win = "Окно (фон меню)", Side = "Панель вкладок", Card = "Карточки", Input = "Поля и кнопки",
	Line = "Разделители", Sel = "Выбранное", Hi = "Наведение", Mut = "Второстепенный текст", W = "Основной текст",
}
-- Своя палитра: строка "#RRGGBB" -> Color3. Мусор и старые сохранения не ломают меню.
local function palColor(hex, fallback)
	local ok, c = pcall(Color3.fromHex, tostring(hex or ""))
	if ok and typeof(c) == "Color3" then return c end
	return fallback
end
local function defaultPal(k)
	local t = THEMES.Dark[k] or GLB.EXTRA[k]
	if t then return Color3.fromRGB(t[1], t[2], t[3]) end
	return PURE
end
local function applyPalette(name)
	local t = THEMES[name] or THEMES.Dark
	for _, k in GLB.PAL do
		if name == "Custom" then
			C[k] = palColor(UICFG.Pal[k], defaultPal(k))
		else
			C[k] = Color3.fromRGB(t[k][1], t[k][2], t[k][3])
		end
	end
	for k, rgb in GLB.EXTRA do
		C[k] = name == "Custom" and palColor(UICFG.Pal[k], Color3.fromRGB(rgb[1], rgb[2], rgb[3]))
			or Color3.fromRGB(rgb[1], rgb[2], rgb[3])
	end
	C.Dark = C.Win
	GOOD, MID, BAD = C.Good, C.Mid, C.Bad
end
local function applyAccent()
	local a = UICFG.Accent
	C.Acc = Color3.fromHSV(a.h, a.s, a.v)
	-- Контраст не только у бегунка, но и у текста основной кнопки на любом пользовательском акценте.
	local function linear(c) return c <= 0.04045 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4 end
	local lum = 0.2126 * linear(C.Acc.R) + 0.7152 * linear(C.Acc.G) + 0.0722 * linear(C.Acc.B)
	C.AccTx = (lum + 0.05) / 0.05 >= 1.05 / (lum + 0.05) and C.B or PURE
	C.AccHover, C.AccDown = C.Acc:Lerp(C.AccTx, 0.05), C.Acc:Lerp(C.AccTx, 0.1)
end
-- Прозрачность тонкой белой обводки (0 = яркая, 1 = нет):
-- Idle — покой, Hover — наведение/нажатие, Active — выбранное, Soft — информационные плашки
local OUT = {Idle = 0.95, Hover = 0.84, Active = 0.74, Soft = 0.96, Window = 0.89, Focus = 0.5}
-- Окно ключа: затемнение и размытие игры под окном.
local KEY_DIM = 0.50
local KEY_BLUR = 10
-- статусы FPS / пинга: белый = хорошо, приглушённые жёлтый и красный = хуже

-- ===== FPS unlocker =====
-- Roblox держит три разных ограничителя, и снять надо все три, иначе «unlock» ничего не даёт:
--   1) vsync/кадровый лимит клиента — сеттер executesetfpscap (setfpscap в старых сборках);
--   2) потолок, который клиент держит в FFlag (DFIntTaskSchedulerTargetFps и родственные) —
--      пишем напрямую, это переживает смену сеттера;
--   3) собственный лимит игры — GameSettings/UserGameSettings ограничивают частоту в меню Roblox.
-- Ничего из этого не гарантировано: в обычном клиенте без executor'а нет ни того, ни другого,
-- поэтому статус показывается честно («нет доступа к сеттеру»), а не «включено».
local FPS_STEPS = {0, 30, 60, 90, 120, 144, 165, 240, 360}
local fpsSetter, fpsGetter, fpsSetterName
do
	-- порядок важен: сначала родной метод у RunService, затем глобальные функции executor'ов
	local okRS, s1 = pcall(function() return RS.GetPropertyChangedSignal and RS.setfpscap end)
	if okRS and type(s1) == "function" then fpsSetter, fpsSetterName = s1, "RunService" end
	local names = {"executesetfpscap", "setfpscap", "set_fps_cap", "setfpcap"}
	for _, n in names do
		local okF, fn = pcall(function() return getfenv()[n] end)
		if not fpsSetter and okF and type(fn) == "function" then
			fpsSetter, fpsSetterName = fn, n
		end
	end
	for _, n in {"getfpscap", "get_fps_cap"} do
		local okG, fn = pcall(function() return getfenv()[n] end)
		if not fpsGetter and okG and type(fn) == "function" then fpsGetter = fn end
	end
end
local canFps = fpsSetter ~= nil
-- FFlag, которым клиент ограничивает частоту кадров. Пишем через доступные API executor'а.
local FPS_FFLAGS = {"DFIntTaskSchedulerTargetFps", "DFIntRenderingFpsCap", "FFlagTaskSchedulerBlockingWait"}
local function fpsFflagSet(value)
	local tried = false
	local hasFFlag = pcall(function() return setfflag ~= nil end) and type(setfflag) == "function"
	local hasSettings = pcall(function() return settings ~= nil end) and type(settings) == "function"
	for _, name in FPS_FFLAGS do
		if hasFFlag then
			local ok1 = pcall(setfflag, name, value)
			tried = ok1 or tried
		end
		if hasSettings then
			local ok2 = pcall(function() settings()[name] = value end)
			tried = ok2 or tried
		end
	end
	return tried
end
local function applyFps()
	-- 0 в настройке = «без лимита». Сеттеру и FFlag отдаём 9999: ноль часть клиентов понимает
	-- как «считать нечего», а большое число снимает потолок на любой сборке.
	local want = CFG.FpsUnlock and CFG.FpsCap or 60
	local value = want == 0 and 9999 or want
	local okSet = false
	if canFps then okSet = pcall(fpsSetter, value) end
	local okFlag = false
	if CFG.FpsUnlock then okFlag = fpsFflagSet(value) end
	-- как есть на самом деле: чем сняли лимит (или не сняли вовсе)
	GLB.FpsApplied, GLB.FpsMethod = want, (CFG.FpsUnlock and ((okSet or okFlag) and (fpsSetterName or "FFlag") or "none") or "off")
	local nowCap = 60
	if fpsGetter then
		local okG, got = pcall(fpsGetter)
		if okG and type(got) == "number" then nowCap = got end
	end
	GLB.FpsCapNow = nowCap
end
local fast = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local slow = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local esp, pconn, conns, blur = {}, {}, {}, nil
local npcs, npcConn = {}, {}
local counterLbl, statsFps, statsPing, statsCard, plrHook, statusFn
local marks = {} -- [UserId] = "Mark" | "Hide" (только на время сессии)
local pset = {}  -- настройки внешнего вида и индивидуальные target flags по UserId
local PKEYS = {"Name", "Hl", "Fill", "Outline", "HP", "Dist", "TargetAim", "TargetTrigger", "TargetWH"}
local PCOLS = {"Fill", "Outline", "Name"}
local fps, lastT, lastStat = 60, os.clock(), 0
local alive = true

-- ===== Сохранение настроек =====
local friendCache, NpcWords = {}, {}
local FILE = "TH_Settings.json"
local canFile = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
local lastSaved, savedPath = "", nil
-- статус для диагностики: видно, куда сохраняем и получилось ли вообще
-- Сохранение на каждое действие. toggle/cycle/сегменты пишут сразу; перетаскивание
-- (ползунок, палитра) пишет не чаще раза в секунду, иначе быстрая правка = поток записей на диск.
local lastSaveAt, savePending = 0, false
local saveSoon -- объявляется ниже: пишет через saveNow, который объявлен следом
local function saveStatus() return savedPath, canFile end
local function serialize() return HttpService:JSONEncode({CFG = CFG, col = col, pset = pset, AIM = AIMCFG, UI = UICFG}) end
local function saveNow()
	if not canFile then GLB.SaveError = "нет writefile/readfile (обычный клиент Roblox)" return end
	local ok, s = pcall(serialize)
	if not ok then GLB.SaveError = "сериализация: " .. tostring(s) return end
	if type(s) ~= "string" or s == "" then GLB.SaveError = "сериализация вернула пустоту" return end
	if s == lastSaved then return end -- ничего не изменилось
	-- путь: сначала просто имя файла, затем папка workspace (некоторые сборки требуют полный путь)
	local first = savedPath or FILE
	local okW = pcall(writefile, first, s)
	if not okW and type(getworkspace) == "function" then
		local okWorkspace, workspacePath = pcall(getworkspace)
		if okWorkspace and type(workspacePath) == "string" and workspacePath ~= "" then
			local full = workspacePath .. FILE
			okW = pcall(writefile, full, s)
			if okW then savedPath = full end
		end
	end
	if okW then
		savedPath = savedPath or first
		lastSaved, GLB.SaveError = s, nil
	else
		GLB.SaveError = "writefile не сработал"
	end
end
-- Точка входа для карточек и кнопок: пишем сразу (нажатие — редкое событие), но не чаще
-- раза в секунду, чтобы серия кликов и перетаскивание ползунка не превратились в поток
-- записей на диск. Состояние — в GLB: в главной функции лимит 200 локалей, а он выбран.
GLB.saveAt, GLB.savePending = -10, false -- -10: первое действие пишется сразу
GLB.saveSoon = function()
	if not canFile then return end
	local now = os.clock()
	if now - GLB.saveAt < 1 then
		if not GLB.savePending then
			GLB.savePending = true
			task.delay(1, function()
				GLB.savePending = false
				if alive then saveNow() end
			end)
		end
		return
	end
	GLB.saveAt = now
	saveNow()
end
saveSoon = GLB.saveSoon -- короткий алиас для вызовов внутри интерфейса
local function deepCopy(t)
	local r = {}
	for k, v in t do r[k] = type(v) == "table" and deepCopy(v) or v end
	return r
end
local DEF = {CFG = deepCopy(CFG), col = deepCopy(col), AIM = deepCopy(AIMCFG), UI = deepCopy(UICFG)}
-- Короткая сторона экрана: нужна уже при разборе сейва — по ней проценты старого формата
-- (радиусы до 4.7.17) переводятся в пиксели. Считаем до чтения файла.
local shortPx = 1080
do
	local okV, vpNow = pcall(function() return Workspace.CurrentCamera.ViewportSize end)
	if okV and typeof(vpNow) == "Vector2" and vpNow.X > 1 and vpNow.Y > 1 then
		shortPx = math.min(vpNow.X, vpNow.Y)
	end
end
-- сейв без маркера Rpx писал радиусы в процентах короткой стороны экрана
local legacyRadius = false
-- ключи, которые читаются из сейва (по ним же проверяется тип): одна таблица вместо длинной строки
local aimed = {}
-- aimed[k] хранит ЗНАЧЕНИЕ по умолчанию, а не true: ниже тип из сейва сравнивается с типом
-- этого значения. С «true» сравнение давало type(v)=="number" против type(aimed[k])=="boolean",
-- то есть условия не выполнялись НИКОГДА, и сохранённые настройки наводки не читались.
for k, v in DEF.AIM do aimed[k] = v end
if canFile then
	pcall(function()
		-- Читаем из того же пространства файлов, куда saveNow мог записать.
		-- Некоторые executor требуют абсолютный путь из getworkspace().
		local paths = {FILE}
		if type(getworkspace) == "function" then
			local okWorkspace, workspacePath = pcall(getworkspace)
			if okWorkspace and type(workspacePath) == "string" and workspacePath ~= "" then
				local fullPath = workspacePath .. FILE
				if fullPath ~= FILE then table.insert(paths, fullPath) end
			end
		end
		local d
		for _, path in ipairs(paths) do
			local okExists, exists = pcall(isfile, path)
			if okExists and exists then
				local okRead, raw = pcall(readfile, path)
				if okRead and type(raw) == "string" and raw ~= "" then
					local okDecode, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
					if okDecode and type(decoded) == "table" then
						d, savedPath = decoded, path
						break
					end
				end
			end
		end
		if type(d) ~= "table" then return end
		for k, v in d.CFG or {} do
			if CFG[k] ~= nil and type(CFG[k]) == type(v) then CFG[k] = v end
		end
		for n, t in d.col or {} do
			if col[n] and type(t) == "table" then
				for _, k in {"h", "s", "v"} do
					if type(t[k]) == "number" then col[n][k] = math.clamp(t[k], 0, 1) end
				end
			end
		end
		for id, t in d.pset or {} do
			if type(t) == "table" then
				local e = {}
				for _, k in PKEYS do
					if t[k] == "On" or t[k] == "Off" then e[k] = t[k] end
				end
				if type(t.cols) == "table" then
					local cc = {}
					for _, n in PCOLS do
						local c = t.cols[n]
						if type(c) == "table" and type(c.h) == "number" and type(c.s) == "number" and type(c.v) == "number" then
							cc[n] = {h = math.clamp(c.h, 0, 1), s = math.clamp(c.s, 0, 1), v = math.clamp(c.v, 0, 1)}
						end
					end
					if next(cc) then e.cols = cc end
				end
				if next(e) then pset[tostring(id)] = e end
			end
		end
		-- Sticky из сейвов 4.7.12 и раньше: тем же значением задаём новый Sticker
		if type(d.AIM) == "table" and type(d.AIM.Sticky) == "number" and type(d.AIM.Sticker) ~= "number" then
			d.AIM.Sticker = d.AIM.Sticky
		end
		-- Проценты старого формата (радиусы до 4.7.17) переводим ДО общей проверки типов,
		-- иначе 25 % из файла станут 25 px. Порядок: сначала значения из файла — в том числе
		-- маркер Rpx, который мог быть сохранён как false — и только потом миграция.
		for k, v in d.AIM or {} do
			-- наличие, а НЕ истинность: у выключенных по умолчанию настроек (Enabled, Hitbox,
			-- Rcs…) значение по умолчанию false, и проверка «if aimed[k]» их молча отбрасывала.
			local dflt = aimed[k]
			if dflt ~= nil and type(v) == type(dflt) then AIMCFG[k] = v end
		end
		-- Поле Rpx из сейва 4.7.19 может быть false (пиксели включили, флаг не сохранился).
		-- Прежде чем включать пиксельный режим, смотрим, записаны ли в файле уже пиксели.
		if type(d.AIM) == "table" and not d.AIM.Rpx then
			legacyRadius = true
			for _, k in {"FovR", "LockR", "DynMin", "DynMax"} do
				local v = tonumber(d.AIM[k])
				if v then d.AIM[k] = math.clamp(v * 0.01 * shortPx, 5, 360) end
			end
		end
		if type(d.AIM) == "table" then d.AIM.Rpx = true end -- дальше значения уже пиксельные
		-- ключ Sticky (4.7.12 и раньше) переехал в Sticker: из настроек убираем, иначе он
		-- остаётся в сейве и в следующий раз снова требует поля в таблице
		AIMCFG["Sticky"] = nil
		if type(d.AIM) == "table" then d.AIM.Sticky = nil end
		for k, v in d.UI or {} do
			if UICFG[k] ~= nil and type(UICFG[k]) == type(v) then UICFG[k] = v end
		end
	end)
end
-- Нормализуем список исключений команд из сейва: принимаем только известные feature flags.
do
	local clean = {}
	for teamName, flags in CFG.TeamExclusions do
		if type(teamName) == "string" and teamName ~= "" and type(flags) == "table" then
			local entry = {}
			for _, feature in {"Aim", "Trigger", "WH"} do
				if flags[feature] == true then entry[feature] = true end
			end
			if next(entry) then clean[teamName] = entry end
		end
	end
	CFG.TeamExclusions = clean
end
-- Раньше здесь жёстко включался ESP и выключался Aim при КАЖДОМ запуске: включённые настройки
-- после перезахода возвращались в OFF, и это выглядело как «настройки не сохраняются».
-- Теперь значения берутся из сейва; при первом запуске (файла нет) работают дефолты ниже.

if AIMCFG.TargetPart ~= "Torso" and not V4.SLOT[AIMCFG.TargetPart] then AIMCFG.TargetPart = "Head" end
V4.normalizeParts(AIMCFG, true)
if not table.find({"Auto", "Center", "Touch", "Custom", "Crosshair"}, AIMCFG.AimMode) then AIMCFG.AimMode = "Center" end
if not table.find({"Crosshair", "Distance", "Lowest HP"}, AIMCFG.Priority) then AIMCFG.Priority = "Crosshair" end
AIMCFG.AimX = math.clamp(AIMCFG.AimX, 0.02, 0.98)
AIMCFG.AimY = math.clamp(AIMCFG.AimY, 0.02, 0.98)
AIMCFG.CircleX = math.clamp(AIMCFG.CircleX, 0.02, 0.98)
AIMCFG.CircleY = math.clamp(AIMCFG.CircleY, 0.02, 0.98)
-- Старые сейвы хранили радиусы в процентах короткой стороны экрана (2…60 %): переводим в пиксели
-- один раз, по текущему экрану. Новые значения уже пиксельные — у них тот же ключ, поэтому
-- ориентируемся на диапазон: проценты никогда не превышали 60.
local function radiusPx(v, lo, hi)
	local n = tonumber(v)
	if n == nil then return nil end
	-- проценты старого сейва переведены при разборе; второй раз не умножаем
	return math.clamp(n, lo, hi)
end
AIMCFG.FovR = radiusPx(AIMCFG.FovR, 5, 360) or 120
AIMCFG.Speed = math.clamp(tonumber(AIMCFG.Speed) or 0.16, 0.01, 1)
AIMCFG.Smoothness = math.clamp(tonumber(AIMCFG.Smoothness) or 0.5, 0, 1)
-- старые сейвы: один Smoothness делал и скорость, и плавность, а Sticky считался наоборот
if AIMCFG.Sticker == nil then
	AIMCFG.Sticker = tonumber(AIMCFG.Sticky) or 0.7
else
	AIMCFG.Sticker = tonumber(AIMCFG.Sticker) or 0.7
end
AIMCFG.Sticker = math.clamp(AIMCFG.Sticker, 0, 1)
AIMCFG.InstantAimMax = math.clamp(tonumber(AIMCFG.InstantAimMax) or 30, 1, 180)
AIMCFG.Prediction = math.clamp(AIMCFG.Prediction, 0, 0.6)
AIMCFG.LeadBias = math.clamp(AIMCFG.LeadBias, 0, 300)
AIMCFG.MaxDistance = math.clamp(AIMCFG.MaxDistance, 50, 2000)
AIMCFG.RcsStrength = math.clamp(tonumber(AIMCFG.RcsStrength) or 1, 0, 1)
AIMCFG.RcsSmooth = math.clamp(tonumber(AIMCFG.RcsSmooth) or 0.35, 0, 1)
AIMCFG.LockR = radiusPx(AIMCFG.LockR, 5, 360) or 160
AIMCFG.HitboxSize = math.clamp(AIMCFG.HitboxSize, 0, HB_BODY_MAX)
AIMCFG.HeadHitboxSize = math.clamp(AIMCFG.HeadHitboxSize, 0, HB_HEAD_MAX)
AIMCFG.StepPx = math.clamp(AIMCFG.StepPx, 0.5, 500)
AIMCFG.CircleThick = math.clamp(AIMCFG.CircleThick, 0.5, 6)
AIMCFG.DynMin = radiusPx(AIMCFG.DynMin, 5, 360) or 60
AIMCFG.DynMax = radiusPx(AIMCFG.DynMax, 5, 360) or 240
AIMCFG.Rpx = true -- после миграции радиусы точно пиксели
AIMCFG.DynNear = math.clamp(AIMCFG.DynNear, 0, 2000)
AIMCFG.DynFar = math.clamp(AIMCFG.DynFar, 5, 2000)
AIMCFG.DynSmooth = math.clamp(AIMCFG.DynSmooth, 0, 0.95)
AIMCFG.AnimSpeed = math.clamp(AIMCFG.AnimSpeed, 0.25, 3)
if not table.find({"Linear", "Smooth"}, AIMCFG.DynMode) then AIMCFG.DynMode = "Smooth" end
if not table.find({"Ring", "Square", "Dot"}, AIMCFG.AnimStyle) then AIMCFG.AnimStyle = "Ring" end
if not table.find(MODES, CFG.Mode) then CFG.Mode = "Players" end
if not table.find({"Off", "Color", "Hide"}, CFG.FriendMode) then CFG.FriendMode = "Off" end
if type(AIMCFG.IgnoreFriends) ~= "boolean" then AIMCFG.IgnoreFriends = false end
if type(AIMCFG.TbEnabled) ~= "boolean" then AIMCFG.TbEnabled = false end
if type(AIMCFG.TbShowPad) ~= "boolean" then AIMCFG.TbShowPad = true end
AIMCFG.TbPadX = math.clamp(tonumber(AIMCFG.TbPadX) or 0.86, 0.03, 0.97)
AIMCFG.TbPadY = math.clamp(tonumber(AIMCFG.TbPadY) or 0.72, 0.03, 0.97)
AIMCFG.TbPadSize = math.clamp(math.floor((tonumber(AIMCFG.TbPadSize) or 76) + 0.5), 24, 220)
AIMCFG.TbDelay = math.clamp(tonumber(AIMCFG.TbDelay) or 0.04, 0, 0.5)
AIMCFG.TbHold = math.clamp(tonumber(AIMCFG.TbHold) or 0.08, 0.02, 0.4)
AIMCFG.TbRadius = math.clamp(math.floor((tonumber(AIMCFG.TbRadius) or 14) + 0.5), 0, 120)
if not table.find({"Hold", "Tap", "Burst"}, AIMCFG.TbMode) then AIMCFG.TbMode = "Hold" end
if not table.find({"Auto", "Hybrid", "Touch", "Mouse", "Gui", "Tool"}, AIMCFG.TbSignal) then AIMCFG.TbSignal = "Auto" end
if type(CFG.AllModels) ~= "boolean" then CFG.AllModels = true end
if type(CFG.CustomPlayers) ~= "boolean" then CFG.CustomPlayers = true end
if type(AIMCFG.TbNeedTool) ~= "boolean" then AIMCFG.TbNeedTool = false end
if type(AIMCFG.TbSkipShield) ~= "boolean" then AIMCFG.TbSkipShield = true end
AIMCFG.TbBurstCount = math.clamp(math.floor((tonumber(AIMCFG.TbBurstCount) or 3) + 0.5), 2, 6)
AIMCFG.TbBurstGap = math.clamp(tonumber(AIMCFG.TbBurstGap) or 0.06, 0.02, 0.25)
AIMCFG.TbCooldown = math.clamp(tonumber(AIMCFG.TbCooldown) or 0, 0, 1.5)
AIMCFG.TbJitter = math.clamp(tonumber(AIMCFG.TbJitter) or 0, 0, 0.12)
if not table.find({"Any", "Head", "HeadTorso"}, AIMCFG.TbHitbox) then AIMCFG.TbHitbox = "Any" end
AIMCFG.TbMaxDist = math.clamp(math.floor((tonumber(AIMCFG.TbMaxDist) or 0) + 0.5), 0, 2000)
if type(AIMCFG.TbOnlyAim) ~= "boolean" then AIMCFG.TbOnlyAim = false end
if type(AIMCFG.TbOnlyLocked) ~= "boolean" then AIMCFG.TbOnlyLocked = false end
if type(AIMCFG.TbOnlyAds) ~= "boolean" then AIMCFG.TbOnlyAds = false end
if type(AIMCFG.TbLeadCheck) ~= "boolean" then AIMCFG.TbLeadCheck = false end
if type(AIMCFG.TbPauseReload) ~= "boolean" then AIMCFG.TbPauseReload = true end
if type(AIMCFG.TbHoldGate) ~= "boolean" then AIMCFG.TbHoldGate = false end
if not table.find({"E", "Q", "F", "LeftAlt", "LeftShift", "MouseButton2"}, AIMCFG.TbHoldKey) then AIMCFG.TbHoldKey = "E" end
AIMCFG.TbHoldBtnX = math.clamp(tonumber(AIMCFG.TbHoldBtnX) or 0.14, 0.04, 0.96)
AIMCFG.TbHoldBtnY = math.clamp(tonumber(AIMCFG.TbHoldBtnY) or 0.68, 0.06, 0.94)
if type(AIMCFG.TbHitFlash) ~= "boolean" then AIMCFG.TbHitFlash = true end
if type(AIMCFG.TbFollowAim) ~= "boolean" then AIMCFG.TbFollowAim = false end
if not table.find({"Custom", "Sniper", "Rifle", "Shotgun", "Pistol"}, AIMCFG.TbPreset) then AIMCFG.TbPreset = "Custom" end
AIMCFG.TbSlot = math.clamp(math.floor((tonumber(AIMCFG.TbSlot) or 1) + 0.5), 1, 3)
do
	local defSlots = {{0.86, 0.72, 76}, {0.82, 0.60, 84}, {0.50, 0.50, 64}}
	for i = 1, 3 do
		local kx, ky, ks = "TbSlot" .. i .. "X", "TbSlot" .. i .. "Y", "TbSlot" .. i .. "S"
		AIMCFG[kx] = math.clamp(tonumber(AIMCFG[kx]) or defSlots[i][1], 0.03, 0.97)
		AIMCFG[ky] = math.clamp(tonumber(AIMCFG[ky]) or defSlots[i][2], 0.03, 0.97)
		AIMCFG[ks] = math.clamp(math.floor((tonumber(AIMCFG[ks]) or defSlots[i][3]) + 0.5), 24, 220)
	end
end
if not table.find({"TopOverlay", "InGameUI", "InWorld3D"}, AIMCFG.TbRenderMode) then AIMCFG.TbRenderMode = "TopOverlay" end
AIMCFG.TbUiOrder = math.clamp(math.floor((tonumber(AIMCFG.TbUiOrder) or 0) + 0.5), -100, 200)
if not table.find({"Character", "Camera", "WorldPoint"}, AIMCFG.TbWorldAnchor) then AIMCFG.TbWorldAnchor = "Character" end
AIMCFG.TbWorldDist = math.clamp(tonumber(AIMCFG.TbWorldDist) or 12, 2, 80)
AIMCFG.TbWorldScale = math.clamp(tonumber(AIMCFG.TbWorldScale) or 1, 0.2, 3)
if not table.find({"TopOverlay", "InGameUI", "InWorld3D"}, AIMCFG.FovRenderMode) then AIMCFG.FovRenderMode = "TopOverlay" end
AIMCFG.FovUiOrder = math.clamp(math.floor((tonumber(AIMCFG.FovUiOrder) or 0) + 0.5), -100, 200)
if not table.find({"Character", "Camera", "WorldPoint"}, AIMCFG.FovWorldAnchor) then AIMCFG.FovWorldAnchor = "Character" end
AIMCFG.FovWorldDist = math.clamp(tonumber(AIMCFG.FovWorldDist) or 12, 2, 80)
AIMCFG.FovWorldScale = math.clamp(tonumber(AIMCFG.FovWorldScale) or 1, 0.2, 3)
if not TC.FP[CFG.TcFP] then CFG.TcFP = "Custom" end
if not TC.EP[CFG.TcEP] then CFG.TcEP = "Custom" end
TC.sync()
if not table.find({"Off", "Only", "Hide"}, CFG.NpcFilter) then CFG.NpcFilter = "Off" end
CFG.MaxDist = math.clamp(CFG.MaxDist, 50, DIST_MAX)
CFG.LimitN = math.clamp(math.floor(CFG.LimitN), 1, 31)
CFG.NameSize = math.clamp(CFG.NameSize, 10, 30)
CFG.NameLen = math.clamp(CFG.NameLen, 3, 20)
CFG.Fill = math.clamp(CFG.Fill, 0, 1)
CFG.Outline = math.clamp(CFG.Outline, 0, 1)
if not table.find(FPS_STEPS, CFG.FpsCap) then CFG.FpsCap = 0 end
if not table.find({60, 30, 20, 10}, CFG.EspHz) then CFG.EspHz = 60 end
-- HoldToAim оставлен только как внутренний флаг для ПК-окружений: на сенсоре он всегда выключен,
-- а в меню его нет — иначе это была бы настройка, которая ничего не делает.
AIMCFG.HoldToAim = false
AIMCFG.FovAlpha = math.clamp(AIMCFG.FovAlpha, 0, 1)
AIMCFG.FovFillAlpha = math.clamp(AIMCFG.FovFillAlpha, 0, 1)
local function cleanHSV(t, d)
	if type(t) ~= "table" or type(t.h) ~= "number" or type(t.s) ~= "number" or type(t.v) ~= "number" then
		return {h = d.h, s = d.s, v = d.v}
	end
	return {h = math.clamp(t.h, 0, 1), s = math.clamp(t.s, 0, 1), v = math.clamp(t.v, 0, 1)}
end
AIMCFG.FovCol = cleanHSV(AIMCFG.FovCol, DEF.AIM.FovCol)
for _, k in HBV.COLKEYS do AIMCFG[k] = cleanHSV(AIMCFG[k], DEF.AIM[k]) end
AIMCFG.HbvAlpha = math.clamp(AIMCFG.HbvAlpha, 0, 0.95)
AIMCFG.HbvFillAlpha = math.clamp(AIMCFG.HbvFillAlpha, 0, 1)
AIMCFG.HbvThick = math.clamp(AIMCFG.HbvThick, 0, 4)
AIMCFG.HbvDist = math.clamp(AIMCFG.HbvDist, 25, 1000)
AIMCFG.HbvAll = not AIMCFG.HbvOnlyTarget -- режимы показа взаимоисключающие: ровно один включён
UICFG.Accent = cleanHSV(UICFG.Accent, DEF.UI.Accent)
UICFG.MenuScale = math.clamp(UICFG.MenuScale, 0.7, 1.2)
UICFG.MenuAlpha = math.clamp(UICFG.MenuAlpha, 0, 0.6)
UICFG.BgAlpha = math.clamp(UICFG.BgAlpha, 0, 0.8)
UICFG.UIScale = math.clamp(UICFG.UIScale, 0.8, 1.3)
UICFG.Corner = math.clamp(math.floor(UICFG.Corner), 0, 16)
if type(UICFG.BgImage) ~= "string" or #UICFG.BgImage > 600 then UICFG.BgImage = "" end
-- нет файла настроек (writefile) — берём картинку, выбранную в этой сессии (чтобы окно ключа тоже её показало)
if UICFG.BgImage == "" and type(_G.TH_BgImage) == "string" and #_G.TH_BgImage <= 600 then UICFG.BgImage = _G.TH_BgImage end
UICFG.BgImgAlpha = math.clamp(UICFG.BgImgAlpha, 0, 0.95)
UICFG.CardAlpha = math.clamp(UICFG.CardAlpha, 0, 0.9)
-- Разнообразие вида: диапазоны проверяются всегда, иначе битый сейв ломает раскладку.
UICFG.LabelScale = math.clamp(tonumber(UICFG.LabelScale) or 1, 0.85, 1.25)
UICFG.RowDensity = math.clamp(tonumber(UICFG.RowDensity) or 1, 1, 3)
UICFG.SideBright = math.clamp(tonumber(UICFG.SideBright) or 1, 0.4, 1)
UICFG.HudY = math.clamp(tonumber(UICFG.HudY) or 44, 0, 240)
if not (tonumber(UICFG.HudX) and UICFG.HudX >= 0 and UICFG.HudX <= 1) then UICFG.HudX = 0.5 end
if not table.find({"Auto", "Accent", "Custom"}, UICFG.HudTone) then UICFG.HudTone = "Auto" end
if type(UICFG.DimTabs) ~= "boolean" then UICFG.DimTabs = false end
UICFG.HudCustom = cleanHSV(UICFG.HudCustom, {h = 0, s = 0, v = 1})
if type(UICFG.KbShow) ~= "boolean" then UICFG.KbShow = false end
if type(UICFG.KbCollapsed) ~= "boolean" then UICFG.KbCollapsed = false end
UICFG.KbX = math.clamp(tonumber(UICFG.KbX) or 0.025, 0.01, 0.90)
UICFG.KbY = math.clamp(tonumber(UICFG.KbY) or 0.16, 0.04, 0.90)
UICFG.KbW = math.clamp(math.floor((tonumber(UICFG.KbW) or 176) + 0.5), 130, 340)
do
	local kh = tonumber(UICFG.KbH) or 0
	UICFG.KbH = kh >= 60 and math.clamp(math.floor(kh + 0.5), 60, 460) or 0
end
UICFG.KbScale = math.clamp(tonumber(UICFG.KbScale) or 1, 0.65, 1.6)
for _, k in {"KbAimKey", "KbTrigKey", "KbEspKey", "KbRcsKey"} do
	if type(UICFG[k]) ~= "string" or #UICFG[k] > 20 then UICFG[k] = "" end
end
do
	local validKb = {
		Aim = true, Trigger = true, ESP = true, RCS = true,
		InstantAim = true, TargetLock = true, FOV = true, CircleMode = true,
		Hitbox = true, HeadHB = true, HitboxESP = true,
		Tracers = true, Skeleton = true,
	}
	if type(UICFG.KbItems) ~= "table" then
		UICFG.KbItems = {"Aim", "Trigger", "ESP", "RCS"}
	else
		local clean, seen = {}, {}
		for _, id in ipairs(UICFG.KbItems) do
			if type(id) == "string" and validKb[id] and not seen[id] then
				seen[id] = true
				table.insert(clean, id)
			end
		end
		UICFG.KbItems = clean
	end
	local keys = {}
	if type(UICFG.KbKeys) == "table" then
		for id, v in pairs(UICFG.KbKeys) do
			if validKb[id] and type(v) == "string" and #v <= 20 and v ~= "" then
				keys[id] = v
			end
		end
	end
	local legacy = {Aim = "KbAimKey", Trigger = "KbTrigKey", ESP = "KbEspKey", RCS = "KbRcsKey"}
	for id, fk in pairs(legacy) do
		if (not keys[id] or keys[id] == "") and UICFG[fk] ~= "" then
			keys[id] = UICFG[fk]
		end
	end
	UICFG.KbKeys = keys
end
if not table.find({"Crop", "Fit", "Stretch"}, UICFG.BgImgFit) then UICFG.BgImgFit = "Crop" end
UICFG.PanelW = math.clamp(math.floor(UICFG.PanelW), WIN_MIN_W, WIN_MAX_W)
UICFG.PanelH = math.clamp(math.floor(UICFG.PanelH), WIN_MIN_H, WIN_MAX_H)
if not (UICFG.PanelCX >= 0 and UICFG.PanelCX <= 1 and UICFG.PanelCY >= 0 and UICFG.PanelCY <= 1) then
	UICFG.PanelCX, UICFG.PanelCY = -1, -1
end
if UICFG.Theme ~= "Custom" and not THEMES[UICFG.Theme] then UICFG.Theme = "Dark" end
-- Старые сейвы: Pal может быть пустым/битым — подставляем цвета Dark только на чтении (см. palColor)
if type(UICFG.Pal) ~= "table" then UICFG.Pal = {} end
for _, k in GLB.PAL_ALL do
	if type(UICFG.Pal[k]) ~= "string" then UICFG.Pal[k] = "#" .. defaultPal(k):ToHex():upper() end
end
applyPalette(UICFG.Theme)
applyAccent()
local function parseWords()
	NpcWords = {}
	for w in tostring(CFG.NpcText):gmatch("[^,]+") do
		w = w:lower():match("^%s*(.-)%s*$")
		if w ~= "" then table.insert(NpcWords, w) end
	end
end
parseWords()
-- Нулевой отметки «уже сохранено» нет намеренно. Раньше здесь стоял lastSaved = serialize():
-- если сериализация возвращала nil (или её меняли позже), сравнение s == lastSaved в saveNow()
-- молча отбрасывало КАЖДУЮ запись. Первый saveNow() и так срабатывает при каждом старте:
-- он синхронизирует файл с тем, что реально применилось после разбора сейва.

-- ===== Хелперы =====
local function hsv(t) return Color3.fromHSV(t.h, t.s, t.v) end
-- Трекинг активных твинов по объекту и свойству: отменяет конфликтующий твин перед стартом нового,
-- чтобы быстрые клики, hover и переключение вкладок никогда не дёргались и не «залипали».
local activeTweens = setmetatable({}, {__mode = "k"})
local function cancelTweenProps(o, props)
	local map = o and activeTweens[o]
	if not map then return end
	if not props then
		local seen = {}
		for k, t in map do
			map[k] = nil
			if not seen[t] then
				seen[t] = true
				pcall(t.Cancel, t)
			end
		end
		activeTweens[o] = nil
		return
	end
	local seen = {}
	for k in props do
		local t = map[k]
		if t then
			map[k] = nil
			if not seen[t] then
				seen[t] = true
				pcall(t.Cancel, t)
			end
		end
	end
end
-- при выключенных анимациях (или вне дерева) конфликтующие твины отменяются и свойства ставятся мгновенно
local function tween(o, i, g)
	if not o or type(g) ~= "table" then return nil end
	cancelTweenProps(o, g)
	if not CFG.Anim or not o.Parent then
		for k, v in g do pcall(function() o[k] = v end) end
		return nil
	end
	local ok, t = pcall(TS.Create, TS, o, i or fast, g)
	if not ok or not t then
		for k, v in g do pcall(function() o[k] = v end) end
		return nil
	end
	local map = activeTweens[o]
	if not map then map = {} activeTweens[o] = map end
	for k in g do map[k] = t end
	pcall(function()
		local function cleanup()
			local m = activeTweens[o]
			if not m then return end
			for k in g do
				if m[k] == t then m[k] = nil end
			end
			if next(m) == nil then activeTweens[o] = nil end
		end
		if type(t.Completed.Once) == "function" then
			t.Completed:Once(cleanup)
		else
			local c
			c = t.Completed:Connect(function()
				if c then pcall(c.Disconnect, c); c = nil end
				cleanup()
			end)
		end
	end)
	pcall(t.Play, t)
	return t
end
-- свойства сразу (anim = false) или плавно (anim = true); при anim = false отменяем старые твины
local function put(o, g, anim)
	if not o or type(g) ~= "table" then return end
	if anim then
		tween(o, fast, g)
	else
		cancelTweenProps(o, g)
		for k, v in g do pcall(function() o[k] = v end) end
	end
end
-- Шелковистые кривые анимации UI (все уважают CFG.Anim)
GLB.TWEEN = {
	snap   = TweenInfo.new(0.09, Enum.EasingStyle.Quad,  Enum.EasingDirection.Out),
	ui     = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	smooth = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	pop    = TweenInfo.new(0.26, Enum.EasingStyle.Back,  Enum.EasingDirection.Out),
	spring = TweenInfo.new(0.32, Enum.EasingStyle.Back,  Enum.EasingDirection.Out),
	exit   = TweenInfo.new(0.18, Enum.EasingStyle.Cubic, Enum.EasingDirection.In),
	cancel = cancelTweenProps,
	cancelAll = function(o) cancelTweenProps(o, nil) end,
	stopAll = function()
		for o in activeTweens do cancelTweenProps(o, nil) end
	end,
	-- Мягкий упругий поп через ЕДИНЫЙ UIScale (переиспользует PulseScale / существующий UIScale,
	-- никогда не создаёт второй UIScale и уважает базовый масштаб UICFG.UIScale / KB.scale).
	pulse = function(o, fromScale, info, targetScale)
		if not o or not o.Parent then return end
		local sc = o:FindFirstChild("PulseScale") or o:FindFirstChild("_AnimScale") or o:FindFirstChildOfClass("UIScale")
		local base = targetScale
		if base == nil then
			if sc and GLB.floatScales and GLB.floatScales[sc] then
				base = UICFG.UIScale or 1
			elseif GLB.KB and sc and sc == GLB.KB.scale then
				base = (UICFG.UIScale or 1) * math.clamp(tonumber(UICFG.KbScale) or 1, 0.65, 1.6)
			else
				base = 1
			end
		end
		if not CFG.Anim then
			if sc then
				cancelTweenProps(sc, {Scale = true})
				sc.Scale = base
			end
			return
		end
		if not sc then
			sc = Instance.new("UIScale")
			sc.Name = "PulseScale"
			sc.Scale = base
			sc.Parent = o
		end
		cancelTweenProps(sc, {Scale = true})
		GLB.pulsing[o] = true
		sc.Scale = base * (fromScale or 0.92)
		local tw = tween(sc, info or GLB.TWEEN.pop, {Scale = base})
		if tw then
			pcall(function()
				local function done() GLB.pulsing[o] = nil end
				if type(tw.Completed.Once) == "function" then
					tw.Completed:Once(done)
				else
					local c
					c = tw.Completed:Connect(function()
						if c then pcall(c.Disconnect, c); c = nil end
						done()
					end)
				end
			end)
		else
			GLB.pulsing[o] = nil
		end
	end,
}
GLB.pulsing = setmetatable({}, {__mode = "k"})
function GLB.spring(o, g, info)
	tween(o, info or GLB.TWEEN.pop, g)
end
function GLB.isPulsing(b)
	return b ~= nil and GLB.pulsing[b] == true
end
-- карточки / поля / кнопки меню регистрируются в постоянных таблицах (без __mode="k", чтобы Luau GC
-- не удалял живые UI-элементы при длительной сессии; полная очистка выполняется в GLB.clearUiRegistries()).
local glass, glassNow = {}, 0
function new(class, props, parent)
	-- Необязательная палитра p: p = {colors = true} превращает поля с ключами поверхностей
	-- (C = "Card", C = "Input", TextColor3 = "W") в текущие цвета темы. Это тот же токен-подход,
	-- что у accent, только сразу при создании: любая новая кнопка красится палитрой без правок.
	props = props or {}
	if props.colors then
		props.colors = nil
		local map = {C = "BackgroundColor3", BgC = "BackgroundColor3", TxC = "TextColor3", PhC = "PlaceholderColor3"}
		local out = {}
		for k, v in props do
			-- токены можно писать прямо в имени свойства: C = "Card", TxC = "Mut"
			if map[k] and type(v) == "string" and C[v] ~= nil then
				out[map[k]] = C[v]
			else
				out[k] = v
			end
		end
		props = out
	end
	local o = Instance.new(class)
	if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
	for k, v in props do o[k] = v end
	if props.BackgroundTransparency == nil and (class == "Frame" or class == "TextButton" or class == "TextBox") then
		local bc = props.BackgroundColor3
		if bc ~= nil and (bc == C.Card or bc == C.Input or bc == C.Sel) then
			glass[o] = true
			if glassNow > 0 then o.BackgroundTransparency = glassNow end
		end
	end
	o.Parent = parent
	return o
end
local function round(o, r) return new("UICorner", {CornerRadius = UDim.new(0, r)}, o) end
-- реестры для живой настройки вида: скругления, акцентные элементы, плавающие элементы (UI Scale)
-- GLB.corners хранится в обычной таблице (не weak), чтобы Luau GC не удалял живые UICorner;
-- мёртвые элементы вычищаются в applyRadius() и при выгрузке stop().
GLB.corners = {}
local function cornerPx(r, cap)
	return math.clamp(r + UICFG.Corner - DEF.UI.Corner, 0, cap or math.huge)
end
local function rr(o, r, cap)
	local c = round(o, cornerPx(r, cap))
	GLB.corners[c] = {r, cap}
	return c
end
local function applyRadius()
	for c, d in GLB.corners do
		if c.Parent then
			c.CornerRadius = UDim.new(0, cornerPx(d[1], d[2]))
		else
			GLB.corners[c] = nil
		end
	end
end
GLB.accents = {}
local function accent(inst, prop, token)
	token = token or "Acc"
	GLB.accents[inst] = GLB.accents[inst] or {}
	GLB.accents[inst][prop] = token
	inst[prop] = C[token]
	return inst
end
GLB.floatScales = {}
-- Постоянные реестры UI (без __mode="k", чтобы Luau GC не удалял живые элементы):
-- мёртвые ссылки чистятся при обновлении вида и полностью в GLB.clearUiRegistries() при stop().
GLB.cards = {} -- карточка настроек -> высота строки
GLB.lists = {} -- UIListLayout страницы -> плотность списка
GLB.grids = {} -- UIGridLayout плиток -> высота ячейки
GLB.labels = {} -- подпись -> базовая высота текста
GLB.side = {} -- поверхность боковой панели -> признак
GLB.hud = nil -- строка диагностики: создаётся в модуле наводки, живёт в таблице, не на объекте
GLB.menuOpen = false
-- Высота строки и зазор из «Row density»: 1 — как раньше, 3 — просторно.
local function rowH() return math.floor(Skin.Row + (UICFG.RowDensity - 1) * 14 + 0.5) end
local function rowGap() return math.floor(4 + (UICFG.RowDensity - 1) * 9 + 0.5) end
local function labelSize(base) return math.floor(base * (UICFG.LabelScale or 1) + 0.5) end
-- Яркость боковой панели: 1 — как в теме, меньше — темнее (сдвиг к цвету разделителей).
local function mapBg(c)
	local k = UICFG.SideBright or 1
	if k >= 1 or typeof(c) ~= "Color3" then return c end
	return c:Lerp(C.Hi, (1 - k) * 0.55)
end
-- Одна перекраска на все живые настройки вида: размеры подписей, рядов, зазоров и яркость
-- боковой панели. Вызывается из Appearance и из repaints, поэтому старые элементы тоже
-- подхватывают новое значение, а не только созданные после правки.
function applyLook2()
	for o, base in GLB.labels do
		if o.Parent then o.TextSize = labelSize(base) else GLB.labels[o] = nil end
	end
	for c, base in GLB.cards do
		if c.Parent then c.Size = U(1, 0, 0, rowH() + (base or 0)) else GLB.cards[c] = nil end
	end
	for lay in GLB.lists do
		if lay.Parent then lay.Padding = UDim.new(0, rowGap()) else GLB.lists[lay] = nil end
	end
	for lay in GLB.grids do
		if lay.Parent then
			local n = lay:GetAttribute("Cols") or 1
			lay.CellSize = U(1 / n, -Skin.Gap * (n - 1) / n, 0, rowH())
		else
			GLB.grids[lay] = nil
		end
	end
	for o in GLB.side do
		if o.Parent then o.BackgroundColor3 = mapBg(C.Side) else GLB.side[o] = nil end
	end
end
-- цвета палитры хранятся по имени, чтобы смена темы доезжала до hover-состояний
local function nameOf(c)
	if typeof(c) ~= "Color3" then return c end
	for _, k in GLB.PAL do
		if C[k] == c then return k end
	end
	return c
end
local function val(x)
	if type(x) == "string" then return C[x] end
	return x
end
-- Обводка ВСЕГДА по границе элемента (Border). В режиме по умолчанию у TextButton / TextLabel / TextBox
-- UIStroke рисуется вокруг букв, а не по краю кнопки — из-за этого контуры на кнопках не были видны.
local function stroke(o, c, t, w)
	return new("UIStroke", {
		Color = c, Transparency = t, Thickness = w,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Round,
	}, o)
end
-- тонкая белая обводка: единый стиль кнопок, меню и карточек.
-- Возвращает сам UIStroke, поэтому результат можно менять (.Color / .Transparency / .Thickness).
-- ВАЖНО: второй аргумент — ПРОЗРАЧНОСТЬ (число), а не цвет. Цвет обводки всегда PURE.
-- Толщина и прозрачность контуров берутся из Appearance: ползунки «Outline» живые,
-- поэтому каждый новый элемент сразу получает текущие значения, а уже созданные
-- перекрашивает applyStroke() из applyLook().
local function btnStrokeW() return UICFG.BtnStroke or 1 end
local function btnStrokeT(t) return math.clamp((t or OUT.Idle) * ((UICFG.BtnStrokeAlpha or 95) / 95), 0, 1) end
GLB.strokeW, GLB.strokeT = btnStrokeW, btnStrokeT
-- Реестр обводок: ключ — UIStroke, значение — исходная прозрачность (Hover/Active/Soft).
-- Нужен, чтобы ползунки толщины и прозрачности контуров красили уже созданные элементы.
GLB.strokes = {}
function outline(o, t)
	local base = t or OUT.Idle
	local st = stroke(o, PURE, btnStrokeT(base), btnStrokeW())
	GLB.strokes[st] = base
	return st
end
local function on(sig, fn) local c = sig:Connect(fn); table.insert(conns, c); return c end
local UT = Enum.UserInputType
local function press(i) return i.UserInputType == UT.Touch or i.UserInputType == UT.MouseButton1 end
local function move(i) return i.UserInputType == UT.Touch or i.UserInputType == UT.MouseMovement end

-- Наведение / нажатие: плавно меняется только прозрачность обводки (и при желании цвет фона).
-- Лёгкий эффект без свечения и теней — не просаживает FPS. h.base можно менять (выбранное состояние).
local function hoverable(btn, st, o)
	o = o or {}
	local h = {
		base = o.base or OUT.Idle, hover = o.hover or OUT.Hover, down = o.down or OUT.Active,
		bg = nameOf(o.bg), bgHover = nameOf(o.bgHover), bgDown = nameOf(o.bgDown),
		over = false, pressed = false, locked = false,
	}
	function h.apply()
		if h.locked then return end
		local t = h.pressed and h.down or h.over and h.hover or h.base
		tween(st, fast, {Transparency = t >= 1 and 1 or btnStrokeT(t)})
		if h.bg then
			tween(btn, fast, {
				BackgroundColor3 = val(h.pressed and (h.bgDown or h.bgHover or h.bg) or h.over and (h.bgHover or h.bg) or h.bg),
			})
		end
	end
	on(btn.MouseEnter, function() h.over = true; h.apply() end)
	on(btn.MouseLeave, function() h.over, h.pressed = false, false; h.apply() end)
	on(btn.InputBegan, function(i) if press(i) then h.pressed = true; h.apply() end end)
	on(btn.InputEnded, function(i) if press(i) then h.pressed = false; h.apply() end end)
	return h
end

-- Кнопки действий, в том числе внутри редактора/диалогов. Primary использует ту же
-- пару акцент/контрастный текст, что инвертированная иконка выбранной папки.
local function button(parent, text, props, opt)
	opt = opt or {}
	props.Text, props.FontFace, props.AutoButtonColor = text, GM, false
	props.TextSize = props.TextSize or 13
	props.TextColor3 = props.TextColor3 or (opt.danger and C.Danger or C.W)
	props.BackgroundColor3 = props.BackgroundColor3 or (opt.danger and C.DangerBg or C.Input)
	local b = new("TextButton", props, parent)
	rr(b, 11)
	if opt.primary then
		accent(b, "BackgroundColor3")
		accent(b, "TextColor3", "AccTx")
		b.FontFace = GB
		new("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(228, 232, 240)),
			}),
		}, b)
	end
	local bStroke = outline(b)
	bStroke:SetAttribute("BtnStroke", true)
	if opt.danger then
		bStroke.Color = C.Danger
	end
	local hOpt
	if opt.primary then
		hOpt = {bg = "Acc", bgHover = "AccHover", bgDown = "AccDown"}
	elseif opt.danger then
		hOpt = {bg = nameOf(b.BackgroundColor3), bgHover = "DangerBg", bgDown = "Sel", hover = OUT.Active, down = 0.25}
	else
		hOpt = {bg = nameOf(b.BackgroundColor3), bgHover = "Sel", bgDown = "Hi"}
	end
	hoverable(b, bStroke, hOpt)
	-- нажатие: кнопка чуть «вдавливается» и возвращается пружиной — отклик чувствуется без звука.
	-- UIScale назван PulseScale, чтобы пульсация (pulse) переиспользовала его, а не создавала второй:
	-- при двух UIScale на одном объекте Roblox учитывает только первый.
	local bs = new("UIScale", {Name = "PulseScale", Scale = 1}, b)
	local function pressScale(k, info, hard)
		if GLB.isPulsing(b) and not hard then return end -- во время пульсации масштабом владеет она
		tween(bs, info, {Scale = k})
	end
	on(b.InputBegan, function(i) if press(i) then pressScale(0.96, GLB.TWEEN.snap, true) end end)
	on(b.InputEnded, function(i) if press(i) then GLB.spring(bs, {Scale = 1}, GLB.TWEEN.pop) end end)
	on(b.MouseEnter, function() pressScale(1.02, GLB.TWEEN.ui) end)
	on(b.MouseLeave, function() if not GLB.isPulsing(b) then GLB.spring(bs, {Scale = 1}, GLB.TWEEN.pop) end end)
	return b
end

GLB.fields = {}
function Skin.field(box)
	rr(box, 10)
	local edge = outline(box)
	edge.Thickness = UICFG.FieldStroke or 1
	GLB.fields[edge] = true
	on(box.Focused, function() tween(edge, fast, {Transparency = OUT.Focus, Color = C.Acc}) end)
	on(box.FocusLost, function() tween(edge, fast, {Transparency = btnStrokeT(OUT.Idle), Color = PURE}) end)
end
local function row(parent, h, pad, order)
	local f = new("Frame", {Size = U(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = order or 0}, parent)
	new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, pad), SortOrder = Enum.SortOrder.LayoutOrder}, f)
	return f
end
local function getPing()
	local ok, v = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
	if ok and type(v) == "number" and v == v and v >= 0 then return v end
	local ok2, v2 = pcall(function() return LP:GetNetworkPing() * 2000 end)
	if ok2 and type(v2) == "number" and v2 == v2 and v2 >= 0 then return v2 end
	return 0
end

-- Переключатель ON / OFF (под палец): ON = дорожка акцентного цвета, бегунок справа; OFF = тёмная дорожка, бегунок слева
-- Живой iOS-style морфинг бегунка (растяжение в пилюлю во время переезда + упругая посадка; при CFG.Anim = false — мгновенно)
local function makeSwitch(parent)
	local track = new("Frame", {Name = "Switch", Size = O(36, 20), BackgroundColor3 = C.Hi, Active = false}, parent)
	round(track, 10)
	local trStroke = stroke(track, PURE, 0.86, 1)
	local knob = new("Frame", {
		Name = "Thumb", Size = O(14, 14), AnchorPoint = V2(0, 0.5), Position = U(0, 3, 0.5, 0),
		BackgroundColor3 = C.Mut, Active = false,
	}, track)
	round(knob, 7)
	local lastOn, swGen = nil, 0
	local function paint(enabled, anim)
		enabled = enabled == true
		local changed = lastOn ~= nil and lastOn ~= enabled
		lastOn = enabled
		swGen += 1
		local myGen = swGen
		local finalPos = enabled and U(1, -17, 0.5, 0) or U(0, 3, 0.5, 0)
		put(track, {BackgroundColor3 = enabled and C.Acc or C.Hi}, anim)
		put(trStroke, {Transparency = enabled and 0.62 or 0.86}, anim)
		if anim and changed and CFG.Anim and track.Parent then
			GLB.TWEEN.pulse(track, 0.94, GLB.TWEEN.pop)
			local stretchPos = enabled and U(1, -23, 0.5, 0) or U(0, 3, 0.5, 0)
			tween(knob, GLB.TWEEN.snap, {
				BackgroundColor3 = enabled and C.AccTx or C.Mut,
				Size = O(20, 14),
				Position = stretchPos,
			})
			task.delay(0.085, function()
				if swGen ~= myGen or not knob.Parent then return end
				tween(knob, GLB.TWEEN.pop, {
					Size = O(14, 14),
					Position = finalPos,
				})
			end)
		else
			put(knob, {
				BackgroundColor3 = enabled and C.AccTx or C.Mut,
				Size = O(14, 14),
				Position = finalPos,
			}, anim)
		end
	end
	return track, paint
end

local gui = new("ScreenGui", {
	Name = "EnkaisyGui", ResetOnSpawn = false, DisplayOrder = 100,
	IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, LP:WaitForChild("PlayerGui"))
pcall(function() gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets end)

-- Один рисунок для кнопки запуска и обеих шапок. Источник: assets/unicrase-crown.png.
-- Данные вшиты tools/embed_crown.py, чтобы для установки по-прежнему хватало одного Script.
local Brand = {}
-- BEGIN UNICRASE ICON DATA
Brand.side = 144
Brand.rgb = "fefefef4f4f5e3e3e4d0cfd1bebcbeacaaac9d9b9d918f918685877d7b7d7473746a696a6160615857595150514a4a4a4443443d3c3d3737373131312c2c2c2827282423232020201c1c1c1a1a191717171515151313131111110f0f0f0e0d0d0c0c0c0b0b0b0a0a0a090909080808080707070707060606060505050505050404040504040404040403040303030304030303030302020302030202020203020202020201020101010201010102010101010100010000000100000001000000"
Brand.pixels = [=[
rqooooppoooopoprqpttttttmhhfacz~zyy{yyy{{yyyyyzyyyzykfh]\aceda`[Y]XXajhkkkottyyyyyl]ahtyyy~t]_~zyyttttoophb^\YVYQHS~YHOatUGLPN^y~~~~~~~~~~~~~~}l
tpoootrttrooprppptttrtttooskkhm||yy{zyy{zyyyyyyyyytqha[TW`eebbbb^ZUWaeefefgotvvyyseZ`oyr~~^[c~yzyytttroohc_[YWSSLTkaXTcedPOOOf~{~~~~~~~~~~~~~oeg
tpoorronollkkooolmmkkkiokotokiktyzyyyyyyyvuuttututkca\TRY`cfcbfc`\Z\Z]`c_^chltrvkjioktt~eW[t~yyyyvvtopogb^]ZUEDMSbfW`o~]\f\Y~~y~~{~~~~~~~~~u]_l~
tvhhrokkkkliihhfhir~~~~~~tttoooopt|yyyyyvutrookkkeb^_^XYZ^htohlhf`abYZ^XPV`bfimiffhkh~~TQ\~~yvyyyvppoohb`]WWFAJVejt][^j[]~y~tzz|~{~~{~{y~~a[^x~~
ttkfmkkhfhmt~~~~~oc[VRPLT~kyztoppoyyvvyutqokhffec^]_ac_hc`ehokkfhfe``]\PERY]`efddfkl~^OQk~txyyytutptnfb^^OP[GOPZqkt~ocu\ezttyy{{{{z{{~~~hWXk~~~~
rtogjhi~~~f^XSPNLJIHHHHHP~kv{|uloqrtwupookfeba_][\`ciptkdfefhfebbba^]YUMBMUY\^^`efpzUNW~yrvuytttrppne_^\UOYTSeSScs~fc~Y^~uyyyzzy~{||~~t\X]~~{~{{
ttofjfrUMJIHGFFGGHHHIIKJO~mtzzzytoonlpkhfc`^`ZVW[ekoqoihhhgb`_^]\][[XTMOADQUVY\_ckeTSh~otttutoopooke_\QS\W]PR~yW[yaWVLRryyyyyyyy{|{~~eY[y~{~~~{{
ttrhke~PGGGGGHHHIJJJJKKKNytwz{y|ytlhgeeb`]ZUOQVaooomihecb`][ZYZYYWYZXOHOA@HPSX[]`ZU\~khroprroooomkea]XRYXXlYV~`__obSIOyytyyyyyyyyy~t^\s~~~~~~~z|
ttthhhyVJJIGHIIJJKKKKLLKNkyy{~yyytiec][[ZYVPP^oohhffc`]]\][YUROLLKMOPGFNB@AIOTY_b`~~fcbehkkkkjkkheb_[Wb][abkbUVf~bUKR~tvyywyvyyyyytcf~~y~~~~{zyz
uttkfho]LLKKKKKKKKKKLLLMM^~t{{yyojfe]WSRY_`e~fceea^]^_\VQLIFDDCDFIKMNFLMFB?ELOOLLORV^~~~vb`abbbbac_[W]hPSav\PPSZaLKl~otvvyutryyyvtr|~{{~~|z~ywy~
tttofikfNLLLLLMMNNQPMMMNLV~oyyulhea``XRTflhe_`_]]^_ZSMIGFGIKNQTW[]ZWQJGNJC?FQUVUTPLIGGHMW~~c\[^_c\OPV\Z[VcUMQ[YZ\Xhkhytyvttootvtty{{{{{~~|yytt~~
yttohok}PLMMMMYbo~~oNMNNMT~oytlkfca_cceka]a^\Z[ZUNIHHKNSX^ba_][ZYXVTMGAOID@DPTY^g{~~[RKFCDHQ[ZSROHJQSU]~bMJS_afklyeetttvttomkrtqyyzzz~~~~yuqho~~
yuuthok~SMNMNOk~{yytPNOONR~otkhkfehklicaZSWWXTMHFGKR[fja^^]]^^^][YWQNC@EDHCBQTY\^`acn~~~[NFCDEBBBDLNPVkVGGV`_bfhhgfkopttqmkhhrtvyyyyy{{{yyofbl~~
yyyykol~WMNNNM[~y~y~SNOONPttpkgihoqkfc_]XTQKFDEKS\c`^_bceeccba_][XUPK@@ACIIBLUX\^befhfb^d~~VB???BMLQQSUKITa_cfikkhhkltttokhcaorttyyyyzyyuofcat}y
zyyyoom~\NNNONXytyt~UNOOOOaylrplolhb`]YXVNEACLW^]]^cffhhhhfeca_]ZWSPD??BEILFGVV[]`cgkogyZKLHB@BFHCFUTQSSRVabehkkmhityuooojk\Wtitttvyyyywkhe__yyy
{yyyoorvePOOONU~~~~~WNOOOMY~hoohhea^ZWWPGDGMQWY\`cfhhkkkjifeb_^[YWRNA??BGINLFRVY[^bfkhtYFBBCEFM^UJLOOWYTQZ`bchkkppwyturoohoVQtenorvyyywkkf_Y_~vo
~{{zoltryQOPPOQXWUTQOOOOOMV~ffffb_[XXQHDIRXYYZ]aehjkpttlohea`^]ZXUTG???AIKNQIMWUX\_efo]MGHHIMN_^R]~YQTQSV\^aehkottwytvhfhekRMhbhkrtxyylkj^Z[whht
{~~{tlto~TPPPPOMONOOOPPPPNS~ceea]YXSIDGRYY[]_a`cehlorttoof`a_][YWTRB?@?@JMPSOIUTWY[_b^SNLNLMOKS^SRUVQSFFV`\_ehkopovutohhf`cOIb^ehkoptokkcaaycb|~
~~z{ykto~WPQQQQRQQQQQQQPPORqbb`[XUMDEOYXY^bcdfhhlikkttoooea^[[ZWUTK?@A?AKOSTSIPVVSSY^TPOPRMMNKJQZWTPRWVMGM_a_efkkotrokhe`\^KE[[befhkkhheebe_h~~~
~y{~yfto~\QRRRRQQQRRRRQQQOQc`^[WSFCKYZYX]bdfhnroecachqoohcb][ZYWRRD?B@?AMQSXVLKSQLMRROTQUSQSQPSWMTUOZ[Y]UMKUh_chklpojfc`\X^GBXZ\`bekkffh^]_t~{~~
~~~~yott~eRRSSRRRRRRQQQPQQQ^]XYMCER[Y\^WYacfkoto__^`afhffca^[YWVPM@AB??ANST[[SISPOPQQPSUWUYYUTXWUbbe]YYVYcTKRfaeggkhfea]XRMB?IQV]ac`afv]]f~{y~~~
{~~{ztqytoTSSSSRSSSTUVY[]``]XUKCHW[[^_`VU^_cgmkgc__cbcdefca][YWQOF?DA??AOSXZ^YJLLORVUPRVXZ^YVUST`deb][VQSW__OPecbeeb\SPKFC????AEIMQVboX]~~tuy~{z
{~~~zuryt~WTVWX[^bjt~~uoga]WVHDP[Y^abb_YJS`^bckfb`acccefec`^\WYIHBDD?@?AQUXZaXJGMORUVUWY[a^]XUWX_aha[YQGMV\`wTP]cbeea^[WSNHA?EMRVY^ccW]~hoyyyz~{
~~z|{}wyy{fel~~fj~vrokhea]WVGFVZZ^bffe^_IFUaWZc``acffcehhb_^]YSEEBFBA@@BRXX[ZRNGKPTUXZYX]abaZ\]ZY[\[ZYHAOY]a`~WQ]ebeeeca_Y_GBVZ]acff^ky`gvvyyy~~
~~z|~{yyyty~~XRXkttpokhc^ZPEIZ[]`cghhf`]NBHRTTUZ]acfhhkhgea^[`MFCCDBB@BCR[YZZLQLHOUUV[Z\c]elbheYVUWOPPBBT[`bbc~[R\cbeecb_[_KD[Z^aeeh~][kytvyyy|~
~~~~~{ytr~~VLMYyvtttoie_[UEI][^bcgikhf`]PAGPLLQW[`cfjklkkec^]YGC@CABBCFDWa\WVMNSMGPUY\^]]^kttkeaSPPHIK@DY[_cdhey]R[ebfeea^cNHc]acekeRVtsptttvu|~
~~~~zyx~~XMIR~~vyyytlhb]WGL_[_bcfklkkf`]ODCUUKMU[\_eikookhcc]KA?@@@CEFHG[a[UPGKUPCG^Y^c]Wajtooh^RNKKWG@G\\cfeekfw\Q\eceec`eRLe^abebRVthhmsstttyy
~~{z~~~[JIQ~~y|~~{wojc]\HMc\`_bfkkookh][OM@FqZNPWX\acekolhhZNF?@BDBCGIIJ^k[VNMXXPJBLa[a]Zackq][_QKO~OAEL^]bhkffket]R]aaccafUOc^beb^`tcfffhkottxy
~y~~tZMLNY~yt{zzz{toh__KNh]baZbe\b^fkf[[OYDAI~`ONX[`bceoohhQPNENIGGCGIIHZa[ZW_f[`pVKW^`beb]^^RSSMR~TBBMMUZeehkhhkekZT``abbcWS`a\U_``_`bbccfhooty
~~o]SLLX~~vzy{yyywokacPPl^cc`ce_UVUZkbbNK~IABIudOP[]`ehloo_[fXMT[HLIFIFG[XU]]hZc~aet\^ahfc]\WSNJS~SDAIULPPT_khhh_a_eZT_^``_[Y^VOS][[[\]^^`acfksy
`XRRROT~mt||zyyyytldbURlaee]bdb[STUV]WSML~O@ACJb~SPY_cefhhe^fcSVlMMLFIEKTRUchc`~hUa]]]bjhca\VKFPfRDCAQWJNPU`pZ[TNXhfWJM[\]]][TPRVVVVVVWXY\]_bekq
SRNMST_yryzzzzyutofcZSfefh`ab`a[WWVXWUMMMeYA@BCG]oYW]^acfffdkvSY~PJJGIMPUW[cr``~a[~ecacf`]a[OFIWLDDBD`XKOSW^ybYPJKRTPMKQ`\WRPPSRQRQQRTUWWWWZ]afl
SQNOS[yyy~{yyztttne`Tahfh]b`f_\[YTSWSRPPM[kDADDPe`~~]\^`bkhfyhQ]~OHHIKPCV[]`h]_~_V~kecee^^[TWUXUCCCBG~UMQRVXU]SKMJMQTTNIKMPONMJGEDCCDDEGKOUXX]bh
OQQZi~~}{~yyyyttmfhY]ohka_a^PX]VWSQTTTTSNV~IDFL~b_yk_^^_kYWo~TSlcJHGKTBBYX\^b^Y~hRi~mffcfWRY~~orWFDDM~TPTTQNNOMLQPQTSOJIGHGDB@????@@ABB@?ACJUY]c
NWk~~|~~|yyyyvtohk\[yhke_`]`QDJSSRRUUVVWLQ~NEGNyeh~mfdZUSRb~ZPa~SFHHOI?DUX\[^bUf~WT~yobfUS`eh{khoLGFTbURVTSPPNOPRSSQQNKFBA@BDGJMPPPMHGIHECA?DTY^
h~~y{~|zyyyyytoiffYhkoh[\\^\fMBDHRSRUWWZMV~QGJJbtYY~~yc[W~~[R`fhGGHLO@AUSVRZZ^US~zSW~zfUScbl~]\t[MLG_VQRWVUSPPQQLPSNHCABEJPW]^]][\]\[LGIJIEA?EXZ
~{~~~~z{|yyyytthfaepkk^\^_`^Z\LEGEOQSXYZc`tUIMHM~ZRS]k~~~t_Xf~~JHKGQB@M~_PTSWVYRZ~tW[y~k~t~tWR^~PLMKu^PTZWUQPOKFIOFCCGOW`^\[ZZ[[[[[YYSHHJLGD?@P[
~~{z~~zz|yyxthb]Xaokoeadccb_]XZGIPEQXVZ\hiyXLOMGJeTPPT]`__^t~]JIJHQG@H~c~UGMSRV^QX~~effyrcWSR\~QFNSN~gWWYTPPLFECFCFO\o`\[[\]^^^]]\[Y\OFHKLKGA?N\
~{{~~{zzyyytr`XUSa`fojjeffc`^[XWDJUPaf^^ya`VMRMIAFOMPTVX]f~`OHIIFKhLDG[t[INR]ZWXXOSh~~oeb_WQQWLCJUTQ~acWURULFKCELTmc]\]^^^^]_^]]\ZXWXGFIKLLHDAS\
~~|zzyz{yyuttt~c\~lolokghfeb_^YYUBI\Wl~t~WcRNSLIC?AEKNOQQMIEEFFEKMQ~HEM~HJU]~^VUVWRORZt~~_WRLCBHOVVTcZ~[Ze^RSEL^^\[]____^^_]\^]\YWUXIEHHJNLHDF[]
~~~~{yyyvvuvtolcbrpomonkhghca_[W_L@I^b[y^S~MSSPHE????@AA@@ABCBDGJLP\[LGGLSWzfWVTTRRSNMKLNKJHGDEMR[[TaTy~~h\TEIbXZ]`a_`a`_^^^[[[YWSPHEHHILQJFGX[b
{~~~{yyyyyyyttokktnmomokghieda^[WtDAJYaXS_TM\UTGE@????????@@ACFLPV`a~TCCTU~~y_YUQPOOMIEGGJMPNHFOX\bS^UYeX_RGF[[]Y^ecbbb`^^[]\XXVSGCDHGHMOOIHYc^f
{~~z{yyyyyvtttotttooojkkffhfeea^X[T@DLUh^]KZ]WSIC@?????????@BDINORRUY~JCWd`ZY[\YTRNIGCFJLPQNMIKR```XSbOUaRIDQb[`]_cfecba^]XUXTSTI?CFGGKOMKK[m`ck
~~~{{yzwuuotytottqookqhheceffeb_^R~F?MPRVKSf^YRLD@????????ACEINPQSTV\hhK_~]VRPNKJHFDBBKMNPONOLNYab_eRYYhQLDHpW_beaafeba^\YVNPQQJCBDEGJMKINcoeefo
~~{z{yzttrtlffmttooij]ef^bceffcbhTVWACWSPOW]^ZSOF@??@?@ADJPUTTSRRT[^b]|~vgpth`YRNIECAACEJNRSSPP^cfb_XMQNQHBT\[feceacb`^\YVTMHJECCBBDIKJIToya]fho
~zzzyyytttk`[Xfoolkhf\acU\bceeccc\RtFAJYUMT[a`SLFDFECCDFEEFEEHJMQSUWZQQ[T]_bcfhtqpbZRMHECBDINMP~he`^QIGOPBGfYcfhec`_^][YVSPHB@@A@@DIHGN[~~WT`kot
{yyyyyytvtffe^ejokjece^]OV^`ccdecgY]PFDPTCJWVPKMQRMEBA@???@BEILPSUWWUXMIWccovto_XWWUSWWQQNJIHGLT]o_YJCI]GBQ]]khfea^[ZXWTRQHA??@?@CEFJTf~[NRcfkry
~~~~~yyythfeYafeohfdb`^^JTa`bbcffffbVMJDWIESSRTQKFA????????BEFIKLNOONMKLUTXYXXWWYVTUWULJLKORRPPPRVVPCCVQEIX]ckifc^[YVTRPMFA?????BDGQ]eaNIRkchoy{
UNU__~vvkcPHHO[khk_V\VPIAFORYacheffb_KWDFSXhc_PKGDB?????@BDHKOQTX]_`a`^^bbb]YTROLJJJGBGJJNLKQ]T[[WVI@OTONH]afhge`]YUROJFB???@??@EOZZ[OEI\obiot{{
PJJHPhy~~ZPEHT]oh`^Y][UQDKUW\abcefkehNMKG~TWb[JLGBB??@DKRYh~~~~~~~~~~~~~~~~~~~~~f\WPKFFFILLORTSXaa]aMUGTHLhbfec`]YTRKCA???@A@?BLX[]QDBMzabhmrw{~
OSPLM]hYYWOGHOU]~QQe]^^fMV`^__afoa^ca[HHTOLa^VPJEEHIEIRY]^`ccfhotvvz{{{~|~||yvtt~~~~~~`WOKILJOZQeoXS~OBNE[^ccb_[WTQHA???@AAADKOV`REAEWh]cimquy{~
NSTJFQRMKPGFJNOUQLLUZZ^\RW[[]cbZUW]a^uKBLDJ^^RMLSa[URTVZ^ek{~~~~~~~~~~{y|~z{~~{yyvtpkhv~~~`RKKTWkkjRTTGINe_b`^ZVUOE@??@AABGOWY[QFBDMf^^chortvy|~
\YQFHLPHDFJMPLHIJPOQV[\YUW[]XTSU[cb]]]XHEDIUTU\~r_][]cuye`^]]^][[[^eu~}y~~{{zytttttwzyytloo~~YRSYk_VONGGa]`_[YYTJB??@@@CHQ[`[QGCGSd_[]ehkorvyy~~
^SOOOVRHHMNPTOMKMRRWWXVVWWROPU^fc]]YUXfKDAET]~lb`[XTPMKJJKNOPSTUWY]fuz{yy{{yurroikor{{z}~~yfbv~cVTTPKMIRb^\[]UKC@???@CKT]bZQIHKN_^[]_Uehkptwxy~~
TOOPUWYQMUVWWSRQNNPTVRSQLJNWkob][[TNQW[QDBO~pjchaYVUTTUX[_g~~~~~~~~{ywwywtutolkepthovyz~~{~ofiet~bPEIJK~Z^^ULDA@??AEMX^^YRLLR^\OXaaacefhkoooxy{~
`XSRTVRRPOW[ZZURQQOLJGEFMY~~c]ZWVUOCEXW\DO~ceitlmtifpt~ytoggklotttttutrptttoofefSSmiowy{zzz~~yymfe~OFFRbaVKECBA@BHR^^\XTQRYhb[\YWabccbccdfioty|~
tebZPNKMRTY][^WSRQPHAAHVlphXWUVURPCAFYY[M^eyb^bcb_]W^^_ffeoihrtttrqlkihjrpojee^QMQbhotwyyytmuphefc_~NFtVMGGECBDM[h`[XUUW`ja]^^^XV```__`___bjpx|~
~|fRQJLMNRUWRSRTQKIIKKL[[ZNOUXXTJF@DKb]\[^a\fc`_]_OO[U]hceUYokottomgcbtkfhcef\TOP[[hgmotwrqol^]c__aZSMPKIHEDKTyy_[\WTXjkcaba_]YUR[`^ZWUSTXX^tv{~
~~_SZRSNOQTQPSOMMR^_QB@Rz_QPX[YRBBDBEQ^_]_aZV[b^ZRCDPP`a`WQRuhkjhhc`h]RQ^e~\URLHJVXkfckklrrfc^`ZVX\eQPMHHIO_~o^^`bZTV]cefea_\\XNTTUTUSQMJGM`otz~
~~bXZYYVVVUUSQQXZPHD@??CQtcUWU]HCCBBEUWa^hhcWT]_QCACGQ[[]LLP_hhfeba]OIPS^]OOQHEGHMKQWccefffh]RIKPT~KPQSOVu~h``ah`UTV~~fdfffa^VHDLOPOKHDA@FW]kw{~
fhZTX[\ZYXYZW]~cPE??@???E~`\UWWCBACBM~oX_fjxtb\^LBCCDHN~NBNTTtdec`VPLJZfWNPOKJKJIHGNTT]ccf`XQNNQ[iQARWb~~hffbbcWSUHRQLSa[XSQSDCFJIFDCA@@CQ]ekyy~
ZaY[^`^]\\[[XV\hZyC@B??@R[mcU]J@@ABB\^Mb\akkof_[HBBBCQ[L@AM~Wf_`YTSOJF^lXOIGKKIFDCBAFRW\c]XWXX[\~GA?JS[kdcfef\SQNCACBFY~VYRLIFJMIFDDCBACQ~yfoty~
]^[bbba^^^][Y]VWtLAC@??F\[kbWUC@@A?G~OAW\^Zfhe[QBA@@DXF??BBMW]cUTOFDGFRVJFEGHGFCABA@?BLbUVY]`fh~M??ACM`XcbiaVOHDA?AADEMVYKFFHJIGEDEEDEDEOckfpxy{
\bfcbcb^^[[eVQU^`CCBABASWoea[K@??@BQyE@FSWZ`cbUI?@@ALQ??@?BRUTYVKBDJNIMkXHGOKDIGC@?????Kk[otpk]UA?@BACPX\cZTNB???@ADDEDEURFDHFEDBDEHKPYo~hhotyyy
`ephfe^]\XWONWchLCDBDCG]]tf`WD??@?CfRBAAALf]_]RC??@ATtE?@DT~akVHHJKKJIHVYSfSECG]VIC?????K[]ee_WE?@@@?CMW\XSSB????@?CCAG]~WIEDDEHMU]\avlfcekotyy|
toohhc_]pQKQhy[RDEDCDDS[rlgaO@????HWFAA@@MXc]ZP@???C_xHDR~~c~YECEJJGGIIK~~OBCCAOkTSJA???AU\^cWI@AB@@?BLT[][C?????AHKEKc~t^eFCDEP~~hep{ffcefkvxz~
oomfb^a]ML^~`YRHCFDFEIbbyob|G????@QMA??@BMVkZkH????Hu_UREVly[EEDDJLJEGF]t~F@CCDXtbceB?@?D_Y`XKAAAB@??AMTpXFA@@??EVWNSahxt~RBBCDT~~~~bWbbachquxz~
mhd`[lUIP~pb]QIBCBEIGQ~ttrh\B?@??CPD??@ACGT^^cC???@QeUG@?FfcEACFGKjNDDN~fYB@BBGYg~YC???@KQ^aKAABBCC??@MUTEAA@@AO~k[ykpytk~I@A@F~VOKGEOc`cfortyyz
jc^ZWMHU~ffc^PB@BCFIJhtyyi~M?@A@?HE????ABBRa~R@@@?CbL@???J~HA@CEIYyVBF]z^M@@AAM~lMB????CHVzVD@ABBNF?@?JXQDA@@ACHMVXYcfffe`C?AADFDCCAIk^^cfhkowyy
faZYFGa~fkefXKAABEHIQ~tyyh~E@DB@BMA?@AAAA@K{~IAAA@H~F?@?@ZO@@ABFW]ySFO]nZF?@@ChRE@?@??CBIo[PC@AAD~H?A?IW~N@BCCBBBBDINW\e~Q@?@A@BCDCH_oe^bffkoky~
e\[FH~fehkeaWIBDCGIJ_t|yr~VBBCBAGNBBBBB@A?D~fDBAAAPYA???FcB?ABBQ^u~ROW~aVB?@?DHBA@A?@GFF[cVI@AAAOyKAA@F~t\NGDCCBBA?@AEY[HA@@A@ABDFIPhc\^_acffho|
^oHH~`cfhec^\EDEEJJO~t~~h~JBCCECJLBCDCDA@AAXTCCABC^K?@@AQH?@@?Hhf~~f`~tkP???@A@@AABCMQNXl[SBAA@F~~NDBADJIN[bNFBAA@AA@?CPA?@BCDHNSWpt\X[\]^^_ekty
~MH~_ekkf`][PDFFGKJ[~y~ytcDCDDFDPHCDDDPF@AAMLCCCBG~D?A@BRA?A@AWf~yyy~qa~G?@@AAABBDLWW[ca]`H?AAAJKGFDCCCCCEPtYSPLGA?AAA?AEBCBDQ~~yfc[UUSRSV_bghpy
QItfkkkf`_TXGFFGJJO~t~~o~PCFFFGIYFDDEE]LBCCFHEDEDOUBBA?ENAAC@H~k{oz~h~~TB?@ABABCI~~^oitkUP@?ABCCBCDDDDDDGOXyt`YW^\MBBA?BLCDDETtfltoUQQQRSSNNYtep
J`thkkfc]WPPCHFGJHT~u~voyGFGGHGNUFFEHH~UDDDDGHFEEoJABBBKIBBCBS~tzkb\eWG@@ABBBBCFGKcyo~]KC@?AABCBCDEEEFEN_fkyot~hf~KBBA?BGEFFJa~~~tYPONJHDAES`[bh
a~oomie`\NSHDGEFHHbo~{h~VGIHIJIVMGHKIM~cIFGGGHHFJ~DBCCCPGDDDEfuweZQLHBBE@CEEEDEDFFJ^ZQHA@ABBBCCEGKHGGHFP~t~ky~X^XHCBAB@IFFJHQoYQMJHHGFDDBEP~SQ[e
~tyvohc^UJUDDDEGFN~k~{~fEILJLML[JJJLJW~aNIJGFGIHSYCDEDESFFGFIy~~YLECCEVGBCFGXIFEFIIHYcNDCDCDFOV_h~NGIJJNhyt~[QROGFEBCAGQHILJLKHJKLKKFCEDDLUky[Zf
wyvtke^`LLLCCCFFEWvpoaYHFMLMOKNUIJLLKh~^RJJIHJJHkNDFGEJSJIHJL~ePIHGEEQQDEGGK~_IFHGFEFZVQEEEEJ~~~ktOELLKLZkhVOKIJIFEFEFaLLKNNKLLOMJJFGGFJZ~~~^Y_f
ywtoke^YLUEBACCBDbffZPGIMMLMOJTOJJLHO~~_RKLKJKIJ~JHFJFQQJIJMJOKIKKHDFWMGGKHOyycIFFDDCDZKFEGFWtt~y~VFLKMKXfWPGHKLHHIFF`YJLLKKKJIIHJJHLJGGJSyv[[`c
yytokc_TWTA@@ABCFc~XLGINLKLMLJ]JJIJEY~|kRLKLLLGP`HJGJFfNHKLMMLLLJGEIb`HJJLHY~t~{KDEDA@CHIGFL~p~~{ycFIJJI_kWFEIKKKKII[~PILKKFFFGFFIIIILPTYb~h\]`e
yxtohc]W_J???AFIGJJFHIKHHLLLKOWGIGHIytw~UIJLJKGbPFHIFH~QIMKLMMKJGELy~QGKMJIyy~yr~HBEDCCBGKG[yyyott~JGFGFjXDDFGJMKKQYcvHGMLECDEFINPRSX`h~~~h]^bht
yvtoie]XaI???@DFIGEGHHFFIJJMH^NDGHEP~ty~\NEIJHI~GEGHCM~\ILKKKJIFGRoc~KIIIEP~ty~{h~HCFDCDCNWvv~optt~PDBIVPCACEKJIOV_k~WGJGBBELR]~~_]bhpy~~gY^eeju
yytoke]aTKA@@ABCDHEEEEDFEFLHM~GDEDE`y~vufWIEHESfFECGEX~~RILJJFDJ\oo~_GHEIHY~|~{g_^~HDGEFGEX~keoyuy~\EDMSABECEFIWhk~o~KBCCJV~~~~yo~~~~|e[aZW\ehoU
wwtpjfoHEOHCBBABCCDDCCCBCIHIo[EBCCJ~o{fp~_WFEI~YGGFPJoyy~SKJFFR^`yy~WFEDT\w{f[[\^_buJHIEGHCV~ckuzst~EFKDJTG@DP~~y~yuaDEPo~~yotywy~~~~y^V[bbh`]hS
uttooaKHTlUCBDBBBCBBA@@BEEG_~UDADC[yyfb|yh~NAM~UFHRcQ~t~y~ZTT^ce~~t~SFEM~vy~WRV_bw~yvJHHFFCCXdty~ae~IGQ\~PBFX~ty~~~~[S~~lhtysy~~~f^]`eyypohfRROI
yvtytUQXW_tHACBBAAA@??@BGMWfyQDEFH~k~]fkloyXBR~NFNoh`lvp~ffohamz~~t~JDL~tru`PTf{kYbyoeKGOECDHVZ~{^]~LL~~SEN~~oy~~kf~~~kmkfh{~~]UTTWaotuho^j[PIEE
yy~c[YYUY]oZCCBBA@@???BMUX_k~OCKIQyyh[_\wt~|IZ~JJY~zbiphore^^ct~feohEOpyy~kbe~~y~eV]kocHM]FGGMRW~bX~SQ~TFS~tt~~a^^b~toibftfXQMPT^o~~yty`TR[QJFDC
|y_XVUV[`_c~SCBAB????ERWYoyo~KG^J`~~\[koyckv]k^HZzorh]bk``b]ci^UUVsPG~uy~VPt~tzzy~fTVuv^GWfNFFPRX~WyfcXHV~oz~cTWe_cvifl\OJGKQ[~~~xvyyv~]LMQPOMGG
{~`[UV^jc`_f~TFAABEGDLU\lkt~oHNbQ~rzekytv]Vfh~PK~ehtZRe_befXRNNORW~HRywz^X[ywz~|~vyhPU~~VIf~SFH[R]~t~aP]~o~z[RY~t^\~~`PGDJUy~~ootvyyy~h\QRUTPOHI
~~ojX\yfea\^d]bOO]XQQU^bfxpyVG[h^citwtoog~RTbtLUkf^XQS`^\UQJJKLOWmXN~~mT^~~y~~{~~}yukRV~~QQy~ZIHeWky~ak~u~h\[o~ty`bbQKKRc~~jotuyzlttv~kb_X\WPPKG
yyrcckjjfb^Z^hTRWVXXZ\aeoh]tOK~z_`rkkmkkfo[Qe[P]^YTV\XRNKIEDJOWht^[a~hRY~otz~~{{~{~yvyQU~~Vbt~mJIyky~~~~~k`h~tott_TPQ[~~eemtyt~t][rot~~~fSbYNJFJ
zygfgkkfb`_[Y`nQNWXZ]][aWW\~KT~w`_fhhhefc``VX[SUVQTSMHFFFBCMYqyt`^~~kQW~t~y{~~{{z~z~zt~SU~~v~vz~KJ~t~~~out~~tokot[We~ofkoptyyy~~^etky|v~[MYSGGGN
occfkkfb_\[]\R]fPRW[\USUYX[]IftyhTcfeca_^\ZWURNONLFCCCCDFJXfbeitkp~kRW~o~~z{~~{~z~~{~}v~UX~~~|~t~ML~ztkotyvttkkkht~okotttttttt~YXyos||zjPORLHKIK
`acffca^[X[SHSoe^NPOMOSWX[hSO~huWTkaa^\ZYWUSPFCDBA??@CIQ[e^`fmrtyutTX~t~~{{{~{{~~{~{{~~y~Y]~ttout~NQh_tzutvpoa`ijooptttttrtpop}JP~ft~~~ZSVPJPTKK
_bbbbb^[WSKBL~kluXPORNP[^thRYyhb^a_^\ZXUTQMGC?????@DMY`^]`fjmtwyyy\\~oy~~~zz~{{~~{~~{{~{y~bh{ygf~v~SVlytttrhqXWkhlotuttttrolhzTLRZ]o~o~YRVURPTOM
a`bbca[WSE?L~ek~kYOPPLTqof]Wck_`a^\YWVTPIDA?????AFP\^[]`chkoruyzykk~tyy{~~zz|~~~{{{~~z~~~y~ff{~yht~thyqtookepTShfhmtyopyolkhckQSKO_][WWOR\]YPQPO
^`bcb^YTE?H~aky[QPKLOWyfhc^cb^[^[YWVSKEC@?????AGQZYY[_behjmtttyyttvouutvytyyyzyz{{z~~yyz~~yyoyy~t^bhh~hokgfakOOh`ckompprhhhftbSTLHOQXRLRW\cYRUTT
^`aa`ZYL?BhbekfPMOKKhkaee^_^^X[[ZVPIDBA@????AEOVWWY]_behikoppoooikmltooohkotvtuxwty~yyyz|~~yy|~|yt[ebofgfc`[`KJ^[_chjkkkeefkfQRQLFEIVUQY][]Y[^[Y
^ac`[YPA@L~^c`WROKUyk^]_][]]_a\RKECCDDA???BFMTVVX[\^bcfhhkkjihhhhhhknfpQTkeroooosotxuryyyyyyytWhyyykachfhhc][DD_\_cffgffa^c~SJSOHKILU^][[]_ea\][
aca]YSB@DTb]^VUPQVkca^XZY[^ZRLIFDEFGC@?@CIOTVVYYY\^`bceeeecba`__^`afceTMPYbeheecceefghkpqxyy|t[o~yy~f^he[UOIC??CIOTX`ce_Z]^^MSTLLSQU\_[X]flh`ehc
eb_Y[D?EDOkXWSPMY\[^ae]SNMLHDEFEHKHB?ADKRVWWWYST]^ckot|~~~~~~~~~~~~ht^IKMLeoq~b^~~~~~~~~~~~~~y~~ytttofkf]WRMHA@GMRUY`f`[U\fNIVSKSZX_bhd^fkehkkfe
ea[]I?CHDEQWWRPU[[\VPLKHGIGGFEFKJFDEJNRVVWXYY[STa]ZWWVTRQPNMLJIIGHKTUIFWYHKWTNMLLMOPQSUWY\^achtpmlkolklkfcb^fFE^[a_]^^YWT^WEJQLL[]^^ftz{{lhtrfff
b^[RADJGEA@CFFHHFECCEGJMKHGECFHHIMTYWWWXXXZ[\]_`^]WTSSRPONMKIHFEBCFRODFufFDPQGIFDEFHIKLOQRTUX]fkkkkklkloec_\^KKa[^_]Z[WUX`GDSFFPc`bf~|yu{~|yyhbc
a[ZFDPLFD@????????AFKONJHFBBDHLT_a[YYYXY[[]^^^^`acky~~~~~~~~~~~~by~h|S@IH@Rth~[V~~~~~~~~~~~{tlikkfftkokpkfc_cNNc^`_]VUSUYMCIIDIX_]`~y~~{~zywlee^
^\ODOVNHC@?@@???@DHKMMJFDABIP]ze]]\[[ZY]]^^^_^__beeeffhffeccbaa_bcbf^~M@@N~_ecefcb`_eefhfeeeffedk~~]hhkkqkf`_QSc`b_\SPRURBBDCFVYa`f~{{z{~ythba\N
\[FHWVTE@?????@BFLOPLHEFFM]~~f__`]YXZ]\]_`_```^]ehhklooooookmmolkookf]~CD~^imorotmhkokkhfffecez~bRJFXtfholk]\UT^a_YSQLT^FADCBM^Y`hhcy~~~yoh`_YPJ
\WINWVULEAACDGJNRONLJJOW~~hbdeab_\YU\]]\`aaaa^\[]hhmooroqsooottttttokbyNPydmtuuzykkhhhffheck~yVMGEEDL~bfhph^aZY]^ZVOINYJACBBG^\_hhcftyuttob][RNP
[]TM^XNJEBDIJLJLLLNQZy~yef^^`bbba]YY]]]^`caca][WZkkoorrookooqttuuvvtqookkoptwz~uhhgffhfdf~~]PIFEEFEEF_ffhkeca]Z\[VSHJWM@BB?C[`acohhyyqY^lb\\WQIJ
`_hOLLGDBCFFGHKPT`|~yfkkac[Vhfgcc][WW\]^ab`ba^]Zekkpplookhoosttyyyvtwvroryuy{{keffhfeem~mTKFEEFFFEEEDP~befhfb[Y[UVKGROABAAANb_dhrytohb[Z^][[YKDL
ieebNLIHILMOV^w~~ofoyf^U[ekWU~ehe`\UVY[_]aa``\akhfhkjhhlkoottttvyytyyvzyyyy{~offhgefy~^PIEEFGGFFFFFEDGhbbbhc_ZWUQHDMOB?B@?JY[`eoyyvtc__^`[W[XHHZ
olho^W_etltytfecfty\WZ[[aefo]Ztjfe\VTU^YY`\\ZX]bdcfie^^bkpttowrpttstzyz|y{~~rfgffm~oWMHFFGGGGGGGGGFDDCSo__bb[ZRNGAJPB?A??E]\`cjltttme_teOLPVPGPj
wtpjt[VY[]_accbecWRRYcffcahk~TT~chcWSPRMU\XXV\Y[ce^[Z[`akotoowklturtzyy{}~~offfehaSKHFGHHHGGGHHHHGFEDCI~]]\_]VPE?ENC?@??BRY^cfikpthbf~VFACQVKFSV
zyuwotfa`aba]^`VPPXilfihfb`kryWW~efYPOMPUXVPMUW[`aWVSU`\^koghutvyy{{y{~~~~tffheihLIIIHHHHHIIIHHIJHFEDCDY^\Y]WSI@CMC?@??BPV[achhkphckoMB??GaWIGUJ
|yytwtttog`bfULMWkvhkookkkf^io~RRt]\ONPPOSSRIJTQYSOSOW^a^[b\_vyxyyy{z~~~~thhfiko~PKLJJJJJJJIIKO[XHFEDCBLeYXUYKBCMC????BPXZ`behjkkj~WF@?@H^~WMNSF
yyyuwutmhf~RFGOc}hjoooqtokkbZkoyPMYYYMMPLOOOJHFGONGEN[d[WUY]]qytzzy~{{~~tfhhhkyo~\LLLKKKKKKNUf~~zKGEDCBD[XTRNFJIB????APYY^befikhupPC??AK]fu\TW[R
yyyyypo~wUJDI]~hhmotrrprtoffeXftyNGKXPHMGGLQMHABHFBBITSNQXVYytyyzz{~~{~ohfhhhyyww~PLMLLLKQ^~~yro~SHGEDCALTPLLPLB????AMYY^acfhkko]KA?@DP^_c|k\atp
yyyyo~~TJFIX~kehlortttoorofopcR[|yQBCNLDDEIPJDDHDAACIHHGKX_^tisyyyz{~~rhfkhky{vyt~XMNMMMLR~lq~{uvbIFEDCAESLKaMA????BOWY]`cegkhoZIAACHT]]ct~~eatz
yyyk~VHEKX~uckj`ootvttqoook`khXNWovUB?DDBCEFGH`K@AADLLHBIU]atmrt~~y|kkhihhtv~~vuyykONNMMMNc~yeetk~NFFECBAMPQI@????BNXY]_bejkko^ODFKNV[]e~~~{yhfc
{ut~NBFU~~ejpqlotttvvttpu~[eSYhXKQoc_F?AA@ADT[bD@ADIPPJMOWejmpo|ickthwkfhh~~^h~yyt~UNONNNMW~k^aektYHGEDBAHQC?????ERVY]_behkkkaTLLRTWY^k~~{~{|~yo
w~~JDO~~imtttoktttuttto{tWar\c]UWKMa^`K@?@CS~]VAA@CJVJDMOSbfekocPS~uRMRVkwyVQk}yyu~bPPPPOOQtteehu~~MFEEDCCB?@@?@GZWY]`beekgeg[PFKWXY`y~~~~~~~z~~
~]KJi~ootttttqutttttto~kQZte^_bf]SMJU]^QCI[[Y~J?@BBDFKLDO~ffcocWQJJNIEOZXbaRYm~yyyw~UQQPPPO[yoy~tYRLHHIGB???@?BNWZ]^acehufcf_[LCM]\ay~~~~~~~{~~z
_QU~~iuttttttqtttttur~fOWyf`X[Z^]W\LGQ[Y^fWR~K@@AABA?CIKNRPNZhwZHHJLPMKS`qXb~y~~~yt~]QRRQQPT~~eWQNMLMLFA??@??EU[Z^`bdefcUbbc`^NLY^eheim~~{~~~zu~
cy~mxyutvvttttttttyt~dNV~ek`[\WYZZRNOIM^^b^cM??@@@AABABJKHFGWUPJBEQTRLEMPQYXp~v|zyyytTSSRRQR]UQQONPQKB?AA??ADT[X]`cefghc[bfl]TJNV]~zha]k~{~~tego
~~v{yywyyywtttttttt~`NW~flfefccVROLPRRVhheebND???@?BDCCNOIKLKOGCFNMMJECEKPVWSY~~{xyt~[SSSSSRQQQQQRLD@?AA?@DKJM][\`hhhhecfiYPJC@BK]etb[[\k~yec`\f
{{{zwyyyyyxytuywyt~`OY~folhfhcmVKIKNPTzof`l^[[MD???ABCFNUPLRJNMIMPPLHMKDITX]MUkZoyyyyiUTTSSRQQSTMDA@?A@?BLSPLMZ^^^elfccflQDABA@CM\]ovaa[_ta]]VZP
~{vvyyyyyyyyyvyyu~bR]~cophkhfa]QMQQRakok]hLMV\^\OEA@ABCHPLLQKIKONOQOOSOKFL\fVRMTh~yth~ZUUSQRTRKC@BC@??BIRSRSSWY]_aeocck[IA??EJNSX[]h~pe_^fb[UVKC
{{{{yyyyvyyyyyyvzhWa~_eyptoohkYSPV]pzt{^\TPMKMU^ffRHCBCDFGIGGILMKPTRTSQMKNV~[LKQ]Y\eeybUXWSNGB@CGD??BISUTWYWZ[]^]^]]``OD??@HT]eccfdfyZRV\h`XWLCI
zy{yyyyzyyyxyyt|r^k~]a~tttookca\WY`eik~UZXY_PKMMR[eoYNHEDDEEFGHKKPUTUTRONIHMKOY^[Y\w~~~YNHDA@CIHB?CJSWVYYZ[]^^``^]ZZSGA??BL[a`ckv~yt~MELX^\]QJOz
zzy{yyywwyyyhSoyhp~][~uvttptkobPZ~efh~VTkc`[Te\PLLQV`~y[PJGEEGHJLRONTTSRQLHKOU^b`~~e[RNIDDCEHIEBDMVXWZ^\[]`aabb`__YOD??@ES^YYZ]w~{ytVECLX]\TQX~~
~{yyyyyzyvr~VO~mr~\V{ttttttm~bOWechyhRPba^[cyh`bfWQNNRYe~~^TOLJJMONNRTUONQOOLPVNLMMOPRTOEEGIHFIPYZY]_^^`abccbbbbeXMD@ABJ[YVX[XSV~~mVKGKV_SMQ`~y~
~~{{yyy{{vryMN~k~aUovwttuypt^LTyhkyy[Ta^]VT]bogdaff\UQPQW[f~~~f[TRTRQPQROQNNMLOOTUVYcPLJIJLMQV\[\^bbabccddeeekleXPHFFGPYWWYbk[QS]aZQMOX\LEL^~vz~
{~{yyyyyyq~YLT~ycVh~tyutxvr~KVyrot`bbyea`aW]kmoffobcoh\URSTV[b~~~~~~~xy~~~~~~~~]SNJGIJPXYTY[\]_eeccffghghkttttrZTQPRPUWUX^iy~f[\RNNNRZVIBH^~y~~~
~~{yyyywut{XQS~mR]~ryyuuyo~OLb[ryfa]bfffegchfkolfX^fca]ZX[OOPORQQRVXW][XTRONIFEDGGJJPa~t~c\`fjfefhhhikooyyzytyeXSQY[WVV[boyzz{mfVPPSVRKFKc~v~~~~
~~{~yyvt~~tWNS~\`~tyyyukt~NIS~]qf`[]tkkkgfhkgkk~VR_fha[W[WOVUSQHCEJLJJHHHIIKIKNRZX^~~~tytoookkkllkkkry~{yzzytyaWJKW[VW^puvyzyy~hY\_ZUQPV~~wzz~~~
|{vutvt~aYSPNVZZ~tyuvt~~yPLceTYhXY]yooonkkookkpkXfhkc^[UWOMQQUVMHJQQLMMQYZj~ytw_ckyvpvy{~uomtrtpooyyzzz~yt{~thbOEK]\Yayyyyzy{~oRSht_^at~{y~~~~~~
{{yttt~]PSQOOR]ytywwp~\NQP~~MLY[T]~oqtoookooki{Y^ohhbc_X]SS[SUY]WNONNOQUWXWVX^_al{yy{yy{fytqttwtv{yyyzzvy~t\Y[\MHTk]^t}yyzyyylUILhvft~~y|~~{~~~~
~yyvo~cTUYSTSW~tvywr~YQPYffKKXPS]~tttrqtttrokyaVthjfcfe^bhaaYXWWYORRTZ[_fbZW]ci~~yz~~zyU[~vvyy{{y{yyyyt~~XMNVZULOfh^a_`o~{~yc[SOV~ffy{~~{{~z~{z~
~trt}fW[]^TZ`{yyyyr~TM[eh_HJe~~~~txyvttttttts~T^thfhgfhktofeteXTRMTUW]_^_fahuu~{~~~~z~]Y~yy~{z{{{zzyvy~^OICGWeRHP{ff^TRYl~vaYWW_~fet~{~~{~~~|z~~
wpo~hXZ[Y[UXbpyyyt~WNWc[WJKe~lrrouwyyttyuttt~ZU~fhgihffoolkothcPJMV]`_ccbkkw~~z{{~{~~tb~ywyzzzz~~{yy~qTHCEKTfbPIQ~iwXNPV]k_XVY^a^ak~~||~~~~~zz~~
okykZZZWRVUX\tytt~[Q]c~oQO^]yptvtyvvyttyyyvyyUekhhhhjijoosrtum[PNTY_bcehkt~~~~zz{~y|e]ttttzzz~~~zy~~^NEBDOe~^ULLToz~lWXYWXWVY^]Z^t~~{yz~{~~{{z~~
othZ][ZVSVYXYtyxqyVYb~y~~jW`~uvvtyttuvvvyyt~Y[yffhkkloptttvwy`WTVXX^acfky~~~~~~{{{tt^avry{z{z}~{{~oWJDCHSh`]ZYQQYb~{~yhZTUX[^\[`w~~~~~{y~{~{~{z~
xr[Y][UVTV[W_ytyt~\MQY}oVW[yuuyvttyuuuvyyyycShfhfkkktptutuyytb^c_b_b`fky~~~~~~~~~ttktyoy|{yzyyyzy`TMGGN\bYX^gycZ`k~~{odVRVbc][b~~~~~{~~yz~~~~zz~
m\]][XTYYX\_|vvv~bMMbZ]VTYtyvyyyvvwyyyyy{~~[^tfhkokouvx{y~yyohehlh_ack|~~~~~~~~~wtpotoy~~yzzyz~t\ROONTe\WYax~~yffdba_hZOPW_^_h~|~~~~{~~{{~~~~{~~
^\^e[Y[Y[\]t~vv{]KPV`oTTXwyvyyyyvvvyyyyyy~cZpffhknootuy~~ytyy~wrohcek{z|~~~~~~~tptputy~~~~{~|~{`RNQV]eYUXh~~~~~~l^ZX[XLIRYZ`l~}{~~~~~~~{~~~~~{~~
]=]
Brand.bands = [=[
?~A~BvCkFkG~J~KkLpM~U~VkWWX\YkZc[_\Y]_^~
?~@kB~DcE~F~GcI~L~NcPPQRRZSTT_UNVSW~]~^k
?~@kA~G~HcI_J~K~LvM~S~UcV_WWX_YkZk\_]_^Y
?U@kCkD~E\FZGkH~L~NWOGPNQ~RcS~T_V~[~]c^~
?~AkB\CTENFMHJILJkK~P~RcS\T\UcW~Xk[~]c^N
?G@\BgCkDWEWFkG~I~KkNROTQ~SWTkU~Y~[_]~^~
?~A~CGEGFIGIILJcK~M~Q\RSTkV~WkYV[O\Q]P^J
?BAWC\DkE~G~IkJ~K_LVNcOZP_Q\RPT~X~Zh[~^~
?~A~CLDLGPHMIMJZK~NcPVQcS~TcWNYKZK\Q]L^K
?D@DATBRDPEPFRG\H~I~JUKUL_NUOSP\QUR_S~^~
?~A~BZCMDNEYF~GkHOINK~PkQ\SMTLUNWWZk\\^C
?F@EAWBcD\FPGKHFIDJHKQLYMMNROkQ~T~VkW~^~
?~BcCODNEYG~HQINK~OkPTQJRFTYUkW~Z_\V]D^?
?H@IB_D~E~FPHBIFJIKRLTMQNkQkT~V\W~[~]c^~
?~B~CQDPFTIOJQK~LcMpNWOKPJR\SkW~[Z\P]@^@
?K@OANBYD~EUFHGHI_JVKTLNMRNkT~VQW~Z~\_^~
?~B~CUDQGPHQJPKcLkMNNHP\QpUeW~ZY[Z\F]?^A
?N@WANBRCQDTEQFSHOJULUMONROcT~VIW~Xc\c^~
?~B~DSEUIWK\LKMINWO~PWR~U_WkY_ZY[O\C]@^@
?P@_BLCQFZHVKkLWOSP_RcSWTNUCV@WJXSY\\~^~
?~C~E\FkI~J\KKLNMkOpPUQJRWTcYcZW[E\D]A^A
?S@_BICSDYGcIZKYLHMLN~PVRkT_ULVFWZYk[r^~
?~BpDRF~I_JLKQL~OkPZQDRNSPTZVkYkZI[@\A^F
?Z@WAMBNCIDZH~JNKNLCMQN~PkQWT~VQW~YZ[~^~
?~@~BPDkHkIPK~L_O~P[QIRFSZTRVkX~YWZG\D^I
?\ATBZCMEkGcHZIRJVKJLFMWNcQ~RYTkVWW\Zc^~
?ZAPB_C~GvHWJ~LcMVO\POQTRATWUUWkYc[Y]G^J
?UA~D_G_HLJMKCLQMNNZO~PURYSPTcUjWUXY\k^q
?P@QAcF~H\I~KZL_OTPOQYRESDTZUvV\Y~[\\J^I
?T@kC\D~F_IQJCKGLYMPOUQMRUTKUKVGXD[F]\^k
?Y@~E~G_H~JcKULHMNOWQWRLSKT~V~WZZ_\H]H^C
?XB_DkFWGcI~JJKMLWOPQRSFTDWLYMZG[E\B]D^Z
?~D~F\GkJ_KkMGNPOYQ~SJUVVYW~Y~ZV[I\L]C^V
?W@OAWDkF~HZJMKVLYNRPFRJTYUkY~ZM[J\K]A^M
?~D~F]G~LcMLNKO~Q_SPTCUCVIWMXLZE[H\S]K^P
?NA\CSEZGPHGIHJVLcNVOHQYR~X[YPZG[K\L]E^U
?~H~IkKkL_M\NEOMPkQURTSTTDU?Y?ZD[M\V]_^E
?R@~CPEGFLGNHGJcKWMkNLONP~U[WZXHYE[M\K^~
?~F~JcMcNNODPVQQRbSYTEU@V@WAXCYHZM[R]c^Y
?c@_BPDCEEFLGPHOJ~LTNGO_RcT\UTWHXBZJ\Z^k
?~C~EcHkIZJZKkN\OGPLQLRUSRTLVBXBYD[P\U^P
?Y@kB_DSFHHLJkKMMHNMO~S\TWVAW?XBZR[W\W^~
?SA~B~DMEbH_IJJKK_N~PIRYSSTIUAV?W@ZO\W^U
?\@_CPEHFLJZKHLMMKNWO~RVSKU?WAXMYSZM\_^~
?P@KASBWDHEVGTHbIRJSKcNcOWPIR\TIVHWUX~^~
?~CkGNHOIZJkKZLIMLNcPkQTRDS?T?WPXMYG[~^~
?V@LAOBICJDPEKFMH_JUOcQCRTTkWSXSZZ[Z]~^~
?~F~HYJYLJMVN~OZPJQAR?SCTLUUVQWJXNY\Zk^~
?V@SAUBPD\GNHJILK\M_NKOPPQQJR~S~WWYc[~^~
?~A~C\D~I~J\KILNMcNMOCP@QDROSZUSWWXk[~^~
?~AMDVGMHEITJ\KSLYMKNBOMP_TcUPW~Y\Z~]k^\
?kAYBNCZD~G~I\JkNFOJPVQ~SZV~WYYj[T\U]~^~
?~BUEUFPHAIDJ_LUMCNBP~ScTPUBWkXNZk\k]P^R
?ZAJBIE~GcHQJWKNMSNkP~RSS_UcWHXN[C\P]~^~
?\E_FSGAH?IDJ~KkM@OSQ~S~U@VHWGXAYQ[Z]H^W
?M@HAJCADCEQFkI_JCKCL\NvOVQCRCTVVHZB\~^~
?cDSEcGCHCJ~KXLBM?OJPAQQSUTAU@VOWBZ[\G^N
?RAEBKD?EAFPH~J?K@MkNVOCQ?SFTWVEWFYR[k^~
?pBRDcFDGDIkJ~L?M@NKP?R~T?UBVkWJY~[D\M^M
?~@CABBYC~DDE?G~IAK?MZO?PBQNT~VAWNX~YW^~
?~AMD\ECFBHVJ~L@NCO?QER~T?VJW?XIZ@\`]F^Z
?O@?BZD?E@FNGYHAJHK?MTN@OAQPT~V?WDYEZY^~
?\@KC~EDFEH~JVKCMGNCQARTTAUNVAXJY@ZB[Y^~
?F@?ACC?FcGKH?JYKAMQNMPAR@SITHU@WDYVZc^~
?OA~C_EEGUI~KDMLNDPJQARHSDULV@WDXDY@[~^V
?B@@BCCQE~FRGAHAJELCMFN]O_QJS@TDUCW~\P^~
?\@~B\DFFIG_I\JIMMNGPWQFSGTMVBWHYDZ\[~^D
?B@EBEDcELFAJILIMcP_QMRBSBTHUHWTZG[C]Z^\
?~AkBUDCECG~IKLPNJPcQLSITQVFWMYJZV[O\E^L
?EAWBGCEEPFEGEHVJYKIMYNcOLRDSNVLYHZE\~^_
?~B_D?FKGPHILPNIO_PkQLSKTPUHWQXJYM\I]Y^K
?IA~BVCEDBGNH~JcKILHMVOGQKRTSUTJVEXL\k^c
?~BVD@FFGEJHLMMDO~P~RFSNTLUDWgXLZG\k]V^F
?J@cB~CSDFEDFGG_J~KIMINBPPR~SGTFWkZ~\\^~
?~@~BMCQDBGCIBK_MBNVO~Q~RGSRTKVZX_YP\~^G
?kAVC~DWEIGEH_J~KOLMMQNGOSP~R_SPT~X_\~^M
?~AVC~EAG?HAILJ_KkLHMLN~Q~RUTNU~Z~\_]L^_
?k@\B~C\DcEUGIHJI\JcLYMPNcP_S~URX_Z~\T^E
?~AZDkEJFFHNI~J~LOMcP~RcSTUkWkYOZM[T]V^k
?Z@kC~DWE`FVG_HNINJkLYN~OZQcRZTMVkZ~]Q^J
?~DcFVGgI\JcKQM~NcPkRYTZUTWIXFYJZW[e\k^Y
?~D~EYF\H~IQJSK~M~NkP~RWT~W~XcY~Z~\V]K^I
?cBcDNE_GQHQJ_KSL~MZOjQ[SFUAVCWJY~[~]Z^~
?~E~F_GkI~JUKYL~N~PcQ~T~UkV~WTY~Z~\P]M^M
?cAkBRCDDTE~GMHPIcK\MkOTPKR@S?TCULV\W~^~
?~F~GkH~J~KbL~N~OYP\Q~T~VkWQXNYZZU[T\\^Q
?_A_BCD~EWFMGQHkKkLZMPODP?Q?RCSMT\Uk]~^_
?_@~G~HkLkMcNcOKPNQcSkTcU~WPXHYMZV\_]\^\
?c@~AFBBCZDkESG~IRJQLGMFOBPEQORYWc[X]_^N
?Q@_BZC_G~J~LkM_NQOCPDQTR\ScUWVOWOYZZk^j
?~ADBGCCDFGGHKIKJEKCMMNNP\T]WUZL[H\M]N^J
?J@NAPBJDPFWHcJ~N~OOPQQkSWTZUKVHWMXk]~^k
?Y@IASC?E?FBGIHKIGJEKMLZNcPZQ_TcV~\~]k^F
?F@kE~I~JWKWL~NkOVQkRTSTTNUCVEWVXj\~]c^T
?V@OAWBFCBDEEIFPGQHPJ~LkNYQcS\T\U~Yk]~^Y
?Z@~DkF~G_JEKIL~O\QZRLSPTCUAVNW~Zc\k]V^L
?~@WALBHCJDPF_H~KZLkMdNYOYPbRcS_V~XkY~^~
?~BkD~EYGGHEJFKELUM~O_PXQJRLSCT?V~[k\\^K
?~@~A\CpE~FZGYJkLZM~N\OQPSQZRVTkUcVZX~^~
?~BkEGFFIHKDLJM~O[PFRDS?TCU\Y~ZW[D\N]L^P
?~CkDQEPGkI~LcMUN\OQPOQSSLTSUOVRWkX\Z~^~
?~B~DIGKIVKDLDMWNYPER?SCTVUcX~YLZ@[E\_^N
?~A~CMDNE_F~J~M\NKPIQIRMSDTEUBVJWMY_Z~^~
?kB~DMFNGcI~KELBNROMPCQ?RBSUTdWcXGYA[~^k
?~@ZAJC\D~I~LYMRNYPAQARISUTBUCVNWGXSY~^c
?pCkDPFNGcI~J\KGLCMDNKOAP?QDRUScVkXIZ~^~
?\@OB~H~IZL_NPOYPJQFR_SMT@VHWIXUZ~[R]M^Q
?~@YB~C~EPFPH~JWKLLGMBN?O@Q_TbV~WKXVY~^~
?c@~G~IYJ~MXOLP_Q~RVS@U@VBWIYLZR[F\K]L^G
?RApDcESGRHWJOKHLAM?NAP~Q_U~WGXZY~Z_\~^~
?~F~HYI~L_MMNOOZPkSPTEUAVAWHXOZK[L\P]M^I
?L@_AQC~GUIJK?LANQOQP\S~TQUCVCWFXWY~]Z^M
?~E~GcI~K~MUNcO~QWRPSQTWUSVJWFXFYE\Q]V^Q
?K@PAPBWD~E\GFJBLSM_QcRYT@V\W~Y~ZM\~]P^L
?~C~DWF~G_I~K~LUN~OYPYRcTUUTWZXUYOZM\P^R
?O@LASDUFEILK~M_PkQVRDSBTMUkWVX~ZI[R\P^~
?~C~DQE_F_H~J~KRLZM~O_PkQ\R`S~UcWVZ\[Z^Y
?VAOCLDMESI~KcO~P_QQRNTcVkXRYPZS[I\R]~^~
?~B~DQE\FkIkJTKRL_N_O~S~TZVkXRYPZR[I\L^M
?OAPBRDcE~JkK~O~PQQNRdS_T~V~WZXWY_ZT\~^~
?~A~CSDREcG~ITJWKPM\N~R~T_U~XZZZ[V\P]Q^W
?c@_A~D~FcG~L~McNPOZPNRkS_T~U~VcWPXZY~^~
?~@~A\CWE~F~HUI_JOKWL~R~SZTkY~Zc[O\S]c^k
?kA~D~EcF~K~LPMFNLOZPLQcRcSRT]U_VYXkY~^~
?~BUCVE~F~GUHcIcJYK~Q~R_S_TkV~Y~Z_[V\\^k
?~C~DkE~I~JkLFMPN~OZPSQkR~SdTVUYV\WbX~^~
?_@^AYC\DkE~FYGQH\IWK~Q~R_SkU~Y~Zk[~\c^~
?~H~IbJQKPLZMcNcO~P~QcRcSUTPU_VkW~\~]~^~
]=]
-- END UNICRASE ICON DATA

-- Готовим одну общую текстуру. Запрет Image API или нехватка памяти не должны мешать окну ключа.
function Brand.release()
	if Brand.image then Brand.image:Destroy() end
	Brand.image, Brand.content, Brand.sequences = nil, nil, nil
end

function Brand.texture()
	if Brand.tried then return Brand.content end
	Brand.tried = true
	local ok, content = pcall(function()
		local dims = V2(Brand.side, Brand.side)
		Brand.image = game:GetService("AssetService"):CreateEditableImage({Size = dims})
		if not Brand.image then return nil end
		local rgba = {}
		for hex in Brand.rgb:gmatch("......") do
			local r, g, b = tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
			table.insert(rgba, 0xff000000 + b * 65536 + g * 256 + r)
		end
		local pixels, offset = buffer.create(Brand.side * Brand.side * 4), 0
		for row in Brand.pixels:gmatch("%S+") do
			for x = 1, #row do
				buffer.writeu32(pixels, offset, rgba[row:byte(x) - 62])
				offset += 4
			end
		end
		Brand.image:WritePixelsBuffer(V2(0, 0), dims, pixels)
		return Content.fromObject(Brand.image)
	end)
	if ok then Brand.content = content else Brand.release() end
	return Brand.content
end

-- В обычных опубликованных играх Image API может быть выключен. Тогда показываем
-- уменьшенную копию того же PNG статическими полосами, без HTTP и без ассета-заглушки.
function Brand.paintBands(mark)
	if not Brand.sequences then
		local palette = {}
		for hex in Brand.rgb:gmatch("......") do table.insert(palette, Color3.fromHex(hex)) end
		Brand.sequences = {}
		for band in Brand.bands:gmatch("%S+") do
			local keys = {}
			for i = 1, #band, 2 do
				local x, index = band:byte(i, i + 1)
				table.insert(keys, ColorSequenceKeypoint.new((x - 63) / 31, palette[index - 62]))
			end
			table.insert(Brand.sequences, ColorSequence.new(keys))
		end
	end
	local height = #Brand.sequences / 2
	for i, sequence in ipairs(Brand.sequences) do
		local row, half = math.floor((i - 1) / 2), (i - 1) % 2
		-- Нижний край перекрыт следующей строкой: на дробном UIScale не появляются щели.
		local strip = new("Frame", {Position = S(half / 2, row / height), Size = U(0.5, 0, 1 / height, 1),
			BackgroundColor3 = PURE, ZIndex = row + 1, Active = false}, mark)
		new("UIGradient", {Color = sequence}, strip)
	end
end

local function logo(size, parent)
	local props = {Name = "BrandMark", Size = O(size, size), BackgroundColor3 = C.B, Active = false}
	local mark
	local content = Brand.texture()
	if content then
		local image = new("ImageLabel", props)
		if pcall(function() image.ImageContent = content end) then
			image.ScaleType, image.Parent = Enum.ScaleType.Fit, parent
			mark = image
		else
			image:Destroy()
		end
	end
	if not mark then
		mark = new("CanvasGroup", props, parent) -- скругление обрезает весь рисунок, а не только подложку
		Brand.paintBands(mark)
	end
	rr(mark, 12, 22)
	return mark, outline(mark, OUT.Window)
end

-- Штриховые пиктограммы в единой сетке 16×16. path = ломаные, rings = {x,y,диаметр}.
-- Один и тот же знак используется на плитке папки и в заголовке открытой страницы.
Skin.glyphs = {
	Main = {paths = {{8,1, 14,3.5, 13.5,9.5, 11.5,12.5, 8,15, 4.5,12.5, 2.5,9.5, 2,3.5, 8,1}}}, -- щит
	Aim = {rings = {{8,8,14}, {8,8,9}, {8,8,3}}}, -- концентрическая мишень
	Targets = {rings = {{8,8,11}, {8,8,2}}, paths = {{8,1, 8,4}, {8,12, 8,15}, {1,8, 4,8}, {12,8, 15,8}}}, -- прицел с точкой
	Trigger = {paths = {{9,1, 4,9, 8,9, 6,15, 12,7, 8,7, 9,1}}}, -- молния
	Hitbox = {paths = {{3,3, 13,3, 13,13, 3,13, 3,3}}, rings = {{8,8,2.5}}}, -- рамка хитбокса
	FOV = {rings = {{8,8,12}}, paths = {{8,0.5, 8,4}, {8,12, 8,15.5}, {0.5,8, 4,8}, {12,8, 15.5,8}}},
	Color = {paths = {{2,11, 9,4, 12,7, 5,14, 1.5,14.5, 2,11}, {8,3, 13,8}, {10,4, 13,1, 15,3, 12,6}}}, -- пипетка
	Sizes = {paths = {{1,4, 7,4}, {11,4, 15,4}, {1,11, 4,11}, {8,11, 15,11}}, rings = {{9,4,4}, {6,11,4}}},
	Extra = {paths = {{1,3, 15,3}, {3,6.5, 13,6.5}, {5,10, 11,10}, {7,13.5, 9,13.5}}},
	Players = {rings = {{8,5,6}}, paths = {{2,14, 2.5,12, 5,10, 11,10, 13.5,12, 14,14}}},
	Appearance = {paths = {{2,2, 11,2, 14,5, 14,14, 2,14, 2,2}, {5,2, 5,6, 10,6, 10,2}, {5,14, 5,9, 11,9, 11,14}}}, -- конфигурация
	Visual = {paths = {{1,8, 4,8, 6.5,2.5, 9.5,13.5, 12,8, 15,8}}},
	Search = {rings = {{6.5,6.5,9}}, paths = {{10,10, 14,14}}},
	Key = {rings = {{5,5,6}}, paths = {{7,7, 14,14}, {10,10, 12,8}, {12,12, 14,10}}},
	Info = {rings = {{8,8,13}}, paths = {{8,7, 8,11}, {8,4.5, 8,5}}},
	Min = {paths = {{3,9, 13,9}}}, Max = {paths = {{3,3, 13,3, 13,13, 3,13, 3,3}}},
	Restore = {paths = {{3,6, 10,6, 10,13, 3,13, 3,6}, {6,3, 13,3, 13,10}}},
	Close = {paths = {{3,3, 13,13}, {3,13, 13,3}}},
	Star = {paths = {{8,1, 10,6, 15,6.5, 11.5,10, 12.5,15, 8,12.5, 3.5,15, 4.5,10, 1,6.5, 6,6, 8,1}}},
	Next = {paths = {{5.5,3, 10.5,8, 5.5,13}}},
	Up = {paths = {{3,10.5, 8,5.5, 13,10.5}}},
	Down = {paths = {{3,5.5, 8,10.5, 13,5.5}}},
	Right = {paths = {{5.5,3, 10.5,8, 5.5,13}}},
	Left = {paths = {{10.5,3, 5.5,8, 10.5,13}}},
}
local function icon(name, parent, size, color)
	local box = new("Frame", {Name = name .. "Icon", Size = O(size or 16, size or 16), AnchorPoint = V2(0.5, 0.5),
		Position = S(0.5, 0.5), BackgroundTransparency = 1, Active = false}, parent)
	local glyph, ink = Skin.glyphs[name], {}
	color = color or C.Mut
	for _, p in glyph.paths or {} do
		for i = 1, #p - 3, 2 do
			local x, y, dx, dy = p[i], p[i+1], p[i+2] - p[i], p[i+3] - p[i+1]
			local line = new("Frame", {AnchorPoint = V2(0.5, 0.5), Position = S((x + dx/2)/16, (y + dy/2)/16),
				Size = S((math.sqrt(dx*dx + dy*dy) + 0.7)/16, 1.45/16), Rotation = math.deg(math.atan2(dy, dx)),
				BackgroundColor3 = color, Active = false}, box)
			ink[line] = "BackgroundColor3"
		end
	end
	for _, r in glyph.rings or {} do
		local ring = new("Frame", {Size = S(r[3]/16, r[3]/16), AnchorPoint = V2(0.5, 0.5), Position = S(r[1]/16, r[2]/16),
			BackgroundTransparency = 1, Active = false}, box)
		round(ring, 32)
		ink[stroke(ring, color, 0, 1.4)] = "Color"
	end
	local last = color
	return box, function(c, anim)
		if anim and c == last then return end
		last = c
		for obj, prop in ink do put(obj, {[prop] = c}, anim) end
	end
end

-- Кнопка с пиктограммой на обычной поверхности (стрелки, приоритет, переход к игроку).
function Skin.iconAction(parent, glyph, rotation, props)
	local b = button(parent, "", props)
	local mark, paint = icon(glyph, b, 14, C.W)
	mark.Rotation = rotation
	return b, paint
end

function Skin.iconButton(parent, name, right)
	local isClose = (name == "Close")
	local b = new("TextButton", {Name = name, Size = O(30, 34), AnchorPoint = V2(1, 0.5), Position = U(1, -right, 0.5, 0),
		BackgroundColor3 = isClose and C.DangerBg or C.Sel, BackgroundTransparency = 1, Text = "", AutoButtonColor = false}, parent)
	rr(b, 10)
	local st = outline(b, 1)
	if isClose then st.Color = C.Danger end
	hoverable(b, st, {base = 1, hover = isClose and 0.35 or OUT.Hover, down = isClose and 0.15 or OUT.Active})
	local glyph, paintGlyph = icon(name, b, 14)
	local bs = new("UIScale", {Name = "PulseScale", Scale = 1}, b)
	on(b.MouseEnter, function()
		tween(b, fast, {BackgroundTransparency = isClose and 0.15 or 0.35})
		paintGlyph(isClose and C.Danger or C.W, true)
	end)
	on(b.MouseLeave, function()
		tween(b, fast, {BackgroundTransparency = 1})
		paintGlyph(C.Mut, true)
		GLB.spring(bs, {Scale = 1}, GLB.TWEEN.pop)
	end)
	on(b.InputBegan, function(i) if press(i) then tween(bs, GLB.TWEEN.snap, {Scale = 0.92}) end end)
	on(b.InputEnded, function(i) if press(i) then GLB.spring(bs, {Scale = 1}, GLB.TWEEN.pop) end end)
	return b, glyph
end

function Skin.header(parent)
	local bar = new("Frame", {Name = "TitleBar", Size = U(1, 0, 0, Skin.Header), BackgroundColor3 = C.Side, Active = true}, parent)
	-- Деликатная верхняя акцентная нить в шапке окна
	local topGlow = new("Frame", {Name = "HeaderAccent", Size = U(1, -24, 0, 1), Position = O(12, 0),
		BackgroundColor3 = C.Acc, BackgroundTransparency = 0.45, BorderSizePixel = 0, Active = false}, bar)
	accent(topGlow, "BackgroundColor3")
	new("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0),
			NumberSequenceKeypoint.new(0.8, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, topGlow)
	new("Frame", {Size = U(1, 0, 0, 1), Position = U(0, 0, 1, -1), BackgroundColor3 = C.Line}, bar)
	local mark = logo(32, bar)
	mark.AnchorPoint, mark.Position = V2(0, 0.5), U(0, 12, 0.5, 0)
	new("TextLabel", {Size = O(85, 19), Position = O(54, 9), BackgroundTransparency = 1,
		Text = "Enkaisy", FontFace = GB, TextSize = 16, TextColor3 = C.W, TextXAlignment = XL}, bar)
	new("TextLabel", {Size = O(85, 14), Position = O(54, 28), BackgroundTransparency = 1,
		Text = "ESP + AIM", FontFace = GM, TextSize = 10, TextColor3 = C.Mut, TextXAlignment = XL}, bar)
	return bar
end

function Skin.badge(bar, text, x, w, withDot, onClick)
	local props = {
		Size = O(w, 21), AnchorPoint = V2(0, 0.5), Position = U(0, x, 0.5, 0),
		BackgroundColor3 = withDot and C.Sel or C.Card, Active = onClick ~= nil,
	}
	if onClick then props.Text, props.AutoButtonColor = "", false end
	local chip = new(onClick and "TextButton" or "Frame", props, bar)
	rr(chip, 10)
	local chipStroke = outline(chip, withDot and OUT.Soft or 0.78)
	if onClick then
		hoverable(chip, chipStroke, {bg = C.Sel, bgHover = C.Hi})
		on(chip.Activated, function()
			GLB.TWEEN.pulse(chip, 0.91, GLB.TWEEN.pop)
			onClick()
		end)
	end
	new("TextLabel", {Size = U(1, withDot and -11 or 0, 1, 0), Position = O(withDot and 11 or 0, 0),
		BackgroundTransparency = 1, Text = text, FontFace = GM, TextSize = 11, TextColor3 = C.W, Active = false}, chip)
	if withDot then
		local dot = new("Frame", {Size = O(5, 5), AnchorPoint = V2(0, 0.5), Position = U(0, 7, 0.5, 0), BackgroundColor3 = C.Mut, Active = false}, chip)
		round(dot, 3)
		return dot, chip, chipStroke
	end
	return chip
end

-- ===== v4.7.39 UIPlus — уведомления (toast), быстрая очистка поиска, живая индикация и отделка интерфейса =====
UIPlus = {
	toastHost = nil,
	toasts = {},
	tbDot = nil,
	tbStroke = nil,
	espStroke = nil,
	aimStroke = nil,
	openDot = nil,
	pageSummary = nil,
}

function UIPlus.ensureToastHost()
	if UIPlus.toastHost and UIPlus.toastHost.Parent then return UIPlus.toastHost end
	local host = new("Frame", {
		Name = "EnkaisyToasts", Size = O(246, 160), AnchorPoint = V2(1, 0),
		Position = U(1, -14, 0, 14), BackgroundTransparency = 1, Active = false, ZIndex = 90,
	}, gui)
	local sc = new("UIScale", {Scale = UICFG.UIScale or 1}, host)
	GLB.floatScales[sc] = true
	new("UIListLayout", {
		Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Top, SortOrder = Enum.SortOrder.LayoutOrder,
	}, host)
	UIPlus.toastHost = host
	return host
end

function UIPlus.toast(title, detail, tone)
	if not alive then return end
	local ok = pcall(function()
		local host = UIPlus.ensureToastHost()
		while #UIPlus.toasts >= 3 do
			local old = table.remove(UIPlus.toasts, 1)
			if old and old.Parent then
				GLB.TWEEN.cancelAll(old)
				old:Destroy()
			end
		end
		local barCol = tone == "on" and C.On or tone == "off" and C.Off or tone == "danger" and C.Danger or C.Acc
		local hasDetail = detail and detail ~= ""
		local card = new("CanvasGroup", {
			Name = "Toast", Size = O(236, hasDetail and 48 or 36),
			BackgroundColor3 = C.Win, GroupTransparency = CFG.Anim and 1 or 0.05,
			Active = false, ZIndex = 91,
		}, host)
		rr(card, 12)
		outline(card, OUT.Soft)
		local strip = new("Frame", {
			Size = U(0, 3, 1, -12), Position = O(6, 5), BackgroundColor3 = barCol, Active = false, ZIndex = 92,
		}, card)
		round(strip, 2)
		new("TextLabel", {
			Size = U(1, -22, 0, 16), Position = O(16, hasDetail and 5 or 8), BackgroundTransparency = 1,
			Text = tostring(title or ""), TextColor3 = C.W, FontFace = GB, TextSize = 12,
			TextXAlignment = XL, TextTruncate = Enum.TextTruncate.AtEnd, Active = false, ZIndex = 92,
		}, card)
		if hasDetail then
			new("TextLabel", {
				Size = U(1, -22, 0, 14), Position = O(16, 22), BackgroundTransparency = 1,
				Text = tostring(detail), TextColor3 = C.Mut, FontFace = GR, TextSize = 10,
				TextXAlignment = XL, TextTruncate = Enum.TextTruncate.AtEnd, Active = false, ZIndex = 92,
			}, card)
		end
		local prog = new("Frame", {
			Name = "Progress", Size = U(1, -12, 0, 2), AnchorPoint = V2(0, 1),
			Position = U(0, 6, 1, -3), BackgroundColor3 = barCol, BackgroundTransparency = 0.25,
			Active = false, ZIndex = 92,
		}, card)
		round(prog, 1)
		local sc = new("UIScale", {Name = "_AnimScale", Scale = CFG.Anim and 0.90 or 1}, card)
		table.insert(UIPlus.toasts, card)
		local lifetime = 2.2
		if CFG.Anim then
			tween(card, GLB.TWEEN.ui, {GroupTransparency = 0.05})
			tween(sc, GLB.TWEEN.pop, {Scale = 1})
			tween(prog, TweenInfo.new(lifetime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {Size = U(0, 0, 0, 2)})
		end
		task.delay(lifetime, function()
			if not card.Parent then return end
			for i, t in ipairs(UIPlus.toasts) do
				if t == card then table.remove(UIPlus.toasts, i) break end
			end
			if CFG.Anim then
				tween(card, GLB.TWEEN.exit, {GroupTransparency = 1})
				tween(sc, GLB.TWEEN.exit, {Scale = 0.93})
				task.delay(0.20, function() if card.Parent then card:Destroy() end end)
			else
				card:Destroy()
			end
		end)
	end)
	return ok
end

function UIPlus.enhanceSearch(side, search)
	local clr = new("TextButton", {
		Name = "ClearSearch", Size = O(22, 22), AnchorPoint = V2(1, 0.5),
		Position = U(1, -13, 1, -63), BackgroundColor3 = C.Sel, BackgroundTransparency = 0.25,
		Text = "×", TextColor3 = C.W, FontFace = GB, TextSize = 13,
		AutoButtonColor = false, Visible = false, ZIndex = 6,
	}, side)
	rr(clr, 11)
	local function syncClear()
		local show = search.Text ~= ""
		if show and not clr.Visible then
			clr.Visible = true
			GLB.TWEEN.pulse(clr, 0.75, GLB.TWEEN.pop)
		elseif not show then
			clr.Visible = false
		end
	end
	on(search:GetPropertyChangedSignal("Text"), syncClear)
	on(clr.Activated, function()
		search.Text = ""
		syncClear()
	end)
	syncClear()
end

function UIPlus.enhanceHeader(panel, HDR, RAIL)
	new("Frame", {
		Name = "PageDivider", Size = U(1 - RAIL, -Skin.RailBase - 26, 0, 1),
		Position = U(RAIL, Skin.RailBase + Skin.Inset, 0, HDR + 36),
		BackgroundColor3 = C.Line, BackgroundTransparency = 0.35, Active = false,
	}, panel)
	local pill = new("TextLabel", {
		Name = "PageSummary", Size = O(0, 20), AutomaticSize = Enum.AutomaticSize.X,
		AnchorPoint = V2(1, 0), Position = U(1, -14, 0, HDR + 11),
		BackgroundColor3 = C.Card, Text = "Idle", TextColor3 = C.Mut,
		FontFace = GM, TextSize = 10, Active = false,
	}, panel)
	new("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}, pill)
	rr(pill, 10)
	outline(pill, OUT.Soft)
	UIPlus.pageSummary = pill
end

function UIPlus.enhanceOpenBtn(openBtn)
	local dot = new("Frame", {
		Name = "LiveDot", Size = O(10, 10), AnchorPoint = V2(1, 0),
		Position = U(1, 2, 0, -2), BackgroundColor3 = C.Mut, Active = false, ZIndex = 12,
	}, openBtn)
	round(dot, 5)
	stroke(dot, C.Win, 0, 2)
	UIPlus.openDot = dot
end

function UIPlus.paintStatus()
	local espOn, aimOn, tbOn = CFG.On == true, AIMCFG.Enabled == true, AIMCFG.TbEnabled == true
	if UIPlus.espStroke then
		tween(UIPlus.espStroke, GLB.TWEEN.ui, {Color = espOn and C.On or C.Line, Transparency = espOn and 0.32 or OUT.Soft})
	end
	if UIPlus.aimStroke then
		tween(UIPlus.aimStroke, GLB.TWEEN.ui, {Color = aimOn and C.On or C.Line, Transparency = aimOn and 0.32 or OUT.Soft})
	end
	if UIPlus.tbDot then
		tween(UIPlus.tbDot, GLB.TWEEN.ui, {BackgroundColor3 = tbOn and C.On or C.Mut})
	end
	if UIPlus.tbStroke then
		tween(UIPlus.tbStroke, GLB.TWEEN.ui, {Color = tbOn and C.On or C.Line, Transparency = tbOn and 0.32 or OUT.Soft})
	end
	if UIPlus.openDot then
		tween(UIPlus.openDot, GLB.TWEEN.ui, {BackgroundColor3 = (espOn or aimOn or tbOn) and C.On or C.Mut})
	end
	if UIPlus.pageSummary and UIPlus.pageSummary.Parent then
		local active = {}
		if espOn then table.insert(active, "ESP") end
		if aimOn then table.insert(active, "AIM") end
		if tbOn then table.insert(active, "TB") end
		if AIMCFG.Rcs then table.insert(active, "RCS") end
		if #active > 0 then
			UIPlus.pageSummary.Text = "● " .. table.concat(active, " · ")
			UIPlus.pageSummary.TextColor3 = C.On
		else
			UIPlus.pageSummary.Text = "Idle"
			UIPlus.pageSummary.TextColor3 = C.Mut
		end
	end
end

function UIPlus.stop()
	for _, card in ipairs(UIPlus.toasts) do
		if card and card.Parent then card:Destroy() end
	end
	table.clear(UIPlus.toasts)
	if UIPlus.toastHost and UIPlus.toastHost.Parent then
		UIPlus.toastHost:Destroy()
	end
	UIPlus.toastHost = nil
	UIPlus.tbDot, UIPlus.tbStroke, UIPlus.espStroke, UIPlus.aimStroke = nil, nil, nil, nil
	UIPlus.openDot, UIPlus.pageSummary = nil, nil
end

-- ===== Персональные настройки игроков =====
local function psOf(plr) return plr and pset[tostring(plr.UserId)] end
-- On / Off для конкретного игрока, иначе глобальное значение g
local function pv(plr, key, g)
	local s = psOf(plr)
	local v = s and s[key]
	if v == "On" then return true elseif v == "Off" then return false end
	return g
end
function GLB.teamExcluded(plr, feature)
	local team = plr and plr.Team
	local name = team and team.Name
	local flags = name and CFG.TeamExclusions and CFG.TeamExclusions[name]
	return type(flags) == "table" and flags[feature] == true
end
function GLB.hasPlayerTargetOverride(key)
	for _, plr in Players:GetPlayers() do
		local s = psOf(plr)
		if plr ~= LP and s and s[key] == "On" then return true end
	end
	return false
end
local function pcol(plr, n)
	local s = psOf(plr)
	local c = s and s.cols and s.cols[n]
	return c and hsv(c)
end
-- ===== v4.1 TEAM COLORS: логика =====
-- NPC -> "NPC"; игрок с Team у нас и у цели -> "Friend" (та же команда) / "Enemy"; нет Team -> nil (обычные цвета)
function TC.side(plr)
	if not plr then return "NPC" end
	local a, b = LP.Team, plr.Team
	if a and b then return a == b and "Friend" or "Enemy" end
	return nil
end
-- Color3 для элемента (Team / Box / Skeleton / Tracer / Name) или nil, если для этой цели Team Colors не действует
function TC.get(plr, elem)
	local side = TC.side(plr)
	if not side then return nil end
	-- выключатели сторон (Color → Enable Friendly / Enemy / NPC Color). Раньше они только
	-- выглядели как настройки: цвета красили цели всегда, галочки ни на что не влияли
	if side == "Friend" and CFG.TcFriend == false then return nil end
	if side == "Enemy" and CFG.TcEnemy == false then return nil end
	if side == "NPC" and CFG.TcNPC == false then return nil end
	if elem == "Name" then
		if not CFG.TcAll then return nil end
		elem = "Team"
	elseif CFG.TcAll then
		elem = "Team"
	end
	return hsv(col["TC" .. side .. elem])
end
local TC_R15 = {{"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"}, {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"},
	{"LeftLowerArm", "LeftHand"}, {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
	{"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
	{"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"}}
local TC_R6 = {{"Head", "Torso"}, {"Torso", "Left Arm"}, {"Torso", "Right Arm"}, {"Torso", "Left Leg"}, {"Torso", "Right Leg"}}
TC.R15, TC.R6 = TC_R15, TC_R6
-- отдельный слой линий и маркеров: IgnoreGuiInset => координаты = WorldToViewportPoint как есть
function TC.layer()
	if not (TC.gui and TC.gui.Parent) then
		TC.gui = new("ScreenGui", {
			Name = "EnkaisyLines", ResetOnSpawn = false, DisplayOrder = 98, IgnoreGuiInset = true,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		}, LP:WaitForChild("PlayerGui"))
	end
	return TC.gui
end
function TC.frame() -- линия = повёрнутый Frame
	return new("Frame", {AnchorPoint = V2(0.5, 0.5), BorderSizePixel = 0, Visible = false, Active = false}, TC.layer())
end
-- ===== Маркер далёкой цели =====
-- Highlight вдали почти не виден: тело занимает единицы пикселей, заливка и обводка
-- сливаются с фоном. Маркер — рамка в экранных координатах вокруг силуэта размером не
-- меньше MARK_MIN px, поэтому цель видна на любой дистанции; ближе MarkerFrom не рисуется.
TC.MARK_MIN, TC.MARK_PAD = 3, 5
local function markPaint(o, a, b, dist, color)
	if not (CFG.Marker and dist and dist >= CFG.MarkerFrom) then
		if o.mk then o.mk.Visible = false end
		return
	end
	local m = o.mk
	if not (m and m.Parent) then
		m = new("Frame", {Name = "THMark", AnchorPoint = V2(0.5, 0.5), BorderSizePixel = 0,
			BackgroundTransparency = 1, Active = false}, TC.layer())
		new("UIStroke", {Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, m)
		o.mk = m
	end
	local h = math.abs(b.Y - a.Y)
	local w = math.max(math.abs(b.X - a.X), h * 0.55)
	m.Position = O((a.X + b.X) / 2, (a.Y + b.Y) / 2)
	m.Size = O(math.max(w + TC.MARK_PAD * 2, TC.MARK_MIN), math.max(h + TC.MARK_PAD * 2, TC.MARK_MIN))
	m.Visible = true
	local st = m:FindFirstChildOfClass("UIStroke")
	if st then st.Color = color end
end
function TC.line(f, a, b, c)
	local d = b - a
	f.Position, f.Size, f.Rotation = O((a.X + b.X) / 2, (a.Y + b.Y) / 2), O(d.Magnitude, 1.5), math.deg(math.atan2(d.Y, d.X))
	f.BackgroundColor3, f.Visible = c, true
end
function TC.draw(o, char, vis, cam)
	local fill = o.fill or Color3.fromHSV(0, 0, 1) -- если Team Colors для цели не действует, линии берут цвет заливки
	if CFG.Tracers and vis and cam and o.root then
		local p, inView = cam:WorldToViewportPoint(o.root.Position)
		if inView then
			if not (o.tr and o.tr.Parent) then o.tr = TC.frame() end
			local sz = cam.ViewportSize
			TC.line(o.tr, V2(sz.X / 2, sz.Y), V2(p.X, p.Y), TC.get(o.plr, "Tracer") or fill)
		elseif o.tr then
			o.tr.Visible = false
		end
	elseif o.tr then
		o.tr.Visible = false
	end
	if CFG.Skeleton and vis and cam then
		o.sk = o.sk or {}
		local c = TC.get(o.plr, "Skeleton") or fill
		local rig = GLB.RIG
		local pairsList = nil
		if rig and rig.part(char, "UpperTorso") then
			pairsList = TC.R15
		elseif rig and rig.part(char, "Torso") then
			pairsList = TC.R6
		elseif char:FindFirstChild("UpperTorso") then
			pairsList = TC.R15
		elseif char:FindFirstChild("Torso") then
			pairsList = TC.R6
		end
		local drawnCount = 0
		if pairsList then
			for i, pr in ipairs(pairsList) do
				local a = rig and rig.part(char, pr[1]) or char:FindFirstChild(pr[1])
				local b = rig and rig.part(char, pr[2]) or char:FindFirstChild(pr[2])
				local f, drawn = o.sk[i], false
				if a and b and a:IsA("BasePart") and b:IsA("BasePart") then
					local pa, ia = cam:WorldToViewportPoint(a.Position)
					local pb, ib = cam:WorldToViewportPoint(b.Position)
					if ia and ib then
						if not (f and f.Parent) then f = TC.frame() o.sk[i] = f end
						TC.line(f, V2(pa.X, pa.Y), V2(pb.X, pb.Y), c)
						drawn = true
						drawnCount += 1
					end
				end
				if not drawn and f then f.Visible = false end
			end
		end
		-- Авто-скелет для нестандартных моделей (Motor6D соединения или Head -> Root)
		if drawnCount == 0 and rig then
			local customPairs = o.skPairs
			local nowSk = os.clock()
			if not customPairs or nowSk - (o.skT or 0) > 1.0 then
				customPairs = rig.skeletonPairs(char)
				o.skPairs, o.skT = customPairs, nowSk
			end
			for i, pr in ipairs(customPairs) do
				local a, b = pr[1], pr[2]
				local f, drawn = o.sk[i], false
				if a and b and a.Parent and b.Parent then
					local pa, ia = cam:WorldToViewportPoint(a.Position)
					local pb, ib = cam:WorldToViewportPoint(b.Position)
					if ia and ib then
						if not (f and f.Parent) then f = TC.frame() o.sk[i] = f end
						TC.line(f, V2(pa.X, pa.Y), V2(pb.X, pb.Y), c)
						drawn = true
					end
				end
				if not drawn and f then f.Visible = false end
			end
			for i = #customPairs + 1, #o.sk do
				if o.sk[i] then o.sk[i].Visible = false end
			end
		end
	elseif o.sk then
		for _, f in o.sk do f.Visible = false end
	end
	-- маркер далёкой цели: силуэт в экранных координатах, чтобы цель не терялась вдали
	if vis and cam and o.root then
		local a, ia = cam:WorldToViewportPoint(o.root.Position - Vector3.new(0, 3.2, 0))
		local b, ib = cam:WorldToViewportPoint(o.root.Position + Vector3.new(0, 0.4, 0))
		if ia and ib then
			markPaint(o, V2(a.X, a.Y), V2(b.X, b.Y), o.dist, TC.get(o.plr, "Box") or o.line or fill)
		else
			markPaint(o, nil, nil, nil)
		end
	else
		markPaint(o, nil, nil, nil)
	end
end

function GLB.alphaFor(plr, key, base, minOn)
	local s = psOf(plr)
	local v = s and s[key]
	if v == "Off" then return 0 end
	if v == "On" then return math.max(base, minOn) end
	return base
end
function GLB.cleanPs(id)
	local e = pset[id]
	if not e then return end
	if e.cols and not next(e.cols) then e.cols = nil end
	if not next(e) then pset[id] = nil end
end

-- ===== Логика подсветки =====
function GLB.matchNpc(name)
	local l = name:lower()
	for _, w in NpcWords do
		if l:find(w, 1, true) then return true end
	end
	return false
end

-- ===== v4.7.45 Универсальный движок моделей (RIG) =====
-- Поддерживает ВСЕ типы моделей игроков и NPC для Aim Assist, Triggerbot, Hitbox и ESP/WH:
-- R6, R15, Rthro, Skinned Mesh, AnimationController NPC, вложенные риги (Body/Rig/Hitboxes/Character/Mesh —
-- Bad Business / Frontlines / Phantom Forces), боты/боссы/зомби/монстры/животные/дроны/турели/мехи/манекены
-- с Health/HP Value или атрибутами, модели в папках сущностей, теги CollectionService и кастомные модели игроков.
local RIG = {
	HEAD_NAMES = {
		"Head", "head", "Skull", "Face", "Helmet", "Visor", "HeadHitbox", "HeadBox",
		"HeadCollider", "Crit", "CritSpot", "WeakPoint", "WeakSpot", "Eye", "Eyes",
		"Brain", "Jaw", "Snout", "Beak", "Turret", "Cockpit",
	},
	BODY_NAMES = {
		"UpperTorso", "Torso", "Chest", "UpperChest", "Body", "Spine", "Spine2",
		"LowerTorso", "Pelvis", "Abdomen", "Stomach", "Waist", "Hips",
		"Hull", "Chassis", "Core", "BodyHitbox", "Hitbox", "Center", "Main", "MainPart",
	},
	ROOT_NAMES = {
		"HumanoidRootPart", "RootPart", "Root", "Primary", "Core", "Center",
		"Torso", "UpperTorso", "Chest", "Body", "Hull", "Chassis", "Hitbox", "Main", "MainPart",
	},
	SUB_CONTAINERS = {
		"Body", "Rig", "Character", "Hitboxes", "Hitbox", "Parts", "Mesh", "Model",
		"Visuals", "Skin", "Avatar", "Skeleton", "Humanoid",
	},
	ENTITY_TAGS = {
		"AimTarget", "Enemy", "NPC", "Bot", "Zombie", "Boss", "Target", "Hostile",
		"Mob", "Character", "Player", "Unit", "Dummy", "Monster", "Creature", "Guard", "Soldier",
	},
	EXPLICIT_ENTITY_TAGS = {"AimTarget", "Enemy", "NPC", "Bot", "Zombie", "Boss", "Hostile", "Mob", "Dummy", "Monster", "Creature", "Guard", "Soldier"},
	ENTITY_FOLDERS = {
		enemies = true, enemy = true, npcs = true, npc = true, bots = true, bot = true,
		mobs = true, mob = true, zombies = true, zombie = true, targets = true, target = true,
		characters = true, character = true, players = true, entities = true, entity = true,
		bosses = true, boss = true, dummies = true, dummy = true, rigs = true, rig = true,
		soldiers = true, guards = true, units = true, creatures = true, monsters = true,
		aliens = true, bandits = true, raiders = true, ai = true, actors = true,
		humans = true, civilians = true, hostiles = true, peds = true, troops = true,
		teams = true, teamred = true, teamblue = true, red = true, blue = true,
		living = true, alive = true, fighters = true, combatants = true, clones = true,
		drones = true, turrets = true, mechs = true, vehicles = true,
	},
	MAP_BLACKLIST = {
		map = true, workspace = true, camera = true, lighting = true, terrain = true,
		debris = true, effects = true, vfx = true, projectiles = true, bullets = true,
		ignored = true, ignore = true, lobby = true, spawn = true, spawns = true,
		buildings = true, trees = true, props = true, decorations = true, environment = true,
		world = true, baseplate = true, foliage = true, grass = true, water = true,
		sky = true, sound = true, sounds = true, structures = true, walls = true,
		floors = true, terrainobjects = true, scenery = true, assets = true,
	},
	HEALTH_KEYS = {"Health", "HP", "CurrentHealth", "HitPoints", "Life", "CurrentHP"},
	MAX_HEALTH_KEYS = {"MaxHealth", "MaxHP", "MaxHitPoints", "MaxLife"},
	HEALTH_CONTAINERS = {"Stats", "Values", "Config", "Data", "Status", "Humanoid", "Body"},
	ALIVE_VALUE_KEYS = {"Health", "HP", "CurrentHealth"},
	PLAYER_REF_KEYS = {"Player", "Owner"},
}
RIG.collectionService = game:GetService("CollectionService")
GLB.RIG = RIG

function RIG._firstIn(container, names)
	if not container then return nil end
	for _, n in ipairs(names) do
		local p = container:FindFirstChild(n)
		if p and p:IsA("BasePart") then return p end
	end
	return nil
end

function RIG.matches(m)
    if CFG.ModelNames:match("^%s*$") then return true end
    local name, path = string.lower(m.Name), string.lower(m:GetFullName())
    for word in CFG.ModelNames:gmatch("[^,]+") do
        word = string.lower(word:match("^%s*(.-)%s*$"))
        if word ~= "" and (word == name or word == path or string.find(name, word, 1, true)) then return true end
    end
    return false
end

function RIG.part(m, name)
    if not m then return nil end
    local direct = m:FindFirstChild(name)
    if direct and direct:IsA("BasePart") then return direct end
    for _, subName in ipairs(RIG.SUB_CONTAINERS) do
        local sub = m:FindFirstChild(subName)
        if sub then
            local p = sub:FindFirstChild(name)
            if p and p:IsA("BasePart") then return p end
        end
    end
    local p = m:FindFirstChild(name, true)
    return p and p:IsA("BasePart") and p or nil
end

RIG._partCache = setmetatable({}, {__mode = "k"})
RIG._skelCache = setmetatable({}, {__mode = "k"})

function RIG._cacheEntry(m, now)
    local c = RIG._partCache[m]
    if not c or (now - c.t) > 0.4 then
        c = {t = now}
        RIG._partCache[m] = c
    end
    return c
end

function RIG.head(m)
    if not m or not m:IsA("Model") then return nil end
    local now = os.clock()
    local c = RIG._cacheEntry(m, now)
    if c.hSet then
        if c.h == nil or c.h.Parent ~= nil then return c.h end
    end
    local p = RIG._firstIn(m, RIG.HEAD_NAMES)
    if not p then
        for _, subName in ipairs(RIG.SUB_CONTAINERS) do
            local sub = m:FindFirstChild(subName)
            if sub then
                p = RIG._firstIn(sub, RIG.HEAD_NAMES)
                if p then break end
            end
        end
    end
    if not p then
        for _, n in ipairs(RIG.HEAD_NAMES) do
            local q = m:FindFirstChild(n, true)
            if q and q:IsA("BasePart") and not q:FindFirstAncestorOfClass("Accessory") then p = q break end
        end
    end
    c.h, c.hSet = p, true
    return p
end

function RIG.body(m)
    if not m or not m:IsA("Model") then return nil end
    local now = os.clock()
    local c = RIG._cacheEntry(m, now)
    if c.bSet then
        if c.b == nil or c.b.Parent ~= nil then return c.b end
    end
    local p = RIG._firstIn(m, RIG.BODY_NAMES)
    if not p then
        for _, subName in ipairs(RIG.SUB_CONTAINERS) do
            local sub = m:FindFirstChild(subName)
            if sub then
                p = RIG._firstIn(sub, RIG.BODY_NAMES)
                if p then break end
            end
        end
    end
    c.b, c.bSet = p, true
    return p
end

function RIG.root(m)
    if not m or not m:IsA("Model") then return nil end
    local now = os.clock()
    local c = RIG._cacheEntry(m, now)
    if c.rSet then
        if c.r == nil or c.r.Parent ~= nil then return c.r end
    end
    local p = RIG._firstIn(m, RIG.ROOT_NAMES)
    if not p and m.PrimaryPart and m.PrimaryPart:IsA("BasePart") then p = m.PrimaryPart end
    if not p then
        for _, subName in ipairs(RIG.SUB_CONTAINERS) do
            local sub = m:FindFirstChild(subName)
            if sub then
                p = RIG._firstIn(sub, RIG.ROOT_NAMES)
                if p then break end
            end
        end
    end
    if not p then p = RIG.head(m) end
    if not p then p = m:FindFirstChildWhichIsA("BasePart", true) end
    c.r, c.rSet = p, true
    return p
end

-- No per-call container/key tables: health is queried in render and targeting paths.
-- Keep lookup order identical to the original implementation.
function RIG._healthInContainer(container)
    for _, k in ipairs(RIG.HEALTH_KEYS) do
        local obj = container:FindFirstChild(k)
        if obj and (obj:IsA("NumberValue") or obj:IsA("IntValue")) then
            local value = obj.Value
            local maxValue = 100
            for _, maxKey in ipairs(RIG.MAX_HEALTH_KEYS) do
                local maxObj = container:FindFirstChild(maxKey)
                if maxObj and (maxObj:IsA("NumberValue") or maxObj:IsA("IntValue")) and maxObj.Value > 0 then
                    maxValue = maxObj.Value
                    break
                end
            end
            return value, math.max(maxValue, value, 1)
        end
    end
    return nil, nil
end

function RIG.health(m)
    if not m then return nil, nil end
    local hum = m:FindFirstChildOfClass("Humanoid")
    if not hum then
        for _, subName in ipairs(RIG.SUB_CONTAINERS) do
            local sub = m:FindFirstChild(subName)
            if sub then
                hum = sub:FindFirstChildOfClass("Humanoid")
                if hum then break end
            end
        end
    end
    if hum then
        return hum.Health, math.max(hum.MaxHealth or 100, 1)
    end
    -- Атрибуты модели (Health / HP / CurrentHealth)
    for _, k in ipairs(RIG.HEALTH_KEYS) do
        local v = m:GetAttribute(k)
        if type(v) == "number" then
            local mx = 100
            for _, mk in ipairs(RIG.MAX_HEALTH_KEYS) do
                local mv = m:GetAttribute(mk)
                if type(mv) == "number" and mv > 0 then mx = mv break end
            end
            return v, math.max(mx, v, 1)
        end
    end
    -- NumberValue / IntValue directly in the model, then in the same ordered subcontainers.
    local value, maximum = RIG._healthInContainer(m)
    if value ~= nil then return value, maximum end
    for _, cname in ipairs(RIG.HEALTH_CONTAINERS) do
        local container = m:FindFirstChild(cname)
        if container then
            value, maximum = RIG._healthInContainer(container)
            if value ~= nil then return value, maximum end
        end
    end
    return nil, nil
end

function RIG.hasTag(m)
    local cs = RIG.collectionService
    for _, tag in ipairs(RIG.ENTITY_TAGS) do
        if cs:HasTag(m, tag) then return true end
    end
    return false
end

function RIG.inEntityFolder(m)
    local p = m and m.Parent
    if not p or p == Workspace then return false end
    local pname = string.lower(p.Name)
    if RIG.ENTITY_FOLDERS[pname] then return true end
    if pname:find("enemy", 1, true) or pname:find("npc", 1, true) or pname:find("bot", 1, true)
        or pname:find("zombie", 1, true) or pname:find("mob", 1, true) or pname:find("boss", 1, true)
        or pname:find("team", 1, true) or pname:find("character", 1, true) or pname:find("target", 1, true)
        or pname:find("player", 1, true) or pname:find("entity", 1, true) or pname:find("dummy", 1, true) then
        return true
    end
    return false
end

function RIG.playerOf(m)
    if not m or not m:IsA("Model") then return nil end
    local p = Players:GetPlayerFromCharacter(m)
    if p then return p end
    if CFG.CustomPlayers == false then return nil end
    -- Атрибуты / ObjectValue: Player / Owner / UserId
    for _, k in ipairs(RIG.PLAYER_REF_KEYS) do
        local ov = m:FindFirstChild(k)
        if ov and ov:IsA("ObjectValue") and ov.Value and ov.Value:IsA("Player") then
            return ov.Value
        end
        local attr = m:GetAttribute(k)
        if type(attr) == "string" and attr ~= "" then
            local byName = Players:FindFirstChild(attr)
            if byName and byName:IsA("Player") then return byName end
        end
    end
    local uid = m:GetAttribute("UserId") or m:GetAttribute("PlayerId") or m:GetAttribute("OwnerId")
    if type(uid) == "number" then
        for _, pl in Players:GetPlayers() do
            if pl.UserId == uid then return pl end
        end
    end
    -- Совпадение имени модели с игроком (Phantom Forces / Bad Business / Frontlines / кастомные персонажи в папках)
    local mName = m.Name
    if m.Parent == Workspace or RIG.inEntityFolder(m) then
        local byName = Players:FindFirstChild(mName)
        if byName and byName:IsA("Player") and byName ~= LP then
            return byName
        end
    end
    return nil
end

function RIG.isMapLike(m)
    if not m or not m:IsA("Model") or m == Workspace then return true end
    if m:IsA("Accessory") or m:IsA("Tool") then return true end
    if m:FindFirstAncestorOfClass("Accessory") or m:FindFirstAncestorOfClass("Tool") then return true end
    -- Проверяем также контейнеры предков: модели декора часто называются Room/Part,
    -- но лежат внутри Map, Buildings, Walls, Props и других явно статических папок.
    local ancestor = m
    while ancestor and ancestor ~= Workspace do
        if RIG.MAP_BLACKLIST[string.lower(ancestor.Name)] then return true end
        if ancestor ~= m and RIG.ENTITY_FOLDERS[string.lower(ancestor.Name)] then break end
        ancestor = ancestor.Parent
    end
    -- Если внутри модели лежит персонаж игрока — это контейнер/карта, а не персонаж
    for _, pl in Players:GetPlayers() do
        if pl.Character and pl.Character ~= m and pl.Character:IsDescendantOf(m) then
            return true
        end
    end
    return false
end

function RIG.characterLike(m)
    if not m or not m:IsA("Model") then return false end
    -- Реальные персонажи и явно выбранные модели имеют приоритет над именами контейнеров карты.
    if RIG.playerOf(m) then return RIG.root(m) ~= nil end
    if not CFG.ModelNames:match("^%s*$") and RIG.matches(m) then return RIG.root(m) ~= nil end
    if RIG.isMapLike(m) then return false end
    if m:FindFirstChildOfClass("Humanoid") then return true end
    if RIG.hasTag(m) then
        -- Общие теги вроде Target/Character допустимы только на модели с формой рига.
        -- Явные боевые теги оставляют поддержку односоставных NPC/мишеней.
        local explicit = false
        for _, tag in ipairs(RIG.EXPLICIT_ENTITY_TAGS) do
            if RIG.collectionService:HasTag(m, tag) then explicit = true break end
        end
        if explicit or (RIG.head(m) and (RIG.body(m) or RIG.root(m))) then return RIG.root(m) ~= nil end
    end
    -- Базовый риг: прямые части Head + Body/Root (работает всегда)
    local head = RIG._firstIn(m, RIG.HEAD_NAMES)
    local body = RIG._firstIn(m, RIG.BODY_NAMES) or RIG._firstIn(m, RIG.ROOT_NAMES)
    if head and body then return true end
    if CFG.AllModels == false then return false end
    -- Ограничение размера: огромные модели (>250 студов) — декорации/карта, не NPC
    local okSz, ext = pcall(function() return m:GetExtentsSize() end)
    if okSz and typeof(ext) == "Vector3" and (ext.X > 250 or ext.Y > 250 or ext.Z > 250) then
        return false
    end
    -- 1. Вложенные контейнеры рига (Body / Rig / Hitboxes / Character / Mesh): Bad Business, Frontlines, Custom FPS
    for _, subName in ipairs(RIG.SUB_CONTAINERS) do
        local sub = m:FindFirstChild(subName)
        if sub then
            if sub:FindFirstChildOfClass("Humanoid") then return true end
            local sh = RIG._firstIn(sub, RIG.HEAD_NAMES) or head
            local sb = RIG._firstIn(sub, RIG.BODY_NAMES) or RIG._firstIn(sub, RIG.ROOT_NAMES) or body
            if sh and sb then return true end
        end
    end
    -- 2. AnimationController / Skinned Mesh (монстры, животные, роботы, цельные меши с костями)
    if m:FindFirstChildOfClass("AnimationController") or (m:FindFirstChild("HumanoidRootPart") and m:FindFirstChildWhichIsA("BasePart", true)) then
        local firstPart = m:FindFirstChildWhichIsA("BasePart", true)
        if firstPart then return true end
    end
    -- 3. Модели с Health / HP значением или атрибутом (дроны, турели, мехи, боссы, манекены, техника)
    local hp = RIG.health(m)
    if type(hp) == "number" and RIG.root(m) ~= nil then
        return true
    end
    -- 4. Модели в известных папках врагов / NPC / ботов / игроков / команд
    if RIG.inEntityFolder(m) and RIG.root(m) ~= nil then
        return true
    end
    -- 5. Кастомная модель игрока (по имени/атрибуту/ObjectValue)
    if RIG.playerOf(m) ~= nil and RIG.root(m) ~= nil then
        return true
    end
    return false
end

function RIG.alive(m)
    if not m or not m.Parent or not m:IsDescendantOf(Workspace) then return false end
    if m:GetAttribute("Dead") == true or m:GetAttribute("IsDead") == true
        or m:GetAttribute("Alive") == false or m:GetAttribute("IsAlive") == false
        or m:GetAttribute("Knocked") == true or m:GetAttribute("Downed") == true
        or m:GetAttribute("Ragdoll") == true or m:GetAttribute("Ragdolled") == true then
        return false
    end
    local attrHp = m:GetAttribute("Health")
    if type(attrHp) ~= "number" then attrHp = m:GetAttribute("HP") end
    if type(attrHp) == "number" and (attrHp <= 0 or attrHp ~= attrHp) then return false end
    local plr = RIG.playerOf(m)
    if plr then
        -- Старый труп / клон-ragdoll персонажа (у игрока уже другой Character) -> мёртв
        if plr.Character ~= nil and plr.Character ~= m then return false end
        if plr:GetAttribute("Dead") == true or plr:GetAttribute("IsDead") == true
            or plr:GetAttribute("Alive") == false or plr:GetAttribute("IsAlive") == false then
            return false
        end
        local pHp = plr:GetAttribute("Health")
        if type(pHp) ~= "number" then pHp = plr:GetAttribute("HP") end
        if type(pHp) == "number" and (pHp <= 0 or pHp ~= pHp) then return false end
    end
    local hum = m:FindFirstChildOfClass("Humanoid")
    if hum then
        if hum.Health <= 0 or hum.Health ~= hum.Health then return false end
        local okS, st = pcall(function() return hum:GetState() end)
        if okS and st == Enum.HumanoidStateType.Dead then return false end
        -- Проверяем также кастомные NumberValue/IntValue HP внутри модели (Bloxstrike / Strike Force / ACS)
        for _, k in ipairs(RIG.ALIVE_VALUE_KEYS) do
            local ch = m:FindFirstChild(k)
            if ch and (ch:IsA("NumberValue") or ch:IsA("IntValue")) and (ch.Value <= 0 or ch.Value ~= ch.Value) then
                return false
            end
        end
        return true
    end
    local hp = RIG.health(m)
    return type(hp) ~= "number" or hp > 0
end

function RIG.fromPart(inst)
    local m = inst
    local best
    while m and m ~= Workspace do
        if m:IsA("Model") then
            if npcs[m] or RIG.playerOf(m) then
                return m
            end
            if not best and RIG.characterLike(m) then
                best = m
            end
        end
        m = m.Parent
    end
    return best
end

function RIG.skeletonPairs(m)
    if not m then return {} end
    local now = os.clock()
    local cached = RIG._skelCache[m]
    if cached and (now - cached.t) < 1.0 then
        local first = cached.out[1]
        if not first or (first[1].Parent ~= nil and first[2].Parent ~= nil) then
            return cached.out
        end
    end
    local out = {}
    local seen = {}
    for _, d in m:GetDescendants() do
        if d:IsA("Motor6D") and d.Part0 and d.Part1 and d.Part0 ~= d.Part1 then
            local p0, p1 = d.Part0, d.Part1
            if p0.Name ~= "HumanoidRootPart" and p1.Name ~= "HumanoidRootPart" then
                local row = seen[p0]
                if not row then row = {} seen[p0] = row end
                if not row[p1] then
                    row[p1] = true
                    table.insert(out, {p0, p1})
                    if #out >= 14 then break end
                end
            end
        end
    end
    if #out == 0 then
        local h, b = RIG.head(m), RIG.body(m) or RIG.root(m)
        if h and b and h ~= b then table.insert(out, {h, b}) end
    end
    RIG._skelCache[m] = {t = now, out = out}
    return out
end

function RIG.kind(m)
    if not m then return "?" end
    if m:FindFirstChild("UpperTorso", true) then return "R15" end
    if m:FindFirstChild("Torso", true) then return "R6" end
    if m:FindFirstChildOfClass("AnimationController") then return "Skinned" end
    if RIG.playerOf(m) then return "CustomPlayer" end
    if RIG.health(m) ~= nil then return "Bot/HP" end
    if RIG.inEntityFolder(m) then return "FolderNPC" end
    return "CustomRig"
end

local function allowed(plr, char)
	if not CFG.On then return false end
    if char and not RIG.matches(char) then return false end
	if plr then
		if plr == LP or GLB.teamExcluded(plr, "WH") or not pv(plr, "TargetWH", CFG.Mode ~= "NPC") then return false end
		if marks[plr.UserId] == "Hide" then return false end
		if CFG.TeamCheck and LP.Team and plr.Team == LP.Team then return false end
		if CFG.FriendMode == "Hide" and friendCache[plr.UserId] then return false end
		return true
	end
	if CFG.Mode == "Players" then return false end
	if CFG.NpcFilter ~= "Off" and #NpcWords > 0 and char then
		local m = GLB.matchNpc(char.Name)
		if (CFG.NpcFilter == "Only" and not m) or (CFG.NpcFilter == "Hide" and m) then return false end
	end
	return true
end

-- приоритет цвета: персональный > отметка > друг > цвет команды > обычный
-- Roblox держит максимум 31 одновременный Highlight на клиенте, причём ВЫКЛЮЧЕННЫЙ
-- (Enabled = false) тоже занимает слот. Поэтому держим экземпляры не у всех
-- отслеживаемых персонажей, а только у видимых: лишние гасим и удаляем, при
-- необходимости создаём заново. Иначе подсветка молча пропадает у части целей.
local function hlSet(char, o, on)
	if on then
		if not (o.h and o.h.Parent) then
			-- прозрачности ставим сразу: созданный «невидимым» Highlight иногда успевает
			-- отрисоваться пустым кадром, и цель кажется неподсвеченной
			o.h = new("Highlight", {
				Name = "TH", Adornee = char, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
				FillColor = o.fill or Color3.fromHSV(0, 0.75, 0.92),
				OutlineColor = o.line or Color3.fromHSV(0, 0, 1),
				FillTransparency = 1 - GLB.alphaFor(o.plr, "Fill", CFG.Fill, 0.45),
				OutlineTransparency = 1 - GLB.alphaFor(o.plr, "Outline", CFG.Outline, 0.8),
			}, char)
		end
	elseif o.h then
		if o.h.Parent then o.h:Destroy() end
		o.h = nil
	end
end

local function paintHL(o)
	local h = o.h
	if not (h and h.Parent) then return end
	h.FillColor = o.fill or Color3.fromHSV(0, 0.75, 0.92)
	h.OutlineColor = o.line or Color3.fromHSV(0, 0, 1)
	h.FillTransparency = 1 - GLB.alphaFor(o.plr, "Fill", CFG.Fill, 0.45)
	h.OutlineTransparency = 1 - GLB.alphaFor(o.plr, "Outline", CFG.Outline, 0.8)
end

local function paintEntryColor(o)
	local fc = pcol(o.plr, "Fill")
	if not fc then
		local tcf = TC.get(o.plr, "Team")
		if o.plr then
			local id, tm = o.plr.UserId, o.plr.Team
			if marks[id] == "Mark" then
				fc = hsv(col.Mark)
			elseif CFG.FriendMode == "Color" and friendCache[id] then
				fc = hsv(col.Friend)
			elseif tcf then
				fc = tcf
			elseif CFG.TeamColors and tm and tm.TeamColor then
				fc = tm.TeamColor.Color
			else
				fc = hsv(col.Fill)
			end
		else
			fc = tcf or hsv(col.NPC)
		end
	end
	o.fill = fc
	o.line = pcol(o.plr, "Outline") or TC.get(o.plr, "Box") or hsv(col.Outline)
	paintHL(o)
end

local function refreshHL()
	for _, o in esp do
		paintEntryColor(o)
	end
end

local NONE = Enum.HumanoidDisplayDistanceType.None
function GLB.restoreNative(o)
	if not o.hidNative then return end
	o.hidNative = false
	local hum = o.hum
	if hum and hum.Parent and o.origDDT then
		pcall(function() hum.DisplayDistanceType = o.origDDT end)
	end
end

local function unhl(char, fade)
	if not char then return end
	local o = esp[char]
	if not o then return end
	esp[char] = nil
	GLB.restoreNative(o)
	if o.nb then o.nb:Destroy() end
	if o.hb then o.hb:Destroy() end
	if o.tr then o.tr:Destroy() end
	if o.mk then o.mk:Destroy() end
	for _, f in o.sk or {} do f:Destroy() end
	local h = o.h
	if h and h.Parent then
		if fade and CFG.Anim then
			local t = TS:Create(h, TweenInfo.new(0.25), {FillTransparency = 1, OutlineTransparency = 1})
			t.Completed:Once(function() if h.Parent then h:Destroy() end end)
			t:Play()
		else
			h:Destroy()
		end
	end
	o.h = nil
end

local function dohl(char, plr)
	if not char then return end
	unhl(char)
	if not allowed(plr, char) then return end
	local o = {plr = plr}
	esp[char] = o
	paintEntryColor(o) -- считает цвет только для нового персонажа O(1); Highlight создаст frame() у видимых
	local function setup()
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = RIG.root(char)
		local head = RIG.head(char) or root
		if not (head and root) then return false end
		o.hum = hum
		o.root = root
		o.nb = new("BillboardGui", {
			Adornee = head, Size = O(200, 26), StudsOffset = Vector3.new(0, 2.4, 0),
			AlwaysOnTop = true, Enabled = false,
		}, char)
		o.nl = new("TextLabel", {
			Size = S(1, 1), BackgroundTransparency = 1,
			FontFace = GB, TextStrokeTransparency = 0.3,
		}, o.nb)
		o.hb = new("BillboardGui", {
			Adornee = root, Size = S(2.4, 5.2), StudsOffset = Vector3.new(2.9, 0, 0),
			AlwaysOnTop = true, Enabled = false,
		}, char)
		o.bg = new("Frame", {Size = S(0.12, 1), BackgroundColor3 = C.B, BackgroundTransparency = 0.3, BorderSizePixel = 0}, o.hb)
		o.bar = new("Frame", {AnchorPoint = V2(0, 1), Position = S(0, 1), BorderSizePixel = 0}, o.bg)
		o.pct = new("TextLabel", {
			Size = S(1, 0.3), Position = S(0, 0.35), BackgroundTransparency = 1,
			TextScaled = true, FontFace = GB, TextXAlignment = XL,
			TextStrokeTransparency = 0.3,
		}, o.hb)
		if hum then hum.Died:Once(function()
			if CFG.HideDead and esp[char] == o then unhl(char, true) end
		end) end
		return true
	end
	task.spawn(function()
		for i = 1, 25 do
			if esp[char] ~= o or not char.Parent then return end
			if setup() then return end
			task.wait(i < 10 and 0.2 or 1)
		end
	end)
end

local function upd(char, plr)
	if not char then return end
	if allowed(plr, char) then
		if not esp[char] then dohl(char, plr) end
	else
		unhl(char, true)
	end
end

GLB.friendPending = {}
GLB.friendRetry = {}
local function checkFriend(p)
	local id = p.UserId
	if friendCache[id] ~= nil or GLB.friendPending[id] then return end
	local now = os.clock()
	if (GLB.friendRetry[id] or 0) > now then return end
	GLB.friendPending[id] = true
	task.spawn(function()
		local ok, res = pcall(function() return LP:IsFriendsWith(id) end)
		GLB.friendPending[id] = nil
		if ok then
			friendCache[id] = (res == true)
			GLB.friendRetry[id] = nil
			if CFG.FriendMode ~= "Off" and p.Parent then
				upd(p.Character, p)
				refreshHL()
			end
		else
			-- Временный сетевой сбой не кешируем навсегда как false: повторим через 20 с
			GLB.friendRetry[id] = os.clock() + 20
		end
	end)
end

function GLB.checkFriendsNow()
	for _, p in Players:GetPlayers() do
		if p ~= LP then checkFriend(p) end
	end
end

function GLB.isIgnoredFriend(plr)
	if not AIMCFG.IgnoreFriends or not plr then return false end
	local cached = friendCache[plr.UserId]
	if cached == nil then
		checkFriend(plr)
		return false
	end
	return cached == true
end

local function updAll()
	for _, p in Players:GetPlayers() do
		if p ~= LP then
			if CFG.FriendMode ~= "Off" or AIMCFG.IgnoreFriends then checkFriend(p) end
			upd(p.Character, p)
		end
	end
	for m in npcs do upd(m, RIG.playerOf(m)) end
	refreshHL()
end

local function untrack(p)
	unhl(p.Character)
	-- Полная зачистка: если игрок вышел после респавна или с уже удалённым Character, не оставляем висячий Highlight
	local stale
	for ch, o in esp do
		if o.plr == p then
			stale = stale or {}
			table.insert(stale, ch)
		end
	end
	if stale then
		for _, ch in stale do unhl(ch) end
	end
	for _, c in pconn[p] or {} do c:Disconnect() end
	pconn[p] = nil
end

local function track(p)
	if p == LP then return end
	if pconn[p] then untrack(p) end
	pconn[p] = {
		p.CharacterAdded:Connect(function(c)
            npcs[c] = nil
            if npcConn[c] then npcConn[c]:Disconnect(); npcConn[c] = nil end
            -- старый персонаж: снять его подсветку и рамки, иначе они висят на трупе и
            -- занимают слот Highlight у Roblox (после респавна «подсвечивает не всех»)
            for ch in esp do
                if esp[ch].plr == p and ch ~= c then unhl(ch) end
            end
            dohl(c, p)
        end),
		p.CharacterRemoving:Connect(function(c) unhl(c) end),
		p:GetPropertyChangedSignal("Team"):Connect(function()
			upd(p.Character, p)
			refreshHL()
			if plrHook then plrHook(p) end
		end),
	}
	if CFG.FriendMode ~= "Off" or AIMCFG.IgnoreFriends then checkFriend(p) end
	if p.Character then
        npcs[p.Character] = nil
        if npcConn[p.Character] then npcConn[p.Character]:Disconnect(); npcConn[p.Character] = nil end
        dohl(p.Character, p)
    end
end

local function addNpc(inst)
    task.defer(function()
        if not alive then return end
        local m = inst:IsA("Model") and inst or inst:FindFirstAncestorOfClass("Model")
        if not m or npcs[m] or not m:IsDescendantOf(Workspace) or not RIG.characterLike(m) then return end
        if Players:GetPlayerFromCharacter(m) or (LP.Character and (m == LP.Character or m:IsDescendantOf(LP.Character))) then return end
        local customPlr = RIG.playerOf(m)
        if customPlr == LP then return end
        npcs[m] = true
        npcConn[m] = m.AncestryChanged:Connect(function()
            if not m:IsDescendantOf(Workspace) then
                unhl(m)
                npcs[m] = nil
                if npcConn[m] then npcConn[m]:Disconnect(); npcConn[m] = nil end
            end
        end)
        upd(m, customPlr)
    end)
end
-- Убираем модели, которые больше не соответствуют явному фильтру или автоматически распознаваемым ригам.
local function pruneModels()
    for m in npcs do
        if not m:IsDescendantOf(Workspace) or not RIG.characterLike(m) or Players:GetPlayerFromCharacter(m) then
            unhl(m)
            npcs[m] = nil
            if npcConn[m] then npcConn[m]:Disconnect(); npcConn[m] = nil end
        end
    end
end
-- Явный фильтр имён позволяет зарегистрировать любой Model с BasePart, даже без Humanoid.
local function scanModels()
    task.spawn(function()
        local count = 0
        for _, d in Workspace:GetDescendants() do
            if not alive then return end
            if d:IsA("Model") then addNpc(d) end
            count += 1
            if count % 400 == 0 then task.wait() end
        end
    end)
end

local lastWork = 0
GLB._lastRank, GLB._lastLbl = 0, 0
local function setp(o, k, v) if o[k] ~= v then o[k] = v end end
local function frame()
	local now = os.clock()
	local dt = now - lastT
	lastT = now
	fps += (1 / math.max(dt, 1e-3) - fps) * 0.08
	local hz = CFG.EspHz
	-- ограничение работает на любой выбранной частоте: на 120-Гц экране "60 Hz" теперь реально 60,
	-- а не полная частота кадров (раньше при hz = 60 условие не срабатывало никогда)
	if hz > 0 and now - lastWork < 1 / hz - 0.004 then return end
	lastWork = now
	local cam = Workspace.CurrentCamera
	local camPos = cam and cam.CFrame.Position
	local rb = CFG.Rainbow and Color3.fromHSV(now * 0.25 % 1, math.max(col.Fill.s, 0.6), math.max(col.Fill.v, 0.8))
	local doRank = now - GLB._lastRank > 0.25
	local doLbl = now - GLB._lastLbl > 0.1
	local list = doRank and {} or nil
	if doRank then GLB._lastRank = now end
	if doLbl then GLB._lastLbl = now end
	local hideNative = CFG.On and CFG.Names and CFG.HideNative
	local pc, nc = 0, 0
	local staleChars
	for char, o in esp do
		if not char.Parent or not char:IsDescendantOf(Workspace) then
			staleChars = staleChars or {}
			table.insert(staleChars, char)
		else
			if not (o.root and o.root.Parent) then o.root = RIG.root(char) end
			if o.hum and not o.hum.Parent then o.hum = char:FindFirstChildOfClass("Humanoid") end
			if o.plr then pc += 1 else nc += 1 end
			local dist = (camPos and o.root) and (o.root.Position - camPos).Magnitude or 0
			o.dist = dist
			local far = CFG.MaxDist < DIST_MAX and dist > CFG.MaxDist
			if list and not far then table.insert(list, o) end
			local limited = CFG.Limit and (o.rank or 0) > CFG.LimitN
			local vis = not far and not limited and (not CFG.HideDead or RIG.alive(char))
			-- Highlight создаём только для видимых целей: у Roblox лимит 31 экземпляр,
			-- и выключенный тоже занимает слот (иначе подсветка пропадает у части целей)
			local want = (pv(o.plr, "Hl", CFG.Hl) and vis) and true or false
			hlSet(char, o, want)
			local hum = o.hum
			local hpNow, hpMax = RIG.health(char)
			local hasHp = hpNow ~= nil
			local f = hasHp and math.clamp(hpNow / math.max(hpMax or 100, 1), 0, 1) or 1
			local marked = o.plr and marks[o.plr.UserId] == "Mark"
			local isFr = o.plr and CFG.FriendMode == "Color" and friendCache[o.plr.UserId]
			local ps = psOf(o.plr)
			local custom = ps and ps.cols and ps.cols.Fill
			if want and not marked and not custom and not isFr then
				local fc = o.fill
				if CFG.HPColor and hasHp then fc = Color3.fromHSV(f * 0.33, 0.85, 0.95) end
				if rb then fc = rb end
				-- здоровье и радуга меняются каждый кадр: перекрашиваем, только если цвет реально другой
				if o.h and fc and o.h.FillColor ~= fc then o.h.FillColor = fc end
			end
			if CFG.Tracers or CFG.Skeleton or CFG.Marker or o.tr or o.sk or o.mk then
				local okT, eT = pcall(TC.draw, o, char, vis, cam)
				if not okT and not TC.warned then TC.warned = true warn("[Enkaisy] team colors draw error: " .. tostring(eT)) end
			end
			if hum then
				-- прячем родные ники игры, пока включены наши Names
				if hideNative then
					if not o.hidNative then
						o.origDDT = hum.DisplayDistanceType
						o.hidNative = true
					end
					if hum.DisplayDistanceType ~= NONE then hum.DisplayDistanceType = NONE end
				elseif o.hidNative then
					GLB.restoreNative(o)
				end
			end
			if o.nl then
				local showN, showD = pv(o.plr, "Name", CFG.Names), pv(o.plr, "Dist", CFG.Dist)
				local showName = (showN or showD) and vis
				setp(o.nb, "Enabled", showName)
				if showName and doLbl then
					local txt = ""
					if showN then
						local n = o.plr and (CFG.Disp and o.plr.DisplayName or o.plr.Name) or char.Name
						txt = n:sub(1, CFG.NameLen)
					end
					if showD then
						txt = txt .. (txt ~= "" and " " or "") .. "[" .. math.floor(dist + 0.5) .. "m]"
					end
					-- размер надписи зависит от расстояния: ближе — крупнее
					local k = CFG.DistScale and math.clamp(1.15 - dist / 300, 0.5, 1.15) or 1
					local sz = math.floor(CFG.NameSize * k + 0.5)
					setp(o.nl, "Text", txt)
					setp(o.nl, "TextSize", sz)
					setp(o.nl, "TextColor3", pcol(o.plr, "Name") or TC.get(o.plr, "Name") or hsv(col.Name))
					setp(o.nb, "Size", O(200, sz + 10))
				end
				local hpOn = pv(o.plr, "HP", CFG.HP)
				local showHB = hasHp and (hpOn or CFG.Pct) and vis
				setp(o.hb, "Enabled", showHB)
				if showHB and doLbl then
					local c = Color3.fromHSV(f * 0.33, 0.85, 0.95)
					setp(o.bg, "Visible", hpOn and not CFG.Pct)
					setp(o.pct, "Visible", CFG.Pct)
					setp(o.bar, "Size", S(1, f))
					setp(o.bar, "BackgroundColor3", c)
					setp(o.pct, "Text", math.floor(f * 100 + 0.5) .. "%")
					setp(o.pct, "TextColor3", c)
				end
			end
		end
	end
	if staleChars then
		for _, ch in staleChars do unhl(ch) end
	end
	if list then
		-- Не позволяем ближайшим NPC занять лимит Highlight и вытеснить игроков.
		-- Среди игроков и среди NPC сохраняем сортировку по дистанции.
		table.sort(list, function(a, b)
			if (a.plr ~= nil) ~= (b.plr ~= nil) then return a.plr ~= nil end
			return a.dist < b.dist
		end)
		for i, o in list do o.rank = i end
	end
	if counterLbl then
		local txt = "Players: " .. pc .. " • NPC: " .. nc
		if counterLbl.Text ~= txt then counterLbl.Text = txt end
	end
	if doLbl and statusFn then statusFn() end
	-- FPS и пинг
	if statsCard and CFG.ShowStats and now - lastStat > 0.5 then
		lastStat = now
		local fr, pg = math.floor(fps + 0.5), math.floor(getPing() + 0.5)
		-- в подписи видно, работает ли снятие лимита: «FPS / лимит»
		local capTxt = ""
		if CFG.FpsUnlock then
			if GLB.FpsMethod == "none" then
				capTxt = " (нет доступа)" -- ни сеттера, ни FFlag: остаётся лимит клиента
			elseif (GLB.FpsApplied or 0) == 0 then
				capTxt = " (unlock)"
			else
				capTxt = " /" .. GLB.FpsApplied
			end
		end
		statsFps.Text = fr .. " FPS" .. capTxt
		statsPing.Text = pg .. " ms"
		statsFps.TextColor3 = fr >= 50 and GOOD or fr >= 30 and MID or BAD
		statsPing.TextColor3 = pg <= 100 and GOOD or pg <= 200 and MID or BAD
	end
	-- Сохранение сюда специально НЕ ставим. Раньше здесь каждые 0.5 с вызывался saveNow():
	-- это запись файла в игровом кадре (и она же перезаписывала сейв дефолтами, если
	-- настройки ещё не применились). Хватает явных вызовов: изменение настройки,
	-- сворачивание окна, кнопка «Выгрузить» и stop(). При старте файл синхронизируется
	-- первым же изменением.
end

-- ===== Перетаскивание =====
-- один общий обработчик на все ползунки: слушаются только активные касания (без лишней нагрузки)
local dragMoves, dragEnds = {}, {}
on(UIS.InputChanged, function(i)
	for fn in dragMoves do pcall(fn, i) end
end)
-- Одна общая точка сохранения: любое отпускание пальца (переключатель, кнопка, ползунок,
-- палитра) ставит запись в очередь. Раньше файл писался только при сворачивании окна,
-- «Выгрузить» и раз в 0.5 с в кадровом цикле ESP — изменения перед закрытием игры терялись.
on(UIS.InputEnded, function(i)
	local snap = {}
	for fn in dragEnds do table.insert(snap, fn) end
	for _, fn in ipairs(snap) do pcall(fn, i) end
		if #snap > 0 or (GLB.menuOpen and press(i)) then
			if GLB.saveSoon then GLB.saveSoon() end
		end
end)
local function drag(f, cb, onStart, onEnd)
	local act
	local function u(pos)
		local a, s = f.AbsolutePosition, f.AbsoluteSize
		if s.X <= 1e-3 or s.Y <= 1e-3 then return end
		cb(math.clamp((pos.X - a.X) / s.X, 0, 1), math.clamp((pos.Y - a.Y) / s.Y, 0, 1))
	end
	local function moved(i)
		if act and move(i) and (i == act or i.UserInputType == UT.MouseMovement) then u(i.Position) end
	end
	local function ended(i)
		if act and (i == act or i.UserInputType == UT.MouseButton1) then
			act = nil
			dragMoves[moved], dragEnds[ended] = nil, nil
			if onEnd then onEnd() end
		end
	end
	on(f.InputBegan, function(i)
		if not press(i) then return end
		act = i
		dragMoves[moved], dragEnds[ended] = true, true
		if onStart then onStart() end
		u(i.Position)
	end)
end

-- держит плавающий элемент целиком на экране (с учётом AnchorPoint и UIScale); положение хранит в долях родителя
local function clampGui(o, m)
	local host = o.Parent
	if not host or not host:IsA("GuiBase2d") then return end
	local gs, sz = host.AbsoluteSize, o.AbsoluteSize
	if gs.X < 50 or gs.Y < 50 then return end
	m = m or 6
	local a, p = o.AnchorPoint, o.Position
	local x, y = p.X.Scale * gs.X + p.X.Offset, p.Y.Scale * gs.Y + p.Y.Offset
	local loX, hiX = m + a.X * sz.X, gs.X - m - (1 - a.X) * sz.X
	local loY, hiY = m + a.Y * sz.Y, gs.Y - m - (1 - a.Y) * sz.Y
	x = hiX < loX and gs.X * a.X or math.clamp(x, loX, hiX)
	y = hiY < loY and gs.Y * a.Y or math.clamp(y, loY, hiY)
	o.Position = U(x / gs.X, 0, y / gs.Y, 0)
end

-- onTap — короткое касание; onEnd — после настоящего перетаскивания (удобно вернуть элемент на экран и сохранить место)
local function movable(handle, target, onTap, onEnd, canDrag)
	local d, m, s0, p0, t = false, false
	on(handle.InputBegan, function(i)
		if press(i) and (not canDrag or canDrag()) then d, m, s0, p0, t = true, false, i.Position, target.Position, i end
	end)
	on(UIS.InputChanged, function(i)
		if not d or not move(i) or not (i == t or i.UserInputType == UT.MouseMovement) then return end
		local dl = i.Position - s0
		if dl.Magnitude > 10 then m = true end
		if m then target.Position = U(p0.X.Scale, p0.X.Offset + dl.X, p0.Y.Scale, p0.Y.Offset + dl.Y) end
	end)
	on(UIS.InputEnded, function(i)
		if d and (i == t or i.UserInputType == UT.MouseButton1) then
			d = false
			if m then
				if onEnd then onEnd() end
			elseif onTap then
				onTap()
			end
		end
	end)
end

-- ===== Общие элементы интерфейса (единый стиль: тёмная карточка + тонкая белая обводка) =====
local function sectionLabel(parent, text, order)
	local l = new("TextLabel", {
		Size = U(1, 0, 0, 16), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = string.upper(text),
		TextColor3 = C.Mut, FontFace = GB, TextSize = labelSize(10), TextXAlignment = XL, TextYAlignment = Enum.TextYAlignment.Bottom,
		TextWrapped = true, LayoutOrder = order or 0,
	}, parent)
	GLB.labels[l] = 10
	new("UIPadding", {PaddingLeft = UDim.new(0, 2), PaddingBottom = UDim.new(0, 1)}, l)
	return l
end

-- Карточки в одну колонку на телефоне и в две в широком окне.
-- applyGridCols перестраивает все сетки сразу.
local gridCols, grids = 1, {}
function GLB.clearUiRegistries()
	table.clear(glass)
	table.clear(grids)
	table.clear(GLB.corners)
	table.clear(GLB.accents)
	table.clear(GLB.floatScales)
	table.clear(GLB.cards)
	table.clear(GLB.lists)
	table.clear(GLB.grids)
	table.clear(GLB.labels)
	table.clear(GLB.side)
	table.clear(GLB.strokes)
	table.clear(GLB.fields)
end
local function applyGridCols(n)
	if n == gridCols then return end
	gridCols = n
	for lay in grids do
		if lay.Parent then
			lay.CellSize = U(1 / n, -Skin.Gap * (n - 1) / n, 0, rowH())
			lay:SetAttribute("Cols", n)
		else
			grids[lay] = nil
		end
	end
end
local function chipGrid(parent, order)
	local g = new("Frame", {Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = order or 0}, parent)
	local lay = new("UIGridLayout", {
		CellSize = U(1 / gridCols, -Skin.Gap * (gridCols - 1) / gridCols, 0, rowH()), CellPadding = O(Skin.Gap, Skin.Gap), SortOrder = Enum.SortOrder.LayoutOrder,
	}, g)
	lay:SetAttribute("Cols", gridCols)
	GLB.grids[lay] = true
	grids[lay] = true
	return g
end

-- Справка общих карточек; окно создаётся главным меню. Реестр также служит поиску.
local helpUI = {items = {}}
helpUI.info = {
 ["Enable ESP"] = {"Включает подсветку игроков и NPC.", "Enables highlights for players and NPCs."},
 ["Aim on"] = {"Включает помощь в наведении.", "Enables aim assistance."},
 ["Auto predict"] = {"Автоматически рассчитывает упреждение движущейся цели.", "Automatically predicts a moving target's position."},
 ["Float button"] = {"Показывает плавающую кнопку AIM.", "Shows the floating AIM button."},

 -- ===== ESP: объяснения к настройкам подсветки =====
 ["Button outline (px)"] = {"Толщина контура кнопок. 0 — кнопки без рамок.", "Button outline thickness in px; 0 removes the frames."},
 ["Button outline transparency"] = {"Насколько прозрачны контуры кнопок: 0% — яркие, 100% — невидимые.", "How transparent button outlines are: 0% solid, 100% invisible."},
 ["Field outline (px)"] = {"Толщина рамки у полей ввода и поиска.", "Border thickness of text fields and the search box."},
 ["Menu outline (px)"] = {"Толщина контура самого окна меню.", "Thickness of the main menu window border."},
 ["Menu outline transparency"] = {"Прозрачность контура окна меню.", "Transparency of the main menu window border."},
 ["CUSTOM PALETTE / СВОЯ ПАЛИТРА"] = {"Любой цвет меню: выбери поверхность и задай цвет RGB-квадратом, полосой оттенка или HEX-кодом.", "Any menu colour: pick a surface and set it with the RGB square, hue bar or a HEX code."},
 ["OUTLINES / КОНТУРЫ"] = {"Толщина и прозрачность рамок: кнопки, поля и само окно настраиваются отдельно.", "Thickness and transparency of frames: buttons, fields and the window are separate."},
 ["Fill strength"] = {"Плотность внутренней заливки Highlight. Ниже — лучше виден материал тела.", "Density of the Highlight fill. Lower values show the body material better."},
 ["Transparency"] = {"Дополнительная прозрачность тела поверх прозрачности материала.", "Extra body transparency on top of the material's own transparency."},
 ["Animation speed"] = {"Общая скорость анимации: перелив цвета, узор, эффекты.", "Overall animation speed: color cycling, pattern, effects."},
 ["Target lock"] = {"Удерживает выбранную цель.", "Keeps the selected target locked."},
 ["Highlight"] = {"Подсвечивает цели.", "Highlights targets."},
 ["Names"] = {"Показывает имена целей.", "Shows target names."},
 ["HP bar"] = {"Показывает полосу здоровья.", "Shows the health bar."},
 ["HP %"] = {"Показывает здоровье в процентах.", "Shows health as a percentage."},
 ["Team check"] = {"Исключает игроков своей команды.", "Excludes players on your team."},
 ["AIM"] = {"Если выключить для команды, Aim не выбирает игроков этой команды.", "When off for a team, Aim will not target that team's players."},
 ["TRIG"] = {"Если выключить для команды, Triggerbot не реагирует на игроков этой команды.", "When off for a team, Triggerbot ignores that team's players."},
 ["WH"] = {"Если выключить для команды, WH/ESP скрывает игроков этой команды.", "When off for a team, WH/ESP hides that team's players."},
 ["Hide dead"] = {"Скрывает погибшие цели.", "Hides dead targets."},
 ["Rainbow"] = {"Меняет цвет подсветки по радуге.", "Cycles highlight colors through the rainbow."},
 ["Display name"] = {"Показывает отображаемое имя игрока.", "Shows the player's display name."},
 ["Distance"] = {"Показывает расстояние до цели.", "Shows the distance to the target."},
 ["HP color"] = {"Меняет цвет по уровню здоровья.", "Changes color based on health."},
 ["Far marker"] = {"Рисует рамку вокруг далёкой цели: подсветка вдали почти не видна, а маркер виден всегда.", "Draws a frame around distant targets: highlights fade at range, the marker stays visible."},
 ["Marker from"] = {"Дистанция, с которой появляется маркер далёкой цели (в метрах). Ближе цель подсвечивается обычным Highlight.", "Distance at which the far marker appears (in meters). Closer targets use the regular Highlight."},
 ["Limit nearest"] = {"Ограничивает отображение ближайшими целями.", "Limits display to the nearest targets."},
 ["Hide native"] = {"Скрывает стандартные метки Roblox.", "Hides Roblox's native labels."},
 ["Friends"] = {"Выбирает, как отображать друзей; в режиме Color используется выбранный цвет друзей.", "Chooses how friends are displayed; Color mode uses the chosen friend color."},
 ["Fill strength"] = {"Настраивает силу заливки подсветки.", "Adjusts highlight fill strength."},
 ["Outline opacity"] = {"Настраивает непрозрачность контура.", "Adjusts outline opacity."},
 ["Name size"] = {"Изменяет размер имени.", "Changes the name text size."},
 ["Name length"] = {"Ограничивает длину имени.", "Limits the length of names."},
 ["Max distance"] = {"Ограничивает расстояние до цели.", "Limits target distance."},
 ["Limit count"] = {"Ограничивает количество целей.", "Limits the number of targets."},
 ["Show Tracers"] = {"Показывает линии к целям.", "Shows lines to targets."},
 ["Show Skeleton"] = {"Показывает скелет целей.", "Shows target skeletons."},
 ["FPS cap"] = {"Ограничивает частоту кадров, если доступно.", "Limits the frame rate when supported."},
 ["ESP update rate"] = {"Изменяет частоту обновления ESP.", "Changes the ESP update rate."},
 ["Image fit"] = {"Выбирает способ размещения фоновой картинки.", "Chooses how the background image fits."},
 ["Multipoint"] = {"Ищет видимую точку на краях хитбокса.", "Searches for a visible point around the hitbox edges."},
 ["Adv predict"] = {"Учитывает движение цели и падение пули; нужны атрибуты BulletSpeed и BulletGravity.", "Accounts for target motion and bullet drop; requires BulletSpeed and BulletGravity."},
 ["Hitbox"] = {"Расширяет виртуальный хитбокс тела; размер ограничен сервером.", "Expands the virtual body hitbox; the server limits its size."},
 ["Head hitbox"] = {"Расширяет виртуальный хитбокс головы.", "Expands the virtual head hitbox."},
 ["Hitbox size (studs)"] = {"Размер расширения хитбокса тела в студах.", "Body hitbox expansion in studs."},
 ["Head hitbox size (studs)"] = {"Размер расширения хитбокса головы в студах.", "Head hitbox expansion in studs."},
 ["Hitbox ESP"] = {"Рисует расширенные хитбоксы целей.", "Draws expanded target hitboxes."},
 ["Show head"] = {"Показывает хитбокс головы.", "Shows the head hitbox."},
 ["Show body"] = {"Показывает хитбоксы тела.", "Shows body hitboxes."},
 ["Only target"] = {"Показывает хитбокс только выбранной цели.", "Shows only the selected target's hitbox."},
 ["All targets"] = {"Показывает хитбоксы всех целей.", "Shows hitboxes for all targets."},
 ["Players"] = {"Разрешает выбирать игроков как цели.", "Allows players to be selected as targets."},
 ["NPCs"] = {"Разрешает выбирать NPC как цели.", "Allows NPCs to be selected as targets."},
 ["Wall check"] = {"Проверяет видимость цели через препятствия.", "Checks target visibility through obstacles."},
 ["Target priority"] = {"Выбирает приоритет цели: прицел, расстояние или здоровье.", "Chooses target priority: crosshair, distance or health."},
 ["Aim center"] = {"Выбирает точку отсчёта для наведения.", "Selects the reference point for aiming."},
 ["Auto fallback"] = {"Переходит к следующей доступной части тела.", "Falls back to the next available body part."},
 ["Return to main"] = {"Возвращается к основной части, когда она доступна.", "Returns to the main body part when available."},
 ["Debug HUD"] = {"Показывает диагностическую информацию.", "Shows diagnostic information."},
 ["RCS (recoil control)"] = {"Возвращает камеру в точку прицела после отдачи и гасит увод ствола.", "Pulls the camera back to the aim point after recoil and cancels the muzzle climb."},
 ["RCS strength"] = {"Насколько сильно RCS гасит отдачу: 100% — полностью, 50% — половину, 0% — RCS выключен.", "How much recoil RCS removes: 100% — all of it, 50% — half, 0% — RCS off."},
 ["RCS smoothness"] = {"Скорость выравнивания: 0 — мгновенно, выше — плавнее и мягче.", "How fast recoil is levelled out: 0 — instantly, higher — smoother."},
 ["RCS suppress (no kick)"] = {"Не даёт камере уходить вверх при выстреле: отдача не отрисовывается, ствол не задран.", "Stops the camera from kicking up while shooting: recoil is not shown and the barrel never climbs."},
 ["Triggerbot"] = {"Когда цель попадает в прицел, посылает сигнал нажатия в круг выстрела на экране.", "When a target enters the crosshair, sends a fire signal to the on-screen fire circle."},
 ["Show fire circle"] = {"Показывает на экране круг выстрела, в который триггербот отправляет нажатие.", "Shows the on-screen fire circle where the triggerbot sends its tap/click signal."},
 ["Fire circle size (px)"] = {"Диаметр круга выстрела в пикселях (24…220 px), чтобы точно накрыть кнопку стрельбы.", "Diameter of the fire circle in pixels (24–220 px) to match the game's shoot button."},
 ["Trigger delay (ms)"] = {"Задержка перед выстрелом в миллисекундах после того, как цель попала в прицел.", "Reaction delay in milliseconds before firing once a target enters the crosshair."},
 ["Fire hold time (ms)"] = {"Сколько миллисекунд удерживать нажатие в круге выстрела (в Tap — длительность каждого нажатия).", "How many milliseconds to hold the press on the fire circle (in Tap mode, each pulse length)."},
 ["Trigger radius (px)"] = {"Допуск вокруг прицела в пикселях: 0 — стрелять только при точном попадании луча, больше — запас вокруг точки прицела.", "Tolerance around the crosshair in pixels: 0 fires on direct raycast only, higher adds margin around the aim point."},
 ["Trigger mode"] = {"Hold — держит круг нажатым, пока цель в прицеле; Tap — одиночные импульсы; Burst — очереди по 2–6 выстрелов.", "Hold keeps the fire circle pressed while on target; Tap pulses discrete shots; Burst fires 2–6 round bursts."},
	["Signal method"] = {"Как посылать сигнал в круг: Auto сам подбирает лучший канал для любой поверхности (UI/3D/сенсор), Hybrid шлёт Touch + Mouse одновременно, Touch/Mouse кликают по координатам круга, Gui нажимает кнопку, Tool активирует оружие.", "How to send the fire signal: Auto picks the best channel for any surface (UI/3D/touch), Hybrid sends Touch + Mouse together, Touch/Mouse click the circle coordinates, Gui fires the button, Tool activates the equipped weapon."},
	["All model types (R6/R15/Custom/NPC)"] = {"Автопоиск всех видов моделей для Aim и ESP: R6, R15, Rthro, Skinned Mesh, AnimationController NPC, вложенные риги (Body/Rig/Hitboxes), боты/дроны/турели/боссы с Health и модели из папок врагов/NPC.", "Auto-detect all model types for Aim & ESP: R6, R15, Rthro, Skinned Mesh, AnimationController NPCs, nested rigs (Body/Rig/Hitboxes), bots/drones/turrets/bosses with Health, and models in enemy/NPC folders."},
	["Custom player rigs"] = {"Распознавать кастомные модели игроков в Workspace (по имени, папке Players/Characters/Teams или атрибутам Player/Owner/UserId), даже если Player.Character не используется игрой.", "Detect custom player models in Workspace (by name, Players/Characters/Teams folder, or Player/Owner/UserId attributes) even when the game does not use Player.Character."},
 ["Require weapon (Tool)"] = {"Стрелять только когда в руках персонажа экипирован Tool (оружие). Убирает случайные клики в лобби и без оружия.", "Fire only when a Tool (weapon) is equipped in your character. Prevents accidental clicks in lobbies or unarmed."},
 ["Skip ForceField"] = {"Игнорировать цели под защитным щитом ForceField (не тратит патроны на неуязвимых при спавне).", "Ignore targets protected by a ForceField shield so triggerbot does not waste ammo on spawn-protected players."},
 ["Weapon preset"] = {"Быстрый профиль параметров триггербота под тип оружия: Sniper (голова, пауза), Rifle (очереди Burst), Shotgun (ближняя дистанция), Pistol (быстрый Tap) или Custom.", "Quick triggerbot profile per weapon class: Sniper (head + cooldown), Rifle (Burst), Shotgun (close range), Pistol (fast Tap), or Custom."},
 ["Fire circle slot"] = {"Переключение между 3 сохранёнными позициями и размерами круга выстрела (удобно для разных игр или оружия).", "Switch between 3 saved fire-circle position and size slots for different games or weapons."},
 ["Burst shots"] = {"Сколько выстрелов делать в одной очереди в режиме Trigger mode = Burst (2…6).", "Number of rounds fired per burst when Trigger mode is set to Burst (2–6)."},
 ["Burst gap (ms)"] = {"Пауза в миллисекундах между выстрелами внутри одной очереди Burst.", "Pause in milliseconds between consecutive shots inside a single Burst."},
 ["Post-shot cooldown (ms)"] = {"Пауза после выстрела (Tap) или после завершённой очереди (Burst) — удобно для снайперок и дробовиков.", "Cooldown after a Tap shot or completed Burst — ideal for snipers and shotguns."},
 ["Humanize jitter (±ms)"] = {"Случайный разброс задержки и удержания (±мс), чтобы клики шли в естественном ритме вместо ровного таймера.", "Random timing variation (±ms) on trigger delay and fire hold for a natural, non-robotic rhythm."},
 ["Trigger hitbox"] = {"Фильтр зон попадания для триггербота: Any — любая часть тела, Head — только голова, HeadTorso — голова и торс.", "Body-part filter for triggerbot: Any hits any part, Head fires on head only, HeadTorso fires on head and torso."},
 ["Trigger max dist (st)"] = {"Своя максимальная дистанция срабатывания триггербота в студах (0 = брать Max distance из Aim).", "Independent maximum triggerbot range in studs (0 uses Aim Max distance)."},
 ["Only while Aim locked"] = {"Стрелять только когда Aim Assist активно держит цель — убирает случайные выстрелы при обзоре.", "Fire only when Aim Assist currently has a target locked, preventing stray shots while looking around."},
 ["Only on Target Lock"] = {"Стрелять только по цели, зафиксированной через Target Lock, не отвлекаясь на пробегающих мимо игроков.", "Fire only at the Target Lock model, ignoring other players crossing your crosshair."},
 ["Only while ADS"] = {"Стрелять только во время прицеливания (зажата ПКМ или зум камеры ниже обычного FOV).", "Fire only while aiming down sights (holding RMB or zoomed camera FOV)."},
 ["Lead prediction check"] = {"Проверять в допуске не только текущую позицию части тела, но и точку с учётом скорости цели (упреждение).", "Also test the velocity-predicted lead point in screen tolerance for fast-moving targets."},
 ["Pause on reload"] = {"Автоматически ставит триггербот на паузу, если экипированный Tool перезаряжается или у него 0 патронов.", "Automatically pauses triggerbot when the equipped Tool reports reloading or zero ammo."},
 ["Hold-to-trigger"] = {"Триггербот стреляет только пока ты удерживаешь клавишу Hold trigger key (или плавающую кнопку HOLD TB на экране телефона).", "Triggerbot fires only while holding the Hold trigger key (or the on-screen mobile HOLD TB button)."},
 ["Hold trigger key"] = {"Клавиша или кнопка мыши для режима Hold-to-trigger (E, Q, F, LeftAlt, LeftShift, MouseButton2).", "Keyboard or mouse button used to activate Hold-to-trigger (E, Q, F, LeftAlt, LeftShift, MouseButton2)."},
 ["Circle follows crosshair"] = {"Привязывает координаты круга выстрела прямо к точке прицела (удобно для FPS на ПК без отдельной кнопки огня).", "Links the fire circle position directly to your aim/crosshair point (useful for desktop FPS click-to-shoot)."},
 ["Fire hit flash"] = {"Короткая яркая вспышка и пульсация круга при каждом выстреле + отображение выстрелов/сек (SPS) в статусе.", "Brief bright ring flash on each trigger shot plus live shots-per-second (SPS) readout in status."},
 ["Trigger display mode"] = {"Режим отображения круга триггербота (IRTERCore): TopOverlay — поверх всех меню (максимальный DisplayOrder), InGameUI — внутри HUD игры с управляемым DisplayOrder, InWorld3D — в 3D-пространстве Workspace (перекрывается стенами).", "Triggerbot fire circle display mode (IRTERCore): TopOverlay renders above all menus (max DisplayOrder), InGameUI renders inside game HUD with controllable DisplayOrder, InWorld3D renders in 3D Workspace occluded by walls."},
 ["Trigger UI order"] = {"Порядок слоя DisplayOrder для круга триггербота в режиме InGameUI (-100…200): отрицательные значения — под кнопками игры, положительные — над ними.", "DisplayOrder layer for the triggerbot circle in InGameUI mode (-100 to 200): negative values sit under game buttons, positive values above them."},
 ["Trigger 3D anchor"] = {"К чему привязывается 3D-круг триггербота в режиме InWorld3D: Character — к персонажу, Camera — перед камерой по направлению круга, WorldPoint — к зафиксированной точке в мире.", "Where the 3D triggerbot circle anchors in InWorld3D mode: Character follows your character, Camera sits in front of the camera, WorldPoint stays pinned at a world position."},
 ["Trigger 3D dist (st)"] = {"Дистанция до 3D-круга триггербота перед камерой в студах (режим InWorld3D).", "Distance to the 3D triggerbot circle in front of the camera in studs (InWorld3D mode)."},
 ["Trigger 3D scale"] = {"Масштаб 3D-круга триггербота в пространстве Workspace (0.2×…3.0×).", "Scale multiplier of the 3D triggerbot circle in Workspace (0.2x–3.0x)."},
 ["Keybinds menu"] = {"Показывает компактную перетаскиваемую панель поверх игры: можно добавлять и убирать любые функции и включать их одним нажатием прямо на панели.", "Shows a compact draggable floating panel on screen: add or remove any features and tap them to toggle on or off."},
 ["Keybinds scale"] = {"Общий масштаб плавающей панели KEYBINDS вместе со шрифтом и кнопками (65…160%).", "Overall scale of the floating KEYBINDS panel including text and buttons (65–160%)."},
 ["Keybinds width (px)"] = {"Ширина плавающей панели KEYBINDS в пикселях (130…340 px). Также меняется перетаскиванием правого нижнего угла панели.", "Width of the floating KEYBINDS panel in pixels (130–340 px). Can also be adjusted by dragging the panel's bottom-right corner."},
 ["Keybinds height (px)"] = {"Высота списка функций в панели KEYBINDS: 0 (Auto) подстраивает высоту под число строк, 60…460 px задаёт фиксированную высоту с прокруткой.", "Height of the feature list in KEYBINDS: 0 (Auto) fits the rows automatically, 60–460 px sets a fixed scrollable height."},
 ["Aim speed"] = {"Базовая скорость движения прицела к цели: большее значение — быстрее. Плавность и удержание настраиваются отдельно.", "Base speed of the crosshair moving to the target: higher is faster. Softness and hold are separate settings."},
 ["Aim smoothness"] = {"Мягкость движения: выше — прицел разгоняется и останавливается плавно, без рывков. 0 — резкий мгновенный отклик, скорость при этом не меняется.", "Motion softness: higher accelerates and settles smoothly, without jerks. 0 is an instant response; the speed itself does not change."},
 ["Manual predict (sec)"] = {"Ручное упреждение в секундах.", "Manual prediction time in seconds."},
 ["Auto predict bias (ms)"] = {"Поправка автоматического упреждения в миллисекундах.", "Automatic prediction bias in milliseconds."},
 ["Instant aim"] = {"Мгновенная наводка: как только цель попала в круг, прицел сразу встаёт на неё, без плавного доворота. Speed и Smoothness при этом не работают, перелёта нет. Ниже — угол, в пределах которого доворот мгновенный. Sticker продолжает удерживать цель.", "Instant aim: as soon as a target enters the circle the crosshair snaps onto it, no smooth turn. Speed and Smoothness are ignored, and there is no overshoot. Sticker still holds the target."},
 ["Instant aim angle (deg)"] = {"Предел мгновенного доворота: если цель ближе этого угла — прицел встаёт на неё сразу; если дальше (например, после сильной отдачи) — доводит обычным плавным путём.", "Instant turn limit: within this angle the crosshair snaps onto the target at once; beyond it (e.g. after heavy recoil) it turns smoothly as usual."},
 ["Sticker (hold on target)"] = {"Сила удержания: выше — прицел плотнее держится за цель, сильнее сопротивляется уводу и не перескакивает на соседние цели. 0 — легко срывается с цели.", "Hold strength: higher keeps the crosshair on the target, resists your own drag and never jumps to neighbours. 0 releases the target easily."},
 ["Aim max distance"] = {"Максимальная дистанция цели для наводки, студы.", "Maximum target distance for aim assist, in studs."},
 ["ESP max distance"] = {"Максимальная дистанция, на которой ESP показывает цели.", "Maximum distance at which ESP shows targets."},
 ["Team check (Aim)"] = {"Не выбирать игроков своей команды целью наводки.", "Never select teammates as aim targets."},
 ["Ignore friends (Aim)"] = {"Не наводиться на друзей из Roblox.", "Never aim at Roblox friends."},
 ["FOV circle"] = {"Показывает круг FOV при включённом Aim.", "Shows the FOV circle while Aim is enabled."},
 ["Fill"] = {"Включает заливку круга.", "Enables the circle fill."},
 ["Fill circle"] = {"Заливка внутри круга FOV.", "Fill inside the FOV circle."},
 ["Highlight on target"] = {"Меняет цвет круга при захвате цели.", "Changes the circle color when a target is acquired."},
 ["Dynamic FOV"] = {"Меняет радиус FOV в зависимости от расстояния до цели.", "Changes the FOV radius based on target distance."},
 ["Target animation"] = {"Показывает анимацию появления, захвата и потери цели.", "Shows animations when a target appears, is acquired or lost."},
 ["Animation style"] = {"Выбирает форму индикатора цели.", "Selects the target indicator shape."},
 ["Animation speed"] = {"Изменяет скорость анимации цели.", "Changes the target animation speed."},
 ["Visual preset"] = {"Выбирает готовый стиль отображения хитбоксов, не меняя их размер.", "Selects a hitbox visual preset without changing hitbox size."},
 ["Outline = fill color"] = {"Использует цвет заливки для обводки хитбокса.", "Uses the hitbox fill color for its outline."},
 ["Capture color"] = {"Окрашивает захваченную цель в цвет Locked.", "Tints the locked target using the Locked color."},
 ["Hitbox transparency"] = {"Общая прозрачность изображения хитбоксов.", "Overall hitbox visual transparency."},
 ["Fill transparency"] = {"Прозрачность заливки хитбоксов; 100% скрывает заливку.", "Hitbox fill transparency; 100% hides the fill."},
 ["Outline thickness (px)"] = {"Толщина обводки хитбоксов в пикселях.", "Hitbox outline thickness in pixels."},
 ["Distance limit (studs)"] = {"Максимальная дистанция отображения хитбоксов в студах.", "Maximum hitbox display distance in studs."},
 ["Edges (края)"] = {"Разрешает Multipoint проверять края выбранной части.", "Allows Multipoint to check the selected part's edges."},
 ["Head"] = {"Разрешает Multipoint искать точку на голове.", "Allows Multipoint to search the head."},
 ["Torso"] = {"Разрешает Multipoint искать точку на туловище.", "Allows Multipoint to search the torso."},
 ["Arms"] = {"Разрешает Multipoint искать точку на руках.", "Allows Multipoint to search the arms."},
 ["Legs"] = {"Разрешает Multipoint искать точку на ногах.", "Allows Multipoint to search the legs."},
 ["Visibility from head"] = {"Проверяет видимость от головы персонажа вместо камеры.", "Checks visibility from the character's head instead of the camera."},
 ["Main part"] = {"Выбирает основную часть тела в очереди приоритетов.", "Selects the primary body part in the priority order."},
 ["Lock release radius, px"] = {"Радиус удержания цели в пикселях: пока цель ближе этого расстояния к точке наведения, Target Lock её не отпускает.", "Lock release radius in pixels: while the target stays within this distance from the aim point, Target Lock keeps it."},
 ["Lock release radius, %"] = {"Расстояние от центра наведения, после которого захват отпускается, в процентах короткой стороны экрана.", "Distance from the aim center at which a target lock is released, as a percentage of the shorter screen side."},
 ["FOV Size (diameter, px)"] = {"Диаметр круга и области выбора цели в пикселях экрана: 5…360. Пиксели одинаковы на любом устройстве, поэтому 200 px — это всегда 200 px.", "Diameter of the circle and of the target-selection area, in screen pixels: 5…360. Pixels mean the same on every device, so 200 px always is 200 px."},
 ["FOV Size (diameter, % of screen)"] = {"Диаметр круга и области выбора цели в процентах короткой стороны экрана.", "Circle and target selection diameter as a percentage of the shorter screen side."},
 ["FOV Transparency"] = {"Прозрачность контура круга FOV.", "Transparency of the FOV circle outline."},
 ["FOV Thickness"] = {"Толщина контура круга FOV.", "Thickness of the FOV circle outline."},
 ["Fill Transparency"] = {"Прозрачность заливки круга FOV.", "Transparency of the FOV circle fill."},
 ["Circle render mode"] = {"Режим отображения круга (IRTERCore): TopOverlay — поверх всех меню и интерфейсов (макс. DisplayOrder), InGameUI — внутри игрового интерфейса с настраиваемым DisplayOrder, InWorld3D — в 3D-мире Workspace (перекрывается стенами и объектами).", "Circle display mode (IRTERCore): TopOverlay renders above all UI (max DisplayOrder), InGameUI renders inside game UI with configurable DisplayOrder, InWorld3D renders in Workspace 3D space occluded by walls and objects."},
 ["In-Game UI DisplayOrder"] = {"Порядок слоя DisplayOrder в режиме InGameUI (-100…200): отрицательные значения прячут круг под игровыми кнопками, положительные поднимают над ними.", "DisplayOrder layer for InGameUI mode (-100 to 200): negative values place the circle behind game buttons, positive values place it above them."},
 ["3D world anchor"] = {"Привязка 3D-круга в режиме InWorld3D: Character — к позиции персонажа, Camera — перед камерой по линии прицела, WorldPoint — к закреплённой точке в мире.", "3D circle anchor in InWorld3D mode: Character attaches to the player character, Camera follows the aim ray in front of the camera, WorldPoint pins to a world position."},
 ["3D circle distance (studs)"] = {"Дистанция до 3D-круга перед камерой в студах (режим InWorld3D + Camera).", "Distance of the 3D circle in front of the camera in studs (InWorld3D + Camera anchor)."},
 ["3D circle scale"] = {"Множитель размера 3D-круга в пространстве Workspace (0.2×…3.0×).", "Size multiplier for the 3D circle in Workspace (0.2x–3.0x)."},
 ["Invert (far = bigger)"] = {"Меняет направление динамического FOV: дальше — больше радиус.", "Reverses dynamic FOV: greater distance means a larger radius."},
 ["Change mode"] = {"Выбирает линейное или плавное изменение динамического FOV.", "Selects linear or smooth dynamic FOV interpolation."},
 ["Min radius, px"] = {"Минимальный радиус динамического FOV в пикселях: ближе DynNear круг уходит к этому значению.", "Minimum dynamic FOV radius in pixels: near DynNear the circle goes to this value."},
 ["Max radius, px"] = {"Максимальный радиус динамического FOV в пикселях: дальше DynFar круг уходит к этому значению (с Invert — наоборот).", "Maximum dynamic FOV radius in pixels: past DynFar the circle goes to this value (reversed with Invert)."},
 ["Start distance (studs)"] = {"Ближняя дистанция, используемая динамическим FOV.", "Near distance used by dynamic FOV."},
 ["Max-change distance (studs)"] = {"Дальняя дистанция, используемая динамическим FOV.", "Far distance used by dynamic FOV."},
 ["Smoothing (higher = smoother)"] = {"Сглаживание изменения радиуса динамического FOV.", "Smooths changes to the dynamic FOV radius."},
 ["Capture effect"] = {"Включает эффект при захвате или смене цели.", "Enables the target acquisition and switching effect."},
 ["Lose effect"] = {"Включает эффект при потере цели.", "Enables the effect when a target is lost."},
 ["Circle = aim area"] = {"Связывает положение круга с точкой наведения; при выключении круг перемещается отдельно.", "Links the circle position to the aim point; when disabled, the circle moves independently."},
 ["Enable Friendly Color"] = {"Применяет цвета команды к союзникам; Team check может скрыть их.", "Applies friendly team colors; Team check may hide teammates."},
 ["Enable Enemy Color"] = {"Применяет цвета команды к противникам.", "Applies enemy team colors."},
 ["Enable NPC Color"] = {"Применяет отдельные цвета к NPC.", "Applies separate colors to NPCs."},
 ["Apply colors to all elements"] = {"Использует общий цвет команды для подсветки, имени, скелета и линий.", "Uses the team color for highlights, names, skeletons and tracers."},
 ["Team color preset"] = {"Выбирает пару цветов союзников и противников.", "Selects a friendly/enemy color pair."},
 ["Friendly color preset"] = {"Выбирает готовый цвет союзников.", "Selects a friendly color preset."},
 ["Enemy color preset"] = {"Выбирает готовый цвет противников.", "Selects an enemy color preset."},
 ["Team colors"] = {"Использует цвет команды в обычной подсветке игроков.", "Uses player team colors in the standard highlight."},
 ["Size by dist"] = {"Меняет размер меток в зависимости от расстояния.", "Changes label size with distance."},
 ["Animations"] = {"Включает анимации интерфейса.", "Enables interface animations."},
 ["FPS / ping"] = {"Показывает частоту кадров и задержку в боковой панели.", "Shows frame rate and ping in the sidebar."},
 ["FPS unlock"] = {"Снимает лимит кадров клиента: пробует сеттер частоты (executesetfpscap / setfpscap), FFlag планировщика и настройки игры. Если окружение не даёт ни одного способа, в меню будет «нет доступа» — останется лимит 60. Дальше всё упирается только в частоту экрана.", "Lifts the client frame limit: tries the fps setter (executesetfpscap / setfpscap), the scheduler FFlag and the game settings. When none of them is exposed the menu says no access and the 60 fps limit stays; beyond that only the screen refresh rate matters."},
 ["Menu Scale (zoom)"] = {"Масштабирует главное окно с учётом размера экрана.", "Scales the main window while fitting it to the screen."},
 ["Text size (labels)"] = {"Размер подписей настроек и заголовков разделов: крупнее — легче читать на телефоне.", "Size of setting labels and section titles: bigger is easier to read on a phone."},
 ["Row spacing (list density)"] = {"Плотность списков: Compact — больше настроек на экране, Normal — как обычно, Airy — просторнее и удобнее для пальца.", "List density: Compact fits more settings on screen, Airy is roomier and easier to tap."},
 ["Side panel brightness"] = {"Насколько панель папок темнее или светлее окна: 100% — как в теме, меньше — темнее.", "How much darker the folder panel is than the window: 100% matches the theme."},
 ["Dim inactive folders"] = {"Приглушает неактивные папки, чтобы открытая была заметнее.", "Dims inactive folders so the open one stands out."},
 ["HUD horizontal position"] = {"Где стоит строка диагностики по горизонтали: 0% — слева, 100% — справа.", "Horizontal place of the debug line: 0% is left, 100% is right."},
 ["HUD top offset (px)"] = {"Отступ строки диагностики от верха экрана в пикселях.", "Distance of the debug line from the top of the screen in pixels."},
 ["HUD text color"] = {"Цвет строки диагностики: Auto — белый, Accent — цвет акцента, Custom — свой цвет ниже.", "Debug line color: Auto is white, Accent uses the accent color, Custom takes the picker below."},
 ["Menu Transparency"] = {"Меняет прозрачность всего окна.", "Changes transparency of the whole window."},
 ["Background Transparency"] = {"Меняет прозрачность фона окна, шапки и боковой панели.", "Changes the transparency of the window, header and sidebar backgrounds."},
 ["Image Transparency"] = {"Меняет прозрачность фонового изображения.", "Changes background image transparency."},
 ["Card Transparency (with image)"] = {"Меняет прозрачность карточек, когда установлено фоновое изображение.", "Changes card transparency when a background image is active."},
 ["UI Scale (buttons, HUD, key)"] = {"Масштабирует плавающие кнопки, HUD и окно ключа.", "Scales floating buttons, HUD and the key window."},
 ["Corner Radius"] = {"Меняет скругление элементов интерфейса.", "Changes interface corner rounding."},
}
function helpUI.add(parent, title, desc, label)
	-- Поиску нужен сам объект настройки: по нему строится точная прокрутка к элементу.
	if not helpUI.cardOwner then
		for _, v in helpUI.items do
			if v.card == parent then helpUI.cardOwner, helpUI.cardTitle = parent, v.title break end
		end
	end
	-- Кнопка справки больше самого знака и не перекрывает переключатель.
	local b = new("TextButton", {Name = "Help", Size = O(28, 28), AnchorPoint = V2(0, 0.5),
		BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 5}, parent)
	icon("Info", b, 11)
	-- Отдельная колонка перед значением. Не измеряем TextBounds: на смене языка,
	-- при анимации UIScale и у длинного текста значок никогда не наезжает на буквы.
	local function place()
		local x, w = label.Position.X, label.Size.X
		b.Position = U(x.Scale + w.Scale, x.Offset + w.Offset, 0, label.Position.Y.Offset + label.Size.Y.Offset / 2)
	end
	on(label:GetPropertyChangedSignal("Size"), place)
	place()
	table.insert(helpUI.items, {card = parent, title = title, desc = desc})
	on(b.Activated, function() if helpUI.open then helpUI.open(title, desc) end end)
end

function Skin.setting(parent, order, interactive)
	local props = {Size = U(1, 0, 0, rowH()), BackgroundColor3 = C.Card, LayoutOrder = order or 0}
	if interactive then props.Text, props.AutoButtonColor = "", false end
	local f = new(interactive and "TextButton" or "Frame", props, parent)
	rr(f, Skin.Radius)
	local h = hoverable(f, outline(f), interactive and {bg = C.Card, bgHover = C.Sel} or nil)
	GLB.cards[f] = 0
	return f, h
end

function Skin.copy(card, title, desc, reserve)
	local label = new("TextLabel", {Name = "Title", Size = U(1, -reserve - 28, 0, 17), Position = O(Skin.Inset, 5),
		BackgroundTransparency = 1, Text = title, TextColor3 = C.W, FontFace = GM, TextSize = labelSize(12), TextXAlignment = XL,
		TextTruncate = Enum.TextTruncate.AtEnd, Active = false}, card)
	GLB.labels[label] = 12
	local caption = new("TextLabel", {Name = "Caption", Size = U(1, -reserve, 0, 14), Position = O(Skin.Inset, 23),
		BackgroundTransparency = 1, Text = desc or (helpUI.info[title] and helpUI.info[title][1]) or "",
		TextColor3 = C.Mut, FontFace = GR, TextSize = labelSize(11), TextXAlignment = XL, TextTruncate = Enum.TextTruncate.AtEnd, Active = false}, card)
	GLB.labels[caption] = 12
	helpUI.add(card, title, desc, label)
	return label, caption
end

local function toggleCard(parent, text, order, getv, setv, desc)
	local b = Skin.setting(parent, order, true)
	local strip = new("Frame", {
		Name = "ActiveStrip", Size = O(2, 22), AnchorPoint = V2(0, 0.5), Position = U(0, 3, 0.5, 0),
		BackgroundColor3 = C.Acc, BackgroundTransparency = 1, BorderSizePixel = 0, Active = false,
	}, b)
	accent(strip, "BackgroundColor3")
	round(strip, 2)
	Skin.copy(b, text, desc, 80)
	local sw, swPaint = makeSwitch(b)
	sw.AnchorPoint, sw.Position = V2(1, 0.5), U(1, -Skin.Inset, 0.5, 0)
	local function paint(anim)
		local v = getv()
		swPaint(v, anim)
		put(strip, {BackgroundTransparency = v and 0.12 or 1, Size = v and O(2, 22) or O(2, 6)}, anim)
	end
	paint(false)
	on(b.Activated, function()
		setv(not getv())
		paint(true)
		GLB.TWEEN.pulse(sw, 0.88, GLB.TWEEN.pop)
		saveSoon()
	end)
	return b, paint
end

local function cycleCard(parent, text, order, getv, nextv, isOn)
	local b = Skin.setting(parent, order, true)
	local label, caption = Skin.copy(b, text, nil, 120)
	local pill = new("TextLabel", {
		AnchorPoint = V2(1, 0.5), Position = U(1, -Skin.Inset, 0.5, 0), Size = O(0, 22), AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = C.Sel, Text = "", TextColor3 = C.W, FontFace = GM, TextSize = 12, Active = false,
	}, b)
	new("UIPadding", {PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9)}, pill)
	rr(pill, 10)
	local pillStroke = outline(pill, OUT.Soft)
	local function fitLabel()
		if b.AbsoluteSize.X <= 0 then return end
		-- Ширина значения в долях карточки остаётся верной при любом UIScale.
		local frac = 1 - pill.AbsoluteSize.X / b.AbsoluteSize.X
		label.Size = U(frac, -2 * Skin.Inset - 36, 0, 20)
		caption.Size = U(frac, -2 * Skin.Inset - 8, 0, 16)
	end
	on(pill:GetPropertyChangedSignal("AbsoluteSize"), fitLabel)
	on(b:GetPropertyChangedSignal("AbsoluteSize"), fitLabel)
	local function paint(anim)
		pill.Text = tostring(getv()) .. "  ›"
		local onNow = (isOn == nil or isOn())
		put(pill, {TextColor3 = onNow and C.W or C.Mut}, anim)
		if anim and CFG.Anim then
			GLB.TWEEN.pulse(pill, 0.90, GLB.TWEEN.pop)
			tween(pillStroke, GLB.TWEEN.snap, {Color = C.Acc, Transparency = 0.2})
			task.delay(0.18, function()
				if pillStroke.Parent then
					tween(pillStroke, GLB.TWEEN.ui, {Color = PURE, Transparency = btnStrokeT(OUT.Soft)})
				end
			end)
		end
	end
	paint(false)
	fitLabel()
	on(b.Activated, function() nextv(); paint(true); saveSoon() end)
	return b, paint
end

-- пока тянем ползунок, список под ним не должен скроллиться
local lockedSF
local function unlockSF()
	if lockedSF then
		pcall(function() lockedSF.ScrollingEnabled = true end)
		lockedSF = nil
	end
end
-- слайдер: название и значение сверху, дорожка и бегунок акцентного цвета, зона касания 32 px
local function sliderCard(parent, title, order, min, max, getv, setv, fmt, step)
	local f, h = Skin.setting(parent, order, false)
	local label = new("TextLabel", {
		Size = U(1, -112, 0, 17), Position = O(Skin.Inset, 5), BackgroundTransparency = 1, Text = title, TextColor3 = C.W,
		FontFace = GM, TextSize = labelSize(12), TextXAlignment = XL, TextTruncate = Enum.TextTruncate.AtEnd, Active = false,
	}, f)
	GLB.labels[label] = 12
	local val = new("TextLabel", {
		Name = "Value", Size = O(0, 18), AutomaticSize = Enum.AutomaticSize.X, AnchorPoint = V2(1, 0), Position = U(1, -Skin.Inset, 0, 5),
		BackgroundColor3 = C.Sel, BackgroundTransparency = 0.25, Text = "",
		TextColor3 = C.Mut, FontFace = GM, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center, Active = false,
	}, f)
	new("UIPadding", {PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, val)
	rr(val, 8)
	local valStroke = outline(val, 0.85)
	helpUI.add(f, title, nil, label)
	local hit = new("Frame", {Name = "SliderHit", Size = U(1, -2 * Skin.Inset, 0, 24), Position = O(Skin.Inset, 20), BackgroundTransparency = 1, Active = true}, f)
	local track = new("Frame", {
		Name = "Track", Size = U(1, 0, 0, 5), AnchorPoint = V2(0, 0.5), Position = U(0, 0, 0.5, 0), BackgroundColor3 = C.Hi, Active = false,
	}, hit)
	round(track, 4)
	local bar = new("Frame", {Name = "ValueFill", Size = U(0, 0, 1, 0), Active = false}, track)
	accent(bar, "BackgroundColor3")
	round(bar, 4)
	local knob = new("Frame", {Name = "Thumb", Size = O(13, 13), AnchorPoint = V2(0.5, 0.5), ZIndex = 3, Active = false}, track)
	accent(knob, "BackgroundColor3")
	round(knob, 9)
	local knobStroke = stroke(knob, C.W, 0.75, 1.5)
	local function paint()
		local v = getv()
		local x = math.clamp((v - min) / math.max(max - min, 1e-6), 0, 1)
		val.Text = fmt(v)
		bar.Size, knob.Position = U(x, 0, 1, 0), U(x, 0, 0.5, 0)
	end
	drag(hit, function(x)
		local v = min + (max - min) * x
		if step then v = math.floor(v / step + 0.5) * step end
		setv(math.clamp(v, min, max))
		paint()
	end, function()
		h.pressed = true
		h.apply()
		tween(knob, GLB.TWEEN.pop, {Size = O(17, 17)})
		tween(track, GLB.TWEEN.ui, {Size = U(1, 0, 0, 7)})
		put(knobStroke, {Transparency = 0.12}, true)
		put(val, {BackgroundTransparency = 0, TextColor3 = C.W}, true)
		put(valStroke, {Color = C.Acc, Transparency = 0.2}, true)
		local sf = hit:FindFirstAncestorWhichIsA("ScrollingFrame")
		if sf then
			sf.ScrollingEnabled = false
			lockedSF = sf
		end
	end, function()
		h.pressed = false
		h.apply()
		tween(knob, GLB.TWEEN.ui, {Size = O(13, 13)})
		tween(track, GLB.TWEEN.ui, {Size = U(1, 0, 0, 5)})
		put(knobStroke, {Transparency = 0.75}, true)
		put(val, {BackgroundTransparency = 0.25, TextColor3 = C.Mut}, true)
		put(valStroke, {Color = C.Line, Transparency = 0.85}, true)
		unlockSF()
		saveSoon() -- конец перетаскивания = записать выбранное значение
	end)
	paint()
	return f, paint
end

-- вкладка выбора цвета: точка с текущим цветом + название, выбранная подсвечена яркой обводкой
local function colorTab(parent, name, size, order, onClick)
	local b = new("TextButton", {Size = size, BackgroundColor3 = C.Card, Text = "", AutoButtonColor = false, LayoutOrder = order}, parent)
	rr(b, 11)
	local h = hoverable(b, outline(b), {bg = C.Card, bgHover = C.Sel})
	local dot = new("Frame", {Size = O(10, 10), AnchorPoint = V2(0, 0.5), Position = U(0, 8, 0.5, 0), Active = false}, b)
	round(dot, 5)
	stroke(dot, PURE, OUT.Hover, 1)
	new("TextLabel", {
		Size = U(1, -22, 1, 0), Position = O(22, 0), BackgroundTransparency = 1, Text = name, TextColor3 = C.W,
		FontFace = GM, TextSize = 11, TextXAlignment = XL, TextTruncate = Enum.TextTruncate.AtEnd, Active = false,
	}, b)
	on(b.Activated, onClick)
	return {btn = b, dot = dot, h = h}
end
local function colorTabSel(t, sel)
	if t.sel == sel then return end
	t.sel = sel
	t.h.bg = sel and "Sel" or "Card"
	t.h.base = sel and OUT.Active or OUT.Idle
	t.h.apply()
end

-- Цветной здесь только образец, а не вся кнопка. Ряд помещается и в узкую страницу.
function Skin.swatch(parent, i, count, color)
	local b = button(parent, "", {Size = U(1 / count, -8 * (count - 1) / count, 1, 0), BackgroundColor3 = C.Card, LayoutOrder = i})
	local sample = new("Frame", {Size = O(18, 18), AnchorPoint = V2(0.5, 0.5), Position = S(0.5, 0.5), BackgroundColor3 = color, Active = false}, b)
	round(sample, 9)
	outline(sample, OUT.Hover)
	return b
end

-- Палитра (квадрат S/V + полоса оттенка + HEX). getC(edit) отдаёт таблицу {h,s,v}
local function makePicker(parent, order, getC, onEdit, extra)
	local card = new("Frame", {Size = U(1, 0, 0, 170), BackgroundColor3 = C.Card, LayoutOrder = order}, parent)
	rr(card, Skin.Radius)
	outline(card)
	local sv = new("Frame", {Size = U(1, -20, 0, 92), Position = O(10, 10)}, card)
	rr(sv, 9)
	outline(sv, OUT.Hover)
	for _, d in {{PURE, 0, NumberSequence.new(0, 1)}, {C.B, 90, NumberSequence.new(1, 0)}} do
		local f = new("Frame", {Size = S(1, 1), BackgroundColor3 = d[1], Active = false}, sv)
		rr(f, 9)
		new("UIGradient", {Rotation = d[2], Transparency = d[3]}, f)
	end
	local svCur = new("Frame", {Size = O(14, 14), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = PURE, ZIndex = 3, Active = false}, sv)
	round(svCur, 7) stroke(svCur, C.B, 0, 2)
	local hueBar = new("Frame", {Size = U(1, -20, 0, 14), Position = O(10, 110), BackgroundColor3 = PURE}, card)
	round(hueBar, 7)
	local keys = {}
	for i = 0, 6 do table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6 % 1, 1, 1))) end
	new("UIGradient", {Color = ColorSequence.new(keys)}, hueBar)
	local hueCur = new("Frame", {Size = O(8, 20), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = PURE, ZIndex = 3, Active = false}, hueBar)
	round(hueCur, 3) stroke(hueCur, C.B, 0, 1.5)
	local hex = new("TextBox", {
		Size = U(1, -20, 0, 26), Position = O(10, 134), BackgroundColor3 = C.Input,
		Text = "", PlaceholderText = "HEX #RRGGBB", TextColor3 = C.W, PlaceholderColor3 = C.Mut,
		FontFace = GB, TextSize = 13, ClearTextOnFocus = false,
	}, card)
	Skin.field(hex)
	local function refresh()
		local c = getC(false)
		sv.BackgroundColor3 = Color3.fromHSV(c.h, 1, 1)
		svCur.Position = S(c.s, 1 - c.v)
		hueCur.Position = S(c.h, 0.5)
		if not hex:IsFocused() then hex.Text = "#" .. hsv(c):ToHex():upper() end
		if extra then extra() end
	end
	drag(sv, function(x, y) local c = getC(true); c.s, c.v = x, 1 - y; onEdit(); refresh() end, nil,
		function() saveSoon() end)
	drag(hueBar, function(x) getC(true).h = x; onEdit(); refresh() end, nil, function() saveSoon() end)
	on(hex.FocusLost, function()
		local ok, c3 = pcall(Color3.fromHex, hex.Text)
		if ok then
			local h, s, v = c3:ToHSV()
			local c = getC(true)
			if s > 0.001 and v > 0.001 then c.h = h end
			c.s, c.v = s, v
			onEdit()
			saveSoon()
		end
		refresh()
	end)
	return card, refresh
end

-- ===== v4.7.31-36 Triggerbot (круг выстрела на экране — максимальная стабильность) =====
-- Вынесен в таблицу TB, чтобы не тратить локальные переменные внутри buildAim (там лимит 200).
local IRTERCore
TB = {
	moving = false, pressing = false, seenAt = nil, lostAt = nil,
	pressedAt = 0, releasedAt = 0, lastHitAt = 0, lastStatusT = 0, lastSurfT = 0,
	pressedPos = nil, heldBtn = nil, heldGuiMode = nil, heldInput = nil, activeChannel = nil, mouseSub = nil, hybridSub = nil, uiComboSub = nil,
	touchOnWorld = false, touchDownPos = nil,
	lastTarget = nil, locked = false, shots = 0, lastMode = "idle", lastSurface = "—", warned = false,
	vimTried = false, vim = nil, conns = {}, rayParams = nil,
	detectNextAt = 0, detectCached = nil,
	-- v4.7.43 Triggerbot Pro runtime state
	burstLeft = 0, burstNextAt = 0, cooldownUntil = 0,
	curDelay = 0.04, curHold = 0.08, flashUntil = 0, shotTimes = {},
	baseFov = 70, holdDown = false, pausedReason = nil,
	holdBtn = nil, holdStroke = nil, holdLbl = nil, holdDragMove = nil, holdDragEnd = nil,
	GRACE_HOLD = 0, GRACE_DELAY = 0.02, TOUCH_ID = 9,
	BODY_PARTS = {
		"Head", "UpperTorso", "LowerTorso", "Torso", "HumanoidRootPart",
		"Chest", "Body", "Hitbox", "Core", "Root", "RootPart", "Pelvis", "Spine",
		"Skull", "HeadHitbox", "Hull", "Chassis", "Turret", "Cockpit", "Main",
	},
	HOLD_KEYS = {"E", "Q", "F", "LeftAlt", "LeftShift", "MouseButton2"},
	HITBOX_MODES = {"Any", "Head", "HeadTorso"},
	PRESET_ORDER = {"Custom", "Sniper", "Rifle", "Shotgun", "Pistol"},
	PRESETS = {
		Sniper = {TbMode = "Tap", TbHitbox = "Head", TbDelay = 0.02, TbHold = 0.06, TbCooldown = 0.45, TbRadius = 8, TbMaxDist = 0, TbJitter = 0.01, TbLeadCheck = true},
		Rifle = {TbMode = "Burst", TbBurstCount = 3, TbBurstGap = 0.05, TbHitbox = "HeadTorso", TbDelay = 0.03, TbHold = 0.06, TbCooldown = 0.14, TbRadius = 14, TbMaxDist = 0, TbJitter = 0.015, TbLeadCheck = false},
		Shotgun = {TbMode = "Tap", TbHitbox = "Any", TbDelay = 0.01, TbHold = 0.07, TbCooldown = 0.35, TbRadius = 24, TbMaxDist = 65, TbJitter = 0.01, TbLeadCheck = false},
		Pistol = {TbMode = "Tap", TbHitbox = "HeadTorso", TbDelay = 0.02, TbHold = 0.05, TbCooldown = 0.09, TbRadius = 14, TbMaxDist = 180, TbJitter = 0.015, TbLeadCheck = false},
	},
	SNAP_WORDS = {"fire", "shoot", "attack", "trigger", "gun", "shot", "weapon", "action", "primary", "bullet", "огонь", "выстрел", "стрел"},
	SNAP_EXCLUDE = {"reload", "jump", "crouch", "prone", "scope", "aim", "ads", "knife", "melee", "grenade", "flash", "smoke", "bomb", "defuse", "drop", "shop", "buy", "chat", "menu", "close", "exit", "back", "settings", "inspect", "emote", "sprint", "run", "walk", "swap", "switch", "equip", "scoreboard", "map"},
}
GLB.TB = TB

function TB.getVim()
	if not TB.vimTried then
		TB.vimTried = true
		local ok, svc = pcall(function() return game:GetService("VirtualInputManager") end)
		if ok then TB.vim = svc end
	end
	return TB.vim
end

-- Проверяем полную цепочку видимости до ScreenGui: иначе можно нажать скрытую кнопку меню под кругом
function TB.isGuiVisible(obj)
	local cur = obj
	while cur do
		if cur:IsA("GuiObject") then
			if not cur.Visible then return false end
		elseif cur:IsA("ScreenGui") then
			return cur.Enabled == true
		end
		cur = cur.Parent
	end
	return false
end

-- Точный экранный центр визуального круга триггербота (учитывает реальный AbsolutePosition/AbsoluteSize)
function TB.getPadCenter()
	local ctx = TB.ctx
	if AIMCFG.TbFollowAim and not TB.moving and ctx and ctx.SP and ctx.SP.aim then
		return math.floor(ctx.SP.aim.X + 0.5), math.floor(ctx.SP.aim.Y + 0.5)
	end
	local pad = TB.pad
	if pad and pad.Parent and pad.Visible then
		local sz = pad.AbsoluteSize
		if sz and sz.X >= 2 and sz.Y >= 2 then
			local pos = pad.AbsolutePosition
			if pos then
				return math.floor(pos.X + sz.X * 0.5 + 0.5), math.floor(pos.Y + sz.Y * 0.5 + 0.5)
			end
		end
	end
	local parentGui = (pad and pad.Parent and pad.Parent:IsA("ScreenGui")) and pad.Parent or nil
	local vp = (parentGui and parentGui.AbsoluteSize and parentGui.AbsoluteSize.X >= 2 and parentGui.AbsoluteSize)
		or (ctx and ctx.SP and ctx.SP.vp)
		or V2(1280, 720)
	return math.floor(vp.X * AIMCFG.TbPadX + 0.5), math.floor(vp.Y * AIMCFG.TbPadY + 0.5)
end

function TB._hasConn(sig)
	if type(getconnections) ~= "function" or not sig then return nil end
	local okC, list = pcall(getconnections, sig)
	if okC and type(list) == "table" then return #list > 0 end
	return nil
end

-- Надёжный вызов RBXScriptSignal: пробуем напрямую каждый живой conn через getconnections (Fire / Function),
-- а при отсутствии/неудаче — через firesignal. Работает даже на экзекьюторах, где firesignal багует!
function TB._fireSig(sig, ...)
	if not sig then return false end
	local fired = false
	if type(getconnections) == "function" then
		local okC, list = pcall(getconnections, sig)
		if okC and type(list) == "table" and #list > 0 then
			for _, conn in ipairs(list) do
				local okF = false
				if type(conn) == "table" or type(conn) == "userdata" then
					local okM, fireM = pcall(function() return conn.Fire end)
					if okM and type(fireM) == "function" then
						okF = pcall(fireM, conn, ...)
					else
						local okFn, fn = pcall(function() return conn.Function end)
						if okFn and type(fn) == "function" then
							okF = pcall(fn, ...)
						end
					end
				end
				if okF then fired = true end
			end
			if fired then return true end
		end
	end
	if type(firesignal) == "function" then
		if pcall(firesignal, sig, ...) then return true end
	end
	return false
end

-- Уведомляет глобальные UIS.InputEnded / UIS.TouchEnded строго для НАШЕГО синтетического InputObject:
-- мобильные FPS (Bloxstrike / Strike Force / ACS) часто стартуют огонь по btn.InputBegan, а останавливают по UIS.InputEnded!
-- Поскольку это наш синтетический объект, реальные физические пальцы игрока/камеры не затрагиваются.
function TB._notifyGlobalEnd(inp, fireTouch)
	if not inp then return end
	local okE, sigE = pcall(function() return UIS.InputEnded end)
	if okE and sigE then
		TB._fireSig(sigE, inp, false)
	end
	if fireTouch and UIS.TouchEnabled then
		local okT, sigT = pcall(function() return UIS.TouchEnded end)
		if okT and sigT then
			TB._fireSig(sigT, inp, false)
		end
	end
end

-- Одноразовые тап/клик сигналы (вызываются ТОЛЬКО на down, когда у кнопки нет MouseButton1Down и InputBegan;
-- НИКОГДА не вызываются при отпускании release, чтобы не было лишнего выстрела после смерти цели!)
function TB._fireTapOnce(obj, fx, fy)
	if not (obj and obj:IsA("GuiObject")) then return false end
	local fired = false
	local okT, tapSig = pcall(function() return obj.TouchTap end)
	if okT and tapSig and TB._hasConn(tapSig) == true then
		if TB._fireSig(tapSig, {V2(fx or 0, fy or 0)}, 1) then fired = true end
	end
	if not fired and obj:IsA("GuiButton") then
		local okA, actSig = pcall(function() return obj.Activated end)
		if okA and actSig and TB._hasConn(actSig) == true then
			if TB._fireSig(actSig, TB._makeInput(Enum.UserInputState.End, fx, fy), 0) then fired = true end
		end
		if not fired then
			local okC, clkSig = pcall(function() return obj.MouseButton1Click end)
			if okC and clkSig and TB._hasConn(clkSig) == true then
				if TB._fireSig(clkSig) then fired = true end
			end
		end
	end
	return fired
end

function TB._isVisibleGraphic(obj)
	if not (obj and obj:IsA("GuiObject")) then return false end
	if obj.BackgroundTransparency ~= nil and obj.BackgroundTransparency < 0.96 then return true end
	if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
		local okI, img, tr = pcall(function() return obj.Image, obj.ImageTransparency end)
		if okI and type(img) == "string" and img ~= "" and (tr or 0) < 0.96 then return true end
	end
	if obj:IsA("TextLabel") or obj:IsA("TextButton") then
		local okT, txt = pcall(function() return obj.Text end)
		if okT and type(txt) == "string" and txt ~= "" then return true end
	end
	if obj:FindFirstChildOfClass("UIStroke") ~= nil then return true end
	return false
end

function TB._makeInput(stateEnum, cx, cy)
	local listeners = {}
	local inp
	inp = {
		UserInputType = UIS.TouchEnabled and Enum.UserInputType.Touch or Enum.UserInputType.MouseButton1,
		UserInputState = stateEnum,
		KeyCode = Enum.KeyCode.None,
		Position = Vector3.new(cx or 0, cy or 0, 0),
		Delta = Vector3.new(0, 0, 0),
		IsA = function(_, cls) return cls == "InputObject" or cls == "Instance" end,
		GetPropertyChangedSignal = function(_, prop)
			listeners[prop] = listeners[prop] or {}
			return {
				Connect = function(_, fn)
					local rec = {fn = fn, alive = true}
					table.insert(listeners[prop], rec)
					return {Disconnect = function() rec.alive = false end}
				end,
				Once = function(_, fn)
					local rec = {fn = fn, alive = true, once = true}
					table.insert(listeners[prop], rec)
					return {Disconnect = function() rec.alive = false end}
				end,
			}
		end,
		_setState = function(st)
			inp.UserInputState = st
			local list = listeners.UserInputState
			if list then
				for _, rec in ipairs(list) do
					if rec.alive then
						if rec.once then rec.alive = false end
						pcall(rec.fn)
					end
				end
			end
		end,
	}
	return inp
end

function TB._isFireLike(obj)
	if not obj then return false end
	local hay = string.lower(tostring(obj.Name or ""))
	local okT, txt = pcall(function() return obj.Text end)
	if okT and type(txt) == "string" and txt ~= "" then hay ..= " " .. string.lower(txt) end
	if obj.Parent then hay ..= " " .. string.lower(tostring(obj.Parent.Name or "")) end
	for _, ex in ipairs(TB.SNAP_EXCLUDE) do
		if string.find(hay, ex, 1, true) then return false end
	end
	for _, kw in ipairs(TB.SNAP_WORDS) do
		if string.find(hay, kw, 1, true) then return true end
	end
	return false
end

function TB.getViewport()
	local cam = Workspace.CurrentCamera
	local camVp = cam and cam.ViewportSize
	if camVp and camVp.X > 1 and camVp.Y > 1 then return camVp end
	local spVp = TB.ctx and TB.ctx.SP and TB.ctx.SP.vp
	if spVp and spVp.X > 1 and spVp.Y > 1 then return spVp end
	return V2(1280, 720)
end

-- Точная калибровка реального сдвига AbsolutePosition для ScreenGui с IgnoreGuiInset = false.
-- На части телефонов/экзекьюторов AbsolutePosition УЖЕ включает GuiInset (36–58 px),
-- и слепое прибавление ix/iy уводит VirtualInputManager:SendTouchEvent мимо кнопки стрельбы!
function TB.getInsetDelta(ix, iy)
	local dx, dy = ix or 0, iy or 0
	if dx == 0 and dy == 0 then return 0, 0 end
	local pg = LP:FindFirstChildOfClass("PlayerGui")
	local probeSg = pg and pg:FindFirstChild("EnkaisyProbe")
	local probeFr = probeSg and probeSg:FindFirstChildOfClass("Frame")
	if probeFr and probeFr.AbsolutePosition then
		local p = probeFr.AbsolutePosition
		dx = math.clamp(dx - p.X, 0, math.max(0, dx))
		dy = math.clamp(dy - p.Y, 0, math.max(0, dy))
	end
	return dx, dy
end

-- Переводит координаты найденного GuiObject в сырые координаты окна (для VirtualInputManager),
-- учитывая откалиброванный IgnoreGuiInset родительского ScreenGui.
-- Если центр круга (cx, cy) УЖЕ лежит внутри кнопки — жмём ровно в точку круга, не уводя тап в сторону!
function TB.toRawPoint(obj, cx, cy, ix, iy)
	if not (obj and obj:IsA("GuiObject")) then return cx, cy end
	local pos, sz = obj.AbsolutePosition, obj.AbsoluteSize
	if not (pos and sz and sz.X >= 2 and sz.Y >= 2) then return cx, cy end
	local sg = obj:FindFirstAncestorWhichIsA("ScreenGui")
	local dx, dy = TB.getInsetDelta(ix, iy)
	local addX = (sg and not sg.IgnoreGuiInset) and dx or 0
	local addY = (sg and not sg.IgnoreGuiInset) and dy or 0
	local left, top = pos.X + addX, pos.Y + addY
	local right, bottom = left + sz.X, top + sz.Y
	local padX = math.min(4, sz.X * 0.25)
	local padY = math.min(4, sz.Y * 0.25)
	if cx and cy and cx >= left + padX and cx <= right - padX and cy >= top + padY and cy <= bottom - padY then
		return math.floor(cx + 0.5), math.floor(cy + 0.5)
	end
	local vp = TB.getViewport()
	local isLarge = vp.X > 1 and vp.Y > 1 and (sz.X >= vp.X * 0.45 or sz.Y >= vp.Y * 0.45)
	local rx, ry
	if isLarge then
		rx = math.floor(math.clamp(cx, left + padX, right - padX) + 0.5)
		ry = math.floor(math.clamp(cy, top + padY, bottom - padY) + 0.5)
	else
		rx = math.floor(left + sz.X * 0.5 + 0.5)
		ry = math.floor(top + sz.Y * 0.5 + 0.5)
	end
	-- Защита от бокового выреза (DeviceSafeInsets) на Android/iOS: если расчётная точка уехала далеко от
	-- визуального центра круга (куда игрок сам навёл круг на кнопку), бьём ровно в визуальный центр круга!
	if cx and cy then
		local maxShift = math.max(28, math.floor((tonumber(AIMCFG.TbPadSize) or 76) * 0.65))
		if math.abs(rx - cx) > maxShift or math.abs(ry - cy) > maxShift then
			return math.floor(cx + 0.5), math.floor(cy + 0.5)
		end
	end
	return rx, ry
end

function TB.findButtonAt(cx, cy)
	local pg = LP:FindFirstChildOfClass("PlayerGui")
	local cg = nil
	pcall(function() cg = game:GetService("CoreGui") end)
	if not pg and not cg then return nil end
	local okI, inset = pcall(function() return game:GetService("GuiService"):GetGuiInset() end)
	local ix = (okI and typeof(inset) == "Vector2") and inset.X or 0
	local iy = (okI and typeof(inset) == "Vector2") and inset.Y or 0
	local dx, dy = TB.getInsetDelta(ix, iy)
	local vp = TB.getViewport()
	local d = math.clamp(tonumber(AIMCFG.TbPadSize) or 76, 24, 220)
	local r1 = math.max(4, math.floor(d * 0.20 + 0.5))
	local r2 = math.max(6, math.floor(d * 0.34 + 0.5))
	local r3 = math.max(8, math.floor(d * 0.46 + 0.5))
	local function isOwn(obj)
		local sg = obj:FindFirstAncestorWhichIsA("ScreenGui")
		if not sg then return false end
		local ownIrter = IRTERCore and (sg == IRTERCore.topGui or sg == IRTERCore.inGameGui or sg == IRTERCore.tbTopGui or sg == IRTERCore.tbInGameGui)
		return sg == gui or (TB.ctx and sg == TB.ctx.og) or sg == TC.gui or (KB and sg == KB.gui) or ownIrter or sg.Name == "EnkaisyProbe"
	end
	local function hasInputListener(obj)
		local okS, sig = pcall(function() return obj.InputBegan end)
		return okS and TB._hasConn(sig) == true
	end
	local function pointInObj(obj, px, py, pad)
		local pos, sz = obj.AbsolutePosition, obj.AbsoluteSize
		if not (pos and sz and sz.X >= 2 and sz.Y >= 2) then return false end
		local sg = obj:FindFirstAncestorWhichIsA("ScreenGui")
		local ax = (sg and not sg.IgnoreGuiInset) and dx or 0
		local ay = (sg and not sg.IgnoreGuiInset) and dy or 0
		local m = pad or 0
		return px >= (pos.X + ax - m) and px <= (pos.X + ax + sz.X + m)
			and py >= (pos.Y + ay - m) and py <= (pos.Y + ay + sz.Y + m)
	end
	-- 13 точек по всей площади круга: центр, внутренний крест, диагонали и внешний край
	local pts = {
		{0, 0},
		{r1, 0}, {-r1, 0}, {0, r1}, {0, -r1},
		{r2, r2}, {-r2, r2}, {r2, -r2}, {-r2, -r2},
		{r3, 0}, {-r3, 0}, {0, r3}, {0, -r3},
	}
	-- Проверяем оба пространства координат: с вычетом GuiInset (стандарт PlayerGui) и без него (IgnoreGuiInset / мобильные оверлеи)
	local bases = (ix ~= 0 or iy ~= 0) and {{cx - ix, cy - iy}, {cx, cy}} or {{cx, cy}}
	local roots = {}
	if pg then table.insert(roots, pg) end
	if cg then table.insert(roots, cg) end
	local bestBtn, bestBtnX, bestBtnY, bestBtnScore = nil, nil, nil, -1e9
	local panelObj, panelX, panelY, bestPanelScore = nil, nil, nil, -1e9
	local zoneObj, zoneX, zoneY = nil, nil, nil
	local function considerBtn(btn, ox, oy)
		local sz = btn.AbsoluteSize
		if not (sz and sz.X >= 6 and sz.Y >= 6) then return end
		local fullScreen = vp.X > 1 and vp.Y > 1 and sz.X >= vp.X * 0.78 and sz.Y >= vp.Y * 0.78
		local rx, ry = TB.toRawPoint(btn, cx + ox, cy + oy, ix, iy)
		if fullScreen then
			if not zoneObj then zoneObj, zoneX, zoneY = btn, rx, ry end
			return
		end
		local sc = 100
		if ox == 0 and oy == 0 then sc += 25 end
		if pointInObj(btn, cx, cy, 2) then sc += 20 end
		if sz.X <= 220 and sz.Y <= 220 then sc += 25 end
		if vp.X > 1 and vp.Y > 1 and (sz.X >= vp.X * 0.40 or sz.Y >= vp.Y * 0.40) then sc -= 40 end
		if TB._isFireLike(btn) then sc += 35 end
		if TB._hasConn(btn.MouseButton1Down) == true or hasInputListener(btn) then sc += 15 end
		if sc > bestBtnScore then
			bestBtn, bestBtnX, bestBtnY, bestBtnScore = btn, rx, ry, sc
		end
	end
	local function considerPanel(obj, ox, oy)
		local sz = obj.AbsoluteSize
		if not (sz and sz.X >= 8 and sz.Y >= 8) then return end
		local fullScreen = vp.X > 1 and vp.Y > 1 and sz.X >= vp.X * 0.78 and sz.Y >= vp.Y * 0.78
		local fireLike = TB._isFireLike(obj)
		local hasLst = hasInputListener(obj)
		local compactHud = not fullScreen and sz.X >= 22 and sz.Y >= 22 and sz.X <= 220 and sz.Y <= 220
			and pointInObj(obj, cx, cy, 4) and TB._isVisibleGraphic(obj)
		local interactive = hasLst or obj.Active == true or fireLike or compactHud
		if not interactive then return end
		local rx, ry = TB.toRawPoint(obj, cx + ox, cy + oy, ix, iy)
		if fullScreen then
			if not zoneObj then zoneObj, zoneX, zoneY = obj, rx, ry end
			return
		end
		local sc = (hasLst or obj.Active == true or fireLike) and 50 or 25
		if ox == 0 and oy == 0 then sc += 20 end
		if pointInObj(obj, cx, cy, 2) then sc += 15 end
		if sz.X <= 220 and sz.Y <= 220 then sc += 25 end
		if vp.X > 1 and vp.Y > 1 and (sz.X >= vp.X * 0.40 or sz.Y >= vp.Y * 0.40) then sc -= 30 end
		if hasLst then sc += 20 end
		if fireLike then sc += 35 end
		if sc > bestPanelScore then
			panelObj, panelX, panelY, bestPanelScore = obj, rx, ry, sc
		end
	end
	for _, rootGui in ipairs(roots) do
		for _, base in ipairs(bases) do
			for _, off in ipairs(pts) do
				local qx, qy = base[1] + off[1], base[2] + off[2]
				local ok, list = pcall(function() return rootGui:GetGuiObjectsAtPosition(qx, qy) end)
				if ok and type(list) == "table" then
					for _, obj in list do
						if obj:IsA("GuiObject") and TB.isGuiVisible(obj) and not isOwn(obj) then
							local btn = obj:IsA("GuiButton") and obj or obj:FindFirstAncestorWhichIsA("GuiButton")
							if not btn then
								local childBtn = obj:FindFirstChildWhichIsA("GuiButton")
								if not childBtn then
									local deepBtn = obj:FindFirstChildWhichIsA("GuiButton", true)
									if deepBtn and pointInObj(deepBtn, cx, cy, r2) then childBtn = deepBtn end
								end
								if childBtn and TB.isGuiVisible(childBtn) and not isOwn(childBtn) then btn = childBtn end
							end
							if btn and TB.isGuiVisible(btn) and not isOwn(btn) then
								considerBtn(btn, off[1], off[2])
							else
								-- Поддержка сенсорных Frame / ImageLabel / TextLabel / CanvasGroup / ViewportFrame панелей
								-- и кастомных UIS.TouchStarted-кнопок огня (Bloxstrike / Strike Force)
								considerPanel(obj, off[1], off[2])
							end
						end
					end
				end
			end
		end
	end
	-- Геометрический fallback: если GetGuiObjectsAtPosition промахнулся из-за нестандартных ScreenInsets / выреза экрана
	-- (Bloxstrike / Strike Force / ContextActionGui на Android/iOS), проверяем реальные экранные границы кнопок!
	if not bestBtn and not panelObj and pg then
		for _, obj in ipairs(pg:GetDescendants()) do
			if obj:IsA("GuiObject") and TB.isGuiVisible(obj) and not isOwn(obj) and pointInObj(obj, cx, cy, r2) then
				if obj:IsA("GuiButton") then
					considerBtn(obj, 0, 0)
				else
					considerPanel(obj, 0, 0)
				end
			end
		end
	end
	if bestBtn then
		local btn, rx, ry = bestBtn, bestBtnX, bestBtnY
		return btn, rx, ry, "btn"
	end
	if panelObj then return panelObj, panelX, panelY, "panel" end
	if zoneObj then return zoneObj, zoneX, zoneY, "zone" end
	return nil
end

function TB.sendGui(down, cx, cy, forAuto)
	local hasSignalApi = (type(firesignal) == "function") or (type(getconnections) == "function")
	if not hasSignalApi then return false end
	local btn, hx, hy
	if down then
		btn, hx, hy = TB.findButtonAt(cx, cy)
	else
		btn = (TB.heldBtn and TB.heldBtn.Parent) and TB.heldBtn or TB.findButtonAt(cx, cy)
	end
	if not btn then
		if not down then TB.heldBtn, TB.heldGuiMode, TB.heldInput = nil, nil, nil end
		return false
	end
	local fx, fy = hx or cx, hy or cy
	if down then
		local isBtn = btn:IsA("GuiButton")
		local hasGC = type(getconnections) == "function"
		if hasGC then
			local m1Down = isBtn and (TB._hasConn(btn.MouseButton1Down) == true) or false
			local inpBegan = false
			do
				local okS, sig = pcall(function() return btn.InputBegan end)
				if okS and TB._hasConn(sig) == true then inpBegan = true end
			end
			-- Если кнопка слушает только Click/Activated или глобальный Touch — возвращаем false,
			-- чтобы Auto передал нативное касание/клик через VirtualInputManager (он срабатывает на всех поверхностях).
			if not (m1Down or inpBegan) then
				return false
			end
			local fired = false
			local mode = {m1 = false, inp = false}
			if m1Down then
				if TB._fireSig(btn.MouseButton1Down, fx, fy) then fired, mode.m1 = true, true end
			end
			if inpBegan then
				local okS, sig = pcall(function() return btn.InputBegan end)
				if okS and sig then
					local fakeInp = TB._makeInput(Enum.UserInputState.Begin, fx, fy)
					if TB._fireSig(sig, fakeInp) then
						fired, mode.inp = true, true
						TB.heldInput = fakeInp
					end
				end
			end
			if fired then
				TB.heldBtn = btn
				TB.heldGuiMode = mode
				return true
			end
			return false
		else
			-- Без getconnections в режиме Auto отдаём приоритет VirtualInputManager (он нажимает любые UI/3D поверхности),
			-- а в ручном режиме Gui (или при отсутствии VIM) пробуем firesignal напрямую.
			if forAuto and TB.getVim() ~= nil then
				return false
			end
			if isBtn then
				TB.heldBtn = btn
				TB.heldGuiMode = {m1 = true, inp = false}
				local ok = TB._fireSig(btn.MouseButton1Down, fx, fy)
				if not ok then TB.heldBtn, TB.heldGuiMode = nil, nil end
				return ok
			else
				local okS, sig = pcall(function() return btn.InputBegan end)
				if okS and sig then
					local fakeInp = TB._makeInput(Enum.UserInputState.Begin, fx, fy)
					TB.heldBtn = btn
					TB.heldGuiMode = {m1 = false, inp = true}
					TB.heldInput = fakeInp
					local ok = TB._fireSig(sig, fakeInp)
					if not ok then TB.heldBtn, TB.heldGuiMode, TB.heldInput = nil, nil, nil end
					return ok
				end
				return false
			end
		end
	else
		-- При отпускании шлём ТОЛЬКО парный сигнал завершения (MouseButton1Up / InputEnded + UserInputState.End):
		-- лишний клик вызывает дополнительный выстрел уже после смерти цели.
		local mode = TB.heldGuiMode
		local prevInp = TB.heldInput
		TB.heldBtn, TB.heldGuiMode, TB.heldInput = nil, nil, nil
		if prevInp and prevInp._setState then
			pcall(prevInp._setState, Enum.UserInputState.End)
		end
		if mode then
			local okAny = false
			if mode.m1 then
				if TB._fireSig(btn.MouseButton1Up, fx, fy) then okAny = true end
			end
			if mode.inp then
				local endInp = prevInp or TB._makeInput(Enum.UserInputState.End, fx, fy)
				local okS, sig = pcall(function() return btn.InputEnded end)
				if okS and sig then
					if TB._fireSig(sig, endInp) then okAny = true end
				end
				TB._notifyGlobalEnd(endInp, true)
			end
			return okAny
		end
		if btn:IsA("GuiButton") then
			return TB._fireSig(btn.MouseButton1Up, fx, fy)
		else
			local endInp = prevInp or TB._makeInput(Enum.UserInputState.End, fx, fy)
			local okS, sig = pcall(function() return btn.InputEnded end)
			local okE = (okS and sig) and TB._fireSig(sig, endInp) or false
			TB._notifyGlobalEnd(endInp, true)
			return okE
		end
	end
end

function TB.sendTouch(down, cx, cy)
	local v = TB.getVim()
	if not v then return false end
	local tx, ty
	if down then
		tx = math.floor((cx or 0) + 0.5)
		ty = math.floor((cy or 0) + 0.5)
		TB.touchDownPos = V2(tx, ty)
	else
		local p = TB.touchDownPos
		TB.touchDownPos = nil
		tx = p and p.X or math.floor((cx or 0) + 0.5)
		ty = p and p.Y or math.floor((cy or 0) + 0.5)
	end
	local ok = pcall(function() v:SendTouchEvent(TB.TOUCH_ID, down and 0 or 2, tx, ty) end)
	if not ok and down then TB.touchDownPos = nil end
	return ok
end

function TB.sendMouse(down, cx, cy)
	if not down and TB.mouseSub == "m1" then
		TB.mouseSub = nil
		if type(mouse1release) == "function" then
			local ok = pcall(mouse1release)
			return ok
		end
		return false
	end
	local v = TB.getVim()
	if v then
		-- На телефонах (TouchEnabled) SendMouseMoveEvent переключает ввод в режим мыши и ломает вращение камеры пальцем!
		if not UIS.TouchEnabled then
			pcall(function() v:SendMouseMoveEvent(cx, cy, game) end)
		end
		local ok = pcall(function() v:SendMouseButtonEvent(cx, cy, 0, down, game, 0) end)
		if ok then
			TB.mouseSub = down and "vim" or nil
			return true
		end
	end
	if down and type(mouse1press) == "function" then
		local ok = pcall(mouse1press)
		if ok then
			TB.mouseSub = "m1"
			return true
		end
	elseif not down and type(mouse1release) == "function" then
		TB.mouseSub = nil
		local ok = pcall(mouse1release)
		return ok
	end
	return false
end

function TB.sendTool(down, forAuto)
	local ch = LP.Character
	local tool = ch and ch:FindFirstChildOfClass("Tool")
	if not tool then return false end
	-- В Bloxstrike / Strike Force / современных FPS оружие в Character бывает пустым Tool-маркером без Tool.Activated!
	-- В авторежиме пропускаем такой Tool, чтобы не блокировать реальное нажатие мобильной кнопки огня.
	if down and forAuto and TB._hasConn(tool.Activated) == false then
		return false
	end
	local ok = pcall(function()
		if down then tool:Activate() else tool:Deactivate() end
	end)
	return ok
end

function TB.sendHybrid(down, cx, cy, surfKind)
	if down then
		-- На телефонах на UI-кнопках/панелях используем полную многоканальную связку TB.sendUiCombo
		-- (getconnections/firesignal + SendTouchEvent(TOUCH_ID=9) + VIM-клик в кнопку без SendMouseMoveEvent)
		-- плюс бесконтактный Tool (если tool.Activated подключён). Камера 100% свободна!
		if UIS.TouchEnabled then
			local onUi = (surfKind == "btn" or surfKind == "panel")
			local okTool = TB.sendTool(true, true)
			if onUi then
				local foundObj = TB.findButtonAt(cx, cy)
				local okUi = TB.sendUiCombo(true, cx, cy, foundObj, surfKind)
				if okUi or okTool then
					TB.hybridSub = {ui = okUi, g = false, tl = okTool, t = false, m = false}
					return true
				end
				TB.hybridSub = nil
				return false
			else
				local okG = TB.sendGui(true, cx, cy, true)
				local okT = false
				if not okTool and not okG then
					TB.touchOnWorld = true
					okT = TB.sendTouch(true, cx, cy)
				end
				if okG or okTool or okT then
					TB.hybridSub = {ui = false, g = okG, tl = okTool, t = okT, m = false}
					return true
				end
				TB.hybridSub = nil
				return false
			end
		end
		local okT = TB.sendTouch(true, cx, cy)
		local okM = TB.sendMouse(true, cx, cy)
		if okT or okM then
			TB.hybridSub = {ui = false, g = false, tl = false, t = okT, m = okM}
			return true
		end
		TB.hybridSub = nil
		return false
	else
		local sub = TB.hybridSub
		TB.hybridSub = nil
		local okAny = false
		if sub and sub.ui then
			if TB.sendUiCombo(false, cx, cy) then okAny = true end
		end
		if sub and sub.g then
			if TB.sendGui(false, cx, cy) then okAny = true end
		end
		if sub and sub.tl then
			if TB.sendTool(false) then okAny = true end
		end
		if (sub and sub.t) or (not sub) then
			if TB.sendTouch(false, cx, cy) then okAny = true end
		end
		if (sub and sub.m) or (not sub and not UIS.TouchEnabled) then
			if TB.sendMouse(false, cx, cy) then okAny = true end
		end
		return okAny
	end
end

-- Многоканальная безопасная доставка нажатия на мобильную UI-кнопку/панель (Bloxstrike / Strike Force / ContextActionGui):
-- Ни один канал не глушит другие, если его pcall молча вернул true!
--   G: прямые Lua-подключения через getconnections (Fire/Function) + firesignal по кнопке и её обёртке
--   T: нативный SendTouchEvent(TOUCH_ID=9) строго в (tx, ty)
--   M: нативный SendMouseButtonEvent(tx, ty, 0, down, game, 0) БЕЗ SendMouseMoveEvent (только внутри UI-кнопки -> gameProcessedEvent=true, камера свободна!)
function TB.sendUiCombo(down, cx, cy, foundObj, surfKind)
	if not down then
		local sub = TB.uiComboSub
		TB.uiComboSub = nil
		if not sub then return false end
		local okAny = false
		-- Отпускаем строго в обратном порядке (LIFO: M -> T -> G + UIS.InputEnded/TouchEnded),
		-- чтобы последний принятый игрой InputObject освобождался первым и не залипал.
		if sub.m then
			local v = TB.getVim()
			if v and pcall(function() v:SendMouseButtonEvent(sub.tx, sub.ty, 0, false, game, 0) end) then
				okAny = true
			end
		end
		if sub.t then
			if TB.sendTouch(false, sub.tx, sub.ty) then okAny = true end
		end
		if sub.guiEntries then
			for i = #sub.guiEntries, 1, -1 do
				local e = sub.guiEntries[i]
				if e.inp and e.inp._setState then
					pcall(e.inp._setState, Enum.UserInputState.End)
				end
				if e.obj and e.obj.Parent then
					if e.kind == "m1" then
						if TB._fireSig(e.obj.MouseButton1Up, sub.tx, sub.ty) then okAny = true end
					elseif e.kind == "inp" then
						local endInp = e.inp or TB._makeInput(Enum.UserInputState.End, sub.tx, sub.ty)
						local okS, sig = pcall(function() return e.obj.InputEnded end)
						if okS and sig and TB._fireSig(sig, endInp) then
							okAny = true
						end
						TB._notifyGlobalEnd(endInp, true)
					end
				elseif e.kind == "inp" and e.inp then
					TB._notifyGlobalEnd(e.inp, true)
				end
			end
		end
		return okAny
	end

	local tx = math.floor((cx or 0) + 0.5)
	local ty = math.floor((cy or 0) + 0.5)
	local guiEntries = {}
	local firedGui = false
	local firedM1 = false
	local firedInp = false

	-- 1) Канал G: проверяем сам найденный UI-элемент, его дочернюю кнопку и ближайший компактный родительский контейнер
	if foundObj and foundObj:IsA("GuiObject") then
		local targets, seen = {}, {}
		local function addTarget(o)
			if o and o:IsA("GuiObject") and not seen[o] then
				seen[o] = true
				table.insert(targets, o)
			end
		end
		addTarget(foundObj)
		if not foundObj:IsA("GuiButton") then
			local cb = foundObj:FindFirstChildWhichIsA("GuiButton", true)
			if cb and TB.isGuiVisible(cb) then addTarget(cb) end
		end
		local par = foundObj.Parent
		if par and par:IsA("GuiObject") then
			local vp = TB.getViewport()
			local psz = par.AbsoluteSize
			local notHuge = not (vp.X > 1 and vp.Y > 1 and psz and psz.X >= vp.X * 0.78 and psz.Y >= vp.Y * 0.78)
			if notHuge then addTarget(par) end
		end

		for _, obj in ipairs(targets) do
			local objFired = false
			if obj:IsA("GuiButton") and TB._hasConn(obj.MouseButton1Down) == true then
				if TB._fireSig(obj.MouseButton1Down, tx, ty) then
					firedGui, firedM1, objFired = true, true, true
					table.insert(guiEntries, {obj = obj, kind = "m1"})
				end
			end
			local okS, sig = pcall(function() return obj.InputBegan end)
			if okS and sig and TB._hasConn(sig) == true then
				local fakeInp = TB._makeInput(Enum.UserInputState.Begin, tx, ty)
				if TB._fireSig(sig, fakeInp) then
					firedGui, firedInp, objFired = true, true, true
					table.insert(guiEntries, {obj = obj, kind = "inp", inp = fakeInp})
				end
			end
			if not objFired then
				if TB._fireTapOnce(obj, tx, ty) then
					firedGui = true
				end
			end
		end
	end

	-- 2) Канал T: нативный SendTouchEvent(TOUCH_ID=9) строго в точку кнопки (UIS.TouchStarted / ContextActionGui)
	local okT = TB.sendTouch(true, tx, ty)

	-- 3) Канал M: нативный SendMouseButtonEvent без Move — только когда getconnections не нашёл живых
	-- MouseButton1Down / InputBegan (иначе двойной C++-инпут перетирает activeInput игры и вызывает залипание огня!).
	local okM = false
	if not firedM1 and not firedInp and (surfKind == "btn" or surfKind == "panel") then
		local v = TB.getVim()
		if v then
			okM = pcall(function() v:SendMouseButtonEvent(tx, ty, 0, true, game, 0) end)
		end
	end

	if firedGui or okT or okM then
		TB.uiComboSub = {tx = tx, ty = ty, guiEntries = guiEntries, t = okT, m = okM}
		local parts = {}
		if firedGui then table.insert(parts, "G") end
		if okT then table.insert(parts, "T") end
		if okM then table.insert(parts, "M") end
		TB.lastMode = "ui:" .. table.concat(parts, "+")
		return true
	end
	TB.uiComboSub = nil
	return false
end

function TB.sendChannel(ch, down, cx, cy)
	if ch == "uicombo" then return TB.sendUiCombo(down, cx, cy)
	elseif ch == "gui" then return TB.sendGui(down, cx, cy)
	elseif ch == "hybrid" then return TB.sendHybrid(down, cx, cy)
	elseif ch == "touch" then return TB.sendTouch(down, cx, cy)
	elseif ch == "mouse" then return TB.sendMouse(down, cx, cy)
	elseif ch == "tool" then return TB.sendTool(down) end
	return false
end

function TB.sendSignal(down, cx, cy)
	-- На отпускании всегда отпускаем РОВНО тот канал, который нажимали,
	-- иначе кнопка стрельбы «залипает» зажатой после смерти или исчезновения цели.
	if not down then
		TB.touchOnWorld = false
		local ch = TB.activeChannel
		TB.activeChannel = nil
		if ch then
			TB.sendChannel(ch, false, cx, cy)
			return true
		end
		if TB.uiComboSub then TB.sendUiCombo(false, cx, cy) end
		if TB.heldBtn then TB.sendGui(false, cx, cy) end
		if TB.hybridSub then TB.sendHybrid(false, cx, cy) end
		return false
	end
	TB.touchOnWorld = false
	local m = AIMCFG.TbSignal
	if m == "Hybrid" then
		local _, hx, hy, surfKind = TB.findButtonAt(cx, cy)
		local tx, ty = hx or cx, hy or cy
		if hx and hy then TB.pressedPos = V2(tx, ty) end
		if TB.sendHybrid(true, tx, ty, surfKind) then TB.activeChannel, TB.lastMode = "hybrid", "hybrid" return true end
		if TB.sendGui(true, tx, ty, false) then TB.activeChannel, TB.lastMode = "gui", "gui" return true end
		if TB.sendTool(true) then TB.activeChannel, TB.lastMode = "tool", "tool" return true end
		return false
	elseif m == "Touch" then
		local foundObj, hx, hy, surfKind = TB.findButtonAt(cx, cy)
		local tx, ty = hx or cx, hy or cy
		if hx and hy then TB.pressedPos = V2(tx, ty) end
		TB.touchOnWorld = UIS.TouchEnabled and (not foundObj or surfKind == "zone")
		if TB.sendTouch(true, tx, ty) then TB.activeChannel, TB.lastMode = "touch", "touch" return true end
		TB.touchOnWorld = false
		return false
	elseif m == "Mouse" then
		local _, hx, hy = TB.findButtonAt(cx, cy)
		local tx, ty = hx or cx, hy or cy
		if hx and hy then TB.pressedPos = V2(tx, ty) end
		if TB.sendMouse(true, tx, ty) then TB.activeChannel, TB.lastMode = "mouse", "mouse" return true end
		return false
	elseif m == "Gui" then
		if TB.sendGui(true, cx, cy, false) then TB.activeChannel, TB.lastMode = "gui", "gui" return true end
		return false
	elseif m == "Tool" then
		if TB.sendTool(true) then TB.activeChannel, TB.lastMode = "tool", "tool" return true end
		return false
	end
	-- Auto (многоканальная доставка на ВСЕ мобильные кнопки и поверхности с защитой сенсорной камеры):
	-- НА ТЕЛЕФОНАХ (UIS.TouchEnabled):
	--   * Никогда не шлём SendMouseMoveEvent (он ломает свайп камеры!).
	--   * Если под кругом кнопка/сенсорная панель (btn/panel): запускаем TB.sendUiCombo(true, tx, ty, foundObj, surfKind) —
	--     одновременно без взаимной блокировки: прямые подключения getconnections/firesignal (G) + нативный SendTouchEvent(TOUCH_ID=9) (T)
	--     + точечный SendMouseButtonEvent строго внутри кнопки БЕЗ Move (M, gameProcessedEvent=true -> камера свободна!).
	--     Если VIM и сигналы недоступны -> fallback на Gui/Tool.
	--   * Если под кругом пустой 3D-экран или полноэкранная зона: сначала бесконтактный Tool (только если tool.Activated подключён)
	--     и firesignal, а при фоллбэке на Touch ставим TB.touchOnWorld=true (короткий импульс <= 0.025s, камера не блокируется!).
	-- НА ПК (мышь): firesignal -> Mouse (с SendMouseMoveEvent) -> Touch -> Tool.
	local foundObj, hx, hy, surfKind = TB.findButtonAt(cx, cy)
	local tx, ty = hx or cx, hy or cy
	if hx and hy then TB.pressedPos = V2(tx, ty) end
	if UIS.TouchEnabled then
		local onUiSurface = (foundObj ~= nil) and (surfKind == "btn" or surfKind == "panel")
		if onUiSurface then
			if TB.sendUiCombo(true, tx, ty, foundObj, surfKind) then TB.activeChannel = "uicombo" return true end
			if TB.sendTouch(true, tx, ty) then TB.activeChannel, TB.lastMode = "touch", "touch" return true end
			if TB.sendGui(true, cx, cy, true) then TB.activeChannel, TB.lastMode = "gui", "gui" return true end
			if TB.sendGui(true, tx, ty, false) then TB.activeChannel, TB.lastMode = "gui", "gui" return true end
			if TB.sendTool(true, true) then TB.activeChannel, TB.lastMode = "tool", "tool" return true end
		else
			-- Пустой 3D-экран или полноэкранная зона: сначала 100% бесконтактные каналы (не трогают камеру!)
			if TB.sendTool(true, true) then TB.activeChannel, TB.lastMode = "tool", "tool" return true end
			if foundObj and TB.sendGui(true, cx, cy, true) then TB.activeChannel, TB.lastMode = "gui", "gui" return true end
			TB.touchOnWorld = true
			if TB.sendTouch(true, tx, ty) then TB.activeChannel, TB.lastMode = "touch", "touch" return true end
			TB.touchOnWorld = false
		end
	else
		if TB.sendGui(true, cx, cy, true) then TB.activeChannel, TB.lastMode = "gui", "gui" return true end
		if TB.sendMouse(true, tx, ty) then TB.activeChannel, TB.lastMode = "mouse", "mouse" return true end
		if TB.sendTouch(true, tx, ty) then TB.activeChannel, TB.lastMode = "touch", "touch" return true end
		if TB.sendGui(true, tx, cy, false) then TB.activeChannel, TB.lastMode = "gui", "gui" return true end
		if TB.sendTool(true, true) then TB.activeChannel, TB.lastMode = "tool", "tool" return true end
	end
	TB.activeChannel, TB.lastMode = nil, "visual"
	return false
end

function TB.press(cx, cy, now)
	local t = now or os.clock()
	local j = AIMCFG.TbJitter or 0
	local hold = AIMCFG.TbHold + (j > 0 and ((math.random() * 2 - 1) * j) or 0)
	TB.curHold = math.clamp(hold, 0.02, 0.5)
	TB.pressing = true
	TB.pressedAt = t
	TB.lastHitAt = t
	TB.pressedPos = V2(cx, cy)
	TB.shots += 1
	if AIMCFG.TbHitFlash then TB.flashUntil = t + 0.11 end
	table.insert(TB.shotTimes, t)
	while #TB.shotTimes > 0 and (t - TB.shotTimes[1]) > 2.0 do
		table.remove(TB.shotTimes, 1)
	end
	TB.sendSignal(true, cx, cy)
end

function TB.release(now)
	if not TB.pressing and not TB.activeChannel and not TB.heldBtn then return end
	local pos = TB.pressedPos or V2(0, 0)
	TB.pressing = false
	TB.releasedAt = now or os.clock()
	TB.sendSignal(false, pos.X, pos.Y)
end

function TB.testSignal()
	local cx, cy = TB.getPadCenter()
	TB.lastSurface = TB.inspectSurface(cx, cy)
	TB.release()
	TB.press(cx, cy, os.clock())
	TB.drawPad()
	TB.updateStatus(true)
	local ch = tostring(TB.lastMode or "idle")
	local pp = TB.pressedPos
	local pt = pp and (" @" .. tostring(math.floor(pp.X + 0.5)) .. "," .. tostring(math.floor(pp.Y + 0.5))) or ""
	UIPlus.toast("Test fire signal", "Канал: " .. ch .. pt .. " · " .. tostring(TB.lastSurface), TB.activeChannel and "on" or "off")
	task.delay(0.06, function()
		if not alive then return end
		TB.release(os.clock())
		TB.drawPad()
		TB.updateStatus(true)
	end)
end

function TB.updateStatus(force)
	local lbl = TB.statusLbl
	if not (lbl and lbl.Parent) then return end
	if not force and not GLB.menuOpen and not TB.moving then return end
	local now = os.clock()
	if not force and (now - (TB.lastStatusT or 0)) < 0.25 then return end
	TB.lastStatusT = now
	if force or (now - (TB.lastSurfT or 0)) >= 0.45 then
		TB.lastSurfT = now
		local cx, cy = TB.getPadCenter()
		TB.lastSurface = TB.inspectSurface(cx, cy)
	end
	local state
	if not AIMCFG.TbEnabled then
		state = "выкл"
	elseif TB.moving then
		state = "настройка круга"
	elseif TB.pausedReason then
		state = TB.pausedReason
	elseif TB.pressing then
		state = "ОГОНЬ"
	elseif TB.locked then
		state = "цель в прицеле"
	else
		state = "готов"
	end
	local sps = TB.getSps(now)
	setp(lbl, "Text", string.format("Статус: %s · %s · %.1f/s (%d) · %s",
		state, TB.lastMode or "idle", sps, TB.shots or 0, TB.lastSurface or "—"))
end

-- ===== v4.7.43 Triggerbot Pro helpers =====
function TB.getSps(now)
	local t = now or os.clock()
	local list = TB.shotTimes
	while #list > 0 and (t - list[1]) > 2.0 do
		table.remove(list, 1)
	end
	return #list * 0.5
end

function TB.saveCurrentSlot()
	local idx = math.clamp(math.floor((tonumber(AIMCFG.TbSlot) or 1) + 0.5), 1, 3)
	AIMCFG["TbSlot" .. idx .. "X"] = math.clamp(tonumber(AIMCFG.TbPadX) or 0.86, 0.03, 0.97)
	AIMCFG["TbSlot" .. idx .. "Y"] = math.clamp(tonumber(AIMCFG.TbPadY) or 0.72, 0.03, 0.97)
	AIMCFG["TbSlot" .. idx .. "S"] = math.clamp(math.floor((tonumber(AIMCFG.TbPadSize) or 76) + 0.5), 24, 220)
end

function TB.selectSlot(n)
	local idx = math.clamp(math.floor((tonumber(n) or 1) + 0.5), 1, 3)
	TB.saveCurrentSlot()
	AIMCFG.TbSlot = idx
	local kx, ky, ks = "TbSlot" .. idx .. "X", "TbSlot" .. idx .. "Y", "TbSlot" .. idx .. "S"
	AIMCFG.TbPadX = math.clamp(tonumber(AIMCFG[kx]) or 0.86, 0.03, 0.97)
	AIMCFG.TbPadY = math.clamp(tonumber(AIMCFG[ky]) or 0.72, 0.03, 0.97)
	AIMCFG.TbPadSize = math.clamp(math.floor((tonumber(AIMCFG[ks]) or 76) + 0.5), 24, 220)
	TB.drawPad()
	TB.updateStatus(true)
	if TB.refreshUI then pcall(TB.refreshUI) end
	saveSoon()
end

function TB.applyPreset(name)
	if not table.find(TB.PRESET_ORDER, name) then return false end
	AIMCFG.TbPreset = name
	local p = TB.PRESETS[name]
	if type(p) == "table" then
		for k, v in pairs(p) do
			if AIMCFG[k] ~= nil then AIMCFG[k] = v end
		end
	end
	TB.burstLeft = 0
	TB.release()
	if TB.refreshUI then pcall(TB.refreshUI) end
	UIPlus.toast("Trigger preset", name, "accent")
	saveSoon()
	return true
end

function TB.partAllowed(part)
	if not part then return false end
	local mode = AIMCFG.TbHitbox or "Any"
	if mode == "Any" then return true end
	local nm = part.Name
	if mode == "Head" then
		return nm == "Head" or table.find(RIG.HEAD_NAMES, nm) ~= nil
	end
	-- HeadTorso: стандартные и кастомные названия головы и торса/ядра
	return nm == "Head" or nm == "UpperTorso" or nm == "LowerTorso" or nm == "Torso" or nm == "HumanoidRootPart"
		or table.find(RIG.HEAD_NAMES, nm) ~= nil or table.find(RIG.BODY_NAMES, nm) ~= nil or table.find(RIG.ROOT_NAMES, nm) ~= nil
end

function TB.isReloading()
	if not AIMCFG.TbPauseReload then return false end
	local ch = LP.Character
	local tool = ch and ch:FindFirstChildOfClass("Tool")
	if not tool then return false end
	for _, k in ipairs({"Reloading", "IsReloading"}) do
		local av = tool:GetAttribute(k)
		if av == true then return true end
		local child = tool:FindFirstChild(k, true)
		if child and child:IsA("BoolValue") and child.Value == true then return true end
	end
	for _, k in ipairs({"Ammo", "CurrentAmmo", "Mag", "Clip"}) do
		local av = tool:GetAttribute(k)
		if type(av) == "number" and av <= 0 then return true end
		local child = tool:FindFirstChild(k, true)
		if child and (child:IsA("IntValue") or child:IsA("NumberValue")) and child.Value <= 0 then return true end
	end
	return false
end

function TB.isAdsActive()
	local rmb = false
	do
		local okM, pressed = pcall(function() return UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) end)
		if okM and pressed then rmb = true end
	end
	if rmb then return true end
	local cam = Workspace.CurrentCamera
	if cam then
		local fovNow = tonumber(cam.FieldOfView) or 70
		if fovNow <= ((TB.baseFov or 70) - 5) then return true end
	end
	return false
end

function TB.isHoldActive()
	if not AIMCFG.TbHoldGate then return true end
	if TB.holdDown then return true end
	local k = AIMCFG.TbHoldKey or "E"
	if k == "MouseButton2" then
		local okM, pressed = pcall(function() return UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) end)
		return okM and pressed == true
	end
	local kc = Enum.KeyCode[k]
	if kc then
		local okK, down = pcall(function() return UIS:IsKeyDown(kc) end)
		return okK and down == true
	end
	return false
end

function TB.findWorldSurfaceAt(cx, cy)
	local cam = Workspace.CurrentCamera
	if not cam then return nil end
	local okR, ray = pcall(function() return cam:ViewportPointToRay(cx, cy) end)
	if not okR or not ray then return nil end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.IgnoreWater = true
	local ign = LP.Character and {LP.Character} or {}
	if IRTERCore and IRTERCore.worldPart then table.insert(ign, IRTERCore.worldPart) end
	if IRTERCore and IRTERCore.tbWorldPart then table.insert(ign, IRTERCore.tbWorldPart) end
	rp.FilterDescendantsInstances = ign
	local okH, hit = pcall(function() return Workspace:Raycast(ray.Origin, ray.Direction * 400, rp) end)
	if okH and hit and hit.Instance then
		local inst = hit.Instance
		local sg = inst:FindFirstChildOfClass("SurfaceGui")
		local cd = inst:FindFirstChildOfClass("ClickDetector") or (inst.Parent and inst.Parent:FindFirstChildOfClass("ClickDetector"))
		if sg then return "SurfaceGui:" .. inst.Name end
		if cd then return "Click3D:" .. inst.Name end
		return "3D:" .. inst.Name
	end
	return nil
end

function TB.inspectSurface(cx, cy)
	local btn, _, _, surfKind = TB.findButtonAt(cx, cy)
	if not btn then
		local w = TB.findWorldSurfaceAt(cx, cy)
		return (w and (w:sub(1, 20) .. " [Hybrid]") or "3D/экран [Hybrid]")
	end
	local sg = btn:FindFirstAncestorWhichIsA("ScreenGui")
	local prefix = (sg and sg.Name ~= "" and (sg.Name .. ".") or "") .. (btn.Name or btn.ClassName)
	if #prefix > 24 then prefix = prefix:sub(1, 22) .. ".." end
	local tags = {}
	if btn:IsA("GuiButton") and TB._hasConn(btn.MouseButton1Down) == true then table.insert(tags, "M1") end
	local okS, sig = pcall(function() return btn.InputBegan end)
	if okS and TB._hasConn(sig) == true then table.insert(tags, "Inp") end
	local kindTag = surfKind == "zone" and "Zone" or surfKind == "panel" and "Pad" or "Btn"
	local tagStr = #tags > 0 and table.concat(tags, "+") or ("VIM/" .. kindTag)
	return prefix .. " [" .. tagStr .. "]"
end

function TB.autoSnap()
	local pg = LP:FindFirstChildOfClass("PlayerGui")
	if not pg then
		UIPlus.toast("Auto-snap", "PlayerGui недоступен", "off")
		return nil
	end
	local parentGui = (TB.pad and TB.pad.Parent and TB.pad.Parent:IsA("ScreenGui")) and TB.pad.Parent or (TB.ctx and TB.ctx.og)
	local cam = Workspace.CurrentCamera
	local camVp = cam and cam.ViewportSize
	local vp = (camVp and camVp.X >= 2 and camVp.Y >= 2 and camVp)
		or (parentGui and parentGui.AbsoluteSize and parentGui.AbsoluteSize.X >= 2 and parentGui.AbsoluteSize)
		or (TB.ctx and TB.ctx.SP and TB.ctx.SP.vp)
		or V2(1280, 720)
	local okI, inset = pcall(function() return game:GetService("GuiService"):GetGuiInset() end)
	local ix = (okI and typeof(inset) == "Vector2") and inset.X or 0
	local iy = (okI and typeof(inset) == "Vector2") and inset.Y or 0
	local dx, dy = TB.getInsetDelta(ix, iy)
	local function isOwnSg(sg)
		if not sg then return false end
		local ownIrter = IRTERCore and (sg == IRTERCore.topGui or sg == IRTERCore.inGameGui or sg == IRTERCore.tbTopGui or sg == IRTERCore.tbInGameGui)
		return sg == gui or (TB.ctx and sg == TB.ctx.og) or sg == TC.gui or (KB and sg == KB.gui) or ownIrter or sg.Name == "EnkaisyProbe"
	end
	local bestObj, bestScore, bestCx, bestCy, bestSize = nil, 0, nil, nil, nil
	for _, obj in ipairs(pg:GetDescendants()) do
		if obj:IsA("GuiObject") and TB.isGuiVisible(obj) and (obj:IsA("GuiButton") or obj.Active == true or TB._isFireLike(obj)) then
			local sg = obj:FindFirstAncestorWhichIsA("ScreenGui")
			if sg and not isOwnSg(sg) then
				local sz = obj.AbsoluteSize
				local pos = obj.AbsolutePosition
				if sz and pos and sz.X >= 20 and sz.Y >= 20 and not (sz.X >= vp.X * 0.72 and sz.Y >= vp.Y * 0.72) then
					local hay = string.lower(tostring(obj.Name or ""))
					local okT, txt = pcall(function() return obj.Text end)
					if okT and type(txt) == "string" and txt ~= "" then hay ..= " " .. string.lower(txt) end
					if obj.Parent then hay ..= " " .. string.lower(tostring(obj.Parent.Name or "")) end
					local excluded = false
					for _, ex in ipairs(TB.SNAP_EXCLUDE) do
						if string.find(hay, ex, 1, true) then excluded = true break end
					end
					local score = 0
					if not excluded then
						for _, kw in ipairs(TB.SNAP_WORDS) do
							if string.find(hay, kw, 1, true) then
								score += 10
								if string.lower(tostring(obj.Name or "")) == kw then score += 6 end
							end
						end
					end
					if score > 0 then
						if obj:IsA("GuiButton") then score += 6 end
						if sz.X >= 32 and sz.X <= 180 and sz.Y >= 32 and sz.Y <= 180 then score += 4 end
						local cx = pos.X + sz.X * 0.5 + (sg.IgnoreGuiInset and 0 or dx)
						local cy = pos.Y + sz.Y * 0.5 + (sg.IgnoreGuiInset and 0 or dy)
						if cx >= vp.X * 0.45 then score += 2 end
						if score > bestScore then
							bestScore, bestObj = score, obj
							bestCx, bestCy = cx, cy
							bestSize = math.clamp(math.floor(math.max(sz.X, sz.Y) * 0.92 + 0.5), 28, 200)
						end
					end
				end
			end
		end
	end
	if not bestObj then
		UIPlus.toast("Auto-snap", "Кнопка выстрела не найдена — поставь круг вручную", "off")
		return nil
	end
	AIMCFG.TbFollowAim = false
	AIMCFG.TbPadX = math.clamp(bestCx / math.max(1, vp.X), 0.03, 0.97)
	AIMCFG.TbPadY = math.clamp(bestCy / math.max(1, vp.Y), 0.03, 0.97)
	AIMCFG.TbPadSize = bestSize
	TB.saveCurrentSlot()
	TB.drawPad()
	TB.updateStatus(true)
	if TB.refreshUI then pcall(TB.refreshUI) end
	saveSoon()
	UIPlus.toast("Auto-snap", "Привязано: " .. tostring(bestObj.Name), "on")
	return bestObj
end

function TB.ensureHoldBtn()
	if TB.holdBtn and TB.holdBtn.Parent then return TB.holdBtn end
	local host = TB.ctx and TB.ctx.og
	if not host then return nil end
	local hb = new("TextButton", {
		Name = "EnkaisyTriggerHoldBtn",
		Size = O(82, 36), AnchorPoint = V2(0.5, 0.5),
		Position = S(AIMCFG.TbHoldBtnX, AIMCFG.TbHoldBtnY),
		BackgroundColor3 = C.Win, BackgroundTransparency = 0.14,
		Text = "", AutoButtonColor = false, Visible = false, ZIndex = 12,
	}, host)
	new("UICorner", {CornerRadius = UDim.new(1, 0)}, hb)
	TB.holdStroke = stroke(hb, C.Acc, 0.2, 1.5)
	TB.holdLbl = new("TextLabel", {
		Size = S(1, 1), BackgroundTransparency = 1, Text = "HOLD TB",
		TextColor3 = C.W, FontFace = GB, TextSize = 11, Active = false,
	}, hb)
	local dragAct, startPos, startX, startY, moved = nil, nil, 0, 0, false
	table.insert(TB.conns, hb.InputBegan:Connect(function(i)
		if not press(i) then return end
		TB.holdDown = true
		dragAct, startPos, startX, startY, moved = i, i.Position, AIMCFG.TbHoldBtnX, AIMCFG.TbHoldBtnY, false
		TB.updateHoldBtn()
	end))
	local function onMove(i)
		if not (dragAct and move(i) and (i == dragAct or i.UserInputType == UT.MouseMovement)) then return end
		local d = i.Position - startPos
		if d.Magnitude > 14 then moved = true end
		if moved then
			local vp = (host.AbsoluteSize and host.AbsoluteSize.X >= 2) and host.AbsoluteSize or V2(1280, 720)
			AIMCFG.TbHoldBtnX = math.clamp(startX + d.X / vp.X, 0.04, 0.96)
			AIMCFG.TbHoldBtnY = math.clamp(startY + d.Y / vp.Y, 0.06, 0.94)
			hb.Position = S(AIMCFG.TbHoldBtnX, AIMCFG.TbHoldBtnY)
		end
	end
	local function onEnd(i)
		if dragAct and (i == dragAct or i.UserInputType == UT.MouseButton1) then
			dragAct = nil
			TB.holdDown = false
			TB.updateHoldBtn()
			if moved then saveSoon() end
		end
	end
	TB.holdDragMove, TB.holdDragEnd = onMove, onEnd
	dragMoves[onMove], dragEnds[onEnd] = true, true
	TB.holdBtn = hb
	return hb
end

function TB.updateHoldBtn()
	local show = alive and AIMCFG.TbEnabled and AIMCFG.TbHoldGate and not TB.moving
	if show then
		local hb = TB.ensureHoldBtn()
		if hb then
			local host = TB.ctx and TB.ctx.og
			if host and hb.Parent ~= host then hb.Parent = host end
			setp(hb, "Visible", true)
			setp(hb, "Position", S(AIMCFG.TbHoldBtnX, AIMCFG.TbHoldBtnY))
			local active = TB.isHoldActive()
			setp(hb, "BackgroundColor3", active and C.On or C.Win)
			if TB.holdStroke then setp(TB.holdStroke, "Color", active and C.On or C.Acc) end
			if TB.holdLbl then
				setp(TB.holdLbl, "Text", active and "ARMED" or ("HOLD " .. tostring(AIMCFG.TbHoldKey or "E")))
				setp(TB.holdLbl, "TextColor3", active and C.B or C.W)
			end
		end
	elseif TB.holdBtn and TB.holdBtn.Parent then
		setp(TB.holdBtn, "Visible", false)
		TB.holdDown = false
	end
end

function TB.paintBar()
	if TB.barLabel then
		TB.barLabel.Text = string.format("Круг [Слот %d]: %.0f%%, %.0f%% · %d px",
			AIMCFG.TbSlot or 1, AIMCFG.TbPadX * 100, AIMCFG.TbPadY * 100, math.floor(AIMCFG.TbPadSize + 0.5))
	end
end

function TB.drawPad()
	local pad = TB.pad
	if not (pad and pad.Parent) then return end
	local show = TB.moving or (AIMCFG.TbEnabled and AIMCFG.TbShowPad)
	local now = os.clock()
	local flashing = AIMCFG.TbHitFlash and not TB.moving and now < (TB.flashUntil or 0)
	local d = math.clamp(math.floor(AIMCFG.TbPadSize + 0.5) + (flashing and 6 or 0), 24, 226)
	local px, py = AIMCFG.TbPadX, AIMCFG.TbPadY
	if AIMCFG.TbFollowAim and not TB.moving and TB.ctx and TB.ctx.SP and TB.ctx.SP.aim and TB.ctx.SP.vp and TB.ctx.SP.vp.X >= 2 and TB.ctx.SP.vp.Y >= 2 then
		px = math.clamp(TB.ctx.SP.aim.X / TB.ctx.SP.vp.X, 0.01, 0.99)
		py = math.clamp(TB.ctx.SP.aim.Y / TB.ctx.SP.vp.Y, 0.01, 0.99)
	end
	local colC, fillA, thick, tag
	if TB.moving then
		colC, fillA, thick, tag = Color3.fromRGB(60, 215, 255), 0.72, 3, "DRAG"
	elseif flashing then
		colC, fillA, thick, tag = Color3.fromRGB(165, 255, 190), 0.42, 4, "FIRE"
	elseif TB.pressing then
		colC, fillA, thick, tag = Color3.fromRGB(70, 240, 120), 0.50, 3.5, "FIRE"
	elseif TB.pausedReason then
		colC, fillA, thick, tag = Color3.fromRGB(160, 165, 180), 0.86, 1.8, "WAIT"
	elseif TB.locked then
		colC, fillA, thick, tag = Color3.fromRGB(255, 145, 50), 0.70, 2.8, "LOCK"
	else
		colC, fillA, thick, tag = Color3.fromRGB(255, 195, 65), 0.84, 2, "TB"
	end
	if IRTERCore and IRTERCore.tbBound then
		IRTERCore:UpdateTriggerState(show, px, py, d, colC, fillA, thick, tag, TB.moving)
		IRTERCore:RenderTrigger(0)
	else
		setp(pad, "Visible", show)
		if show then
			setp(pad, "Size", O(d, d))
			setp(pad, "Position", S(px, py))
			setp(pad, "Active", TB.moving)
			setp(pad, "BackgroundColor3", colC)
			setp(pad, "BackgroundTransparency", fillA)
			if TB.padStroke then
				setp(TB.padStroke, "Color", colC)
				setp(TB.padStroke, "Thickness", thick)
			end
			if TB.padLbl then
				setp(TB.padLbl, "Text", tag)
				setp(TB.padLbl, "TextColor3", colC)
			end
		end
	end
	if TB.moving then TB.paintBar() end
end

function TB.setMoving(state)
	local nextState = state and true or false
	if TB.moving == nextState then return end
	TB.moving = nextState
	if TB.moving then TB.release() end
	if TB.bar then
		if TB.moving and IRTERCore and IRTERCore.tbTopGui and IRTERCore.tbTopGui.Parent then
			TB.bar.Parent = IRTERCore.tbTopGui
		elseif TB.ctx and TB.ctx.og and TB.ctx.og.Parent then
			TB.bar.Parent = TB.ctx.og
		end
		TB.bar.ZIndex = 20
		TB.bar.Visible = TB.moving
	end
	if TB.ctx and TB.ctx.menu then TB.ctx.menu(not TB.moving) end
	if not TB.moving then
		TB.saveCurrentSlot()
		saveSoon()
	end
	TB.drawPad()
	TB.updateHoldBtn()
	TB.updateStatus(true)
end

function TB.validModel(mdl)
	if not (mdl and mdl:IsDescendantOf(Workspace) and RIG.alive(mdl)) then return false end
	if AIMCFG.TbSkipShield and mdl:FindFirstChildOfClass("ForceField") ~= nil then return false end
	return true
end

function TB.modelAllowed(ctx, mdl)
	if ctx.isAllowedTarget then return ctx.isAllowedTarget(mdl) == true end
	return ctx.getTargetPart(mdl) ~= nil
end

function TB.detectTarget()
	local ctx = TB.ctx
	local cam = Workspace.CurrentCamera
	if not (ctx and cam and ctx.SP and ctx.SP.aim) then
		TB.detectCached = nil
		return nil
	end
	local aimMdl = ctx.getAimTarget and ctx.getAimTarget() or nil
	local lockedMdl = ctx.getLockedModel and ctx.getLockedModel() or nil
	-- Aim-specific filters apply only while Aim itself is enabled; Triggerbot remains standalone otherwise.
	local onlyAim = AIMCFG.Enabled and AIMCFG.TbOnlyAim
	local onlyLocked = AIMCFG.Enabled and AIMCFG.TbOnlyLocked
	local tick = os.clock()
	-- Detection includes multi-pass raycasts and a model/part fallback scan; keep the requested 25 Hz cap.
	if tick < (TB.detectNextAt or 0) then
		local cached = TB.detectCached
		-- Cached hits get only the immediate alive/shield guard here. Full whitelist, rig/part,
		-- team and visibility checks run on the next scheduled scan, not every render frame.
		if cached and TB.validModel(cached)
			and (not onlyAim or cached == aimMdl)
			and (not onlyLocked or cached == lockedMdl) then
			return cached
		end
		return nil
	end
	TB.detectNextAt = tick + 1 / 25
	local function finish(mdl)
		TB.detectCached = mdl
		return mdl
	end
	if onlyAim and aimMdl == nil then return finish(nil) end
	if onlyLocked and lockedMdl == nil then return finish(nil) end

	local maxDist = (AIMCFG.TbMaxDist and AIMCFG.TbMaxDist > 0) and math.min(AIMCFG.TbMaxDist, AIMCFG.MaxDistance) or AIMCFG.MaxDistance
	local ray = cam:ViewportPointToRay(ctx.SP.aim.X, ctx.SP.aim.Y)
	local dir = ray.Direction.Unit
	local origin = ray.Origin
	local rem = maxDist

	-- Многопроходный Raycast (до 8 шагов): пропускаем полупрозрачные/неколлизионные поверхности,
	-- аксессуары, 3D-круги IRTERCore и мёртвые тела; учитывает фильтр зон TbHitbox и WallCheck.
	local rp = TB.rayParams
	if not rp then
		rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.IgnoreWater = true
		TB.rayParams = rp
	end
	local ignore = LP.Character and {LP.Character} or {}
	if IRTERCore and IRTERCore.worldPart then table.insert(ignore, IRTERCore.worldPart) end
	if IRTERCore and IRTERCore.tbWorldPart then table.insert(ignore, IRTERCore.tbWorldPart) end
	rp.FilterDescendantsInstances = ignore

	for _ = 1, 12 do
		if rem <= 1 then break end
		local hit = Workspace:Raycast(origin, dir * rem, rp)
		if not hit or not hit.Instance then break end
		local inst = hit.Instance
		local mdl = ctx.humModel(inst)
		if mdl then
			local allowedMdl = TB.modelAllowed(ctx, mdl)
			local aimOk = (not onlyAim) or (mdl == aimMdl)
			local lockOk = (not onlyLocked) or (mdl == lockedMdl)
			local shieldOk = not AIMCFG.TbSkipShield or mdl:FindFirstChildOfClass("ForceField") == nil
			if allowedMdl and aimOk and lockOk and shieldOk then
				if TB.partAllowed(inst) then
					return finish(mdl)
				else
					-- Попали в нецелевую часть (например, руку при TbHitbox = Head) — пропускаем её и проверяем дальше
					table.insert(ignore, inst)
					rp.FilterDescendantsInstances = ignore
					rem -= (hit.Position - origin).Magnitude + 0.05
					origin = hit.Position + dir * 0.05
				end
			elseif not RIG.alive(mdl) then
				table.insert(ignore, mdl)
				rp.FilterDescendantsInstances = ignore
				rem -= (hit.Position - origin).Magnitude + 0.05
				origin = hit.Position + dir * 0.05
			else
				break
			end
		else
			local isBase = inst:IsA("BasePart")
			local isGhost = (not AIMCFG.WallCheck)
				or (isBase and inst.CanQuery == false)
				or (isBase and not inst.CanCollide and inst.Transparency >= 0.45)
				or (isBase and inst.Transparency >= 0.92)
				or (isBase and not inst.CanCollide and (inst:FindFirstAncestorOfClass("Accessory") ~= nil or inst:FindFirstAncestorOfClass("Tool") ~= nil))
			if isGhost then
				table.insert(ignore, inst)
				rp.FilterDescendantsInstances = ignore
				rem -= (hit.Position - origin).Magnitude + 0.05
				origin = hit.Position + dir * 0.05
			else
				break
			end
		end
	end

	-- Допуск вокруг прицела: проверяем разрешённые зоны тела (TbHitbox) + кастомные риги + опциональное упреждение (TbLeadCheck)
	local rad = AIMCFG.TbRadius
	if rad > 0 then
		local found, bestD2 = nil, rad * rad
		local camPos = cam.CFrame.Position
		local maxDist2 = maxDist * maxDist
		local aimX, aimY = ctx.SP.aim.X, ctx.SP.aim.Y
		local seenParts = {}
		local resolveTargetPart = ctx.resolveTargetPart or ctx.getTargetPart
		local scanModel, scanPart
		local function checkPos(worldPos)
			local sp, vis = cam:WorldToViewportPoint(worldPos)
			if not vis then return end
			local dx, dy = sp.X - aimX, sp.Y - aimY
			local screenD2 = dx * dx + dy * dy
			if screenD2 <= bestD2 and ((not AIMCFG.WallCheck) or ctx.isVisible(scanModel, scanPart)) then
				bestD2, found = screenD2, scanModel
			end
		end
		local function checkPart(part)
			if not (part and part:IsA("BasePart") and part:IsDescendantOf(Workspace)) or seenParts[part] then return end
			seenParts[part] = true
			if not TB.partAllowed(part) then return end
			scanPart = part
			checkPos(part.Position)
			if AIMCFG.TbLeadCheck and ctx.getAimLead then
				local okL, lpPos = pcall(ctx.getAimLead, part)
				if okL and typeof(lpPos) == "Vector3" then checkPos(lpPos) end
			end
		end
		ctx.eachTarget(function(mdl)
			-- eachTarget(TargetTrigger) has already applied player/NPC, team, friend, name and rig-shape filters.
			-- Keep alive/shield checks here, but don't repeat that full policy traversal for this same candidate.
			table.clear(seenParts)
			if not TB.validModel(mdl) then return end
			if onlyAim and mdl ~= aimMdl then return end
			if onlyLocked and mdl ~= lockedMdl then return end
			scanModel = mdl
			local mainPart = resolveTargetPart(mdl)
			if not (mainPart and mainPart:IsDescendantOf(Workspace)) then return end
			local mainOffset = mainPart.Position - camPos
			if mainOffset:Dot(mainOffset) > maxDist2 then return end
			checkPart(mainPart)
			checkPart(RIG.head(mdl))
			checkPart(RIG.body(mdl))
			checkPart(RIG.root(mdl))
			for _, pname in ipairs(TB.BODY_PARTS) do
				local bp = RIG.part(mdl, pname)
				if bp then checkPart(bp) end
			end
		end)
		if found then return finish(found) end
	end
	return finish(nil)
end

function TB.step(now, lpAliveOverride)
	local cam = Workspace.CurrentCamera
	if cam then
		local f = tonumber(cam.FieldOfView) or 70
		if f >= (TB.baseFov or 70) - 2 and f <= 120 then
			TB.baseFov = (TB.baseFov or 70) + (f - (TB.baseFov or 70)) * 0.05
		end
	end
	TB.updateHoldBtn()
	TB.drawPad()
	TB.updateStatus(false)
	local ctx = TB.ctx
	local lpAlive = lpAliveOverride
	if lpAlive == nil then lpAlive = LP.Character ~= nil and RIG.alive(LP.Character) end
	local character = LP.Character
	local hasTool = (not AIMCFG.TbNeedTool) or (character ~= nil and character:FindFirstChildOfClass("Tool") ~= nil)
	local typing = false
	do
		local okF, box = pcall(UIS.GetFocusedTextBox, UIS)
		if okF and box ~= nil then typing = true end
	end
	if not (ctx and AIMCFG.TbEnabled and alive and lpAlive and hasTool) or typing or TB.moving or (ctx.isEditing and ctx.isEditing()) then
		TB.detectNextAt, TB.detectCached = 0, nil
		TB.seenAt, TB.lostAt, TB.lastTarget, TB.locked, TB.pausedReason, TB.burstLeft = nil, nil, nil, false, nil, 0
		if TB.pressing then TB.release(now) end
		return
	end
	-- Гейты Pro: перезарядка, Hold-to-trigger, ADS
	local pause = nil
	if TB.isReloading() then
		pause = "перезарядка"
	elseif AIMCFG.TbHoldGate and not TB.isHoldActive() then
		pause = "ожидание HOLD"
	elseif AIMCFG.TbOnlyAds and not TB.isAdsActive() then
		pause = "ожидание ADS"
	end
	TB.pausedReason = pause
	if pause then
		TB.detectNextAt, TB.detectCached = 0, nil
		TB.seenAt, TB.lostAt, TB.lastTarget, TB.locked, TB.burstLeft = nil, nil, nil, false, 0
		if TB.pressing then TB.release(now) end
		return
	end

	local target = TB.detectTarget()
	local cx, cy = TB.getPadCenter()
	if target ~= nil then
		TB.lastTarget = target
		TB.lostAt = nil
		TB.lastHitAt = now
		TB.locked = true
		if TB.seenAt == nil then
			TB.seenAt = now
			local j = AIMCFG.TbJitter or 0
			TB.curDelay = math.max(0, AIMCFG.TbDelay + (j > 0 and ((math.random() * 2 - 1) * j) or 0))
		end
		local ready = (now - TB.seenAt) >= (TB.curDelay or AIMCFG.TbDelay)
		local holdLen = TB.curHold or AIMCFG.TbHold
		if AIMCFG.TbMode == "Hold" then
			if TB.pressing then
				-- Защита камеры на телефоне: если виртуальный Touch пошёл в пустой 3D-экран (не на кнопку),
				-- не держим его зажатым бесконечно, иначе CameraModule заблокирует вращение экрана пальцем.
				if TB.touchOnWorld and UIS.TouchEnabled and (now - TB.pressedAt) >= 0.025 then
					TB.release(now)
					TB.cooldownUntil = now + math.max(0.06, AIMCFG.TbCooldown or 0)
				end
			elseif ready and now >= (TB.cooldownUntil or 0) then
				TB.press(cx, cy, now)
			end
		elseif AIMCFG.TbMode == "Burst" then
			if TB.pressing then
				local maxLen = (TB.touchOnWorld and UIS.TouchEnabled) and math.min(holdLen, 0.025) or holdLen
				if (now - TB.pressedAt) >= maxLen then
					TB.release(now)
					if TB.burstLeft > 0 then
						TB.burstNextAt = now + AIMCFG.TbBurstGap
					else
						TB.cooldownUntil = now + math.max(AIMCFG.TbCooldown or 0, AIMCFG.TbBurstGap)
					end
				end
			elseif TB.burstLeft > 0 then
				if now >= (TB.burstNextAt or 0) then
					TB.burstLeft -= 1
					TB.press(cx, cy, now)
				end
			elseif ready and now >= (TB.cooldownUntil or 0) then
				TB.burstLeft = math.max(1, (AIMCFG.TbBurstCount or 3)) - 1
				TB.press(cx, cy, now)
			end
		else -- Tap
			local gap = math.max(0.03, AIMCFG.TbDelay, AIMCFG.TbCooldown or 0)
			if TB.pressing then
				local maxLen = (TB.touchOnWorld and UIS.TouchEnabled) and math.min(holdLen, 0.025) or holdLen
				if (now - TB.pressedAt) >= maxLen then
					TB.release(now)
					TB.cooldownUntil = now + (AIMCFG.TbCooldown or 0)
				end
			elseif ready and now >= (TB.cooldownUntil or 0) and (now - TB.releasedAt) >= gap then
				TB.press(cx, cy, now)
			end
		end
	else
		local targetGone = not (TB.lastTarget and TB.lastTarget:IsDescendantOf(Workspace) and RIG.alive(TB.lastTarget))
		if TB.lostAt == nil then TB.lostAt = now end
		-- Мгновенная остановка огня при смерти или выходе цели из прицела/поля зрения (TB.GRACE_HOLD = 0).
		if not targetGone then
			if TB.pressing and AIMCFG.TbMode == "Hold" and TB.GRACE_HOLD > 0 and (now - TB.lostAt) < TB.GRACE_HOLD then
				return
			end
			if not TB.pressing and TB.seenAt ~= nil and (now - TB.lostAt) < TB.GRACE_DELAY then
				return
			end
		end
		TB.seenAt, TB.lostAt, TB.locked, TB.burstLeft = nil, nil, false, 0
		if TB.pressing then
			-- Цель убита, пропала или вышла из поля зрения -> прекращаем стрельбу МГНОВЕННО (0 мс) во всех режимах!
			if targetGone or AIMCFG.TbMode == "Hold" or target == nil then
				TB.release(now)
			end
		end
		TB.lastTarget = nil
	end
	-- Страховка от залипания выстрела (watchdog)
	if TB.pressing then
		if AIMCFG.TbMode ~= "Hold" and (now - TB.pressedAt) >= ((TB.curHold or AIMCFG.TbHold) + 0.15) then
			TB.release(now)
		elseif (now - (TB.lastHitAt or TB.pressedAt)) >= 0.25 then
			TB.release(now)
		end
	end
end

function TB.init(ctx)
	TB.stop()
	TB.ctx = ctx
	local og = ctx.og
	local pad = new("Frame", {
		Name = "EnkaisyTriggerPad", Size = O(AIMCFG.TbPadSize, AIMCFG.TbPadSize),
		AnchorPoint = V2(0.5, 0.5), Position = S(AIMCFG.TbPadX, AIMCFG.TbPadY),
		BackgroundColor3 = Color3.fromRGB(255, 195, 65), BackgroundTransparency = 0.84,
		Visible = false, Active = false, Selectable = false, ZIndex = 4,
	}, og)
	new("UICorner", {CornerRadius = UDim.new(1, 0)}, pad)
	TB.padStroke = stroke(pad, Color3.fromRGB(255, 195, 65), 0.1, 2)
	TB.padLbl = new("TextLabel", {
		Size = S(1, 1), BackgroundTransparency = 1, Text = "TB",
		TextColor3 = Color3.fromRGB(255, 195, 65), FontFace = GB, TextSize = 11, Active = false,
	}, pad)
	TB.pad = pad

	-- Защита от залипания огня при респавне и потере фокуса окна
	table.insert(TB.conns, LP.CharacterRemoving:Connect(function()
		TB.seenAt, TB.lostAt, TB.lastTarget, TB.locked, TB.burstLeft = nil, nil, nil, false, 0
		TB.release()
	end))
	pcall(function()
		table.insert(TB.conns, UIS.WindowFocusReleased:Connect(function()
			TB.seenAt, TB.lostAt, TB.lastTarget, TB.locked, TB.burstLeft, TB.holdDown = nil, nil, nil, false, 0, false
			TB.release()
		end))
	end)

	-- Перетаскивание круга пальцем/мышью по дельте (не прыгает из-за GuiInset на Android/iOS)
	local dragAct, startPos, startX, startY
	local function onMove(i)
		if not (TB.moving and dragAct and move(i) and (i == dragAct or i.UserInputType == UT.MouseMovement)) then return end
		local parentGui = (pad.Parent and pad.Parent:IsA("ScreenGui")) and pad.Parent or og
		local vp = parentGui.AbsoluteSize
		if vp.X > 1 and vp.Y > 1 then
			local d = i.Position - startPos
			AIMCFG.TbPadX = math.clamp(startX + d.X / vp.X, 0.03, 0.97)
			AIMCFG.TbPadY = math.clamp(startY + d.Y / vp.Y, 0.03, 0.97)
			TB.drawPad()
		end
	end
	local function onEnd(i)
		if dragAct and (i == dragAct or i.UserInputType == UT.MouseButton1) then
			dragAct = nil
			dragMoves[onMove], dragEnds[onEnd] = nil, nil
			TB.saveCurrentSlot()
			saveSoon()
		end
	end
	TB.dragMoveFn, TB.dragEndFn = onMove, onEnd
	table.insert(TB.conns, pad.InputBegan:Connect(function(i)
		if not (TB.moving and press(i)) then return end
		dragAct, startPos, startX, startY = i, i.Position, AIMCFG.TbPadX, AIMCFG.TbPadY
		dragMoves[onMove], dragEnds[onEnd] = true, true
	end))

	-- Плавающая панель в режиме настройки положения и размера круга
	local bar = new("Frame", {
		Name = "EnkaisyTriggerBar", Size = O(304, 72), AnchorPoint = V2(0.5, 0),
		Position = U(0.5, 0, 0, 14), BackgroundColor3 = C.Win, BackgroundTransparency = 0.06,
		Visible = false, Active = true, ZIndex = 12,
	}, og)
	rr(bar, 14) stroke(bar, C.Line, 0, 1)
	TB.barLabel = new("TextLabel", {
		Size = U(1, -16, 0, 20), Position = O(8, 6), BackgroundTransparency = 1,
		Text = "Круг триггербота", TextColor3 = C.W, FontFace = GB, TextSize = 11, Active = false,
	}, bar)
	local btnRow = row(bar, 32, 6, 1)
	btnRow.Position, btnRow.Size = O(8, 32), U(1, -16, 0, 32)
	local bMinus = button(btnRow, "− размер", {Size = U(0.32, -4, 1, 0), TextSize = 11, LayoutOrder = 1})
	local bPlus = button(btnRow, "+ размер", {Size = U(0.32, -4, 1, 0), TextSize = 11, LayoutOrder = 2})
	local bDone = button(btnRow, "Готово", {Size = U(0.36, -4, 1, 0), TextSize = 11, LayoutOrder = 3}, {primary = true})
	table.insert(TB.conns, bMinus.Activated:Connect(function()
		AIMCFG.TbPadSize = math.clamp(AIMCFG.TbPadSize - 8, 24, 220)
		TB.saveCurrentSlot()
		TB.drawPad()
		if TB.refreshUI then TB.refreshUI() end
		saveSoon()
	end))
	table.insert(TB.conns, bPlus.Activated:Connect(function()
		AIMCFG.TbPadSize = math.clamp(AIMCFG.TbPadSize + 8, 24, 220)
		TB.saveCurrentSlot()
		TB.drawPad()
		if TB.refreshUI then TB.refreshUI() end
		saveSoon()
	end))
	table.insert(TB.conns, bDone.Activated:Connect(function() TB.setMoving(false) end))
	TB.bar = bar
	if IRTERCore and IRTERCore.BindTrigger then
		pcall(function() IRTERCore:BindTrigger(pad, TB.padStroke, TB.padLbl, ctx.playerGui) end)
	end
	TB.drawPad()
	TB.updateHoldBtn()
	TB.updateStatus(true)
end

function TB.stop()
	TB.release()
	TB.moving = false
	TB.seenAt, TB.lostAt, TB.lastTarget, TB.locked = nil, nil, nil, false
	TB.heldBtn, TB.heldGuiMode, TB.heldInput, TB.activeChannel, TB.mouseSub, TB.hybridSub, TB.uiComboSub = nil, nil, nil, nil, nil, nil, nil
	TB.touchOnWorld, TB.touchDownPos = false, nil
	TB.burstLeft, TB.burstNextAt, TB.cooldownUntil, TB.flashUntil, TB.pausedReason, TB.holdDown = 0, 0, 0, 0, nil, false
	table.clear(TB.shotTimes)
	if IRTERCore and IRTERCore.UnbindTrigger then
		pcall(function() IRTERCore:UnbindTrigger() end)
	end
	if TB.dragMoveFn then dragMoves[TB.dragMoveFn] = nil end
	if TB.dragEndFn then dragEnds[TB.dragEndFn] = nil end
	if TB.holdDragMove then dragMoves[TB.holdDragMove] = nil end
	if TB.holdDragEnd then dragEnds[TB.holdDragEnd] = nil end
	for _, c in TB.conns do pcall(function() c:Disconnect() end) end
	table.clear(TB.conns)
	if TB.pad and TB.pad.Parent then TB.pad:Destroy() end
	if TB.bar and TB.bar.Parent then TB.bar:Destroy() end
	if TB.holdBtn and TB.holdBtn.Parent then TB.holdBtn:Destroy() end
	TB.pad, TB.padStroke, TB.padLbl, TB.bar, TB.barLabel = nil, nil, nil, nil, nil
	TB.holdBtn, TB.holdStroke, TB.holdLbl, TB.holdDragMove, TB.holdDragEnd = nil, nil, nil, nil, nil
	TB.ctx = nil
end

-- ===== v4.7.32-33 Keybinds: настраиваемая плавающая панель быстрого включения + горячие клавиши =====
KB = {conns = {}, rowConns = {}, rows = {}, listening = nil, editing = false}
GLB.KB = KB

KB.ITEMS = {
	{
		id = "Aim", label = "Aim",
		get = function() return AIMCFG.Enabled end,
		toggle = function()
			AIMCFG.Enabled = not AIMCFG.Enabled
			if GLB.aimRefresh then GLB.aimRefresh() end
			KB.refresh()
			saveSoon()
		end,
	},
	{
		id = "Trigger", label = "Trigger",
		get = function() return AIMCFG.TbEnabled end,
		toggle = function()
			AIMCFG.TbEnabled = not AIMCFG.TbEnabled
			if not AIMCFG.TbEnabled then TB.release() end
			if TB.refreshUI then TB.refreshUI() else TB.drawPad() end
			KB.refresh()
			saveSoon()
		end,
	},
	{
		id = "ESP", label = "ESP",
		get = function() return CFG.On end,
		toggle = function()
			CFG.On = not CFG.On
			if GLB.espRefresh then GLB.espRefresh() end
			KB.refresh()
			saveSoon()
		end,
	},
	{
		id = "RCS", label = "RCS",
		get = function() return AIMCFG.Rcs end,
		toggle = function()
			AIMCFG.Rcs = not AIMCFG.Rcs
			if GLB.aimRefresh then GLB.aimRefresh() end
			KB.refresh()
			saveSoon()
		end,
	},
	{
		id = "InstantAim", label = "Instant Aim",
		get = function() return AIMCFG.InstantAim end,
		toggle = function()
			AIMCFG.InstantAim = not AIMCFG.InstantAim
			if GLB.aimRefresh then GLB.aimRefresh() end
			KB.refresh()
			saveSoon()
		end,
	},
	{
		id = "TargetLock", label = "Target Lock",
		get = function() return AIMCFG.TargetLock end,
		toggle = function()
			AIMCFG.TargetLock = not AIMCFG.TargetLock
			if GLB.aimRefresh then GLB.aimRefresh() end
			KB.refresh()
			saveSoon()
		end,
	},
	{
		id = "FOV", label = "FOV Circle",
		get = function() return AIMCFG.ShowFOV end,
		toggle = function()
			AIMCFG.ShowFOV = not AIMCFG.ShowFOV
			if GLB.aimRefresh then GLB.aimRefresh() end
			KB.refresh()
			saveSoon()
		end,
	},
	{
		id = "Hitbox", label = "Hitbox",
		get = function() return AIMCFG.Hitbox end,
		toggle = function()
			AIMCFG.Hitbox = not AIMCFG.Hitbox
			if GLB.aimRefresh then GLB.aimRefresh() end
			KB.refresh()
			saveSoon()
		end,
	},
	{
		id = "HeadHB", label = "Head Hitbox",
		get = function() return AIMCFG.HeadHitbox end,
		toggle = function()
			AIMCFG.HeadHitbox = not AIMCFG.HeadHitbox
			if GLB.aimRefresh then GLB.aimRefresh() end
			KB.refresh()
			saveSoon()
		end,
	},
	{
		id = "HitboxESP", label = "Hitbox ESP",
		get = function() return AIMCFG.HitboxShow end,
		toggle = function()
			AIMCFG.HitboxShow = not AIMCFG.HitboxShow
			if GLB.aimRefresh then GLB.aimRefresh() end
			KB.refresh()
			saveSoon()
		end,
	},
	{
		id = "Tracers", label = "Tracers",
		get = function() return CFG.Tracers end,
		toggle = function()
			CFG.Tracers = not CFG.Tracers
			if GLB.espRefresh then GLB.espRefresh() end
			KB.refresh()
			saveSoon()
		end,
	},
	{
		id = "Skeleton", label = "Skeleton",
		get = function() return CFG.Skeleton end,
		toggle = function()
			CFG.Skeleton = not CFG.Skeleton
			if GLB.espRefresh then GLB.espRefresh() end
			KB.refresh()
			saveSoon()
		end,
	},
	{
		id = "CircleMode", label = "Circle Mode",
		get = function()
			local core = _G.IRTERCore
			return core ~= nil and core:GetMode() ~= "TopOverlay"
		end,
		badge = function()
			local m = _G.IRTERCore and _G.IRTERCore:GetMode() or "TopOverlay"
			return m == "InWorld3D" and "3D" or m == "InGameUI" and "UI" or "TOP"
		end,
		toggle = function()
			local core = _G.IRTERCore
			if core then core:CycleMode() end
			KB.refresh()
			saveSoon()
		end,
	},
	{
		id = "TbCircleMode", label = "Trigger Layer",
		get = function()
			local core = _G.IRTERCore
			return core ~= nil and core:GetTriggerMode() ~= "TopOverlay"
		end,
		badge = function()
			local m = _G.IRTERCore and _G.IRTERCore:GetTriggerMode() or "TopOverlay"
			return m == "InWorld3D" and "3D" or m == "InGameUI" and "UI" or "TOP"
		end,
		toggle = function()
			local core = _G.IRTERCore
			if core then core:CycleTriggerMode() end
			KB.refresh()
			saveSoon()
		end,
	},
}

KB.BY_ID = {}
for _, it in ipairs(KB.ITEMS) do KB.BY_ID[it.id] = it end

function KB.has(id)
	if type(UICFG.KbItems) ~= "table" then return false end
	return table.find(UICFG.KbItems, id) ~= nil
end

function KB.add(id)
	if not KB.BY_ID[id] then return false end
	if type(UICFG.KbItems) ~= "table" then UICFG.KbItems = {} end
	if table.find(UICFG.KbItems, id) then return false end
	table.insert(UICFG.KbItems, id)
	KB.rebuildRows()
	KB.refresh()
	saveSoon()
	return true
end

function KB.remove(id)
	if type(UICFG.KbItems) ~= "table" then return false end
	local idx = table.find(UICFG.KbItems, id)
	if not idx then return false end
	table.remove(UICFG.KbItems, idx)
	KB.rebuildRows()
	KB.refresh()
	saveSoon()
	return true
end

function KB.toggleInMenu(id)
	if KB.has(id) then KB.remove(id) else KB.add(id) end
end

function KB.getKey(id)
	if type(UICFG.KbKeys) ~= "table" then return "" end
	local k = UICFG.KbKeys[id]
	return type(k) == "string" and k or ""
end

function KB.setKey(id, name)
	if type(UICFG.KbKeys) ~= "table" then UICFG.KbKeys = {} end
	if type(name) == "string" and name ~= "" then
		UICFG.KbKeys[id] = name
	else
		UICFG.KbKeys[id] = nil
	end
end

-- Надёжное нажатие на телефоне и ПК: реагирует и на касание (с допуском 24 px), и на Activated, без двойного срабатывания
function KB.bindTap(btn, connList, fn)
	local downInput, downPos, lastFire = nil, nil, 0
	local function fire()
		local now = os.clock()
		if now - lastFire < 0.12 then return end
		lastFire = now
		GLB.TWEEN.pulse(btn, 0.94, GLB.TWEEN.pop)
		fn()
	end
	table.insert(connList, btn.InputBegan:Connect(function(i)
		if press(i) then downInput, downPos = i, i.Position end
	end))
	table.insert(connList, btn.InputEnded:Connect(function(i)
		if downInput and (i == downInput or i.UserInputType == UT.MouseButton1) then
			local okDist = (not downPos) or ((i.Position - downPos).Magnitude < 24)
			downInput, downPos = nil, nil
			if okDist then fire() end
		end
	end))
	table.insert(connList, btn.Activated:Connect(fire))
end

function KB.clearRows()
	for _, c in ipairs(KB.rowConns) do pcall(function() c:Disconnect() end) end
	table.clear(KB.rowConns)
	table.clear(KB.rows)
	if KB.body and KB.body.Parent then
		for _, ch in ipairs(KB.body:GetChildren()) do
			if not ch:IsA("UIListLayout") then ch:Destroy() end
		end
	end
end

function KB.rebuildRows()
	KB.clearRows()
	local body = KB.body
	if not (body and body.Parent) then return end
	-- A rebuilt list can be shorter than its previous CanvasSize. Resetting avoids a blank
	-- scrolled-to-bottom view after removing items or switching between edit/normal mode.
	setp(body, "CanvasPosition", V2(0, 0))
	local list = {}
	if KB.editing then
		for _, it in ipairs(KB.ITEMS) do table.insert(list, it) end
	else
		for _, id in ipairs(UICFG.KbItems or {}) do
			if KB.BY_ID[id] then table.insert(list, KB.BY_ID[id]) end
		end
	end

	if #list == 0 then
		local emptyBtn = new("TextButton", {
			Size = U(1, 0, 0, 28), BackgroundColor3 = C.Card, Text = "Пусто — нажми + добавить",
			TextColor3 = C.Mut, FontFace = GM, TextSize = 10, AutoButtonColor = false,
			Active = true, ZIndex = 12, LayoutOrder = 1,
		}, body)
		rr(emptyBtn, 10)
		stroke(emptyBtn, C.Line, 0.45, 1)
		KB.bindTap(emptyBtn, KB.rowConns, function()
			KB.editing = true
			KB.rebuildRows()
			KB.refresh()
		end)
		KB.rowCount = 1
		return
	end

	for idx, item in ipairs(list) do
		local b = new("TextButton", {
			Size = U(1, 0, 0, 28), BackgroundColor3 = C.Card, Text = "",
			AutoButtonColor = false, Active = true, ZIndex = 12, LayoutOrder = idx,
		}, body)
		rr(b, 10)
		local stObj = stroke(b, C.Line, 0.45, 1)
		local dot = new("Frame", {
			Size = O(7, 7), Position = O(9, 11), BackgroundColor3 = C.Mut, Active = false, ZIndex = 13,
		}, b)
		round(dot, 4)
		local lbl = new("TextLabel", {
			Size = U(0.58, -14, 1, 0), Position = O(22, 0), BackgroundTransparency = 1,
			Text = item.label, TextColor3 = C.Mut, FontFace = GM, TextSize = 11,
			TextXAlignment = XL, Active = false, ZIndex = 13,
		}, b)
		local st = new("TextLabel", {
			Size = U(0.42, -8, 1, 0), Position = U(0.58, 0, 0, 0), BackgroundTransparency = 1,
			Text = "OFF", TextColor3 = C.Mut, FontFace = GB, TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Right, Active = false, ZIndex = 13,
		}, b)
		KB.rows[item.id] = {btn = b, dot = dot, lbl = lbl, state = st, stroke = stObj}
		if KB.editing then
			KB.bindTap(b, KB.rowConns, function()
				GLB.TWEEN.pulse(b, 0.95, GLB.TWEEN.pop)
				KB.toggleInMenu(item.id)
			end)
		else
			KB.bindTap(b, KB.rowConns, function()
				GLB.TWEEN.pulse(b, 0.95, GLB.TWEEN.pop)
				item.toggle()
				if UIPlus and UIPlus.paintStatus then UIPlus.paintStatus() end
			end)
		end
	end
	KB.rowCount = #list
end

function KB.refresh()
	if KB.refreshSettings then KB.refreshSettings() end
	local box = KB.panel
	if not (box and box.Parent) then return end
	local wantVis = UICFG.KbShow == true
	local wasVis = box.Visible
	setp(box, "Visible", wantVis)
	if wantVis and not wasVis and CFG.Anim then
		GLB.TWEEN.pulse(box, 0.93, GLB.TWEEN.pop)
	end
	setp(box, "Position", S(UICFG.KbX, UICFG.KbY))
	setp(box, "BackgroundColor3", C.Win)
	if KB.boxStroke then setp(KB.boxStroke, "Color", KB.resizing and C.Acc or C.Line) end
	local kbScale = math.clamp(tonumber(UICFG.KbScale) or 1, 0.65, 1.6)
	if KB.scale and not GLB.isPulsing(box) then setp(KB.scale, "Scale", (UICFG.UIScale or 1) * kbScale) end
	local collapsed = UICFG.KbCollapsed == true
	local w = math.clamp(math.floor((tonumber(UICFG.KbW) or 176) + 0.5), 130, 340)
	local nRows = math.max(1, KB.rowCount or 1)
	local contentH = nRows * 32 - 4 + 10
	local customH = tonumber(UICFG.KbH) or 0
	local bodyH = customH >= 60 and math.clamp(math.floor(customH + 0.5), 60, 460) or math.min(240, contentH)
	local totalH = collapsed and 30 or (36 + bodyH + 6)
	local targetSz = O(w, totalH)
	if KB.resizing or not CFG.Anim then
		setp(box, "Size", targetSz)
	elseif box.Size ~= targetSz then
		tween(box, GLB.TWEEN.smooth, {Size = targetSz})
	end
	if KB.body then
		setp(KB.body, "Visible", not collapsed)
		setp(KB.body, "Size", U(1, -12, 0, bodyH))
		setp(KB.body, "CanvasSize", O(0, contentH))
	end
	if KB.grip then
		setp(KB.grip, "Visible", not collapsed)
	end
	if KB.gripDots then
		local dotCol = KB.resizing and C.Acc or C.Mut
		local dotTr = KB.resizing and 0 or 0.25
		for _, f in ipairs(KB.gripDots) do
			if f and f.Parent then
				setp(f, "BackgroundColor3", dotCol)
				setp(f, "BackgroundTransparency", dotTr)
			end
		end
	end
	if KB.minBtn then
		setp(KB.minBtn, "Text", collapsed and "+" or "−")
		setp(KB.minBtn, "TextColor3", C.Mut)
	end
	if KB.editBtn then
		setp(KB.editBtn, "Text", KB.editing and "✓" or "+")
		setp(KB.editBtn, "TextColor3", KB.editing and C.Acc or C.Mut)
	end
	if KB.hdrLbl then
		local title = KB.resizing and (w .. " × " .. bodyH) or (KB.editing and "KEYBINDS · EDIT" or "KEYBINDS")
		setp(KB.hdrLbl, "Text", title)
		setp(KB.hdrLbl, "TextColor3", KB.resizing and C.Acc or C.W)
	end
	if KB.hdrDot then setp(KB.hdrDot, "BackgroundColor3", C.Acc) end

	for _, item in ipairs(KB.ITEMS) do
		local r = KB.rows[item.id]
		if r and r.btn and r.btn.Parent then
			if KB.editing then
				local added = KB.has(item.id)
				local animRow = r._prevEdit ~= nil and r._prevEdit ~= added
				r._prevEdit, r._prevOn = added, nil
				put(r.btn, {BackgroundColor3 = added and C.Sel or C.Card}, animRow)
				put(r.dot, {BackgroundColor3 = added and C.Acc or C.Mut}, animRow)
				put(r.lbl, {TextColor3 = added and C.W or C.Mut}, animRow)
				setp(r.state, "Text", added and "✓ Убрать" or "+ Добавить")
				put(r.state, {TextColor3 = added and C.On or C.Mut}, animRow)
				if r.stroke then put(r.stroke, {Color = added and C.Acc or C.Line}, animRow) end
			else
				local onNow = item.get() == true
				local animRow = r._prevOn ~= nil and r._prevOn ~= onNow
				r._prevOn, r._prevEdit = onNow, nil
				local kname = KB.getKey(item.id)
				local stateTxt = item.badge and item.badge() or (onNow and "ON" or "OFF")
				local badge = (kname ~= "" and ("[" .. kname .. "] ") or "") .. stateTxt
				put(r.btn, {BackgroundColor3 = onNow and C.Sel or C.Card}, animRow)
				put(r.dot, {BackgroundColor3 = onNow and C.On or C.Mut}, animRow)
				put(r.lbl, {TextColor3 = onNow and C.W or C.Mut}, animRow)
				setp(r.state, "Text", badge)
				put(r.state, {TextColor3 = onNow and C.On or C.Mut}, animRow)
				if r.stroke then put(r.stroke, {Color = onNow and C.On or C.Line}, animRow) end
			end
		end
	end
end

function KB.init(og)
	KB.stop()
	-- Отдельный верхний ScreenGui (DisplayOrder = 101), чтобы панель KEYBINDS всегда нажималась поверх игры и меню
	local kbgui = new("ScreenGui", {
		Name = "EnkaisyKeybindsGui", ResetOnSpawn = false, DisplayOrder = 101,
		IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, LP:WaitForChild("PlayerGui"))
	pcall(function() kbgui.ScreenInsets = Enum.ScreenInsets.None end)
	KB.gui = kbgui

	local box = new("Frame", {
		Name = "EnkaisyKeybinds", Size = O(UICFG.KbW or 176, 168), Position = S(UICFG.KbX, UICFG.KbY),
		BackgroundColor3 = C.Win, BackgroundTransparency = 0.08, Visible = UICFG.KbShow == true,
		ClipsDescendants = true, Active = true, ZIndex = 10,
	}, kbgui)
	rr(box, 14)
	KB.boxStroke = stroke(box, C.Line, 0.25, 1)
	KB.scale = new("UIScale", {Scale = (UICFG.UIScale or 1) * (UICFG.KbScale or 1)}, box)
	KB.panel = box

	local hdr = new("Frame", {
		Size = U(1, 0, 0, 30), BackgroundTransparency = 1, Active = true, ZIndex = 11,
	}, box)
	KB.hdrDot = new("Frame", {
		Size = O(6, 6), Position = O(10, 12), BackgroundColor3 = C.Acc, Active = false, ZIndex = 12,
	}, hdr)
	round(KB.hdrDot, 3)
	KB.hdrLbl = new("TextLabel", {
		Size = U(1, -74, 1, 0), Position = O(22, 0), BackgroundTransparency = 1,
		Text = "KEYBINDS", TextColor3 = C.W, FontFace = GB, TextSize = 11,
		TextXAlignment = XL, Active = false, ZIndex = 12,
	}, hdr)
	local editBtn = new("TextButton", {
		Size = O(24, 24), Position = U(1, -52, 0, 3), BackgroundTransparency = 1,
		Text = "+", TextColor3 = C.Mut, FontFace = GB, TextSize = 15,
		AutoButtonColor = false, Active = true, ZIndex = 12,
	}, hdr)
	rr(editBtn, 8)
	KB.editBtn = editBtn
	KB.bindTap(editBtn, KB.conns, function()
		if UICFG.KbCollapsed then UICFG.KbCollapsed = false end
		KB.editing = not KB.editing
		KB.rebuildRows()
		KB.refresh()
	end)

	local minBtn = new("TextButton", {
		Size = O(24, 24), Position = U(1, -26, 0, 3), BackgroundTransparency = 1,
		Text = "−", TextColor3 = C.Mut, FontFace = GB, TextSize = 15,
		AutoButtonColor = false, Active = true, ZIndex = 12,
	}, hdr)
	rr(minBtn, 8)
	KB.minBtn = minBtn
	KB.bindTap(minBtn, KB.conns, function()
		UICFG.KbCollapsed = not UICFG.KbCollapsed
		if UICFG.KbCollapsed then KB.editing = false end
		KB.rebuildRows()
		KB.refresh()
		saveSoon()
	end)

	-- Перетаскивание панели за шапку (по дельте: не прыгает из-за GuiInset)
	local dragAct, startPos, startX, startY
	local function onMove(i)
		if not (dragAct and move(i) and (i == dragAct or i.UserInputType == UT.MouseMovement)) then return end
		local vp = kbgui.AbsoluteSize
		if vp.X <= 1 or vp.Y <= 1 then vp = og and og.AbsoluteSize or V2(1280, 720) end
		if vp.X > 1 and vp.Y > 1 then
			local d = i.Position - startPos
			UICFG.KbX = math.clamp(startX + d.X / vp.X, 0.01, 0.90)
			UICFG.KbY = math.clamp(startY + d.Y / vp.Y, 0.04, 0.90)
			setp(box, "Position", S(UICFG.KbX, UICFG.KbY))
		end
	end
	local function onEnd(i)
		if dragAct and (i == dragAct or i.UserInputType == UT.MouseButton1) then
			dragAct = nil
			dragMoves[onMove], dragEnds[onEnd] = nil, nil
			saveSoon()
		end
	end
	KB.dragMoveFn, KB.dragEndFn = onMove, onEnd
	table.insert(KB.conns, hdr.InputBegan:Connect(function(i)
		if not press(i) then return end
		dragAct, startPos, startX, startY = i, i.Position, UICFG.KbX, UICFG.KbY
		dragMoves[onMove], dragEnds[onEnd] = true, true
	end))

	local body = new("ScrollingFrame", {
		Size = U(1, -12, 0, 128), Position = O(6, 32), BackgroundTransparency = 1,
		BorderSizePixel = 0, ScrollBarThickness = 2, ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = O(0, 128), Active = true, ZIndex = 11,
	}, box)
	new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, body)
	new("UIPadding", {PaddingBottom = UDim.new(0, 10)}, body)
	KB.body = body

	-- Угловая ручка изменения размера в правом нижнем углу (как в главном меню; двойное касание = сброс)
	local grip = new("TextButton", {
		Name = "KbResizeGrip", Size = O(24, 24), AnchorPoint = V2(1, 1), Position = U(1, 0, 1, 0),
		BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Active = true, ZIndex = 20,
	}, box)
	KB.grip = grip
	local gripDots = {}
	for _, d in {{18, 18}, {13, 18}, {8, 18}, {18, 13}, {13, 13}, {18, 8}} do
		local f = new("Frame", {
			Size = O(3, 3), Position = O(d[1], d[2]), BackgroundColor3 = C.Mut, BackgroundTransparency = 0.25,
			BorderSizePixel = 0, Active = false, ZIndex = 21,
		}, grip)
		round(f, 2)
		table.insert(gripDots, f)
	end
	KB.gripDots = gripDots

	local rsAct, rsPos, rsW0, rsH0, rsMoved, lastGripTap = nil, nil, 176, 120, false, 0
	local function onRsMove(i)
		if not (rsAct and move(i) and (i == rsAct or i.UserInputType == UT.MouseMovement)) then return end
		local d = i.Position - rsPos
		if not rsMoved then
			if d.Magnitude < 4 then return end
			rsMoved = true
		end
		local effScale = math.max(0.2, (UICFG.UIScale or 1) * math.clamp(tonumber(UICFG.KbScale) or 1, 0.65, 1.6))
		local nw = math.clamp(math.floor(rsW0 + d.X / effScale + 0.5), 130, 340)
		local nh = math.clamp(math.floor(rsH0 + d.Y / effScale + 0.5), 60, 460)
		if math.abs(nw - 176) <= 6 then nw = 176 end
		UICFG.KbW, UICFG.KbH = nw, nh
		KB.refresh()
	end
	local function onRsEnd(i)
		if not (rsAct and (i == rsAct or i.UserInputType == UT.MouseButton1)) then return end
		local moved = rsMoved
		rsAct, rsMoved = nil, false
		KB.resizing = false
		dragMoves[onRsMove], dragEnds[onRsEnd] = nil, nil
		if not moved then
			local now = os.clock()
			if now - lastGripTap < 0.35 then
				lastGripTap = 0
				UICFG.KbW, UICFG.KbH = 176, 0
				saveSoon()
			else
				lastGripTap = now
			end
		else
			saveSoon()
		end
		KB.refresh()
	end
	KB.rsMoveFn, KB.rsEndFn = onRsMove, onRsEnd
	table.insert(KB.conns, grip.InputBegan:Connect(function(i)
		if not press(i) then return end
		local curW = math.clamp(math.floor((tonumber(UICFG.KbW) or 176) + 0.5), 130, 340)
		local curH = body.Size.Y.Offset
		if curH < 60 then curH = 120 end
		rsAct, rsPos, rsW0, rsH0, rsMoved = i, i.Position, curW, curH, false
		KB.resizing = true
		dragMoves[onRsMove], dragEnds[onRsEnd] = true, true
		KB.refresh()
	end))

	-- Горячие клавиши на клавиатуре (работают для всех 12 функций из каталога)
	table.insert(KB.conns, UIS.InputBegan:Connect(function(i, gp)
		if i.UserInputType ~= UT.Keyboard or i.KeyCode == Enum.KeyCode.None then return end
		if KB.listening then
			local id = KB.listening
			KB.listening = nil
			if i.KeyCode == Enum.KeyCode.Escape or i.KeyCode == Enum.KeyCode.Backspace then
				KB.setKey(id, "")
			else
				KB.setKey(id, i.KeyCode.Name)
			end
			KB.refresh()
			saveSoon()
			return
		end
		if gp then return end
		local name = i.KeyCode.Name
		for _, item in ipairs(KB.ITEMS) do
			local bound = KB.getKey(item.id)
			if bound ~= "" and bound == name then
				item.toggle()
				if item.id ~= "CircleMode" and item.id ~= "TbCircleMode" then
					local onNow = item.get()
					UIPlus.toast(item.label .. " " .. (onNow and "ON" or "OFF"), "Keybind: " .. name, onNow and "on" or "off")
				end
			end
		end
	end))

	KB.rebuildRows()
	KB.refresh()
end

function KB.stop()
	KB.listening = nil
	KB.editing = false
	KB.resizing = false
	if KB.dragMoveFn then dragMoves[KB.dragMoveFn] = nil end
	if KB.dragEndFn then dragEnds[KB.dragEndFn] = nil end
	if KB.rsMoveFn then dragMoves[KB.rsMoveFn] = nil end
	if KB.rsEndFn then dragEnds[KB.rsEndFn] = nil end
	KB.clearRows()
	for _, c in ipairs(KB.conns) do pcall(function() c:Disconnect() end) end
	table.clear(KB.conns)
	if KB.gui and KB.gui.Parent then KB.gui:Destroy() end
	KB.gui, KB.panel, KB.boxStroke, KB.scale, KB.body = nil, nil, nil, nil, nil
	KB.minBtn, KB.editBtn, KB.hdrLbl, KB.hdrDot = nil, nil, nil, nil
	KB.grip, KB.gripDots = nil, nil
end

-- ===== v4.7.37 IRTERCore — режимы отображения круга (TopOverlay / InGameUI / InWorld3D) =====
-- Модульный контроллер отображения круга на базе RunService.RenderStepped.
-- В любой момент активна строго одна визуализация без дубликатов и наложений.
IRTERCore = {
	MODES = {"TopOverlay", "InGameUI", "InWorld3D"},
	ANCHORS = {"Character", "Camera", "WorldPoint"},
	TOP_DISPLAY_ORDER = 2147483647,
	mode = "TopOverlay",
	inited = false,
	topGui = nil,
	inGameGui = nil,
	fov = nil,
	fovStroke = nil,
	worldPart = nil,
	worldFront = nil,
	worldBack = nil,
	worldFrontStroke = nil,
	worldBackStroke = nil,
	worldPoint = nil,
	renderConn = nil,
	isEditing = nil,
	listeners = {},
	statusLbl = nil,
	refreshUI = nil,
	state = {
		visible = false,
		center = V2(0, 0),
		radius = 120,
		vp = V2(1280, 720),
		color = C.W,
	},
	-- v4.7.40: состояние и слои круга триггербота (TopOverlay / InGameUI / InWorld3D)
	tbMode = "TopOverlay",
	tbBound = false,
	tbTopGui = nil,
	tbInGameGui = nil,
	tbPad = nil,
	tbPadStroke = nil,
	tbPadLbl = nil,
	tbWorldPart = nil,
	tbWorldFront = nil,
	tbWorldBack = nil,
	tbWorldFrontStroke = nil,
	tbWorldBackStroke = nil,
	tbWorldFrontLbl = nil,
	tbWorldBackLbl = nil,
	tbWorldPoint = nil,
	tbListeners = {},
	tbStatusLbl = nil,
	tbRefreshUI = nil,
	tbState = {
		visible = false,
		x = 0.86,
		y = 0.72,
		size = 76,
		color = Color3.fromRGB(255, 195, 65),
		fillAlpha = 0.84,
		thick = 2,
		tag = "TB",
		moving = false,
	},
}
_G.IRTERCore = IRTERCore

IRTERCore._aliases = {
	topoverlay = "TopOverlay", top_overlay = "TopOverlay", top = "TopOverlay", overlay = "TopOverlay", ["1"] = "TopOverlay",
	ingameui = "InGameUI", in_game_ui = "InGameUI", ingame = "InGameUI", ui = "InGameUI", ["2"] = "InGameUI",
	inworld3d = "InWorld3D", in_world_3d = "InWorld3D", inworld = "InWorld3D", world = "InWorld3D", ["3d"] = "InWorld3D", ["3"] = "InWorld3D",
}

function IRTERCore:NormalizeMode(mode)
	if type(mode) == "number" then
		return self.MODES[mode]
	end
	if type(mode) ~= "string" then return nil end
	if table.find(self.MODES, mode) then return mode end
	local key = mode:lower():gsub("[%s%-]+", "")
	return self._aliases[key]
end

function IRTERCore:GetMode()
	return self.mode
end

function IRTERCore:OnModeChanged(fn)
	if type(fn) ~= "function" then return function() end end
	self.listeners[fn] = true
	return function() self.listeners[fn] = nil end
end

function IRTERCore:UpdateStatus()
	local lbl = self.statusLbl
	if not (lbl and lbl.Parent) then return end
	local mode = self.mode
	local detail
	if mode == "TopOverlay" then
		detail = "DisplayOrder: MAX · поверх всех меню"
	elseif mode == "InGameUI" then
		detail = string.format("DisplayOrder: %d · уровень HUD игры", AIMCFG.FovUiOrder or 0)
	else
		detail = string.format("3D Workspace · якорь: %s · перекрывается стенами", tostring(AIMCFG.FovWorldAnchor or "Character"))
	end
	lbl.Text = string.format("IRTERCore: %s (%s)", mode, detail)
end

function IRTERCore:EnsureWorld3D()
	if self.worldPart then return end
	local part = new("Part", {
		Name = "IRTERCore_WorldCircle",
		Size = Vector3.new(4, 4, 0.05),
		Anchored = true,
		CanCollide = false,
		CanTouch = false,
		CanQuery = false,
		CastShadow = false,
		Transparency = 1,
	})
	self.worldPart = part

	local function makeFace(faceEnum, tag)
		local sg = new("SurfaceGui", {
			Name = tag,
			Face = faceEnum,
			AlwaysOnTop = false,
			LightInfluence = 0,
			ClipsDescendants = false,
			SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
			PixelsPerStud = 64,
			Enabled = true,
		}, part)
		local fr = new("Frame", {
			Name = "Ring",
			AnchorPoint = V2(0.5, 0.5),
			Position = S(0.5, 0.5),
			Size = S(0.92, 0.92),
			BackgroundColor3 = C.W,
			BackgroundTransparency = 0.94,
			BorderSizePixel = 0,
			Active = false,
		}, sg)
		new("UICorner", {CornerRadius = UDim.new(0.5, 0)}, fr)
		local st = stroke(fr, C.W, 0.35, 2)
		return fr, st
	end

	self.worldFront, self.worldFrontStroke = makeFace(Enum.NormalId.Front, "FrontCircle")
	self.worldBack, self.worldBackStroke = makeFace(Enum.NormalId.Back, "BackCircle")
end

function IRTERCore:HideAll()
	if self.fov then setp(self.fov, "Visible", false) end
	if self.topGui and self.topGui.Enabled then self.topGui.Enabled = false end
	if self.inGameGui and self.inGameGui.Enabled then self.inGameGui.Enabled = false end
	if self.worldPart and self.worldPart.Parent ~= nil then
		self.worldPart.Parent = nil
	end
end

function IRTERCore:CaptureDefaultWorldPoint()
	local ch = LP.Character
	local root = ch and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Head") or ch.PrimaryPart)
	if root and root:IsA("BasePart") then
		return root.Position
	end
	local cam = Workspace.CurrentCamera
	if cam then
		return cam.CFrame.Position + cam.CFrame.LookVector * (AIMCFG.FovWorldDist or 12)
	end
	return Vector3.new(0, 5, 0)
end

function IRTERCore:SetMode(mode, silent)
	local norm = self:NormalizeMode(mode)
	if not norm then
		return false, "Unknown IRTERCore mode: " .. tostring(mode)
	end
	local prev = self.mode
	self:HideAll()
	self.mode = norm
	AIMCFG.FovRenderMode = norm

	if self.inited then
		if norm == "TopOverlay" then
			if self.topGui then
				self.topGui.DisplayOrder = self.TOP_DISPLAY_ORDER
				self.topGui.IgnoreGuiInset = true
				self.topGui.Enabled = true
				if self.fov and self.fov.Parent ~= self.topGui then
					self.fov.Parent = self.topGui
				end
			end
		elseif norm == "InGameUI" then
			if self.inGameGui then
				self.inGameGui.DisplayOrder = math.clamp(math.floor((tonumber(AIMCFG.FovUiOrder) or 0) + 0.5), -100, 200)
				self.inGameGui.IgnoreGuiInset = true
				self.inGameGui.Enabled = true
				if self.fov and self.fov.Parent ~= self.inGameGui then
					self.fov.Parent = self.inGameGui
				end
			end
		elseif norm == "InWorld3D" then
			self:EnsureWorld3D()
			if AIMCFG.FovWorldAnchor == "WorldPoint" and not self.worldPoint then
				self.worldPoint = self:CaptureDefaultWorldPoint()
			end
		end
		self:Render(0)
	end

	self:UpdateStatus()
	if prev ~= norm and not silent then
		for fn in self.listeners do
			pcall(fn, norm, prev)
		end
	end
	if self.refreshUI and not silent then
		pcall(self.refreshUI)
	end
	if KB and KB.refresh and not silent then
		pcall(KB.refresh)
	end
	if prev ~= norm and not silent then
		UIPlus.toast("Circle: " .. norm, norm == "TopOverlay" and "Поверх всех интерфейсов" or norm == "InGameUI" and ("DisplayOrder: " .. tostring(AIMCFG.FovUiOrder or 0)) or ("3D Workspace · " .. tostring(AIMCFG.FovWorldAnchor or "Character")), "accent")
	end
	return true, norm
end

function IRTERCore:CycleMode()
	local idx = table.find(self.MODES, self.mode) or 1
	local nextMode = self.MODES[idx % #self.MODES + 1]
	return self:SetMode(nextMode)
end

function IRTERCore:SetDisplayOrder(order)
	local val = math.clamp(math.floor((tonumber(order) or 0) + 0.5), -100, 200)
	AIMCFG.FovUiOrder = val
	if self.inGameGui then
		self.inGameGui.DisplayOrder = val
	end
	self:UpdateStatus()
	return val
end

function IRTERCore:SetWorldAnchor(anchor)
	if not table.find(self.ANCHORS, anchor) then return false end
	AIMCFG.FovWorldAnchor = anchor
	if anchor == "WorldPoint" and not self.worldPoint then
		self.worldPoint = self:CaptureDefaultWorldPoint()
	end
	self:UpdateStatus()
	if self.inited and self.mode == "InWorld3D" then
		self:Render(0)
	end
	return true
end

function IRTERCore:SetWorldPoint(pos)
	if typeof(pos) == "Vector3" then
		self.worldPoint = pos
	else
		self.worldPoint = self:CaptureDefaultWorldPoint()
	end
	AIMCFG.FovWorldAnchor = "WorldPoint"
	self:UpdateStatus()
	if self.inited and self.mode == "InWorld3D" then
		self:Render(0)
	end
	return self.worldPoint
end

function IRTERCore:UpdateState(visible, center, radius, vp, color)
	local st = self.state
	if visible ~= nil then st.visible = visible and true or false end
	if center then st.center = center end
	if radius then st.radius = radius end
	if vp then st.vp = vp end
	if color then st.color = color end
	self._dirty = true
end

function IRTERCore:Render(_dt)
	if not self.inited then return end
	local now = os.clock()
	if not self._dirty and (now - (self._lastRenderT or 0)) < 0.003 then return end
	self._lastRenderT = now
	self._dirty = false
	local st = self.state
	local A = AIMCFG
	local col = st.color or hsv(A.FovCol)
	local thick = math.clamp(tonumber(A.CircleThick) or 1.5, 0.5, 6)
	local alpha = math.clamp(tonumber(A.FovAlpha) or 0.35, 0, 1)
	local fillAlpha = A.FovFill and math.clamp(tonumber(A.FovFillAlpha) or 0.94, 0, 1) or 1
	local editingNow = self.isEditing and self.isEditing() or false
	local activeMode = editingNow and "TopOverlay" or self.mode

	if activeMode == "TopOverlay" or activeMode == "InGameUI" then
		if self.worldPart and self.worldPart.Parent ~= nil then
			self.worldPart.Parent = nil
		end
		local activeGui = activeMode == "TopOverlay" and self.topGui or self.inGameGui
		local otherGui = activeMode == "TopOverlay" and self.inGameGui or self.topGui
		if otherGui and otherGui.Enabled then otherGui.Enabled = false end
		if activeGui then
			if not activeGui.Enabled then activeGui.Enabled = true end
			if self.fov and self.fov.Parent ~= activeGui then
				self.fov.Parent = activeGui
			end
		end
		if self.fov then
			setp(self.fov, "Visible", st.visible)
			if st.visible then
				local v = st.vp
				local d = math.max(4, 2 * (st.radius or A.FovR))
				setp(self.fov, "Size", O(d, d))
				if v and v.X >= 2 and v.Y >= 2 then
					setp(self.fov, "Position", S(st.center.X / v.X, st.center.Y / v.Y))
				end
				setp(self.fov, "BackgroundColor3", col)
				setp(self.fov, "BackgroundTransparency", fillAlpha)
				if self.fovStroke then
					setp(self.fovStroke, "Thickness", thick)
					setp(self.fovStroke, "Transparency", alpha)
					setp(self.fovStroke, "Color", col)
				end
			end
		end
		return
	end

	-- Режим InWorld3D: 2D-слои выключены, круг отображается в 3D-пространстве Workspace
	if self.fov then setp(self.fov, "Visible", false) end
	if self.topGui and self.topGui.Enabled then self.topGui.Enabled = false end
	if self.inGameGui and self.inGameGui.Enabled then self.inGameGui.Enabled = false end

	if not st.visible then
		if self.worldPart and self.worldPart.Parent ~= nil then
			self.worldPart.Parent = nil
		end
		return
	end

	self:EnsureWorld3D()
	local part = self.worldPart
	local cam = Workspace.CurrentCamera
	if not (part and cam) then return end

	local anchor = A.FovWorldAnchor or "Character"
	local scale = math.clamp(tonumber(A.FovWorldScale) or 1, 0.2, 3)
	local dist = math.clamp(tonumber(A.FovWorldDist) or 12, 2, 80)
	local rPx = math.max(4, tonumber(st.radius) or A.FovR)
	local pos, diam

	if anchor == "Camera" then
		local c = st.center
		local ray = cam:ViewportPointToRay(c.X, c.Y)
		pos = ray.Origin + ray.Direction.Unit * dist
		local vpH = math.max(1, st.vp and st.vp.Y or 720)
		local halfFov = math.rad(math.clamp(tonumber(cam.FieldOfView) or 70, 20, 120)) * 0.5
		local studsPerPx = (2 * dist * math.tan(halfFov)) / vpH
		diam = math.clamp(2 * rPx * studsPerPx * scale, 0.5, 120)
	elseif anchor == "WorldPoint" then
		pos = self.worldPoint or self:CaptureDefaultWorldPoint()
		self.worldPoint = pos
		diam = math.clamp((rPx / 24) * scale, 1.2, 48)
	else
		local ch = LP.Character
		local root = ch and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Head") or ch.PrimaryPart)
		if root and root:IsA("BasePart") then
			local toCam = cam.CFrame.Position - root.Position
			local off = toCam.Magnitude > 0.2 and toCam.Unit * 1.6 or Vector3.new(0, 0, 0)
			pos = root.Position + off
		else
			pos = cam.CFrame.Position + cam.CFrame.LookVector * dist
		end
		diam = math.clamp((rPx / 24) * scale, 1.2, 48)
	end

	local camPos = cam.CFrame.Position
	local cf = (camPos - pos).Magnitude > 0.05 and CFrame.lookAt(pos, camPos) or CFrame.new(pos)
	part.Size = Vector3.new(diam, diam, 0.05)
	part.CFrame = cf
	if part.Parent ~= Workspace then
		part.Parent = Workspace
	end

	local stroke3D = math.clamp(thick * 2.2, 1, 16)
	if self.worldFront then
		setp(self.worldFront, "BackgroundColor3", col)
		setp(self.worldFront, "BackgroundTransparency", fillAlpha)
	end
	if self.worldBack then
		setp(self.worldBack, "BackgroundColor3", col)
		setp(self.worldBack, "BackgroundTransparency", fillAlpha)
	end
	if self.worldFrontStroke then
		setp(self.worldFrontStroke, "Color", col)
		setp(self.worldFrontStroke, "Thickness", stroke3D)
		setp(self.worldFrontStroke, "Transparency", alpha)
	end
	if self.worldBackStroke then
		setp(self.worldBackStroke, "Color", col)
		setp(self.worldBackStroke, "Thickness", stroke3D)
		setp(self.worldBackStroke, "Transparency", alpha)
	end
end

function IRTERCore:Init(cfg)
	self:Stop()
	local pg = (cfg and cfg.playerGui) or LP:WaitForChild("PlayerGui")
	self.fov = cfg and cfg.fov or nil
	self.fovStroke = cfg and cfg.fovStroke or nil
	self.isEditing = cfg and cfg.isEditing or nil

	local topGui = new("ScreenGui", {
		Name = "IRTERCore_TopOverlay",
		ResetOnSpawn = false,
		DisplayOrder = self.TOP_DISPLAY_ORDER,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = false,
	}, pg)
	pcall(function() topGui.ScreenInsets = Enum.ScreenInsets.None end)
	self.topGui = topGui

	local inGameGui = new("ScreenGui", {
		Name = "IRTERCore_InGameUI",
		ResetOnSpawn = false,
		DisplayOrder = math.clamp(math.floor((tonumber(AIMCFG.FovUiOrder) or 0) + 0.5), -100, 200),
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = false,
	}, pg)
	pcall(function() inGameGui.ScreenInsets = Enum.ScreenInsets.None end)
	self.inGameGui = inGameGui

	self.inited = true
	self.renderConn = RS.RenderStepped:Connect(function(dt)
		pcall(function() self:Render(dt) end)
		pcall(function() self:RenderTrigger(dt) end)
	end)
	self:SetMode(AIMCFG.FovRenderMode or "TopOverlay", true)
end

function IRTERCore:Stop()
	if self.renderConn then
		pcall(function() self.renderConn:Disconnect() end)
		self.renderConn = nil
	end
	self.inited = false
	self:HideAll()
	self:UnbindTrigger()
	if self.worldPart then
		pcall(function() self.worldPart:Destroy() end)
		self.worldPart = nil
	end
	self.worldFront, self.worldBack = nil, nil
	self.worldFrontStroke, self.worldBackStroke = nil, nil
	if self.topGui then
		pcall(function() self.topGui:Destroy() end)
		self.topGui = nil
	end
	if self.inGameGui then
		pcall(function() self.inGameGui:Destroy() end)
		self.inGameGui = nil
	end
	self.fov, self.fovStroke, self.isEditing = nil, nil, nil
	table.clear(self.listeners)
end

-- ===== v4.7.40 IRTERCore: режимы отображения круга триггербота (TopOverlay / InGameUI / InWorld3D) =====
function IRTERCore:GetTriggerMode()
	return self.tbMode
end

function IRTERCore:OnTriggerModeChanged(fn)
	if type(fn) ~= "function" then return function() end end
	self.tbListeners[fn] = true
	return function() self.tbListeners[fn] = nil end
end

function IRTERCore:UpdateTriggerStatus()
	local lbl = self.tbStatusLbl
	if not (lbl and lbl.Parent) then return end
	local mode = self.tbMode
	local detail
	if mode == "TopOverlay" then
		detail = "DisplayOrder: MAX · поверх всех меню"
	elseif mode == "InGameUI" then
		detail = string.format("DisplayOrder: %d · уровень HUD игры", AIMCFG.TbUiOrder or 0)
	else
		detail = string.format("3D Workspace · якорь: %s · перекрывается стенами", tostring(AIMCFG.TbWorldAnchor or "Character"))
	end
	lbl.Text = string.format("IRTERCore (Trigger): %s (%s)", mode, detail)
end

function IRTERCore:EnsureTriggerWorld3D()
	if self.tbWorldPart then return end
	local part = new("Part", {
		Name = "IRTERCore_WorldTriggerCircle",
		Size = Vector3.new(3, 3, 0.05),
		Anchored = true,
		CanCollide = false,
		CanTouch = false,
		CanQuery = false,
		CastShadow = false,
		Transparency = 1,
	})
	self.tbWorldPart = part

	local function makeFace(faceEnum, tag)
		local sg = new("SurfaceGui", {
			Name = tag,
			Face = faceEnum,
			AlwaysOnTop = false,
			LightInfluence = 0,
			ClipsDescendants = false,
			SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
			PixelsPerStud = 64,
			Enabled = true,
		}, part)
		local fr = new("Frame", {
			Name = "TriggerRing",
			AnchorPoint = V2(0.5, 0.5),
			Position = S(0.5, 0.5),
			Size = S(0.92, 0.92),
			BackgroundColor3 = Color3.fromRGB(255, 195, 65),
			BackgroundTransparency = 0.84,
			BorderSizePixel = 0,
			Active = false,
		}, sg)
		new("UICorner", {CornerRadius = UDim.new(0.5, 0)}, fr)
		local st = stroke(fr, Color3.fromRGB(255, 195, 65), 0.1, 3)
		local lb = new("TextLabel", {
			Size = S(1, 1), BackgroundTransparency = 1, Text = "TB",
			TextColor3 = Color3.fromRGB(255, 195, 65), FontFace = GB, TextScaled = true, Active = false,
		}, fr)
		return fr, st, lb
	end

	self.tbWorldFront, self.tbWorldFrontStroke, self.tbWorldFrontLbl = makeFace(Enum.NormalId.Front, "FrontTriggerCircle")
	self.tbWorldBack, self.tbWorldBackStroke, self.tbWorldBackLbl = makeFace(Enum.NormalId.Back, "BackTriggerCircle")
end

function IRTERCore:HideTriggerAll()
	if self.tbPad then setp(self.tbPad, "Visible", false) end
	if self.tbTopGui and self.tbTopGui.Enabled then self.tbTopGui.Enabled = false end
	if self.tbInGameGui and self.tbInGameGui.Enabled then self.tbInGameGui.Enabled = false end
	if self.tbWorldPart and self.tbWorldPart.Parent ~= nil then
		self.tbWorldPart.Parent = nil
	end
end

function IRTERCore:SetTriggerMode(mode, silent)
	local norm = self:NormalizeMode(mode)
	if not norm then
		return false, "Unknown IRTERCore trigger mode: " .. tostring(mode)
	end
	local prev = self.tbMode
	self:HideTriggerAll()
	self.tbMode = norm
	AIMCFG.TbRenderMode = norm

	if self.tbBound then
		if norm == "TopOverlay" then
			if self.tbTopGui then
				self.tbTopGui.DisplayOrder = self.TOP_DISPLAY_ORDER
				self.tbTopGui.IgnoreGuiInset = true
				self.tbTopGui.Enabled = true
				if self.tbPad and self.tbPad.Parent ~= self.tbTopGui then
					self.tbPad.Parent = self.tbTopGui
				end
			end
		elseif norm == "InGameUI" then
			if self.tbInGameGui then
				self.tbInGameGui.DisplayOrder = math.clamp(math.floor((tonumber(AIMCFG.TbUiOrder) or 0) + 0.5), -100, 200)
				self.tbInGameGui.IgnoreGuiInset = true
				self.tbInGameGui.Enabled = true
				if self.tbPad and self.tbPad.Parent ~= self.tbInGameGui then
					self.tbPad.Parent = self.tbInGameGui
				end
			end
		elseif norm == "InWorld3D" then
			self:EnsureTriggerWorld3D()
			if AIMCFG.TbWorldAnchor == "WorldPoint" and not self.tbWorldPoint then
				self.tbWorldPoint = self:CaptureDefaultWorldPoint()
			end
		end
		self:RenderTrigger(0)
	end

	self:UpdateTriggerStatus()
	if prev ~= norm and not silent then
		for fn in self.tbListeners do
			pcall(fn, norm, prev)
		end
	end
	if self.tbRefreshUI and not silent then
		pcall(self.tbRefreshUI)
	end
	if KB and KB.refresh and not silent then
		pcall(KB.refresh)
	end
	if prev ~= norm and not silent then
		UIPlus.toast("Trigger Circle: " .. norm, norm == "TopOverlay" and "Поверх всех интерфейсов" or norm == "InGameUI" and ("DisplayOrder: " .. tostring(AIMCFG.TbUiOrder or 0)) or ("3D Workspace · " .. tostring(AIMCFG.TbWorldAnchor or "Character")), "accent")
	end
	return true, norm
end

function IRTERCore:CycleTriggerMode()
	local idx = table.find(self.MODES, self.tbMode) or 1
	local nextMode = self.MODES[idx % #self.MODES + 1]
	return self:SetTriggerMode(nextMode)
end

function IRTERCore:SetAllModes(mode, silent)
	local ok1, r1 = self:SetMode(mode, silent)
	local ok2, r2 = self:SetTriggerMode(mode, silent)
	return ok1 and ok2, r1 or r2
end

function IRTERCore:SetTriggerDisplayOrder(order)
	local val = math.clamp(math.floor((tonumber(order) or 0) + 0.5), -100, 200)
	AIMCFG.TbUiOrder = val
	if self.tbInGameGui then
		self.tbInGameGui.DisplayOrder = val
	end
	self:UpdateTriggerStatus()
	return val
end

function IRTERCore:SetTriggerWorldAnchor(anchor)
	if not table.find(self.ANCHORS, anchor) then return false end
	AIMCFG.TbWorldAnchor = anchor
	if anchor == "WorldPoint" and not self.tbWorldPoint then
		self.tbWorldPoint = self:CaptureDefaultWorldPoint()
	end
	self:UpdateTriggerStatus()
	if self.tbBound and self.tbMode == "InWorld3D" then
		self:RenderTrigger(0)
	end
	return true
end

function IRTERCore:SetTriggerWorldPoint(pos)
	if typeof(pos) == "Vector3" then
		self.tbWorldPoint = pos
	else
		self.tbWorldPoint = self:CaptureDefaultWorldPoint()
	end
	AIMCFG.TbWorldAnchor = "WorldPoint"
	self:UpdateTriggerStatus()
	if self.tbBound and self.tbMode == "InWorld3D" then
		self:RenderTrigger(0)
	end
	return self.tbWorldPoint
end

function IRTERCore:UpdateTriggerState(visible, x, y, size, color, fillAlpha, thick, tag, moving)
	local st = self.tbState
	if visible ~= nil then st.visible = visible and true or false end
	if x then st.x = x end
	if y then st.y = y end
	if size then st.size = size end
	if color then st.color = color end
	if fillAlpha ~= nil then st.fillAlpha = fillAlpha end
	if thick ~= nil then st.thick = thick end
	if tag ~= nil then st.tag = tag end
	if moving ~= nil then st.moving = moving and true or false end
	self._tbDirty = true
end

function IRTERCore:RenderTrigger(_dt)
	if not self.tbBound then return end
	local now = os.clock()
	if not self._tbDirty and (now - (self._lastTbRenderT or 0)) < 0.003 then return end
	self._lastTbRenderT = now
	self._tbDirty = false
	local st = self.tbState
	local A = AIMCFG
	local col = st.color or Color3.fromRGB(255, 195, 65)
	local fillA = st.fillAlpha ~= nil and st.fillAlpha or 0.84
	local thick = st.thick or 2
	local tag = st.tag or "TB"
	local activeMode = st.moving and "TopOverlay" or self.tbMode

	if activeMode == "TopOverlay" or activeMode == "InGameUI" then
		if self.tbWorldPart and self.tbWorldPart.Parent ~= nil then
			self.tbWorldPart.Parent = nil
		end
		local activeGui = activeMode == "TopOverlay" and self.tbTopGui or self.tbInGameGui
		local otherGui = activeMode == "TopOverlay" and self.tbInGameGui or self.tbTopGui
		if otherGui and otherGui.Enabled then otherGui.Enabled = false end
		if activeGui then
			if not activeGui.Enabled then activeGui.Enabled = true end
			if self.tbPad and self.tbPad.Parent ~= activeGui then
				self.tbPad.Parent = activeGui
			end
		end
		if self.tbPad then
			setp(self.tbPad, "Visible", st.visible)
			if st.visible then
				local d = math.clamp(math.floor((st.size or A.TbPadSize or 76) + 0.5), 24, 220)
				setp(self.tbPad, "Size", O(d, d))
				setp(self.tbPad, "Position", S(st.x or A.TbPadX, st.y or A.TbPadY))
				setp(self.tbPad, "Active", st.moving)
				setp(self.tbPad, "BackgroundColor3", col)
				setp(self.tbPad, "BackgroundTransparency", fillA)
				if self.tbPadStroke then
					setp(self.tbPadStroke, "Color", col)
					setp(self.tbPadStroke, "Thickness", thick)
				end
				if self.tbPadLbl then
					setp(self.tbPadLbl, "Text", tag)
					setp(self.tbPadLbl, "TextColor3", col)
				end
			end
		end
		return
	end

	-- Режим InWorld3D: 2D-слои триггера выключены, круг отображается в 3D-пространстве Workspace
	if self.tbPad then setp(self.tbPad, "Visible", false) end
	if self.tbTopGui and self.tbTopGui.Enabled then self.tbTopGui.Enabled = false end
	if self.tbInGameGui and self.tbInGameGui.Enabled then self.tbInGameGui.Enabled = false end

	if not st.visible then
		if self.tbWorldPart and self.tbWorldPart.Parent ~= nil then
			self.tbWorldPart.Parent = nil
		end
		return
	end

	self:EnsureTriggerWorld3D()
	local part = self.tbWorldPart
	local cam = Workspace.CurrentCamera
	if not (part and cam) then return end

	local anchor = A.TbWorldAnchor or "Character"
	local scale = math.clamp(tonumber(A.TbWorldScale) or 1, 0.2, 3)
	local dist = math.clamp(tonumber(A.TbWorldDist) or 12, 2, 80)
	local dPx = math.clamp(tonumber(st.size) or A.TbPadSize or 76, 24, 220)
	local pos, diam

	if anchor == "Camera" then
		local vp = cam.ViewportSize
		local sx = math.max(1, vp.X) * (st.x or A.TbPadX)
		local sy = math.max(1, vp.Y) * (st.y or A.TbPadY)
		local ray = cam:ViewportPointToRay(sx, sy)
		pos = ray.Origin + ray.Direction.Unit * dist
		local vpH = math.max(1, vp.Y)
		local halfFov = math.rad(math.clamp(tonumber(cam.FieldOfView) or 70, 20, 120)) * 0.5
		local studsPerPx = (2 * dist * math.tan(halfFov)) / vpH
		diam = math.clamp(dPx * studsPerPx * scale, 0.4, 80)
	elseif anchor == "WorldPoint" then
		pos = self.tbWorldPoint or self:CaptureDefaultWorldPoint()
		self.tbWorldPoint = pos
		diam = math.clamp((dPx / 26) * scale, 0.9, 36)
	else
		local ch = LP.Character
		local root = ch and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Head") or ch.PrimaryPart)
		if root and root:IsA("BasePart") then
			local basePos = root.Position + Vector3.new(0, 0.4, 0)
			local toCam = cam.CFrame.Position - basePos
			local off = toCam.Magnitude > 0.2 and toCam.Unit * 1.4 or Vector3.new(0, 0, 0)
			pos = basePos + off
		else
			pos = cam.CFrame.Position + cam.CFrame.LookVector * dist
		end
		diam = math.clamp((dPx / 26) * scale, 0.9, 36)
	end

	local camPos = cam.CFrame.Position
	local cf = (camPos - pos).Magnitude > 0.05 and CFrame.lookAt(pos, camPos) or CFrame.new(pos)
	part.Size = Vector3.new(diam, diam, 0.05)
	part.CFrame = cf
	if part.Parent ~= Workspace then
		part.Parent = Workspace
	end

	local stroke3D = math.clamp(thick * 2.2, 1.5, 16)
	if self.tbWorldFront then
		setp(self.tbWorldFront, "BackgroundColor3", col)
		setp(self.tbWorldFront, "BackgroundTransparency", fillA)
	end
	if self.tbWorldBack then
		setp(self.tbWorldBack, "BackgroundColor3", col)
		setp(self.tbWorldBack, "BackgroundTransparency", fillA)
	end
	if self.tbWorldFrontStroke then
		setp(self.tbWorldFrontStroke, "Color", col)
		setp(self.tbWorldFrontStroke, "Thickness", stroke3D)
	end
	if self.tbWorldBackStroke then
		setp(self.tbWorldBackStroke, "Color", col)
		setp(self.tbWorldBackStroke, "Thickness", stroke3D)
	end
	if self.tbWorldFrontLbl then
		setp(self.tbWorldFrontLbl, "Text", tag)
		setp(self.tbWorldFrontLbl, "TextColor3", col)
	end
	if self.tbWorldBackLbl then
		setp(self.tbWorldBackLbl, "Text", tag)
		setp(self.tbWorldBackLbl, "TextColor3", col)
	end
end

function IRTERCore:BindTrigger(pad, padStroke, padLbl, playerGui)
	self:UnbindTrigger()
	local pg = playerGui or LP:WaitForChild("PlayerGui")
	self.tbPad = pad
	self.tbPadStroke = padStroke
	self.tbPadLbl = padLbl

	local tbTop = new("ScreenGui", {
		Name = "IRTERCore_TriggerTopOverlay",
		ResetOnSpawn = false,
		DisplayOrder = self.TOP_DISPLAY_ORDER,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = false,
	}, pg)
	pcall(function() tbTop.ScreenInsets = Enum.ScreenInsets.None end)
	self.tbTopGui = tbTop

	local tbInGame = new("ScreenGui", {
		Name = "IRTERCore_TriggerInGameUI",
		ResetOnSpawn = false,
		DisplayOrder = math.clamp(math.floor((tonumber(AIMCFG.TbUiOrder) or 0) + 0.5), -100, 200),
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = false,
	}, pg)
	pcall(function() tbInGame.ScreenInsets = Enum.ScreenInsets.None end)
	self.tbInGameGui = tbInGame

	self.tbBound = true
	self:SetTriggerMode(AIMCFG.TbRenderMode or "TopOverlay", true)
end

function IRTERCore:UnbindTrigger()
	self.tbBound = false
	self:HideTriggerAll()
	if self.tbWorldPart then
		pcall(function() self.tbWorldPart:Destroy() end)
		self.tbWorldPart = nil
	end
	self.tbWorldFront, self.tbWorldBack = nil, nil
	self.tbWorldFrontStroke, self.tbWorldBackStroke = nil, nil
	self.tbWorldFrontLbl, self.tbWorldBackLbl = nil, nil
	if self.tbTopGui then
		pcall(function() self.tbTopGui:Destroy() end)
		self.tbTopGui = nil
	end
	if self.tbInGameGui then
		pcall(function() self.tbInGameGui:Destroy() end)
		self.tbInGameGui = nil
	end
	self.tbPad, self.tbPadStroke, self.tbPadLbl = nil, nil, nil
	table.clear(self.tbListeners)
end

-- v4.7.45 UI управления типами моделей (вынесено из buildAim для экономии локалов)
function RIG.buildModelUI(page, nextOrder, refreshers, doScan, doPrune, doUpd)
	local _, pAll = toggleCard(page, "All model types (R6/R15/Custom/NPC)", nextOrder(),
		function() return CFG.AllModels ~= false end,
		function(v)
			CFG.AllModels = v
			doPrune()
			doScan()
			doUpd()
			saveSoon()
		end)
	local _, pCust = toggleCard(page, "Custom player rigs", nextOrder(),
		function() return CFG.CustomPlayers ~= false end,
		function(v)
			CFG.CustomPlayers = v
			doPrune()
			doScan()
			doUpd()
			saveSoon()
		end)
	local rescanBtn = button(page, "Rescan all models (R6/R15/Custom/NPC)", {Size = U(1, 0, 0, 38), LayoutOrder = nextOrder()})
	on(rescanBtn.Activated, function()
		doPrune()
		doScan()
		doUpd()
		local pCnt, nCnt = 0, 0
		for _, pl in Players:GetPlayers() do if pl ~= LP and pl.Character then pCnt += 1 end end
		for m in npcs do
			if m and m:IsDescendantOf(Workspace) then
				if RIG.playerOf(m) then pCnt += 1 else nCnt += 1 end
			end
		end
		UIPlus.toast("Models rescanned", string.format("Players: %d • NPC/Custom: %d", pCnt, nCnt), "on")
	end)
	table.insert(refreshers, function()
		pAll(false)
		pCust(false)
	end)
end

-- ===== Aim assist (встроен в меню: папки Aim / Targets / Hitbox / FOV) =====
local aim
local function buildAim(page, api)
	local A = AIMCFG
	local CS = game:GetService("CollectionService")
	local GuiService = game:GetService("GuiService")
	local camera = Workspace.CurrentCamera
	local fireRemote = ReplicatedStorage:FindFirstChild(REMOTE_NAME)

	local TAG = "AimTarget" -- NPC/модели с любым из тегов RIG.ENTITY_TAGS считаются целями
	local tagged, aconns = {}, {}
	local function connect(sig, fn)
		local c = sig:Connect(fn)
		table.insert(aconns, c)
		return c
	end
	for _, tagName in ipairs(RIG.ENTITY_TAGS) do
		for _, inst in CS:GetTagged(tagName) do tagged[inst] = true end
		connect(CS:GetInstanceAddedSignal(tagName), function(inst) tagged[inst] = true end)
		connect(CS:GetInstanceRemovedSignal(tagName), function(inst)
			if not RIG.hasTag(inst) then tagged[inst] = nil end
		end)
	end

	-- ответ сервера на выстрел (hit / miss / причина отказа) — показывается в HUD
	local srvCode, srvT, remoteBound = "-", 0, nil
	local function bindRemote()
		fireRemote = fireRemote or ReplicatedStorage:FindFirstChild(REMOTE_NAME)
		if fireRemote and remoteBound ~= fireRemote then
			remoteBound = fireRemote
			connect(fireRemote.OnClientEvent, function(code) srvCode, srvT = tostring(code), os.clock() end)
		end
	end
	bindRemote()

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.IgnoreWater = true
	local function updateRayFilter(ch) rayParams.FilterDescendantsInstances = ch and {ch} or {} end
	updateRayFilter(LP.Character)
	connect(LP.CharacterAdded, updateRayFilter)
	connect(LP.CharacterRemoving, function() rayParams.FilterDescendantsInstances = {} end)

	local lastTouchN -- последнее касание в долях экрана (0..1): не зависит от поворота и разрешения
	local function rememberTouch(touch, processed)
		if processed then return end
		local v = camera.ViewportSize
		if v.X < 2 or v.Y < 2 then return end
		-- InputObject.Position отсчитывается от нижней границы верхней панели: добавляем инсет
		local p = V2(touch.Position.X, touch.Position.Y) + GuiService:GetGuiInset()
		lastTouchN = V2(p.X / v.X, p.Y / v.Y)
	end
	connect(UIS.TouchStarted, rememberTouch)
	connect(UIS.TouchMoved, rememberTouch)

	-- оверлей (FOV-круг, HUD) в экранных координатах без отступов
	local og = new("ScreenGui", {
		Name = "EnkaisyAimOverlay", ResetOnSpawn = false, DisplayOrder = 99,
		IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, LP:WaitForChild("PlayerGui"))
	pcall(function() og.ScreenInsets = Enum.ScreenInsets.None end)
	-- КРУГ: чисто визуальный объект. Положение и размер задаются в ДОЛЯХ оверлея (Scale), без пересчётов px,
	-- поэтому он совпадает с экранными координатами при любом разрешении, DPI и соотношении сторон.
	-- Граница заливки = ровно радиус области (SP.fov); обводка — декоративная.
	local fov = new("Frame", {
		Name = "FOV", AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = C.W, BackgroundTransparency = 0.94,
		BorderSizePixel = 0, Visible = false, Active = false,
	}, og)
	new("UICorner", {CornerRadius = UDim.new(0.5, 0)}, fov)
	local fovStroke = stroke(fov, C.W, 0.35, 1.5)
	-- маркер ТОЧКИ НАВЕДЕНИЯ (зелёный крест): виден в редакторе и когда круг отвязан от области
	local aimMark = new("Frame", {
		Name = "AimPoint", AnchorPoint = V2(0.5, 0.5), Size = O(16, 16), BackgroundTransparency = 1,
		Visible = false, Active = false, ZIndex = 7,
	}, og)
	new("Frame", {
		AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.5, 0), Size = U(1, 0, 0, 2),
		BackgroundColor3 = C.On, BorderSizePixel = 0, Active = false, ZIndex = 7,
	}, aimMark)
	new("Frame", {
		AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.5, 0), Size = U(0, 2, 1, 0),
		BackgroundColor3 = C.On, BorderSizePixel = 0, Active = false, ZIndex = 7,
	}, aimMark)
	-- калибровочный ScreenGui С отступом экрана: нужен только режиму Crosshair (см. crosshairPoint)
	local probeGui = new("ScreenGui", {
		Name = "EnkaisyProbe", ResetOnSpawn = false, DisplayOrder = -1, IgnoreGuiInset = false,
	}, LP:WaitForChild("PlayerGui"))
	local probe = new("Frame", {Size = O(1, 1), BackgroundTransparency = 1, Active = false}, probeGui)
	local hud = new("TextLabel", {
		AnchorPoint = V2(0.5, 0), Position = U(0.5, 0, 0, 44), Size = O(320, 24), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
		BackgroundColor3 = C.Side, BackgroundTransparency = 0.08,
		TextColor3 = C.W, TextSize = 12, FontFace = GM, Text = "", Visible = false,
	}, og)
	new("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4)}, hud)
	rr(hud, 10) outline(hud, OUT.Soft)
	-- Позиция и цвет строки диагностики — живые настройки Appearance (HUD ON SCREEN).
	-- Ссылка лежит в GLB: у инстансов Roblox нельзя заводить свои поля, иначе
	-- «style is not a valid member of TextLabel» роняет весь модуль наводки.
	GLB.hud = hud
	function GLB.hudStyle()
		hud.Position = U(UICFG.HudX, 0, 0, UICFG.HudY)
		if UICFG.HudTone == "Accent" then hud.TextColor3 = C.Acc
		elseif UICFG.HudTone == "Custom" then hud.TextColor3 = Color3.fromHSV(UICFG.HudCustom.h, UICFG.HudCustom.s, UICFG.HudCustom.v)
		else hud.TextColor3 = C.W end
	end
	GLB.hudStyle()
	do
		local sc = new("UIScale", {Scale = UICFG.UIScale}, hud)
		GLB.floatScales[sc] = true
		local function fitHud() hud.Size = O(math.clamp((og.AbsoluteSize.X - 24) / sc.Scale, 1, 660), 24) end
		connect(og:GetPropertyChangedSignal("AbsoluteSize"), fitHud)
		connect(sc:GetPropertyChangedSignal("Scale"), fitHud)
		fitHud()
	end

	-- Плавающий ярлык повторяет плитку папки и использует обычный переключатель меню.
	local quick = new("TextButton", {
		Name = "QuickAim", Size = O(126, 40), AnchorPoint = V2(0, 0.5), Position = U(0, 16, 0.45, 0),
		BackgroundColor3 = C.Card, Text = "", AutoButtonColor = false, ZIndex = 10,
	}, gui)
	rr(quick, Skin.Radius)
	hoverable(quick, outline(quick))
	GLB.floatScales[new("UIScale", {Scale = UICFG.UIScale}, quick)] = true
	local qIcon = icon("Aim", quick, 17, C.W)
	qIcon.Position = U(0, 19, 0.5, 0)
	new("TextLabel", {Size = O(38, 40), Position = O(36, 0), BackgroundTransparency = 1, Text = "AIM",
		TextColor3 = C.W, FontFace = GB, TextSize = 14, TextXAlignment = XL, Active = false}, quick)
	local qSwitch, qPaint = makeSwitch(quick)
	qSwitch.AnchorPoint, qSwitch.Position = V2(1, 0.5), U(1, -10, 0.5, 0)

	local currentTarget = nil
	local lastPingT, autoLead = 0, 0.1
	local editing = false
	local previewFov = false -- живой предпросмотр круга, пока открыта вкладка FOV
	-- ЭКРАННОЕ ПРОСТРАНСТВО, общее для логики и визуала; заполняется updateSpace() в начале каждого кадра:
	--   vp     — размер экрана в пикселях (camera.ViewportSize)
	--   aim    — ТОЧКА НАВЕДЕНИЯ (px экрана): выбор цели, поворот камеры, triggerbot, выстрел
	--   circle — где РИСУЕТСЯ круг (по умолчанию = aim, но его можно отвязать)
	--   fov / lock — радиусы областей (px экрана); тот же fov использует и отрисовка круга
	local SP = {vp = V2(1920, 1080), aim = V2(960, 540), circle = V2(960, 540), fov = 0, lock = 0}
	local updateSpace, runSelfTest, setEditing -- задаются ниже
	local testUntil = 0

	-- ===== v4.0: состояние новых функций (одна таблица NX - не плодим локальные переменные) =====
	local NX = {
		gen = 0, pickNextAt = 0, -- поколения настроек и ограничение дорогого сканирования Aim до 20 Гц
		dynR = A.FovR, wantR = A.FovR, dynBack = false, wasDyn = false, refDist = nil, shownRef = nil, nearT = 0, nearD = nil, radT = 0,
		an = {a = 0, s = 1, r = 0, x = 0, y = 0, lx = 0, ly = 0, col = C.On, glide = 0},
		-- Наводка: сглаживание скорости поворота и сопротивление ручному уводу (Sticker)
		turn = 0, turnT = 0, userYaw = 0, userPitch = 0, aimPrev = nil,
		-- Непрерывность камеры (anti-snapback для FPS с кастомным контроллером камеры: Bloxstrike / Strike Force / ACS)
		camOffYaw = 0, camOffPitch = 0, camOverwrite = false,
		camRawYaw = nil, camRawPitch = nil, camOutYaw = nil, camOutPitch = nil, camHadTarget = false,
		demoA = {}, demoB = {},
	}
	function NX.dirToYP(v)
		local u = v.Unit
		return math.atan2(-u.X, -u.Z), math.asin(math.clamp(u.Y, -1, 1))
	end
	function NX.wrapPi(a)
		return (a + math.pi) % (2 * math.pi) - math.pi
	end
	function NX.resetCamCont()
		NX.camOffYaw, NX.camOffPitch, NX.camOverwrite = 0, 0, false
		NX.camRawYaw, NX.camRawPitch, NX.camOutYaw, NX.camOutPitch = nil, nil, nil, nil
	end
	function NX.camPreStep(cam, allowKeep, applyOffset)
		if not allowKeep or not cam then
			NX.resetCamCont()
			return
		end
		local cf = cam.CFrame
		local rawYaw, rawPitch = NX.dirToYP(cf.LookVector)
		if not applyOffset then
			-- Пока цели нет, только обновляем базовый угол: не переигрываем camera.CFrame.
			NX.camOffYaw, NX.camOffPitch, NX.camOverwrite = 0, 0, false
			NX.camRawYaw, NX.camRawPitch = rawYaw, rawPitch
			return
		end
		if NX.camRawYaw ~= nil and NX.camOutYaw ~= nil then
			local dRaw = math.abs(NX.wrapPi(rawYaw - NX.camRawYaw)) + math.abs(rawPitch - NX.camRawPitch)
			if dRaw > math.rad(45) then
				-- Телепорт / респавн / смена камеры наблюдателя — сбрасываем смещение
				NX.resetCamCont()
				NX.camRawYaw, NX.camRawPitch = rawYaw, rawPitch
				return
			end
			local dOut = math.abs(NX.wrapPi(rawYaw - NX.camOutYaw)) + math.abs(rawPitch - NX.camOutPitch)
			local prevOff = math.abs(NX.wrapPi(NX.camOutYaw - NX.camRawYaw)) + math.abs(NX.camOutPitch - NX.camRawPitch)
			if prevOff >= math.rad(0.25) and dRaw < dOut * 0.65 and dOut >= math.rad(0.20) then
				-- Контроллер игры перезаписал camera.CFrame обратно к внутреннему углу -> сохраняем накопленный поворот
				NX.camOverwrite = true
				NX.camOffYaw = NX.wrapPi(NX.camOutYaw - NX.camRawYaw)
				NX.camOffPitch = NX.camOutPitch - NX.camRawPitch
			elseif NX.camOverwrite then
				if dOut < dRaw * 0.35 and dRaw >= math.rad(1.5) then
					NX.camOverwrite, NX.camOffYaw, NX.camOffPitch = false, 0, 0
				end
			else
				NX.camOffYaw, NX.camOffPitch = 0, 0
			end
		end
		NX.camRawYaw, NX.camRawPitch = rawYaw, rawPitch
		if NX.camOverwrite and (math.abs(NX.camOffYaw) > 1e-5 or math.abs(NX.camOffPitch) > 1e-5) then
			local effYaw = NX.wrapPi(rawYaw + NX.camOffYaw)
			local effPitch = math.clamp(rawPitch + NX.camOffPitch, math.rad(-85), math.rad(85))
			NX.camOffPitch = effPitch - rawPitch
			cam.CFrame = CFrame.new(cf.Position) * CFrame.fromEulerAnglesYXZ(effPitch, effYaw, 0)
		end
	end
	function NX.camPostStep(cam)
		if not cam then return end
		local outYaw, outPitch = NX.dirToYP(cam.CFrame.LookVector)
		NX.camOutYaw, NX.camOutPitch = outYaw, outPitch
		if NX.camOverwrite and NX.camRawYaw ~= nil then
			NX.camOffYaw = NX.wrapPi(outYaw - NX.camRawYaw)
			NX.camOffPitch = outPitch - NX.camRawPitch
		end
	end
	NX.STYLES = {
		Ring = {corner = 0.5, filled = false, rot = 0, kick = 2.2, scale = 1},
		Square = {corner = 0.12, filled = false, rot = 45, kick = 1.7, scale = 0.9},
		Dot = {corner = 0.5, filled = true, rot = 0, kick = 3.2, scale = 0.42},
	}
	-- индикатор цели и кольцо-импульс (оверлей без отступов, позиции в долях экрана - как у круга FOV)
	NX.mark = new("Frame", {
		Name = "TargetMark", AnchorPoint = V2(0.5, 0.5), Size = O(34, 34), BackgroundTransparency = 1,
		BorderSizePixel = 0, Visible = false, Active = false, ZIndex = 7,
	}, og)
	NX.markCorner = new("UICorner", {CornerRadius = UDim.new(0.5, 0)}, NX.mark)
	NX.markStroke = stroke(NX.mark, C.On, 1, 2)
	NX.pulse = new("Frame", {
		Name = "TargetPulse", AnchorPoint = V2(0.5, 0.5), Size = O(34, 34), BackgroundTransparency = 1,
		BorderSizePixel = 0, Visible = false, Active = false, ZIndex = 7,
	}, og)
	NX.pulseCorner = new("UICorner", {CornerRadius = UDim.new(0.5, 0)}, NX.pulse)
	NX.pulseStroke = stroke(NX.pulse, C.W, 1, 1.5)

	-- ===== Dynamic FOV =====
	-- Радиус считается по дистанции до цели: ближе DynNear - максимум, дальше DynFar - минимум (DynInvert меняет местами).
	-- Опорная дистанция: текущая цель; пока цели нет - ближайшая к прицелу (NX.nearest); никого нет - максимальный радиус.
	-- Фактический радиус сглаживается и сразу пишется в SP.fov: им пользуются и выбор цели, и отрисовка круга (они всегда совпадают).
	function NX.dynTarget(dist)
		-- минимальный/максимальный радиус в пикселях
		local lo, hi = math.min(A.DynMin, A.DynMax), math.max(A.DynMin, A.DynMax)
		if not dist then return hi end
		local d0, d1 = math.min(A.DynNear, A.DynFar), math.max(A.DynNear, A.DynFar)
		if d1 - d0 < 1 then d1 = d0 + 1 end
		local t = math.clamp((dist - d0) / (d1 - d0), 0, 1)
		if A.DynMode == "Smooth" then t = t * t * (3 - 2 * t) end
		if A.DynInvert then t = 1 - t end
		return hi + (lo - hi) * t
	end
	function NX.dynStep(now, dt)
		local a = 1 - math.clamp(A.DynSmooth, 0, 0.95) ^ (math.clamp(dt, 0, 0.1) * 60)
		if A.DynFov then
			NX.wasDyn, NX.dynBack = true, false
			local ref = NX.refDist or (NX.nearest and NX.nearest(now))
			local want = NX.dynTarget(ref)
			NX.dynR += (want - NX.dynR) * a
			NX.wantR, NX.shownRef = want, ref
		elseif NX.wasDyn then
			NX.wasDyn, NX.dynBack = false, true -- Dynamic FOV выключили: плавно возвращаемся к обычному FOV
		end
		if NX.dynBack then
			NX.dynR += (A.FovR - NX.dynR) * a
			if math.abs(NX.dynR - A.FovR) < 0.5 then NX.dynBack, NX.dynR = false, A.FovR end
		elseif not A.DynFov then
			NX.dynR = A.FovR -- обычный FOV: без сглаживания, как раньше
		end
		NX.dynR = math.clamp(NX.dynR, 5, 360)
		if A.DynFov or NX.dynBack then SP.fov = NX.dynR end
		if NX.radLbl and previewFov and now - NX.radT > 0.1 then
			NX.radT = now
			local info = "normal FOV (Dynamic FOV is off)"
			if A.DynFov then
				info = NX.shownRef
					and string.format("dynamic: target %d st, goal %.1f%%", math.floor(NX.shownRef + 0.5), NX.wantR)
					or string.format("dynamic: no target, goal %.1f%% (max)", NX.wantR)
			end
			local r = (A.DynFov or NX.dynBack) and NX.dynR or A.FovR
			NX.radLbl.Text = string.format("Current radius: %d px (diameter %d px)\n%s", math.floor(r + 0.5), math.floor(r * 2 + 0.5), info)
		end
	end

	-- ===== Target Animation =====
	-- Одна процедурная анимация на кадр (без TweenService): новое событие (захват / смена / потеря) не запускает вторую анимацию,
	-- а только меняет цели и "толчок" той же машины состояний - конфликтов быть не может. Нагрузка: ~10 присвоений за кадр.
	function NX.animReset()
		local an = NX.an
		an.a, an.mdl, an.pulse, an.glide = 0, nil, nil, 0
		NX.mark.Visible, NX.pulse.Visible = false, false
	end
	function NX.animStep(now, dt, model, sx, sy)
		local an = NX.an
		if editing then NX.demo = nil; NX.animReset(); return end
		if not model and NX.demo then -- кнопка Preview animation: захват -> смена -> потеря на круге FOV
			local t = now - NX.demo
			local c, s = SP.circle, math.min(SP.vp.X, SP.vp.Y)
			if t < 1 then model, sx, sy = NX.demoA, c.X, c.Y
			elseif t < 2 then model, sx, sy = NX.demoB, c.X + s * 0.12, c.Y - s * 0.06
			elseif t < 3 then model, sx, sy = nil, nil, nil
			else NX.demo = nil end
		end
		if not A.TargetAnim and not NX.demo then
			if an.a > 0 or an.mdl then NX.animReset() end
			return
		end
		if not model and an.a <= 0 and not an.mdl and not an.pulse then return end -- простой: ничего не рисуем и не считаем
		local v = SP.vp
		local st = NX.STYLES[A.AnimStyle] or NX.STYLES.Ring
		local speed = math.clamp(A.AnimSpeed, 0.25, 3)
		dt = math.clamp(dt, 0, 0.1)
		local k = 1 - math.exp(-dt * 9 * speed)
		if not sx then model = nil end
		if model ~= an.mdl then
			if model then
				if an.a > 0.08 then -- смена цели: индикатор плавно переезжает, с небольшим толчком
					an.glide = 0.3 / speed
					if A.AnimLock then an.s, an.pulse, an.col = st.kick * 0.55, 0, C.W end
				else -- новый захват: индикатор появляется в точке цели и "сжимается" на неё
					an.x, an.y, an.a, an.r = sx, sy, 0, st.rot
					if A.AnimLock then an.s, an.pulse, an.col = st.kick, 0, C.W else an.s, an.col = 1, C.On end
				end
			elseif an.mdl then -- цель потеряна
				if A.AnimLose then an.col = C.Off else an.a = 0 end
			end
			an.mdl = model
		end
		local gs, ga, gcol = 1, 1, C.On
		if model then
			an.lx, an.ly = sx, sy
			local kp = an.glide > 0 and (1 - math.exp(-dt * 12 * speed)) or (1 - math.exp(-dt * 30))
			an.x += (sx - an.x) * kp
			an.y += (sy - an.y) * kp
			an.glide = math.max(0, an.glide - dt)
		else
			gs, ga, gcol = 1.9, 0, C.Off -- потеря: красное расширение и затухание на последнем месте
		end
		an.s += (gs - an.s) * k
		an.a += (ga - an.a) * (model and k or k * 1.4)
		an.r += (0 - an.r) * k
		an.col = an.col:Lerp(gcol, k)
		if an.pulse then
			an.pulse += dt * 2.2 * speed
			if an.pulse >= 1 then an.pulse = nil end
		end
		local base = math.clamp(math.min(v.X, v.Y) * 0.055, 28, 60) * st.scale
		local vis = an.a > 0.02
		setp(NX.mark, "Visible", vis)
		if vis then
			local d = base * an.s
			NX.mark.Size = O(d, d)
			NX.mark.Position = S(an.x / v.X, an.y / v.Y)
			NX.mark.Rotation = an.r
			setp(NX.markCorner, "CornerRadius", UDim.new(st.corner, 0))
			if st.filled then
				NX.mark.BackgroundTransparency = 1 - an.a * 0.9
				NX.mark.BackgroundColor3 = an.col
				setp(NX.markStroke, "Transparency", 1)
			else
				NX.mark.BackgroundTransparency = 1
				NX.markStroke.Transparency = 1 - an.a * 0.9
				NX.markStroke.Color = an.col
			end
		elseif an.a ~= 0 and not model then
			an.a = 0
		end
		local pv = an.pulse ~= nil and vis
		setp(NX.pulse, "Visible", pv)
		if pv then
			local pd = base * (1 + 1.8 * (1 - (1 - an.pulse) ^ 2))
			NX.pulse.Size = O(pd, pd)
			NX.pulse.Position = S(an.x / v.X, an.y / v.Y)
			setp(NX.pulseCorner, "CornerRadius", UDim.new(st.corner, 0))
			NX.pulseStroke.Transparency = 0.25 + 0.75 * an.pulse
			NX.pulseStroke.Color = an.col
		end
	end

	-- ===== Редактор позиции =====
	-- Два НЕЗАВИСИМЫХ объекта: КРУГ (визуал: CircleX/CircleY) и ТОЧКА НАВЕДЕНИЯ (логика: AimX/AimY + AimMode).
	-- Что тащить, выбирает кнопка "Двигаю". Ничего не двигается "заодно":
	--   круг  -> меняется только круг (при первом сдвиге он отвязывается от области наведения);
	--   точка -> меняется только точка наведения; отвязанный круг остаётся на месте.
	-- Само открытие редактора настройки не меняет.
	fov.ZIndex, hud.ZIndex = 6, 7
	local editLayer = new("Frame", {
		Size = S(1, 1), BackgroundColor3 = C.B, BackgroundTransparency = 0.7, Active = true, Visible = false, ZIndex = 5,
	}, og)
	local editBar = new("Frame", {
		AnchorPoint = V2(0.5, 0), Position = U(0.5, 0, 0, 80), Size = O(300, 232),
		BackgroundColor3 = C.Win, Active = true, Visible = false, ZIndex = 8,
	}, og)
	rr(editBar, Skin.Radius) outline(editBar, OUT.Window)
	do
		local head = new("Frame", {Size = U(1, 0, 0, 31), BackgroundTransparency = 1}, editBar)
		local glyph = icon("FOV", head, 15, C.W)
		glyph.Position = U(0, 17, 0.5, 0)
		new("TextLabel", {Size = O(132, 31), Position = O(31, 0), BackgroundTransparency = 1,
			Text = "Редактор позиции", TextColor3 = C.W, FontFace = GB, TextSize = 14, TextXAlignment = XL}, head)
		new("TextLabel", {Size = U(1, -171, 1, 0), Position = O(160, 0), BackgroundTransparency = 1,
			Text = "Тяни круг или точку", TextColor3 = C.Mut, FontFace = GR, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right}, head)
		new("Frame", {Size = U(1, 0, 0, 1), Position = U(0, 0, 1, -1), BackgroundColor3 = C.Line}, head)
	end
	local doneBtn = button(editBar, "Готово", {
		Size = O(86, 32), Position = O(8, 36), TextSize = 13,
	}, {primary = true})
	local centerBtn = button(editBar, "В центр", {
		Size = O(86, 32), Position = O(107, 36), TextSize = 13,
	})
	local resetBtn = button(editBar, "Сброс", {
		Size = O(86, 32), Position = O(206, 36), TextSize = 13,
	})
	movable(editBar, editBar, nil, function() clampGui(editBar) end) -- панель можно перетаскивать
	connect(doneBtn.Activated, function() setEditing(false) end)

	-- шаг стрелок в пикселях экрана
	new("TextLabel", {
		Size = O(120, 18), Position = O(160, 74), BackgroundTransparency = 1, Text = "Шаг, px",
		TextColor3 = C.Mut, FontFace = GM, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
	}, editBar)
	local stepBox = new("TextBox", {
		Size = O(120, 32), Position = O(160, 94), BackgroundColor3 = C.Input, Text = tostring(A.StepPx),
		TextColor3 = C.W, FontFace = GM, TextSize = 14, ClearTextOnFocus = true, PlaceholderText = "10", PlaceholderColor3 = C.Mut,
	}, editBar)
	Skin.field(stepBox)
	local function readStep()
		local n = tonumber(stepBox.Text)
		if n then A.StepPx = math.clamp(n, 0.5, 500) end
		return A.StepPx
	end
	connect(stepBox.FocusLost, function() stepBox.Text = tostring(readStep()) end)

	local targetBtn = button(editBar, "", {Size = O(120, 28), Position = O(160, 130), TextSize = 11})
	local followBtn = button(editBar, "", {Size = O(284, 28), Position = O(8, 166), TextSize = 11})
	local xyLabel = new("TextLabel", {
		Size = O(284, 30), Position = O(8, 198), BackgroundTransparency = 1, Text = "", TextWrapped = true,
		TextColor3 = C.Mut, FontFace = GM, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
	}, editBar)

	local editTarget = "Circle" -- что двигаем: "Circle" (визуал) или "Aim" (точка наведения)
	local function clampN(x) return math.clamp(x, 0.02, 0.98) end
	local function circleN() return V2(SP.circle.X / SP.vp.X, SP.circle.Y / SP.vp.Y) end
	local function aimN() return V2(SP.aim.X / SP.vp.X, SP.aim.Y / SP.vp.Y) end

	-- ===== RCS (Recoil Control System) =====
	-- Игра может сама двигать камеру вверх при выстреле (Tool.Attributes RecoilPitch / RecoilYaw
	-- в градусах, периодическое дрожание — MuzzleOffset как Vector3 в градусах). RCS это гасит:
	--   * запоминает прицел перед выстрелом и возвращает его после отдачи (плавность = RcsSmooth);
	--   * при RcsSuppress отдача камеры не отрисовывается вовсе — ствол не задирается;
	--   * точка выстрела считается от прицела ДО отдачи (shoot), поэтому пуля не уходит выше цели.
	local rcsRef -- {cf = прицел до выстрела, t = когда}
	local rcsPulses, rcsCorr = {}, CFrame.new() -- остатки отдачи (MuzzleOffset) и текущая компенсация
	local rcsLast = nil -- поворот камеры, который мы записали в прошлом кадре (только вращение)
	local function rcsReset()
		rcsRef = nil
		if #rcsPulses > 0 then table.clear(rcsPulses) end
		rcsCorr, rcsLast = CFrame.new(), nil
	end
	-- необязательные крючки: игра может разрешить отдачу атрибутами Tool (иначе стрельба ведёт себя как раньше)
	local function rcsAngles(tool)
		if not tool then return 0, 0, 0 end
		local function num(name) local v = tool:GetAttribute(name) return type(v) == "number" and v or 0 end
		return num("RecoilPitch"), num("RecoilYaw"), num("RecoilRoll")
	end
	local RCS_PULSE_LIFE = 0.6 -- сколько живёт один импульс отдачи, с
	local function rcsPulse(tool)
		local now = os.clock()
		for i = #rcsPulses, 1, -1 do
			if now - rcsPulses[i].t > RCS_PULSE_LIFE then table.remove(rcsPulses, i) end
		end
		local p, y, r = rcsAngles(tool)
		local off = tool:GetAttribute("MuzzleOffset")
		if typeof(off) == "Vector3" then p, y, r = p + off.X, y + off.Y, r + off.Z end
		local amp = math.max(math.abs(p), math.abs(y), math.abs(r))
		if amp >= 0.05 then table.insert(rcsPulses, {p = math.rad(p), y = math.rad(y), r = math.rad(r), t = now}) end
	end
	-- шаг RCS: гасим отрисовку отдачи и мягко возвращаем камеру к прицелу
	local function rcsStep(now, dt)
		if not A.Rcs or A.RcsStrength <= 0 then
			-- RCS выключен (или сила 0%): отдаём назад уже снятую отдачу, чтобы камера не прыгнула
			if rcsRef or (A.RcsSuppress and not A.Rcs and rcsCorr ~= CFrame.new()) then
				local cf = camera.CFrame
				if rcsCorr ~= CFrame.new() then
					camera.CFrame = CFrame.new(cf.Position) * rcsCorr * (cf - cf.Position)
				end
			end
			if rcsRef or rcsCorr ~= CFrame.new() or rcsLast then rcsReset() end
			return false
		end
		local cf = camera.CFrame
		local changed = false
		dt = math.clamp(dt, 0, 0.1)
		-- Камера каждый кадр переписывается игрой: если в ней нет ровно того поворота, который
		-- записали мы, значит наша прошлая поправка стёрта и компенсацию надо считать с нуля.
		if rcsLast then
			local cur = cf - cf.Position
			if (cur.Position - rcsLast.Position).Magnitude > 1e-4
				or cur.LookVector:Dot(rcsLast.LookVector) < 0.99999 then
				rcsCorr = CFrame.new()
			end
		end
		-- 1. подавление отрисовки дрожания: очищаем истёкшие импульсы каждый кадр (иначе последний выстрел «залипал» навсегда)
		if #rcsPulses > 0 then
			for i = #rcsPulses, 1, -1 do
				if now - rcsPulses[i].t > RCS_PULSE_LIFE then table.remove(rcsPulses, i) end
			end
		end
		if A.RcsSuppress and #rcsPulses > 0 then
			local want = CFrame.new()
			for _, q in rcsPulses do
				want = want * CFrame.fromEulerAnglesYXZ(q.p * A.RcsStrength, q.y * A.RcsStrength, q.r * A.RcsStrength)
			end
			local undo = rcsCorr:Inverse() * want
			camera.CFrame = CFrame.new(cf.Position) * undo * (cf - cf.Position)
			rcsCorr = want
			rcsLast = camera.CFrame - camera.CFrame.Position
			changed = true
		elseif #rcsPulses == 0 and rcsCorr ~= CFrame.new() then
			rcsCorr = CFrame.new()
		end
		if changed then cf = camera.CFrame end -- дальше считаем от камеры, которую уже поправили
		-- 2. возврат к прицелу после отдачи.
		-- Возвращаем ровно столько, сколько камеру увели отдачей (rcsRef.recoil), и только пока
		-- игрок сам не начал доворачивать: иначе RCS тянул камеру назад через всю наводку.
		if rcsRef then
			local toRef = cf.LookVector:Dot(rcsRef.cf.LookVector)
			local ang = math.acos(math.clamp(toRef, -1, 1))
			local age = now - (rcsRef.t or now)
			-- пока отдача ещё «проявляется» (0.25 с), запоминаем её величину
			if age <= 0.25 then
				rcsRef.recoil = math.max(rcsRef.recoil or 0, ang)
			else
				rcsRef.recoil = rcsRef.recoil or 0
			end
			-- истёк таймаут или игрок увёл прицел намного дальше самой отдачи — отпускаем камеру
			if age > 2.5 or ((rcsRef.recoil or 0) > 0 and ang > (rcsRef.recoil or 0) * 2 + math.rad(2)) then
				rcsRef = nil
			elseif toRef > 0.999999 then -- камера уже ровно на прицеле
				rcsRef = nil
			elseif age > 0.25 then
				local want = math.min(ang, (rcsRef.recoil or 0) - (rcsRef.done or 0))
				if want > math.rad(0.02) then
					-- сила задаёт долю отдачи, которую снимаем за кадр; плавность растягивает возврат
					local ease = A.RcsSmooth > 0.01 and math.clamp(1 - A.RcsSmooth * 0.75, 0.05, 1) or 1
					local alpha = (1 - (1 - math.max(A.RcsStrength, 0.05)) ^ (dt * 60)) * ease
					local step = math.min(want, ang * math.clamp(alpha, 0, 1))
					local axis = cf.LookVector:Cross(rcsRef.cf.LookVector)
					if axis.Magnitude > 1e-6 and step > 1e-5 then
						camera.CFrame = CFrame.new(cf.Position) * CFrame.fromAxisAngle(axis.Unit, step) * (cf - cf.Position)
						rcsLast = camera.CFrame - camera.CFrame.Position
						rcsRef.done = (rcsRef.done or 0) + step
						changed = true
					end
				else
					rcsRef = nil -- отдача снята, дальше камерой управляет только игрок и наводка
				end
			end
		end
		return changed
	end
	-- отвязать круг от области наведения, оставив его ровно там, где он сейчас (без скачка)
	local function unlinkCircle()
		if not A.CircleFollow then return end
		local n = circleN()
		A.CircleX, A.CircleY, A.CircleFollow = clampN(n.X), clampN(n.Y), false
	end
	local function getTargetN()
		if editTarget == "Aim" then return aimN() end
		return circleN()
	end
	local function setTargetN(x, y)
		x, y = clampN(x), clampN(y)
		if editTarget == "Aim" then
			A.AimX, A.AimY, A.AimMode = x, y, "Custom" -- круг при этом не трогаем
		else
			unlinkCircle()
			A.CircleX, A.CircleY = x, y -- точку наведения не трогаем
		end
	end
	local function paintEdit()
		local t1 = editTarget == "Aim" and "Двигаю: ТОЧКУ AIM" or "Двигаю: КРУГ"
		local t2 = A.CircleFollow and "Связь круга с областью: ВКЛ" or "Связь круга с областью: ВЫКЛ"
		if targetBtn.Text ~= t1 then targetBtn.Text = t1 end
		if followBtn.Text ~= t2 then followBtn.Text = t2 end
	end
	paintEdit()
	connect(targetBtn.Activated, function()
		editTarget = editTarget == "Aim" and "Circle" or "Aim"
		paintEdit()
	end)
	connect(followBtn.Activated, function()
		if A.CircleFollow then unlinkCircle() else A.CircleFollow = true end
		paintEdit()
	end)
	connect(centerBtn.Activated, function()
		if editTarget == "Aim" then
			A.AimMode, A.AimX, A.AimY = "Center", 0.5, 0.5
		else
			-- круг уже связан с точкой, стоящей в центре — менять нечего
			if A.CircleFollow and (SP.aim - V2(SP.vp.X / 2, SP.vp.Y / 2)).Magnitude < 0.5 then return end
			unlinkCircle()
			A.CircleX, A.CircleY = 0.5, 0.5 -- только круг; точка наведения остаётся как была
		end
	end)
	connect(resetBtn.Activated, function()
		A.AimMode, A.AimX, A.AimY = "Center", 0.5, 0.5
		A.CircleFollow, A.CircleX, A.CircleY, A.StepPx = true, 0.5, 0.5, 10
		stepBox.Text = tostring(A.StepPx)
		paintEdit()
	end)

	-- стрелки: точный сдвиг выбранного объекта на N пикселей экрана
	local function nudge(dx, dy)
		local st, v = readStep(), SP.vp
		local n = getTargetN()
		setTargetN(n.X + dx * st / v.X, n.Y + dy * st / v.Y)
	end
	-- удержание стрелки = непрерывный сдвиг
	local holdToken = 0
	local function arrow(txt, x, y, dx, dy)
		local b = Skin.iconAction(editBar, "Next", math.deg(math.atan2(dy, dx)), {
			Name = txt, Size = O(40, 32), Position = O(x, y),
		})
		connect(b.InputBegan, function(i)
			if not press(i) then return end
			holdToken += 1
			local my = holdToken
			nudge(dx, dy)
			task.spawn(function()
				task.wait(0.4)
				while holdToken == my and b.Parent do
					nudge(dx, dy)
					task.wait(0.05)
				end
			end)
		end)
	end
	connect(UIS.InputEnded, function(i) if press(i) then holdToken += 1 end end)
	arrow("▲", 56, 72, 0, -1)
	arrow("◀", 12, 108, -1, 0)
	arrow("▼", 56, 108, 0, 1)
	arrow("▶", 100, 108, 1, 0)

	-- перетаскивание: новая позиция = позиция на старте + сдвиг пальца в ДОЛЯХ экрана (без накопления ошибки)
	local dragInput, dragStart, dragN0
	connect(editLayer.InputBegan, function(i)
		if press(i) then
			dragInput, dragStart, dragN0 = i, V2(i.Position.X, i.Position.Y), getTargetN()
		end
	end)
	connect(UIS.InputChanged, function(i)
		if not dragInput or not move(i) then return end
		if not (i == dragInput or i.UserInputType == Enum.UserInputType.MouseMovement) then return end
		local d = V2(i.Position.X, i.Position.Y) - dragStart
		setTargetN(dragN0.X + d.X / SP.vp.X, dragN0.Y + d.Y / SP.vp.Y)
	end)
	connect(UIS.InputEnded, function(i)
		if i == dragInput or i.UserInputType == Enum.UserInputType.MouseButton1 then dragInput = nil end
	end)
	local refreshers = {}
	-- Перерисовка всех элементов панели Aim. В refreshers обязаны лежать ФУНКЦИИ:
	-- если туда попадёт карточка (таблица), вызов падал бы с «attempt to call a table value»
	-- прямо в рендер-шаге, и меню переставало отвечать. Проверка типа дешевле падения.
	local function refreshAll(anim)
		for _, fn in refreshers do
			if type(fn) == "function" then
				local ok, err = pcall(fn, anim)
				if not ok and not NX.warnRefresh then NX.warnRefresh = true warn("[Enkaisy] refresh error: " .. tostring(err)) end
			end
		end
	end
	local function paintQuick(anim)
		local o = A.Enabled
		quick.Visible = A.ShowButton and not editing
		qPaint(o, anim)
		if anim and quick.Visible then GLB.TWEEN.pulse(quick, 0.93, GLB.TWEEN.pop) end
	end
	table.insert(refreshers, paintQuick)
	paintQuick(false)
	local lockedModel, skipModel, skipUntil, switchTarget -- Target Lock
	local function setEnabled(state)
		A.Enabled = state
		if not state then currentTarget = nil; lockedModel = nil; rcsReset() end
		refreshAll(true)
	end
	movable(quick, quick, function() setEnabled(not A.Enabled) end, function() clampGui(quick) end)

	-- ===== UI папок Aim / Targets / Hitbox / FOV =====
	-- Правило навигации: одна папка = одна задача, похожие настройки стоят рядом.
	-- Speed, Smoothness и Sticker идут подряд; Multipoint и его части тела — в одной папке Aim;
	-- Hitbox и его размеры, вид и приоритет частей тела — в одной папке Hitbox.
	local scroll = new("ScrollingFrame", {
		Size = S(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.Mut, ScrollBarImageTransparency = 0.6,
		CanvasSize = U(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, page)
	new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, scroll)
	-- отступы, чтобы тонкие обводки карточек не обрезались краем прокрутки
	new("UIPadding", {
		PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2), PaddingRight = UDim.new(0, 8),
	}, scroll)
	local ord = 0
	local function nextOrder() ord += 1 return ord end
	local tgt = scroll -- текущая страница сборки: Aim / Targets / Hitbox / FOV

	local function section(text) sectionLabel(tgt, text, nextOrder()) end
	-- пояснение под разделом: серый текст во всю ширину, не карточка
	local function note(text, height)
		new("TextLabel", {
			Size = U(1, 0, 0, height or 40), BackgroundTransparency = 1, TextWrapped = true, LayoutOrder = nextOrder(),
			Text = text, TextColor3 = C.Mut, FontFace = GM, TextSize = 10, TextXAlignment = XL, TextYAlignment = Enum.TextYAlignment.Top,
		}, tgt)
	end

	-- список переключателей: {название, ключ, колбэк, описание}
	-- короткие без описаний — в 2 колонки, с описанием (или одиночные) — во всю ширину
	local function chips(list)
		local single = #list == 1
		for _, d in list do
			if d[4] then single = true end
		end
		local parent = tgt
		if not single then parent = chipGrid(tgt, nextOrder()) end
		for i, d in list do
			local key = d[2]
			local _, paint = toggleCard(parent, d[1], single and nextOrder() or i, function() return A[key] end, function(v)
				if d[3] then d[3](v) else A[key] = v end
			end, d[4])
			table.insert(refreshers, paint)
		end
	end

	local function cycle(text, key, options)
		local _, paint = cycleCard(tgt, text, nextOrder(), function() return A[key] end, function()
			local idx = table.find(options, A[key]) or 0
			A[key] = options[idx % #options + 1]
			currentTarget = nil
		end)
		table.insert(refreshers, paint)
	end

	local function cycleKeep(text, key, options) -- как cycle, но не сбрасывает текущую цель
		local _, paint = cycleCard(tgt, text, nextOrder(), function() return A[key] end, function()
			local idx = table.find(options, A[key]) or 0
			A[key] = options[idx % #options + 1]
		end)
		table.insert(refreshers, paint)
	end

	local aimSliderCards = {} -- [key] = карточка ползунка: гаснет при мгновенной наводке
	local function slider(title, key, min, max, step, decimals)
		local fmt = "%." .. (decimals or 0) .. "f"
		local card, paint = sliderCard(tgt, title, nextOrder(), min, max,
			function() return A[key] end,
			function(v) A[key] = math.clamp(tonumber(string.format("%.4f", v)), min, max) end,
			function(v) return string.format(fmt, v) end,
			step)
		aimSliderCards[key] = card
		table.insert(refreshers, paint)
	end

	-- ---------- Aim: сама наводка, захват цели, silent aim, точка наведения, диагностика ----------
	section("AIM ASSIST")
	chips({
		{"Aim on", "Enabled", setEnabled, "Включает наводку (то же, что кнопка AIM)"},
	})
	-- Наводка: три независимых ползунка подряд — скорость, плавность, удержание.
	slider("Aim speed", "Speed", 0.01, 1, 0.01, 2)
	slider("Aim smoothness", "Smoothness", 0, 1, 0.05, 2)
	slider("Sticker (hold on target)", "Sticker", 0, 1, 0.05, 2)
	-- Мгновенная наводка: ползунки скорости и плавности гаснут — они на неё не влияют
	local function dimAimCard(key, dim)
		local card = aimSliderCards[key]
		if not (card and card.Parent) then return end
		for _, d in card:GetDescendants() do
			-- подпись гасим, значение справа оставляем: видно, какое число выставлено
			if d:IsA("TextLabel") and d.Name ~= "Value" then d.TextTransparency = dim end
		end
	end
	local function paintInstant()
		local dim = A.InstantAim and 0.55 or 0
		dimAimCard("Speed", dim)
		dimAimCard("Smoothness", dim)
		-- предел угла имеет смысл только при включённой мгновенной наводке
		dimAimCard("InstantAimMax", A.InstantAim and 0 or 0.55)
	end
	api.paintInstant = paintInstant
	chips({{"Instant aim", "InstantAim", function(v) A.InstantAim = v; NX.turn = 0; paintInstant(); refreshAll(true) end,
		"Мгновенный доворот: цель в круге — прицел сразу на ней, без плавности и перелёта (Speed и Smoothness не работают)"}})
	slider("Instant aim angle (deg)", "InstantAimMax", 1, 180, 5, 0)
	chips({
		{"Auto predict", "AutoPredict"},
		{"Adv predict", "AdvPredict", nil, "Скорость, ускорение, прыжок/падение цели и падение пули (нужны BulletSpeed + BulletGravity)"},
		{"Float button", "ShowButton", function(v) A.ShowButton = v; paintQuick(true) end, "Плавающая кнопка AIM на экране"},
	})
	slider("Auto predict bias (ms)", "LeadBias", 0, 300, 5, 0)
	slider("Manual predict (sec)", "Prediction", 0, 0.6, 0.01, 2)
	slider("Aim max distance", "MaxDistance", 50, 2000, 25, 0)

	-- RCS живёт рядом с наводкой: это та же работа с камерой, но против отдачи.
	-- Ползунки гаснут, пока сам RCS выключен, — видно, что они на него не влияют.
	local rcsSlaves = {}
	local function paintRcs()
		local dim = A.Rcs and 0 or 0.55
		for _, card in rcsSlaves do
			if card.Parent then
				for _, d in card:GetDescendants() do
					-- гасим подпись, но не значение справа: видно, какое число выставлено
					if d:IsA("TextLabel") and d.Name ~= "Value" then d.TextTransparency = dim end
				end
			end
		end
	end
	section("RCS — RECOIL CONTROL")
	local _, paintRcsMaster = toggleCard(tgt, "RCS (recoil control)", nextOrder(), function() return A.Rcs end,
		function(v)
			A.Rcs = v
			if not v then rcsReset() end
			paintRcs()
			KB.refresh()
		end, "Возвращает камеру в точку прицела после отдачи и гасит увод ствола")
	table.insert(refreshers, paintRcsMaster)
	local suppressCard, paintRcsSuppress = toggleCard(tgt, "RCS suppress (no kick)", nextOrder(), function() return A.RcsSuppress end,
		function(v) A.RcsSuppress = v; if not v then rcsReset() end end,
		"Камера не уходит вверх при выстреле: отдача не отрисовывается")
	table.insert(refreshers, paintRcsSuppress)
	-- подавление без RCS не работает, поэтому его карточка тоже считается зависимой
	table.insert(rcsSlaves, suppressCard)
	-- 0% = RCS полностью выключен, 100% = снимает всю отдачу
	local strengthCard = sliderCard(tgt, "RCS strength", nextOrder(), 0, 1,
		function() return A.RcsStrength end,
		function(v) A.RcsStrength = math.clamp(tonumber(string.format("%.4f", v)), 0, 1) end,
		function(v) return string.format("%.0f%%", v * 100) end, 0.05)
	table.insert(rcsSlaves, strengthCard)
	local smoothCard = sliderCard(tgt, "RCS smoothness", nextOrder(), 0, 1,
		function() return A.RcsSmooth end,
		function(v) A.RcsSmooth = math.clamp(tonumber(string.format("%.4f", v)), 0, 1) end,
		function(v) return v < 0.01 and "instant" or string.format("%.2f", v) end, 0.05)
	table.insert(rcsSlaves, smoothCard)
	table.insert(refreshers, paintRcs)

	do
		local ok, err = pcall(function() TB.buildUI(tgt, nextOrder, refreshers) end)
		if not ok then warn("[Enkaisy] Triggerbot UI error: " .. tostring(err)) end
	end
	do
		local ok, err = pcall(function() KB.buildUI(tgt, nextOrder, refreshers) end)
		if not ok then warn("[Enkaisy] Keybinds UI error: " .. tostring(err)) end
	end

	section("TARGET LOCK")
	chips({
		{"Target lock", "TargetLock", function(v) A.TargetLock = v; lockedModel = nil end, "Держит цель; смена — кнопкой ниже"},
	})
	local switchBtn = button(scroll, "Switch locked target", {Size = U(1, 0, 0, 40), LayoutOrder = nextOrder()})
	on(switchBtn.Activated, function() if switchTarget then switchTarget() end end)
	slider("Lock release radius, px", "LockR", 5, 360, 5, 0)

	section("MULTIPOINT")
	chips({{"Multipoint", "Multipoint", nil, "Ищет видимую точку по краям хитбокса"}})
	note("Части тела, на которые переходить, если выбранная закрыта:", 28)
	chips({{"Edges (края)", "MPEdges"}, {"Head", "MPHead"}, {"Torso", "MPTorso"}, {"Arms", "MPArms"}, {"Legs", "MPLegs"}})


	section("AIM POINT")
	cycle("Aim center", "AimMode", {"Auto", "Center", "Touch", "Custom", "Crosshair"})
	local editBtn = button(scroll, "Edit aim point", {Size = U(1, 0, 0, 40), LayoutOrder = nextOrder()})
	on(editBtn.Activated, function() editTarget = "Aim"; paintEdit(); setEditing(true) end)
	note("Точка наведения — куда поворачивается камера. Круг FOV настраивается в папке FOV.", 28)

	section("DIAGNOSTICS")
	chips({{"Debug HUD", "DebugHUD"}})
	local testBtn = button(scroll, "Check coordinates", {Size = U(1, 0, 0, 40), LayoutOrder = nextOrder()})
	local selfLabel = new("TextLabel", {
		Size = U(1, 0, 0, 62), BackgroundTransparency = 1, TextWrapped = true, LayoutOrder = nextOrder(), Text = "",
		TextColor3 = C.Mut, FontFace = GM, TextSize = 10, TextXAlignment = XL, TextYAlignment = Enum.TextYAlignment.Top,
	}, scroll)
	on(testBtn.Activated, function() if runSelfTest then runSelfTest() end end)

	-- ---------- Targets: по кому целиться, проверки и фильтр моделей ----------
	tgt, ord = api.targetsPage or scroll, 0
	section("WHO TO TARGET")
	chips({
		{"Players", "TargetPlayers"}, {"NPCs", "TargetNPCs"},
		{"Team check (Aim)", "TeamCheck"}, {"Wall check", "WallCheck"},
	})
	chips({
		{"Ignore friends (Aim)", "IgnoreFriends", function(v)
			A.IgnoreFriends = v
			if v then GLB.checkFriendsNow() end
			currentTarget, lockedModel = nil, nil
		end, "Не наводиться на друзей из Roblox"},
	})
	section("TEAM EXCLUSIONS")
	note("Команды сканируются автоматически. Нажми Aim / Trigger / WH, чтобы запретить эту функцию для всей команды.", 34)
	GLB.buildTeamExclusionUI(tgt, nextOrder, function()
		currentTarget, lockedModel = nil, nil
		updAll()
		refreshAll(true)
	end)
	cycle("Target priority", "Priority", {"Crosshair", "Distance", "Lowest HP"})
	chips({{"Visibility from head", "VisFromHead"}})

	section("ФИЛЬТР NPC ПО ИМЕНИ")
	local frow = row(tgt, 40, 6, nextOrder())
	local fmode = button(frow, "", {Size = O(70, 40), LayoutOrder = 1})
	local ftext = new("TextBox", {
		Size = U(1, -76, 1, 0), BackgroundColor3 = C.Input, LayoutOrder = 2,
		Text = CFG.NpcText, PlaceholderText = "имена через запятую", TextColor3 = C.W,
		PlaceholderColor3 = C.Mut, FontFace = GM, TextSize = 12, ClearTextOnFocus = false,
	}, frow)
	Skin.field(ftext)
	local function paintFilter()
		local off = CFG.NpcFilter == "Off"
		fmode.Text = CFG.NpcFilter
		fmode.TextColor3 = off and C.Mut or C.W
	end
	on(fmode.Activated, function()
		local order = {"Off", "Only", "Hide"}
		CFG.NpcFilter = order[(table.find(order, CFG.NpcFilter) or 1) % 3 + 1]
		paintFilter()
		updAll()
	end)
	on(ftext.FocusLost, function()
		CFG.NpcText = ftext.Text
		parseWords()
		updAll()
	end)
	paintFilter()
	table.insert(refreshers, function() paintFilter(); ftext.Text = CFG.NpcText end)
	note("Only — только совпавшие, Hide — скрыть совпавших. Работает для NPC.", 28)

	section("TARGET MODELS / МОДЕЛИ ДЛЯ AIM И ESP")
	RIG.buildModelUI(tgt, nextOrder, refreshers, scanModels, pruneModels, updAll)
	local modelBox = new("TextBox", {
		Size = U(1, 0, 0, 40), BackgroundColor3 = C.Input, LayoutOrder = nextOrder(),
		Text = CFG.ModelNames, PlaceholderText = "Все модели / имена через запятую", TextColor3 = C.W,
		PlaceholderColor3 = C.Mut, FontFace = GM, TextSize = 12, ClearTextOnFocus = false,
	}, tgt)
	Skin.field(modelBox)
	new("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}, modelBox)
	on(modelBox.FocusLost, function()
		CFG.ModelNames = modelBox.Text
		pruneModels()
		scanModels()
		updAll()
	end)
	table.insert(refreshers, function() if not modelBox:IsFocused() then modelBox.Text = CFG.ModelNames end end)
	local modelPick = button(tgt, "Выбрать модель: все", {Size = U(1, 0, 0, 40), LayoutOrder = nextOrder()})
	modelPick.TextTruncate = Enum.TextTruncate.AtEnd
	local function paintModelPick()
		modelPick.Text = CFG.ModelNames:match("^%s*$") and "Выбрать модель: все" or ("Модель: " .. CFG.ModelNames)
	end
	on(modelPick.Activated, function()
		local paths, seen = {}, {}
		local function add(m)
			if m and m:IsDescendantOf(Workspace) and not seen[m] then
				seen[m] = true
				table.insert(paths, m:GetFullName())
			end
		end
		for _, player in Players:GetPlayers() do if player ~= LP then add(player.Character) end end
		for m in npcs do add(m) end
		table.sort(paths)
		local current = table.find(paths, CFG.ModelNames) or 0
		CFG.ModelNames = current < #paths and paths[current + 1] or ""
		modelBox.Text = CFG.ModelNames
		pruneModels()
		scanModels()
		updAll()
		paintModelPick()
	end)
	paintModelPick()
	table.insert(refreshers, paintModelPick)
	on(modelBox.FocusLost, paintModelPick)
	note("Кнопка перебирает найденные модели. Или введи имена/полный путь через запятую; пусто — все. Включи NPC отдельно в папках Targets и ESP.", 40)

	-- ---------- Hitbox: попадания, размеры, вид и приоритет частей тела ----------
	tgt, ord = api.hitboxPage or scroll, 0
	section("HITBOX")
	chips({
		{"Hitbox", "Hitbox", nil, "Расширяет попадание по всему телу цели (сервер ограничивает размер)"},
		{"Head hitbox", "HeadHitbox", nil, "Расширяет попадание по голове цели"},
	})
	slider("Hitbox size (studs)", "HitboxSize", 0, HB_BODY_MAX, 0.25, 2)
	slider("Head hitbox size (studs)", "HeadHitboxSize", 0, HB_HEAD_MAX, 0.25, 2)

	section("HITBOX ESP")
	do -- только вид: ни один из этих элементов не трогает HitboxSize / HeadHitboxSize и не влияет на попадания
		local presetPaint = function() end
		local function vslider(title, key, min, max, step, fmt)
			local _, paint = sliderCard(tgt, title, nextOrder(), min, max,
				function() return A[key] end,
				function(v) A[key] = math.clamp(tonumber(string.format("%.4f", v)), min, max); presetPaint() end,
				fmt, step)
			table.insert(refreshers, paint)
		end
		local function pct(v) return string.format("%d%%", math.floor(v * 100 + 0.5)) end
		chips({
			{"Hitbox ESP", "HitboxShow", nil, "Рисует хитбоксы целей (нужен включённый Hitbox или Head hitbox). Размеры - ползунки выше"},
		})
		local _, pp = cycleCard(tgt, "Visual preset", nextOrder(),
			function() return HBV.match(A) end,
			function()
				local idx = table.find(HBV.PRESET_ORDER, HBV.match(A)) or 0
				HBV.apply(A, HBV.PRESET_ORDER[idx % #HBV.PRESET_ORDER + 1])
				refreshAll(true)
			end)
		presetPaint = pp
		table.insert(refreshers, pp)
		chips({
			{"Show head", "HbvShowHead"},
			{"Show body", "HbvShowBody"},
			{"Only target", "HbvOnlyTarget", function(v) A.HbvOnlyTarget = v; A.HbvAll = not v; refreshAll(true) end},
			{"All targets", "HbvAll", function(v) A.HbvAll = v; A.HbvOnlyTarget = not v; refreshAll(true) end},
		})
		chips({
			{"Outline = fill color", "HbvOutMatch", function(v) A.HbvOutMatch = v; presetPaint() end, "Обводка берёт цвет заливки (голова / тело). Выкл - цвет Outline"},
			{"Capture color", "HbvCapture", nil, "Захваченная цель плавно меняет цвет на Locked (тело сильнее, голова слабее)"},
		})
		vslider("Hitbox transparency", "HbvAlpha", 0, 0.95, 0.05, pct)
		vslider("Fill transparency", "HbvFillAlpha", 0, 1, 0.02, pct)
		vslider("Outline thickness (px)", "HbvThick", 0, 4, 0.25, function(v) return string.format("%.2f", v) end)
		vslider("Distance limit (studs)", "HbvDist", 25, 1000, 25, function(v) return string.format("%d", math.floor(v + 0.5)) end)
		local tabRow = row(tgt, 30, 5, nextOrder())
		local tabs, curC, pickRefresh = {}, "Body", nil
		local function tabsPaint()
			for n, t in tabs do
				t.dot.BackgroundColor3 = hsv(A[HBV.COLKEYS[n]])
				colorTabSel(t, n == curC)
			end
			presetPaint()
		end
		for i, n in HBV.COLORDER do
			tabs[n] = colorTab(tabRow, n, U(1 / 4, -4, 1, 0), i, function() curC = n; pickRefresh() end)
		end
		local _card
		_card, pickRefresh = makePicker(tgt, nextOrder(), function() return A[HBV.COLKEYS[curC]] end, function() end, tabsPaint)
		pickRefresh()
		table.insert(refreshers, function() pickRefresh() end)
		note("Только вид: цвета, прозрачность, заливка и обводка не меняют размеры хитбоксов и попадания. Размеры - ползунки Hitbox size / Head hitbox size.", 40)
	end

	section("BODY PART PRIORITY")
	note("Первая включённая часть - основная. Кнопки: ★ сделать основной, ▲▼ очередь; переключатель - вкл/выкл. Основная закрыта - цель берётся на следующую доступную часть.", 40)
	local partPaint = {}
	local function partsChanged()
		V4.normalizeParts(A)
		NX.gen += 1
		for _, fn in partPaint do fn(true) end
	end
	local function partRank(slot)
		for i, s in ipairs(A.PartOrder) do
			if s == slot then return i end
		end
		return #A.PartOrder + 1
	end
	local function partMain(slot) -- в начало очереди и включить
		table.remove(A.PartOrder, partRank(slot))
		table.insert(A.PartOrder, 1, slot)
		A.PartOn[slot] = true
		partsChanged()
	end
	do
		local _, mp = cycleCard(tgt, "Main part", nextOrder(),
			function() return V4.NAMES[A.TargetPart] or A.TargetPart end,
			function()
				local i = table.find(V4.SLOTS, A.TargetPart) or 0
				partMain(V4.SLOTS[i % #V4.SLOTS + 1])
			end)
		table.insert(refreshers, mp)
		table.insert(partPaint, mp)
	end
	chips({
		{"Auto fallback", "PartFallback", function(v) A.PartFallback = v; NX.gen += 1 end, "Основная часть закрыта - цель на следующую доступную"},
		{"Return to main", "PartReturn", function(v) A.PartReturn = v; NX.gen += 1 end, "Основная часть снова доступна - вернуться к ней"},
	})
	local partBase = ord
	ord += 9 -- 8 рядов частей тела: LayoutOrder = partBase + место в очереди
	for _, slot in ipairs(V4.SLOTS) do
		local f = new("Frame", {Size = U(1, 0, 0, 40), BackgroundColor3 = C.Card}, tgt)
		rr(f, 11)
		outline(f)
		local sw, swPaint = makeSwitch(f)
		sw.AnchorPoint, sw.Position = V2(0, 0.5), U(0, 8, 0.5, 0)
		local rankLbl = new("TextLabel", {
			Size = O(18, 40), Position = O(66, 0), BackgroundTransparency = 1, Text = "", TextColor3 = C.Mut,
			FontFace = GB, TextSize = 11, Active = false,
		}, f)
		local nameLbl = new("TextLabel", {
			Size = U(1, -202, 1, 0), Position = O(86, 0), BackgroundTransparency = 1, Text = V4.NAMES[slot], TextColor3 = C.W,
			FontFace = GM, TextSize = 12, TextXAlignment = XL, TextTruncate = Enum.TextTruncate.AtEnd, Active = false,
		}, f)
		local hit = new("TextButton", {Size = O(64, 40), BackgroundTransparency = 1, Text = "", AutoButtonColor = false}, f)
		local starBtn, paintStar = Skin.iconAction(f, "Star", 0, {Name = "Primary", Size = O(32, 28), AnchorPoint = V2(1, 0.5), Position = U(1, -80, 0.5, 0), TextSize = 14})
		local upBtn, paintUp = Skin.iconAction(f, "Next", -90, {Name = "MoveUp", Size = O(32, 28), AnchorPoint = V2(1, 0.5), Position = U(1, -44, 0.5, 0), TextSize = 12})
		local dnBtn, paintDown = Skin.iconAction(f, "Next", 90, {Name = "MoveDown", Size = O(32, 28), AnchorPoint = V2(1, 0.5), Position = U(1, -8, 0.5, 0), TextSize = 12})
		local function paint(anim)
			local isOn = A.PartOn[slot] == true
			local rank = partRank(slot)
			f.LayoutOrder = partBase + rank
			swPaint(isOn, anim)
			local n = 0
			for _, s in ipairs(A.PartOrder) do
				if A.PartOn[s] then n += 1 end
				if s == slot then break end
			end
			local isMain = isOn and A.TargetPart == slot
			rankLbl.Text = not isOn and "·" or (isMain and "★" or tostring(n))
			rankLbl.TextColor3 = isMain and C.Acc or C.Mut
			nameLbl.TextColor3 = isOn and C.W or C.Mut
			paintStar(isMain and C.Acc or C.Mut, anim)
			paintUp(rank <= 1 and C.Hi or C.W, anim)
			paintDown(rank >= #A.PartOrder and C.Hi or C.W, anim)
		end
		on(hit.Activated, function()
			local nowOn = not A.PartOn[slot]
			if not nowOn then
				local cnt = 0
				for _, s in ipairs(A.PartOrder) do
					if A.PartOn[s] then cnt += 1 end
				end
				if cnt <= 1 then return end -- хотя бы одна часть должна остаться включённой
			end
			A.PartOn[slot] = nowOn
			partsChanged()
		end)
		on(starBtn.Activated, function() partMain(slot) end)
		on(upBtn.Activated, function()
			local r = partRank(slot)
			if r > 1 then
				A.PartOrder[r], A.PartOrder[r - 1] = A.PartOrder[r - 1], A.PartOrder[r]
				partsChanged()
			end
		end)
		on(dnBtn.Activated, function()
			local r = partRank(slot)
			if r < #A.PartOrder then
				A.PartOrder[r], A.PartOrder[r + 1] = A.PartOrder[r + 1], A.PartOrder[r]
				partsChanged()
			end
		end)
		paint(false)
		table.insert(refreshers, paint)
		table.insert(partPaint, paint)
	end
	local resetParts = button(tgt, "Reset body part priority", {Size = U(1, 0, 0, 40), LayoutOrder = nextOrder()})
	on(resetParts.Activated, function()
		A.PartOrder, A.PartOn, A.TargetPart = deepCopy(DEF.AIM.PartOrder), deepCopy(DEF.AIM.PartOn), DEF.AIM.TargetPart
		partsChanged()
	end)

	-- ---------- FOV: круг, его вид, положение, динамический радиус и анимация цели ----------
	-- Размер круга = область выбора цели. Позиция круга (CircleX/Y) не связана с точкой наведения (AimX/Y),
	-- пока выключено «Circle = aim area»: двигается только рисунок.
	do
		tgt, ord = api.fovPage or scroll, 0
		section("VISIBILITY")
		chips({
			{"FOV circle", "ShowFOV", nil, "Показывать круг, пока Aim включён"},
			{"Fill circle", "FovFill", nil, "Заливка внутри круга"},
			{"Highlight on target", "FovTarget", nil, "Круг зеленеет, когда цель захвачена"},
		})
		do
			local okI, errI = pcall(function() IRTERCore.buildUI(tgt, nextOrder, refreshers) end)
			if not okI then warn("[Enkaisy] IRTERCore UI error: " .. tostring(errI)) end
		end
		section("SIZE AND LOOK")
		do
			-- диаметр в пикселях: сразу видно реальный размер круга на экране
			local _, paint = sliderCard(tgt, "FOV Size (diameter, px)", nextOrder(), 5, 360,
				function() return A.FovR * 2 end,
				function(v) A.FovR = math.clamp(v / 2, 5, 360) end,
				function(v) return string.format("%d px", math.floor(v + 0.5)) end,
				1)
			table.insert(refreshers, paint)
		end
		slider("FOV Transparency", "FovAlpha", 0, 1, 0.05, 2)
		slider("FOV Thickness", "CircleThick", 0.5, 6, 0.5, 1)
		slider("Fill Transparency", "FovFillAlpha", 0, 1, 0.02, 2)

		-- цвет круга: рядом с размером и прозрачностью, потому что это тоже внешний вид
		section("FOV COLOR")
		local FOVCOL = {{0, 0, 0.94}, {0.33, 0.75, 0.9}, {0, 0.8, 0.95}, {0.52, 0.8, 1}, {0.14, 0.85, 1}, {0.8, 0.6, 1}}
		local srow = row(tgt, 40, 8, nextOrder())
		local fovPicker, fovRefresh
		for i, p in FOVCOL do
			local b = Skin.swatch(srow, i, #FOVCOL, Color3.fromHSV(p[1], p[2], p[3]))
			connect(b.Activated, function()
				A.FovCol = {h = p[1], s = p[2], v = p[3]}
				fovRefresh()
			end)
		end
		fovPicker, fovRefresh = makePicker(tgt, nextOrder(), function() return A.FovCol end, function() end, nil)
		fovRefresh()
		table.insert(refreshers, function() fovRefresh() end)

		section("POSITION (VISUAL ONLY)")
		chips({{"Circle = aim area", "CircleFollow", function(v)
			if v then A.CircleFollow = true else unlinkCircle() end
		end, "Выкл — круг двигается отдельно, точка наведения не меняется"}})
		local editCircle = button(tgt, "Edit circle position", {Size = U(1, 0, 0, 40), LayoutOrder = nextOrder()})
		connect(editCircle.Activated, function()
			editTarget = "Circle"
			paintEdit()
			setEditing(true)
		end)
		local centerCircle = button(tgt, "Reset circle to center", {Size = U(1, 0, 0, 40), LayoutOrder = nextOrder()})
		connect(centerCircle.Activated, function()
			unlinkCircle()
			A.CircleX, A.CircleY = 0.5, 0.5
		end)
		note("Размер круга задаёт и область выбора цели. Позиция круга — только визуал, пока он не связан с точкой наведения.", 40)

		section("DYNAMIC FOV")
		chips({
			{"Dynamic FOV", "DynFov", nil, "Радиус круга и выбора цели меняется с дистанцией до цели"},
			{"Invert (far = bigger)", "DynInvert", nil, "Выкл: ближе - больше радиус; вкл: дальше - больше"},
		})
		cycleKeep("Change mode", "DynMode", {"Smooth", "Linear"})
		slider("Min radius, px", "DynMin", 5, 360, 5, 0)
		slider("Max radius, px", "DynMax", 5, 360, 5, 0)
		slider("Start distance (studs)", "DynNear", 0, 1000, 5, 0)
		slider("Max-change distance (studs)", "DynFar", 10, 2000, 10, 0)
		slider("Smoothing (higher = smoother)", "DynSmooth", 0, 0.95, 0.05, 2)
		NX.radLbl = new("TextLabel", {
			Size = U(1, 0, 0, 34), BackgroundTransparency = 1, TextWrapped = true, LayoutOrder = nextOrder(), Text = "",
			TextColor3 = C.W, FontFace = GM, TextSize = 11, TextXAlignment = XL, TextYAlignment = Enum.TextYAlignment.Top,
		}, tgt)

		section("TARGET ANIMATION")
		chips({
			{"Target animation", "TargetAnim", function(v) A.TargetAnim = v; if not v then NX.animReset() end end, "Индикатор цели: появление, переключение, захват, потеря"},
			{"Capture effect", "AnimLock", nil, "Вспышка и сжатие при захвате и смене цели"},
			{"Lose effect", "AnimLose", nil, "Красное расширение при потере цели"},
		})
		cycleKeep("Animation style", "AnimStyle", {"Ring", "Square", "Dot"})
		slider("Animation speed", "AnimSpeed", 0.25, 3, 0.05, 2)
		local demoBtn = button(tgt, "Preview animation", {Size = U(1, 0, 0, 40), LayoutOrder = nextOrder()})
		on(demoBtn.Activated, function() NX.demo = os.clock() end)
	end

	-- ===== Координаты и точка наведения =====
	-- Всё считается в ОДНОМ пространстве: экран (viewport), пиксели, (0,0) — левый верхний угол экрана.
	-- Это пространство camera.ViewportSize / WorldToViewportPoint / ViewportPointToRay / GetMouseLocation и
	-- AbsolutePosition объектов в ScreenGui с IgnoreGuiInset (наш оверлей). Круг ставится в ДОЛЯХ оверлея (Scale),
	-- поэтому DPI, UIScale, вырез экрана и соотношение сторон его не смещают.
	-- В настройках: позиции — доли экрана (0..1), радиусы — % короткой стороны экрана.
	-- SP.aim (логика) и SP.circle (визуал) независимы: круг идёт за SP.aim только пока CircleFollow = true.

	-- прицел самой игры (только режим Crosshair): GuiObject с именем Crosshair/Reticle или тегом "Crosshair"
	local xhObj, xhT = nil, 0
	local function chainVisible(o)
		local cur = o
		while cur and not cur:IsA("LayerCollector") do
			if cur:IsA("GuiObject") and not cur.Visible then return false end
			cur = cur.Parent
		end
		return cur ~= nil and cur.Enabled
	end
	local function findCrosshair()
		local t = os.clock()
		if xhObj and xhObj.Parent and t - xhT < 1 then
			if chainVisible(xhObj) then return xhObj end
			return nil
		end
		if t - xhT < 1 then return nil end
		xhT, xhObj = t, nil
		local pg = LP:FindFirstChildOfClass("PlayerGui")
		if not pg then return nil end
		for _, o in pg:GetDescendants() do
			if o:IsA("GuiObject") and o.AbsoluteSize.X > 0 and o.AbsoluteSize.X < 150
				and not o:IsDescendantOf(og) and not o:IsDescendantOf(gui) and not o:IsDescendantOf(probeGui)
				and not (KB and KB.gui and o:IsDescendantOf(KB.gui))
				and not (IRTERCore and ((IRTERCore.topGui and o:IsDescendantOf(IRTERCore.topGui))
					or (IRTERCore.inGameGui and o:IsDescendantOf(IRTERCore.inGameGui))
					or (IRTERCore.tbTopGui and o:IsDescendantOf(IRTERCore.tbTopGui))
					or (IRTERCore.tbInGameGui and o:IsDescendantOf(IRTERCore.tbInGameGui))))
				and chainVisible(o) then
				local n = o.Name:lower()
				if n:find("crosshair") or n:find("reticle") or CS:HasTag(o, "Crosshair") then
					xhObj = o
					break
				end
			end
		end
		return xhObj
	end
	-- Центр чужого GuiObject в координатах экрана. Что именно движок кладёт в AbsolutePosition (с инсетом или без)
	-- проверяем на probe: истинный сдвиг начала координат ScreenGui минус то, что показывает probe.
	local function crosshairPoint()
		local o = findCrosshair()
		if not o then return nil end
		local sg = o:FindFirstAncestorWhichIsA("ScreenGui")
		local offset = V2(0, 0)
		if sg and not sg.IgnoreGuiInset then
			offset = GuiService:GetGuiInset() - probe.AbsolutePosition
		end
		return o.AbsolutePosition + o.AbsoluteSize / 2 + offset
	end

	-- ТОЧКА НАВЕДЕНИЯ в пикселях экрана
	local function resolveAimPoint(v)
		local center = V2(v.X / 2, v.Y / 2)
		local mode, p = A.AimMode, nil
		if mode == "Center" then
			p = center
		elseif mode == "Custom" then
			p = V2(v.X * A.AimX, v.Y * A.AimY)
		elseif mode == "Touch" then
			p = lastTouchN and V2(v.X * lastTouchN.X, v.Y * lastTouchN.Y) or center
		elseif mode == "Crosshair" then
			p = crosshairPoint() or center
		else -- Auto: свободная мышь на ПК = курсор; телефон (TouchEnabled), Shift Lock, первое лицо = центр экрана
			p = center
			if not UIS.TouchEnabled and UIS.MouseEnabled and UIS.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
				local m = UIS:GetMouseLocation()
				if m.X >= 0 and m.Y >= 0 and m.X <= v.X and m.Y <= v.Y then p = m end
			end
		end
		return V2(math.clamp(p.X, 0, v.X), math.clamp(p.Y, 0, v.Y))
	end

	-- единственное место, где считаются экранные координаты и радиусы; вызывается раз в кадр
	updateSpace = function()
		local v = camera.ViewportSize
		if v.X < 2 or v.Y < 2 then return false end
		SP.vp = v
		-- радиусы уже в пикселях: никакого пересчёта от диагонали экрана
		SP.fov, SP.lock = ((A.DynFov or NX.dynBack) and NX.dynR or A.FovR), A.LockR
		SP.aim = resolveAimPoint(v)
		SP.circle = A.CircleFollow and SP.aim or V2(v.X * A.CircleX, v.Y * A.CircleY)
		return true
	end

	-- ВИЗУАЛ: только читает SP, ничего в логике не меняет
	local function drawOverlay(now)
		local v = SP.vp
		local showCircle = editing or (A.Enabled and A.ShowFOV) or now < testUntil or (previewFov and A.ShowFOV)
		if IRTERCore.inited then
			IRTERCore:UpdateState(showCircle, SP.circle, SP.fov, v)
		else
			setp(fov, "Visible", showCircle)
			if showCircle then
				-- квадрат в пикселях: ширина всегда равна высоте, при любом разрешении и соотношении сторон
				local d = math.max(4, 2 * SP.fov)
				setp(fov, "Size", O(d, d))
				setp(fov, "Position", S(SP.circle.X / v.X, SP.circle.Y / v.Y))
			end
		end
		local showMark = editing or (A.Enabled and A.ShowFOV and not A.CircleFollow) or now < testUntil
		aimMark.Visible = showMark
		if showMark then aimMark.Position = S(SP.aim.X / v.X, SP.aim.Y / v.Y) end
	end

	-- Проверка на устройстве: кнопка Check coordinates (вкладка Aim)
	runSelfTest = function()
		testUntil = os.clock() + 3
		task.spawn(function()
			task.wait(0.3) -- пусть цикл отрисует круг и движок пересчитает AbsolutePosition
			if not updateSpace() then selfLabel.Text = "Экран ещё не готов, повтори" return end
			local v = SP.vp
			local ray = camera:ViewportPointToRay(SP.aim.X, SP.aim.Y)
			local back = camera:WorldToViewportPoint(ray.Origin + ray.Direction.Unit * 100)
			local eProj = (V2(back.X, back.Y) - SP.aim).Magnitude
			local ov = og.AbsoluteSize
			local eOv = (ov - v).Magnitude
			local cc = fov.AbsolutePosition + fov.AbsoluteSize / 2
			local eCenter = (cc - SP.circle).Magnitude
			local eRad = math.abs(fov.AbsoluteSize.X / 2 - SP.fov)
			local ok = eProj < 1.5 and eOv < 1.5 and eCenter < 1.5 and eRad < 1.5
			local text = string.format(
				"%s\nэкран %.0f×%.0f, оверлей %.0f×%.0f (Δ%.1f px), проекция aim Δ%.1f px\nкруг: центр Δ%.1f px, радиус %.1f px (Δ%.1f), aim %.0f,%.0f",
				ok and "OK: круг и область совпадают" or "ОШИБКА: есть расхождение", v.X, v.Y, ov.X, ov.Y, eOv, eProj,
				eCenter, SP.fov, eRad, SP.aim.X, SP.aim.Y)
			selfLabel.Text, selfLabel.TextColor3 = text, ok and C.On or C.Off
			print("[Enkaisy] " .. text:gsub("\n", " | "))
		end)
	end

	setEditing = function(s)
		if s == editing then return end
		editing = s
		editLayer.Visible, editBar.Visible = s, s
		dragInput = nil
		currentTarget = nil
		refreshAll(false)
		if api and api.menu then api.menu(not s) end
	end

	local function isActive()
		if not A.Enabled then return false end
		if A.HoldToAim and not UIS.TouchEnabled then
			return UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
		end
		return true
	end

	local function isTeammate(plr, feature)
		if GLB.teamExcluded(plr, feature or "Aim") then return true end
		if not A.TeamCheck then return false end
		return plr.Team ~= nil and LP.Team ~= nil and plr.Team == LP.Team
	end

	-- единый обход целей: игроки (стандартные и кастомные модели игроков через RIG.playerOf) + NPC + тегированные модели
	local function eachTarget(fn, feature)
		local seen = {}
		feature = feature or "TargetAim"
		local teamFeature = feature == "TargetTrigger" and "Trigger" or feature == "TargetWH" and "WH" or "Aim"
		for _, plr in Players:GetPlayers() do
			if plr ~= LP and pv(plr, feature, A.TargetPlayers) and not isTeammate(plr, teamFeature)
				and not GLB.isIgnoredFriend(plr) and plr.Character and RIG.matches(plr.Character) then
				seen[plr.Character] = true
				fn(plr.Character)
			end
		end
		for m in npcs do
			if m.Parent and not seen[m] and m ~= LP.Character and RIG.characterLike(m) and RIG.matches(m) then
				local cp = RIG.playerOf(m)
				if cp then
					if cp ~= LP and pv(cp, feature, A.TargetPlayers) and not isTeammate(cp, teamFeature) and not GLB.isIgnoredFriend(cp) then
						seen[m] = true
						fn(m)
					end
				elseif A.TargetNPCs then
					seen[m] = true
					fn(m)
				end
			end
		end
		if A.TargetNPCs or A.TargetPlayers or GLB.hasPlayerTargetOverride(feature) then
			for m in tagged do
				if m:IsA("Model") and m:IsDescendantOf(Workspace) and not seen[m] and m ~= LP.Character
					and RIG.characterLike(m) and RIG.matches(m) then
					local cp = RIG.playerOf(m)
					if cp then
						if cp ~= LP and pv(cp, feature, A.TargetPlayers) and not isTeammate(cp, teamFeature) and not GLB.isIgnoredFriend(cp) then
							seen[m] = true
							fn(m)
						end
					elseif A.TargetNPCs then
						seen[m] = true
						fn(m)
					end
				end
			end
		end
	end

	-- ближайшая к прицелу цель (опорная дистанция для Dynamic FOV, пока цель не выбрана); пересчёт ~8 раз в секунду
	NX.nearest = function(now)
		if now - NX.nearT < 0.12 then return NX.nearD end
		NX.nearT, NX.nearD = now, nil
		local best = math.max(A.DynMin, A.DynMax) -- радиус в пикселях
		local camPos = camera.CFrame.Position
		eachTarget(function(model)
			local root = RIG.root(model)
			if not RIG.alive(model) or not root or model == LP.Character then return end
			local d = (root.Position - camPos).Magnitude
			if d > A.MaxDistance then return end
			local sp, vis = camera:WorldToViewportPoint(root.Position)
			if not vis then return end
			local sd = (V2(sp.X, sp.Y) - SP.aim).Magnitude
			if sd < best then best, NX.nearD = sd, d end
		end)
		return NX.nearD
	end

	-- ===== Checks: цели, которые нужно игнорировать =====
	-- Invulnerable: ForceField или атрибут Invulnerable = true на модели
	-- Flash: атрибут Flashed = true на модели цели (вашу флеш-механику выставляйте на сервере)
	-- Smoke: атрибут InSmoke = true на модели ИЛИ линия до цели пересекает Part с тегом "SmokeCloud" (CanQuery = true)
	-- точка, из которой реально летит пуля (голова); иначе камера
	local function eyePos()
		if A.VisFromHead then
			local h = LP.Character and LP.Character:FindFirstChild("Head")
			if h then return h.Position end
		end
		return camera.CFrame.Position
	end
	-- (раньше пропускался случай, когда луч попадал во вложенную Model внутри персонажа — триггер считал это «не humanoid»)
	local function humModel(inst)
		return inst and RIG.fromPart(inst)
	end

	local function getTargetPart(model, feature)
		if not model or not model:IsA("Model") or model == LP.Character then return nil end
		if not RIG.matches(model) or not RIG.characterLike(model) or not RIG.alive(model) then return nil end
        local player = RIG.playerOf(model)
	if player then
		if player == LP or isTeammate(player, feature or "Aim") or GLB.isIgnoredFriend(player) then return nil end
	elseif not A.TargetNPCs then
            return nil
        end
		-- v4.0 Body Part Priority: основная часть, затем запасные по очереди
		return NX.resolve(model)
	end

	local function getLead()
		return A.AutoPredict and autoLead or A.Prediction
	end

	-- ===== Multipoint: ищем видимую точку по краям хитбокса (голова, плечи, кастомные риги) =====
	local scanCache = setmetatable({}, {__mode = "k"})
	local GROUPS = {
		Head = V4.ALIAS.Head,
		Torso = RIG.BODY_NAMES,
		Arms = {"LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand", "Left Arm", "Right Arm", "LArm", "RArm", "LeftArm", "RightArm"},
		Legs = {"LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot", "Left Leg", "Right Leg", "LLeg", "RLeg", "LeftLeg", "RightLeg"},
	}
	local GROUP_ORDER = {{"Head", "MPHead"}, {"Torso", "MPTorso"}, {"Arms", "MPArms"}, {"Legs", "MPLegs"}}
	local EDGES = {{0, 0, 0}, {0.4, 0, 0}, {-0.4, 0, 0}, {0, 0.4, 0}, {0, -0.4, 0}}
	local CENTER = {{0, 0, 0}}
	-- порядок: выбранная часть (центр + края), затем включённые запасные части тела.
	-- Если выбрана голова, а видны только ноги и включено "MP legs", прицел уйдёт на ноги.
	local function scanPoint(model, part)
		local now = os.clock()
		local c = scanCache[model]
		if c and c.part == part and now - c.t < 0.05 then return c.pos end
		local origin = eyePos()
		local pts = {}
		local function add(p, offsets)
			local cf, sz = p.CFrame, p.Size
			for _, o in offsets do table.insert(pts, cf * Vector3.new(o[1] * sz.X, o[2] * sz.Y, o[3] * sz.Z)) end
		end
		add(part, A.MPEdges and EDGES or CENTER)
		for _, g in GROUP_ORDER do
			if A[g[2]] then
				local offs = (A.MPEdges and (g[1] == "Head" or g[1] == "Torso")) and EDGES or CENTER
				for _, name in GROUPS[g[1]] do
					local p = RIG.part(model, name)
					if p and p:IsA("BasePart") and p ~= part then add(p, offs) end
				end
			end
		end
		local found
		for _, pt in pts do
			local r = Workspace:Raycast(origin, pt - origin, rayParams)
			if r and r.Instance:IsDescendantOf(model) then
				found = pt
				break
			end
		end
		scanCache[model] = {t = now, part = part, pos = found}
		return found
	end

	-- ===== v4.0 Body Part Priority =====
	-- Очередь: A.PartOrder + A.PartOn; основная часть = первая включённая (A.TargetPart всегда равен ей).
	-- Часть "доступна", если существует и (при Wall check) видна: тогда при закрытой основной берётся следующая.
	-- Выбор кэшируется на 0.06 с на модель (лучи не летят на каждый вызов); любая смена настроек сбрасывает кэш (NX.gen).
	local partState = setmetatable({}, {__mode = "k"})
	local function slotPart(model, slot)
		for _, n in ipairs(V4.ALIAS[slot]) do
			local p = RIG.part(model, n)
			if p then return p end
		end
		return nil
	end
	-- 3-шаговый пробивной WallCheck: пропускает невидимые неколлизионные барьеры, аксессуары и трупы, но останавливается на реальных стенах
	NX.visParams = RaycastParams.new()
	NX.visParams.FilterType = Enum.RaycastFilterType.Exclude
	NX.visParams.IgnoreWater = true
	NX.rayVisible = function(model, targetPos)
		local o = eyePos()
		local dir = targetPos - o
		if dir.Magnitude < 0.05 then return true end
		local r = Workspace:Raycast(o, dir, rayParams)
		if not r then return false end
		if r.Instance:IsDescendantOf(model) then return true end
		local excl
		for _ = 1, 2 do
			local inst = r.Instance
			local hitMdl = humModel(inst)
			local pierce = (hitMdl and hitMdl ~= model and not RIG.alive(hitMdl))
				or (inst:IsA("BasePart") and not inst.CanCollide and (inst.Transparency >= 0.95 or inst:FindFirstAncestorOfClass("Accessory") ~= nil))
			if not pierce then return false end
			if not excl then
				excl = LP.Character and {LP.Character} or {}
			end
			table.insert(excl, hitMdl or inst)
			NX.visParams.FilterDescendantsInstances = excl
			r = Workspace:Raycast(o, dir, NX.visParams)
			if not r then return false end
			if r.Instance:IsDescendantOf(model) then return true end
		end
		return false
	end

	-- при Multipoint видимость проверяет сам Multipoint (он тоже умеет переходить на запасные группы тела)
	local function partAvailable(model, p)
		if not A.WallCheck then return true end
		if A.Multipoint then return scanPoint(model, p) ~= nil end
		return NX.rayVisible(model, p.Position)
	end
	NX.resolve = function(model)
		local now = os.clock()
		local st = partState[model]
		if st and st.gen ~= NX.gen then st = nil end
		if st and now - st.t < 0.06 and st.part and st.part.Parent then return st.part end
		local fb = A.PartFallback
		local chosen, chosenRank, first, firstRank, rank = nil, 0, nil, 0, 0
		for _, s in ipairs(A.PartOrder) do
			if A.PartOn[s] then
				rank += 1
				local p = slotPart(model, s)
				if p then
					if not first then first, firstRank = p, rank end
					if not fb or partAvailable(model, p) then
						chosen, chosenRank = p, rank
						break
					end
				end
			end
		end
		if not chosen then chosen, chosenRank = first, firstRank end -- ничего не доступно: основная существующая часть (дальше отсеет проверка видимости)
		if not chosen then chosen, chosenRank = RIG.root(model), 99 end
		local prev = st and st.part and st.part.Parent and st or nil
		if prev and chosen ~= prev.part then
			if fb and chosenRank < prev.rank then
				-- вернулась более приоритетная часть: Return to main возвращает цель на неё (с задержкой 0.15 с против мерцания),
				-- без Return to main цель остаётся на запасной части, пока та доступна
				local hold = true
				if A.PartReturn then
					prev.up = prev.up or now
					hold = now - prev.up < 0.15
				end
				if hold and partAvailable(model, prev.part) then chosen, chosenRank = prev.part, prev.rank end
			else
				prev.up = nil
			end
		elseif prev then
			prev.up = nil
		end
		st = prev or {}
		st.gen, st.t, st.part, st.rank = NX.gen, now, chosen, chosenRank
		partState[model] = st
		return chosen
	end

	-- ===== Кинематика цели =====
	-- Скорость и ускорение берутся из ИЗМЕНЕНИЯ ПОЗИЦИИ (сглаженно), а не только из AssemblyLinearVelocity:
	-- у чужих персонажей на клиенте она часто равна 0 или шумит (CFrame-движение, интерполяция) — поэтому предикт «не работал».
	-- Холодный старт (цель ещё не отслеживалась) берёт скорость движка; дальше работает трекер.
	local trk = setmetatable({}, {__mode = "k"})
	local function trackPart(part)
		local now, pos = os.clock(), part.Position
		local k = trk[part]
		local ev = part.AssemblyLinearVelocity
		if ev.Magnitude > 150 then ev = Vector3.zero end
		if not k then
			k = {p = pos, t = now, v = ev, a = Vector3.zero, warm = false}
			trk[part] = k
			return k
		end
		local dt = now - k.t
		if dt < 0.012 then return k end -- в одном кадре второй раз не считаем
		if dt > 0.4 then -- цель давно не обновлялась: начинаем заново
			k.p, k.t, k.v, k.a, k.warm = pos, now, ev, Vector3.zero, false
			return k
		end
		local raw = (pos - k.p) / dt
		if raw.Magnitude > 220 then -- телепорт / респавн
			k.p, k.t, k.v, k.a, k.warm = pos, now, Vector3.zero, Vector3.zero, false
			return k
		end
		-- позиция почти не меняется, а движок сообщает о движении — верим движку
		if raw.Magnitude < 0.3 and ev.Magnitude > 1 then raw = ev end
		local nv = k.v:Lerp(raw, 1 - math.exp(-dt / 0.06))
		local an = (nv - k.v) / dt
		if an.Magnitude > 80 then an = an.Unit * 80 end
		k.a = k.a:Lerp(an, 1 - math.exp(-dt / 0.15))
		k.v, k.p, k.t, k.warm = nv, pos, now, true
		return k
	end

	-- «в воздухе»: под целью на ближайших 8 студах нет земли (FloorMaterial у чужих гуманоидов ненадёжен)
	local groundRP, groundModel = RaycastParams.new(), nil
	groundRP.FilterType = Enum.RaycastFilterType.Exclude
	local function groundBelow(part, len)
		local model = part.Parent
		if groundModel ~= model then
			groundModel = model
			groundRP.FilterDescendantsInstances = {model, LP.Character}
		end
		return Workspace:Raycast(part.Position, Vector3.new(0, -len, 0), groundRP)
	end

	-- Basic predict: линейная экстраполяция (на земле вертикаль не экстраполируем — шаги и неровности дают шум)
	local function basicPoint(part, pos)
		local lead = getLead()
		if lead <= 0 then return pos end
		local v = trackPart(part).v
		if v.Magnitude > 80 then v = v.Unit * 80 end
		if not groundBelow(part, 8) then
			-- в воздухе: параболу не строим, но и не уводим точку под землю
			v = Vector3.new(v.X, math.clamp(v.Y, -40, 40), v.Z)
		else
			v = Vector3.new(v.X, 0, v.Z)
		end
		local d = v * lead
		if d.Magnitude > 50 then d = d.Unit * 50 end
		return pos + d
	end

	-- ===== Advanced prediction: скорость + ускорение + прыжок/падение + Bullet Drop + стрейфы =====
	-- Атрибуты Tool: BulletSpeed (стадов/с) и BulletGravity (стадов/с^2), те же, что использует сервер.
	-- ВАЖНО: сервер проверяет попадание МГНОВЕННО вдоль всей дуги пули (цель за время полёта не двигается),
	-- поэтому на время полёта цель опережать нельзя — это давало перелёт. Упреждение = только задержка сети (getLead),
	-- а время полёта нужно лишь для компенсации падения пули. Для игр с настоящими снарядами поставь true.
	local ADV_FLIGHT_LEAD = false
	local function advancedPoint(part, pos)
		local k = trackPart(part)
		local vel = k.v
		if vel.Magnitude > 80 then vel = vel.Unit * 80 end
		local ground = groundBelow(part, 8)
		local airborne = ground == nil
		local ch = LP.Character
		local head = ch and ch:FindFirstChild("Head")
		local origin = head and head.Position or camera.CFrame.Position
		local tool = ch and ch:FindFirstChildOfClass("Tool")
		local speed = tool and tool:GetAttribute("BulletSpeed")
		local grav = tool and tool:GetAttribute("BulletGravity")
		local hasSpeed = type(speed) == "number" and speed > 0
		local flatV = Vector3.new(vel.X, 0, vel.Z)
		local flatA = k.warm and Vector3.new(k.a.X, 0, k.a.Z) or Vector3.zero
		if flatA.Magnitude > 40 then flatA = flatA.Unit * 40 end
		-- стрейф / разворот: заметное ускорение против движения — экстраполяцию укорачиваем
		local strafeK = 1
		if flatV.Magnitude > 3 and flatA.Magnitude > 12 and flatA.Unit:Dot(flatV.Unit) < -0.3 then strafeK = 0.55 end
		local g, lead = Workspace.Gravity, getLead()
		local useFlight = ADV_FLIGHT_LEAD and hasSpeed
		local target = pos
		for _ = 1, useFlight and 3 or 1 do
			local flight = useFlight and (target - origin).Magnitude / speed or 0
			local t = math.clamp((flight + lead) * strafeK, 0, 1.2)
			-- горизонталь: скорость + затухающее ускорение (ходьба разгоняется почти мгновенно, полный a·t²/2 давал бы перелёт)
			local dxz = flatV * t + 0.25 * flatA * t * t
			local dy = airborne and (vel.Y * t - 0.5 * g * t * t) or 0
			local d = Vector3.new(dxz.X, dy, dxz.Z)
			if d.Magnitude > 60 then d = d.Unit * 60 end
			target = pos + d
		end
		-- падающая цель приземляется: не целимся под землю
		if airborne and target.Y < pos.Y then
			local land = Workspace:Raycast(pos, Vector3.new(0, -120, 0), groundRP)
			if land then
				local rest = part.Name == "Head" and 4.6 or 3.1
				target = Vector3.new(target.X, math.max(target.Y, land.Position.Y + rest), target.Z)
			end
		end
		-- падение пули: как на сервере, дуга только если заданы И BulletSpeed, И BulletGravity (иначе мгновенный луч)
		if hasSpeed and type(grav) == "number" and grav > 0 then
			local base = target
			for _ = 1, 3 do -- время полёта до уже приподнятой точки (сервер: pos = dir*v*t - g*t²/2)
				local f = (target - origin).Magnitude / speed
				target = base + Vector3.new(0, 0.5 * grav * f * f, 0)
			end
		end
		return target
	end

	local function getAimPoint(part)
		local pos = part.Position
		if A.Multipoint then
			local model = humModel(part)
			pos = model and scanPoint(model, part) or pos
		end
		if A.AdvPredict then return advancedPoint(part, pos) end
		return basicPoint(part, pos)
	end

	local function isVisible(model, part)
		if not A.WallCheck then return true end
		if A.Multipoint then return scanPoint(model, part) ~= nil end
		return NX.rayVisible(model, part.Position)
	end

	-- byPrio: вернуть оценку по выбранному приоритету (в масштабе радиуса), иначе расстояние до прицела в px
	local function evaluate(model, part, radius, byPrio)
		local dist = (part.Position - camera.CFrame.Position).Magnitude
		if dist > A.MaxDistance then return nil end
		local sp, onScreen = camera:WorldToViewportPoint(part.Position)
		if not onScreen then return nil end
		local sd = (V2(sp.X, sp.Y) - SP.aim).Magnitude
		local lim = radius or SP.fov
		if sd > lim then return nil end
		if not isVisible(model, part) then return nil end
		if byPrio and A.Priority ~= "Crosshair" then
			if A.Priority == "Distance" then
				return dist / math.max(A.MaxDistance, 1) * lim * 0.999 + sd * 0.001
			end
			local hpNow, hpMax = RIG.health(model)
			if hpNow ~= nil then
				return math.clamp(hpNow / math.max(hpMax or 100, 1), 0, 1) * lim * 0.999 + sd * 0.001
			end
		end
		return sd
	end

	local bestPart, bestDistance = nil, 0
	local function consider(model)
		if model == skipModel and os.clock() < skipUntil then return end
		local part = getTargetPart(model)
		if not part or part == currentTarget then return end
		local d = evaluate(model, part, nil, true)
		if d and d < bestDistance then
			bestDistance, bestPart = d, part
		end
	end

	-- ===== Target Lock: цель удерживается, пока жива, видима и в радиусе LockRadius =====
	local function lockedPart()
		if not lockedModel or not lockedModel.Parent then return nil end
		local plr = RIG.playerOf(lockedModel)
		if plr and not pv(plr, "TargetAim", A.TargetPlayers) then return nil end
		local part = getTargetPart(lockedModel)
		if not part then return nil end
		if evaluate(lockedModel, part, SP.lock) == nil then return nil end
		return part
	end

	local function pickTarget()
		if A.TargetLock then
			local lp = lockedPart()
			if lp then return lp end
			lockedModel = nil
		elseif lockedModel then
			lockedModel = nil
		end
		local currentDistance
		if currentTarget and currentTarget.Parent then
			local model = humModel(currentTarget)
			local plr = model and RIG.playerOf(model)
			if model and (not plr or pv(plr, "TargetAim", A.TargetPlayers)) and getTargetPart(model) == currentTarget then
				currentDistance = evaluate(model, currentTarget, nil, true)
			end
		end
		bestPart = nil
		-- Sticker: сила удержания цели. Новая цель перебивает текущую, только если она существенно
		-- ближе к прицелу: при Sticker = 1 нужна вдвое лучшая позиция, при 0 хватает крошечного
		-- преимущества — прицел легко срывается на соседнюю цель. Лимит 1.0 FOV не даёт порогу
		-- выйти за круг, поэтому далёкая цель не «прилипает» навсегда.
		local keep = 1 - math.clamp(A.Sticker, 0, 1) * 0.49 -- 1 → 0.51, 0 → 1.0
		local curSd = currentDistance
		if curSd then
			curSd = math.min(curSd, SP.fov) -- приоритет (Distance / HP) даёт оценку в масштабе радиуса
		end
		bestDistance = curSd and (curSd * keep) or SP.fov
		eachTarget(consider)
		if bestPart then
			if A.TargetLock then lockedModel = humModel(bestPart) end
			return bestPart
		end
		if currentDistance then return currentTarget end
		return nil
	end

	-- E / кнопка: сбросить захват и перейти к следующей ближайшей к прицелу цели
	switchTarget = function()
		if not A.TargetLock then return end
		if UIS:GetFocusedTextBox() ~= nil then return end
		skipModel, skipUntil = lockedModel, os.clock() + 1.5
		lockedModel, currentTarget = nil, nil
	end

	-- ===== Hitbox / Head hitbox =====
	-- Размеры хитбоксов в студах (0 = выключено). Фактическое значение режется лимитом сервера (атрибуты ремоута).
	local function hbPads()
		if not A.Hitbox and not A.HeadHitbox then return 0, 0 end
		local fr = fireRemote or ReplicatedStorage:FindFirstChild(REMOTE_NAME)
		local capB = fr and fr:GetAttribute("HitboxMaxBody")
		local capH = fr and fr:GetAttribute("HitboxMaxHead")
		if type(capB) ~= "number" then capB = HB_BODY_MAX end
		if type(capH) ~= "number" then capH = HB_HEAD_MAX end
		local b = A.Hitbox and math.min(A.HitboxSize, capB) or 0
		local h = A.HeadHitbox and math.min(A.HeadHitboxSize, capH) or 0
		return math.max(b, 0), math.max(h, 0)
	end

	-- ===== Hitbox Visual (v4.0): ТОЛЬКО отрисовка =====
	-- Размер каждого бокса = размер части + 2 * pad. pad берётся из hbPads() - это ровно те значения, по которым считаются попадания.
	-- Цвета, прозрачность, обводка, дистанция и режимы показа читаются из AIMCFG.Hbv* и на размеры хитбоксов не влияют.
	-- Бокс = невидимая рамка-Part (CanQuery = false, лежит в камере, лучи и физика её не видят) + SelectionBox (обводка и заливка граней).
	-- Всё считается каждый кадр и сглаживается (размер, цвет, прозрачность, толщина линий): цели появляются, исчезают и меняют цвет плавно.
	-- Рамки лежат в пуле: создаются один раз на часть тела и переиспользуются, поэтому ничего не мерцает.
	local hbVis = {m = {}, sel = {}, selT = 0, fid = 0, folder = nil}
	local function clearHbVis()
		if hbVis.folder then hbVis.folder:Destroy() end
		hbVis.folder = nil
		table.clear(hbVis.m)
		table.clear(hbVis.sel)
		hbVis.selT = 0
	end
	-- расстояние до цели, если она жива и в пределах лимита; иначе nil
	hbVis.dist = function(m, camPos, limit)
		if not m or not m.Parent or m == LP.Character then return nil end
		local root = RIG.root(m)
		if not RIG.alive(m) or not root then return nil end
		local d = (root.Position - camPos).Magnitude
		if d > limit then return nil end
		return d
	end
	hbVis.drop = function(m, s)
		for _, e in s.parts do e.px:Destroy() end
		hbVis.m[m] = nil
	end
	hbVis.newEntry = function(folder, p, pad)
		local px = Instance.new("Part")
		px.Name = "THHitboxVis"
		px.Anchored, px.CanCollide, px.CanQuery, px.CanTouch = true, false, false, false
		px.CastShadow, px.Massless, px.Locked, px.Transparency = false, true, true, 1
		px.Size = p.Size + Vector3.new(pad, pad, pad) * 2
		px.CFrame = p.CFrame
		px.Parent = folder
		local sb = Instance.new("SelectionBox")
		sb.Name = "THHitboxBox"
		sb.Adornee = px
		sb.Visible = false
		sb.LineThickness = 0.02
		sb.Parent = px
		return {px = px, sb = sb, pad = pad, f = 0} -- pad - сглаженное расширение (догоняет значение из hbPads)
	end

	local function updateHbVis(now, dt)
		local V = hbVis
		local cam = camera
		if not cam then clearHbVis() return end
		dt = math.clamp(dt or 0.016, 0.001, 0.1)
		local limit = A.HbvDist
		local camPos = cam.CFrame.Position

		-- физические расширения (только чтение): тело и голова
		local b, h = 0, 0
		local active = A.HitboxShow
		if active then
			b, h = hbPads()
			active = (b > 0 or h > 0) and (A.HbvShowHead or A.HbvShowBody)
		end
		-- цель, на которую сейчас наведена наводка (или удерживается Target Lock)
		local tm = currentTarget and humModel(currentTarget) or (A.TargetLock and lockedModel) or nil

		-- какие цели показывать
		if not active then
			if next(V.sel) then V.sel = {} end -- всё плавно гаснет
		elseif A.HbvOnlyTarget then
			V.sel = {}
			if tm and RIG.alive(tm) and V.dist(tm, camPos, limit) then V.sel[tm] = true end
		elseif now - V.selT >= 0.12 then
			V.selT = now
			local list = {}
			eachTarget(function(m)
				if not RIG.alive(m) then return end
				local d = V.dist(m, camPos, limit)
				if d then table.insert(list, {m = m, d = d}) end
			end, "TargetWH")
			table.sort(list, function(x, y) return x.d < y.d end)
			V.sel = {}
			for i = 1, math.min(#list, 6) do V.sel[list[i].m] = true end -- ближайшие 6 (нагрузка на телефон)
			if tm and RIG.alive(tm) and V.dist(tm, camPos, limit) then V.sel[tm] = true end
		else
			for m in V.sel do
				if not RIG.alive(m) then V.sel[m] = nil end
			end
		end
		for m in V.sel do
			if m.Parent and not V.m[m] then
				V.m[m] = {a = 0, cap = 0, parts = {}, list = {}, listT = -1, idle = 0, shown = false}
			end
		end
		if not next(V.m) then
			if V.folder then V.folder:Destroy() V.folder = nil end
			return
		end
		if not V.folder or V.folder.Parent ~= cam then -- камеру могли пересоздать: рамки пропали вместе с ней
			if V.folder then V.folder:Destroy() end
			for _, s in V.m do table.clear(s.parts) end
			V.folder = Instance.new("Folder")
			V.folder.Name = "THHitboxVis"
			V.folder.Parent = cam
		end

		-- коэффициенты сглаживания (не зависят от частоты кадров)
		V.fid += 1
		local kF = 1 - math.exp(-dt * 12)   -- появление / исчезновение
		local kPad = 1 - math.exp(-dt * 18) -- изменение размера (ползунок)
		local kTh = 1 - math.exp(-dt * 14)  -- толщина линий
		local kCap = A.TargetAnim and (1 - math.exp(-dt * 10 * math.clamp(A.AnimSpeed, 0.25, 3))) or 1 -- захват цели: как у круга FOV
		local tanH = math.tan(math.rad(cam.FieldOfView) * 0.5)
		local vpH = math.max(cam.ViewportSize.Y, 1)
		local fillOp = (1 - A.HbvFillAlpha) * (1 - A.HbvAlpha) -- непрозрачность заливки
		local lineOp = A.HbvThick > 0 and (1 - A.HbvAlpha) or 0 -- непрозрачность обводки
		local colB, colH = hsv(A.HbvBodyCol), hsv(A.HbvHeadCol)
		local colO, colL = hsv(A.HbvOutCol), hsv(A.HbvLockCol)
		local moveP, moveC = {}, {}

		for m, s in V.m do
			local root = m.Parent and RIG.root(m)
			if not root then
				V.drop(m, s) -- модель удалена: сразу убираем
			else
				local inSel = V.sel[m] == true
				local d = (root.Position - camPos).Magnitude
				-- видимость: плавно гаснет у края лимита дистанции и когда цель выбыла из показа
				local f = inSel and math.clamp((limit - d) / (limit * 0.15), 0, 1) or 0
				s.a += (f - s.a) * kF
				if math.abs(f - s.a) < 0.005 then s.a = f end
				-- захват: плавный переход цвета к Locked
				local capT = (A.HbvCapture and m == tm) and 1 or 0
				s.cap += (capT - s.cap) * kCap
				if math.abs(capT - s.cap) < 0.005 then s.cap = capT end

				if s.a <= 0.005 then
					if s.shown then
						for _, e in s.parts do e.sb.Visible = false end
						s.shown = false
					end
					if not inSel then
						s.idle += dt
						if s.idle > 2.5 then V.drop(m, s) end
					end
				else
					s.idle, s.shown = 0, true
					if now - s.listT >= 0.5 then -- те же части, что проверяет физика: прямые BasePart модели, кроме HumanoidRootPart
						s.listT = now
						local list = {}
						for _, p in m:GetChildren() do
							if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then table.insert(list, p) end
						end
						s.list = list
					end
					-- толщина линий: SelectionBox меряет её в студах, пересчитываем из пикселей по дистанции (одинаково на любом расстоянии)
					local thWant = A.HbvThick * 2 * d * tanH / vpH
					s.th = s.th and (s.th + (thWant - s.th) * kTh) or thWant
					-- нижняя граница чуть выше нуля: на дистанции линия не «схлопывается» в невидимую
					local thB = math.clamp(s.th, 0.008, 0.5)
					local thH = math.clamp(s.th * 1.3, 0.008, 0.5) -- у головы линия чуть толще
					-- цвета: тело сильнее уходит в цвет захвата, голова слабее (остаётся отличимой)
					local cB = colB:Lerp(colL, s.cap)
					local cH = colH:Lerp(colL, s.cap * 0.35)
					local oB = A.HbvOutMatch and cB or colO:Lerp(colL, s.cap)
					local oH = A.HbvOutMatch and cH or colO:Lerp(colL, s.cap * 0.35)
					local boost = 1 + 0.3 * s.cap
					local sfB = 1 - math.clamp(fillOp * boost, 0, 1) * s.a        -- прозрачность заливки тела
					local sfH = 1 - math.clamp(fillOp * 1.35 * boost, 0, 1) * s.a -- у головы заливка плотнее
					-- далёкая часть занимает на экране считанные пиксели: без нижней границы рамка
					-- вырождается в точку и пропадает. Держим минимум 3 px по каждой оси.
					local minWorld = 3 * d * tanH / vpH
					local lnT = 1 - lineOp * s.a
					for _, p in s.list do
						if p.Parent then
							local isHead = p.Name == "Head"
							local pad = isHead and (h > 0 and h or b) or b -- ровно как в rayModelHitbox
							if pad > 0 and (isHead and A.HbvShowHead or (not isHead and A.HbvShowBody)) then
								local e = s.parts[p]
								local fresh = not e
								if fresh then
									e = V.newEntry(V.folder, p, pad)
									s.parts[p] = e
								end
								e.f = V.fid
								e.pad += (pad - e.pad) * kPad
								if math.abs(pad - e.pad) < 0.004 then e.pad = pad end
								local sz = p.Size + Vector3.new(e.pad, e.pad, e.pad) * 2
								if minWorld > 0 then
									sz = Vector3.new(math.max(sz.X, minWorld), math.max(sz.Y, minWorld), math.max(sz.Z, minWorld))
								end
								if (e.px.Size - sz).Magnitude > 0.003 then e.px.Size = sz end
								-- рамка и толщина линии созданы на текущей дистанции: без «нулевого» кадра,
								-- из-за которого бокс появлялся невидимым и ждал сглаживания
								if fresh then
									e.px.CFrame = p.CFrame
									e.px.Size = sz
									s.th = thWant
								end
								local sb = e.sb
								setp(sb, "Visible", true)
								setp(sb, "Color3", isHead and oH or oB)
								setp(sb, "Transparency", lnT)
								setp(sb, "LineThickness", isHead and thH or thB)
								setp(sb, "SurfaceColor3", isHead and cH or cB)
								setp(sb, "SurfaceTransparency", isHead and sfH or sfB)
								table.insert(moveP, e.px)
								table.insert(moveC, p.CFrame) -- рамка стоит ровно на части тела: смещения нет
							end
						end
					end
					for p, e in s.parts do -- части, которые в этом кадре не рисуются (выключены, исчезли)
						if e.f ~= V.fid then
							if e.sb.Visible then e.sb.Visible = false end
							if not p.Parent then
								e.px:Destroy()
								s.parts[p] = nil
							end
						end
					end
				end
			end
		end

		-- все рамки переставляются одним вызовом
		if #moveP > 0 then
			local ok = pcall(Workspace.BulkMoveTo, Workspace, moveP, moveC, Enum.BulkMoveMode.FireCFrameChanged)
			if not ok then
				for i, px in moveP do px.CFrame = moveC[i] end
			end
		end
		if not next(V.m) and V.folder then
			V.folder:Destroy()
			V.folder = nil
		end
	end

	-- ===== Выстрел: направление и точка попаданиягается =====
	-- встроенное оружие: Tool с атрибутом Damage
	local hooked = setmetatable({}, {__mode = "k"})
	local lastSent, shotsSent = setmetatable({}, {__mode = "k"}), 0 -- [Tool] = время последнего выстрела
	local function shoot(tool, forcePart)
		bindRemote()
		if not fireRemote then return false, "no remote" end
		local ch = LP.Character
		local head = ch and ch:FindFirstChild("Head")
		if not head then return false, "no head" end
		-- единый кулдаун на клиенте: Activated и triggerbot не стреляют дважды, сервер не режет почти-одновременные выстрелы
		local cd = tool:GetAttribute("Cooldown")
		cd = type(cd) == "number" and cd or 0.15
		local t = os.clock()
		if t - (lastSent[tool] or 0) < cd * 1.05 then return false, "cooldown" end
		local origin = head.Position
		-- куда реально смотрит прицел (SP.aim), а не mouse.Hit; свой персонаж исключён через rayParams
		-- RCS: запоминаем прицел ДО отдачи этого выстрела (она приходит уже после FireServer)
		local preCf = camera.CFrame
		local ray = camera:ViewportPointToRay(SP.aim.X, SP.aim.Y)
		local hit = Workspace:Raycast(ray.Origin, ray.Direction.Unit * 1000, rayParams)
		local point = hit and hit.Position or (ray.Origin + ray.Direction.Unit * 1000)
		local dir = point - origin
		if dir.Magnitude < 0.01 then return false, "bad dir" end
		local aimDir = dir.Unit
		local shotDir = aimDir
		-- цель, в которую летит пуля: переданная снаружи (система хитбоксов), либо текущая цель
		-- наводки, если упреждённая точка уже у прицела (камера отстаёт из-за Speed/Smoothness, пуля — нет).
		-- Silent aim убран: направление выстрела больше не подменяется в обход прицела.
		local part = forcePart
		if not part and A.Enabled and currentTarget and currentTarget.Parent then
			local sp, vis = camera:WorldToViewportPoint(getAimPoint(currentTarget))
			if vis and (V2(sp.X, sp.Y) - SP.aim).Magnitude <= math.min(SP.vp.X, SP.vp.Y) * 3 * 0.01 then
				part = currentTarget
			end
		end
		if part then
			local toTarget = getAimPoint(part) - origin
			if toTarget.Magnitude > 0.01 then shotDir = toTarget.Unit end
		end
		lastSent[tool] = t
		if A.Rcs then
			-- RCS: прицел до выстрела и остаток отдачи, который затем гасится в кадре
			rcsRef = {cf = preCf, t = t}
			rcsPulse(tool)
		end
		shotsSent += 1
		local hbB, hbH = hbPads()
		fireRemote:FireServer(tool, origin, shotDir, aimDir, hbB, hbH)
		return true
	end
	local pickMs, pickWarned = 0, false -- время выбора цели (мс) для HUD
	fireTool = shoot
	local function hookTool(inst)
		if hooked[inst] or not inst:IsA("Tool") then return end
		hooked[inst] = true
		connect(inst.Activated, function()
			if inst:GetAttribute("Damage") ~= nil then shoot(inst) end
		end)
	end
	local function watch(container)
		for _, child in container:GetChildren() do hookTool(child) end
		connect(container.ChildAdded, hookTool)
	end
	local backpack = LP:FindFirstChildOfClass("Backpack")
	if backpack then watch(backpack) end
	if LP.Character then watch(LP.Character) end
	connect(LP.CharacterAdded, watch)
	connect(LP.ChildAdded, function(child) if child:IsA("Backpack") then watch(child) end end)

	GLB.aimRefresh = function()
		if not A.Enabled then currentTarget, lockedModel = nil, nil; rcsReset(); NX.resetCamCont() end
		if not A.Rcs then rcsReset() end
		refreshAll(true)
	end

	NX.stepAimTurn = function(dt, now, aimPt)
		-- нет цели: плавно отпускаем накопленную скорость доворота, чтобы на новой цели камера
		-- не начинала с чужой скорости (иначе первый кадр нового захвата = рывок)
		if not currentTarget then
			NX.turn += (0 - NX.turn) * (1 - math.exp(-math.clamp(dt, 0, 0.1) * 14))
			NX.userYaw, NX.userPitch = 0, 0
			NX.aimPrev = camera.CFrame.LookVector
			return
		end

		-- ===== ПОВОРОТ КАМЕРЫ: три независимых параметра =====
		-- SPEED     — сколько градусов в секунду прицел проходит к цели (только скорость);
		-- SMOOTHNESS — мягкость кривой: скорость доворота не прыгает, а плавно догоняет нужную
		--              (0 — без инерции, мгновенный отклик; 1 — максимально мягкий разгон и торможение);
		-- STICKER   — сила удержания: сопротивление ручному уводу камеры и подавление микро-дрожи,
		--              чтобы прицел плотно сидел на движущейся цели (0 — легко срывается).
		local dts = math.clamp(dt, 0, 0.1)
		if not aimPt or aimPt.X ~= aimPt.X or aimPt.Y ~= aimPt.Y or aimPt.Z ~= aimPt.Z then return end
		local ray = camera:ViewportPointToRay(SP.aim.X, SP.aim.Y)
		local toTarget = aimPt - ray.Origin
		local distT = toTarget.Magnitude
		if distT < 0.01 or distT ~= distT or distT == math.huge then return end
		local dirNow, dirWant = ray.Direction.Unit, toTarget.Unit
		local angle = math.acos(math.clamp(dirNow:Dot(dirWant), -1, 1))
		if angle ~= angle then return end
		local axis = dirNow:Cross(dirWant)
		local sticker = math.clamp(A.Sticker, 0, 1)
		-- ручной увод: насколько игрок сам повернул камеру с прошлого кадра (интерполяция чужих
		-- персонажей и отдача сюда не попадают — только настоящее движение мыши/пальца)
		if NX.aimPrev then
			local dy = math.atan2(dirNow.X, dirNow.Z)
			local prevY, prevP = math.atan2(NX.aimPrev.X, NX.aimPrev.Z), math.asin(math.clamp(NX.aimPrev.Y, -1, 1))
			local pitch = math.asin(math.clamp(dirNow.Y, -1, 1))
			local dYaw = (dy - prevY + math.pi) % (2 * math.pi) - math.pi
			local dPitch = pitch - prevP
			-- большой скачок = телепорт/смена персонажа, а не движение руки: не считаем уводом
			if math.abs(dYaw) < math.rad(25) and math.abs(dPitch) < math.rad(25) then
				NX.userYaw = NX.userYaw * 0.6 + dYaw * 0.4
				NX.userPitch = NX.userPitch * 0.6 + dPitch * 0.4
			end
		end
		NX.aimPrev = dirNow
		-- INSTANT AIM: цель в круге — камера сразу встаёт на неё, без плавного доворота.
		-- Доворачиваем ровно на текущую ошибку и не больше: перелёта быть не может, потому что
		-- следующий кадр начинает с нуля, а не с накопленной скорости (NX.turn обнуляется).
		-- Предел InstantAimMax: большая ошибка (сильная отдача, разворот на 180°) идёт обычным
		-- плавным путём — камера не «щёлкает» через пол-экрана и не теряет управление.
		if A.InstantAim then
			local limit = math.rad(math.clamp(A.InstantAimMax, 1, 180))
			if angle <= limit then
				NX.turn, NX.turnT = 0, now
				if axis.Magnitude > 1e-6 and angle > math.rad(0.02) then
					local cfI = camera.CFrame
					camera.CFrame = CFrame.new(cfI.Position) * CFrame.fromAxisAngle(axis.Unit, angle) * (cfI - cfI.Position)
				end
				NX.aimPrev = camera.CFrame.LookVector
				return
			end
		end
		-- SPEED: максимальная скорость доворота в градусах в секунду. Вплотную к цели она плавно
		-- падает до нуля — мягкая посадка без перелёта и колебаний. STICKER расширяет эту зону
		-- (микро-дрожь гасится), но только у самой цели: пока ошибка больше зоны, доворот полный,
		-- поэтому движение за целью остаётся плотным, а не вязким.
		local dead = math.rad(0.08) + math.rad(0.45) * sticker
		local zone = dead * 8
		local approach = math.clamp((angle - zone) / math.max(zone, 1e-6), 0, 1)
		approach = approach * approach * (3 - 2 * approach) -- smoothstep: без излома на границе
		if angle <= dead then
			NX.turn += (0 - NX.turn) * (1 - math.exp(-math.clamp(dt, 0, 0.1) * 20))
			NX.userYaw, NX.userPitch = 0, 0
			NX.aimPrev = camera.CFrame.LookVector
			return
		end
		-- угол живёт в радианах, поэтому и скорость переводим в рад/с: 45…3000 °/с
		local maxSpd = math.rad((45 + 2955 * math.clamp(A.Speed, 0.01, 1))
			* (0.3 + 0.7 * math.clamp(angle / math.rad(6), 0, 1)) * (0.15 + 0.85 * approach))
		-- SPACE: расстояние по дуге, которое осталось пройти (не зависит от частоты кадров)
		local wantSpd = math.min(maxSpd, angle / math.max(dts, 1e-3))
		-- SMOOTHNESS: скорость доворота плавно догоняет нужную — без рывков на старте и у цели
		local k = 1 - math.exp(-dts * 26 * (1 - 0.85 * math.clamp(A.Smoothness, 0, 1)))
		NX.turn += (wantSpd - NX.turn) * k
		NX.turnT = now
		local step = math.min(angle, NX.turn * dts)
		-- STICKER: сопротивление ручному уводу. Камеру возвращаем на часть того пути, который
		-- игрок прошёл сам (вбок — сильнее, по вертикали слабее: там же живёт отдача).
		if sticker > 0 and (NX.userYaw ~= 0 or NX.userPitch ~= 0) then
			local cfU = camera.CFrame
			local rotU = cfU - cfU.Position
			local yawU = -NX.userYaw * 0.75 * sticker
			local pitchU = -NX.userPitch * 0.2 * sticker
			camera.CFrame = CFrame.new(cfU.Position) * CFrame.Angles(0, yawU, 0) * rotU * CFrame.Angles(pitchU, 0, 0)
		end
		if step > 1e-6 and axis.Magnitude > 1e-6 then
			local cf = camera.CFrame
			camera.CFrame = CFrame.new(cf.Position) * CFrame.fromAxisAngle(axis.Unit, step) * (cf - cf.Position)
		end
		-- запоминаем, где мы ОСТАВИЛИ камеру: следующий кадр сравнит с этим и увидит только
		-- движение, сделанное игрой и игроком (наш собственный доворот сюда не попадёт)
		NX.aimPrev = camera.CFrame.LookVector
	end

	-- ===== Основной цикл =====
	pcall(function() RS:UnbindFromRenderStep("EnkaisyAimAssist") end)
	RS:BindToRenderStep("EnkaisyAimAssist", Enum.RenderPriority.Camera.Value + 1, function(dt)
		camera = Workspace.CurrentCamera
		if not camera then return end

		local now = os.clock()
		if now - lastPingT > 0.5 then
			lastPingT = now
			-- авто-предикт: пинг (туда-обратно) + небольшой запас на интерполяцию чужих персонажей
			local want = math.clamp(getPing() / 1000 + A.LeadBias * 0.001, 0.02, 0.6)
			autoLead += (want - autoLead) * 0.5
		end

		if not updateSpace() then -- экран ещё не готов (0×0 при старте/повороте)
			NX.resetCamCont()
			if IRTERCore.inited then IRTERCore:UpdateState(false) IRTERCore:Render(0) end
			if TB.pressing then pcall(TB.release, now) end
			fov.Visible, aimMark.Visible, currentTarget = false, false, nil
			return
		end
		local localChar = LP.Character
		local localAlive = localChar == nil or RIG.alive(localChar)
		-- Непрерывность камеры нужна только при активном Aim; без цели обновляем базовый угол, но не применяем offset.
		-- Так anti-snapback не продолжает незаметно двигать камеру после потери/смерти цели.
		NX.camPreStep(camera, A.Enabled and not editing and localAlive, currentTarget ~= nil)
		local okD, eD = pcall(NX.dynStep, now, dt) -- Dynamic FOV: радиус считается до выбора цели и отрисовки круга
		if not okD and not NX.warnD then NX.warnD = true warn("[Enkaisy] dynamic FOV error: " .. tostring(eD)) end
		drawOverlay(now)
		if editing then
			paintEdit()
			xyLabel.Text = string.format("экран %.0f×%.0f | aim: %.0f, %.0f | круг: %.0f, %.0f (%s)",
				SP.vp.X, SP.vp.Y, SP.aim.X, SP.aim.Y, SP.circle.X, SP.circle.Y, A.CircleFollow and "связан" or "отвязан")
			-- панель не уходит за экран
			local ap, asz, vs, bp = editBar.AbsolutePosition, editBar.AbsoluteSize, og.AbsoluteSize, editBar.Position
			local ox = ap.X < 0 and -ap.X or (ap.X + asz.X > vs.X and vs.X - ap.X - asz.X or 0)
			local oy = ap.Y < 0 and -ap.Y or (ap.Y + asz.Y > vs.Y and vs.Y - ap.Y - asz.Y or 0)
			if ox ~= 0 or oy ~= 0 then
				editBar.Position = U(bp.X.Scale, bp.X.Offset + ox, bp.Y.Scale, bp.Y.Offset + oy)
			end
		end

		local t0 = os.clock()
		-- pickTarget может обходить все игроков/NPC и выполнять visibility raycasts. Камера всё ещё
		-- обновляется каждый кадр, но expensive scan ограничен 20 Hz; потерянные/умершие цели
		-- инвалидируются сразу, чтобы не задерживать отпускание камеры.
		if not editing and isActive() and localAlive then
			if currentTarget and (not currentTarget:IsDescendantOf(Workspace)
				or not RIG.alive(humModel(currentTarget))) then
				currentTarget = nil
				NX.pickNextAt = 0
			end
			if now >= (NX.pickNextAt or 0) then
				local okP, pt = pcall(pickTarget)
				NX.pickNextAt = now + 0.05
				if okP then
					currentTarget = pt
				else
					currentTarget = nil
					if not pickWarned then pickWarned = true warn("[Enkaisy] pickTarget error: " .. tostring(pt)) end
				end
			end
		else
			currentTarget = nil
			NX.pickNextAt = 0
			if localChar and not localAlive then lockedModel = nil end
		end
		if NX.camHadTarget and not currentTarget then
			-- Цель умерла/пропала: не удерживаем накопленный camera offset, иначе после потери цели
			-- Aim продолжает вмешиваться в штатный поворот камеры и ощущается как другая чувствительность.
			rcsRef = nil
			NX.resetCamCont()
			NX.turn, NX.userYaw, NX.userPitch = 0, 0, 0
		end
		NX.camHadTarget = (currentTarget ~= nil)
		pickMs += ((os.clock() - t0) * 1000 - pickMs) * 0.1
		local aimPt = currentTarget and getAimPoint(currentTarget) -- упреждённая точка (камера, HUD)
		-- v4.2: сглаживаем только СМЕЩЕНИЕ (упреждение / multipoint) относительно реальной позиции части тела:
		-- шум трекера скорости больше не трясёт прицел, а сама позиция цели не запаздывает
		if aimPt then
			local f = NX.af
			if not f then f = {} NX.af = f end
			local off = aimPt - currentTarget.Position
			if f.part ~= currentTarget or now - (f.t or 0) > 0.25 then
				f.part, f.off = currentTarget, off
			else
				f.off = f.off:Lerp(off, 1 - math.exp(-math.clamp(dt, 0, 0.1) / 0.04))
			end
			f.t = now
			aimPt = currentTarget.Position + f.off
		elseif NX.af then
			NX.af.part = nil
		end
		NX.refDist = currentTarget and (currentTarget.Position - camera.CFrame.Position).Magnitude or nil
		do -- Target Animation: индикатор в точке, куда целится наводка
			local mdl, sx, sy
			if currentTarget and aimPt then
				mdl = humModel(currentTarget)
				local sp, vis = camera:WorldToViewportPoint(aimPt)
				if vis then sx, sy = sp.X, sp.Y else mdl = nil end
			end
			local okA, eA = pcall(NX.animStep, now, dt, mdl, sx, sy)
			if not okA and not NX.warnA then NX.warnA = true warn("[Enkaisy] target animation error: " .. tostring(eA)) end
		end
		local circleCol = (A.FovTarget and currentTarget) and C.On or hsv(A.FovCol)
		if A.TargetAnim then -- плавная смена цвета круга
			local kc = 1 - math.exp(-math.clamp(dt, 0, 0.1) * 10 * math.clamp(A.AnimSpeed, 0.25, 3))
			NX.cc = (NX.cc or circleCol):Lerp(circleCol, kc)
			circleCol = NX.cc
		else
			NX.cc = circleCol
		end
		if IRTERCore.inited then
			IRTERCore:UpdateState(nil, nil, nil, nil, circleCol)
			IRTERCore:Render(dt)
		else
			setp(fovStroke, "Thickness", A.CircleThick)
			setp(fovStroke, "Transparency", A.FovAlpha)
			setp(fovStroke, "Color", circleCol)
			setp(fov, "BackgroundColor3", circleCol)
			setp(fov, "BackgroundTransparency", A.FovFill and A.FovFillAlpha or 1)
		end

		hud.Visible = A.DebugHUD and A.Enabled and not editing
		if hud.Visible then
			local name, dist = "none", 0
			if currentTarget then
				local model = humModel(currentTarget)
				name = model and model.Name or currentTarget.Name
				dist = (currentTarget.Position - camera.CFrame.Position).Magnitude
			end
			local off = aimPt and (aimPt - currentTarget.Position).Magnitude or 0
			hud.Text = string.format("target: %s | %dm | lead %dms%s%s%s | off %.1fst | pick %.2fms | shots %d", name, math.floor(dist + 0.5),
				math.floor(getLead() * 1000 + 0.5), A.AutoPredict and " auto" or "", A.AdvPredict and " adv" or "",
				(A.Rcs and (" | RCS " .. math.floor(A.RcsStrength * 100 + 0.5) .. "%" .. (A.RcsSuppress and " no-kick" or "")) or "")
				.. (lockedModel and " | LOCK" or "")
				.. (os.clock() - srvT < 4 and (" | srv: " .. srvCode) or ""), off, pickMs, shotsSent)
			if A.DynFov then hud.Text ..= string.format(" | fov %dpx", math.floor(NX.dynR + 0.5)) end
			-- сохранение: «saved» значит файл пишется, иначе видно причину
			if not canFile then
				hud.Text ..= " | save: нет доступа к файлам"
			elseif GLB.SaveError then
				hud.Text ..= " | save: " .. GLB.SaveError
			else
				hud.Text ..= " | save: ok"
			end
		end

		local okH, eH = pcall(updateHbVis, now, dt) -- Hitbox ESP: плавная отрисовка боксов
		if not okH and not NX.warnH then NX.warnH = true warn("[Enkaisy] hitbox visual error: " .. tostring(eH)) end
		NX.stepAimTurn(dt, now, aimPt)
		-- Фиксируем итоговый угол камеры (anti-snapback) и сразу запускаем Triggerbot уже по актуальной камере и currentTarget!
		NX.camPostStep(camera)
		NX.aimPrev = camera.CFrame.LookVector
		local okTb, eTb = pcall(TB.step, now, localChar ~= nil and localAlive)
		if not okTb and not TB.warned then TB.warned = true warn("[Enkaisy] triggerbot error: " .. tostring(eTb)) end
	end)

	-- ===== RCS: отдельный шаг после наводки, чтобы Speed/Smoothness и возврат отдачи не спорили =====
	pcall(function() RS:UnbindFromRenderStep("EnkaisyRCS") end)
	RS:BindToRenderStep("EnkaisyRCS", Enum.RenderPriority.Camera.Value + 2, function(dt)
		camera = Workspace.CurrentCamera
		if not camera then return end
		local okR, eR = pcall(rcsStep, os.clock(), dt)
		if not okR then
			if not NX.warnR then NX.warnR = true warn("[Enkaisy] RCS error: " .. tostring(eR)) end
			rcsReset()
		end
		-- RCS тоже поворачивает камеру. Запоминаем её состояние ПОСЛЕ него, иначе следующий кадр
		-- наводки принял бы возврат отдачи за ручной увод и Sticker начал бы с ним бороться.
		NX.camPostStep(camera)
		NX.aimPrev = camera.CFrame.LookVector
	end)
	-- выгрузка снимает шаг вместе с остальными соединениями модуля
	table.insert(aconns, {Disconnect = function() pcall(function() RS:UnbindFromRenderStep("EnkaisyRCS") end) end})

	-- Дополнительные панели (Triggerbot и Keybinds) инициализируются ПОСЛЕ привязки циклов Aim/RCS и в pcall,
	-- чтобы любая ошибка в них не могла остановить наводку или скрыть круг FOV.
	do
		local ok, err = pcall(function()
			IRTERCore:Init({
				fov = fov, fovStroke = fovStroke,
				playerGui = LP:WaitForChild("PlayerGui"),
				isEditing = function() return editing end,
			})
		end)
		if not ok then warn("[Enkaisy] IRTERCore init error: " .. tostring(err)) end
	end
	do
		local ok, err = pcall(function()
			TB.init({
				og = og, SP = SP, getTargetPart = function(model) return getTargetPart(model, "Trigger") end,
				resolveTargetPart = function(model) return NX.resolve(model) end,
				eachTarget = function(fn) eachTarget(fn, "TargetTrigger") end,
				isVisible = isVisible, humModel = humModel, rayParams = rayParams,
				playerGui = LP:WaitForChild("PlayerGui"),
				menu = api and api.menu, isEditing = function() return editing end,
				getAimTarget = function() return currentTarget and humModel(currentTarget) or nil end,
				getLockedModel = function() return lockedModel end,
				getAimLead = function(part) return getAimPoint(part) end,
				isAllowedTarget = function(model)
					if not (model and model:IsA("Model") and model ~= LP.Character) then return false end
					if not (RIG.matches(model) and RIG.alive(model)) then return false end
					local plr = RIG.playerOf(model)
					if plr then
						return plr ~= LP and pv(plr, "TargetTrigger", A.TargetPlayers) and not isTeammate(plr, "Trigger") and not GLB.isIgnoredFriend(plr)
					end
					return A.TargetNPCs == true
				end,
			})
		end)
		if not ok then warn("[Enkaisy] Triggerbot init error: " .. tostring(err)) end
	end
	do
		local ok, err = pcall(function() KB.init(og) end)
		if not ok then warn("[Enkaisy] Keybinds init error: " .. tostring(err)) end
	end

	return {
		overlay = og,
		preview = function(on) previewFov = on and true or false end,
		cancelEdit = function() if editing then setEditing(false) end; pcall(function() TB.setMoving(false) end) end,
		refresh = function()
			currentTarget = nil
			V4.normalizeParts(A)
			NX.gen += 1
			NX.dynR, NX.dynBack, NX.wasDyn, NX.cc = A.FovR, false, false, nil
			NX.animReset()
			refreshAll(false)
			pcall(function() IRTERCore:SetDisplayOrder(A.FovUiOrder or 0) end)
			pcall(function() IRTERCore:SetMode(A.FovRenderMode or "TopOverlay", true) end)
			pcall(function() IRTERCore:SetTriggerDisplayOrder(A.TbUiOrder or 0) end)
			pcall(function() IRTERCore:SetTriggerMode(A.TbRenderMode or "TopOverlay", true) end)
			if not A.TbEnabled then pcall(TB.release) end
			pcall(function() TB.drawPad() end)
			pcall(function() TB.updateHoldBtn() end)
			if TB.refreshUI then pcall(TB.refreshUI) end
			pcall(function() KB.rebuildRows() end)
			pcall(function() KB.refresh() end)
		end,
		destroy = function()
			pcall(function() IRTERCore:Stop() end)
			pcall(function() TB.stop() end)
			pcall(function() KB.stop() end)
			pcall(function() RS:UnbindFromRenderStep("EnkaisyAimAssist") end)
			pcall(function() RS:UnbindFromRenderStep("EnkaisyRCS") end)
			pcall(rcsReset)
			for _, c in aconns do pcall(function() c:Disconnect() end) end
			table.clear(aconns)
			pcall(clearHbVis)
			GLB.aimRefresh = nil
			GLB.hud = nil
			if og and og.Parent then pcall(og.Destroy, og) end
			if probeGui and probeGui.Parent then pcall(probeGui.Destroy, probeGui) end
			if quick and quick.Parent then pcall(quick.Destroy, quick) end
		end,
	}
end

-- ===== Загрузка фона-картинки (общая для окна меню и окна ключа) =====
-- ID / rbxassetid:// / ссылка roblox.com работают везде. Прямая ссылка (png/jpg) скачивается через request/HttpGet,
-- сохраняется writefile и показывается через getcustomasset — это есть только в окружениях, где эти функции доступны.
GLB.CP = game:GetService("ContentProvider")
function GLB.trimS(s) return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "")) end
function GLB.bgHttp(url)
	local req = (type(request) == "function" and request) or (type(http_request) == "function" and http_request)
		or (type(syn) == "table" and type(syn.request) == "function" and syn.request) or nil
	if req then
		local ok, res = pcall(req, {Url = url, Method = "GET"})
		if ok and type(res) == "table" then
			local code = tonumber(res.StatusCode)
			if (code == nil or code == 200) and type(res.Body) == "string" and #res.Body > 0 then return res.Body end
			return nil, "HTTP " .. tostring(res.StatusCode or "?")
		end
		return nil, "запрос не удался"
	end
	local ok, body = pcall(function() return game:HttpGet(url) end)
	if ok and type(body) == "string" and #body > 0 then return body end
	return nil, "нет http-функций"
end
function GLB.bgFetch(src)
	local id = src:match("^rbxassetid://(%d+)$") or src:match("^(%d+)$")
	if id then return "rbxassetid://" .. id end
	if src:match("^rbxasset://") or src:match("^rbxthumb://") or src:match("^rbxassetid://") then return src end
	if src:find("roblox%.com") and not src:find("rbxcdn", 1, true) then
		local rid = src:match("[?&]id=(%d+)") or src:match("/(%d+)")
		if rid then return "rbxassetid://" .. rid end
	end
	if not src:match("^https?://") then return nil, "Не похоже на ссылку или ID" end
	local getAsset = (type(getcustomasset) == "function" and getcustomasset) or (type(getsynasset) == "function" and getsynasset)
	if not (canFile and getAsset) then
		return nil, "Прямые ссылки работают только где есть writefile и getcustomasset. Используй ID: rbxassetid://12345 или просто число."
	end
	local base = "TH_bg_" .. hashKey(src)
	for _, ext in {"png", "jpg"} do -- уже скачивали эту ссылку — берём файл с диска
		local p = base .. "." .. ext
		local okF, has = pcall(isfile, p)
		if okF and has then
			local okA, a = pcall(getAsset, p)
			if okA and type(a) == "string" and a ~= "" then return a end
		end
	end
	local body, err = GLB.bgHttp(src)
	if not body then return nil, "Не удалось скачать: " .. tostring(err) end
	if #body > 12 * 1024 * 1024 then return nil, "Файл больше 12 МБ" end
	local ext = body:sub(1, 8) == "\137PNG\r\n\26\n" and "png" or body:sub(1, 3) == "\255\216\255" and "jpg" or nil
	if not ext then return nil, "Это не PNG/JPG: нужна прямая ссылка на файл картинки" end
	local p = base .. "." .. ext
	if not pcall(writefile, p, body) then return nil, "Не удалось сохранить файл" end
	local okA, a = pcall(getAsset, p)
	if not okA or type(a) ~= "string" or a == "" then return nil, "getcustomasset не сработал" end
	return a
end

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
	-- UI Scale — плавающие элементы (кнопка AIM, кнопка меню, HUD, окно ключа).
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
	aSlider("UI Scale (buttons, HUD, key)", "UIScale", 0.8, 1.3, 0.05, function(v) return string.format("%.2fx", v) end)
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

-- ===== Экран ключа =====
-- Та же шапка и материалы, что у основного окна. Масштаб и сдвиг под клавиатуру
-- считаются от размеров карточки; логика проверки ключа от оформления не зависит.
local function keyScreen(done)
	local KW, KH = 406, 302
	pcall(function() gui.ScreenInsets = Enum.ScreenInsets.None end) -- центр = точный центр экрана, без отступа выреза
	blur = new("BlurEffect", {Size = 0}, Lighting)
	tween(blur, slow, {Size = KEY_BLUR})
	local dim = new("Frame", {Size = S(1, 1), BackgroundColor3 = C.B, BackgroundTransparency = 1, Active = true, ZIndex = 10}, gui)
	tween(dim, slow, {BackgroundTransparency = KEY_DIM})
	local card = new("CanvasGroup", {
		Name = "KeyWindow", Size = O(KW, KH), AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.5, 0),
		BackgroundColor3 = C.Win, ClipsDescendants = true, GroupTransparency = 1,
	}, dim)
	rr(card, 16)
	outline(card, OUT.Window)
	local function keyScale()
		local a = gui.AbsoluteSize
		local maxK = math.max(0.4, math.min((a.X - 24) / KW, (a.Y - 24) / KH))
		return math.min(maxK, UICFG.UIScale)
	end
	local sc = new("UIScale", {Scale = keyScale() * 0.90}, card)
	tween(card, GLB.TWEEN.smooth, {GroupTransparency = 0})
	tween(sc, GLB.TWEEN.spring, {Scale = keyScale()})
	local closed = false
	local header = Skin.header(card)
	Skin.badge(header, "v" .. GLB.BUILD .. " · Mobile", 138, 78)
	local xBtn = Skin.iconButton(header, "Close", 6)
	local keyIcon = icon("Key", card, 18, C.W)
	keyIcon.Position = O(24, Skin.Header + 23)
	new("TextLabel", {Size = U(1, -60, 0, 24), Position = O(42, Skin.Header + 11), BackgroundTransparency = 1,
		Text = "Ключ доступа", TextColor3 = C.W, FontFace = GB, TextSize = 18, TextXAlignment = XL}, card)
	local section = sectionLabel(card, "АВТОРИЗАЦИЯ")
	section.Size, section.Position = U(1, -28, 0, 18), O(14, 96)
	local form = new("Frame", {Size = U(1, -28, 0, 97), Position = O(14, 120), BackgroundColor3 = C.Card}, card)
	rr(form, Skin.Radius)
	outline(form)
	new("TextLabel", {Size = U(1, -28, 0, 18), Position = O(14, 8), BackgroundTransparency = 1,
		Text = "Ключ активации", TextColor3 = C.W, FontFace = GM, TextSize = 14, TextXAlignment = XL}, form)
	local sub = new("TextLabel", {Size = U(1, -28, 0, 16), Position = O(14, 26), BackgroundTransparency = 1,
		Text = "Введите ключ, чтобы открыть меню Enkaisy.", TextColor3 = C.Mut, FontFace = GR, TextSize = 12, TextXAlignment = XL}, form)
	local box = new("TextBox", {Name = "AccessKey", Size = U(1, -24, 0, 42), Position = O(12, 46), BackgroundColor3 = C.Side,
		Text = "", PlaceholderText = "Ваш ключ", TextColor3 = C.W, PlaceholderColor3 = C.Mut,
		FontFace = GM, TextSize = 15, TextXAlignment = XL, ClearTextOnFocus = false}, form)
	new("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)}, box)
	Skin.field(box)
	local btn = button(card, "Активировать", {Size = U(1, -28, 0, 44), Position = O(14, 226), TextSize = 14}, {primary = true})
	local nextIcon = icon("Next", btn, 14, C.AccTx)
	nextIcon.Position = U(1, -18, 0.5, 0)
	local status = new("TextLabel", {Name = "Status", Size = U(1, -28, 0, 18), Position = O(14, 276), BackgroundTransparency = 1,
		Text = "Ожидание ключа", TextColor3 = C.Mut, FontFace = GM, TextSize = 12, TextXAlignment = XL}, card)

	-- фон-картинка из Appearance: та же ссылка / ID, прозрачность картинки, режим и прозрачность карточек
	do
		local src = GLB.trimS(UICFG.BgImage)
		if src ~= "" then
			local FIT = {Crop = Enum.ScaleType.Crop, Fit = Enum.ScaleType.Fit, Stretch = Enum.ScaleType.Stretch}
			local img = new("ImageLabel", {
				Name = "KeyBgImage", Size = S(1, 1), BackgroundTransparency = 1, Image = "", Visible = false, Active = false,
				ZIndex = 0, ScaleType = FIT[UICFG.BgImgFit] or Enum.ScaleType.Crop, ImageTransparency = 1,
			}, card)
			local glassItems = {form, box}
			task.spawn(function()
				local asset = GLB.bgFetch(src)
				if not asset or closed or not img.Parent then return end
				img.Image, img.Visible = asset, true
				pcall(GLB.CP.PreloadAsync, GLB.CP, {img})
				if closed or not img.Parent then return end
				if not img.IsLoaded then img.Visible, img.Image = false, "" return end
				tween(img, slow, {ImageTransparency = UICFG.BgImgAlpha})
				header.BackgroundTransparency = UICFG.BgAlpha
				for _, o in glassItems do tween(o, slow, {BackgroundTransparency = UICFG.CardAlpha}) end
				sub.TextColor3 = C.W
			end)
		end
	end

	-- положение по центру; при экранной клавиатуре — сдвиг вверх на минимально нужную величину
	local shiftY = 0
	local function place(anim)
		shiftY = 0
		local okKb, kbVis, kbPos = pcall(function() return UIS.OnScreenKeyboardVisible, UIS.OnScreenKeyboardPosition end)
		if box:IsFocused() and okKb and kbVis and kbPos then
			local a = gui.AbsoluteSize
			local half = KH * sc.Scale / 2
			local bottom = a.Y / 2 + half
			local top = kbPos.Y
			shiftY = math.clamp(bottom - top + 12, 0, math.max(0, a.Y / 2 - half - 8))
		end
		local pos = U(0.5, 0, 0.5, -shiftY)
		if anim then tween(card, fast, {Position = pos}) else card.Position = pos end
	end
	local rc = on(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
		if dim.Parent then
			sc.Scale = keyScale()
			place(false)
		end
	end)
	pcall(function()
		on(UIS:GetPropertyChangedSignal("OnScreenKeyboardVisible"), function()
			if dim.Parent then place(true) end
		end)
	end)

	local busy, tries = false, 0
	-- ключ проверяется здесь, в клиенте: сравниваем djb2 введённого текста без пробелов с KEY_HASH
	local function submit()
		if busy then return end
		busy = true
		if hashKey((box.Text:gsub("%s", ""))) == KEY_HASH then
			status.TextColor3, status.Text = C.On, "Ключ принят"
			GLB.TWEEN.pulse(btn, 0.94, GLB.TWEEN.pop)
			task.wait(0.32)
			if closed then return end
			tween(sc, GLB.TWEEN.smooth, {Scale = keyScale() * 1.04})
			tween(card, GLB.TWEEN.smooth, {GroupTransparency = 1})
			tween(dim, GLB.TWEEN.smooth, {BackgroundTransparency = 1})
			tween(blur, GLB.TWEEN.smooth, {Size = 0})
			task.wait(0.34)
			if closed then return end
			pcall(function() rc:Disconnect() end)
			if dim and dim.Parent then pcall(dim.Destroy, dim) end
			if blur and blur.Parent then pcall(blur.Destroy, blur) end
			blur = nil
			pcall(function() gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets end)
			done()
			return
		end
		tries += 1
		status.TextColor3, status.Text = C.Danger, "Неверный ключ"
		if CFG.Anim then
			for _, dx in {-12, 12, -8, 8, -4, 4, 0} do
				if closed then return end
				local t = TS:Create(card, TweenInfo.new(0.042, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = U(0.5, dx, 0.5, -shiftY)})
				t:Play()
				t.Completed:Wait()
			end
		end
		if tries >= 5 then
			for i = 10, 1, -1 do
				if closed then return end
				status.Text = "Подождите " .. i .. " c"
				task.wait(1)
			end
			if closed then return end
			tries, status.Text, status.TextColor3 = 0, "Ожидание ключа", C.Mut
		end
		box.Text, busy = "", false
	end
	on(xBtn.Activated, function()
		closed = true
		stop()
	end)
	on(btn.Activated, submit)
	on(box.Focused, function()
		task.delay(0.3, function()
			if not closed and dim.Parent then place(true) end
		end)
	end)
	on(box.FocusLost, function(enter)
		if dim.Parent then place(true) end
		if enter then submit() end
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
	if blur then pcall(blur.Destroy, blur); blur = nil end
	if TC.gui then pcall(TC.gui.Destroy, TC.gui); TC.gui = nil end
	if gui and gui.Parent then pcall(gui.Destroy, gui) end
	pcall(Brand.release)
end
_G.TH_Stop = stop
if script then on(script.Destroying, stop) end
keyScreen(function()
	local ok, e = pcall(startMain)
	if not ok then
		pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", {Title = "Enkaisy error", Text = tostring(e):sub(1, 120), Duration = 15}) end)
	end
end)
