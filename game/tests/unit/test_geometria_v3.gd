extends GutTest
## F-016 (Consolidação 2, Proposta A): zonas 2..18 ganham 208 blocos de terreno
## novo ao norte (profundidade 160 -> 368), o conteúdo antigo das zonas >= 3 é
## deslocado rigidamente e o terreno da faixa preservada sai idêntico bloco a
## bloco. A geometria antiga (2) continua acessível só para comparação.
##
## Derivação (a mesma que o F0b.md grava):
##   prédio monumental 119 x 182; recuo ao muro 16; margem de terreno 8
##   -> 16 + 182 + 8 = 206 -> faixa extra de 208 (13 chunks, múltiplo de 16);
##   profundidade = 160 + 208 = 368 (23 chunks);
##   muro n (n >= 2) = -48 - 208 - 368 (n - 2) = -256 - 368 (n - 2);
##   deslocamento do conteúdo antigo da zona n (n >= 3) = 208 (n - 2);
##   muro antigo n = -48 - 160 (n - 2) -> costura da zona n = muro novo n + 208.

const SEMENTE: int = 2194927493
const EXTENSAO: int = 208
const MONUMENTAL: Vector2i = Vector2i(119, 182)


func before_each() -> void:
	Zonas.usar_geometria(0)


func after_each() -> void:
	Zonas.usar_geometria(0)


func _z_antigo(n: int) -> int:
	return -48 - 160 * (n - 2)


func test_numeros_da_proposta_a() -> void:
	assert_eq(Zonas.geometria(), 3)
	assert_eq(Zonas.extensao_norte(), EXTENSAO)
	assert_eq(Zonas.z_da_divisa(1), 44, "muro das Colinas intocado")
	assert_eq(Zonas.z_da_divisa(2), -256, "muro norte da zona 2: -48 -> -256")
	assert_eq(Zonas.z_da_divisa(3), -624)
	assert_eq(Zonas.z_da_divisa(3) - Zonas.z_da_divisa(2), -368, "profundidade 368")
	assert_eq(Zonas.z_minimo(), -256 - 368 * 16)
	assert_eq(16 + MONUMENTAL.y + 8, 206)
	assert_lte(206, EXTENSAO, "recuo + prédio + margem cabem na faixa nova")
	assert_eq(EXTENSAO % ChunkData.SIZE_H, 0, "extensão em chunks inteiros")
	for n in range(2, Zonas.ULTIMA_ZONA + 1):
		assert_eq(
			posmod(Zonas.z_da_divisa(n), ChunkData.SIZE_H), 0, "muro %d em borda de chunk" % n
		)


func test_geometria_antiga_continua_acessivel_para_comparar() -> void:
	Zonas.usar_geometria(2)
	assert_eq(Zonas.z_da_divisa(2), -48)
	assert_eq(Zonas.z_da_divisa(5), _z_antigo(5))
	assert_eq(Zonas.z_minimo(), _z_antigo(18))
	Zonas.usar_geometria(0)
	assert_eq(Zonas.z_da_divisa(2), -256)


func test_deslocamento_por_zona() -> void:
	assert_eq(Zonas.deslocamento_da_zona(1), 0)
	assert_eq(Zonas.deslocamento_da_zona(2), 0)
	for n in range(3, Zonas.ULTIMA_ZONA + 1):
		assert_eq(Zonas.deslocamento_da_zona(n), EXTENSAO * (n - 2), "zona %d" % n)


func test_costura_e_faixa_nova_por_zona() -> void:
	for n in range(2, Zonas.ULTIMA_ZONA + 1):
		var faixa := Zonas.faixa_nova(n)
		assert_eq(faixa.x, Zonas.z_da_divisa(n), "zona %d: a faixa nova começa no muro norte" % n)
		assert_eq(faixa.y - faixa.x, EXTENSAO)
		assert_eq(Zonas.z_costura(n), faixa.y)
		assert_eq(Zonas.zona_de(64.0, float(faixa.x)), n)
		assert_eq(Zonas.zona_de(64.0, float(faixa.y - 1)), n)
		assert_eq(Zonas.zona_de(64.0, float(faixa.y)), n, "a costura já é terreno preservado")


