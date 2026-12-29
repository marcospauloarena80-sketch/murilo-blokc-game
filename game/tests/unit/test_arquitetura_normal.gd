extends GutTest
## Reconstrução da identidade visual do Ginásio Normal (ADR-054): altura do
## mundo, peças parciais novas (telha em laje e escada orientada, laje clara,
## balaústre), torres monumentais com cúpula, corpo central com o emblema
## monumental, telhados escalonados e pátios com terraço, cascata e espelho
## d'água. Blocos 61 a 68 só existem aqui.

const TELHAS: Array[int] = [45, 61, 62, 63, 64, 65]

var _c: Dictionary
var _mapa: Dictionary = {}
var _conta: Dictionary = {}


func before_all() -> void:
	_c = PlantaGinasio.config("normal")
	for bloco: Dictionary in PlantaGinasio.blocos("normal"):
		_mapa[bloco["pos"]] = bloco["id"]
		_conta[bloco["id"]] = int(_conta.get(bloco["id"], 0)) + 1


func _id(x: int, y: int, z: int) -> int:
	return int(_mapa.get(Vector3i(x, y, z), 0))


func _ambientes(tipo: String) -> Array[Rect2i]:
	var lista: Array[Rect2i] = []
	for a: Dictionary in _c["ambientes"]:
		if String(a["tipo"]) == tipo:
			lista.append(GinasioMonumental.ret(a))
	return lista


# --- altura do mundo -------------------------------------------------------------


func test_altura_maxima_cabe_no_chunk_com_o_vilarejo_no_alto() -> void:
	var piso_mais_alto := WorldGenerator.ALTURA_BASE + int(WorldGenerator.ALTURA_AMPLITUDE)
	assert_eq(ChunkData.SIZE_V, 80, "chunk com 80 de altura")
	assert_eq(GinasioMonumental.ALTURA_MAXIMA, 41, "41 acima da praça")
	assert_lt(
		piso_mais_alto + GinasioMonumental.ALTURA_MAXIMA,
		ChunkData.SIZE_V,
		"o topo do ginásio cabe no chunk mesmo com o vilarejo no piso mais alto"
	)


func test_nenhum_bloco_passa_da_altura_maxima() -> void:
	var y_max := -1
	for p: Vector3i in _mapa:
		y_max = maxi(y_max, p.y)
	assert_lte(y_max, GinasioMonumental.ALTURA_MAXIMA, "nada passa do teto da planta")
	assert_gt(y_max, 30, "as torres monumentais passam do corpo central (antes: 25)")


# --- peças parciais ------------------------------------------------------------------


func test_pecas_novas_registradas_com_textura_e_sem_item() -> void:
	for id in range(61, 69):
		var b := BlockRegistry.get_block(id)
		assert_not_null(b, "bloco %d" % id)
		if b != null:
			assert_eq(b.drop_id, "", "%s não dropa item" % b.nome)
			assert_gte(BlockRegistry.tabela_texturas()[id], 0, "%s tem textura" % b.nome)
			assert_true(BlockRegistry.e_solido(id), "%s colide" % b.nome)
			assert_false(BlockRegistry.e_oclusor(id), "%s não esconde a face do vizinho" % b.nome)


func test_formas_novas_tem_as_caixas_certas() -> void:
	var formas := BlockRegistry.tabela_formas()
	var esperado := {
		GinasioMonumental.TELHA_LAJE: [[Vector3(0, 0, 0), Vector3(1, 0.5, 1)]],
		GinasioMonumental.TELHA_ESCADA_N:
		[[Vector3(0, 0, 0), Vector3(1, 0.5, 1)], [Vector3(0, 0.5, 0), Vector3(1, 1, 0.5)]],
		GinasioMonumental.TELHA_ESCADA_S:
		[[Vector3(0, 0, 0), Vector3(1, 0.5, 1)], [Vector3(0, 0.5, 0.5), Vector3(1, 1, 1)]],
		GinasioMonumental.TELHA_ESCADA_L:
		[[Vector3(0, 0, 0), Vector3(1, 0.5, 1)], [Vector3(0.5, 0.5, 0), Vector3(1, 1, 1)]],
		GinasioMonumental.TELHA_ESCADA_O:
		[[Vector3(0, 0, 0), Vector3(1, 0.5, 1)], [Vector3(0, 0.5, 0), Vector3(0.5, 1, 1)]],
		GinasioMonumental.CLARA_LAJE: [[Vector3(0, 0, 0), Vector3(1, 0.5, 1)]],
		GinasioMonumental.CLARA_LAJE_ALTA: [[Vector3(0, 0.5, 0), Vector3(1, 1, 1)]],
	}
	for id: int in esperado:
		var caixas := ChunkMesher._caixas_da_forma(formas[id], id, 0)
		var lista: Array = esperado[id]
		assert_eq(caixas.size(), lista.size(), "número de caixas do bloco %d" % id)
		for i in range(mini(caixas.size(), lista.size())):
			assert_eq(caixas[i][0], lista[i][0], "mínimo da caixa %d do bloco %d" % [i, id])
			assert_eq(caixas[i][1], lista[i][1], "máximo da caixa %d do bloco %d" % [i, id])
	var balaustre := ChunkMesher._caixas_da_forma(
		formas[GinasioMonumental.BALAUSTRE], GinasioMonumental.BALAUSTRE, 0
	)
	assert_eq(balaustre.size(), 2, "balaústre: poste e corrimão")
	if balaustre.size() == 2:
		assert_lt(balaustre[0][1].x - balaustre[0][0].x, 0.5, "poste fino")
		assert_eq(balaustre[1][1].y, 1.0, "corrimão no alto")


