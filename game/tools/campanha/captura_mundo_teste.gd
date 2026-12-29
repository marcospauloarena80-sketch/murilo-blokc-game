extends Node
## Capturas do mundo de teste dos ginásios (Consolidação 2, F-010): liga o
## MundoTeste no tipo pedido (opcional: kit), gera os chunks do lugar do Normal
## com o WorldGenerator e o ChunkMesher do jogo e salva as vistas:
##   fachada  3/4 da frente (lado do vilarejo)
##   alto     de cima, inteiro
##   fundos   pátio de reserva: portal temático e mostruário dos blocos novos
##   torres   torres da frente de perto (coroas)
##   atlas    o atlas de blocos ampliado (para conferir os tiles)
## Precisa de janela (o headless não desenha).
## Uso: godot --path . --resolution 1280x720 res://tools/campanha/captura_mundo_teste.tscn \
##   -- <pasta_saida> <tipo> [kit]

const TerrenoShader := preload("res://assets/shaders/terreno.gdshader")
const DecoracaoShader := preload("res://assets/shaders/decoracao.gdshader")
const AguaShader := preload("res://assets/shaders/agua.gdshader")
const IDS_LUZ: Array[int] = [37, 9]
const QUADROS_ESPERA: int = 8
const VISTAS: Array[String] = ["fachada", "alto", "fundos", "torres", "atlas"]

var _quadro: int = 0
var _saida: String = ""
var _tipo: String = ""
var _fila: Array[String] = []
var _espera: int = 0
var _atual: String = ""
var _gerador: WorldGenerator
var _mesher := ChunkMesher.new()
var _material: ShaderMaterial
var _material_decoracao: ShaderMaterial
var _material_agua: ShaderMaterial
var _mundo: Node3D
var _camera: Camera3D
var _atlas: TextureRect
var _chunks: Dictionary = {}
var _montado: bool = false


func _process(_delta: float) -> void:
	_quadro += 1
	if _quadro == 1:
		_iniciar()
		return
	if _espera > 0:
		_espera -= 1
		if _espera == 0:
			var nome := "F-010_%s%s_%s.png" % [_tipo, "_kit" if MundoTeste.kit() else "", _atual]
			RenderingServer.force_draw(false)
			get_viewport().get_texture().get_image().save_png(_saida.path_join(nome))
			print("CAPTURA ", nome)
		return
	if _fila.is_empty():
		MundoTeste.definir("")
		get_tree().quit()
		return
	_atual = _fila.pop_front()
	_vista(_atual)
	_espera = QUADROS_ESPERA


func _iniciar() -> void:
	var args := OS.get_cmdline_user_args()
	_saida = args[0] if args.size() > 0 else "user://capturas_mundo_teste"
	_tipo = args[1] if args.size() > 1 else "fire"
	DirAccess.make_dir_recursive_absolute(_saida)
	MundoTeste.definir(_tipo, args.size() > 2 and args[2] == "kit")
	if not MundoTeste.ativo():
		push_error("tipo sem monumental: %s" % _tipo)
		get_tree().quit(1)
		return
	GameState.seed_atual = 1234
	Zonas.fixar_semente(1234)
	_gerador = WorldGenerator.new(1234)
	_fila.assign(VISTAS)
	_material = ShaderMaterial.new()
	_material.shader = TerrenoShader
	_material.set_shader_parameter("texturas", AtlasBlocos.textura_array())
	_material.set_shader_parameter("camada_folhas", float(AtlasBlocos.indice("folhas")))
	_material.set_shader_parameter("camada_cascata", float(AtlasBlocos.indice("cascata")))
	_material_decoracao = ShaderMaterial.new()
	_material_decoracao.shader = DecoracaoShader
	_material_decoracao.set_shader_parameter("texturas", AtlasBlocos.textura_array())
	_material_agua = ShaderMaterial.new()
	_material_agua.shader = AguaShader
	var ambiente := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.55, 0.75, 0.95)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.78, 0.85)
	env.ambient_light_energy = 0.7
	ambiente.environment = env
	add_child(ambiente)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-55, -35, 0)
	sol.light_energy = 1.1
	add_child(sol)
	_camera = Camera3D.new()
	_camera.far = 900.0
	add_child(_camera)
	_camera.current = true


