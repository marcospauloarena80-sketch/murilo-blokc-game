extends GutTest
## Terreno da expansão do Ginásio Normal (ADR-053): o mundo cresce em z para
## caber o complexo sem mexer nas coordenadas antigas, a margem em volta do
## prédio vira rampa (sem penhasco ao lado do embasamento) e o portão do Portal
## tem a altura própria do vão.

const SEMENTES: Array[int] = [1, 42, 999]
const DEGRAU_MAXIMO: int = 3

var _chunks: Dictionary = {}


func _topo(g: WorldGenerator, semente: int, x: int, z: int) -> int:
	var c := Vector2i(floori(x / float(ChunkData.SIZE_H)), floori(z / float(ChunkData.SIZE_H)))
	var chave := Vector3i(semente, c.x, c.y)
	if not _chunks.has(chave):
		_chunks[chave] = g.gerar_chunk(c.x, c.y)
	var chunk: ChunkData = _chunks[chave]
	for y in range(ChunkData.SIZE_V - 1, -1, -1):
		var id := chunk.get_block(posmod(x, ChunkData.SIZE_H), y, posmod(z, ChunkData.SIZE_H))
		if id != BlockRegistry.AR_ID:
			return y
	return -1


func test_mundo_cabe_o_complexo_sem_mexer_no_vale() -> void:
	var o := PlantaGinasio.origem("normal")
	var t := PlantaGinasio.tamanho("normal")
	assert_eq(ChunkManager.WORLD_CHUNKS_X, 8, "largura do mundo como antes (saves antigos)")
	assert_gte(ChunkManager.WORLD_CHUNKS_X * ChunkData.SIZE_H, o.x + t.x, "cabe em x")
	assert_gte(ChunkManager.WORLD_CHUNKS_Z * ChunkData.SIZE_H, o.y + t.y, "cabe em z")
	assert_lt(o.y, 128, "a frente continua no vale antigo, de frente para o vilarejo")


## Da beirada do embasamento para fora, o chão sobe ou desce aos poucos até a
## altura natural: nenhum degrau maior que 3 entre colunas vizinhas da margem.
func test_margem_em_rampa_ao_lado_e_no_fundo() -> void:
	var o := PlantaGinasio.origem("normal")
	var t := PlantaGinasio.tamanho("normal")
	var margem := int(PlantaGinasio.config("normal")["margem_terreno"])
	assert_gt(margem, 0, "margem configurada")
	var lado_x := ChunkManager.WORLD_CHUNKS_X * ChunkData.SIZE_H
	var fundo_z := ChunkManager.WORLD_CHUNKS_Z * ChunkData.SIZE_H
	for semente: int in SEMENTES:
		var g := WorldGenerator.new(semente)
		var nivel := g.nivel_do_vilarejo()
		var linhas: Array = [
			[Vector2i(o.x + t.x, o.y + t.y / 2), Vector2i(1, 0), lado_x],
			[Vector2i(o.x - 1, o.y + t.y / 2), Vector2i(-1, 0), -1],
			[Vector2i(o.x + t.x / 2, o.y + t.y), Vector2i(0, 1), fundo_z],
		]
		for linha: Array in linhas:
			var p: Vector2i = linha[0]
			var d: Vector2i = linha[1]
			var anterior := _topo(g, semente, p.x, p.y)
			assert_between(anterior, nivel - 3, nivel + 1, "semente %d: junto do prédio" % semente)
			for k in range(1, margem):
				var q := p + d * k
				if q.x < 0 or q.x >= lado_x or q.y >= fundo_z:
					break
				var topo := _topo(g, semente, q.x, q.y)
				assert_lte(absi(topo - anterior), DEGRAU_MAXIMO, "semente %d em %s" % [semente, q])
				anterior = topo


func test_portao_do_portal_tem_a_altura_do_vao() -> void:
	for portao: Dictionary in PlantaGinasio.portoes("normal"):
		var altura := 0
		for c: Vector3i in portao["celulas"]:
			altura = maxi(altura, c.y)
		var cfg: Dictionary = {}
		for p: Dictionary in PlantaGinasio.config("normal")["portoes"]:
			if p["abre"] == portao["abre"]:
				cfg = p
		var piso := int(cfg["y"])
		assert_eq(
			altura - piso,
			int(cfg.get("altura", PlantaGinasio.ALTURA_PORTAO)),
			"%s: altura do portão" % portao["abre"]
		)