# --- fachada e ambientes externos ----------------------------------------------------


func _elevacao() -> int:
	return int(_c["elevacao"])


func _conta_em(r: Rect2i, y0: int, ids: Array) -> int:
	var n := 0
	for p: Vector3i in _mapa:
		if p.y >= y0 and r.has_point(Vector2i(p.x, p.z)) and ids.has(_mapa[p]):
			n += 1
	return n


func test_torres_monumentais_com_cupula_balaustrada_e_mais_altas_que_o_centro() -> void:
	var torres := _ambientes("torre_monumental")
	assert_eq(torres.size(), 2, "duas torres monumentais flanqueando o corpo central")
	var y_centro := -1
	for p: Vector3i in _mapa:
		if p.x >= 46 and p.x <= 72 and p.z <= 12:
			y_centro = maxi(y_centro, p.y)
	for t: Rect2i in torres:
		var y_max := -1
		for p: Vector3i in _mapa:
			if t.grow(1).has_point(Vector2i(p.x, p.z)):
				y_max = maxi(y_max, p.y)
		assert_gt(y_max, y_centro, "torre em x %d passa do ático (%d)" % [t.position.x, y_centro])
		assert_gt(_conta_em(t, 30, TELHAS), 20, "cúpula de telha")
		assert_gt(
			_conta_em(t, 30, [GinasioMonumental.TELHA_LAJE, 62, 63, 64, 65]), 4, "meio degrau"
		)
		assert_gt(_conta_em(t.grow(1), 0, [GinasioMonumental.BALAUSTRE]), 20, "sacadas")


func test_torres_monumentais_nao_tocam_caminho_fonte_arvores_nem_bau() -> void:
	var torres := _ambientes("torre_monumental")
	for a: Dictionary in _c["ambientes"]:
		if String(a["tipo"]) != "patio":
			continue
		var r := GinasioMonumental.ret(a)
		var cx := int(a["caminho"])
		var cz := r.position.y + r.size.y / 2
		var livres: Array[Vector2i] = [Vector2i(cx, cz)]
		for z in range(r.position.y, r.end.y):
			for dx in range(-2, 3):
				livres.append(Vector2i(cx + dx, z))
		for q: Vector2i in [Vector2i(-1, -1), Vector2i(1, -1)]:
			livres.append(Vector2i(cx + q.x * 8, cz + q.y * 10))
		if a.has("bau"):
			livres.append(Vector2i(int(a["bau"][0]), int(a["bau"][1])))
		for t: Rect2i in torres:
			for p: Vector2i in livres:
				assert_false(t.grow(1).has_point(p), "torre longe de %s" % p)


func test_telhados_escalonados_com_meio_degrau_e_friso_branco() -> void:
	var escadas := 0
	for id: int in [62, 63, 64, 65]:
		escadas += int(_conta.get(id, 0))
	assert_gt(escadas, 400, "bordas de telhado em degrau com escada virada para fora")
	assert_gt(int(_conta.get(GinasioMonumental.CLARA_LAJE, 0)), 300, "arremate branco")
	## A borda do telhado da Loja, de fora (x 2), sobe em três degraus.
	var y_forro := 13 + 1 + _elevacao()
	var x := 2
	var z := 60
	assert_eq(_id(x, y_forro + 1, z), GinasioMonumental.TELHA, "parede")
	assert_eq(_id(x, y_forro + 2, z), GinasioMonumental.TELHA_ESCADA_L, "meio degrau")
	assert_eq(_id(x + 2, y_forro + 4, z), GinasioMonumental.CLARA_LAJE, "friso branco")


