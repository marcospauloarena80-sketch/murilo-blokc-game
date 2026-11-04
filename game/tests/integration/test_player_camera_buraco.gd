extends GutTest
## Auditoria QA-008: num buraco de 1 bloco a câmera atravessava o terreno e a
## tela mostrava o lado de dentro dos blocos. A câmera tem que ficar no ar,
## puxada pra perto do jogador, em qualquer direção que ele olhe.

const PlayerScene := preload("res://entities/player/player.tscn")
const X: int = 20
const Z: int = 20
const Y_CHAO: int = 50
const ALTURA_DOS_PES: float = 0.95
const YAWS: Array[float] = [0.0, PI / 4, PI / 2, 3 * PI / 4, PI, -3 * PI / 4, -PI / 2, -PI / 4]
const PITCHES: Array[float] = [-1.2, -0.35, 0.0, 0.6, 1.3]


func before_each() -> void:
	GameState.mudar_estado(GameState.State.PLAYING)


func after_each() -> void:
	Input.action_release("agachar")
	GameState.mudar_estado(GameState.State.BOOT)


func _montar_buraco(profundidade: int, teto: bool = false) -> Array:
	## Bloco maciço 9x9 com um buraco de 1x1 no meio; o jogador fica no fundo.
	## Com teto, o buraco vira um túnel de 1x2 que atravessa o bloco no eixo x.
	var cm := ChunkManager.new()
	cm.world_seed = 1
	add_child_autofree(cm)
	while cm.tem_chunks_pendentes():
		cm._process(0.0)
	var altura := profundidade + (2 if teto else 1)
	for dx in range(-4, 5):
		for dz in range(-4, 5):
			for y in range(Y_CHAO, Y_CHAO + altura):
				cm.set_block(Vector3i(X + dx, y, Z + dz), 3)
	var colunas: Array = range(-4, 5) if teto else [0]
	for dx: int in colunas:
		for y in range(Y_CHAO + 1, Y_CHAO + profundidade + 1):
			cm.set_block(Vector3i(X + dx, y, Z), 0)
	while cm.tem_chunks_pendentes():
		cm._process(0.0)
	var player := PlayerScene.instantiate() as Player
	add_child_autofree(player)
	player.global_position = Vector3(X + 0.5, Y_CHAO + 1 + ALTURA_DOS_PES, Z + 0.5)
	player.velocity = Vector3.ZERO
	player.set_physics_process(true)
	return [cm, player]


func _olhar_em_volta(cm: ChunkManager, player: Player) -> Array[String]:
	## Gira em todas as direções; devolve as que deixam a câmera num bloco.
	var camera: Camera3D = player.get_node("CameraPivot/SpringArm3D/Camera3D")
	var falhas: Array[String] = []
	for yaw: float in YAWS:
		for pitch: float in PITCHES:
			player.rotation.y = yaw
			player.camera_pivot.rotation.x = pitch
			await wait_physics_frames(3)
			var p := camera.global_position
			if BlockRegistry.e_oclusor(cm.get_block(Vector3i(p.floor()))):
				falhas.append("yaw %.2f pitch %.2f câmera em %s" % [yaw, pitch, p])
	return falhas


func test_em_pe_no_buraco_de_dois_a_camera_fica_no_ar() -> void:
	var montagem := _montar_buraco(2)
	await wait_physics_frames(5)
	var falhas := await _olhar_em_volta(montagem[0], montagem[1])
	assert_eq(falhas.size(), 0, "câmera dentro de bloco: %s" % [falhas])


func test_agachado_no_buraco_de_dois_a_camera_fica_no_ar() -> void:
	var montagem := _montar_buraco(2)
	Input.action_press("agachar")
	await wait_physics_frames(20)
	var falhas := await _olhar_em_volta(montagem[0], montagem[1])
	assert_eq(falhas.size(), 0, "câmera dentro de bloco: %s" % [falhas])


func test_em_pe_no_buraco_de_tres_a_camera_fica_no_ar() -> void:
	var montagem := _montar_buraco(3)
	await wait_physics_frames(5)
	var falhas := await _olhar_em_volta(montagem[0], montagem[1])
	assert_eq(falhas.size(), 0, "câmera dentro de bloco: %s" % [falhas])


func test_em_pe_no_tunel_de_dois_a_camera_fica_no_ar() -> void:
	## O pivô da câmera fica 2,15 acima dos pés: num túnel de 2, dentro do teto.
	var montagem := _montar_buraco(2, true)
	await wait_physics_frames(5)
	var falhas := await _olhar_em_volta(montagem[0], montagem[1])
	assert_eq(falhas.size(), 0, "câmera dentro de bloco: %s" % [falhas])
