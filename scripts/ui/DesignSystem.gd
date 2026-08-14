class_name DesignSystem
extends RefCounted

## Design system for the LOST Godot prototype.
## Faithful port of the Figma "Create Similar Design" reference:
## Minecraft-inspired chunky UI, Snow White + Sakura Pink + Spring Green,
## Press Start 2P for headings and VT323 for body text.

# ── Neutrals / Dusk theme ────────────────────────────────────────────────
const WHITE := Color("#8BE9D0")
const LIGHT_GRAY := Color("#8BE9D0")
const GRAY := Color("#4D6B67")
const BLACK := Color("#1D181F")
const BROWN := Color("#9B4F2C")

# ── Warm tones ───────────────────────────────────────────────────────────
const RED := Color("#9B4F2C")
const ORANGE := Color("#9B4F2C")
const YELLOW := Color("#EDD7AD")
const PINK := Color("#8BE9D0")        # mint accent text
const PINK_DEEP := Color("#6D2F89")   # deep purple fill
const MAGENTA := Color("#6D2F89")

# ── Cool tones ───────────────────────────────────────────────────────────
const LIME := Color("#8BE9D0")
const GREEN := Color("#8BE9D0")       # mint success text
const GREEN_DEEP := Color("#4D6B67")
const CYAN := Color("#4D6B67")        # muted teal
const LIGHT_BLUE := Color("#8BE9D0")
const BLUE := Color("#4D6B67")
const PURPLE := Color("#6D2F89")

# ── Surfaces / semantic ─────────────────────────────────────────────────
const INK := Color("#1D181F")
const INK_RAISE := Color("#1D181F")
const SURFACE := Color("#1D181F")
const SURFACE_HI := Color("#4D6B67")
const LINE := Color("#4D6B67")
const LINE_HI := Color("#4D6B67")

const ACCENT := CYAN
const ACCENT_HI := Color("#8BE9D0")
const ACCENT_DIM := Color("#1D181F")
const ON_ACCENT := Color("#8BE9D0")
const GOLD := Color("#EDD7AD")
const TEXT := WHITE
const TEXT_DIM := Color("#4D6B67")
const DANGER := RED

const SNOW_WHITE := Color("#EDD7AD")
const SPRING_GREEN := GREEN_DEEP
const SPRING_LIGHT := LIME

const CHIP_BG := Color(0.114, 0.094, 0.122, 0.82)

const DIFFICULTY_EASY := LIME
const DIFFICULTY_MEDIUM := GOLD
const DIFFICULTY_HARD := Color("#9B4F2C")

# ── Text shadows (pixel hard shadows, like the web reference) ───────────
const SHADOW_INK := Color("#1D181F")
const SHADOW_PINK := Color("#1D181F")
const SHADOW_GREEN := Color("#1D181F")
const SHADOW_GOLD := Color("#1D181F")

# ── Type scale ───────────────────────────────────────────────────────────
const FS_DISPLAY := 38
const FS_TITLE := 24
const FS_HEADING := 16
const FS_BODY := 22
const FS_CAPTION := 18
const FS_HUD := 22

# Square chunky corners, like the web reference (.mc-panel / .mc-btn).
const BTN_RADIUS := 0
const PANEL_RADIUS := 0
const PANEL_MARGIN := [22, 18, 22, 18]

# ── Fonts / textures (lazy-loaded, safe fallback) ───────────────────────
static var _pixel_font: Font = null
static var _vt_font: Font = null
static var _icon_fallback: Font = null
static var _tex_cache: Dictionary = {}
static var _shared_theme: Theme = null


static func pixel_font() -> Font:
	if _pixel_font != null:
		return _pixel_font
	var ff := FontFile.new()
	if ff.load_dynamic_font("res://assets/fonts/PressStart2P-Regular.ttf") == OK:
		ff.set("antialiasing", TextServer.FONT_ANTIALIASING_NONE)
		var fb := _system_fallback()
		if fb != null:
			ff.set_fallbacks([fb])
		_pixel_font = ff
	else:
		_pixel_font = ThemeDB.fallback_font
	return _pixel_font