func test_mapeamento_antigo_novo_e_inverso_em_todas_as_zonas() -> void:
	for n in range(1, Zonas.ULTIMA_ZONA + 1):
		var sul_antigo := 43 if n == 1 else (-49 if n == 3 else _z_antigo(n - 1) - 1)
		if n == 2:
			sul_antigo = 43
		var norte_antigo := _z_antigo(n) if n >= 2 else 44
		for z_antigo: int in [sul_antigo, norte_antigo, (sul_antigo + norte_antigo) / 2]:
			var z_novo := Zonas.z_v2_para_v3(z_antigo)
			assert_eq(Zonas.z_v3_para_v2(z_novo), z_antigo, "ida e volta z=%d" % z_antigo)
			if n >= 3:
				assert_eq(z_novo, z_antigo - Zonas.deslocamento_da_zona(n))
				assert_gte(z_novo, Zonas.z_costura(n), "cai na faixa preservada")
				assert_eq(Zonas.zona_de(64.0, float(z_novo)), n, "mesma zona")


func test_faixa_nova_nao_tem_origem_antiga() -> void:
	for n in range(2, Zonas.ULTIMA_ZONA + 1):
		var faixa := Zonas.faixa_nova(n)
		if n == 2:
			assert_eq(
				Zonas.z_v3_para_v2(faixa.y - 1), null, "zona 2: terreno novo %d" % (faixa.y - 1)
			)
		else:
			assert_eq(Zonas.z_v3_para_v2(faixa.x), null)
			assert_eq(Zonas.z_v3_para_v2(faixa.y - 1), null)


func test_origem_monumental_cabe_na_faixa_nova() -> void:
	for n in range(2, Zonas.ULTIMA_ZONA + 1):
		var o := Zonas.origem_monumental(n)
		var faixa := Zonas.faixa_nova(n)
		assert_eq(o.y, faixa.x + 16, "zona %d: 16 do muro" % n)
		assert_lte(o.y + MONUMENTAL.y + 8, faixa.y, "margem de 8 até a costura")
		assert_eq(o.x, 5, "centrado no portão (x 61..65)")
		assert_lte(o.x + MONUMENTAL.x, 128, "dentro do mundo em x")


func test_origem_legada_da_jornada_acompanha_o_muro_novo() -> void:
	Zonas.fixar_semente(SEMENTE)
	var tipo5 := Zonas.tipo_da_zona(5)
	var o := Zonas.origem_ginasio(tipo5)
	assert_eq(o.y, Zonas.z_da_divisa(5) + 16, "molde antigo vai para a faixa nova")
	assert_lt(o.y + 70, Zonas.z_costura(5), "e cabe nela")
	Zonas.fixar_semente(-1)


func test_pedra_antigo_sai_do_vale_e_vai_para_a_faixa_nova_da_zona_2() -> void:
	## F-036: no mundo real o Pedra monumental substitui o pequeno (C10); o pequeno
	## só aparece sem o monumental (mundo de teste, flag "implantado" desligado).
	assert_eq(PlantaGinasio.origem("rock"), Vector2i(5, -240), "Pedra monumental, F-036")
	MundoTeste.definir("fire")
	var o := PlantaGinasio.origem("rock")
	MundoTeste.definir("")
	assert_eq(o, Vector2i(51, -240), "Pedra pequeno: mesma coluna, 16 ao sul do muro novo")
	var t := PlantaGinasio.tamanho("rock")
	assert_gte(o.y, Zonas.faixa_nova(2).x)
	assert_lt(o.y + t.y, Zonas.faixa_nova(2).y)
	Zonas.usar_geometria(2)
	assert_eq(PlantaGinasio.origem("rock"), Vector2i(51, 6), "geometria antiga: onde sempre esteve")


func test_normal_fica_onde_estava() -> void:
	var novo := PlantaGinasio.origem("normal")
	Zonas.usar_geometria(2)
	assert_eq(PlantaGinasio.origem("normal"), novo)
	assert_eq(PlantaGinasio.tamanho("normal"), Vector2i(119, 182))


# --- terreno -------------------------------------------------------------------


func _sha_chunk(g: WorldGenerator, cx: int, cz: int) -> String:
	return g.gerar_chunk(cx, cz).dados().hex_encode().sha256_text()


## Chunk (cx, cz_antigo) da geometria antiga contra o (cx, cz_novo) da nova.
func _comparar(cx: int, cz_antigo: int) -> void:
	var z_antigo := cz_antigo * ChunkData.SIZE_H
	var z_novo := Zonas.z_v2_para_v3(z_antigo)
	Zonas.usar_geometria(2)
	var antes := _sha_chunk(WorldGenerator.new(SEMENTE), cx, cz_antigo)
	Zonas.usar_geometria(0)
	var depois := _sha_chunk(WorldGenerator.new(SEMENTE), cx, floori(z_novo / 16.0))
	assert_eq(depois, antes, "chunk (%d, %d) antigo igual ao novo (z %d)" % [cx, cz_antigo, z_novo])


