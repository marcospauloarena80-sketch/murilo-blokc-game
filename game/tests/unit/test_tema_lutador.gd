extends GutTest
## F-025 (Consolidação 2): Ginásio Lutador. O tema de data/campanha/temas/fighting.json
## e a cenografia core/campanha/temas/tema_fighting.gd fazem do monumental de Lutador
## (mesmo traçado e medidas do Normal) um dojô-pagode de pedra cinza e laranja:
## emblema do punho, torres e torrinhas de pagode, estátuas de lutadores, cascatas
## nas laterais, ringues de tatame e o percurso das TRÊS PROVAS (mecânica M4: cada
## prova termina num baú-chave que abre o portão seguinte). Montado no mundo de teste
## (MundoTeste, lugar do Normal); o mundo real, o save e o Ginásio Normal não mudam.

const TIPO: String = "fighting"
const LUGAR: String = "normal"
const CENOGRAFIA: String = "res://core/campanha/temas/tema_fighting.gd"
const PEDRA: int = 3
const VERMELHO: int = 34
const PRETO: int = 36
const LANTERNA: int = 37
const CASCATA: int = 43
const FAIXA: int = 46
const BASALTO: int = 71
const TATAME: int = 83
const LARANJA: int = 85
const FAIXA_BRASA: int = 101
const TELHA_PRETA: int = 89
const BAU: int = 8
const E: int = 2
## Percurso do traçado (planta): x 2..67, z 96..147.
const PERCURSO := Rect2i(3, 97, 64, 50)
const CENTRO := Rect2i(81, 51, 36, 36)
const VESTIARIO := Rect2i(68, 97, 48, 30)
const BRENO: String = "intermediario_fighting_breno"
const CHAVE_1: String = "bau:fighting_prova_forca"
const CHAVE_2: String = "bau:fighting_vestiario"
const CHAVE_3: String = "bau:fighting_prova_espirito"

const TemaLutador := preload("res://core/campanha/temas/tema_fighting.gd")

static var _mapa: Dictionary = {}
static var _normal: Dictionary = {}


func before_all() -> void:
	MundoTeste.definir(TIPO)
	_mapa = _mapa_de(PlantaGinasio.blocos(LUGAR))
	MundoTeste.definir("")
	_normal = _mapa_de(PlantaGinasio.blocos(LUGAR))


func after_all() -> void:
	MundoTeste.definir("")


static func _mapa_de(lista: Array[Dictionary]) -> Dictionary:
	var m: Dictionary = {}
	for b: Dictionary in lista:
		m[b["pos"]] = int(b["id"])
	return m


func _dados() -> Dictionary:
	var dados: Variant = JSON.parse_string(FileAccess.get_file_as_string(MundoTeste.PASTA % TIPO))
	return dados as Dictionary if dados is Dictionary else {}


func _tema() -> Dictionary:
	return _dados().get("tema", {}) as Dictionary


func _contar(m: Dictionary, id: int, r := Rect2i(), y0 := -1) -> int:
	var n := 0
	for p: Vector3i in m:
		if m[p] != id or p.y < y0:
			continue
		if r.has_area() and not r.has_point(Vector2i(p.x, p.z)):
			continue
		n += 1
	return n


func test_tema_preenchido_e_valido() -> void:
	var tema := _tema()
	assert_eq(TemaGinasio.validar(tema), PackedStringArray())
	assert_false((tema.get("materiais", {}) as Dictionary).is_empty(), "materiais do tipo")
	assert_eq(String((tema["geradores"] as Dictionary).get("torre", "")), "pagode")
	assert_eq(TemaGinasio.caminho_cenografia(tema), CENOGRAFIA)
	assert_true(ResourceLoader.exists(CENOGRAFIA), "cenografia do tipo")
	## Nomes do ginásio e das equipes intactos (ginásio da jornada do tipo).
	var jornada: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/campanha/ginasio_fighting.json")
	)
	var nomes: Dictionary = {}
	for n: Dictionary in jornada["npcs"]:
		nomes[String(n["id"])] = String(n["nome"])
	for n: Dictionary in _dados()["npcs"]:
		if nomes.has(String(n["id"])):
			assert_eq(String(n["nome"]), String(nomes[String(n["id"])]), "nome de %s" % n["id"])