func _vista(vista: String) -> void:
	if vista == "atlas":
		_mostrar_atlas()
		return
	if not _montado:
		_montar()
	var o := PlantaGinasio.origem("normal")
	var t := PlantaGinasio.tamanho("normal")
	var nivel := _gerador.nivel_do_vilarejo()
	var elevacao := int(PlantaGinasio.config("normal").get("elevacao", 0))
	var centro := Vector3(o.x + t.x / 2.0, nivel, o.y + t.y / 2.0)
	match vista:
		"fachada":
			_camera.position = Vector3(centro.x - 40, nivel + 40, o.y - 50)
			_camera.look_at(Vector3(centro.x, nivel + 10, o.y + 30))
			_camera.fov = 60
		"alto":
			_camera.position = centro + Vector3(0, 150, 0.1)
			_camera.look_at(centro)
			_camera.fov = 55
		"fundos":
			var alvo := Vector3(o.x + 34, nivel + elevacao, o.y + 163)
			_camera.position = alvo + Vector3(-10, 34, 40)
			_camera.look_at(alvo)
			_camera.fov = 60
		"torres":
			_camera.position = Vector3(centro.x, nivel + 34, o.y - 22)
			_camera.look_at(Vector3(centro.x, nivel + 24, o.y + 14))
			_camera.fov = 75


func _montar() -> void:
	_montado = true
	_mundo = Node3D.new()
	add_child(_mundo)
	var o := PlantaGinasio.origem("normal")
	var t := PlantaGinasio.tamanho("normal")
	var c0 := Vector2i(floori((o.x - 8) / 16.0), floori((o.y - 24) / 16.0))
	var c1 := Vector2i(floori((o.x + t.x + 8) / 16.0), floori((o.y + t.y + 8) / 16.0))
	for cx in range(c0.x, c1.x + 1):
		for cz in range(c0.y, c1.y + 1):
			_chunk(Vector2i(cx, cz))
	for c: Vector2i in _chunks:
		_por_chunk(c)


func _chunk(c: Vector2i) -> ChunkData:
	if not _chunks.has(c):
		_chunks[c] = _gerador.gerar_chunk(c.x, c.y)
	return _chunks[c]


func _por_chunk(c: Vector2i) -> void:
	var chunk := _chunk(c)
	var vizinho := func(lx: int, ly: int, lz: int) -> bool:
		var wx: int = c.x * 16 + lx
		var wz: int = c.y * 16 + lz
		var cc := Vector2i(floori(wx / 16.0), floori(wz / 16.0))
		if not _chunks.has(cc):
			return false
		var id := (_chunks[cc] as ChunkData).get_block(posmod(wx, 16), ly, posmod(wz, 16))
		return BlockRegistry.e_oclusor(id)
	var luzes: Array[Vector3i] = []
	var dados := chunk.dados()
	for id: int in IDS_LUZ:
		var i := dados.find(id)
		while i != -1:
			luzes.append(Vector3i(i % 16, i / 256, (i / 16) % 16))
			i = dados.find(id, i + 1)
	var malha := _mesher.construir_malha(chunk, vizinho, luzes)
	if malha == null:
		return
	var no := Node3D.new()
	no.position = Vector3(c.x * 16, 0, c.y * 16)
	var mi := MeshInstance3D.new()
	mi.mesh = malha
	mi.material_override = _material
	no.add_child(mi)
	var detalhes := _mesher.construir_detalhes(chunk, c.x * 7919 + c.y * 104729)
	for chave: String in ["decoracao", "agua"]:
		var extra: ArrayMesh = detalhes.get(chave, null)
		if extra != null:
			var inst := MeshInstance3D.new()
			inst.mesh = extra
			inst.material_override = _material_agua if chave == "agua" else _material_decoracao
			no.add_child(inst)
	_mundo.add_child(no)


func _mostrar_atlas() -> void:
	if _mundo != null:
		_mundo.visible = false
	var camada := CanvasLayer.new()
	add_child(camada)
	var fundo := ColorRect.new()
	fundo.color = Color(0.12, 0.12, 0.14)
	fundo.size = Vector2(1280, 720)
	camada.add_child(fundo)
	_atlas = TextureRect.new()
	_atlas.texture = load(AtlasBlocos.CAMINHO_PNG)
	_atlas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_atlas.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_atlas.size = Vector2(256, 416) * 1.6
	_atlas.position = Vector2(20, 20)
	camada.add_child(_atlas)
	var legenda := Label.new()
	legenda.position = Vector2(460, 20)
	legenda.add_theme_font_size_override("font_size", 14)
	var linhas := PackedStringArray(["Atlas de blocos (F-004): tiles novos a partir do 83º"])
	for i in range(82, AtlasBlocos.NOMES.size()):
		linhas.append("%d  %s" % [i, AtlasBlocos.NOMES[i]])
	legenda.text = "\n".join(linhas)
	camada.add_child(legenda)
