extends Node

## LOST — Godot UI prototype.
## Faithful port of the Figma "Create Similar Design" reference (the 10-screen
## design system): splash, main menu, level select, memorize, gameplay HUD,
## level complete, settings, how to play, pause, quit.

const PixelLogo := preload("res://scripts/ui/PixelLogo.gd")

enum Screen { SPLASH, MAIN, MEMORIZE, GAMEPLAY, COMPLETE, SETTINGS, HOWTO, PAUSE, QUIT }

const STATS := [
	{"icon": "clock_00", "label": "TIME", "value": "01:23"},
	{"icon": "book", "label": "MEMORY", "value": "94%"},
	{"icon": "compass_16", "label": "ACCURACY", "value": "100%"},
	{"icon": "nether_star", "label": "SCORE", "value": "2,840"},
]

const STEPS := [
	{"n": "01", "icon": "ender_eye", "title": "LOOK", "desc": "Enter the environment. Study every object, its position, and appearance."},
	{"n": "02", "icon": "book", "title": "MEMORIZE", "desc": "You have 30 seconds. Remember EVERYTHING — something will change."},
	{"n": "03", "icon": "compass_16", "title": "EXPLORE", "desc": "After memorization, freely move through the environment."},
	{"n": "04", "icon": "wooden_sword", "title": "FIND", "desc": "Identify the ONE object that has changed since the memorization phase."},
	{"n": "05", "icon": "nether_star", "title": "WIN", "desc": "Press E to inspect the anomaly and claim your score in time."},
]

const CONTROLS := [
	["MOVE FORWARD", "W"],
	["MOVE BACKWARD", "S"],
	["MOVE LEFT", "A"],
	["MOVE RIGHT", "D"],
	["JUMP", "SPACE"],
	["INTERACT", "E"],
	["PAUSE", "ESC"],
]

const TAB_IDS := ["AUDIO", "GRAPHICS", "CONTROLS", "GAMEPLAY", "ACCESS."]

var _root: Control
var _screens := {}
var _current: int = Screen.SPLASH

var _blink_tick := 0.0
var _blink_label: Label = null

var _mem_secs := 30
var _mem_box: PanelContainer = null
var _mem_label: Label = null
var _mem_ring: CountdownRing = null
var _mem_hint: Label = null

var _gp_found := false
var _gp_found_timer := 0.0
var _gp_wrong := false
var _gp_wrong_timer := 0.0
var _gp_time: Label = null
var _gp_found_text: Label = null
var _gp_idle: VBoxContainer = null
var _gp_found_panel: PanelContainer = null
var _gp_wrong_panel: PanelContainer = null

var _settings_content: PanelContainer = null
var _tab_buttons := {}
var _tabs_content := {}
var _vols := {"MASTER": 80, "MUSIC": 70, "SFX": 90, "UI": 60}
var _quality := "HIGH"
var _qbtns := {}
var _toggles := {"FULLSCREEN": true, "VSYNC": true, "SHOW TIMER": true, "CAMERA SHAKE": true, "REDUCED MOTION": false}
var _ui_scale := 100
var _ui_scale_value: Label = null


func _ready() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = DesignSystem.build_theme()
	add_child(_root)

	_screens[Screen.SPLASH] = _build_splash()
	_screens[Screen.MAIN] = _build_main()
	_screens[Screen.MEMORIZE] = _build_memorize()
	_screens[Screen.GAMEPLAY] = _build_gameplay()
	_screens[Screen.COMPLETE] = _build_complete()
	_screens[Screen.SETTINGS] = _build_settings()
	_screens[Screen.HOWTO] = _build_howto()
	_screens[Screen.PAUSE] = _build_pause()
	_screens[Screen.QUIT] = _build_quit()

	for key in _screens:
		_root.add_child(_screens[key])
		_screens[key].visible = false
	_go(Screen.SPLASH)


func _process(delta: float) -> void:
	if _current == Screen.SPLASH:
		if _blink_label:
			_blink_tick += delta
			if _blink_tick >= 0.8:
				_blink_tick = 0.0
				_blink_label.visible = not _blink_label.visible

	elif _current == Screen.GAMEPLAY:
		if _gp_found:
			_gp_found_timer -= delta
			if _gp_found_timer <= 0.0:
				_go(Screen.COMPLETE)
		if _gp_wrong:
			_gp_wrong_timer -= delta
			if _gp_wrong_timer <= 0.0:
				_gp_wrong = false
				_gp_wrong_panel.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if _current == Screen.SPLASH:
		if (event is InputEventKey and event.pressed) or (event is InputEventMouseButton and event.pressed):
			_go(Screen.MAIN)
			return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if _current == Screen.GAMEPLAY or _current == Screen.MEMORIZE:
			_go(Screen.PAUSE)
		elif _current == Screen.PAUSE:
			_go(Screen.GAMEPLAY)


func _go(target: int) -> void:
	_current = target
	for key in _screens:
		_screens[key].visible = (key == target)
	if target == Screen.MEMORIZE:
		_reset_mem()
	elif target == Screen.GAMEPLAY:
		_reset_gameplay()
	elif target == Screen.SPLASH:
		if _blink_label:
			_blink_label.visible = true


# ── Shared helpers ────────────────────────────────────────────────────────

func _panel(margins: Array = [22, 18, 22, 18]) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _mc_style(Color(0.114, 0.094, 0.122, 0.92), Color("#4D6B67"), Color("#1D181F"), margins, 8.0))
	return p


