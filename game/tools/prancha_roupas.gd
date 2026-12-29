extends SceneTree
## Prancha de revisão das roupas dos ginásios (D16, W15): para cada ginásio,
## o Murilo vestindo o conjunto inteiro do ginásio de frente, em três quartos e
## de costas (<ginasio>.png); depois a prancha geral com os 18 conjuntos em
## três quartos (geral.png, 3 fileiras de 6). Luz e ambiente do
## tools/estudio_avatar.gd, câmera ortográfica (mesma escala para todos).
## Precisa de janela (renderizador Compatibility, o mesmo da Web).
## Uso: godot --path . --resolution 1800x800 -s res://tools/prancha_roupas.gd \
##   -- <pasta> [ginasio | geral]   (só esse ginásio ou só a geral)
## Num processo só, o macOS às vezes para de redesenhar a janela no meio da
## fila (capturas repetidas): rode um processo por ginásio, como em
## `for g in normal rock ...; do godot ... -- <pasta> $g; done`.

const CORPO := preload("res://entities/characters/corpo_murilo.tscn")
const GINASIOS: Array[String] = [
	"normal",
	"rock",
	"fire",
	"water",
	"electric",
	"grass",
	"ice",
	"fighting",
	"poison",
	"ground",
	"flying",
	"psychic",
	"bug",
	"ghost",
	"dragon",
	"dark",
	"steel",
	"fairy",
]
const NOMES: Dictionary = {
	"normal": "Normal",
	"rock": "Pedra",
	"fire": "Fogo",
	"water": "Água",
	"electric": "Elétrico",
	"grass": "Planta",
	"ice": "Gelo",
	"fighting": "Lutador",
	"poison": "Venenoso",
	"ground": "Terra",
	"flying": "Voador",
	"psychic": "Psíquico",
	"bug": "Inseto",
	"ghost": "Fantasma",
	"dragon": "Dragão",
	"dark": "Sombrio",
	"steel": "Aço",
	"fairy": "Fada",
}
## Vistas da prancha de um ginásio: rótulo e rotação do corpo (a câmera olha
## de -Z, a frente do corpo).
const VISTAS: Array = [["frente", 0.0], ["três quartos", -0.75], ["costas", PI]]
const QUADROS_ESPERA: int = 10
const POR_FILEIRA: int = 6

var _saida: String = ""
var _tarefas: Array = []  ## [nome do arquivo, Callable que monta a cena]
var _indice: int = -1
var _espera: int = 0
var _quadro: int = 0
var _cena: Node3D
var _fileiras: Array[Image] = []


func _process(_delta: float) -> bool:
	_quadro += 1
	if _quadro == 1:
		_iniciar()
		return false
	if _espera > 0:
		_espera -= 1
		if _espera == 0:
			_salvar(_tarefas[_indice][0])
		return false
	_indice += 1
	if _indice >= _tarefas.size():
		quit()
		return true
	(_tarefas[_indice][1] as Callable).call()
	_espera = QUADROS_ESPERA
	return false


func _iniciar() -> void:
	var args := OS.get_cmdline_user_args()
	_saida = args[0] if args.size() > 0 else "user://prancha_roupas"
	DirAccess.make_dir_recursive_absolute(_saida)
	var so: String = args[1] if args.size() > 1 else ""
	for ginasio: String in GINASIOS:
		if so == "" or so == ginasio:
			_tarefas.append([ginasio, _montar_ginasio.bind(ginasio)])
	if so == "" or so == "geral":
		for f in range(0, GINASIOS.size(), POR_FILEIRA):
			_tarefas.append(["_fileira", _montar_fileira.bind(f)])


func _salvar(nome: String) -> void:
	var imagem := root.get_texture().get_image()
	if nome == "_fileira":
		_fileiras.append(imagem)
		if _fileiras.size() * POR_FILEIRA >= GINASIOS.size():
			_salvar_geral()
		return
	imagem.save_png(_saida.path_join(nome + ".png"))
	print("CAPTURA ", nome)


func _salvar_geral() -> void:
	var largura := _fileiras[0].get_width()
	var altura := _fileiras[0].get_height()
	var geral := Image.create(largura, altura * _fileiras.size(), false, _fileiras[0].get_format())
	for i in _fileiras.size():
		geral.blit_rect(_fileiras[i], Rect2i(0, 0, largura, altura), Vector2i(0, altura * i))
	geral.save_png(_saida.path_join("geral.png"))
	print("CAPTURA geral")


