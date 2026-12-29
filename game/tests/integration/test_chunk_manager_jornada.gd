extends GutTest
## Jornada (ADR-061): o vale 8x17 fica inteiro na memória; os chunks ao norte
## (z < 0) entram perto do jogador e saem quando ele se afasta, sem perder as
## edições. A memória fica limitada ao quadrado RAIO_JORNADA + FOLGA_JORNADA.

const VALE: int = ChunkManager.WORLD_CHUNKS_X * ChunkManager.WORLD_CHUNKS_Z

var _jogador: Node3D
var _semente_antes: int = 0


## H-001 (Consolidação 2): ChunkManager._ready troca world_seed pela
## GameState.seed_atual quando ela não é 0. Um teste anterior que chama
## GameState.reiniciar_para_novo_jogo() deixa uma semente aleatória ali, e o
## chunk deixava de ser o do WorldGenerator.new(33). Zera durante o teste.
func before_each() -> void:
	_semente_antes = GameState.seed_atual
	GameState.seed_atual = 0
	_jogador = Node3D.new()
	_jogador.add_to_group("player")
	add_child_autofree(_jogador)


func after_each() -> void:
	GameState.seed_atual = _semente_antes


func _drenar(cm: ChunkManager) -> void:
	cm._process(0.0)
	while cm.tem_chunks_pendentes():
		cm._process(0.0)


func _ao_norte(cm: ChunkManager) -> Array[Vector2i]:
	var lista: Array[Vector2i] = []
	for coord: Vector2i in cm._chunks:
		if coord.y < 0:
			lista.append(coord)
	return lista


func test_chunks_do_norte_entram_e_saem_com_o_jogador() -> void:
	var cm := ChunkManager.new()
	cm.world_seed = 31
	_jogador.position = Vector3(64, 40, 64)
	add_child_autofree(cm)
	_drenar(cm)
	assert_eq(cm._chunks.size(), VALE, "no vilarejo: só o vale")
	assert_true(_ao_norte(cm).is_empty())

	## Perto do Muro das Colinas: entram as primeiras linhas ao norte.
	_jogador.position = Vector3(64, 40, 8)
	_drenar(cm)
	assert_false(_ao_norte(cm).is_empty(), "z < 0 carregado perto do norte")
	assert_true(cm._chunks.has(Vector2i(4, -1)))

	## Fundo da jornada: o vale continua, o norte fica limitado.
	var z := Zonas.z_da_divisa(12)
	_jogador.position = Vector3(64, 40, z)
	_drenar(cm)
	var lado := 2 * (ChunkManager.RAIO_JORNADA + ChunkManager.FOLGA_JORNADA) + 1
	## F-036: o muro 12 fica a 16 do monumental da zona 12, então o prédio inteiro
	## (e a margem) também está carregado (F-019): o teto soma essa área.
	var predio := ChunkManager.chunks_do_ginasio(Zonas.tipo_da_zona(12)).size()
	assert_lte(
		_ao_norte(cm).size(), lado * ChunkManager.WORLD_CHUNKS_X + predio, "memória limitada"
	)
	assert_false(cm._chunks.has(Vector2i(4, -1)), "o começo da jornada saiu da memória")
	assert_true(cm._chunks.has(Vector2i(4, floori(z / 16.0))), "chunk do jogador carregado")
	assert_true(cm.chunk_pronto_em(_jogador.position))
	assert_eq(cm._chunks.size() - _ao_norte(cm).size(), VALE, "o vale nunca sai")


func test_edicao_ao_norte_volta_depois_de_descarregar() -> void:
	var cm := ChunkManager.new()
	cm.world_seed = 32
	var alvo := Vector3i(70, 60, Zonas.z_da_divisa(3) - 40)
	_jogador.position = Vector3(alvo)
	add_child_autofree(cm)
	_drenar(cm)
	cm.set_block(alvo, 3)
	assert_eq(cm.get_block(alvo), 3)

	_jogador.position = Vector3(64, 40, 64)
	_drenar(cm)
	assert_false(cm._chunks.has(Vector2i(floori(alvo.x / 16.0), floori(alvo.z / 16.0))))

	_jogador.position = Vector3(alvo)
	_drenar(cm)
	assert_eq(cm.get_block(alvo), 3, "a edição volta quando o chunk é gerado de novo")


func test_geracao_ao_norte_igual_a_do_gerador() -> void:
	var cm := ChunkManager.new()
	cm.world_seed = 33
	var pos := Vector3i(40, 0, Zonas.z_da_divisa(5) - 30)
	_jogador.position = Vector3(pos)
	add_child_autofree(cm)
	_drenar(cm)
	var esperado := WorldGenerator.new(33).gerar_chunk(floori(pos.x / 16.0), floori(pos.z / 16.0))
	var carregado: ChunkData = cm._chunks[Vector2i(floori(pos.x / 16.0), floori(pos.z / 16.0))]
	assert_eq(carregado.dados(), esperado.dados())
