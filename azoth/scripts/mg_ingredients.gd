extends Minigame

const DURACAO := 40.0
const RAIO_ITEM := 48.0
const PASTA := "res://scripts/"
const PASTAS := ["res://scripts/", "res://sprites/", "res://sprites/ingredientes/", "res://"]
func _achar_imagem(arquivo: String) -> String:
	for pasta in PASTAS:
		if ResourceLoader.exists(pasta + arquivo):
			return pasta + arquivo
	return ""
const ARQUIVOS := {
	"Gemini": "gemini.png",
	"Óculos": "oculos.png",
	"Python": "python.png",
	"HTML": "html.png",
	"CSS": "css.png",
	"Tênis de Corrida": "tenis.png",
	"Colar Bonito": "colar.png",
	"Affinity": "affinity.png",
	"Troféu Joinha": "trofeu.png",
}

func _carregar_texturas() -> void:
	if not texturas.is_empty():
		return
	for nome in ARQUIVOS:
		var caminho := _achar_imagem(ARQUIVOS[nome])
		if caminho == "":
			push_warning("Imagem não encontrada: " + ARQUIVOS[nome])
			continue
		var tex: Texture2D = load(caminho)
		var img := tex.get_image()
		if img.is_compressed():
			img.decompress()
		var usado := img.get_used_rect()
		if usado.size.x > 0 and usado.size.y > 0:
			img = img.get_region(usado)
		var maior := maxi(img.get_width(), img.get_height())
		if maior > 128:
			var k := 128.0 / maior
			img.resize(maxi(1, int(img.get_width() * k)), maxi(1, int(img.get_height() * k)), Image.INTERPOLATE_LANCZOS)
		texturas[nome] = ImageTexture.create_from_image(img)
static var texturas := {}
const RAIO_CALDEIRAO := 140.0
const CALDEIRAO_REGIAO := Rect2(200, 199, 577, 654)
const CALDEIRAO_ESCALA := 0.44

var tex_caldeirao: Texture2D = load("res://sprites/caldeirao.png")

const TODOS := [
	"Gemini", "Óculos", "Python",
	"HTML", "CSS", "Tênis de Corrida",
	"Colar Bonito", "Affinity", "Troféu Joinha",
]

var cores := {
	"Gemini": Color(0.45, 0.55, 0.95),
	"Óculos": Color(0.25, 0.25, 0.3),
	"Python": Color(0.25, 0.5, 0.8),
	"HTML": Color(0.9, 0.4, 0.15),
	"CSS": Color(0.4, 0.35, 0.85),
	"Tênis de Corrida": Color(0.2, 0.75, 0.55),
	"Colar Bonito": Color(0.95, 0.6, 0.85),
	"Affinity": Color(0.2, 0.7, 0.8),
	"Troféu Joinha": Color(0.95, 0.8, 0.3),
}

var itens: Array = []
var particulas: Array = []
var montado := false
var idx_arrasto := -1
var offset := Vector2.ZERO
var tempo := 0.0
var anim := 0.0
var certos := 0
var erros := 0
var feito := false
var msg := ""
var msg_timer := 0.0
var flash_erro := 0.0


func _centro() -> Vector2:
	return Vector2(size.x * 0.5, size.y * 0.74)


func _montar() -> void:
	montado = true
	_carregar_texturas()
	var lista := TODOS.duplicate()
	# ... (resto igual)
	lista.shuffle()
	var cx := size.x * 0.5
	for i in lista.size():
		var linha := int(i / 5.0)
		var col := i % 5
		var n_linha := 5 if linha == 0 else lista.size() - 5
		var home := Vector2(cx + (col - (n_linha - 1) / 2.0) * 150.0, size.y * 0.2 + linha * 130.0)
		itens.append({"nome": lista[i], "home": home, "pos": home, "dentro": false})


func _nota() -> float:
	var atraso := clampf((tempo - DURACAO * 0.5) / (DURACAO * 0.5), 0.0, 1.0)
	return (certos / 3.0) * (1.0 - 0.15 * atraso) - erros * 0.05


func _ja_dentro(nome: String) -> bool:
	for it in itens:
		if it["nome"] == nome and it["dentro"]:
			return true
	return false


func _process(delta: float) -> void:
	if not montado and size.x > 0.0:
		_montar()
	anim += delta

	var mouse := get_local_mouse_position()
	for i in itens.size():
		var it: Dictionary = itens[i]
		if it["dentro"]:
			continue
		if i == idx_arrasto:
			it["pos"] = it["pos"].lerp(mouse - offset, minf(1.0, 25.0 * delta))
		else:
			var alvo: Vector2 = it["home"] + Vector2(0, sin(anim * 2.0 + it["home"].x * 0.01) * 5.0)
			it["pos"] = it["pos"].lerp(alvo, minf(1.0, 10.0 * delta))

	for p in particulas:
		p["pos"] = p["pos"] + p["vel"] * delta
		p["vel"] = p["vel"] + Vector2(0, 400.0 * delta)
		p["vida"] -= delta
	particulas = particulas.filter(func(p): return p["vida"] > 0.0)

	msg_timer = maxf(msg_timer - delta, 0.0)
	flash_erro = maxf(flash_erro - delta, 0.0)

	if not feito:
		tempo += delta
		if tempo >= DURACAO:
			feito = true
			finish(_nota())
	queue_redraw()