func _mc_style(bg: Color, hi: Color, lo: Color, margins: Array = [16, 10, 16, 10], shadow_size: float = 4.0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_width_left = 3
	sb.border_width_top = 3
	sb.border_width_right = 2
	sb.border_width_bottom = 2
	sb.border_color = hi
	sb.content_margin_left = margins[0]
	sb.content_margin_top = margins[1]
	sb.content_margin_right = margins[2]
	sb.content_margin_bottom = margins[3]
	sb.shadow_color = Color(0.114, 0.094, 0.122, 0.55)
	sb.shadow_size = shadow_size
	sb.shadow_offset = Vector2(0, 2)
	return sb


func _mc_btn(text: String, kind: String = "default", wide: bool = false) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_override("font", DesignSystem.vt_font())
	b.add_theme_font_size_override("font_size", 20)
	b.custom_minimum_size = Vector2(0, 44)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT if wide else HORIZONTAL_ALIGNMENT_CENTER
	_style_btn(b, kind)
	return b


func _style_btn(b: Button, kind: String) -> void:
	var bg: Color
	var hov: Color
	var prs: Color
	var lo := Color(0.114, 0.094, 0.122, 0.5)
	var fg: Color
	var hf: Color
	var pf: Color
	var sh: Color
	match kind:
		"pink":
			bg = Color("#8BE9D0")
			hov = Color("#EDD7AD")
			prs = Color("#1D181F")
			fg = Color("#1D181F")
			hf = Color("#1D181F")
			pf = Color("#8BE9D0")
			sh = Color("#1D181F")
		"green":
			bg = Color("#4D6B67")
			hov = Color("#8BE9D0")
			prs = Color("#1D181F")
			fg = Color("#EDD7AD")
			hf = Color("#1D181F")
			pf = Color("#EDD7AD")
			sh = Color("#1D181F")
		_:
			bg = Color("#1D181F")
			hov = Color("#4D6B67")
			prs = Color("#4D6B67")
			fg = Color("#8BE9D0")
			hf = Color("#EDD7AD")
			pf = Color("#8BE9D0")
			sh = Color("#1D181F")
	var normal := _mc_style(bg, Color(0.545, 0.914, 0.816, 0.25), lo)
	var hover := _mc_style(hov, Color(0.545, 0.914, 0.816, 0.35), lo)
	var pressed := _mc_style(prs, Color(0.114, 0.094, 0.122, 0.4), Color(0.545, 0.914, 0.816, 0.1))
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("hover_pressed", pressed)
	b.add_theme_stylebox_override("focus", normal)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", hf)
	b.add_theme_color_override("font_pressed_color", pf)
	b.add_theme_color_override("font_focus_color", fg)
	b.add_theme_color_override("font_shadow_color", sh)
	b.add_theme_constant_override("shadow_offset_x", 2)
	b.add_theme_constant_override("shadow_offset_y", 2)


func _tex_strip(key: String, height: int, overlay: Color) -> PanelContainer:
	var s := DesignSystem.strip(key, height, overlay)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return s


func _block_row(keys: Array, size: int, count: int) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 0)
	for i in count:
		var r := TextureRect.new()
		r.texture = DesignSystem.texture(keys[i % keys.size()])
		r.custom_minimum_size = Vector2(size, size)
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode = TextureRect.STRETCH_SCALE
		r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		h.add_child(r)
	return h


func _block_at(key: String, pos: Vector2, alpha: float, size: int = 48) -> TextureRect:
	var r := DesignSystem.icon_rect(key, size)
	r.anchor_left = 0.0
	r.anchor_top = 0.0
	r.offset_left = pos.x
	r.offset_top = pos.y
	r.modulate.a = alpha
	return r


func _diff_color(diff: String) -> Color:
	match diff:
		"EASY":
			return Color("#8BE9D0")
		"MEDIUM":
			return Color("#EDD7AD")
		"HARD":
			return Color("#9B4F2C")
	return Color("#8BE9D0")


func _diff_shadow(diff: String) -> Color:
	match diff:
		"EASY":
			return Color("#1D181F")
		"MEDIUM":
			return Color("#1D181F")
		"HARD":
			return Color("#1D181F")
	return Color("#1D181F")


func _spacer(horizontal: bool = true) -> Control:
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL if horizontal else Control.SIZE_SHRINK_BEGIN
	if not horizontal:
		sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return sp


# ── 1. SPLASH ─────────────────────────────────────────────────────────────

func _build_splash() -> Control:
	var s := Control.new()
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	s.add_child(DesignSystem.backdrop())

	var top_strip := DesignSystem.strip("deepslate_tiles", 24, Color(0.302, 0.420, 0.404, 0.55))
	top_strip.set_anchors_preset(Control.PRESET_TOP_WIDE)
	s.add_child(top_strip)

	var bottom_strip := DesignSystem.strip("snow", 32, Color(0.545, 0.914, 0.816, 0.25))
	bottom_strip.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	s.add_child(bottom_strip)

	s.add_child(ParticleLayer.new())

	var col := VBoxContainer.new()
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 16)
	s.add_child(col)

	var icons := HBoxContainer.new()
	icons.alignment = BoxContainer.ALIGNMENT_CENTER
	icons.add_theme_constant_override("separation", 24)
	icons.custom_minimum_size = Vector2(0, 44)
	icons.add_child(DesignSystem.icon_rect("nether_star", 40))
	icons.add_child(DesignSystem.icon_rect("snowball", 36))
	icons.add_child(DesignSystem.icon_rect("nether_star", 40))
	col.add_child(icons)

	var panel := _panel([44, 32, 44, 32])
	panel.custom_minimum_size = Vector2(560, 0)
	var pv := VBoxContainer.new()
	pv.alignment = BoxContainer.ALIGNMENT_CENTER
	pv.add_theme_constant_override("separation", 12)
	pv.add_child(_tex_strip("oak_planks", 16, Color(0.302, 0.420, 0.404, 0.4)))

	var tag := DesignSystem.pixel_label("✦ MEMORY · OBSERVATION · MYSTERY ✦", 11, DesignSystem.PINK)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_color_override("font_shadow_color", DesignSystem.SHADOW_PINK)
	tag.add_theme_constant_override("shadow_offset_x", 2)
	tag.add_theme_constant_override("shadow_offset_y", 2)
	pv.add_child(tag)

	var logo := PixelLogo.new()
	logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pv.add_child(logo)

	var sub := DesignSystem.label("Something has changed. Can you find it?", 20, DesignSystem.PINK)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pv.add_child(sub)

	pv.add_child(_tex_strip("oak_planks", 16, Color(0.302, 0.420, 0.404, 0.4)))
	panel.add_child(pv)
	col.add_child(panel)

	var begin := _mc_btn("► PRESS TO BEGIN", "pink")
	begin.custom_minimum_size = Vector2(300, 58)
	begin.add_theme_font_size_override("font_size", 24)
	begin.pressed.connect(func() -> void: _go(Screen.MAIN))
	col.add_child(begin)

	_blink_label = DesignSystem.pixel_label("v1.0 · LOST EDITION", 10, Color(0.545, 0.914, 0.816, 0.6))
	_blink_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_blink_label)

	col.add_child(_block_row(["oak_planks", "cobblestone", "oak_planks", "snow", "grass_block_top", "oak_planks", "cobblestone", "oak_planks"], 36, 8))

	return s


# ── 2. MAIN MENU ──────────────────────────────────────────────────────────

