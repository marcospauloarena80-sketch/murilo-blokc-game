extends GutTest
## Identidade arquitetônica do Ginásio Normal (Missão G1, ADR-052; salas da
## expansão, ADR-053): todo ambiente interno do prédio tem teto de vigas em
## caixotões no pé-direito da sala, luz própria e vegetação; hall com colunas
## monumentais, sofás, arbustos e trepadeiras; emblema no piso da recepção;
## pátios-jardim com fonte; placas de sinalização nas passagens. Blocos 47 a 50
## só existem na construção.

var _c: Dictionary
var _mapa: Dictionary = {}
var _elevacao: int


func before_all() -> void:
	_c = PlantaGinasio.config("normal")
	_elevacao = int(_c.get("elevacao", 0))
	for bloco: Dictionary in PlantaGinasio.blocos("normal"):
		_mapa[bloco["pos"]] = bloco["id"]


## id na altura y relativa ao piso do prédio.
func _id(x: int, y: int, z: int) -> int:
	return int(_mapa.get(Vector3i(x, y + _elevacao, z), 0))


func _conta(r: Rect2i, y0: int, y1: int, ids: Array) -> int:
	var n := 0
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			for y in range(y0, y1 + 1):
				if ids.has(_id(x, y, z)):
					n += 1
	return n


func _salas(tipo: String) -> Array[Rect2i]:
	var rects: Array[Rect2i] = []
	for a: Dictionary in _c["ambientes"]:
		if a["tipo"] == tipo:
			rects.append(GinasioMonumental.ret(a))
	return rects


func _ambiente(tipo: String) -> Dictionary:
	for a: Dictionary in _c["ambientes"]:
		if a["tipo"] == tipo:
			return a
	return {}


func test_blocos_novos_registrados_com_textura_e_sem_item() -> void:
	for id in range(47, 51):
		var b := BlockRegistry.get_block(id)
		assert_not_null(b, "bloco %d" % id)
		if b != null:
			assert_eq(b.drop_id, "", "%s não dropa item" % b.nome)
			assert_gte(AtlasBlocos.indice(b.textura_lado), 0, "%s tem textura" % b.nome)
	assert_true(BlockRegistry.e_cruz(GinasioMonumental.TREPADEIRA), "trepadeira em cruz")
	assert_false(BlockRegistry.e_solido(GinasioMonumental.TREPADEIRA), "trepadeira não bloqueia")
	assert_false(BlockRegistry.e_solido(GinasioMonumental.CORRENTE), "corrente não bloqueia")
	assert_gt(BlockRegistry.tabela_brilhos()[GinasioMonumental.MEDALHAO], 0.0, "medalhão aceso")


func test_toda_sala_tem_teto_de_vigas_e_luz() -> void:
	for tipo: String in SalasNormal.SALAS:
		var r := GinasioMonumental.ret(_ambiente(tipo)).grow(-1)
		## As vigas ficam logo abaixo do forro (altura + 1).
		var y_vigas := int(_ambiente(tipo)["altura"])
		var vigas := _conta(
			r, y_vigas, y_vigas, [GinasioMonumental.TABUA, GinasioMonumental.MADEIRA]
		)
		assert_gt(vigas, r.size.x + r.size.y, "%s: vigas no teto" % tipo)
		var luz := _conta(
			r,
			0,
			y_vigas,
			[GinasioMonumental.LANTERNA, GinasioMonumental.TOCHA, GinasioMonumental.FAIXA]
		)
		assert_gte(luz, 3, "%s: iluminação própria" % tipo)
		var verde := _conta(r, 0, y_vigas, [GinasioMonumental.TREPADEIRA, GinasioMonumental.FOLHAS])
		assert_gte(verde, 4, "%s: vegetação" % tipo)


