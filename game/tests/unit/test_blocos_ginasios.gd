extends GutTest
## Blocos novos do kit dos ginásios (Consolidação 2, F-004): acentos de cor,
## telhados preto e verde (cubo, laje e as 4 escadas), faixas acesas, cascatas
## de lava, tóxica e de energia, vidro de estufa e decorações dos pilotos Fogo
## e Planta. Nenhum id existente muda (hash congelado dos ids 1-84 e dos tiles
## antigos do atlas) e o registro fica dentro de 255.

## sha256 de "id|nome|textura_lado|textura_topo|textura_base|forma|solido|brilho"
## dos ids 1-84, gravado antes do F-004.
const HASH_IDS_ANTIGOS: String = "edab1174e103286c7e2b4b34f9e6d0e5b3339a2e86615a74998c5ceee55e8325"
const TILES_ANTIGOS: int = 82
## sha256 dos bytes RGBA dos 82 tiles antigos do atlas, gravado antes do F-004.
const HASH_TILES: String = "9cf79d27b8b4277d8086773d605979f3d59b0e4a9d28f93d83421c2817b39d01"
const PRIMEIRO_NOVO: int = 85
const ULTIMO_NOVO: int = 113

const TELHADOS: Dictionary = {
	"preta": [89, 90, 91, 92, 93, 94],
	"verde": [95, 96, 97, 98, 99, 100],
}
const FORMAS_DO_TELHADO: Array[String] = [
	"cubo", "laje", "escada", "escada_l", "escada_s", "escada_o"
]


## O PNG gerado (fonte); o importado é conferido à parte.
func _atlas() -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path(AtlasBlocos.CAMINHO_PNG))
	img.convert(Image.FORMAT_RGBA8)
	return img


func test_textura_importada_igual_ao_png() -> void:
	var importada := (load(AtlasBlocos.CAMINHO_PNG) as Texture2D).get_image()
	if importada.is_compressed():
		importada.decompress()
	importada.convert(Image.FORMAT_RGBA8)
	var png := _atlas()
	assert_eq(importada.get_size(), png.get_size(), "import atualizado")
	if importada.get_size() != png.get_size():
		return
	## O import corrige a cor dos pixels transparentes (borda alfa): só os
	## visíveis contam.
	var diferentes := 0
	for y in range(png.get_height()):
		for x in range(png.get_width()):
			var cor := png.get_pixel(x, y)
			if cor.a > 0.0 and not cor.is_equal_approx(importada.get_pixel(x, y)):
				diferentes += 1
	assert_eq(diferentes, 0, "mesmos pixels visíveis no jogo")


func _tile(atlas: Image, i: int) -> Image:
	var l := AtlasBlocos.LADO
	var c := AtlasBlocos.COLUNAS
	return atlas.get_region(Rect2i((i % c) * l, (i / c) * l, l, l))


func test_ids_antigos_nao_mudam() -> void:
	var linhas := PackedStringArray()
	for id in range(1, PRIMEIRO_NOVO):
		var b := BlockRegistry.get_block(id)
		linhas.append(
			(
				"%d|%s|%s|%s|%s|%s|%s|%s"
				% [
					id,
					b.nome,
					b.textura_lado,
					b.textura_topo,
					b.textura_base,
					b.forma,
					b.solido,
					b.brilho
				]
			)
		)
	assert_eq("\n".join(linhas).sha256_text(), HASH_IDS_ANTIGOS)


func test_tiles_antigos_do_atlas_nao_mudam() -> void:
	var atlas := _atlas()
	var bytes := PackedByteArray()
	for i in range(TILES_ANTIGOS):
		bytes.append_array(_tile(atlas, i).get_data())
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(bytes)
	assert_eq(h.finish().hex_encode(), HASH_TILES)


func test_blocos_novos_registrados_com_textura_e_id_certo() -> void:
	for id in range(PRIMEIRO_NOVO, ULTIMO_NOVO + 1):
		var b := BlockRegistry.get_block(id)
		assert_not_null(b, "id %d registrado" % id)
		if b == null:
			continue
		assert_eq(b.id, id, "id do recurso = chave (%s)" % b.nome)
		assert_ne(b.nome, "", "id %d tem nome" % id)
		assert_eq(b.drop_id, "", "%s não solta item (acabamento)" % b.nome)
		assert_gte(AtlasBlocos.indice(b.textura_lado), 0, "%s tem textura no atlas" % b.nome)
	assert_null(BlockRegistry.get_block(ULTIMO_NOVO + 1), "nada além do kit")


func test_limite_de_255_e_atlas_cabe_no_canal_de_cor() -> void:
	assert_lte(ULTIMO_NOVO, 255)
	## O mesher grava a camada do atlas em 1/255 da cor: no máximo 256 tiles.
	assert_lte(AtlasBlocos.NOMES.size(), 256)
	var atlas := _atlas()
	var linhas := ceili(AtlasBlocos.NOMES.size() / float(AtlasBlocos.COLUNAS))
	assert_eq(atlas.get_height(), linhas * AtlasBlocos.LADO, "PNG regerado com os tiles novos")


func test_tiles_novos_desenhados() -> void:
	var atlas := _atlas()
	for i in range(TILES_ANTIGOS, AtlasBlocos.NOMES.size()):
		var tile := _tile(atlas, i)
		var cores: Dictionary = {}
		for y in range(AtlasBlocos.LADO):
			for x in range(AtlasBlocos.LADO):
				cores[tile.get_pixel(x, y)] = true
		assert_gt(cores.size(), 2, "tile %s desenhado" % AtlasBlocos.NOMES[i])


func test_telhados_com_as_mesmas_formas_da_telha_vermelha() -> void:
	for cor: String in TELHADOS:
		var ids: Array = TELHADOS[cor]
		for k in range(ids.size()):
			var b := BlockRegistry.get_block(int(ids[k]))
			assert_eq(b.forma, FORMAS_DO_TELHADO[k], "telha %s: %s" % [cor, b.nome])
			assert_eq(b.textura_lado, "telha_" + cor)
			assert_true(b.solido)


func test_cascatas_faixas_e_luzes_acesas() -> void:
	for id: int in [101, 102, 103, 104, 105, 107, 109]:
		assert_gt(
			BlockRegistry.tabela_brilhos()[id], 0.0, "%s aceso" % BlockRegistry.get_block(id).nome
		)


func test_vidro_de_estufa_e_decoracoes_em_cruz() -> void:
	var vidro := BlockRegistry.get_block(106)
	assert_eq(vidro.forma, "vidro")
	assert_true(vidro.transparente)
	for id: int in [107, 113]:
		assert_true(BlockRegistry.e_cruz(id), "%s em cruz" % BlockRegistry.get_block(id).nome)
		assert_false(BlockRegistry.e_solido(id), "não bloqueia")


func test_espelho_z_troca_as_escadas_norte_e_sul_dos_telhados_novos() -> void:
	assert_eq(int(PlantaGinasio.ESPELHO_Z.get(91, 0)), 93)
	assert_eq(int(PlantaGinasio.ESPELHO_Z.get(93, 0)), 91)
	assert_eq(int(PlantaGinasio.ESPELHO_Z.get(97, 0)), 99)
	assert_eq(int(PlantaGinasio.ESPELHO_Z.get(99, 0)), 97)
	assert_eq(int(PlantaGinasio.ESPELHO_Z.get(62, 0)), 64, "o do Normal continua")