static func vt_font() -> Font:
	if _vt_font != null:
		return _vt_font
	var ff := FontFile.new()
	if ff.load_dynamic_font("res://assets/fonts/VT323-Regular.ttf") == OK:
		ff.set("antialiasing", TextServer.FONT_ANTIALIASING_NONE)
		var fb := _system_fallback()
		if fb != null:
			ff.set_fallbacks([fb])
		_vt_font = ff
	else:
		_vt_font = ThemeDB.fallback_font
	return _vt_font


## Windows "Segoe UI Symbol" supplies the glyphs (✕ ✔ ⛏ ⊞ ⚙ ⌂ ❙ …) that the
## two game fonts do not include, so nothing renders as a missing box.
static func _system_fallback() -> Font:
	if _icon_fallback != null:
		return _icon_fallback
	var ff := FontFile.new()
	if ff.load_dynamic_font("C:/Windows/Fonts/seguisym.ttf") == OK:
		var emoji := FontFile.new()
		if emoji.load_dynamic_font("C:/Windows/Fonts/seguiemj.ttf") == OK:
			ff.set_fallbacks([emoji])
		_icon_fallback = ff
	else:
		_icon_fallback = null
	return _icon_fallback


static func texture(key: String) -> Texture2D:
	if _tex_cache.has(key):
		return _tex_cache[key]
	var path := "res://assets/textures/%s.png" % key
	var img := Image.load_from_file(path)
	var tex: Texture2D = null
	if img != null:
		tex = ImageTexture.create_from_image(img)
	if tex == null:
		var fallback := Image.create(16, 16, false, Image.FORMAT_RGBA8)
		fallback.fill(Color(0.114, 0.094, 0.122))
		tex = ImageTexture.create_from_image(fallback)
	_tex_cache[key] = tex
	return tex


static func accent_for(index: int) -> Color:
	return GRAY


static func on_accent(bg: Color) -> Color:
	return Color("#1D181F") if bg.get_luminance() > 0.5 else Color("#8BE9D0")


static func difficulty_color(difficulty: String) -> Color:
	match difficulty.to_upper():
		"EASY":
			return DIFFICULTY_EASY
		"MEDIUM", "NORMAL":
			return DIFFICULTY_MEDIUM
		"HARD":
			return DIFFICULTY_HARD
	return GRAY


