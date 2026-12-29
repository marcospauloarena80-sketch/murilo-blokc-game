extends GutTest
## F-031 (Consolidação 2): Ginásio Fada. O tema de data/campanha/temas/fairy.json
## e a cenografia core/campanha/temas/tema_fairy.gd fazem do monumental de Fada
## (mesmo traçado e medidas do Normal) um castelo rosa e branco: emblema de
## borboleta, cerejeiras, cristais, jardins flutuantes, cascatas, estátuas e o
## percurso M0 do Normal (plataformas e jangadas sobre a água) com vitórias-régias
## de cristal gigantes. Montado no mundo de teste (MundoTeste, lugar do Normal);
## o mundo real, o save e o Ginásio Normal não mudam.

const TIPO: String = "fairy"
const LUGAR: String = "normal"
const CENOGRAFIA: String = "res://core/campanha/temas/tema_fairy.gd"
const AGUA: int = 16
const CASCATA: int = 43
const TRONCO: int = 4
const CRISTAL_ROSA: int = 80
const CRISTAL_AMETISTA: int = 81
const BRANCO: int = 35
const TELAO_CLARO: int = 70
const MARMORE: int = 77
const FOLHAS_FLORIDAS: int = 111
const FLORES_ROSAS: int = 113
const LANTERNA: int = 37
## Ids vermelhos do Normal: nenhum fora do Centro Pokémon.
const VERMELHOS: Array[int] = [34, 40, 44, 45, 51, 60, 61, 62, 63, 64, 65]
## Percurso do traçado (planta): x 2..67, z 96..147; divisória em x 34.
const PERCURSO := Rect2i(3, 97, 64, 50)
const PRACA := Rect2i(0, 0, 119, 10)
const CENTRO := Rect2i(81, 51, 36, 36)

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


func _percurso(c: Dictionary) -> Dictionary:
	for a: Dictionary in c["ambientes"]:
		if a["tipo"] == "percurso":
			return a
	return {}


func test_tema_preenchido_e_valido() -> void:
	var tema := _tema()
	assert_eq(TemaGinasio.validar(tema), PackedStringArray())
	assert_false((tema.get("materiais", {}) as Dictionary).is_empty(), "materiais do tipo")
	assert_eq(int((tema["emblema"] as Dictionary).get("vermelho", 0)), CRISTAL_ROSA)
	assert_false((tema["geradores"] as Dictionary).is_empty(), "torres do tipo")
	assert_eq(TemaGinasio.caminho_cenografia(tema), CENOGRAFIA)
	assert_true(ResourceLoader.exists(CENOGRAFIA), "cenografia do tipo")
	## Nomes do ginásio intactos (a prancha diz Isabela; o jogo não nomeia).
	var placas: Array = _dados()["placas"]
	assert_eq(String((placas[0] as Dictionary)["texto"]), "Ginásio Fada")
	assert_eq(String((placas[1] as Dictionary)["texto"]), "Líder: do Ginásio Fada")


func test_paleta_rosa_e_branca_sem_vermelho_fora_do_centro() -> void:
	assert_gt(_contar(_mapa, CRISTAL_ROSA), 3000, "rosa por todo o castelo")
	assert_gt(_contar(_mapa, CRISTAL_AMETISTA), 150, "ametista nos cristais")
	assert_gt(_contar(_mapa, MARMORE) + _contar(_mapa, BRANCO), 3000, "branco")
	var fora := 0
	for p: Vector3i in _mapa:
		if VERMELHOS.has(_mapa[p]) and not CENTRO.has_point(Vector2i(p.x, p.z)):
			fora += 1
	assert_eq(fora, 0, "vermelho fora do Centro Pokémon")
	## O Centro Pokémon segue a regra do kit: vermelho e Poké Bola preservados.
	assert_gt(_contar(_mapa, 34, CENTRO), 100, "Centro preservado")