func _build_main() -> Control:
	var s := Control.new()
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	s.add_child(DesignSystem.backdrop())
	s.add_child(ParticleLayer.new())

	var sidebar := McTexturePanel.new()
	sidebar.set_tile(DesignSystem.texture("oak_planks"), Vector2(40, 40), Color(0.302, 0.420, 0.404, 0.75))
	sidebar.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	sidebar.offset_right = 320
	s.add_child(sidebar)

	var scol := VBoxContainer.new()
	scol.anchor_left = 0.0
	scol.anchor_top = 0.0
	scol.anchor_right = 0.0
	scol.anchor_bottom = 1.0
	scol.offset_left = 32
	scol.offset_right = -32
	scol.offset_top = 40
	scol.offset_bottom = -40
	scol.add_theme_constant_override("separation", 12)
	s.add_child(scol)

	var head := VBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 8)
	hrow.add_child(DesignSystem.icon_rect("compass_16", 24))
	var hlab := DesignSystem.pixel_label("LOST", 9, DesignSystem.PINK)
	hlab.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hrow.add_child(hlab)
	head.add_child(hrow)
	var mtitle := DesignSystem.pixel_label("MAIN MENU", 22, DesignSystem.WHITE)
	mtitle.add_theme_color_override("font_shadow_color", DesignSystem.SHADOW_INK)
	mtitle.add_theme_constant_override("shadow_offset_x", 2)
	mtitle.add_theme_constant_override("shadow_offset_y", 2)
	head.add_child(mtitle)
	var div := DesignSystem.divider()
	div.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(div)
	scol.add_child(head)

	var btns := VBoxContainer.new()
	btns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	btns.add_theme_constant_override("separation", 12)
	var play := _mc_btn("⛏  PLAY", "pink", true)
	play.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/game/Game3D.tscn"))
	var settings := _mc_btn("⚙  SETTINGS", "default", true)
	settings.pressed.connect(func() -> void: _go(Screen.SETTINGS))
	var howto := _mc_btn("?  HOW TO PLAY", "default", true)
	howto.pressed.connect(func() -> void: _go(Screen.HOWTO))
	var quit := _mc_btn("✕  QUIT", "default", true)
	quit.pressed.connect(func() -> void: _go(Screen.QUIT))
	for b in [play, settings, howto, quit]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btns.add_child(b)
	scol.add_child(btns)

	var foot := VBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	var fdiv := DesignSystem.divider()
	fdiv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(fdiv)
	foot.add_child(_block_row(["oak_planks", "stone", "snow", "grass_block_top", "dirt"], 28, 5))
	scol.add_child(foot)

	var right := CenterContainer.new()
	right.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	right.offset_left = 64
	s.add_child(right)

	var rcol := VBoxContainer.new()
	rcol.alignment = BoxContainer.ALIGNMENT_CENTER
	rcol.add_theme_constant_override("separation", 20)
	rcol.add_child(DesignSystem.icon_rect("nether_star", 80))
	var tag_panel := _panel([20, 14, 20, 14])
	var tag_lab := DesignSystem.pixel_label("FIND THE ANOMALY", 10, DesignSystem.PINK)
	tag_lab.add_theme_color_override("font_shadow_color", DesignSystem.SHADOW_PINK)
	tag_lab.add_theme_constant_override("shadow_offset_x", 2)
	tag_lab.add_theme_constant_override("shadow_offset_y", 2)
	tag_lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag_panel.add_child(tag_lab)
	rcol.add_child(tag_panel)
	right.add_child(rcol)

	s.add_child(_block_at("stone", Vector2(1190, 64), 0.6))
	s.add_child(_block_at("snow", Vector2(1136, 608), 0.4))
	s.add_child(_block_at("stone", Vector2(832, 96), 0.3))

	return s


# ── 4. MEMORIZE ───────────────────────────────────────────────────────────

func _build_memorize() -> Control:
	var s := Control.new()
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	s.add_child(DesignSystem.backdrop())

	var logstrip := DesignSystem.strip("oak_planks", 32, Color(0.302, 0.420, 0.404, 0.6))
	logstrip.set_anchors_preset(Control.PRESET_TOP_WIDE)
	s.add_child(logstrip)

	s.add_child(ParticleLayer.new())

	var hud := HBoxContainer.new()
	hud.set_anchors_preset(Control.PRESET_TOP_WIDE)
	hud.offset_left = 24
	hud.offset_right = -24
	hud.offset_top = 52
	hud.offset_bottom = 96
	hud.alignment = BoxContainer.ALIGNMENT_CENTER
	s.add_child(hud)
	var phase_panel := _panel([18, 10, 18, 10])
	var phase_lab := DesignSystem.pixel_label("✦ MEMORIZE PHASE", 10, DesignSystem.PINK)
	phase_lab.add_theme_color_override("font_shadow_color", DesignSystem.SHADOW_PINK)
	phase_lab.add_theme_constant_override("shadow_offset_x", 2)
	phase_lab.add_theme_constant_override("shadow_offset_y", 2)
	phase_panel.add_child(phase_lab)
	hud.add_child(phase_panel)
	hud.add_child(_spacer(true))
	var pause_btn := _mc_btn("❙❙ PAUSE", "default")
	pause_btn.pressed.connect(func() -> void: _go(Screen.PAUSE))
	hud.add_child(pause_btn)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.offset_top = 100
	center.offset_bottom = -56
	s.add_child(center)

	_mem_box = _panel([36, 32, 36, 32])
	_mem_box.custom_minimum_size = Vector2(480, 0)
	var mc := VBoxContainer.new()
	mc.alignment = BoxContainer.ALIGNMENT_CENTER
	mc.add_theme_constant_override("separation", 18)
	_mem_box.add_child(mc)

	var mtitle := DesignSystem.pixel_label("MEMORIZE THE ENVIRONMENT", 11, Color(0.545, 0.914, 0.816, 0.5))
	mtitle.add_theme_color_override("font_shadow_color", DesignSystem.SHADOW_INK)
	mtitle.add_theme_constant_override("shadow_offset_x", 2)
	mtitle.add_theme_constant_override("shadow_offset_y", 2)
	mtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mc.add_child(mtitle)

	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(140, 140)
	frame.add_theme_stylebox_override("panel", _mc_style(Color(0.114, 0.094, 0.122, 0.5), Color("#4D6B67"), Color("#4D6B67"), [0, 0, 0, 0], 0.0))
	mc.add_child(frame)
	var stack := Control.new()
	stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_mem_ring = CountdownRing.new()
	_mem_ring.set_anchors_preset(Control.PRESET_FULL_RECT)
	_mem_ring.offset_left = 10
	_mem_ring.offset_top = 10
	_mem_ring.offset_right = -10
	_mem_ring.offset_bottom = -10
	_mem_ring.set_fraction(1.0)
	_mem_ring.set_ring_color(DesignSystem.PINK)
	stack.add_child(_mem_ring)
	_mem_label = DesignSystem.pixel_label("30", 36, DesignSystem.PINK)
	_mem_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_mem_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mem_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_mem_label.add_theme_color_override("font_shadow_color", DesignSystem.SHADOW_PINK)
	_mem_label.add_theme_constant_override("shadow_offset_x", 3)
	_mem_label.add_theme_constant_override("shadow_offset_y", 3)
	stack.add_child(_mem_label)
	frame.add_child(stack)

	_mem_hint = DesignSystem.label("Look around — remember everything", 20, Color(0.545, 0.914, 0.816, 0.4))
	_mem_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mc.add_child(_mem_hint)

	mc.add_child(_tex_strip("oak_planks", 12, Color(0.302, 0.420, 0.404, 0.5)))

	var slot := PanelContainer.new()
	slot.add_theme_stylebox_override("panel", DesignSystem.slot_stylebox())
	var slotrow := HBoxContainer.new()
	slotrow.add_theme_constant_override("separation", 10)
	var wasd := DesignSystem.pixel_label("WASD", 9, DesignSystem.PINK)
	slotrow.add_child(wasd)
	var mv := DesignSystem.pixel_label("MOVE", 9, Color(0.545, 0.914, 0.816, 0.4))
	slotrow.add_child(mv)
	var dot := DesignSystem.pixel_label("·", 9, Color(0.545, 0.914, 0.816, 0.4))
	slotrow.add_child(dot)
	var mouse := DesignSystem.pixel_label("MOUSE", 9, DesignSystem.PINK)
	slotrow.add_child(mouse)
	var look := DesignSystem.pixel_label("LOOK", 9, Color(0.545, 0.914, 0.816, 0.4))
	slotrow.add_child(look)
	slot.add_child(slotrow)
	mc.add_child(slot)

	center.add_child(_mem_box)

	var brow := _block_row(["snow", "grass_block_side", "dirt"], 48, 26)
	brow.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	brow.offset_top = -48
	s.add_child(brow)

	return s