static func build_theme() -> Theme:
	if _shared_theme != null:
		return _shared_theme

	var t := Theme.new()
	t.default_font = vt_font()
	t.default_font_size = FS_BODY

	# Buttons ────────────────────────────────────────────────
	t.set_stylebox("normal", "Button", _mc_stylebox(Color("#1D181F"), Color(0.545, 0.914, 0.816, 0.25), Color(0.114, 0.094, 0.122, 0.5), BTN_RADIUS, [16, 10, 16, 10], 4.0, 2.0))
	t.set_stylebox("hover", "Button", _mc_stylebox(Color("#4D6B67"), Color(0.545, 0.914, 0.816, 0.35), Color(0.114, 0.094, 0.122, 0.5), BTN_RADIUS, [16, 10, 16, 10], 4.0, 2.0))
	t.set_stylebox("pressed", "Button", _mc_stylebox(Color("#1D181F"), Color(0.114, 0.094, 0.122, 0.4), Color(0.545, 0.914, 0.816, 0.1), BTN_RADIUS, [16, 10, 16, 10], 0.0, 0.0))
	t.set_stylebox("focus", "Button", _mc_stylebox(Color("#1D181F"), GOLD, Color(0.114, 0.094, 0.122, 0.5), BTN_RADIUS, [16, 10, 16, 10], 4.0, 2.0))
	t.set_stylebox("hover_pressed", "Button", _mc_stylebox(Color("#1D181F"), Color(0.114, 0.094, 0.122, 0.4), Color(0.545, 0.914, 0.816, 0.1), BTN_RADIUS, [16, 10, 16, 10], 0.0, 0.0))
	t.set_color("font_color", "Button", Color("#8BE9D0"))
	t.set_color("font_hover_color", "Button", Color("#EDD7AD"))
	t.set_color("font_pressed_color", "Button", Color("#8BE9D0"))
	t.set_color("font_focus_color", "Button", Color("#8BE9D0"))
	t.set_color("font_shadow_color", "Button", SHADOW_INK)
	t.set_font_size("font_size", "Button", FS_BODY)
	t.set_constant("min_height", "Button", 44)

	# Labels ─────────────────────────────────────────────────
	t.set_color("font_color", "Label", TEXT)
	t.set_color("font_shadow_color", "Label", SHADOW_INK)
	t.set_constant("shadow_offset_x", "Label", 2)
	t.set_constant("shadow_offset_y", "Label", 2)
	t.set_font_size("font_size", "Label", FS_BODY)

	# Panels (mc-panel look) ────────────────────────────────
	t.set_stylebox("panel", "PanelContainer", _mc_stylebox(Color(0.114, 0.094, 0.122, 0.92), LINE_HI, Color("#1D181F"), PANEL_RADIUS, PANEL_MARGIN, 8.0, 2.0))
	t.set_stylebox("panel", "Panel", _mc_stylebox(Color(0.114, 0.094, 0.122, 0.92), LINE_HI, Color("#1D181F"), PANEL_RADIUS, [0, 0, 0, 0], 6.0, 2.0))

	# Sliders ────────────────────────────────────────────────
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.114, 0.094, 0.122, 0.5)
	track.border_color = Color("#4D6B67")
	track.set_border_width_all(1)
	track.content_margin_top = 3
	track.content_margin_bottom = 3

	var fill := StyleBoxFlat.new()
	fill.bg_color = ACCENT_HI
	fill.set_corner_radius_all(2)

	var grab := StyleBoxFlat.new()
	grab.bg_color = GOLD
	grab.border_color = Color("#1D181F")
	grab.set_border_width_all(2)

	t.set_stylebox("slider", "HSlider", track)
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	t.set_stylebox("grabber", "HSlider", grab)
	t.set_stylebox("grabber_highlight", "HSlider", grab)
	t.set_constant("grabber_offset", "HSlider", 2)

	_shared_theme = t
	return t


# ── Factories ─────────────────────────────────────────────────────────────

static func button(text: String, primary: bool = false, accent: Color = ACCENT) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_ALL
	if primary or accent != ACCENT:
		b.add_theme_stylebox_override("normal", _mc_stylebox(accent, ACCENT_HI, SHADOW_PINK, BTN_RADIUS, [16, 10, 16, 10], 4.0, 2.0))
		b.add_theme_stylebox_override("hover", _mc_stylebox(ACCENT_HI, Color("#8BE9D0"), SHADOW_PINK, BTN_RADIUS, [16, 10, 16, 10], 4.0, 2.0))
		b.add_theme_stylebox_override("pressed", _mc_stylebox(SHADOW_PINK, Color(0.114, 0.094, 0.122, 0.4), SHADOW_INK, BTN_RADIUS, [16, 10, 16, 10], 0.0, 0.0))
		var fg := on_accent(accent)
		b.add_theme_color_override("font_color", fg)
		b.add_theme_color_override("font_hover_color", Color("#1D181F"))
		b.add_theme_color_override("font_pressed_color", fg)
	return b


