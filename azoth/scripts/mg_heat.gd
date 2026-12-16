extends Minigame

const DURACAO := 12.0
const ZONA_META := 0.11

var tempo := 0.0
var temp := 0.2
var dentro := 0.0
var feito := false


func _zona_centro() -> float:
	return 0.5 + 0.28 * sin(tempo * 0.9)


func _process(delta: float) -> void:
	if feito:
		return
	tempo += delta
	var aquecendo := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_action_pressed("ui_accept")
	temp = clampf(temp + (0.45 if aquecendo else -0.35) * delta, 0.0, 1.0)
	if absf(temp - _zona_centro()) <= ZONA_META:
		dentro += delta
	queue_redraw()
	if tempo >= DURACAO:
		feito = true
		finish(minf(1.0, dentro / (DURACAO * 0.75)))


func _draw() -> void:
	var r := Rect2(size.x * 0.5 - 35, size.y * 0.2, 70, size.y * 0.6)
	draw_rect(r, Color("3a2d4d"))

	var c := _zona_centro()
	var zona_y := r.position.y + r.size.y * (1.0 - (c + ZONA_META))
	draw_rect(Rect2(r.position.x - 12, zona_y, r.size.x + 24, r.size.y * ZONA_META * 2.0), Color(0.3, 0.75, 0.35, 0.8))

	var h := r.size.y * temp
	var cor := Color(0.2, 0.5, 1.0).lerp(Color(1.0, 0.3, 0.1), temp)
	draw_rect(Rect2(r.position.x + 8, r.position.y + r.size.y - h, r.size.x - 16, h), cor)

	var barra := Rect2(size.x * 0.2, size.y * 0.88, size.x * 0.6, 14)
	draw_rect(barra, Color("3a2d4d"))
	draw_rect(Rect2(barra.position, Vector2(barra.size.x * clampf(tempo / DURACAO, 0, 1), barra.size.y)), Color("ffd54f"))

	var f := ThemeDB.fallback_font
	draw_string(f, Vector2(0, size.y * 0.12), "Segure o MOUSE (ou ESPAÇO) para aquecer, solte para esfriar. Mantenha na faixa verde!", HORIZONTAL_ALIGNMENT_CENTER, size.x, 24)
