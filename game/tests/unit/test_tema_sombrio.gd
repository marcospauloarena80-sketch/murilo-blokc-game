extends GutTest
## F-027 (Consolidação 2): Ginásio Sombrio. O tema de data/campanha/temas/dark.json
## e a cenografia core/campanha/temas/tema_dark.gd fazem do monumental Sombrio
## (mesmo traçado e medidas do Normal) um castelo negro: basalto e telha preta,
## ameias e torretas com chama de ametista, cascatas de energia roxa na fachada,
## lanternas âmbar, emblema de lua crescente e percurso M1 (beirais de telha preta
## sobre torres no abismo de energia roxa; cair na energia devolve à largada), em
## duas etapas. Montado no mundo de teste (MundoTeste); o mundo real, o save, o
## Ginásio Normal e o ginásio da jornada (ginasio_dark.json) não mudam.

const TIPO: String = "dark"
const LUGAR: String = "normal"
const CENOGRAFIA: String = "res://core/campanha/temas/tema_dark.gd"
const MAX_TOCHAS: int = 11
const TOCHA: int = 9
const ESCURA: int = 33
const VERMELHO: int = 34
const BRANCO: int = 35
const PRETO: int = 36
const LANTERNA: int = 37
const BASALTO: int = 71
const LODO: int = 75
const MARMORE: int = 77
const AMETISTA: int = 81
const ARDOSIA: int = 82
const TELHA_PRETA: int = 89
const CASCATA_ENERGIA: int = 105
const SHA_NORMAL: String = "88686841fc0d68adab58cf94aa6dee01994b56ac3fef2cecd473b4a5c7f07d6a"
## Percurso do traçado (planta): x 2..67, z 96..147; divisória em x 34.
const PERCURSO := Rect2i(3, 97, 64, 50)
const CENTRO := Rect2i(81, 51, 36, 36)
## Deck da Paula (nível 6 acima do piso) e baú do mirante.
const DECK := Vector3i(12, 8, 113)
const MIRANTE := Vector3i(57, 8, 111)
## Energia roxa do abismo: pisar nela devolve à largada.
const ENERGIA: Array[int] = [CASCATA_ENERGIA, AMETISTA, LODO]

static var _mapa: Dictionary = {}
static var _normal: Dictionary = {}
static var _c: Dictionary = {}


func before_all() -> void:
	MundoTeste.definir(TIPO)
	_c = PlantaGinasio.config(LUGAR)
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


func _ambientes(tipo: String) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for a: Dictionary in _dados()["ambientes"]:
		if String(a["tipo"]) == tipo:
			lista.append(a)
	return lista


func test_tema_preenchido_e_valido() -> void:
	var tema := _tema()
	assert_eq(TemaGinasio.validar(tema), PackedStringArray())
	assert_false((tema.get("materiais", {}) as Dictionary).is_empty(), "materiais do tipo")
	assert_eq(int((tema["emblema"] as Dictionary).get("aro", 0)), AMETISTA)
	assert_eq(String((tema["geradores"] as Dictionary).get("torre", "")), "ameias")
	assert_eq(String((tema["geradores"] as Dictionary).get("torre_monumental", "")), "agulha")
	assert_eq(TemaGinasio.caminho_cenografia(tema), CENOGRAFIA)
	assert_true(ResourceLoader.exists(CENOGRAFIA), "cenografia do tipo")
	assert_true(TemaGinasio.desenho_do_emblema(tema).is_valid(), "emblema por tipo")
	## O líder segue o que a jornada definiu: nome e modelo não mudam.
	var jornada: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/campanha/ginasio_dark.json")
	)
	var lider := {}
	for npc: Dictionary in _dados()["npcs"]:
		if String(npc["id"]) == "dark_lider":
			lider = npc
	assert_eq(String(lider.get("nome", "")), "Líder do Ginásio Sombrio")
	assert_false(jornada.has("tema"), "ginasio_dark.json (jornada) sem tema")


