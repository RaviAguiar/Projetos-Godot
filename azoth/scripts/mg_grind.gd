extends Minigame

const RODADAS := 3

var rodada := 0
var pos := 0.0
var dir := 1.0
var vel := 0.8
var zona_centro := 0.5
var zona_largura := 0.18
var pontos: Array[float] = []
var feito := false


func iniciar() -> void:
	_nova_rodada()


func _nova_rodada() -> void:
	pos = 0.0
	dir = 1.0
	vel = 0.8 + rodada * 0.35
	zona_largura = 0.24 - rodada * 0.02
	zona_centro = randf_range(0.15, 0.85)


func _process(delta: float) -> void:
	if feito:
		return
	pos += dir * vel * delta
	if pos >= 1.0:
		pos = 1.0
		dir = -1.0
	elif pos <= 0.0:
		pos = 0.0
		dir = 1.0
	queue_redraw()


func _input(event: InputEvent) -> void:
	if feito:
		return
	var clique: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if clique or event.is_action_pressed("ui_accept"):
		_travar()


func _travar() -> void:
	var dist := absf(pos - zona_centro)
	var meia := zona_largura / 2.0
	var nota: float
	if dist <= meia:
		nota = 1.0 - 0.1 * (dist / meia)
	else:
		nota = clampf(0.9 - (dist - meia) / 0.4, 0.0, 0.9)
	pontos.append(nota)
	rodada += 1
	if rodada >= RODADAS:
		feito = true
		var soma := 0.0
		for n in pontos:
			soma += n
		finish(soma / RODADAS)
	else:
		_nova_rodada()


func _draw() -> void:
	var r := Rect2(size.x * 0.2, size.y * 0.45, size.x * 0.6, 50)
	draw_rect(r, Color("3a2d4d"))
	var zx := r.position.x + (zona_centro - zona_largura / 2.0) * r.size.x
	draw_rect(Rect2(zx, r.position.y, zona_largura * r.size.x, r.size.y), Color("4caf50"))
	var mx := r.position.x + pos * r.size.x
	draw_rect(Rect2(mx - 4, r.position.y - 10, 8, r.size.y + 20), Color.WHITE)
	var f := ThemeDB.fallback_font
	var txt := "Triture os ingredientes! Clique ou ESPAÇO com o marcador na zona verde (%d/%d)" % [
		mini(rodada + 1, RODADAS), RODADAS
	]
	draw_string(f, Vector2(0, size.y * 0.3), txt, HORIZONTAL_ALIGNMENT_CENTER, size.x, 24)
