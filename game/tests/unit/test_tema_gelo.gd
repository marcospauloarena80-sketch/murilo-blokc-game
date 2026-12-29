extends GutTest
## F-033 (Consolidação 2): Ginásio Gelo. O tema de data/campanha/temas/ice.json
## e a cenografia core/campanha/temas/tema_ice.gd fazem do monumental de Gelo
## (mesmo traçado e medidas do Normal) uma cidadela de gelo azul e branca: emblema
## de floco de neve, pinheiros nevados, cristais, aurora, cascatas, estátuas e o
## percurso M3 (floresta de pilares, escada de pilares até a torre do Rodrigo e
## ponte de gelo, só com blocos). Sem prancha: conceito próprio. Montado no
## mundo de teste (MundoTeste, lugar do Normal); o mundo real, o save e o
## Ginásio Normal não mudam.

const TIPO: String = "ice"
const LUGAR: String = "normal"
const CENOGRAFIA: String = "res://core/campanha/temas/tema_ice.gd"
const AGUA: int = 16
const CASCATA: int = 43
const TRONCO: int = 4
const GELO: int = 14
const NEVE: int = 73
const NUVEM: int = 84
const TELA: int = 41
const TELAO_CLARO: int = 70
const AURORA: int = 81
const MARMORE: int = 77
const LANTERNA: int = 37
const TOCHA: int = 9
const MAX_TOCHAS: int = 11
## Ids vermelhos do Normal: nenhum fora do Centro Pokémon.
const VERMELHOS: Array[int] = [34, 40, 44, 45, 51, 60, 61, 62, 63, 64, 65]
## Percurso do traçado (planta): x 2..67, z 96..147; divisória em x 34.
const PERCURSO := Rect2i(3, 97, 64, 50)
const PRACA := Rect2i(0, 0, 119, 10)
const CENTRO := Rect2i(81, 51, 36, 36)
## Torre do Rodrigo (pé dele, planta): 6 acima do piso.
const RODRIGO := Vector3i(12, 8, 113)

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


func _neve(m: Dictionary, r := Rect2i(), y0 := -1) -> int:
	return _contar(m, NEVE, r, y0) + _contar(m, NUVEM, r, y0)


func test_tema_preenchido_e_valido() -> void:
	var tema := _tema()
	assert_eq(TemaGinasio.validar(tema), PackedStringArray())
	assert_false((tema.get("materiais", {}) as Dictionary).is_empty(), "materiais do tipo")
	assert_eq(int((tema["emblema"] as Dictionary).get("vermelho", 0)), TELA)
	assert_eq(int((tema["emblema"] as Dictionary).get("aro", 0)), TELAO_CLARO)
	assert_eq(String((tema["geradores"] as Dictionary).get("torre", "")), "agulha")
	assert_eq(TemaGinasio.caminho_cenografia(tema), CENOGRAFIA)
	assert_true(ResourceLoader.exists(CENOGRAFIA), "cenografia do tipo")


func test_paleta_de_gelo_sem_vermelho_fora_do_centro() -> void:
	assert_gt(_contar(_mapa, GELO), 8000, "gelo")
	assert_gt(_neve(_mapa), 3000, "neve")
	var fora := 0
	for p: Vector3i in _mapa:
		if VERMELHOS.has(int(_mapa[p])) and not CENTRO.has_point(Vector2i(p.x, p.z)):
			fora += 1
	assert_eq(fora, 0, "vermelhos do Normal fora do Centro Pokémon")


