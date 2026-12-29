extends GutTest
## Lagos (Ciclo 4, ADR-027): vales abaixo de NIVEL_AGUA enchem de água com
## fundo de areia; no Deserto de Âmbar ficam secos; nos Picos Gelados o lago é
## gelo sólido até o nível da água (sem água por baixo), senão quem quebra o
## gelo cai numa armadilha de onde o pulo não alcança a borda.

const AREIA_ID: int = 6
const GELO_ID: int = 14
const TRONCOS: Array[int] = [4, 13]
const FOLHAS_ID: int = 5


func _chunks_do_bioma(bioma: String) -> Array[Vector2i]:
	var coords: Array[Vector2i] = []
	for cx in range(8):
		for cz in range(8):
			if WorldGenerator.bioma_em(cx * 16 + 8, cz * 16 + 8) == bioma:
				coords.append(Vector2i(cx, cz))
	return coords


## Procura o bloco no terreno natural do chunk. Colunas do prédio de ginásio
## ficam de fora: os chafarizes do Ginásio Normal (ADR-045) são construção.
func _tem_bloco(chunk: ChunkData, id: int, coord := Vector2i(-1, -1)) -> bool:
	for x in range(16):
		for z in range(16):
			if coord.x >= 0 and PlantaGinasio.dentro_de_algum(coord.x * 16 + x, coord.y * 16 + z):
				continue
			for y in range(64):
				if chunk.get_block(x, y, z) == id:
					return true
	return false


func test_bioma_com_agua_enche_o_vale_com_agua_e_fundo_de_areia_sem_arvore() -> void:
	var gerador := WorldGenerator.new(7)
	var colunas_baixas := 0
	for bioma: String in ["campos_dourados", "floresta_cubica"]:
		for coord: Vector2i in _chunks_do_bioma(bioma):
			var chunk := gerador.gerar_chunk(coord.x, coord.y)
			for lx in range(16):
				for lz in range(16):
					var altura: int = gerador._altura_em(coord.x * 16 + lx, coord.y * 16 + lz)
					if altura > WorldGenerator.NIVEL_AGUA + 1:
						continue
					if PlantaGinasio.terreno_de_algum(coord.x * 16 + lx, coord.y * 16 + lz):
						continue  ## prédio de ginásio (ADR-043) e rampa (ADR-053): chão mexido
					if Zonas.terreno_da_divisa(coord.x * 16 + lx, coord.y * 16 + lz):
						continue  ## muro e caminho da divisa (ADR-060)
					var tem_tronco := false
					for y in range(64):
						if chunk.get_block(lx, y, lz) in TRONCOS:
							tem_tronco = true
					assert_false(tem_tronco, "sem tronco na coluna baixa (%d,%d)" % [lx, lz])
					if altura > WorldGenerator.NIVEL_AGUA - 1:
						continue
					colunas_baixas += 1
					assert_eq(chunk.get_block(lx, altura, lz), AREIA_ID, "fundo de areia")
					assert_eq(
						chunk.get_block(lx, altura - 1, lz), AREIA_ID, "areia abaixo do fundo"
					)
					for y in range(altura + 1, WorldGenerator.NIVEL_AGUA + 1):
						assert_eq(
							chunk.get_block(lx, y, lz),
							BlockRegistry.AGUA_ID,
							"água de altura+1 até o nível em (%d,%d) y=%d" % [lx, lz, y]
						)
					assert_ne(
						chunk.get_block(lx, WorldGenerator.NIVEL_AGUA + 1, lz),
						FOLHAS_ID,
						"sem folha logo acima do lago"
					)
	assert_gt(colunas_baixas, 0, "o teste precisa achar ao menos uma coluna de lago")


func test_picos_gelados_lago_e_gelo_solido_sem_agua() -> void:
	## Semente 5: na 7, todo vale gelado abaixo do nível cai na pegada do
	## Ginásio Normal ampliado (ADR-046) e o teste ficaria sem coluna para checar.
	var gerador := WorldGenerator.new(5)
	var colunas_baixas := 0
	for coord: Vector2i in _chunks_do_bioma("picos_gelados"):
		var chunk := gerador.gerar_chunk(coord.x, coord.y)
		assert_false(_tem_bloco(chunk, BlockRegistry.AGUA_ID, coord), "Picos Gelados não têm água")
		for lx in range(16):
			for lz in range(16):
				## O ginásio (ADR-046) tem espelhos d'água próprios e aplaina o terreno;
				## a rampa em volta dele (ADR-053) também mexe no chão.
				if PlantaGinasio.terreno_de_algum(coord.x * 16 + lx, coord.y * 16 + lz):
					continue
				var altura: int = gerador._altura_em(coord.x * 16 + lx, coord.y * 16 + lz)
				if altura >= WorldGenerator.NIVEL_AGUA:
					continue
				colunas_baixas += 1
				for y in range(altura + 1, WorldGenerator.NIVEL_AGUA + 1):
					assert_eq(
						chunk.get_block(lx, y, lz),
						GELO_ID,
						"gelo sólido de altura+1 até o nível em (%d,%d) y=%d" % [lx, lz, y]
					)
	assert_gt(colunas_baixas, 0, "o teste precisa achar ao menos uma coluna de lago")


func test_deserto_de_ambar_fica_seco() -> void:
	var gerador := WorldGenerator.new(7)
	var chunks := _chunks_do_bioma("deserto_de_ambar")
	assert_gt(chunks.size(), 0)
	for coord: Vector2i in chunks:
		var chunk := gerador.gerar_chunk(coord.x, coord.y)
		assert_false(_tem_bloco(chunk, BlockRegistry.AGUA_ID, coord), "deserto não deve ter água")


func test_vilarejo_fica_seco_em_qualquer_semente() -> void:
	## Os NPCs são aterrados no bloco sólido mais alto; com lago no vilarejo
	## eles iam parar no fundo da água (acontecia em ~22% das sementes).
	var colunas_npc: Array[Vector2i] = [
		Vector2i(64, 64),
		Vector2i(66, 66),
		Vector2i(70, 64),
		Vector2i(62, 66),
		Vector2i(66, 62),
		Vector2i(74, 74),
		Vector2i(54, 74),
		Vector2i(54, 54),
		Vector2i(74, 54),
		Vector2i(64, 80),
	]
	for semente in range(1, 41):
		var gerador := WorldGenerator.new(semente)
		var chunks: Dictionary = {}
		for coluna: Vector2i in colunas_npc:
			var coord := Vector2i(coluna.x / 16, coluna.y / 16)
			if not chunks.has(coord):
				chunks[coord] = gerador.gerar_chunk(coord.x, coord.y)
			var chunk: ChunkData = chunks[coord]
			for y in range(64):
				assert_ne(
					chunk.get_block(coluna.x % 16, y, coluna.y % 16),
					BlockRegistry.AGUA_ID,
					"semente %d: água na coluna de NPC %s" % [semente, coluna]
				)