func test_paleta_cinza_e_laranja_sem_vermelho_fora_do_centro() -> void:
	assert_gt(_contar(_mapa, PEDRA), 8000, "pedra cinza")
	assert_gt(_contar(_mapa, BASALTO), 1500, "basalto")
	assert_gt(_contar(_mapa, LARANJA), 300, "laranja")
	assert_gt(_contar(_mapa, TATAME), 150, "tatame")
	assert_gt(_contar(_mapa, TELHA_PRETA), 500, "telhados pretos")
	var fora := 0
	for p: Vector3i in _mapa:
		if _mapa[p] == VERMELHO and not CENTRO.has_point(Vector2i(p.x, p.z)):
			fora += 1
	assert_eq(fora, 0, "vermelho fora do Centro Pokémon")
	## O Centro Pokémon segue a regra do kit: vermelho e Poké Bola preservados.
	assert_gt(_contar(_mapa, VERMELHO, CENTRO), 100, "Centro preservado")


func test_emblema_do_punho_na_fachada_e_so_com_as_cores_do_tema() -> void:
	## Fachada: disco de raio 8 com aro, centro (59, 19) no plano z 10.
	var cores: Dictionary = {}
	for x in range(51, 68):
		for y in range(11, 28):
			var d := Vector2(x - 59, y - 19).length()
			if d <= 8.5:
				cores[int(_mapa.get(Vector3i(x, y, 10), 0))] = true
	for id: int in cores:
		assert_true([PRETO, FAIXA, LARANJA].has(id), "cor %d no disco" % id)
	assert_true(cores.has(PRETO) and cores.has(FAIXA) and cores.has(LARANJA), "punho completo")
	## A faixa do meio da Poké Bola sumiu: nada de linha inteira escura no centro.
	var faixa := 0
	for x in range(52, 67):
		if int(_mapa.get(Vector3i(x, 19, 10), 0)) == PRETO:
			faixa += 1
	assert_lt(faixa, 8, "sem a faixa da Poké Bola")
	assert_gt(_contar(_mapa, FAIXA, Rect2i(82, 156, 19, 19)), 30, "punho no piso da arena")


func test_cor_do_emblema_e_so_do_tema_em_todos_os_raios() -> void:
	for raio: int in [2, 3, 6, 7, 8, 9, 10]:
		var cores: Dictionary = {}
		for u in range(-raio - 1, raio + 2):
			for v in range(-raio - 1, raio + 2):
				var id: int = TemaLutador.cor_do_emblema(u, v, raio)
				if Vector2(u, v).length() > raio + 0.5:
					assert_eq(id, -1, "fora do disco (%d, %d) raio %d" % [u, v, raio])
				else:
					cores[id] = true
		for id: int in cores:
			assert_true([PRETO, FAIXA, LARANJA].has(id), "raio %d: cor %d" % [raio, id])
		assert_true(cores.has(FAIXA) and cores.has(PRETO), "raio %d: punho e fundo" % raio)
	## Dedos no alto (quatro blocos separados por frestas), punho embaixo.
	assert_eq(TemaLutador.cor_do_emblema(-6, 3, 8), FAIXA, "dedo da esquerda")
	assert_eq(TemaLutador.cor_do_emblema(-4, 3, 8), PRETO, "fresta entre os dedos")
	assert_eq(TemaLutador.cor_do_emblema(0, -6, 8), LARANJA, "cinta do punho")


