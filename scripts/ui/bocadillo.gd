extends PanelContainer
## 2.1.4: bocadillo de cómic para lo que dicen los NPC durante la partida.
## Antes la frase salía como aviso de una sola línea en el centro y en el móvil se salía de la pantalla.
## Ahora es una viñeta blanca con borde negro y "colita" que apunta al personaje que habla; el texto baja de línea,
## el ancho se ajusta a la pantalla y el globo nunca se sale de ella. Se cierra solo o tocándolo.
## Uso (desde el HUD): var b = Bocadillo.new(); b.configurar(nombre, texto, pos_mundo, segundos); capa.add_child(b)
## Sin class_name.

var pos_mundo := Vector2.ZERO
var objetivo: Node2D = null       # si se da, el globo lo sigue
var duracion := 5.0
var _t := 0.0
var _punta := Vector2.ZERO        # punta de la colita, en coordenadas locales
var _nombre: Label
var _texto: Label

static func estilo() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.99, 0.97, 0.92)
	s.border_color = Color(0.06, 0.04, 0.08)
	s.set_border_width_all(4)
	s.set_corner_radius_all(22)
	s.content_margin_left = 18; s.content_margin_right = 18
	s.content_margin_top = 10; s.content_margin_bottom = 12
	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = 6
	s.shadow_offset = Vector2(3, 4)
	return s

func configurar(nombre: String, texto: String, pos: Vector2, seg: float = 5.0, sigue: Node2D = null) -> void:
	pos_mundo = pos
	objetivo = sigue
	duracion = clampf(seg, 2.5, 12.0)
	add_theme_stylebox_override("panel", estilo())
	mouse_filter = Control.MOUSE_FILTER_STOP
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(v)
	if nombre != "":
		_nombre = Label.new()
		_nombre.text = nombre
		_nombre.add_theme_font_size_override("font_size", 22)
		_nombre.add_theme_color_override("font_color", Color(0.45, 0.18, 0.55))
		_nombre.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(_nombre)
	_texto = Label.new()
	_texto.text = texto
	_texto.add_theme_font_size_override("font_size", 22 if texto.length() < 90 else 20)
	_texto.add_theme_color_override("font_color", Color(0.1, 0.07, 0.12))
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(_texto)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var vp := get_viewport().get_visible_rect().size
	# ancho cómodo para leer: casi toda la pantalla en vertical, como mucho 560 px
	var ancho := minf(vp.x * 0.86, 560.0)
	_texto.custom_minimum_size.x = ancho - 40.0
	modulate.a = 0.0
	scale = Vector2(0.85, 0.85)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "modulate:a", 1.0, 0.15)
	tw.tween_property(self, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_colocar()

func _gui_input(ev: InputEvent) -> void:
	if (ev is InputEventMouseButton and ev.pressed) or (ev is InputEventScreenTouch and ev.pressed):
		accept_event()
		_t = maxf(_t, duracion - 0.3)

func _process(dt: float) -> void:
	_t += dt
	if objetivo != null and is_instance_valid(objetivo):
		pos_mundo = objetivo.global_position
	_colocar()
	if _t > duracion - 0.4:
		modulate.a = clampf((duracion - _t) / 0.4, 0.0, 1.0)
	if _t >= duracion:
		queue_free()

## Encima del que habla; si no cabe, debajo. Nunca se sale de la pantalla.
func _colocar() -> void:
	var vp := get_viewport().get_visible_rect().size
	var p: Vector2 = get_viewport().get_canvas_transform() * pos_mundo
	var t := get_combined_minimum_size()
	size = t
	pivot_offset = Vector2(t.x / 2.0, t.y)
	var arriba := p.y - 110.0 - t.y > 70.0
	var y := (p.y - 110.0 - t.y) if arriba else (p.y + 40.0)
	var x := clampf(p.x - t.x / 2.0, 10.0, maxf(10.0, vp.x - t.x - 10.0))
	y = clampf(y, 70.0, maxf(70.0, vp.y - t.y - 150.0))
	position = Vector2(x, y)
	var px := clampf(p.x - x, 30.0, t.x - 30.0)
	_punta = Vector2(px, t.y + 26.0) if arriba else Vector2(px, -26.0)
	queue_redraw()

func _draw() -> void:
	# colita del bocadillo apuntando a quien habla
	var abajo := _punta.y > 0
	var base_y := size.y - 3.0 if abajo else 3.0
	var a := Vector2(_punta.x - 14.0, base_y)
	var b := Vector2(_punta.x + 14.0, base_y)
	var borde := Color(0.06, 0.04, 0.08)
	var crece := 6.0 if abajo else -6.0
	draw_colored_polygon(PackedVector2Array([a + Vector2(-5, 0), b + Vector2(5, 0), _punta + Vector2(0, crece)]), borde)
	draw_colored_polygon(PackedVector2Array([a + Vector2(0, -2 if abajo else 2), b + Vector2(0, -2 if abajo else 2), _punta]), Color(0.99, 0.97, 0.92))
