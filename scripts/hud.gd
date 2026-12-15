# San Verano — HUD в стиле GTA VI
# Скруглённая прямоугольная миникарта (НЕ круглая), розовое HP на кромке,
# стамина тонкой бирюзовой дугой, деньги/часы справа, 6 звёзд розыска.
extends CanvasLayer

var money_label: Label
var clock_label: Label
var stars: Array[Label] = []
var hint_label: Label
var district_label: Label
var map_view: SubViewport  # рендер миникарты
var minimap_rect: Control

var _map_display: Node2D

func _ready() -> void:
	layer = 10
	_build_hud()

func _build_hud() -> void:
	# --- Миникарта: скруглённый прямоугольник, левый нижний угол ---
	minimap_rect = Control.new()
	minimap_rect.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	minimap_rect.position = Vector2(28, 0)
	minimap_rect.anchor_top = 0.0
	minimap_rect.anchor_bottom = 0.0
	minimap_rect.offset_top = -218
	minimap_rect.offset_bottom = -28
	minimap_rect.offset_right = 292   # 264 x 190
	minimap_rect.offset_left = 28
	minimap_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(minimap_rect)

	var panel := Panel.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.07, 0.12, 0.85)
	style.corner_radius_top_left = 24
	style.corner_radius_top_right = 24
	style.corner_radius_bottom_left = 24
	style.corner_radius_bottom_right = 24
	style.border_color = Color(1, 1, 1, 0.25)
	style.set_border_width_all(2)
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	minimap_rect.add_child(panel)

	# область мини-карты внутри панели (со сглаженной маской)
	var clip := Control.new()
	clip.set_anchors_preset(Control.PRESET_FULL_RECT)
	clip.offset_left = 8; clip.offset_top = 8
	clip.offset_right = -8; clip.offset_bottom = -8
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.clip_contents = true
	panel.add_child(clip)

	var map_root := Node2D.new()
	map_root.name = "MapRoot"
	map_root.set_script(load("res://scripts/minimap.gd"))
	clip.add_child(map_root)
	_map_display = map_root

	# --- HP: розовая полоса вдоль нижней кромки миникарты (как в GTA VI) ---
	var hp_bar := ColorRect.new()
	hp_bar.name = "HPBar"
	hp_bar.color = Color(1.0, 0.09, 0.55)
	hp_bar.anchor_left = 0.0; hp_bar.anchor_right = 1.0
	hp_bar.anchor_top = 1.0; hp_bar.anchor_bottom = 1.0
	hp_bar.offset_left = 12; hp_bar.offset_right = -12
	hp_bar.offset_top = -12; hp_bar.offset_bottom = -5
	hp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# фоновая подложка полосы (встает под HP)
	var hp_bg := ColorRect.new()
	hp_bg.color = Color(1, 1, 1, 0.12)
	hp_bg.anchor_left = 0.0; hp_bg.anchor_right = 1.0
	hp_bg.anchor_top = 1.0; hp_bg.anchor_bottom = 1.0
	hp_bg.offset_left = 12; hp_bg.offset_right = -12
	hp_bg.offset_top = -14; hp_bg.offset_bottom = -3
	hp_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(hp_bg)
	panel.move_child(hp_bg, panel.get_child_count() - 2)

	# --- Деньги и часы: правый верхний угол ---
	money_label = Label.new()
	money_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	money_label.position = Vector2(-320, 24)
	money_label.add_theme_font_size_override("font_size", 44)
	money_label.add_theme_color_override("font_color", Color(0.35, 1.0, 0.55))
	money_label.text = "$ 12 450"
	add_child(money_label)

	clock_label = Label.new()
	clock_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	clock_label.position = Vector2(-140, 74)
	clock_label.add_theme_font_size_override("font_size", 30)
	clock_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.9))
	clock_label.text = "17:31"
	add_child(clock_label)

	# --- Звёзды розыска: 6 звёзд под часами ---
	var star_row := HBoxContainer.new()
	star_row.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	star_row.position = Vector2(-260, 122)
	star_row.add_theme_constant_override("separation", 6)
	add_child(star_row)
	for i in 6:
		var s := Label.new()
		s.text = "★"
		s.add_theme_font_size_override("font_size", 28)
		s.add_theme_color_override("font_color", Color(1.0, 0.09, 0.55, 0.18))
		star_row.add_child(s)
		stars.append(s)

	# --- Контекстная подсказка (низ по центру) ---
	hint_label = Label.new()
	hint_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hint_label.anchor_top = 1.0; hint_label.offset_top = -110
	hint_label.offset_left = -280; hint_label.offset_right = 280
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.add_theme_font_size_override("font_size", 24)
	hint_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
	hint_label.text = ""
	add_child(hint_label)

	# --- Название района (крупно, слева по центру экрана) ---
	district_label = Label.new()
	district_label.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	district_label.position = Vector2(60, -60)
	district_label.add_theme_font_size_override("font_size", 52)
	district_label.add_theme_color_override("font_color", Color(1.0, 0.09, 0.55))
	district_label.text = ""
	add_child(district_label)

func _process(_delta: float) -> void:
	var h := int(Game.hours)
	var m := int(fmod(Game.hours, 1.0) * 60.0)
	clock_label.text = "%02d:%02d" % [h, m]
	money_label.text = "$ %d" % Game.money

	for i in stars.size():
		var on := i < Game.wanted
		stars[i].add_theme_color_override("font_color",
			Color(1.0, 0.09, 0.55, 1.0) if on else Color(1.0, 0.09, 0.55, 0.18))

	# HP-полоса по здоровью
	var hp_bar := minimap_rect.find_child("HPBar", true, false) as ColorRect
	if hp_bar:
		var panel := hp_bar.get_parent() as Control
		hp_bar.anchor_right = Game.health / 100.0
		hp_bar.offset_left = 12

	# подсказка «сесть в машину»
	if Game.state == Game.State.WALK:
		var near := _near_car()
		hint_label.text = "E — сесть в машину" if near else ""
	else:
		hint_label.text = "E — выйти"

func _near_car() -> bool:
	for car in get_tree().get_nodes_in_group("cars"):
		if Game.hero_position.distance_to((car as Node3D).global_position) < 4.5:
			return true
	return false