func test_volumetria_propria_pagodes_cascatas_e_estatuas() -> void:
	## Coroas de pagode (beirais de telha preta) sobre as torres monumentais.
	assert_gt(_contar(_mapa, TELHA_PRETA, Rect2i(26, 10, 7, 7), 28), 8, "pagode da torre")
	## Cascatas animadas (bloco 43): bem mais que as 2 cortinas do Normal.
	assert_gt(_contar(_mapa, CASCATA), _contar(_normal, CASCATA) + 200, "cascatas")
	## Silhueta diferente do Normal: muitas colunas com topo diferente.
	var dif := 0
	var topos_n: Dictionary = {}
	var topos: Dictionary = {}
	for p: Vector3i in _normal:
		var k := Vector2i(p.x, p.z)
		topos_n[k] = maxi(int(topos_n.get(k, -1)), p.y)
	for p: Vector3i in _mapa:
		var k := Vector2i(p.x, p.z)
		topos[k] = maxi(int(topos.get(k, -1)), p.y)
	for k: Vector2i in topos_n:
		if absi(int(topos.get(k, -1)) - int(topos_n[k])) >= 2:
			dif += 1
	assert_gt(dif, 1000, "volumetria própria")
	## Estátuas: cinto laranja a 5 do piso e luvas a 8, nos dois lados do hall.
	var hall := Rect2i(34, 10, 51, 42)
	assert_gt(_contar(_mapa, LARANJA, hall, E + 8), 7, "luvas das estátuas do hall")


func test_estatua_so_em_chao_livre() -> void:
	var m: Dictionary = {}
	assert_true(TemaLutador.estatua(m, 10, 0, 10), "cabe em chão livre")
	assert_eq(int(m.get(Vector3i(10, 5, 10), 0)), LARANJA, "cinto")
	assert_eq(int(m.get(Vector3i(8, 8, 10), 0)), LARANJA, "luva")
	assert_eq(int(m.get(Vector3i(10, 8, 10), 0)), PEDRA, "cabeça")
	assert_false(TemaLutador.estatua(m, 11, 0, 10), "não sobrepõe outra peça")


func test_medidas_do_normal_mantidas() -> void:
	var dados := _dados()
	assert_eq(int(dados["largura"]), 119)
	assert_eq(int(dados["profundidade"]), 182)
	var fora := 0
	for p: Vector3i in _mapa:
		if p.x < 0 or p.x >= 119 or p.z < 0 or p.z >= 182:
			fora += 1
		elif p.y < 0 or p.y > GinasioMonumental.ALTURA_MAXIMA:
			fora += 1
	assert_eq(fora, 0, "tudo dentro da planta e do teto")
	## Os mesmos ambientes (tipos e retângulos) do Normal.
	var normal: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/campanha/ginasio_normal.json")
	)
	var rets := func(c: Dictionary) -> Array:
		var lista: Array = []
		for a: Dictionary in c["ambientes"]:
			lista.append([a["tipo"], a["x"], a["z"]])
		return lista
	assert_eq(rets.call(dados), rets.call(normal), "mesmo traçado")


func test_percurso_tatame_ringues_e_sacos_de_pancada() -> void:
	assert_eq(_contar(_mapa, VERMELHO, PERCURSO), 0, "sem vermelho no percurso")
	assert_gt(_contar(_mapa, TATAME, PERCURSO), 100, "tatame das plataformas e ringues")
	assert_gt(_contar(_mapa, FAIXA_BRASA, PERCURSO), 20, "borda acesa dos ringues")
	assert_gt(_contar(_mapa, BASALTO, PERCURSO, E - 1), 300, "fustes de basalto")
	## Sacos de pancada: correntes do forro até uma ponta de madeira com cinta laranja.
	assert_gt(_contar(_mapa, 48, PERCURSO, E + 11), 30, "correntes dos sacos")
	## As plataformas, as piscinas e as jangadas do Normal ficam como estavam.
	var dados := _dados()
	var normal: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/campanha/ginasio_normal.json")
	)
	var p_l: Dictionary = {}
	var p_n: Dictionary = {}
	for a: Dictionary in dados["ambientes"]:
		if a["tipo"] == "percurso":
			p_l = a
	for a: Dictionary in normal["ambientes"]:
		if a["tipo"] == "percurso":
			p_n = a
	assert_eq(p_l["plataformas"], p_n["plataformas"], "plataformas do Normal")
	assert_eq(p_l["piscinas"], p_n["piscinas"], "piscinas do Normal")