## Peças do ginásio na ordem do catálogo.
static func pecas_do_ginasio(ginasio: String) -> Array[String]:
	var lista: Array[String] = []
	for id: String in GuardaRoupa.pecas():
		if String(GuardaRoupa.peca(id)["ginasio"]) == ginasio:
			lista.append(id)
	return lista


func _novo_palco(largura: float) -> Node3D:
	if _cena != null:
		_cena.free()
	_cena = Node3D.new()
	root.add_child(_cena)
	_cena.add_child(_ambiente())
	_cena.add_child(_sol())
	_cena.add_child(_chao(largura))
	return _cena


func _vestido(ginasio: String) -> CorpoMurilo:
	var corpo := CORPO.instantiate() as CorpoMurilo
	var aparencia := CharacterAppearance.new()
	for id: String in pecas_do_ginasio(ginasio):
		aparencia.guarda_roupa.vestir(id, true)
	corpo.aplicar_aparencia(aparencia)
	return corpo


func _montar_ginasio(ginasio: String) -> void:
	var palco := _novo_palco(6.0)
	var espaco := 1.5
	for i in VISTAS.size():
		var corpo := _vestido(ginasio)
		corpo.position = Vector3(espaco - i * espaco, 0.0, 0.0)
		corpo.rotation.y = VISTAS[i][1]
		palco.add_child(corpo)
		palco.add_child(_rotulo(String(VISTAS[i][0]), corpo.position + Vector3(0, 1.5, 0), 44))
	var nomes: Array[String] = []
	for id: String in pecas_do_ginasio(ginasio):
		nomes.append(String(GuardaRoupa.peca(id)["nome"]))
	var titulo := "%s — %s" % [NOMES[ginasio], ", ".join(nomes)]
	palco.add_child(_rotulo(titulo, Vector3(0, 1.82, 0), 44))
	_camera(palco, 3.4, Vector3(0.0, 0.3, 0.0), false)


func _montar_fileira(primeiro: int) -> void:
	var palco := _novo_palco(8.0)
	var espaco := 1.1
	var quantos := mini(POR_FILEIRA, GINASIOS.size() - primeiro)
	var largura := espaco * (quantos - 1)
	for i in quantos:
		var ginasio: String = GINASIOS[primeiro + i]
		var corpo := _vestido(ginasio)
		corpo.position = Vector3(largura / 2.0 - i * espaco, 0.0, 0.0)
		corpo.rotation.y = -0.5
		palco.add_child(corpo)
		palco.add_child(_rotulo(NOMES[ginasio], corpo.position + Vector3(0, 1.45, 0), 56))
	_camera(palco, 6.8, Vector3(0.0, 0.2, 0.0), true)


func _camera(palco: Node3D, tamanho: float, alvo: Vector3, pela_largura: bool) -> void:
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_WIDTH if pela_largura else Camera3D.KEEP_HEIGHT
	camera.size = tamanho
	camera.position = alvo + Vector3(0.0, 1.2, -8.0)
	palco.add_child(camera)
	camera.look_at(alvo, Vector3.UP)
	camera.current = true


func _rotulo(texto: String, posicao: Vector3, tamanho: int) -> Label3D:
	var rotulo := Label3D.new()
	rotulo.text = texto
	rotulo.font_size = tamanho
	rotulo.pixel_size = 0.004
	rotulo.outline_size = 10
	rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	rotulo.position = posicao
	return rotulo


func _ambiente() -> WorldEnvironment:
	## Mesmos valores de main.tscn / estudio_avatar.gd.
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_COLOR
	ambiente.background_color = Color(0.62, 0.72, 0.86)
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color(0.9, 0.93, 1.0)
	ambiente.ambient_light_energy = 0.6
	ambiente.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	ambiente.tonemap_exposure = 0.95
	ambiente.tonemap_white = 6.0
	var no := WorldEnvironment.new()
	no.environment = ambiente
	return no


func _sol() -> DirectionalLight3D:
	var sol := DirectionalLight3D.new()
	sol.transform = Transform3D(
		Vector3(0.707107, 0.0, -0.707107),
		Vector3(-0.5, 0.707107, -0.5),
		Vector3(0.5, 0.707107, 0.5),
		Vector3(0.0, 5.0, 0.0)
	)
	sol.light_energy = 0.9
	sol.shadow_enabled = true
	sol.shadow_blur = 1.5
	return sol


func _chao(largura: float) -> MeshInstance3D:
	var chao := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(largura + 6.0, 8.0)
	chao.mesh = plano
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.45, 0.55, 0.35)
	chao.material_override = material
	chao.position.y = -0.95
	return chao