func test_terreno_preservado_bloco_a_bloco_zona_3() -> void:
	## Longe do prédio antigo (x 43..83 + rampa) e da faixa do muro/costura.
	for cx: int in [0, 1, 6, 7]:
		for cz_antigo: int in [-10, -9, -8, -7, -6]:
			_comparar(cx, cz_antigo)


func test_terreno_preservado_bloco_a_bloco_zonas_4_e_10() -> void:
	for cx: int in [0, 7]:
		for cz_antigo: int in [-22, -20, -19, -17]:
			_comparar(cx, cz_antigo)
		for cz_antigo: int in [-82, -80, -78, -76]:
			_comparar(cx, cz_antigo)


func test_terreno_preservado_bloco_a_bloco_zona_18() -> void:
	## Última zona: z antigo -2608..-2449.
	for cx: int in [0, 7]:
		for cz_antigo: int in [-161, -159, -157, -155]:
			_comparar(cx, cz_antigo)


func test_zona_2_e_vale_nao_mudam() -> void:
	for cz: int in [-2, -1, 0, 1, 2, 3, 8, 12]:
		for cx: int in [0, 3, 7]:
			var coord := Vector2i(cx, cz)
			Zonas.usar_geometria(2)
			var antes := _sha_chunk(WorldGenerator.new(SEMENTE), coord.x, coord.y)
			Zonas.usar_geometria(0)
			var depois := _sha_chunk(WorldGenerator.new(SEMENTE), coord.x, coord.y)
			## Só o chunk do muro antigo (z -48) e o do Pedra antigo (x 3, z 0..2)
			## deixam de ser iguais; os demais são os mesmos blocos.
			if cz == -3 or (cx == 3 and cz >= 0 and cz <= 2):
				continue
			## F-036: o portal do muro das Colinas (peças e rampa em volta).
			var portal := PortalZona.area_no_muro(1).grow(PortalZona.FOLGA_PECAS + PortalZona.RAMPA)
			if Rect2i(coord.x * 16, coord.y * 16, 16, 16).intersects(portal):
				continue
			assert_eq(depois, antes, "chunk (%d, %d)" % [coord.x, coord.y])


func test_golden_normal_blocos_identicos_nas_coordenadas_novas() -> void:
	var o := PlantaGinasio.origem("normal")
	var t := PlantaGinasio.tamanho("normal")
	var c0 := Vector2i(floori(o.x / 16.0), floori(o.y / 16.0))
	var c1 := Vector2i(floori((o.x + t.x) / 16.0), floori((o.y + t.y) / 16.0))
	var antes: Dictionary = {}
	Zonas.usar_geometria(2)
	var g_antigo := WorldGenerator.new(SEMENTE)
	for cx in range(c0.x, c1.x + 1):
		for cz in range(c0.y, c1.y + 1):
			antes[Vector2i(cx, cz)] = _sha_chunk(g_antigo, cx, cz)
	Zonas.usar_geometria(0)
	var g_novo := WorldGenerator.new(SEMENTE)
	for coord: Vector2i in antes:
		assert_eq(_sha_chunk(g_novo, coord.x, coord.y), antes[coord], "Normal: chunk %s" % coord)
	assert_gt(antes.size(), 30, "o prédio inteiro foi conferido")


func test_muro_novo_e_portao_ficam_no_z_novo() -> void:
	var gerador := WorldGenerator.new(SEMENTE)
	var nivel := gerador.nivel_do_vilarejo()
	var z := Zonas.z_da_divisa(2)
	var cz := z / ChunkData.SIZE_H
	var x_portao := int(Zonas.divisa()["portao_x"][0]) + 1
	var chunk := gerador.gerar_chunk(x_portao / ChunkData.SIZE_H, cz)
	var lx := x_portao - (x_portao / ChunkData.SIZE_H) * ChunkData.SIZE_H
	var lz := z - cz * ChunkData.SIZE_H
	var cfg := Zonas.divisa_n(2)
	assert_eq(chunk.get_block(lx, nivel + 1, lz), int(cfg["bloco_portao"]), "portão em z=-256")
	var velho_z := -48
	var chunk_velho := gerador.gerar_chunk(x_portao / ChunkData.SIZE_H, velho_z / ChunkData.SIZE_H)
	var lz_velho := velho_z - (velho_z / ChunkData.SIZE_H) * ChunkData.SIZE_H
	assert_ne(
		chunk_velho.get_block(lx, nivel + 1, lz_velho),
		int(cfg["bloco_portao"]),
		"sem portão em -48"
	)
