extends Minigame

const DURACAO := 20.0
const VIDA := 2.4
const RAIO_MAX := 46.0
var tex_bolha: Texture2D = load("res://sprites/bolha.png")
var tempo := 0.0
var prox_spawn := 0.5
var bolhas: Array = []
var acertos := 0
var spawnadas := 0
var erros_clique := 0
var feito := false


func _process(delta: float) -> void:
	if feito:
		return
	tempo += delta
	prox_spawn -= delta
	if prox_spawn <= 0.0 and tempo < DURACAO - VIDA:
		_spawn()
		prox_spawn = lerpf(0.9, 0.45, tempo / DURACAO)

	for b in bolhas:
		b["idade"] += delta
	bolhas = bolhas.filter(func(b): return b["idade"] < VIDA)

	queue_redraw()
	if tempo >= DURACAO:
		feito = true
		var nota := minf(1.0, float(acertos) / (maxf(spawnadas, 1) * 0.8)) - erros_clique * 0.01
		finish(nota)


func _spawn() -> void:
	var margem := RAIO_MAX + 20.0
	var p := Vector2(
		randf_range(margem, size.x - margem),
		randf_range(margem + 60.0, size.y - margem)
	)
	bolhas.append({"pos": p, "idade": 0.0})
	spawnadas += 1


func _input(event: InputEvent) -> void:
	if feito:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var m := get_local_mouse_position()
		for i in range(bolhas.size() - 1, -1, -1):
			var b: Dictionary = bolhas[i]
			var r: float = RAIO_MAX * minf(b["idade"] / 0.2, 1.0)
			if m.distance_to(b["pos"]) <= r:
				bolhas.remove_at(i)
				acertos += 1
				return
		erros_clique += 1


func _draw() -> void:
	var cor: Color = potion["cor"]
	for b in bolhas:
		var idade: float = b["idade"]
		var r := RAIO_MAX * minf(idade / 0.2, 1.0)
		var p: Vector2 = b["pos"]
		if r > 1.0 and tex_bolha != null:
			draw_texture_rect(tex_bolha, Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), false)
		var restante := 1.0 - idade / VIDA
		draw_arc(p, r + 6.0, -PI / 2.0, -PI / 2.0 + TAU * restante, 32, Color(1, 0.85, 0.3), 3.0)

	var f := ThemeDB.fallback_font
	var hud := "Estoure as bolhas!   Acertos: %d   Tempo: %d" % [acertos, int(ceilf(DURACAO - tempo))]
	draw_string(f, Vector2(0, size.y - 20), hud, HORIZONTAL_ALIGNMENT_CENTER, size.x, 24)