func test_paleta_de_castelo_negro_sem_vermelho_fora_do_centro() -> void:
	assert_gt(_contar(_mapa, TELHA_PRETA), 800, "telhas e beirais pretos")
	assert_gt(_contar(_mapa, BASALTO), 3000, "basalto das paredes")
	assert_gt(_contar(_mapa, AMETISTA), 1500, "cristais, chamas e luzes roxas")
	assert_gt(_contar(_mapa, CASCATA_ENERGIA), 2000, "cascatas e abismo de energia")
	assert_gt(_contar(_mapa, LANTERNA), 400, "lanternas acesas")
	assert_gt(_contar(_mapa, MARMORE), 100, "luas dos emblemas")
	var fora := 0
	for p: Vector3i in _mapa:
		if (
			(_mapa[p] == VERMELHO or _mapa[p] == BRANCO)
			and not CENTRO.has_point(Vector2i(p.x, p.z))
		):
			fora += 1
	assert_eq(fora, 0, "vermelho/branco fora do Centro Pokémon")


func test_fachada_com_cascatas_de_energia() -> void:
	## As cascatas da fachada (embasamento) viram energia roxa animada.
	assert_gt(_contar(_mapa, CASCATA_ENERGIA, Rect2i(0, 0, 119, 60)), 150, "cascatas na fachada")
	assert_eq(_contar(_normal, CASCATA_ENERGIA), 0, "o Normal não tem")


func test_emblema_de_lua_crescente_na_fachada_e_na_arena() -> void:
	## Fachada: disco de raio 8 com aro, centro (59, 19) no plano z 10.
	var lua := 0
	var fundo := 0
	for x in range(51, 68):
		for y in range(11, 28):
			var id := int(_mapa.get(Vector3i(x, y, 10), 0))
			lua += 1 if id == MARMORE else 0
			fundo += 1 if id == PRETO else 0
	assert_gt(lua, 25, "lua crescente na fachada")
	assert_gt(fundo, 40, "fundo escuro do disco")
	assert_gt(_contar(_mapa, MARMORE, Rect2i(82, 156, 19, 19)), 20, "lua no piso da arena")
	var cenografia: Script = load(CENOGRAFIA)
	assert_true(int(cenografia.call("cor_do_emblema", 0, 0, 8)) >= 0, "dentro do disco")
	assert_eq(int(cenografia.call("cor_do_emblema", 9, 9, 8)), -1, "fora do disco")
	## Só as cores do emblema: nenhuma outra em nenhum raio; e a lua é assimétrica
	## (crescente, não disco cheio).
	var cores := [PRETO, MARMORE, LODO]
	for raio: int in [2, 3, 4, 6, 8, 9]:
		var luas := 0
		var esquerda := 0
		var direita := 0
		for u in range(-raio, raio + 1):
			for v in range(-raio, raio + 1):
				var cor := int(cenografia.call("cor_do_emblema", u, v, raio))
				assert_true(
					cor == -1 or cores.has(cor), "cor do emblema r%d (%d,%d)" % [raio, u, v]
				)
				if cor == MARMORE:
					luas += 1
					esquerda += 1 if u < 0 else 0
					direita += 1 if u > 0 else 0
		assert_gt(luas, raio, "lua r%d" % raio)
		assert_gt(esquerda, direita, "crescente aberta para a direita r%d" % raio)


func test_volumetria_propria_ameias_torretas_e_contrafortes() -> void:
	var topo_normal := 0
	var topo := 0
	for p: Vector3i in _normal:
		topo_normal = maxi(topo_normal, p.y)
	for p: Vector3i in _mapa:
		topo = maxi(topo, p.y)
	assert_lte(topo, GinasioMonumental.ALTURA_MAXIMA, "teto")
	assert_gte(topo, topo_normal, "não achata")
	var e := int(_c["elevacao"])
	assert_gt(_contar(_mapa, AMETISTA, Rect2i(0, 0, 119, 60), e + 10), 120, "chamas nos telhados")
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
	assert_gt(dif, 800, "volumetria própria")
	## Jardim sombrio nos pátios: obeliscos de cristal e postes com lanterna.
	assert_gt(
		_contar(_mapa, AMETISTA, Rect2i(2, 12, 31, 38), e + 1), 40, "obeliscos do pátio oeste"
	)
	assert_gt(
		_contar(_mapa, AMETISTA, Rect2i(86, 12, 31, 38), e + 1), 40, "obeliscos do pátio leste"
	)
	## Ameias: merlões nas bordas dos telhados (blocos pretos acima do telhado).
	assert_gt(_contar(_mapa, PRETO, Rect2i(0, 0, 119, 60), e + 10), 100, "ameias")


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
			if String(a["tipo"]) != "retorno_percurso":
				lista.append([a["tipo"], a["x"], a["z"]])
		return lista
	assert_eq(rets.call(dados), rets.call(normal), "mesmo traçado")