func _reset_mem() -> void:
	_mem_secs = 30
	if _mem_box:
		_mem_box.visible = true
	_update_mem_ui()


func _update_mem_ui() -> void:
	var secs := _mem_secs
	var frac := clampf(float(secs) / 30.0, 0.0, 1.0)
	var color := DesignSystem.PINK
	var shadow := DesignSystem.SHADOW_PINK
	var hint := "Look around — remember everything"
	if secs <= 5:
		color = Color("#9B4F2C")
		shadow = Color("#1D181F")
		hint = "Last seconds!"
	elif secs <= 10:
		color = DesignSystem.GOLD
		shadow = DesignSystem.SHADOW_GOLD
		hint = "Focus! Almost out of time"
	if _mem_ring:
		_mem_ring.set_fraction(frac)
		_mem_ring.set_ring_color(color)
	if _mem_label:
		_mem_label.text = str(secs)
		_mem_label.add_theme_color_override("font_color", color)
		_mem_label.add_theme_color_override("font_shadow_color", shadow)
	if _mem_hint:
		_mem_hint.text = hint


# ── 5. GAMEPLAY HUD ───────────────────────────────────────────────────────

func _build_gameplay() -> Control:
	var s := Control.new()
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	s.add_child(DesignSystem.backdrop())
	s.add_child(ParticleLayer.new())

	var hud := HBoxContainer.new()
	hud.set_anchors_preset(Control.PRESET_TOP_WIDE)
	hud.offset_left = 16
	hud.offset_right = -16
	hud.offset_top = 12
	hud.offset_bottom = 60
	hud.alignment = BoxContainer.ALIGNMENT_CENTER
	s.add_child(hud)

	var left := _panel([18, 10, 18, 10])
	var lrow := HBoxContainer.new()
	lrow.add_theme_constant_override("separation", 12)
	lrow.add_child(DesignSystem.icon_rect("clock_00", 18))
	_gp_time = DesignSystem.pixel_label("00:00", 12, DesignSystem.GOLD)
	_gp_time.add_theme_color_override("font_shadow_color", DesignSystem.SHADOW_GOLD)
	_gp_time.add_theme_constant_override("shadow_offset_x", 2)
	_gp_time.add_theme_constant_override("shadow_offset_y", 2)
	lrow.add_child(_gp_time)
	var dv := ColorRect.new()
	dv.custom_minimum_size = Vector2(2, 20)
	dv.color = Color(0.545, 0.914, 0.816, 0.1)
	lrow.add_child(dv)
	lrow.add_child(DesignSystem.icon_rect("ender_eye", 18))
	_gp_found_text = DesignSystem.pixel_label("0/1", 12, DesignSystem.GREEN)
	_gp_found_text.add_theme_color_override("font_shadow_color", DesignSystem.SHADOW_GREEN)
	_gp_found_text.add_theme_constant_override("shadow_offset_x", 2)
	_gp_found_text.add_theme_constant_override("shadow_offset_y", 2)
	lrow.add_child(_gp_found_text)
	left.add_child(lrow)
	hud.add_child(left)

	hud.add_child(_spacer(true))

	var center_panel := _panel([18, 10, 18, 10])
	var clab := DesignSystem.pixel_label("✦ FIND THE ANOMALY", 10, DesignSystem.PINK)
	clab.add_theme_color_override("font_shadow_color", DesignSystem.SHADOW_PINK)
	clab.add_theme_constant_override("shadow_offset_x", 2)
	clab.add_theme_constant_override("shadow_offset_y", 2)
	center_panel.add_child(clab)
	hud.add_child(center_panel)

	hud.add_child(_spacer(true))

	var pause_btn := _mc_btn("❙❙ PAUSE", "default")
	pause_btn.pressed.connect(func() -> void: _go(Screen.PAUSE))
	hud.add_child(pause_btn)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.offset_top = 76
	center.offset_bottom = -56
	s.add_child(center)

	_gp_found_panel = _panel([40, 36, 40, 36])
	_gp_found_panel.custom_minimum_size = Vector2(420, 0)
	var fv := VBoxContainer.new()
	fv.alignment = BoxContainer.ALIGNMENT_CENTER
	fv.add_theme_constant_override("separation", 12)
	fv.add_child(DesignSystem.icon_rect("nether_star", 48))
	var f1 := DesignSystem.pixel_label("ANOMALY FOUND!", 18, DesignSystem.GREEN)
	f1.add_theme_color_override("font_shadow_color", DesignSystem.SHADOW_GREEN)
	f1.add_theme_constant_override("shadow_offset_x", 3)
	f1.add_theme_constant_override("shadow_offset_y", 3)
	f1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fv.add_child(f1)
	var fdiv := DesignSystem.divider()
	fdiv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fv.add_child(fdiv)
	var f2 := DesignSystem.pixel_label("+100 PTS", 24, DesignSystem.GOLD)
	f2.add_theme_color_override("font_shadow_color", DesignSystem.SHADOW_GOLD)
	f2.add_theme_constant_override("shadow_offset_x", 3)
	f2.add_theme_constant_override("shadow_offset_y", 3)
	f2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fv.add_child(f2)
	var f3 := DesignSystem.label("Calculating final score…", 20, Color(0.545, 0.914, 0.816, 0.4))
	f3.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fv.add_child(f3)
	_gp_found_panel.add_child(fv)
	center.add_child(_gp_found_panel)

	_gp_idle = VBoxContainer.new()
	_gp_idle.alignment = BoxContainer.ALIGNMENT_CENTER
	_gp_idle.add_theme_constant_override("separation", 20)
	center.add_child(_gp_idle)

	_gp_wrong_panel = _panel([24, 12, 24, 12])
	_gp_wrong_panel.add_theme_stylebox_override("panel", _mc_style(Color(0.114, 0.094, 0.122, 0.92), Color("#9B4F2C"), Color("#9B4F2C"), [24, 12, 24, 12], 0.0))
	var wlab := DesignSystem.pixel_label("✕ NOT THIS ONE…", 11, Color("#9B4F2C"))
	wlab.add_theme_color_override("font_shadow_color", Color("#1D181F"))
	wlab.add_theme_constant_override("shadow_offset_x", 2)
	wlab.add_theme_constant_override("shadow_offset_y", 2)
	wlab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_gp_wrong_panel.add_child(wlab)
	_gp_idle.add_child(_gp_wrong_panel)

	var inspect := _panel([24, 16, 24, 16])
	var iv := VBoxContainer.new()
	iv.alignment = BoxContainer.ALIGNMENT_CENTER
	iv.add_theme_constant_override("separation", 12)
	var ilab := DesignSystem.label("Approach an object to inspect", 20, Color(0.545, 0.914, 0.816, 0.4))
	ilab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	iv.add_child(ilab)
	var eslot := PanelContainer.new()
	eslot.add_theme_stylebox_override("panel", DesignSystem.slot_stylebox())
	var erow := HBoxContainer.new()
	erow.add_theme_constant_override("separation", 12)
	var ekey := DesignSystem.pixel_label("E", 11, DesignSystem.GOLD)
	ekey.add_theme_color_override("font_shadow_color", DesignSystem.SHADOW_GOLD)
	ekey.add_theme_color_override("font_outline_color", DesignSystem.GOLD)
	ekey.add_theme_constant_override("outline_size", 1)
	ekey.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ekey.custom_minimum_size = Vector2(36, 0)
	erow.add_child(ekey)
	var etext := DesignSystem.label("INSPECT OBJECT", 20, DesignSystem.WHITE)
	erow.add_child(etext)
	eslot.add_child(erow)
	iv.add_child(eslot)
	inspect.add_child(iv)
	_gp_idle.add_child(inspect)

	var demo := HBoxContainer.new()
	demo.alignment = BoxContainer.ALIGNMENT_CENTER
	demo.add_theme_constant_override("separation", 16)
	var correct := _mc_btn("✔ CORRECT (DEMO)", "green")
	correct.pressed.connect(_on_correct)
	var wrong := _mc_btn("✕ WRONG (DEMO)", "default")
	wrong.pressed.connect(_on_wrong)
	demo.add_child(correct)
	demo.add_child(wrong)
	_gp_idle.add_child(demo)

	var brow := _block_row(["grass_block_top", "dirt", "stone", "oak_planks"], 32, 40)
	brow.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	brow.offset_top = -32
	s.add_child(brow)

	return s