func test_emblema_de_floco_na_fachada_e_na_arena() -> void:
	## Fachada: disco de raio 8 com aro, centro (59, 19) no plano z 10.
	var floco := 0
	var fundo := 0
	for x in range(51, 68):
		for y in range(11, 28):
			var id := int(_mapa.get(Vector3i(x, y, 10), 0))
			floco += 1 if id == TELAO_CLARO else 0
			fundo += 1 if id == TELA else 0
	assert_gt(floco, 40, "floco branco na fachada")
	assert_gt(fundo, 40, "fundo azul na fachada")
	## A faixa do meio da Poké Bola (linha do centro inteira escura) sumiu.
	var faixa := 0
	for x in range(52, 67):
		if int(_mapa.get(Vector3i(x, 19, 10), 0)) == int(_tema()["emblema"]["preto"]):
			faixa += 1
	assert_lt(faixa, 8, "sem a faixa da Poké Bola")
	assert_gt(
		_contar(_mapa, 35, Rect2i(82, 156, 19, 19)) + _neve(_mapa, Rect2i(82, 156, 19, 19)),
		40,
		"floco no piso da arena"
	)
	## Todo pixel do emblema tem uma das cores do tema (nenhuma cor errada).
	var tema_gd: Script = load(CENOGRAFIA)
	for raio in range(2, 13):
		for u in range(-raio, raio + 1):
			for v in range(-raio, raio + 1):
				var id: int = tema_gd.call("cor_do_emblema", u, v, raio)
				assert_true(
					[-1, TELA, TELAO_CLARO, GELO].has(id),
					"cor do emblema %d (%d, %d) = %d" % [raio, u, v, id]
				)


func test_volumetria_propria_pinheiros_cristais_e_cascatas() -> void:
	assert_gt(_contar(_mapa, TRONCO, PRACA), _contar(_normal, TRONCO, PRACA) + 20, "pinheiros")
	assert_gt(_neve(_mapa, PRACA, 3), 150, "copas nevadas da praça")
	assert_gt(_contar(_mapa, AURORA), 300, "cristais e aurora")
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


func test_estatuas_e_jardins_nos_saloes() -> void:
	var hall := Rect2i(34, 10, 51, 42)
	assert_gt(_contar(_mapa, MARMORE, hall, 3), _contar(_normal, MARMORE, hall, 3) + 60, "estátuas")
	assert_gt(_contar(_mapa, GELO, hall, 3), _contar(_normal, GELO, hall, 3) + 100, "gelo no hall")
	assert_gt(_contar(_mapa, LANTERNA, hall, 3), _contar(_normal, LANTERNA, hall, 3) + 8, "luz")
	assert_gt(_neve(_mapa, hall, 3), 60, "canteiros nevados do hall")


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
	var normal: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/campanha/ginasio_normal.json")
	)
	var rets := func(c: Dictionary) -> Array:
		var lista: Array = []
		for a: Dictionary in c["ambientes"]:
			lista.append([a["tipo"], a["x"], a["z"]])
		return lista
	assert_eq(rets.call(dados), rets.call(normal), "mesmo traçado")


func _percurso(c: Dictionary) -> Dictionary:
	for a: Dictionary in c["ambientes"]:
		if a["tipo"] == "percurso":
			return a
	return {}


func test_percurso_m3_pilares_e_pontes_so_blocos() -> void:
	var perc := _percurso(_dados())
	assert_false(perc.has("moveis"), "sem plataformas móveis")
	assert_false(perc.has("piscinas"), "sem piscinas")
	var e := int(_dados()["elevacao"])
	assert_eq(_contar(_mapa, 34, PERCURSO), 0, "sem plataformas do Normal")
	## Floresta de pilares de gelo (do piso ao alto) e muitos blocos de neve e gelo.
	var pilares := 0
	for x in range(PERCURSO.position.x, PERCURSO.end.x):
		for z in range(PERCURSO.position.y, PERCURSO.end.y):
			if _mapa.has(Vector3i(x, e + 8, z)) and int(_mapa[Vector3i(x, e + 8, z)]) == GELO:
				pilares += 1
	assert_gt(pilares, 120, "colunas de pilares altos")
	assert_gt(_contar(_mapa, GELO, PERCURSO), 2500, "gelo do percurso")
	## Ponte de gelo da torre do Rodrigo (nível 6) até a escada do portão 2.
	for x in range(17, 32):
		for z in range(110, 112):
			assert_true(_mapa.has(Vector3i(x, e + 6, z)), "ponte (%d, %d)" % [x, z])
			assert_false(_mapa.has(Vector3i(x, e + 7, z)), "cabeça livre na ponte")
	## Torre do Rodrigo: bloco no pé e 2 livres em cima.
	assert_true(_mapa.has(RODRIGO), "torre sob o Rodrigo")
	assert_false(_mapa.has(RODRIGO + Vector3i(0, 1, 0)), "cabeça livre")
	assert_false(_mapa.has(RODRIGO + Vector3i(0, 2, 0)), "cabeça livre")
	assert_lte(_contar(_mapa, TOCHA), MAX_TOCHAS, "orçamento de luz")