func test_torres_de_canto_com_telhado_piramidal_e_lanterna() -> void:
	for t: Rect2i in _ambientes("torre"):
		var cx := t.position.x + t.size.x / 2
		var cz := t.position.y + t.size.y / 2
		var lajes := _conta_em(t, 17 + 2, [GinasioMonumental.TELHA_LAJE])
		assert_gt(lajes, 15, "beiral de laje na torre de canto x %d" % t.position.x)
		assert_gte(_conta_em(t, 17 + 2, [62, 63, 64, 65]), 8, "anel em escada")
		var lanterna := false
		for y in range(17, GinasioMonumental.ALTURA_MAXIMA + 1):
			lanterna = lanterna or _id(cx, y, cz) == GinasioMonumental.LANTERNA
		assert_true(lanterna, "lanterna no topo")


func test_corpo_central_com_atico_emblema_monumental_e_porta_livre() -> void:
	var hall := _ambientes("hall")[0]
	var z := hall.position.y
	var cx := hall.position.x + hall.size.x / 2
	var e := _elevacao()
	assert_eq(_id(cx, 17 + e, z), GinasioMonumental.BRANCO, "botão do emblema de raio 8")
	assert_eq(_id(cx, 17 + 8 + e, z), GinasioMonumental.PRETO, "borda de cima do emblema")
	assert_eq(_id(cx, 17 + 9 + e, z), GinasioMonumental.FAIXA, "aro aceso")
	assert_eq(_id(cx - 10, 17 + e, z), GinasioMonumental.BRANCO, "moldura quadrada")
	assert_eq(_id(cx, 21 + 8 + e, z), GinasioMonumental.CLARA, "cornija do ático")
	for x in range(54, 65):
		for y in range(1, 8):
			assert_eq(_id(x, y + e, z), 0, "porta livre em (%d, %d)" % [x, y])
	var arvores := _conta_em(Rect2i(cx - 13, z + 2, 27, 20), 22 + e, [GinasioMonumental.TRONCO])
	assert_gt(arvores, 6, "jardim de cobertura atrás do ático")


func test_patios_com_ala_de_terraco_portao_aberto_cascata_e_espelho() -> void:
	var e := _elevacao()
	for a: Dictionary in _c["ambientes"]:
		if String(a["tipo"]) != "patio":
			continue
		var ala := GinasioMonumental.ret(a["ala"])
		var portao: Array = a["ala"]["portao"]
		for x in range(int(portao[0]), int(portao[1]) + 1):
			for z in range(ala.position.y, ala.end.y):
				for y in range(1, 5):
					assert_eq(_id(x, y + e, z), 0, "portão aberto em (%d, %d, %d)" % [x, y, z])
		assert_gt(_conta_em(ala, 7 + e, [GinasioMonumental.BALAUSTRE]), 20, "deque com balaústre")
		var espelho := GinasioMonumental.ret(a["espelho"])
		assert_gt(_conta_em(espelho, e, [GinasioMonumental.AGUA]), 15, "espelho d'água")
		var queda := Rect2i(espelho.position.x, espelho.position.y - 1, espelho.size.x, 1)
		assert_gt(_conta_em(queda, e, [GinasioMonumental.CASCATA]), 8, "cascata no fundo")
		## Escada: cada degrau sobe um bloco até o deque (6).
		var escada: Array = a["ala"]["escada"]
		for i in range(6):
			var topo := -1
			for y in range(0, 10):
				if _id(int(escada[0]), y + e, int(escada[1]) - i) != 0:
					topo = y
			assert_eq(topo, i + 1, "degrau %d da escada do deque" % i)


func test_pokebola_no_telhado_da_recepcao_e_emblemas_laterais() -> void:
	var e := _elevacao()
	var recepcao: Dictionary = {}
	for a: Dictionary in _c["ambientes"]:
		if String(a["tipo"]) == "recepcao":
			recepcao = a
	var claraboia := GinasioMonumental.ret(recepcao["claraboias"][0])
	var y := int(recepcao["altura"]) + 2 + e
	var c := claraboia.position + claraboia.size / 2
	assert_eq(_id(c.x, y, c.y + 9), GinasioMonumental.VERMELHO, "metade vermelha")
	assert_eq(_id(c.x + 1, y, c.y - 9), GinasioMonumental.BRANCO, "metade branca")
	assert_eq(_id(c.x + 8, y, c.y), GinasioMonumental.PRETO, "faixa do meio")
	assert_eq(_id(c.x, y, c.y), 0, "a claraboia fica livre (é o botão)")
	for r: Rect2i in _ambientes("loja") + _ambientes("centro_pokemon"):
		var x := r.position.x - 1 if r.position.x == 2 else r.end.x
		var meio := r.position.y + r.size.y / 2
		assert_eq(_id(x, 8 + e, meio), GinasioMonumental.BRANCO, "emblema na fachada lateral")
		assert_eq(_id(x, 1 + e, meio), 0, "a passarela embaixo fica livre")