func test_m1_piso_de_retorno_em_duas_etapas() -> void:
	var com_retorno := 0
	for a: Dictionary in _dados()["ambientes"]:
		if String(a["tipo"]) == "percurso":
			assert_false(a.has("moveis"), "sem plataformas móveis")
			assert_false(a.has("piscinas"), "sem piscinas")
		if not a.has(GinasioFisico.CHAVE_RETORNO):
			continue
		com_retorno += 1
		var r: Dictionary = a[GinasioFisico.CHAVE_RETORNO]
		var ids: Array[int] = []
		for id: Variant in r["perigo"]:
			ids.append(int(id))
		assert_true(ids.has(CASCATA_ENERGIA), "a cascata de energia é perigo")
		assert_true(ids.has(AMETISTA) and ids.has(LODO), "cristal e lodo roxos também")
		assert_false(ids.has(ESCURA) or ids.has(PRETO) or ids.has(TELHA_PRETA), "beirais seguros")
		var l: Array = r["largada"]
		var rel := Vector2i(int(l[0]), int(l[1]))
		assert_true(GinasioMonumental.ret(a).has_point(rel), "largada dentro da etapa")
		## Largada segura: pisa pedra, nunca a energia.
		var piso := int(_mapa.get(Vector3i(rel.x, int(_c["elevacao"]), rel.y), 0))
		assert_false(ids.has(piso), "largada em chão seguro")
		assert_true(
			GinasioFisico.retorno_do_percurso(_c, rel, CASCATA_ENERGIA, 0).size() > 0,
			"M1 na energia"
		)
		assert_true(
			GinasioFisico.retorno_do_percurso(_c, rel, TELHA_PRETA, 0).is_empty(), "telha é segura"
		)
	assert_eq(com_retorno, 2, "uma largada para cada etapa do percurso")
	var e := int(_c["elevacao"])
	## Abismo: o piso do percurso é energia roxa 1 abaixo do piso do prédio.
	var mar := 0
	for x in range(PERCURSO.position.x, PERCURSO.end.x):
		for z in range(PERCURSO.position.y, PERCURSO.end.y):
			if ENERGIA.has(int(_mapa.get(Vector3i(x, e - 1, z), 0))):
				mar += 1
	assert_gt(mar, PERCURSO.size.x * PERCURSO.size.y / 2, "abismo de energia")
	assert_gt(_contar(_mapa, TELHA_PRETA, PERCURSO), 400, "beirais de telha preta")
	assert_gt(_contar(_mapa, CASCATA_ENERGIA, PERCURSO, e), 200, "cascatas nas paredes")
	assert_gt(_contar(_mapa, LANTERNA, PERCURSO), 40, "lanternas penduradas")
	assert_lte(_contar(_mapa, TOCHA), MAX_TOCHAS, "orçamento de luz")
	## Deck da Paula: pedra no pé dela e 2 livres em cima; baú sobre o mirante.
	assert_true(_mapa.has(DECK), "deck sob a Paula")
	assert_false(_mapa.has(DECK + Vector3i(0, 1, 0)), "cabeça livre")
	assert_false(_mapa.has(DECK + Vector3i(0, 2, 0)), "cabeça livre")
	assert_true(_mapa.has(MIRANTE), "mirante sob o baú")


