extends SceneTree
## Estúdio do avatar (ADR-056): abre uma janela real (renderizador
## Compatibility, o mesmo da Web), monta o corpo do Murilo com a luz e o
## ambiente de main.tscn e salva PNG das vistas de frente, costas, perfil,
## três quartos, close do rosto e pose andando. Segundo argumento: "antes"
## renderiza o corpo antigo (corpo_blocos.tscn), "theo" o CorpoTheo (ADR-057),
## "marina", "rafael", "helena" ou "andre" os corpos GLB (ADR-058: vistas a
## mais — perfis, cabelo, mochila, roupas, tênis —, quadros das cinco
## animações e uma captura do rosto por expressão); terceiro argumento
## opcional: id de um NPC de data/campanha/ginasio_normal.json (ex.:
## normal_theo) para usar as cores dele em vez das do Murilo.
## Uso: godot --path . --resolution 900x900 -s res://tools/estudio_avatar.gd \
##   -- <pasta> [antes|theo|marina|rafael|helena|andre] [id_npc | "#pele,#cabelo,#camisa,#calca"]

const CENAS: Dictionary = {
	"antes": "res://entities/characters/corpo_blocos.tscn",
	"theo": "res://entities/characters/corpo_theo.tscn",
	"marina": "res://entities/characters/corpo_marina.tscn",
	"rafael": "res://entities/characters/corpo_rafael.tscn",
	"helena": "res://entities/characters/corpo_helena.tscn",
	"andre": "res://entities/characters/corpo_andre.tscn",
}
## Vistas dos corpos GLB: nome, câmera, alvo e, opcionalmente, animação com o
## tempo do quadro ou expressão.
const VISTAS_GLB: Array = [
	["frente", Vector3(0.0, 0.15, -3.1), Vector3(0.0, 0.05, 0.0)],
	["costas", Vector3(0.0, 0.15, 3.1), Vector3(0.0, 0.05, 0.0)],
	["perfil_esq", Vector3(-3.1, 0.15, 0.0), Vector3(0.0, 0.05, 0.0)],
	["perfil_dir", Vector3(3.1, 0.15, 0.0), Vector3(0.0, 0.05, 0.0)],
	["tres_quartos", Vector3(-2.2, 0.5, -2.2), Vector3(0.0, 0.05, 0.0)],
	["rosto", Vector3(-0.35, 0.85, -1.05), Vector3(0.0, 0.78, 0.0)],
	["cabelo", Vector3(0.9, 1.3, 1.5), Vector3(0.0, 0.85, 0.2)],
	["mochila", Vector3(0.4, 0.25, 1.7), Vector3(0.0, 0.0, 0.2)],
	["roupas", Vector3(-0.5, 0.05, -1.5), Vector3(0.0, -0.05, 0.0)],
	["tenis", Vector3(0.7, -0.55, -1.3), Vector3(0.0, -0.8, 0.0)],
	["andando", Vector3(2.2, 0.4, -2.2), Vector3(0.0, 0.05, 0.0), "walk", 0.25],
	["repouso", Vector3(-2.2, 0.4, -2.2), Vector3(0.0, 0.05, 0.0), "idle", 1.2],
	["saudacao", Vector3(-2.2, 0.5, -2.2), Vector3(0.0, 0.05, 0.0), "greet", 0.7],
	["confiante", Vector3(-2.2, 0.5, -2.2), Vector3(0.0, 0.05, 0.0), "confident", 1.0],
	["surpreso", Vector3(-2.2, 0.5, -2.2), Vector3(0.0, 0.05, 0.0), "surprised", 0.3],
]
const JSON_GINASIO: String = "res://data/campanha/ginasio_normal.json"

const VISTAS: Array = [
	## nome, posição da câmera, alvo
	["frente", Vector3(0.0, 0.15, -3.1), Vector3(0.0, 0.05, 0.0)],
	["costas", Vector3(0.0, 0.15, 3.1), Vector3(0.0, 0.05, 0.0)],
	["perfil", Vector3(-3.1, 0.15, 0.0), Vector3(0.0, 0.05, 0.0)],
	["tres_quartos", Vector3(-2.2, 0.5, -2.2), Vector3(0.0, 0.05, 0.0)],
	["rosto", Vector3(-0.35, 0.85, -1.05), Vector3(0.0, 0.78, 0.0)],
	["andando", Vector3(2.2, 0.4, -2.2), Vector3(0.0, 0.05, 0.0)],
]
const QUADROS_ESPERA: int = 12
const ANGULO_PASSO: float = 0.45

var _quadro: int = 0
var _indice: int = -1
var _espera: int = 0
var _saida: String = ""
var _corpo: Node3D
var _camera: Camera3D
var _vistas: Array = VISTAS
var _animador: AnimationPlayer


func _process(_delta: float) -> bool:
	_quadro += 1
	if _quadro == 1:
		_iniciar()
		return false
	if _espera > 0:
		_espera -= 1
		if _espera == 0:
			_salvar(_vistas[_indice][0])
		return false
	_indice += 1
	if _indice >= _vistas.size():
		quit()
		return true
	_posicionar(_vistas[_indice])
	_espera = QUADROS_ESPERA
	return false


