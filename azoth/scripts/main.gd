extends Control
var musica: AudioStreamPlayer
func _iniciar_musica() -> void:
	var stream: AudioStream = load("res://sprites/Red_Moon_Nightclub.ogg")
	var ogg := stream as AudioStreamOggVorbis
	if ogg:
		ogg.loop = true

	musica = AudioStreamPlayer.new()
	musica.stream = stream
	musica.volume_db = -8.0
	musica.finished.connect(musica.play)
	add_child(musica)
	musica.play()
var btn_debug: Button
const ESCALA_TEXTO := 1.3
func _criar_botao_debug() -> void:
	btn_debug = Button.new()
	btn_debug.toggle_mode = true
	btn_debug.flat = true
	btn_debug.text = ""
	btn_debug.custom_minimum_size = Vector2(80, 40)
	btn_debug.modulate = Color(1, 1, 1, 0)
	btn_debug.focus_mode = Control.FOCUS_NONE
	btn_debug.toggled.connect(_on_debug_toggled)
	add_child(btn_debug)
	btn_debug.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 10)
	btn_debug.grow_horizontal = Control.GROW_DIRECTION_BEGIN


func _on_debug_toggled(on: bool) -> void:
	Engine.time_scale = 4.0 if on else 1.0
	print("Debug 4x: ", "ON" if on else "OFF")


func _exit_tree() -> void:
	Engine.time_scale = 1.0
var potions := [
	{
		"nome": "Poção Minora",
		"cor": Color(0.9, 0.22, 0.21),
		"sprite": "res://sprites/frasco_minora.png",
		"ingredientes": ["Gemini", "Óculos", "Python"],
	},
	{
		"nome": "Poção Dani",
		"cor": Color(0.7, 0.62, 0.86),
		"sprite": "res://sprites/frasco_dani.png",
		"ingredientes": ["HTML", "CSS", "Tênis de Corrida"],
	},
	{
		"nome": "Poção Silvia",
		"cor": Color(0.16, 0.71, 0.96),
		"sprite": "res://sprites/frasco_silvia.png",
		"ingredientes": ["Colar Bonito", "Affinity", "Troféu Joinha"],
	},
]

const ETAPAS := [
	{"titulo": "Ingredientes", "script": "res://scripts/mg_ingredients.gd"},
	{"titulo": "Moer", "script": "res://scripts/mg_grind.gd"},
	{"titulo": "Fogo", "script": "res://scripts/mg_heat.gd"},
	{"titulo": "Bolhas", "script": "res://scripts/mg_bubbles.gd"},
]
const AZOTH_FRAMES := 8
const AZOTH_FPS := 10.0

const DUR_ANDANDO := [0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1]
const DUR_POCAO := [0.2, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1]

var azoth_spr: TextureRect
var azoth_tex: AtlasTexture
var azoth_tempo := 0.0
var azoth_w := 0.0
var azoth_h := 0.0
var azoth_durs: Array = []
var azoth_loop := true

var container: Control
var current_potion: Dictionary = {}
var scores: Array[float] = []
var step := 0
func _criar_azoth(arquivo: String, quadros: int, duracoes: Array, escala: float, loop: bool = true) -> void:
	if azoth_spr != null and is_instance_valid(azoth_spr):
		azoth_spr.get_parent().remove_child(azoth_spr)
		azoth_spr.queue_free()

	var sheet: Texture2D = load(arquivo)
	azoth_w = sheet.get_width() / float(quadros)
	azoth_h = float(sheet.get_height())
	azoth_durs = duracoes
	azoth_loop = loop
	azoth_tempo = 0.0

	azoth_tex = AtlasTexture.new()
	azoth_tex.atlas = sheet
	azoth_tex.region = Rect2(0, 0, azoth_w, azoth_h)

	azoth_spr = TextureRect.new()
	azoth_spr.texture = azoth_tex
	azoth_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	azoth_spr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	azoth_spr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	azoth_spr.custom_minimum_size = Vector2(azoth_w, azoth_h) * escala
	container.add_child(azoth_spr)
	azoth_spr.size = azoth_spr.custom_minimum_size
	azoth_spr.position = Vector2(size.x * 0.2 - 96.0, size.y * 0.5 - 144.0)


