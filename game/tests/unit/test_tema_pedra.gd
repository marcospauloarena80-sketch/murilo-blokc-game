extends GutTest
## F-021 (Consolidação 2): Ginásio Pedra. O tema de data/campanha/temas/rock.json
## e a cenografia core/campanha/temas/tema_rock.gd fazem do monumental de Pedra
## (mesmo traçado e medidas do Normal) uma fortaleza encravada na montanha:
## serras de pedra com cristais e pinheiros sobre os telhados, quedas d'água,
## paredes de pedra mista, emblema de rocha e percurso M3 de pedreira (galerias,
## socalcos e plataformas penduradas por correntes, só com blocos). Montado no
## mundo de teste (MundoTeste); o mundo real, o save, o Ginásio Normal e o
## ginásio da jornada (ginasio_rock.json) não mudam.

const TIPO: String = "rock"
const LUGAR: String = "normal"
const CENOGRAFIA: String = "res://core/campanha/temas/tema_rock.gd"
const MAX_TOCHAS: int = 11
const TOCHA: int = 9
const PEDRA: int = 3
const CARVAO: int = 10
const FERRITE: int = 11
const AGUA: int = 16
const ESCURA: int = 33
const CASCATA: int = 43
const CORRENTE: int = 48
const LA_LARANJA: int = 85
const CRISTAL_ROSA: int = 80
const CRISTAL_AMETISTA: int = 81
const ARDOSIA: int = 82
const LA_AMARELA: int = 86
const TELHA_PRETA: int = 89
const VERMELHO: int = 34
const BRANCO: int = 35
const PRETO: int = 36
const SHA_NORMAL: String = "88686841fc0d68adab58cf94aa6dee01994b56ac3fef2cecd473b4a5c7f07d6a"
## Percurso do traçado (planta): x 2..67, z 96..147; divisória em x 34.
const PERCURSO := Rect2i(3, 97, 64, 50)
## Deck do Alpinista (nível 6 acima do piso) e baú do mirante.
const ALPINISTA := Vector3i(12, 8, 113)
const MIRANTE := Vector3i(57, 8, 111)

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
	assert_eq(int((tema["emblema"] as Dictionary).get("branco", 0)), LA_AMARELA)
	assert_eq(String((tema["geradores"] as Dictionary).get("torre", "")), "ameias")
	assert_eq(TemaGinasio.caminho_cenografia(tema), CENOGRAFIA)
	assert_true(ResourceLoader.exists(CENOGRAFIA), "cenografia do tipo")
	assert_true(TemaGinasio.desenho_do_emblema(tema).is_valid(), "emblema por tipo")
	## O líder segue o modelo aprovado da Pedra (nome e modelo vêm da jornada).
	var lider := {}
	for npc: Dictionary in _dados()["npcs"]:
		if String(npc["id"]) == "rock_lider":
			lider = npc
	assert_eq(String(lider.get("nome", "")), "Líder Romeu")
	assert_eq(String(lider.get("modelo", "")), "res://entities/characters/corpo_rock_lider.tscn")


func test_paleta_de_pedra_sem_vermelho_fora_do_centro() -> void:
	assert_gt(_contar(_mapa, TELHA_PRETA), 500, "telhados de ardósia")
	assert_gt(_contar(_mapa, ARDOSIA), 3000, "ardósia")
	assert_gt(_contar(_mapa, CARVAO) + _contar(_mapa, FERRITE), 100, "minérios nas rochas")
	## Vermelho e branco do Normal só no Centro Pokémon (preservado, F-007).
	var centro := Rect2i(81, 51, 36, 36)
	var fora := 0
	for p: Vector3i in _mapa:
		if (
			(_mapa[p] == VERMELHO or _mapa[p] == BRANCO)
			and not centro.has_point(Vector2i(p.x, p.z))
		):
			fora += 1
	assert_eq(fora, 0, "vermelho/branco fora do Centro Pokémon")


func test_emblema_de_rocha_na_fachada_e_na_arena() -> void:
	## Fachada: disco de raio 8 com aro, centro (59, 19) no plano z 10.
	var clara := 0
	var faceta := 0
	var fundo := 0
	for x in range(51, 68):
		for y in range(11, 28):
			var id := int(_mapa.get(Vector3i(x, y, 10), 0))
			clara += 1 if id == LA_AMARELA else 0
			faceta += 1 if id == LA_LARANJA else 0
			fundo += 1 if id == PRETO else 0
	assert_gt(clara, 30, "rocha clara na fachada")
	assert_gt(faceta, 15, "faceta da rocha")
	assert_gt(fundo, 30, "fundo do disco")
	## Sem a faixa horizontal da Poké Bola (linha do centro inteira escura).
	var faixa := 0
	for x in range(52, 67):
		if int(_mapa.get(Vector3i(x, 19, 10), 0)) == PRETO:
			faixa += 1
	assert_lt(faixa, 12, "sem a faixa da Poké Bola")
	assert_gt(_contar(_mapa, LA_AMARELA, Rect2i(82, 156, 19, 19)), 40, "rocha no piso da arena")
	## O desenho do tipo: raio 8 tem rachadura (pedra escura), raio 2 é à mão.
	var cenografia: Script = load(CENOGRAFIA)
	assert_true(int(cenografia.call("cor_do_emblema", 0, 0, 8)) >= 0, "dentro do disco")
	assert_eq(int(cenografia.call("cor_do_emblema", 9, 9, 8)), -1, "fora do disco")


