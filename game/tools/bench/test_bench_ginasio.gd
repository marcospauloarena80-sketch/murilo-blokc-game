extends GutTest
## Medição de custo dos prédios de ginásio (Missão 3, ADR-044). Não faz parte
## da suíte (fica fora de res://tests); rodar com:
## godot --headless --path game -s addons/gut/gut_cmdln.gd -gconfig= \
##   -gdir=res://tools/bench -gexit
## Compara chunks com prédio e chunks comuns: geração, malha, colisão e
## tamanho da malha. Imprime uma linha "BENCH" por grupo.

const REPETICOES: int = 5
const SEMENTE: int = 12345


func _chunks_do(tipo: String) -> Array[Vector2i]:
	var o := PlantaGinasio.origem(tipo)
	var t := PlantaGinasio.tamanho(tipo)
	var lista: Array[Vector2i] = []
	for cx in range(floori(o.x / 16.0), floori((o.x + t.x - 1) / 16.0) + 1):
		for cz in range(floori(o.y / 16.0), floori((o.y + t.y - 1) / 16.0) + 1):
			lista.append(Vector2i(cx, cz))
	return lista


func _medir(nome: String, coords: Array[Vector2i]) -> void:
	var gerador := WorldGenerator.new(SEMENTE)
	var mesher := ChunkMesher.new()
	var t_gerar := 0.0
	var t_malha := 0.0
	var t_colisao := 0.0
	var vertices := 0
	var solidos := 0
	for i in range(REPETICOES):
		for coord: Vector2i in coords:
			var t0 := Time.get_ticks_usec()
			var chunk := gerador.gerar_chunk(coord.x, coord.y)
			var t1 := Time.get_ticks_usec()
			var malha := mesher.construir_malha(
				chunk,
				func(lx: int, ly: int, lz: int) -> bool:
					if lx < 0 or lz < 0 or lx >= 16 or lz >= 16 or ly < 0 or ly >= 64:
						return false
					return BlockRegistry.e_oclusor(chunk.get_block(lx, ly, lz))
			)
			var t2 := Time.get_ticks_usec()
			var forma: Shape3D = malha.create_trimesh_shape() if malha != null else null
			var t3 := Time.get_ticks_usec()
			t_gerar += t1 - t0
			t_malha += t2 - t1
			t_colisao += t3 - t2
			if i == 0 and malha != null:
				for s in range(malha.get_surface_count()):
					vertices += malha.surface_get_array_len(s)
				for y in range(64):
					for x in range(16):
						for z in range(16):
							if chunk.get_block(x, y, z) != BlockRegistry.AR_ID:
								solidos += 1
			forma = null
	var n := float(REPETICOES * coords.size())
	print(
		(
			(
				"BENCH %s chunks=%d gerar_ms=%.2f malha_ms=%.2f colisao_ms=%.2f"
				+ " vertices_por_chunk=%d blocos_por_chunk=%d"
			)
			% [
				nome,
				coords.size(),
				t_gerar / n / 1000.0,
				t_malha / n / 1000.0,
				t_colisao / n / 1000.0,
				vertices / coords.size(),
				solidos / coords.size()
			]
		)
	)


func test_medir_chunks() -> void:
	var comuns: Array[Vector2i] = [Vector2i(0, 4), Vector2i(1, 4), Vector2i(6, 1), Vector2i(7, 2)]
	comuns.append_array([Vector2i(2, 2), Vector2i(5, 3)])
	_medir("comum", comuns)
	_medir("normal", _chunks_do("normal"))
	_medir("pedra", _chunks_do("rock"))
	print(
		(
			"BENCH blocos_planta normal=%d pedra=%d"
			% [PlantaGinasio.blocos("normal").size(), PlantaGinasio.blocos("rock").size()]
		)
	)
	## Jornada (ADR-061, frente MUNDO): chunks selvagens e de prédio ao norte.
	var anterior := Zonas.fixar_semente(SEMENTE)
	var selvagens: Array[Vector2i] = []
	for zona: int in [3, 8, 13, 18]:
		var cz := floori((Zonas.z_da_divisa(zona - 1) - 40) / 16.0)
		selvagens.append_array([Vector2i(1, cz), Vector2i(6, cz)])
	_medir("jornada_selvagem", selvagens)
	var predios: Array[Vector2i] = []
	for tipo: String in ["water", "fire", "ice", "ghost"]:
		predios.append_array(_chunks_do(tipo))
	_medir("jornada_ginasio", predios)
	Zonas.fixar_semente(anterior)
	assert_true(true)