func _process(delta: float) -> void:
	if azoth_tex == null:
		return
	azoth_tempo += delta
	var total := 0.0
	for d in azoth_durs:
		total += d
	var t := azoth_tempo
	if azoth_loop:
		t = fmod(t, total)
	var quadro := azoth_durs.size() - 1
	var acum := 0.0
	for i in azoth_durs.size():
		acum += azoth_durs[i]
		if t < acum:
			quadro = i
			break
	azoth_tex.region = Rect2(quadro * azoth_w, 0, azoth_w, azoth_h)

func _ready() -> void:
	var fonte: Font = load("res://fonts/Almendra-Bold.ttf")
	ThemeDB.fallback_font = fonte
	var tema := Theme.new()
	tema.default_font = fonte
	tema.default_font_size = 26
	theme = tema

	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# ... (resto igual)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("1b1426")
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container = Control.new()
	add_child(container)
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_criar_botao_debug()
	_iniciar_musica()
	show_menu()


func _label(texto: String, tam: int = 24) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", int(tam * ESCALA_TEXTO))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _caixa_central() -> VBoxContainer:
	var center := CenterContainer.new()
	container.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	center.add_child(box)
	return box


func clear_screen() -> void:
	azoth_tex = null
	azoth_spr = null
	for c in container.get_children():
		c.queue_free()

func show_menu() -> void:
	clear_screen()
	var box := _caixa_central()
	box.add_child(_label("Azoth, o Alquimista", 44))
	box.add_child(_label("Escolha qual poção preparar:", 22))
	for p in potions:
		var b := Button.new()
		b.text = p["nome"]
		b.custom_minimum_size = Vector2(380, 58)
		b.pressed.connect(start_potion.bind(p))
		box.add_child(b)
	_criar_azoth("res://sprites/azoth_andando.png", 8, DUR_ANDANDO, 0.75)


func start_potion(p: Dictionary) -> void:
	current_potion = p
	scores.clear()
	step = 0
	run_step()


func run_step() -> void:
	clear_screen()
	var mg: Minigame = load(ETAPAS[step]["script"]).new()
	container.add_child(mg)
	mg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mg.setup(current_potion)
	mg.finished.connect(_on_finished)

	var header := _label("%s — Etapa %d/%d: %s" % [
		current_potion["nome"], step + 1, ETAPAS.size(), ETAPAS[step]["titulo"]
	], 26)
	container.add_child(header)
	header.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)


func _on_finished(score: float) -> void:
	scores.append(score)
	step += 1
	clear_screen()
	var box := _caixa_central()
	box.add_child(_label("Etapa concluída: %d%%" % int(score * 100), 36))
	await get_tree().create_timer(1.2).timeout
	if step >= ETAPAS.size():
		show_result()
	else:
		run_step()


func show_result() -> void:
	clear_screen()
	var soma := 0.0
	for s in scores:
		soma += s
	var q := soma / scores.size()
	_criar_azoth("res://sprites/azoth_pocao.png", 7, DUR_POCAO, 1.0)

	var rank := "Poção falha..."
	if q >= 0.85:
		rank = "Obra-prima!"
	elif q >= 0.6:
		rank = "Poção de boa qualidade"
	elif q >= 0.3:
		rank = "Poção comum"

	var box := _caixa_central()
	box.add_child(_label(current_potion["nome"], 40))

	var frasco := TextureRect.new()
	frasco.texture = load(current_potion["sprite"])
	frasco.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frasco.custom_minimum_size = Vector2(192, 192)
	frasco.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frasco.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	frasco.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	frasco.modulate = Color.WHITE if q >= 0.4 else Color(0.4, 0.35, 0.3)
	box.add_child(frasco)

	box.add_child(_label("%s  (%d%%)" % [rank, int(q * 100)], 30))
	for i in ETAPAS.size():
		box.add_child(_label("%s: %d%%" % [ETAPAS[i]["titulo"], int(scores[i] * 100)], 20))

	var b_repetir := Button.new()
	b_repetir.text = "Fazer esta poção de novo"
	b_repetir.custom_minimum_size = Vector2(300, 52)
	b_repetir.pressed.connect(start_potion.bind(current_potion))
	box.add_child(b_repetir)

	var b_menu := Button.new()
	b_menu.text = "Voltar ao menu"
	b_menu.custom_minimum_size = Vector2(300, 52)
	b_menu.pressed.connect(show_menu)
	box.add_child(b_menu)