func test_emblema_de_borboleta_na_fachada_e_na_arena() -> void:
	## Fachada: disco de raio 8 com aro, centro (59, 19) no plano z 10.
	var rosa := 0
	var branco := 0
	var corpo := 0
	for x in range(51, 68):
		for y in range(11, 28):
			var id := int(_mapa.get(Vector3i(x, y, 10), 0))
			rosa += 1 if id == CRISTAL_ROSA else 0
			branco += 1 if id == TELAO_CLARO else 0
			corpo += 1 if id == CRISTAL_AMETISTA else 0
	assert_gt(rosa, 60, "fundo rosa na fachada")
	assert_gt(branco, 40, "asas brancas na fachada")
	assert_gt(corpo, 4, "corpo e antenas")
	## A faixa do meio da Poké Bola (linha do centro inteira escura) sumiu.
	var faixa := 0
	for x in range(52, 67):
		if int(_mapa.get(Vector3i(x, 19, 10), 0)) == 36:
			faixa += 1
	assert_eq(faixa, 0, "sem a faixa da Poké Bola")
	assert_gt(_contar(_mapa, BRANCO, Rect2i(82, 156, 19, 19)), 30, "borboleta no piso da arena")


func test_cor_do_emblema_e_borboleta_simetrica() -> void:
	var Fada := preload("res://core/campanha/temas/tema_fairy.gd")
	for raio: int in [2, 3, 8, 12]:
		for u in range(-raio, raio + 1):
			for v in range(-raio, raio + 1):
				assert_eq(
					Fada.cor_do_emblema(u, v, raio),
					Fada.cor_do_emblema(-u, v, raio),
					"simetria %d (%d, %d)" % [raio, u, v]
				)
	assert_eq(Fada.cor_do_emblema(0, 0, 8), CRISTAL_AMETISTA, "corpo")
	assert_eq(Fada.cor_do_emblema(3, 2, 8), TELAO_CLARO, "asa de cima")
	assert_eq(Fada.cor_do_emblema(6, -6, 8), CRISTAL_ROSA, "canto do disco")
	assert_eq(Fada.cor_do_emblema(9, 0, 8), -1, "fora do disco")
	## Só as três cores do tema em qualquer raio.
	for raio: int in [2, 3, 5, 8, 12]:
		for u in range(-raio, raio + 1):
			for v in range(-raio, raio + 1):
				var id: int = Fada.cor_do_emblema(u, v, raio)
				assert_true(
					[-1, CRISTAL_ROSA, TELAO_CLARO, CRISTAL_AMETISTA].has(id),
					"cor do emblema %d (%d, %d) = %d" % [raio, u, v, id]
				)


func test_volumetria_propria_cerejeiras_cristais_e_cascatas() -> void:
	## Cerejeiras na praça: troncos e copas rosas bem acima do solo.
	assert_gt(_contar(_mapa, TRONCO, PRACA), _contar(_normal, TRONCO, PRACA) + 30, "troncos")
	assert_gt(_contar(_mapa, CRISTAL_ROSA, PRACA, 3), 150, "copas e cristais da praça")
	assert_gt(_contar(_mapa, FOLHAS_FLORIDAS), 1500, "folhagem florida")
	assert_gt(_contar(_mapa, FLORES_ROSAS), 300, "flores rosas")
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
	## Estátuas brancas de fada (pedestal de mármore, asas) no hall.
	var hall := Rect2i(34, 10, 51, 42)
	assert_gt(_contar(_mapa, MARMORE, hall, 3), _contar(_normal, MARMORE, hall, 3) + 60, "estátuas")
	assert_gt(_contar(_mapa, CRISTAL_ROSA, hall, 3), _contar(_normal, CRISTAL_ROSA, hall, 3) + 100)
	assert_gt(_contar(_mapa, LANTERNA, hall, 3), _contar(_normal, LANTERNA, hall, 3) + 8, "luz")
	## Jardins de cristal dos dois lados da nave (copa de cerejeira no meio).
	assert_gt(_contar(_mapa, FOLHAS_FLORIDAS, hall, 3), 60, "jardins do hall")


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


