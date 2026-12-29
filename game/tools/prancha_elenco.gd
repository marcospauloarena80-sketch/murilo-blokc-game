extends SceneTree
## Prancha coletiva do elenco (ADR-059): monta vários corpos lado a lado, com
## a luz e o ambiente do tools/estudio_avatar.gd, e salva uma vista de frente e
## uma em três quartos com câmera ortográfica (mesma escala para todos).
## Uso: godot --path . --resolution 2600x600 -s res://tools/prancha_elenco.gd \
##   -- <pasta> <cena1,cena2,...>   (cenas res:// de corpos: CorpoMurilo, CorpoTheo, CorpoGltf)

const ESPACO: float = 1.0
const ALTURA_VISIVEL: float = 3.0
const QUADROS_ESPERA: int = 14
const VISTAS: Array = [["frente", 0.0], ["tres_quartos", -0.6]]

var _quadro: int = 0
var _indice: int = -1
var _espera: int = 0
var _saida: String = ""
var _corpos: Array[Node3D] = []
var _camera: Camera3D


func _process(_delta: float) -> bool:
	_quadro += 1
	if _quadro == 1:
		_iniciar()
		return false
	if _espera > 0:
		_espera -= 1
		if _espera == 0:
			var imagem := root.get_texture().get_image()
			imagem.save_png(_saida.path_join(VISTAS[_indice][0] + ".png"))
			print("CAPTURA ", VISTAS[_indice][0])
		return false
	_indice += 1
	if _indice >= VISTAS.size():
		quit()
		return true
	for corpo: Node3D in _corpos:
		corpo.rotation.y = VISTAS[_indice][1]
	_espera = QUADROS_ESPERA
	return false


func _iniciar() -> void:
	var args := OS.get_cmdline_user_args()
	_saida = args[0]
	DirAccess.make_dir_recursive_absolute(_saida)
	var cenas := args[1].split(",")
	var cena := Node3D.new()
	root.add_child(cena)
	cena.add_child(_ambiente())
	cena.add_child(_sol())
	cena.add_child(_chao(cenas.size()))
	var largura := ESPACO * (cenas.size() - 1)
	for i in cenas.size():
		var corpo := (load(cenas[i]) as PackedScene).instantiate() as Node3D
		corpo.call("aplicar_aparencia", CharacterAppearance.new())
		## A câmera olha de −Z: o primeiro da lista fica à esquerda de quem vê (+X).
		corpo.position = Vector3(largura / 2.0 - i * ESPACO, 0.0, 0.0)
		cena.add_child(corpo)
		_corpos.append(corpo)
		if corpo.has_method("tocar"):
			var animador := (
				corpo.find_children("*", "AnimationPlayer", true, false).pop_front()
				as AnimationPlayer
			)
			animador.play("idle")
			animador.seek(0.0, true)
			animador.pause()
	_camera = Camera3D.new()
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.size = ALTURA_VISIVEL
	_camera.position = Vector3(0.0, 1.6, -8.0)
	cena.add_child(_camera)
	_camera.look_at(Vector3(0.0, 0.1, 0.0), Vector3.UP)
	_camera.current = true
	print("PRANCHA %d corpos, %.1f m de largura" % [cenas.size(), largura + 1.0])


func _ambiente() -> WorldEnvironment:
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


func _chao(quantos: int) -> MeshInstance3D:
	var chao := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(ESPACO * quantos + 6.0, 8.0)
	chao.mesh = plano
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.45, 0.55, 0.35)
	chao.material_override = material
	chao.position.y = -0.95
	return chao