func _reset_gameplay() -> void:
	_gp_found = false
	_gp_found_timer = 0.0
	_gp_wrong = false
	_gp_wrong_timer = 0.0
	if _gp_time:
		_gp_time.text = "00:00"
	if _gp_found_text:
		_gp_found_text.text = "0/1"
	if _gp_idle:
		_gp_idle.visible = true
	if _gp_found_panel:
		_gp_found_panel.visible = false
	if _gp_wrong_panel:
		_gp_wrong_panel.visible = false


func _on_correct() -> void:
	_gp_found = true
	_gp_idle.visible = false
	_gp_found_panel.visible = true
	_gp_found_timer = 2.0
	_gp_found_text.text = "1/1"


func _on_wrong() -> void:
	_gp_wrong = true
	_gp_wrong_panel.visible = true
	_gp_wrong_timer = 2.0


# ── 6. LEVEL COMPLETE ─────────────────────────────────────────────────────

func _build_complete() -> Control:
	var s := Control.new()
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var bg := McTexturePanel.new()
	bg.set_tile(DesignSystem.texture("deepslate_tiles"), Vector2(64, 64), Color(0.114, 0.094, 0.122, 0.88))
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	s.add_child(bg)

	s.add_child(ParticleLayer.new())

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	s.add_child(center)

	var cv := VBoxContainer.new()
	cv.alignment = BoxContainer.ALIGNMENT_CENTER
	cv.add_theme_constant_override("separation", 24)
	center.add_child(cv)

	var banner := VBoxContainer.new()
	banner.custom_minimum_size = Vector2(560, 0)
	banner.add_child(_tex_strip("oak_planks", 24, Color(0.302, 0.420, 0.404, 0.5)))
	var bpanel := _panel([24, 24, 24, 24])
	var bv := VBoxContainer.new()
	bv.alignment = BoxContainer.ALIGNMENT_CENTER
	bv.add_theme_constant_override("separation", 8)
	bv.add_child(DesignSystem.icon_rect("nether_star", 40))
	var b1 := DesignSystem.pixel_label("LEVEL 1 COMPLETE", 10, DesignSystem.PINK)
	b1.add_theme_color_override("font_shadow_color", DesignSystem.SHADOW_PINK)
	b1.add_theme_constant_override("shadow_offset_x", 2)
	b1.add_theme_constant_override("shadow_offset_y", 2)
	b1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bv.add_child(b1)
	var b2 := DesignSystem.pixel_label("WELL DONE!", 28, Color("#EDD7AD"))
	b2.add_theme_color_override("font_shadow_color", DesignSystem.SHADOW_GOLD)
	b2.add_theme_constant_override("shadow_offset_x", 3)
	b2.add_theme_constant_override("shadow_offset_y", 3)
	b2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bv.add_child(b2)
	var b3 := DesignSystem.label("You found the Anomaly.", 20, Color(0.545, 0.914, 0.816, 0.7))
	b3.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bv.add_child(b3)
	bpanel.add_child(bv)
	banner.add_child(bpanel)
	banner.add_child(_tex_strip("oak_planks", 24, Color(0.302, 0.420, 0.404, 0.5)))
	cv.add_child(banner)

	var spanel := _panel([28, 24, 28, 24])
	spanel.custom_minimum_size = Vector2(560, 0)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	for stat in STATS:
		grid.add_child(_stat_slot(stat["icon"], stat["label"], stat["value"]))
	spanel.add_child(grid)
	cv.add_child(spanel)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 12)
	var next := _mc_btn("► PLAY AGAIN", "pink")
	next.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/game/Game3D.tscn"))
	var retry := _mc_btn("↺ RETRY", "default")
	retry.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/game/Game3D.tscn"))
	var menu := _mc_btn("⌂ MENU", "default")
	menu.pressed.connect(func() -> void: _go(Screen.MAIN))
	for b in [next, retry, menu]:
		actions.add_child(b)
	cv.add_child(actions)

	return s