func _iniciar() -> void:
	var args := OS.get_cmdline_user_args()
	_saida = args[0] if args.size() > 0 else "user://estudio"
	var alias: String = args[1] if args.size() > 1 else ""
	DirAccess.make_dir_recursive_absolute(_saida)
	var cena := Node3D.new()
	root.add_child(cena)
	cena.add_child(_ambiente())
	cena.add_child(_sol())
	cena.add_child(_chao())
	## Alias da tabela ou um caminho res:// direto (ADR-059: NPCs de apoio).
	var caminho: String = CENAS.get(alias, "res://entities/characters/corpo_murilo.tscn")
	if alias.begins_with("res://"):
		caminho = alias
	_corpo = (load(caminho) as PackedScene).instantiate()
	_corpo.call("aplicar_aparencia", _aparencia(args[2] if args.size() > 2 else ""))
	cena.add_child(_corpo)
	_camera = Camera3D.new()
	_camera.fov = 40.0
	cena.add_child(_camera)
	_camera.current = true
	if _corpo.has_method("tocar"):
		_vistas = VISTAS_GLB.duplicate()
		for expressao: String in _corpo.get("expressoes"):
			_vistas.append(
				["expr_" + expressao, VISTAS_GLB[5][1], VISTAS_GLB[5][2], "", 0.0, expressao]
			)
		_animador = (
			_corpo.find_children("*", "AnimationPlayer", true, false).pop_front() as AnimationPlayer
		)
	_imprimir_contagem()


## Cores do NPC do ginásio pedido (campo "cores" do JSON) ou as do Murilo.
func _aparencia(id_npc: String) -> CharacterAppearance:
	var aparencia := CharacterAppearance.new()
	if id_npc == "":
		return aparencia
	if id_npc.begins_with("#"):
		## Quatro cores literais ("#pele,#cabelo,#camisa,#calca"): o "antes".
		var literais := id_npc.split(",")
		aparencia.cor_pele = Color(literais[0])
		aparencia.cor_cabelo = Color(literais[1])
		aparencia.cor_camisa = Color(literais[2])
		aparencia.cor_calca = Color(literais[3])
		return aparencia
	var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(JSON_GINASIO))
	for npc: Dictionary in dados["npcs"]:
		if String(npc["id"]) == id_npc:
			var cores: Array = npc["cores"]
			aparencia.cor_pele = Color(String(cores[0]))
			aparencia.cor_cabelo = Color(String(cores[1]))
			aparencia.cor_camisa = Color(String(cores[2]))
			aparencia.cor_calca = Color(String(cores[3]))
	return aparencia


func _ambiente() -> WorldEnvironment:
	## Mesmos valores de main.tscn: céu procedural, ambiente 0,6, filmic.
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


func _chao() -> MeshInstance3D:
	var chao := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(6.0, 6.0)
	chao.mesh = plano
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.45, 0.55, 0.35)
	chao.material_override = material
	chao.position.y = -0.95
	return chao


func _posicionar(vista: Array) -> void:
	_camera.position = vista[1]
	_camera.look_at(vista[2], Vector3.UP)
	if _corpo.has_method("tocar"):
		_posicionar_glb(vista)
		return
	var angulo: float = ANGULO_PASSO if vista[0] == "andando" else 0.0
	(_corpo.get_node("OmbroEsquerdo") as Node3D).rotation.x = angulo
	(_corpo.get_node("OmbroDireito") as Node3D).rotation.x = -angulo
	(_corpo.get_node("QuadrilEsquerdo") as Node3D).rotation.x = -angulo
	(_corpo.get_node("QuadrilDireito") as Node3D).rotation.x = angulo


## Corpo GLB: congela o quadro pedido da animação (ou o idle em 0 s) e troca a
## expressão quando a vista pede.
func _posicionar_glb(vista: Array) -> void:
	var animacao: String = vista[3] if vista.size() > 3 and vista[3] != "" else "idle"
	var tempo: float = vista[4] if vista.size() > 4 else 0.0
	_animador.play(animacao)
	_animador.seek(tempo, true)
	_animador.pause()
	_corpo.call("definir_expressao", vista[5] if vista.size() > 5 else "normal")


func _salvar(nome: String) -> void:
	var imagem := root.get_texture().get_image()
	var caminho := _saida.path_join(nome + ".png")
	imagem.save_png(caminho)
	print("CAPTURA ", caminho)


func _imprimir_contagem() -> void:
	var superficies := 0
	var vertices := 0
	var indices := 0
	var materiais: Dictionary = {}
	for no: Node in _corpo.find_children("*", "MeshInstance3D", true, false):
		var malha: Mesh = (no as MeshInstance3D).mesh
		if malha == null:
			continue
		superficies += malha.get_surface_count()
		for s in malha.get_surface_count():
			var arrays: Array = malha.surface_get_arrays(s)
			vertices += (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
			var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			indices += idx.size() if idx != null else 0
			var material: Material = malha.surface_get_material(s)
			if material != null:
				materiais[material.get_instance_id()] = true
	print(
		(
			"CONTAGEM nos=%d superficies=%d vertices=%d triangulos=%d materiais=%d"
			% [
				_corpo.find_children("*", "", true, false).size(),
				superficies,
				vertices,
				indices / 3,
				materiais.size()
			]
		)
	)