## Busca a pé (a do PlantaGinasio.alcancaveis) sem pisar na energia roxa nas
## zonas de retorno: o caminho existe só pelas passarelas, escadas e pulos de vão.
func _alcance_sem_liquido(abertos: Array) -> Dictionary:
	var g := PlantaGinasio._grade(LUGAR, abertos)
	var porta: Array = _c["porta"]
	var inicio := Vector3i(int(porta[0]), 0, 0)
	var t := PlantaGinasio.tamanho(LUGAR)
	var visitados := {inicio: true}
	var fila: Array[Vector3i] = [inicio]
	var i := 0
	while i < fila.size():
		var p: Vector3i = fila[i]
		i += 1
		for dd: Vector2i in PlantaGinasio.DIRECOES:
			var nx := p.x + dd.x
			var nz := p.z + dd.y
			if nx < 0 or nz < 0 or nx >= t.x or nz >= t.y:
				continue
			var pisou := -1
			for ns in range(p.y + 1, -1, -1):
				if ns == p.y + 1 and g.bloqueia(p.x, p.y + 3, p.z):
					continue
				if ns < p.y - 1 and g.bloqueia(nx, ns + 3, nz):
					break
				if g.da_pra_ficar(nx, ns, nz):
					if _visitar(Vector3i(nx, ns, nz), visitados, fila):
						pisou = ns
					break
			if pisou >= p.y:
				continue
			for q: Vector3i in PlantaGinasio.pulos(g, p, dd, t):
				_visitar(q, visitados, fila)
	return visitados


## false = é energia roxa (volta à largada, não segue daqui).
func _visitar(q: Vector3i, visitados: Dictionary, fila: Array[Vector3i]) -> bool:
	var r := GinasioFisico.retorno_do_percurso(
		_c, Vector2i(q.x, q.z), _mapa.get(q, 0), _mapa.get(q + Vector3i.UP, 0)
	)
	if not r.is_empty():
		return false
	if not visitados.has(q):
		visitados[q] = true
		fila.append(q)
	return true


func _perto(alcance: Dictionary, alvo: Vector3i) -> bool:
	for q: Vector3i in alcance:
		if absi(q.x - alvo.x) + absi(q.z - alvo.z) <= 2 and absi(q.y - alvo.y) <= 1:
			return true
	return false


func test_caminho_sem_cair_ate_a_paula_o_bau_e_a_arena() -> void:
	MundoTeste.definir(TIPO)
	var paula := {}
	var lider := {}
	for n: Dictionary in _c["npcs"]:
		if String(n.get("arena", "")).ends_with("_paula"):
			paula = n
		elif String(n.get("arena", "")).begins_with("ginasio_"):
			lider = n
	var portoes: Array = PlantaGinasio.portoes(LUGAR)
	## Só o portão 1 aberto (Raul vencido): a Paula fica no deck do alto.
	var so_1 := _alcance_sem_liquido([portoes[0]["abre"]])
	var pp: Array = paula["pos"]
	assert_true(_perto(so_1, Vector3i(int(pp[0]), int(paula["altura"]), int(pp[1]))), "Paula")
	assert_false(_perto(so_1, MIRANTE), "mirante atrás do portão 2")
	var abertos: Array = []
	for portao: Dictionary in portoes:
		abertos.append(portao["abre"])
	var todos := _alcance_sem_liquido(abertos)
	assert_true(_perto(todos, MIRANTE), "baú do mirante alcançável")
	var pl: Array = lider["pos"]
	assert_true(_perto(todos, Vector3i(int(pl[0]), int(lider["altura"]), int(pl[1]))), "arena")
	assert_ne(PlantaGinasio.lugar_da_enfermeira(LUGAR), Vector3i(-1, -1, -1))
	MundoTeste.definir("")


func test_percurso_exige_pular_os_vaos() -> void:
	## Cada vão do percurso (2 blocos) corta o caminho: sem pulo não há travessia.
	var e := int(_c["elevacao"])
	var vaos: Array = [[5, 109], [5, 110], [5, 117], [5, 118], [5, 125], [5, 126], [5, 133]]
	vaos.append_array([[5, 134], [38, 113], [38, 114], [38, 133], [38, 134]])
	for vao: Array in vaos:
		assert_false(_mapa.has(Vector3i(vao[0], e, vao[1])), "vão %s" % [vao])
		var fundo := int(_mapa.get(Vector3i(vao[0], e - 1, vao[1]), 0))
		assert_true(ENERGIA.has(fundo), "energia no vão")


func test_normal_e_ginasio_da_jornada_intocados() -> void:
	assert_eq(FileAccess.get_sha256("res://data/campanha/ginasio_normal.json"), SHA_NORMAL)
	MundoTeste.definir("")
	assert_true(TemaGinasio.de(PlantaGinasio.config(LUGAR)).is_empty(), "Normal sem tema")