func test_tres_provas_ligam_cada_portao_a_um_bau_chave() -> void:
	var c := _config_do_teste()
	var portoes: Array = c["portoes"]
	assert_eq(String((portoes[0] as Dictionary)["abre"]), BRENO, "portão 1: 1º treinador")
	assert_eq(String((portoes[1] as Dictionary)["abre"]), CHAVE_1, "portão 2: prova 1")
	assert_eq(String((portoes[2] as Dictionary)["abre"]), CHAVE_2, "portão 3: prova 2")
	assert_eq(String((portoes[3] as Dictionary)["abre"]), CHAVE_3, "portão 4: prova 3")
	var ids: Dictionary = {}
	for bau: Dictionary in c["baus"]:
		ids[String(bau["id"])] = bau
	for id: String in ["fighting_prova_forca", "fighting_vestiario", "fighting_prova_espirito"]:
		assert_true(ids.has(id), "baú-chave %s" % id)
		var bau: Dictionary = ids[id]
		var p: Array = bau["pos"]
		assert_eq(
			int(_mapa.get(Vector3i(int(p[0]), 1 + int(bau["altura"]), int(p[1])), 0)),
			BAU,
			"bloco do baú %s" % id
		)
		assert_true(
			_mapa.has(Vector3i(int(p[0]), int(bau["altura"]), int(p[1]))), "chão sob o baú %s" % id
		)
	## Idempotente: aplicar de novo não duplica baús nem muda os portões.
	var antes: int = (c["baus"] as Array).size()
	TemaLutador.provas(c)
	assert_eq((c["baus"] as Array).size(), antes, "sem baús repetidos")


func _config_do_teste() -> Dictionary:
	MundoTeste.definir(TIPO)
	PlantaGinasio.blocos(LUGAR)
	return PlantaGinasio.config(LUGAR)


func test_alcancavel_prova_por_prova_com_as_chaves() -> void:
	MundoTeste.definir(TIPO)
	PlantaGinasio.blocos(LUGAR)
	var c := PlantaGinasio.config(LUGAR)
	var chave_1 := Vector3i(15, E + 6, 110)
	var chave_2 := Vector3i(57, E + 6, 111)
	var chave_3 := Vector3i(114, E + 4, 112)
	var lider := Vector3i(91, 3, 177)
	var enfermeira := Vector3i(113, 2, 68)
	## Portões todos fechados: só o hall, a recepção, a loja, o Centro e o corredor.
	var fechado := PlantaGinasio.alcancaveis(LUGAR, [])
	assert_true(_perto(fechado, enfermeira), "enfermeira sem portão")
	assert_false(_perto(fechado, chave_1), "prova 1 atrás do portão 1")
	## Portão 1 (1º treinador): dá para fazer a prova 1; a 2 e a 3 seguem fechadas.
	var p1 := PlantaGinasio.alcancaveis(LUGAR, [BRENO])
	assert_true(_perto(p1, chave_1), "baú da prova 1 alcançável pela subida")
	assert_false(_perto(p1, chave_2), "prova 2 atrás do portão 2")
	assert_false(_perto(p1, chave_3), "prova 3 atrás do portão 3")
	## Chave 1 abre o portão 2: a prova 2 fica ao alcance.
	var p2 := PlantaGinasio.alcancaveis(LUGAR, [BRENO, CHAVE_1])
	assert_true(_perto(p2, chave_2), "baú da prova 2 alcançável")
	assert_false(_perto(p2, chave_3), "prova 3 atrás do portão 3")
	## Chave 2 abre o portão 3: o Vestiário e a prova 3.
	var p3 := PlantaGinasio.alcancaveis(LUGAR, [BRENO, CHAVE_1, CHAVE_2])
	assert_true(_perto(p3, chave_3), "baú da prova 3 alcançável pelos pilares")
	assert_false(_perto(p3, lider), "líder atrás do portão 4")
	## Chave 3 abre o portão do Portal: arena e líder.
	var todos := PlantaGinasio.alcancaveis(LUGAR, [BRENO, CHAVE_1, CHAVE_2, CHAVE_3])
	assert_true(_perto(todos, lider), "líder depois das três provas")
	for cfg: Dictionary in GinasioFisico.npcs_da_planta(c, LUGAR):
		var pos: Array = cfg["pos"]
		var alvo := Vector3i(int(pos[0]), int(cfg.get("altura", 0)), int(pos[1]))
		assert_true(_perto(todos, alvo, 2), "%s alcançável" % cfg["id"])
	## Segurança do percurso: cada piscina tem o degrau raso de saída.
	for a: Dictionary in c["ambientes"]:
		if a["tipo"] == "percurso":
			for pis: Array in a["piscinas"]:
				assert_eq(pis.size(), 5, "piscina com degrau raso de saída")
	assert_ne(PlantaGinasio.lugar_da_enfermeira(LUGAR), Vector3i(-1, -1, -1))
	MundoTeste.definir("")


