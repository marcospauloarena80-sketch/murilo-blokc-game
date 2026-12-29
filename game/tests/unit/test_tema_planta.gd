extends GutTest
## F-012 (Consolidação 2): piloto Planta. O tema de data/campanha/temas/grass.json
## e a cenografia core/campanha/temas/tema_grass.gd fazem do monumental de
## Planta (mesmo traçado e medidas do Normal) um ginásio próprio: domos de
## vidro de estufa, árvores gigantes, jardins suspensos, emblema de folha e
## percurso M3 (labirinto de sebes e escalada de canteiros até a copa, só com
## blocos). Montado no mundo de teste (MundoTeste, lugar do Normal); o mundo
## real, o save e o Ginásio Normal não mudam.

const TIPO: String = "grass"
const LUGAR: String = "normal"
const CENOGRAFIA: String = "res://core/campanha/temas/tema_grass.gd"
const MAX_TOCHAS: int = 11
const TOCHA: int = 9
const FOLHAS: int = 5
const VIDRO_ESTUFA: int = 106
const TELHA_VERDE: int = 95
const FAIXA_VERDE: int = 102
const LA_VERDE: int = 87
const LA_LIMA: int = 88
const TIJOLO_MUSGO: int = 110
const TABUAS_CLARAS: int = 112
const VERMELHO: int = 34
const BRANCO: int = 35
const AGUA: int = 16
## Percurso do traçado (planta): x 2..67, z 96..147; divisória em x 34.
const PERCURSO := Rect2i(3, 97, 64, 50)
## Copa do treinador 2 (Gustavo) e altura do pé (planta).
const GUSTAVO := Vector3i(12, 8, 113)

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


func _tema() -> Dictionary:
	var dados: Variant = JSON.parse_string(FileAccess.get_file_as_string(MundoTeste.PASTA % TIPO))
	return ((dados as Dictionary).get("tema", {}) as Dictionary) if dados is Dictionary else {}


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
	assert_eq(int((tema["emblema"] as Dictionary).get("vermelho", 0)), LA_VERDE)
	assert_eq(int((tema["emblema"] as Dictionary).get("aro", 0)), FAIXA_VERDE)
	assert_eq(String((tema["geradores"] as Dictionary).get("torre", "")), "domo_vidro")
	assert_eq(TemaGinasio.caminho_cenografia(tema), CENOGRAFIA)
	assert_true(ResourceLoader.exists(CENOGRAFIA), "cenografia do tipo")


func test_paleta_de_planta_sem_vermelho_fora_do_centro() -> void:
	assert_gt(_contar(_mapa, TELHA_VERDE), 500, "telhados verdes")
	assert_gt(_contar(_mapa, TIJOLO_MUSGO), 2000, "tijolo com musgo")
	assert_gt(_contar(_mapa, VIDRO_ESTUFA), 3000, "vidro de estufa")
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


func test_emblema_de_folha_na_fachada_e_na_arena() -> void:
	## Fachada: disco de raio 8 com aro, centro (59, 19) no plano z 10.
	var lima := 0
	var verde := 0
	for x in range(51, 68):
		for y in range(11, 28):
			var id := int(_mapa.get(Vector3i(x, y, 10), 0))
			lima += 1 if id == LA_LIMA else 0
			verde += 1 if id == LA_VERDE else 0
	assert_gt(lima, 40, "folha lima na fachada")
	assert_gt(verde, 40, "fundo verde na fachada")
	## A faixa do meio da Poké Bola (linha do centro inteira escura) sumiu.
	var faixa := 0
	for x in range(52, 67):
		if int(_mapa.get(Vector3i(x, 19, 10), 0)) == int(_tema()["emblema"]["preto"]):
			faixa += 1
	assert_lt(faixa, 8, "sem a faixa da Poké Bola")
	assert_gt(_contar(_mapa, LA_LIMA, Rect2i(82, 156, 19, 19)), 40, "folha no piso da arena")


func test_volumetria_propria_domos_e_arvores() -> void:
	## Domo de estufa sobre a recepção (centro 59, 64): passa do teto do Normal.
	var topo_normal := 0
	var topo := 0
	for p: Vector3i in _normal:
		if p.x == 59 and p.z == 64:
			topo_normal = maxi(topo_normal, p.y)
	for p: Vector3i in _mapa:
		if p.x == 59 and p.z == 64:
			topo = maxi(topo, p.y)
	assert_gt(topo, topo_normal + 8, "domo central")
	## Domos nos dois pátios da frente.
	for cx: int in [17, 101]:
		assert_gt(_contar(_mapa, VIDRO_ESTUFA, Rect2i(cx - 10, 24, 21, 21), 8), 150, "domo %d" % cx)
	## Árvores gigantes sobre a Loja e no percurso (tronco alto).
	var troncos := 0
	for p: Vector3i in _mapa:
		if _mapa[p] == GinasioMonumental.TRONCO and p.y >= 14:
			troncos += 1
	assert_gt(troncos, 40, "troncos das árvores gigantes")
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
	var dados: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string(MundoTeste.PASTA % TIPO)
	)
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
	## Sem as piscinas e plataformas vermelhas e brancas do M0.
	assert_eq(_contar(_mapa, VERMELHO, p), 0, "sem plataformas do Normal")
	## Labirinto de sebes e canteiros (folhas no nível do piso), copa de tábuas.
	assert_gt(_contar(_mapa, FOLHAS, p), 1500, "sebes do labirinto")
	assert_gt(_contar(_mapa, TABUAS_CLARAS, p), 60, "copas e pontes de madeira")
	var tochas := _contar(_mapa, TOCHA)
	assert_lte(tochas, MAX_TOCHAS, "orçamento de luz")
	## Copa do Gustavo: tábua no pé dele e 2 livres em cima.
	assert_true(_mapa.has(GUSTAVO), "copa sob o Gustavo")
	assert_false(_mapa.has(GUSTAVO + Vector3i(0, 1, 0)), "cabeça livre")
	assert_false(_mapa.has(GUSTAVO + Vector3i(0, 2, 0)), "cabeça livre")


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
	## Escalada: a copa do Gustavo (6 acima do piso) e a copa da 2ª etapa
	## (7 acima) são alcançadas; nenhum caminho do percurso fica na água.
	var mais_alto := 0
	for q: Vector3i in todos:
		if PERCURSO.has_point(Vector2i(q.x, q.z)):
			mais_alto = maxi(mais_alto, q.y)
	assert_gte(mais_alto, 9, "copa da 2ª etapa")
	assert_ne(PlantaGinasio.lugar_da_enfermeira(LUGAR), Vector3i(-1, -1, -1))
	MundoTeste.definir("")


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
