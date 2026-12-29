extends Node
## Capturas dos ginásios da jornada (ADR-061, frente MUNDO): gera os chunks em
## volta de cada prédio com o WorldGenerator e o ChunkMesher do jogo e salva
## três vistas por tipo: "fachada" (de fora, 3/4 do sul), "planta" (de cima,
## sem o telhado e as paredes acima do piso + 4) e "zona" (a área selvagem ao
## sul do prédio). Precisa de janela (o headless não desenha).
## Uso: godot --path . --resolution 1280x720 res://tools/captura_ginasios.tscn \
##   -- <pasta_saida> [semente] [tipo1,tipo2,...]

const TerrenoShader := preload("res://assets/shaders/terreno.gdshader")
const DecoracaoShader := preload("res://assets/shaders/decoracao.gdshader")
const AguaShader := preload("res://assets/shaders/agua.gdshader")
const IDS_LUZ: Array[int] = [37, 9]
const QUADROS_ESPERA: int = 8
const ALTURA_CORTE: int = 4

var _quadro: int = 0
var _saida: String = ""
var _semente: int = 1234
var _tipos: Array[String] = []
var _fila: Array = []  ## [tipo, vista]
var _espera: int = 0
var _atual: Array = []
var _gerador: WorldGenerator
var _mesher := ChunkMesher.new()
var _material: ShaderMaterial
var _material_decoracao: ShaderMaterial
var _material_agua: ShaderMaterial
var _mundo: Node3D
var _camera: Camera3D
var _chunks: Dictionary = {}


func _process(_delta: float) -> void:
	_quadro += 1
	if _quadro == 1:
		_iniciar()
		return
	if _espera > 0:
		_espera -= 1
		if _espera == 0:
			var nome := "%02d_%s_%s.png" % [Zonas.zona_do_tipo(_atual[0]), _atual[0], _atual[1]]
			RenderingServer.force_draw(false)
			get_viewport().get_texture().get_image().save_png(_saida.path_join(nome))
			print("CAPTURA ", nome)
		return
	if _fila.is_empty():
		get_tree().quit()
		return
	_atual = _fila.pop_front()
	_montar(_atual[0], _atual[1])
	_espera = QUADROS_ESPERA


func _iniciar() -> void:
	var args := OS.get_cmdline_user_args()
	_saida = args[0] if args.size() > 0 else "user://capturas_ginasios"
	DirAccess.make_dir_recursive_absolute(_saida)
	if args.size() > 1:
		_semente = int(args[1])
	GameState.seed_atual = _semente
	Zonas.fixar_semente(_semente)
	_gerador = WorldGenerator.new(_semente)
	if args.size() > 2:
		for t in args[2].split(","):
			_tipos.append(t)
	else:
		for t: String in Zonas.ordem_do_mundo():
			if Zonas.zona_do_tipo(t) >= 3:
				_tipos.append(t)
	for t: String in _tipos:
		for vista: String in ["fachada", "planta", "zona"]:
			_fila.append([t, vista])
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


func _chunk(c: Vector2i) -> ChunkData:
	if not _chunks.has(c):
		_chunks[c] = _gerador.gerar_chunk(c.x, c.y)
	return _chunks[c]


func _montar(tipo: String, vista: String) -> void:
	if _mundo != null:
		_mundo.queue_free()
	_mundo = Node3D.new()
	add_child(_mundo)
	var o := PlantaGinasio.origem(tipo)
	var t := PlantaGinasio.tamanho(tipo)
	var nivel := _gerador.nivel_do_vilarejo()
	var centro := Vector3(o.x + t.x / 2.0, nivel, o.y + t.y / 2.0)
	var z_sul := o.y + t.y + 60 if vista == "zona" else o.y + t.y + 12
	var c0 := Vector2i(floori((o.x - 24) / 16.0), floori((o.y - 12) / 16.0))
	var c1 := Vector2i(floori((o.x + t.x + 24) / 16.0), floori(z_sul / 16.0))
	if vista == "zona":
		c0 = Vector2i(0, floori((o.y + t.y - 8) / 16.0))
		var z_entrada := Zonas.z_da_divisa(Zonas.zona_do_tipo(tipo) - 1)
		c1 = Vector2i(ChunkManager.WORLD_CHUNKS_X - 1, floori(z_entrada / 16.0))
	for cx in range(c0.x, c1.x + 1):
		for cz in range(c0.y, c1.y + 1):
			_por_chunk(Vector2i(cx, cz), tipo, vista == "planta", nivel)
	match vista:
		"fachada":
			_camera.position = centro + Vector3(-34, 34, t.y / 2.0 + 46)
			_camera.look_at(centro + Vector3(0, 4, t.y / 2.0 - 10))
			_camera.fov = 60
		"planta":
			_camera.position = centro + Vector3(0, 95, 0.1)
			_camera.look_at(centro)
			_camera.fov = 50
		_:
			var z_meio := (o.y + t.y + Zonas.z_da_divisa(Zonas.zona_do_tipo(tipo) - 1)) / 2.0
			_camera.position = Vector3(64, nivel + 45, z_meio + 70)
			_camera.look_at(Vector3(64, nivel, z_meio - 30))
			_camera.fov = 70


func _por_chunk(c: Vector2i, tipo: String, cortar: bool, nivel: int) -> void:
	var chunk := _chunk(c)
	if cortar:
		chunk = _cortado(chunk, c, tipo, nivel)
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
	var detalhes := _mesher.construir_detalhes(chunk, c.x * 7919 + c.y * 104729 + _semente)
	for chave: String in ["decoracao", "agua"]:
		var extra: ArrayMesh = detalhes.get(chave, null)
		if extra != null:
			var inst := MeshInstance3D.new()
			inst.mesh = extra
			inst.material_override = _material_agua if chave == "agua" else _material_decoracao
			no.add_child(inst)
	_mundo.add_child(no)


## Cópia do chunk sem nada acima de piso + ALTURA_CORTE dentro do prédio.
func _cortado(chunk: ChunkData, c: Vector2i, tipo: String, nivel: int) -> ChunkData:
	var copia := ChunkData.new()
	copia._blocos = chunk.dados().duplicate()
	var o := PlantaGinasio.origem(tipo)
	var t := PlantaGinasio.tamanho(tipo)
	for lx in range(16):
		for lz in range(16):
			var x := c.x * 16 + lx
			var z := c.y * 16 + lz
			if x < o.x - 1 or x > o.x + t.x or z < o.y - 1 or z > o.y + t.y:
				continue
			for y in range(nivel + 1 + ALTURA_CORTE, ChunkData.SIZE_V):
				copia.set_block(lx, y, lz, 0)
	return copia
