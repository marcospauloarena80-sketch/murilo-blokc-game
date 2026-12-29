extends GutTest
## Kit de torres (Consolidação 2, F-005): seis coroas registradas como
## geradores do tema, trocando só as torres do traçado do Normal, dentro do
## teto da planta e diferentes entre si.

const NOMES: Array[String] = ["cupula", "pagode", "agulha", "ameias", "chamine", "domo_vidro"]

var _base: Dictionary
var _mapa_base: Dictionary = {}
var _mapas: Dictionary = {}  ## nome -> mapa com todas as torres nesse gerador


func before_all() -> void:
	_base = PlantaGinasio.config("normal")
	GinasioMonumental.gerar(_base.duplicate(true), _mapa_base)
	for nome: String in NOMES:
		var c := _base.duplicate(true)
		c["tema"] = {"geradores": {"torre": nome, "torre_monumental": nome}}
		var mapa: Dictionary = {}
		GinasioMonumental.gerar(c, mapa)
		_mapas[nome] = mapa


## Assinatura do mapa (sem imprimir 140 mil células numa falha).
func _assinatura(mapa: Dictionary) -> String:
	var linhas := PackedStringArray()
	for pos: Vector3i in mapa:
		linhas.append("%d,%d,%d:%d" % [pos.x, pos.y, pos.z, mapa[pos]])
	linhas.sort()
	return "\n".join(linhas).sha256_text()


func _torres() -> Array[Rect2i]:
	var rets: Array[Rect2i] = []
	for a: Dictionary in _base["ambientes"]:
		if String(a["tipo"]).begins_with("torre"):
			rets.append(GinasioMonumental.ret(a))
	return rets


func test_seis_geradores_registrados_e_validos() -> void:
	for nome: String in NOMES:
		assert_true(TemaGinasio.tem_gerador(nome), "%s registrado" % nome)
		var tema := {"geradores": {"torre": nome, "torre_monumental": nome}}
		assert_eq(TemaGinasio.validar(tema), PackedStringArray(), "%s valida" % nome)


func test_so_as_torres_mudam() -> void:
	var torres := _torres()
	for nome: String in NOMES:
		var mapa: Dictionary = _mapas[nome]
		var fora := 0
		var mudou := 0
		for pos: Vector3i in mapa:
			if _mapa_base.get(pos, -1) == mapa[pos]:
				continue
			mudou += 1
			var perto := false
			for r: Rect2i in torres:
				if r.grow(2).has_point(Vector2i(pos.x, pos.z)):
					perto = true
			if not perto:
				fora += 1
		assert_gt(mudou, 50, "%s mudou as torres" % nome)
		assert_eq(fora, 0, "%s não mexe fora das torres" % nome)


func test_coroas_cabem_no_teto_da_planta() -> void:
	var elevacao := int(_base["elevacao"])
	for nome: String in NOMES:
		for a: Dictionary in _base["ambientes"]:
			if not String(a["tipo"]).begins_with("torre"):
				continue
			var m: Dictionary = {}
			var topo := KitTorres.fuste(a, GinasioMonumental.ret(a), m)
			var alto := KitTorres.coroa(nome, m, GinasioMonumental.ret(a), topo + 1)
			assert_lte(alto - topo, KitTorres.ALTURA_COROA, "%s em %s" % [nome, a["tipo"]])
			assert_lte(alto + elevacao, GinasioMonumental.ALTURA_MAXIMA, "%s cabe" % nome)


func test_coroas_diferentes_entre_si() -> void:
	for i in range(NOMES.size()):
		for j in range(i + 1, NOMES.size()):
			assert_ne(
				_assinatura(_mapas[NOMES[i]]),
				_assinatura(_mapas[NOMES[j]]),
				"%s != %s" % [NOMES[i], NOMES[j]]
			)


func _conta(mapa: Dictionary, id: int) -> int:
	var n := 0
	for pos: Vector3i in mapa:
		if mapa[pos] == id:
			n += 1
	return n


func test_pecas_proprias_de_cada_coroa() -> void:
	assert_gt(_conta(_mapas["domo_vidro"], KitTorres.VIDRO_ESTUFA), 100, "domo de vidro de estufa")
	assert_eq(_conta(_mapa_base, KitTorres.VIDRO_ESTUFA), 0)
	assert_eq(_conta(_mapas["chamine"], KitTorres.CHAMA), 6, "uma chama por chaminé")
	assert_gt(
		_conta(_mapas["pagode"], GinasioMonumental.TELHA_ESCADA_N),
		_conta(_mapa_base, GinasioMonumental.TELHA_ESCADA_N),
		"beirais do pagode em meio degrau"
	)
	assert_gt(_conta(_mapas["ameias"], GinasioMonumental.TIJOLO), 0, "merlões do parapeito")


func test_com_remapeamento_do_telhado_o_pagode_fica_preto() -> void:
	var c := _base.duplicate(true)
	c["tema"] = {
		"geradores": {"torre": "pagode"},
		"materiais": {"45": 89, "61": 90, "62": 91, "63": 92, "64": 93, "65": 94},
	}
	var mapa: Dictionary = {}
	GinasioMonumental.gerar(c, mapa)
	assert_gt(_conta(mapa, 91), 0, "escada preta")
	var vermelha_fora_do_centro := 0
	var centro := Rect2i()
	for a: Dictionary in _base["ambientes"]:
		if a["tipo"] == "centro_pokemon":
			centro = GinasioMonumental.ret(a)
	for pos: Vector3i in mapa:
		if [45, 61, 62, 63, 64, 65].has(mapa[pos]) and not centro.has_point(Vector2i(pos.x, pos.z)):
			vermelha_fora_do_centro += 1
	assert_eq(vermelha_fora_do_centro, 0, "telha vermelha só no Centro Pokémon preservado")


func test_sem_tema_o_kit_nao_age() -> void:
	var mapa: Dictionary = {}
	GinasioMonumental.gerar(_base.duplicate(true), mapa)
	assert_eq(_assinatura(mapa), _assinatura(_mapa_base))