func _stat_slot(icon: String, label: String, value: String) -> PanelContainer:
	var slot := PanelContainer.new()
	slot.add_theme_stylebox_override("panel", DesignSystem.slot_stylebox())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.add_child(DesignSystem.icon_rect(icon, 24))
	var vc := VBoxContainer.new()
	vc.add_theme_constant_override("separation", 2)
	var lab := DesignSystem.pixel_label(label, 8, Color(0.545, 0.914, 0.816, 0.3))
	vc.add_child(lab)
	var val := DesignSystem.pixel_label(value, 16, DesignSystem.GOLD)
	val.add_theme_color_override("font_shadow_color", DesignSystem.SHADOW_GOLD)
	val.add_theme_constant_override("shadow_offset_x", 2)
	val.add_theme_constant_override("shadow_offset_y", 2)
	vc.add_child(val)
	row.add_child(vc)
	slot.add_child(row)
	return slot


# ── 7. SETTINGS ───────────────────────────────────────────────────────────

func _build_settings() -> Control:
	var s := Control.new()
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	s.add_child(DesignSystem.backdrop())
	s.add_child(ParticleLayer.new())

	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 24
	root.offset_right = -24
	root.offset_top = 28
	root.offset_bottom = -24
	root.add_theme_constant_override("separation", 20)
	s.add_child(root)

	var head_row := HBoxContainer.new()
	var header := VBoxContainer.new()
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_theme_constant_override("separation", 8)
	var lab := DesignSystem.pixel_label("CONFIGURATION", 10, DesignSystem.PINK)
	header.add_child(lab)
	var title := DesignSystem.pixel_label("SETTINGS", 24, DesignSystem.WHITE)
	title.add_theme_color_override("font_shadow_color", DesignSystem.SHADOW_INK)
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 2)
	header.add_child(title)
	var div := DesignSystem.divider()
	div.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(div)
	head_row.add_child(header)
	var back := _mc_btn("◄ BACK", "default")
	back.pressed.connect(func() -> void: _go(Screen.MAIN))
	back.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	head_row.add_child(back)
	root.add_child(head_row)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 20)
	root.add_child(body)

	var tabs := VBoxContainer.new()
	tabs.custom_minimum_size = Vector2(180, 0)
	tabs.add_theme_constant_override("separation", 10)
	for tab_id in TAB_IDS:
		var b := _mc_btn(tab_id, "default", true)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_tab_buttons[tab_id] = b
		b.pressed.connect(func() -> void: _set_tab(tab_id))
		tabs.add_child(b)
	body.add_child(tabs)

	_settings_content = _panel([28, 24, 28, 24])
	_settings_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(_settings_content)

	for tab_id in TAB_IDS:
		_tabs_content[tab_id] = _build_tab(tab_id)
	_set_tab("AUDIO")

	return s


func _build_tab(tab_id: String) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	v.add_child(_tex_strip("oak_planks", 12, Color(0.302, 0.420, 0.404, 0.5)))

	match tab_id:
		"AUDIO":
			v.add_child(DesignSystem.pixel_label("VOLUME CONTROLS", 9, Color(0.545, 0.914, 0.816, 0.3)))
			for key in ["MASTER", "MUSIC", "SFX", "UI"]:
				var row := HBoxContainer.new()
				row.alignment = BoxContainer.ALIGNMENT_CENTER
				row.add_theme_constant_override("separation", 16)
				var name_lab := DesignSystem.label(key, 20, DesignSystem.PINK)
				name_lab.custom_minimum_size = Vector2(150, 0)
				row.add_child(name_lab)
				var slot := PanelContainer.new()
				slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				slot.add_theme_stylebox_override("panel", DesignSystem.slot_stylebox())
				var slider := _mc_slider(_vols[key], 0, 100)
				var val_label := DesignSystem.pixel_label(str(_vols[key]), 11, DesignSystem.GOLD)
				val_label.custom_minimum_size = Vector2(44, 0)
				val_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				slider.value_changed.connect(func(value: float) -> void: val_label.text = str(int(value)))
				slot.add_child(slider)
				row.add_child(slot)
				row.add_child(val_label)
				v.add_child(row)
		"GRAPHICS":
			v.add_child(DesignSystem.pixel_label("DISPLAY & QUALITY", 9, Color(0.545, 0.914, 0.816, 0.3)))
			var qrow := HBoxContainer.new()
			qrow.alignment = BoxContainer.ALIGNMENT_CENTER
			qrow.add_theme_constant_override("separation", 16)
			var qlab := DesignSystem.label("QUALITY", 20, DesignSystem.WHITE)
			qlab.custom_minimum_size = Vector2(150, 0)
			qrow.add_child(qlab)
			var segs := HBoxContainer.new()
			segs.add_theme_constant_override("separation", 6)
			for choice in ["LOW", "MED", "HIGH", "ULTRA"]:
				var b := _seg_btn(choice, choice == "HIGH")
				_qbtns[choice] = b
				b.pressed.connect(func() -> void: _set_quality(choice))
				segs.add_child(b)
			qrow.add_child(segs)
			v.add_child(qrow)
			_toggle_row("FULLSCREEN", "FULLSCREEN", v)
			_toggle_row("VSYNC", "VSYNC", v)
		"CONTROLS":
			v.add_child(DesignSystem.pixel_label("KEY BINDINGS", 9, Color(0.545, 0.914, 0.816, 0.3)))
			for entry in CONTROLS:
				v.add_child(_ctrl_row(entry[0], entry[1]))
		"GAMEPLAY":
			v.add_child(DesignSystem.pixel_label("GAME OPTIONS", 9, Color(0.545, 0.914, 0.816, 0.3)))
			_toggle_row("SHOW TIMER", "SHOW TIMER", v)
			_toggle_row("CAMERA SHAKE", "CAMERA SHAKE", v)
		"ACCESS.":
			v.add_child(DesignSystem.pixel_label("ACCESSIBILITY", 9, Color(0.545, 0.914, 0.816, 0.3)))
			var row := HBoxContainer.new()
			row.alignment = BoxContainer.ALIGNMENT_CENTER
			row.add_theme_constant_override("separation", 16)
			var ui_lab := DesignSystem.label("UI SCALE", 20, DesignSystem.WHITE)
			ui_lab.custom_minimum_size = Vector2(150, 0)
			row.add_child(ui_lab)
			var slot := PanelContainer.new()
			slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			slot.add_theme_stylebox_override("panel", DesignSystem.slot_stylebox())
			var slider := _mc_slider(float(_ui_scale), 75.0, 150.0)
			_ui_scale_value = DesignSystem.pixel_label("%d%%" % _ui_scale, 11, DesignSystem.GOLD)
			_ui_scale_value.custom_minimum_size = Vector2(56, 0)
			_ui_scale_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			slider.value_changed.connect(_on_ui_scale_changed)
			slot.add_child(slider)
			row.add_child(slot)
			row.add_child(_ui_scale_value)
			v.add_child(row)
			_toggle_row("REDUCED MOTION", "REDUCED MOTION", v)

	v.add_child(_spacer(false))

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 12)
	var apply := _mc_btn("✔ APPLY", "green")
	apply.pressed.connect(func() -> void: _go(Screen.MAIN))
	var cancel := _mc_btn("✕ CANCEL", "default")
	cancel.pressed.connect(func() -> void: _go(Screen.MAIN))
	actions.add_child(apply)
	actions.add_child(cancel)
	v.add_child(actions)

	return v