func test_percurso_alcancavel_e_escalada_obrigatoria() -> void:
	MundoTeste.definir(TIPO)
	var abertos: Array = []
	for portao: Dictionary in PlantaGinasio.portoes(LUGAR):
		abertos.append(portao["abre"])
	var todos := PlantaGinasio.alcancaveis(LUGAR, abertos)
	var fechado := PlantaGinasio.alcancaveis(LUGAR, [])
	var c := PlantaGinasio.config(LUGAR)
	for cfg: Dictionary in GinasioFisico.npcs_da_planta(c, LUGAR):
		var pos: Array = cfg["pos"]
		var alvo := Vector3i(int(pos[0]), int(cfg.get("altura", 0)), int(pos[1]))
		assert_true(_perto(todos, alvo), "%s alcançável" % cfg["id"])
		if String(cfg.get("arena", "")).begins_with("ginasio_"):
			assert_false(_perto(fechado, alvo), "líder atrás dos portões")
		if bool(cfg.get("cura", false)) or bool(cfg.get("laboratorio", false)):
			assert_true(_perto(fechado, alvo), "%s sem portão" % cfg["id"])
	## Escada de pilares e ponte: a torre (6 acima do piso) e a da 2ª etapa
	## (7 acima) são alcançadas; o recanto do portão 2 só pela ponte e pela escada.
	var mais_alto := 0
	for q: Vector3i in todos:
		if PERCURSO.has_point(Vector2i(q.x, q.z)):
			mais_alto = maxi(mais_alto, q.y)
	assert_gte(mais_alto, 9, "torre da 2ª etapa")
	assert_true(todos.has(Vector3i(20, 8, 110)), "ponte andável")
	assert_true(todos.has(Vector3i(31, 2, 100)), "recanto do portão 2")
	assert_ne(PlantaGinasio.lugar_da_enfermeira(LUGAR), Vector3i(-1, -1, -1))
	MundoTeste.definir("")


func test_aurora_nas_paredes_do_percurso_e_da_arena() -> void:
	var e := int(_dados()["elevacao"])
	var n := 0
	for p: Vector3i in _mapa:
		if p.y >= e + 8 and [TELA, TELAO_CLARO, AURORA].has(int(_mapa[p])):
			if (
				PERCURSO.grow(1).has_point(Vector2i(p.x, p.z))
				and not PERCURSO.has_point(Vector2i(p.x, p.z))
			):
				n += 1
	assert_gt(n, 120, "fitas de aurora nas paredes do percurso")


func test_portal_com_peca_propria() -> void:
	## Portal do mundo de teste (pátio de reserva): cristais, pinheiros e lanternas.
	var zona := MundoTeste.PORTAL.grow(3)
	assert_gt(_contar(_mapa, GELO, zona), _contar(_normal, GELO, zona) + 40)
	assert_gt(_contar(_mapa, AURORA, zona), 15, "cristais do portal")
	assert_gt(_neve(_mapa, zona), 20, "neve do portal")


func _perto(alcance: Dictionary, alvo: Vector3i) -> bool:
	for dx in range(-2, 3):
		for dz in range(-2, 3):
			for dy in range(-1, 2):
				if alcance.has(alvo + Vector3i(dx, dy, dz)):
					return true
	return false


func test_normal_intocado() -> void:
	var sha := FileAccess.get_sha256("res://data/campanha/ginasio_normal.json")
	assert_eq(
		sha, "88686841fc0d68adab58cf94aa6dee01994b56ac3fef2cecd473b4a5c7f07d6a", "JSON do Normal"
	)
	MundoTeste.definir("")
	assert_true(TemaGinasio.de(PlantaGinasio.config(LUGAR)).is_empty(), "Normal sem tema")