func test_volumetria_propria_serras_cascatas_e_cristais() -> void:
	## Serra de pedra atrás da fachada: passa muito do teto do hall do Normal.
	var topo_normal := 0
	var topo := 0
	for p: Vector3i in _normal:
		if p.x >= 38 and p.x <= 80 and p.z >= 30 and p.z <= 48:
			topo_normal = maxi(topo_normal, p.y)
	for p: Vector3i in _mapa:
		if p.x >= 38 and p.x <= 80 and p.z >= 30 and p.z <= 48:
			topo = maxi(topo, p.y)
	assert_gt(topo, topo_normal + 8, "serra sobre o hall")
	assert_lte(topo, GinasioMonumental.ALTURA_MAXIMA, "teto")
	assert_gt(_contar(_mapa, CASCATA) - _contar(_normal, CASCATA), 200, "quedas d'água novas")
	assert_gt(_contar(_mapa, CRISTAL_AMETISTA) + _contar(_mapa, CRISTAL_ROSA), 80, "cristais")
	var troncos := 0
	for p: Vector3i in _mapa:
		if _mapa[p] == GinasioMonumental.TRONCO and p.y >= 14:
			troncos += 1
	assert_gt(troncos, 20, "pinheiros nas serras")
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
		if absi(int(topos.get(k, -1)) - int(topos_n[k])) >= 3:
			dif += 1
	assert_gt(dif, 2000, "volumetria própria")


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


func test_percurso_m3_so_blocos() -> void:
	var p := PERCURSO
	## Sem as piscinas, plataformas e vermelho/branco do M0, e sem móveis (M3).
	assert_eq(_contar(_mapa, VERMELHO, p), 0, "sem plataformas do Normal")
	for a: Dictionary in _dados()["ambientes"]:
		if String(a["tipo"]) == "percurso":
			assert_false(a.has("moveis"), "sem plataformas móveis")
			assert_false(a.has("piscinas"), "sem piscinas")
	## Galerias de rocha com minérios, plataformas penduradas por correntes.
	assert_gt(_contar(_mapa, CARVAO, p) + _contar(_mapa, FERRITE, p), 60, "minérios nas galerias")
	assert_gt(_contar(_mapa, CORRENTE, p), 150, "correntes das plataformas")
	assert_gt(_contar(_mapa, CASCATA, p), 40, "cachoeiras do percurso")
	var tochas := _contar(_mapa, TOCHA)
	assert_lte(tochas, MAX_TOCHAS, "orçamento de luz")
	## Deck do Alpinista: pedra no pé dele e 2 livres em cima; baú no mirante.
	assert_true(_mapa.has(ALPINISTA), "deck sob o Alpinista")
	assert_false(_mapa.has(ALPINISTA + Vector3i(0, 1, 0)), "cabeça livre")
	assert_false(_mapa.has(ALPINISTA + Vector3i(0, 2, 0)), "cabeça livre")
	assert_true(_mapa.has(MIRANTE), "mirante sob o baú")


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
	## O Alpinista (deck a 6 do piso) é alcançado com o portão 1 aberto: os
	## socalcos de 2 em 2 só sobem pelas escadas.
	var so_portao_1 := PlantaGinasio.alcancaveis(LUGAR, ["intermediario_rock_mineira"])
	assert_true(_perto(so_portao_1, ALPINISTA), "Alpinista pela escalada")
	assert_true(_perto(so_portao_1, MIRANTE) == false, "mirante atrás do portão 2")
	assert_true(_perto(todos, MIRANTE), "baú do mirante alcançável")
	assert_false(_perto(fechado, MIRANTE), "baú do mirante atrás dos portões")
	var mais_alto := 0
	for q: Vector3i in todos:
		if PERCURSO.has_point(Vector2i(q.x, q.z)):
			mais_alto = maxi(mais_alto, q.y)
	assert_gte(mais_alto, 8, "deck e mirante")
	assert_ne(PlantaGinasio.lugar_da_enfermeira(LUGAR), Vector3i(-1, -1, -1))
	MundoTeste.definir("")


func _perto(alcance: Dictionary, alvo: Vector3i) -> bool:
	for dx in range(-2, 3):
		for dz in range(-2, 3):
			for dy in range(-1, 2):
				if alcance.has(alvo + Vector3i(dx, dy, dz)):
					return true
	return false


func test_normal_e_ginasio_da_jornada_intocados() -> void:
	assert_eq(FileAccess.get_sha256("res://data/campanha/ginasio_normal.json"), SHA_NORMAL)
	MundoTeste.definir("")
	assert_true(TemaGinasio.de(PlantaGinasio.config(LUGAR)).is_empty(), "Normal sem tema")
	## O ginásio pequeno da Pedra (o do mundo real hoje) não ganhou tema.
	var jornada: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/campanha/ginasio_rock.json")
	)
	assert_false(jornada.has("tema"), "ginasio_rock.json sem tema")