func _set_tab(tab_id: String) -> void:
	for key in _tab_buttons:
		_style_btn(_tab_buttons[key], "pink" if key == tab_id else "default")
	for child in _settings_content.get_children():
		_settings_content.remove_child(child)
	_settings_content.add_child(_tabs_content[tab_id])


func _on_ui_scale_changed(value: float) -> void:
	_ui_scale = int(value)
	if _ui_scale_value:
		_ui_scale_value.text = "%d%%" % _ui_scale


func _set_quality(choice: String) -> void:
	_quality = choice
	for key in _qbtns:
		_style_seg(_qbtns[key], key == choice)


func _seg_btn(text: String, active: bool) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", DesignSystem.pixel_font())
	b.add_theme_font_size_override("font_size", 9)
	b.custom_minimum_size = Vector2(54, 28)
	_style_seg(b, active)
	return b


func _style_seg(b: Button, active: bool) -> void:
	var bg: Color = Color(0.302, 0.420, 0.404, 0.8) if active else Color(0.114, 0.094, 0.122, 0.8)
	var fg: Color = Color("#1D181F") if active else Color("#4D6B67")
	var sb := _mc_style(bg, Color(0.545, 0.914, 0.816, 0.15), Color(0.114, 0.094, 0.122, 0.4), [10, 6, 10, 6], 0.0)
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_stylebox_override("hover", sb)
	b.add_theme_stylebox_override("pressed", sb)
	b.add_theme_stylebox_override("focus", sb)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_color_override("font_focus_color", fg)


func _toggle_row(label_text: String, key: String, parent: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var lab := DesignSystem.label(label_text, 20, DesignSystem.WHITE)
	lab.custom_minimum_size = Vector2(220, 0)
	row.add_child(lab)
	row.add_child(_spacer(true))
	var toggle := _toggle_btn(_toggles[key], func(value: bool) -> void: _toggles[key] = value)
	row.add_child(toggle)
	parent.add_child(row)


func _toggle_btn(initial: bool, on_change: Callable) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", DesignSystem.pixel_font())
	b.add_theme_font_size_override("font_size", 11)
	b.custom_minimum_size = Vector2(72, 32)
	b.text = "ON" if initial else "OFF"
	_style_toggle(b, initial)
	b.pressed.connect(func() -> void:
		var on: bool = b.text == "OFF"
		b.text = "ON" if on else "OFF"
		_style_toggle(b, on)
		on_change.call(on)
	)
	return b


func _style_toggle(b: Button, on: bool) -> void:
	var bg: Color = Color(0.302, 0.420, 0.404, 0.8) if on else Color(0.114, 0.094, 0.122, 0.8)
	var fg: Color = Color("#EDD7AD") if on else Color("#4D6B67")
	var sh: Color = Color("#1D181F") if on else Color("#1D181F")
	var sb := _mc_style(bg, Color(0.545, 0.914, 0.816, 0.15), Color(0.114, 0.094, 0.122, 0.4), [12, 6, 12, 6], 0.0)
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_stylebox_override("hover", sb)
	b.add_theme_stylebox_override("pressed", sb)
	b.add_theme_stylebox_override("focus", sb)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_color_override("font_focus_color", fg)
	b.add_theme_color_override("font_shadow_color", sh)
	b.add_theme_constant_override("shadow_offset_x", 1)
	b.add_theme_constant_override("shadow_offset_y", 1)


func _mc_slider(value: float, min_v: float, max_v: float) -> HSlider:
	var s := HSlider.new()
	s.min_value = min_v
	s.max_value = max_v
	s.step = 1.0
	s.value = value
	s.custom_minimum_size = Vector2(0, 18)
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.114, 0.094, 0.122, 0.5)
	track.border_color = Color("#4D6B67")
	track.set_border_width_all(1)
	track.content_margin_top = 3
	track.content_margin_bottom = 3
	var grab := StyleBoxFlat.new()
	grab.bg_color = Color("#8BE9D0")
	grab.border_color = Color("#1D181F")
	grab.set_border_width_all(2)
	var grab_hi: StyleBoxFlat = grab.duplicate()
	s.add_theme_stylebox_override("slider", track)
	s.add_theme_stylebox_override("grabber_area", StyleBoxEmpty.new())
	s.add_theme_stylebox_override("grabber_area_highlight", StyleBoxEmpty.new())
	s.add_theme_stylebox_override("grabber", grab)
	s.add_theme_stylebox_override("grabber_highlight", grab_hi)
	s.add_theme_constant_override("grabber_offset", 2)
	return s


func _ctrl_row(action: String, key: String) -> PanelContainer:
	var slot := PanelContainer.new()
	slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slot.add_theme_stylebox_override("panel", DesignSystem.slot_stylebox())
	var row := HBoxContainer.new()
	var a := DesignSystem.label(action, 20, Color(0.545, 0.914, 0.816, 0.7))
	row.add_child(a)
	row.add_child(_spacer(true))
	var k := DesignSystem.pixel_label(key, 9, DesignSystem.PINK)
	k.add_theme_color_override("font_outline_color", DesignSystem.PINK)
	k.add_theme_constant_override("outline_size", 1)
	k.custom_minimum_size = Vector2(64, 26)
	k.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	k.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(k)
	slot.add_child(row)
	return slot


# ── 8. HOW TO PLAY ────────────────────────────────────────────────────────

