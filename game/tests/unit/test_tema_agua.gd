extends GutTest
## F-022 (Consolidação 2): Ginásio Água. O tema de data/campanha/temas/water.json
## e a cenografia core/campanha/temas/tema_water.gd fazem do monumental de Água
## (mesmo traçado e medidas do Normal) um palácio azul e branco sobre a água:
## emblema de gota, torres de agulha, cascatas na fachada, laterais e fundos,
## praça com lagos, aquários nos salões e percurso M0 (plataformas sobre a água
## em palafitas e as jangadas do Normal). Montado no mundo de teste (MundoTeste,
## lugar do Normal); o mundo real, o save e o Ginásio Normal não mudam.

const TIPO: String = "water"
const LUGAR: String = "normal"
const CENOGRAFIA: String = "res://core/campanha/temas/tema_water.gd"
const AGUA: int = 16
const CASCATA: int = 43
const VERMELHO: int = 34
const TELAO: int = 69
const TELAO_CLARO: int = 70
const GELO: int = 14
const BRANCO: int = 35
const TABUAS_CLARAS: int = 112
const MADEIRA: int = 38
const TELHA_PRETA: int = 89
const VIDRO: int = 24
const CRISTAL_ROSA: int = 80
const CRISTAL_AMETISTA: int = 81
## Percurso do traçado (planta): x 2..67, z 96..147; divisória em x 34.
const PERCURSO := Rect2i(3, 97, 64, 50)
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


func test_tema_preenchido_e_valido() -> void:
	var tema := _tema()
	assert_eq(TemaGinasio.validar(tema), PackedStringArray())
	assert_false((tema.get("materiais", {}) as Dictionary).is_empty(), "materiais do tipo")
	assert_eq(int((tema["emblema"] as Dictionary).get("vermelho", 0)), TELAO)
	assert_eq(String((tema["geradores"] as Dictionary).get("torre", "")), "agulha")
	assert_eq(TemaGinasio.caminho_cenografia(tema), CENOGRAFIA)
	assert_true(ResourceLoader.exists(CENOGRAFIA), "cenografia do tipo")
	## Nomes do ginásio intactos (prancha: Marina; jogo: Lívia).
	var placas: Array = _dados()["placas"]
	assert_eq(String((placas[1] as Dictionary)["texto"]), "Líder: Lívia")


func test_paleta_azul_e_branca_sem_vermelho_fora_do_centro() -> void:
	assert_gt(_contar(_mapa, TELAO), 400, "azul profundo")
	assert_gt(_contar(_mapa, GELO), 800, "pisos e topos azul-claro")
	assert_gt(_contar(_mapa, TELHA_PRETA), 500, "telhados de ardósia")
	var fora := 0
	for p: Vector3i in _mapa:
		if _mapa[p] == VERMELHO and not CENTRO.has_point(Vector2i(p.x, p.z)):
			fora += 1
	assert_eq(fora, 0, "vermelho fora do Centro Pokémon")
	## O Centro Pokémon segue a regra do kit: vermelho e Poké Bola preservados.
	assert_gt(_contar(_mapa, VERMELHO, CENTRO), 100, "Centro preservado")


func test_emblema_de_gota_na_fachada_e_na_arena() -> void:
	## Fachada: disco de raio 8 com aro, centro (59, 19) no plano z 10.
	var azul := 0
	var branco := 0
	for x in range(51, 68):
		for y in range(11, 28):
			var id := int(_mapa.get(Vector3i(x, y, 10), 0))
			azul += 1 if id == TELAO else 0
			branco += 1 if id == TELAO_CLARO else 0
	assert_gt(azul, 60, "fundo azul na fachada")
	assert_gt(branco, 30, "gota clara na fachada")
	## A faixa do meio da Poké Bola (linha do centro inteira escura) sumiu.
	var faixa := 0
	for x in range(52, 67):
		if int(_mapa.get(Vector3i(x, 19, 10), 0)) == 36:
			faixa += 1
	assert_eq(faixa, 0, "sem a faixa da Poké Bola")
	assert_gt(_contar(_mapa, BRANCO, Rect2i(82, 156, 19, 19)), 30, "gota no piso da arena")


func test_cor_do_emblema_e_gota() -> void:
	var TemaAgua := preload("res://core/campanha/temas/tema_water.gd")
	## Ponta no alto, bojo embaixo: o centro e o bojo são brancos, o canto é azul.
	assert_eq(TemaAgua.cor_do_emblema(0, -1, 8), TELAO_CLARO, "bojo")
	assert_eq(TemaAgua.cor_do_emblema(0, 4, 8), TELAO_CLARO, "ponta")
	assert_eq(TemaAgua.cor_do_emblema(5, 5, 8), TELAO, "canto do disco")
	assert_eq(TemaAgua.cor_do_emblema(9, 0, 8), -1, "fora do disco")