func test_percurso_m0_vitorias_regias_e_jangadas() -> void:
	var dados := _dados()
	var normal: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/campanha/ginasio_normal.json")
	)
	var p_fada := _percurso(dados)
	var p_normal := _percurso(normal)
	## M0: as jangadas (moveis), as plataformas e as piscinas do Normal ficam.
	assert_eq(p_fada["moveis"], p_normal["moveis"], "jangadas do Normal")
	assert_eq(p_fada["plataformas"], p_normal["plataformas"], "plataformas do Normal")
	assert_eq(p_fada["piscinas"], p_normal["piscinas"], "piscinas do Normal")
	var e := int(dados["elevacao"])
	## Cada plataforma é uma vitória-régia de cristal: topo de folha florida, centro
	## de cristal rosa (no Normal o topo é vermelho).
	for p: Array in p_fada["plataformas"]:
		var estilo := String(p[5]) if p.size() > 5 else "pilar"
		if estilo == "ilha":
			continue
		var cx := (int(p[0]) + int(p[2])) / 2
		var cz := (int(p[1]) + int(p[3])) / 2
		var topo := e + int(p[4])
		assert_eq(int(_mapa.get(Vector3i(cx, topo, cz), 0)), CRISTAL_ROSA, "centro %s" % [p])
		assert_eq(int(_mapa.get(Vector3i(int(p[0]), topo, int(p[1])), 0)), FOLHAS_FLORIDAS)
	assert_eq(_contar(_mapa, 34, PERCURSO), 0, "sem vermelho no percurso")
	assert_gt(_contar(_mapa, FOLHAS_FLORIDAS, PERCURSO), 150, "vitórias-régias")
	## Jardins flutuantes e cristais no percurso (decoração, fora do caminho).
	assert_gt(_contar(_mapa, FOLHAS_FLORIDAS, PERCURSO, e + 11), 40, "jardins flutuantes")
	assert_gt(_contar(_mapa, CRISTAL_AMETISTA, PERCURSO), 60, "cristais")


func test_percurso_alcancavel_e_seguro() -> void:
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
	## Segurança: a queda cai em água rasa (no máximo 2 de fundo) com degrau de saída.
	var perc := _percurso(c)
	for pis: Array in perc["piscinas"]:
		assert_eq(pis.size(), 5, "piscina com degrau raso de saída")
	assert_ne(PlantaGinasio.lugar_da_enfermeira(LUGAR), Vector3i(-1, -1, -1))
	MundoTeste.definir("")


func test_quedas_seguras_ao_redor_das_plataformas_altas() -> void:
	## Queda acima de 3 blocos machuca no piso: em volta (2 de folga) de toda
	## plataforma mais alta que 3, o chão é água, outra plataforma ou parede.
	var c := PlantaGinasio.config(LUGAR)
	MundoTeste.definir(TIPO)
	c = PlantaGinasio.config(LUGAR)
	var e := int(c["elevacao"])
	var perc := _percurso(c)
	var risco := 0
	for p: Array in perc["plataformas"]:
		if int(p[4]) <= 3:
			continue
		for x in range(int(p[0]) - 2, int(p[2]) + 3):
			for z in range(int(p[1]) - 2, int(p[3]) + 3):
				var dentro := (
					x >= int(p[0]) and x <= int(p[2]) and z >= int(p[1]) and z <= int(p[3])
				)
				if dentro:
					continue
				var id := int(_mapa.get(Vector3i(x, e, z), 0))
				if id == 0 or id == AGUA or id == CASCATA:
					continue
				if _sob_plataforma(perc, x, z):
					continue
				if _mapa.has(Vector3i(x, e + 4, z)):
					continue  ## parede ou outra coisa sólida acima: não se cai ali
				risco += 1
	MundoTeste.definir("")
	assert_eq(risco, 0, "colunas de piso duro ao redor de plataformas altas")


func _sob_plataforma(perc: Dictionary, x: int, z: int) -> bool:
	for q: Array in perc["plataformas"]:
		if x >= int(q[0]) and x <= int(q[2]) and z >= int(q[1]) and z <= int(q[3]):
			return true
	return false


func test_portal_com_peca_propria() -> void:
	## Portal do mundo de teste (pátio de reserva): cristais, cerejeiras e lanternas.
	var zona := MundoTeste.PORTAL.grow(3)
	assert_gt(_contar(_mapa, CRISTAL_ROSA, zona), _contar(_normal, CRISTAL_ROSA, zona) + 40)
	assert_gt(_contar(_mapa, CRISTAL_AMETISTA, zona), 15, "cristais do portal")
	assert_gt(_contar(_mapa, FOLHAS_FLORIDAS, zona), 20, "folhagem do portal")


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