## Corrente sempre segura algo: luminária ou, no percurso, a plataforma suspensa.
func test_luminarias_pendem_de_corrente() -> void:
	var correntes := 0
	for p: Vector3i in _mapa:
		if _mapa[p] != GinasioMonumental.CORRENTE:
			continue
		correntes += 1
		var abaixo := int(_mapa.get(p + Vector3i.DOWN, 0))
		assert_true(
			(
				(
					abaixo
					in [
						GinasioMonumental.LANTERNA,
						GinasioMonumental.TOCHA,
						GinasioMonumental.CORRENTE
					]
				)
				or abaixo in [GinasioMonumental.VERMELHO, GinasioMonumental.BRANCO]
			),
			"corrente em %s segura uma luminária ou plataforma" % p
		)
	assert_gt(correntes, 15, "luminárias pendentes")


func test_hall_monumental() -> void:
	var a := _ambiente("hall")
	var r := GinasioMonumental.ret(a).grow(-1)
	var colunas: Dictionary = a["colunas"]
	var n := (colunas["x"] as Array).size() * (colunas["z"] as Array).size()
	var y_capitel := int(a["altura"]) - 1
	assert_eq(_conta(r, 1, 8, [GinasioMonumental.MEDALHAO]), n, "medalhão em cada coluna")
	assert_gte(_conta(r, y_capitel, y_capitel, [GinasioMonumental.VERMELHO]), 9 * n, "capitéis")
	assert_gte(_conta(r, 1, 1, [GinasioMonumental.VERMELHO]), 2 * n, "assentos dos sofás")
	assert_gte(_conta(r, 2, 3, [GinasioMonumental.FOLHAS]), 2 * n, "arbustos")
	assert_gte(_conta(r, 1, int(a["altura"]), [GinasioMonumental.TREPADEIRA]), 20, "trepadeiras")
	assert_gte(_conta(r, 0, 0, [GinasioMonumental.FAIXA]), 10, "luz embutida no piso")
	assert_gte(_conta(r, 0, 0, [GinasioMonumental.VERMELHO]), 3 * r.size.y, "tapete vermelho")
	## Sacadas dos dois lados, com guarda-corpo de vidro.
	assert_gte(_conta(r, 10, 10, [GinasioMonumental.VIDRO]), 2 * (r.size.y - 4), "sacadas")


func test_patios_tem_fonte_e_bancos() -> void:
	## ADR-054: o pátio ganhou cascata e espelho d'água; a queda d'água da fonte é
	## a do miolo 3×3 no cruzamento dos caminhos.
	for a: Dictionary in _c["ambientes"]:
		if String(a["tipo"]) != "patio":
			continue
		var r := GinasioMonumental.ret(a)
		var fonte := Rect2i(int(a["caminho"]) - 1, r.position.y + r.size.y / 2 - 1, 3, 3)
		assert_gte(_conta(fonte, 1, 3, [GinasioMonumental.AGUA]), 4, "água da fonte")
		assert_eq(_conta(fonte, 1, 5, [GinasioMonumental.CASCATA]), 1, "queda d'água da fonte")
		assert_gte(_conta(r, 1, 1, [GinasioMonumental.VERMELHO]), 8, "bancos")


func test_placas_de_sinalizacao_nas_passagens() -> void:
	var sinais: Array = _c.get("sinalizacao", [])
	assert_gte(sinais.size(), 6, "placas")
	for sinal: Dictionary in sinais:
		assert_true(["+x", "-x", "+z", "-z"].has(sinal["face"]), "face de %s" % sinal["texto"])
		var r := GinasioMonumental.ret(sinal)
		var y := int(sinal["y"])
		for x in range(r.position.x, r.end.x):
			for z in range(r.position.y, r.end.y):
				assert_eq(
					_id(x, y, z), GinasioMonumental.PLACA, "%s em %d,%d" % [sinal["texto"], x, z]
				)
				## A célula para onde o texto aponta fica livre (o texto aparece).
				var n := {
					"+x": Vector2i(1, 0),
					"-x": Vector2i(-1, 0),
					"+z": Vector2i(0, 1),
					"-z": Vector2i(0, -1)
				}
				var d: Vector2i = n[sinal["face"]]
				assert_false(
					BlockRegistry.e_solido(_id(x + d.x, y, z + d.y)),
					"frente de %s livre" % sinal["texto"]
				)