func test_volumetria_propria_agulhas_e_cascatas() -> void:
	## Agulhas de ardósia sobre as torres monumentais (o Normal tem cúpula lisa).
	assert_gt(_contar(_mapa, TELHA_PRETA, Rect2i(26, 10, 7, 7), 28), 8, "agulha da torre")
	## Cascatas animadas (bloco 43): bem mais que as 2 cortinas do Normal.
	assert_gt(_contar(_mapa, CASCATA), _contar(_normal, CASCATA) + 400, "cascatas")
	## Praça com lagos: muito mais água que as duas piscinas do Normal.
	var praca := Rect2i(0, 0, 119, 10)
	assert_gt(_contar(_mapa, AGUA, praca), _contar(_normal, AGUA, praca) + 150, "lagos")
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


func test_aquarios_nos_saloes() -> void:
	## Aquário = vidro com água animada (cascata) e coral dentro, dentro do prédio.
	var coral := _contar(_mapa, CRISTAL_ROSA) + _contar(_mapa, CRISTAL_AMETISTA)
	var coral_n := _contar(_normal, CRISTAL_ROSA) + _contar(_normal, CRISTAL_AMETISTA)
	assert_gt(coral, coral_n + 40, "corais dos aquários")
	var hall := Rect2i(34, 10, 51, 42)
	assert_gt(_contar(_mapa, CASCATA, hall, 3), 60, "água dos aquários no hall")
	assert_gt(_contar(_mapa, VIDRO, hall, 3), _contar(_normal, VIDRO, hall, 3) + 60, "vidros")
	## Quatro tanques de cada lado da nave (água animada no meio, a 4 acima do piso).
	for z: int in [13, 19, 37, 43]:
		assert_eq(int(_mapa.get(Vector3i(36, 7, z + 2), 0)), CASCATA, "aquário esquerdo %d" % z)
	for z: int in [15, 21, 33, 39]:
		assert_eq(int(_mapa.get(Vector3i(80, 7, z + 2), 0)), CASCATA, "aquário direito %d" % z)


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


func test_percurso_m0_palafitas_e_jangadas() -> void:
	var dados := _dados()
	var normal: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/campanha/ginasio_normal.json")
	)
	var p_agua: Dictionary = {}
	var p_normal: Dictionary = {}
	for a: Dictionary in dados["ambientes"]:
		if a["tipo"] == "percurso":
			p_agua = a
	for a: Dictionary in normal["ambientes"]:
		if a["tipo"] == "percurso":
			p_normal = a
	## M0: as jangadas (moveis), as plataformas e as piscinas do Normal ficam.
	assert_eq(p_agua["moveis"], p_normal["moveis"], "jangadas do Normal")
	assert_eq(p_agua["plataformas"], p_normal["plataformas"], "plataformas do Normal")
	assert_eq(p_agua["piscinas"], p_normal["piscinas"], "piscinas do Normal")
	## Sem os pilares e topos vermelhos do Normal: palafitas de madeira, convés claro.
	assert_eq(_contar(_mapa, VERMELHO, PERCURSO), 0, "sem vermelho no percurso")
	assert_gt(_contar(_mapa, TABUAS_CLARAS, PERCURSO), 150, "conveses das palafitas")
	assert_gt(_contar(_mapa, MADEIRA, PERCURSO, 3), 60, "estacas")
	## Água por todo o piso: piscinas e o leito de cascata sob o vidro (o Normal só
	## tem água sob o vidro, que o jogo não desenha: aparece a terra).
	var agua := _contar(_mapa, AGUA, PERCURSO) + _contar(_mapa, CASCATA, PERCURSO)
	assert_gt(agua, _contar(_normal, AGUA, PERCURSO), "mais água")
	assert_gt(_contar(_mapa, CASCATA, PERCURSO, 1), 150, "leito d'água sob o vidro")
	assert_gt(_contar(_mapa, CASCATA, PERCURSO), 150, "jatos e cascatas do percurso")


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
	for a: Dictionary in c["ambientes"]:
		if a["tipo"] != "percurso":
			continue
		for pis: Array in a["piscinas"]:
			assert_eq(pis.size(), 5, "piscina com degrau raso de saída")
	assert_ne(PlantaGinasio.lugar_da_enfermeira(LUGAR), Vector3i(-1, -1, -1))
	MundoTeste.definir("")


func test_portal_com_peca_propria() -> void:
	## Portal do mundo de teste (pátio de reserva): cortinas d'água e tanque.
	var zona := MundoTeste.PORTAL.grow(3)
	assert_gt(_contar(_mapa, CASCATA, zona), 20, "cortinas d'água do portal")
	assert_gt(_contar(_mapa, AGUA, zona), 10, "tanque do portal")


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