static func label(text: String, size: int = FS_BODY, color: Color = TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", vt_font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func pixel_label(text: String, size: int = FS_HEADING, color: Color = TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", pixel_font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func title(text: String, size: int = FS_DISPLAY) -> Label:
	var l := pixel_label(text, size)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_outline_color", INK)
	l.add_theme_constant_override("outline_size", 3)
	l.add_theme_color_override("font_shadow_color", SHADOW_PINK)
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l


static func caption(text: String) -> Label:
	return label(text, FS_CAPTION, TEXT_DIM)


static func scrim(alpha: float = 0.72) -> ColorRect:
	var cr := ColorRect.new()
	cr.color = Color(0.114, 0.094, 0.122, alpha)
	cr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return cr


static func backdrop() -> Control:
	var p := McTexturePanel.new()
	p.name = "Backdrop"
	p.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.set_tile(texture("deepslate_tiles"), Vector2(64, 64), Color(0.114, 0.094, 0.122, 0.86))
	return p


static func panel() -> PanelContainer:
	return PanelContainer.new()


## Minecraft-style panel with a tiled texture background + translucent scrim.
static func texture_panel(texture_key: String, tile: int = 32, overlay := Color(0.114, 0.094, 0.122, 0.78)) -> PanelContainer:
	var p := McTexturePanel.new()
	p.set_tile(texture(texture_key), Vector2(tile, tile), overlay)
	return p


static func strip(texture_key: String, height: int, overlay := Color(0.114, 0.094, 0.122, 0.5)) -> PanelContainer:
	var s := McTexturePanel.new()
	s.custom_minimum_size = Vector2(0, height)
	s.set_tile(texture(texture_key), Vector2(32, 32), overlay)
	return s


static func icon_rect(key: String, size: int = 32) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = texture(key)
	tr.custom_minimum_size = Vector2(size, size)
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	return tr


static func accent_bar(width: int = 80, accent: Color = ACCENT) -> Panel:
	var p := Panel.new()
	p.custom_minimum_size = Vector2(width, 4)
	p.add_theme_stylebox_override("panel", _bevel(accent, 2, ACCENT_HI, 1, [0, 0, 0, 0], 2.0, 1.0))
	return p


static func divider() -> Control:
	return MCDivider.new()


static func slot_stylebox() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.114, 0.094, 0.122, 0.7)
	sb.border_width_left = 2
	sb.border_width_top = 2
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.border_color = Color(0.114, 0.094, 0.122, 0.7)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	sb.set_corner_radius_all(0)
	return sb


static func header(label_text: String, bar_width: int = 80, accent: Color = ACCENT) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	var bar := Panel.new()
	bar.custom_minimum_size = Vector2(bar_width, 4)
	bar.add_theme_stylebox_override("panel", _bevel(accent, 2, ACCENT_HI, 1, [0, 0, 0, 0], 2.0, 1.0))
	bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var l := title(label_text, FS_TITLE)
	box.add_child(l)
	box.add_child(bar)
	return box


# ── StyleBox helpers ──────────────────────────────────────────────────────

static func _sb(
	bg: Color,
	border: Color,
	radius: int,
	border_width: int = 1,
	margins: Array = [18, 10, 18, 10]
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = margins[0]
	sb.content_margin_top = margins[1]
	sb.content_margin_right = margins[2]
	sb.content_margin_bottom = margins[3]
	sb.anti_aliasing = true
	return sb


static func _bevel(
	bg: Color,
	radius: int = BTN_RADIUS,
	border: Color = LINE_HI,
	border_width: int = 2,
	margins: Array = [18, 10, 18, 10],
	shadow_size: float = 4.0,
	shadow_offset_y: float = 2.0
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.border_width_left = border_width + 1
	sb.border_width_top = border_width + 1
	sb.border_width_right = border_width
	sb.border_width_bottom = border_width
	sb.border_color = border
	sb.content_margin_left = margins[0]
	sb.content_margin_top = margins[1]
	sb.content_margin_right = margins[2]
	sb.content_margin_bottom = margins[3]
	sb.shadow_color = Color(0.114, 0.094, 0.122, 0.55)
	sb.shadow_size = shadow_size
	sb.shadow_offset = Vector2(0, shadow_offset_y)
	sb.anti_aliasing = true
	return sb


## Minecraft block-style box with separate light (top/left) and dark
## (bottom/right) border colors, plus drop shadow.
static func _mc_stylebox(
	bg: Color,
	hi: Color,
	lo: Color,
	radius: int = BTN_RADIUS,
	margins: Array = [16, 10, 16, 10],
	shadow_size: float = 4.0,
	shadow_offset_y: float = 2.0
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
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
	sb.shadow_offset = Vector2(0, shadow_offset_y)
	sb.anti_aliasing = true
	return sb
