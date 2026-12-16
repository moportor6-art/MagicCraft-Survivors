extends Control
## Menú de inicio.

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fondo := TextureRect.new()
	fondo.texture = Datos.tex("res://assets/mapa/suelo0.png")
	fondo.stretch_mode = TextureRect.STRETCH_TILE
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.modulate = Color(0.45, 0.4, 0.55)
	add_child(fondo)
	var c := VBoxContainer.new()
	c.set_anchors_preset(Control.PRESET_CENTER)
	c.offset_left = -300; c.offset_right = 300; c.offset_top = -260; c.offset_bottom = 260
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	c.add_theme_constant_override("separation", 18)
	add_child(c)
	var ic := TextureRect.new()
	ic.texture = Datos.icono_varita(1)
	ic.custom_minimum_size = Vector2(120, 120)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	c.add_child(ic)
	var t := Label.new()
	t.text = "MagicCraft Survivors"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 52)
	t.add_theme_color_override("font_color", Color(0.95, 0.8, 1.0))
	t.add_theme_color_override("font_outline_color", Color(0.15, 0.03, 0.25))
	t.add_theme_constant_override("outline_size", 12)
	c.add_child(t)
	var s := Label.new()
	s.text = "Tus varitas lanzan solas. Tú armas la cadena."
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s.add_theme_font_size_override("font_size", 20)
	c.add_child(s)
	var b := Button.new()
	b.text = "Jugar: Piso 1"
	b.custom_minimum_size = Vector2(0, 84)
	b.add_theme_font_size_override("font_size", 32)
	b.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		get_tree().change_scene_to_file("res://escenas/partida.tscn"))
	c.add_child(b)
	var v := Label.new()
	v.text = "v%s · fangame sin fines de lucro de Magicraft (Wave Game / bilibili)" % ProjectSettings.get_setting("application/config/version")
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_theme_font_size_override("font_size", 14)
	v.modulate = Color(1, 1, 1, 0.7)
	c.add_child(v)
	Sonido.musica("BGM_MainMenu")