func _input(event: InputEvent) -> void:
	if feito:
		return
	if not (event is InputEventMouseButton) or event.button_index != MOUSE_BUTTON_LEFT:
		return
	var m := get_local_mouse_position()
	if event.pressed:
		for i in range(itens.size() - 1, -1, -1):
			var it: Dictionary = itens[i]
			if it["dentro"]:
				continue
			if m.distance_to(it["pos"]) <= RAIO_ITEM:
				idx_arrasto = i
				offset = m - it["pos"]
				break
	elif idx_arrasto >= 0:
		_soltar(m)


func _soltar(m: Vector2) -> void:
	var it: Dictionary = itens[idx_arrasto]
	idx_arrasto = -1
	if m.distance_to(_centro()) > RAIO_CALDEIRAO:
		return

	if it["nome"] in potion["ingredientes"]:
		it["dentro"] = true
		certos += 1
		_splash(cores[it["nome"]])
		if certos >= 3:
			feito = true
			await get_tree().create_timer(0.7).timeout
			finish(_nota())
	else:
		erros += 1
		flash_erro = 0.5
		msg = "%s não faz parte dessa poção!" % it["nome"]
		msg_timer = 1.5


func _splash(cor: Color) -> void:
	for i in 14:
		var ang := randf_range(-PI * 0.9, -PI * 0.1)
		particulas.append({
			"pos": _centro() + Vector2(0, -60),
			"vel": Vector2.from_angle(ang) * randf_range(120.0, 320.0),
			"vida": randf_range(0.5, 0.9),
			"cor": cor,
		})


func _draw() -> void:
	var f := ThemeDB.fallback_font
	var c := _centro()

	# barra de tempo + instrução
	var barra := Rect2(size.x * 0.2, 46, size.x * 0.6, 8)
	draw_rect(barra, Color("3a2d4d"))
	var frac := clampf(1.0 - tempo / DURACAO, 0.0, 1.0)
	draw_rect(Rect2(barra.position, Vector2(barra.size.x * frac, barra.size.y)), Color("ffd54f").lerp(Color("e53935"), 1.0 - frac))
	draw_string(f, Vector2(0, 80), "Arraste os ingredientes certos para o caldeirão!", HORIZONTAL_ALIGNMENT_CENTER, size.x, 22)

	# prateleiras
	var cx := size.x * 0.5
	for linha in 2:
		var py := size.y * 0.2 + linha * 130.0 + 50.0
		draw_rect(Rect2(cx - 350.0, py, 700.0, 12), Color(0.36, 0.24, 0.14))

	# caldeirão
	var sobre := idx_arrasto >= 0 and get_local_mouse_position().distance_to(c) <= RAIO_CALDEIRAO
	if sobre:
		draw_circle(c, RAIO_CALDEIRAO + 14.0, Color(1.0, 0.9, 0.4, 0.18))
	var tint := Color.WHITE
	if flash_erro > 0.0:
		tint = Color(1.0, 0.45, 0.45)
	var tam := CALDEIRAO_REGIAO.size * CALDEIRAO_ESCALA
	if tex_caldeirao != null:
		draw_texture_rect_region(tex_caldeirao, Rect2(c - tam / 2.0, tam), CALDEIRAO_REGIAO, tint)
	else:
		draw_circle(c, RAIO_CALDEIRAO * 0.8, Color(0.13, 0.13, 0.17))

	# marcadores de progresso
	for i in 3:
		var pc := Vector2(c.x + (i - 1) * 28.0, c.y + tam.y / 2.0 + 16.0)
		draw_circle(pc, 9.0, Color(0.2, 0.18, 0.28))
		if i < certos:
			draw_circle(pc, 9.0, potion["cor"])
		draw_arc(pc, 9.0, 0.0, TAU, 20, Color(1, 1, 1, 0.6), 2.0)

	# itens (o que está sendo arrastado fica por cima)
	for i in itens.size():
		if i != idx_arrasto:
			_desenhar_item(itens[i], 1.0)
	if idx_arrasto >= 0:
		_desenhar_item(itens[idx_arrasto], 1.15)

	for p in particulas:
		draw_circle(p["pos"], 4.0, p["cor"])

	if msg_timer > 0.0:
		draw_string(f, Vector2(0, c.y - RAIO_CALDEIRAO - 20.0), msg, HORIZONTAL_ALIGNMENT_CENTER, size.x, 24, Color(1.0, 0.5, 0.5))


func _desenhar_item(it: Dictionary, escala: float) -> void:
	if it["dentro"]:
		return
	var f := ThemeDB.fallback_font
	var p: Vector2 = it["pos"]
	var r := RAIO_ITEM * escala
	var cor: Color = cores.get(it["nome"], Color(0.5, 0.5, 0.5))

	draw_circle(p + Vector2(4, 6), r, Color(0, 0, 0, 0.35))
	draw_circle(p, r, Color(0.96, 0.95, 0.98))

	if texturas.has(it["nome"]):
		var tex: Texture2D = texturas[it["nome"]]
		var s := tex.get_size()
		var lado := r * 1.38
		var tam := s * minf(lado / s.x, lado / s.y)
		draw_texture_rect(tex, Rect2(p - tam / 2.0, tam), false)
	else:
		draw_string(f, p + Vector2(-20, 10), it["nome"].substr(0, 1), HORIZONTAL_ALIGNMENT_CENTER, 40, 28, Color.BLACK)

	draw_arc(p, r, 0.0, TAU, 40, cor, 4.0)
	draw_string(f, p + Vector2(-70, RAIO_ITEM + 24), it["nome"], HORIZONTAL_ALIGNMENT_CENTER, 140, 16)