func _perto(alcance: Dictionary, alvo: Vector3i, folga: int = 1) -> bool:
	for dx in range(-folga, folga + 1):
		for dz in range(-folga, folga + 1):
			for dy in range(-1, 2):
				if alcance.has(alvo + Vector3i(dx, dy, dz)):
					return true
	return false


func test_baus_novos_entram_no_registro_do_ginasio_fisico() -> void:
	## O GinasioFisico monta os baús no _ready, antes de a planta gerar os blocos;
	## a cenografia avisa os baús das provas quando roda.
	MundoTeste.definir(TIPO)
	var fisico := GinasioFisico.new()
	add_child_autofree(fisico)
	var c := PlantaGinasio.config(LUGAR)
	var ids_antes: Array = []
	for bau: Dictionary in c["baus"]:
		ids_antes.append(String(bau["id"]))
	if ids_antes.has("fighting_prova_forca"):
		## A planta já foi gerada neste processo (cache): refaz do zero.
		MundoTeste.definir("")
		MundoTeste.definir(TIPO)
		fisico.free()
		fisico = GinasioFisico.new()
		add_child_autofree(fisico)
	PlantaGinasio.blocos(LUGAR)
	c = PlantaGinasio.config(LUGAR)
	var registro: Dictionary = fisico.get("_baus")
	for bau: Dictionary in c["baus"]:
		var chave := GameState.chave_posicao(fisico.posicao_do_bau(LUGAR, bau))
		assert_true(registro.has(chave), "baú %s registrado" % bau["id"])
	MundoTeste.definir("")


func test_portal_com_peca_propria() -> void:
	## Portal do mundo de teste (pátio de reserva): estátuas de lutadores na guarita.
	var zona := MundoTeste.PORTAL.grow(3)
	assert_gt(_contar(_mapa, LARANJA, zona), 4, "luvas e cintos das estátuas do portal")
	assert_gt(_contar(_mapa, LANTERNA, zona), 4, "lanternas do portal")


func test_normal_intocado() -> void:
	var sha := FileAccess.get_sha256("res://data/campanha/ginasio_normal.json")
	assert_eq(
		sha, "88686841fc0d68adab58cf94aa6dee01994b56ac3fef2cecd473b4a5c7f07d6a", "JSON do Normal"
	)
	MundoTeste.definir("")
	assert_true(TemaGinasio.de(PlantaGinasio.config(LUGAR)).is_empty(), "Normal sem tema")