func _build_howto() -> Control:
	var s := Control.new()
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	s.add_child(DesignSystem.backdrop())
	s.add_child(ParticleLayer.new())

	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 24
	root.offset_right = -24
	root.offset_top = 28
	root.offset_bottom = -24
	root.add_theme_constant_override("separation", 20)
	s.add_child(root)

	var head_row := HBoxContainer.new()
	var header := VBoxContainer.new()
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_theme_constant_override("separation", 8)
	var lab := DesignSystem.pixel_label("TUTORIAL", 10, DesignSystem.PINK)
	header.add_child(lab)
	var title := DesignSystem.pixel_label("HOW TO PLAY", 24, DesignSystem.WHITE)
	title.add_theme_color_override("font_shadow_color", DesignSystem.SHADOW_INK)
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 2)
	header.add_child(title)
	var div := DesignSystem.divider()
	div.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(div)
	head_row.add_child(header)
	var back := _mc_btn("◄ BACK", "default")
	back.pressed.connect(func() -> void: _go(Screen.MAIN))
	back.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	head_row.add_child(back)
	root.add_child(head_row)

	var steps := VBoxContainer.new()
	steps.size_flags_vertical = Control.SIZE_EXPAND_FILL
	steps.add_theme_constant_override("separation", 14)
	root.add_child(steps)
	for step in STEPS:
		steps.add_child(_step_row(step))

	var start := _mc_btn("► START PLAYING", "pink")
	start.custom_minimum_size = Vector2(340, 56)
	start.add_theme_font_size_override("font_size", 24)
	start.alignment = HORIZONTAL_ALIGNMENT_CENTER
	start.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/game/Game3D.tscn"))
	var start_row := HBoxContainer.new()
	start_row.alignment = BoxContainer.ALIGNMENT_CENTER
	start_row.add_child(start)
	root.add_child(start_row)

	return s


func _step_row(d: Dictionary) -> PanelContainer:
	var p := _panel([24, 16, 24, 16])
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	var slot := PanelContainer.new()
	slot.add_theme_stylebox_override("panel", DesignSystem.slot_stylebox())
	slot.add_child(DesignSystem.icon_rect(d["icon"], 40))
	row.add_child(slot)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 4)
	var trow := HBoxContainer.new()
	trow.add_theme_constant_override("separation", 14)
	var n := DesignSystem.pixel_label(d["n"], 9, Color(0.545, 0.914, 0.816, 0.25))
	trow.add_child(n)
	var t := DesignSystem.pixel_label(d["title"], 13, DesignSystem.PINK)
	t.add_theme_color_override("font_shadow_color", DesignSystem.SHADOW_PINK)
	t.add_theme_constant_override("shadow_offset_x", 2)
	t.add_theme_constant_override("shadow_offset_y", 2)
	trow.add_child(t)
	col.add_child(trow)
	var desc := DesignSystem.label(d["desc"], 20, Color(0.545, 0.914, 0.816, 0.6))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_child(desc)
	row.add_child(col)
	p.add_child(row)
	return p


# ── 9. PAUSE ──────────────────────────────────────────────────────────────

func _build_pause() -> Control:
	var s := Control.new()
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var bg := McTexturePanel.new()
	bg.set_tile(DesignSystem.texture("deepslate_tiles"), Vector2(64, 64), Color(0.114, 0.094, 0.122, 0.92))
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	s.add_child(bg)

	s.add_child(ParticleLayer.new())

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	s.add_child(center)

	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(340, 0)
	box.add_child(_tex_strip("oak_planks", 32, Color(0.302, 0.420, 0.404, 0.55)))
	var panel := _panel([28, 26, 28, 26])
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 14)
	var head := HBoxContainer.new()
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override("separation", 12)
	head.add_child(DesignSystem.icon_rect("compass_16", 24))
	var plab := DesignSystem.pixel_label("PAUSED", 16, DesignSystem.WHITE)
	plab.add_theme_color_override("font_shadow_color", DesignSystem.SHADOW_INK)
	plab.add_theme_constant_override("shadow_offset_x", 2)
	plab.add_theme_constant_override("shadow_offset_y", 2)
	head.add_child(plab)
	pv.add_child(head)
	var div := DesignSystem.divider()
	div.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pv.add_child(div)
	var btns := VBoxContainer.new()
	btns.add_theme_constant_override("separation", 10)
	var resume := _mc_btn("► RESUME", "green", true)
	resume.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/game/Game3D.tscn"))
	var restart := _mc_btn("↺ RESTART LEVEL", "default", true)
	restart.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/game/Game3D.tscn"))
	var settings := _mc_btn("⚙ SETTINGS", "default", true)
	settings.pressed.connect(func() -> void: _go(Screen.SETTINGS))
	var menu := _mc_btn("⌂ MAIN MENU", "default", true)
	menu.pressed.connect(func() -> void: _go(Screen.MAIN))
	for b in [resume, restart, settings, menu]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btns.add_child(b)
	pv.add_child(btns)
	panel.add_child(pv)
	box.add_child(panel)
	box.add_child(_tex_strip("oak_planks", 32, Color(0.302, 0.420, 0.404, 0.55)))
	center.add_child(box)

	return s


# ── 10. QUIT CONFIRM ──────────────────────────────────────────────────────

func _build_quit() -> Control:
	var s := Control.new()
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var bg := McTexturePanel.new()
	bg.set_tile(DesignSystem.texture("deepslate_tiles"), Vector2(64, 64), Color(0.114, 0.094, 0.122, 0.94))
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	s.add_child(bg)

	s.add_child(ParticleLayer.new())

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	s.add_child(center)

	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(380, 0)
	box.add_child(_tex_strip("netherrack", 32, Color(0.114, 0.094, 0.122, 0.7)))
	var panel := _panel([32, 30, 32, 30])
	var pv := VBoxContainer.new()
	pv.alignment = BoxContainer.ALIGNMENT_CENTER
	pv.add_theme_constant_override("separation", 12)
	pv.add_child(DesignSystem.icon_rect("nether_star", 40))
	var t1 := DesignSystem.pixel_label("ARE YOU SURE?", 15, DesignSystem.WHITE)
	t1.add_theme_color_override("font_shadow_color", DesignSystem.SHADOW_INK)
	t1.add_theme_constant_override("shadow_offset_x", 2)
	t1.add_theme_constant_override("shadow_offset_y", 2)
	t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pv.add_child(t1)
	var t2 := DesignSystem.label("Your progress may be lost.", 20, Color(0.545, 0.914, 0.816, 0.4))
	t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pv.add_child(t2)
	var div := DesignSystem.divider()
	div.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pv.add_child(div)
	var btns := VBoxContainer.new()
	btns.add_theme_constant_override("separation", 10)
	var yes := _mc_btn("YES, QUIT", "default", true)
	yes.pressed.connect(func() -> void: get_tree().quit())
	var stay := _mc_btn("CANCEL — STAY", "green", true)
	stay.pressed.connect(func() -> void: _go(Screen.MAIN))
	for b in [yes, stay]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btns.add_child(b)
	pv.add_child(btns)
	panel.add_child(pv)
	box.add_child(panel)
	box.add_child(_tex_strip("netherrack", 32, Color(0.114, 0.094, 0.122, 0.7)))
	center.add_child(box)

	return s
