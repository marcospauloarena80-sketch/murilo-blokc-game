extends GutTest
## F-026 (Consolidação 2): Ginásio Fantasma. O tema de data/campanha/temas/ghost.json
## e a cenografia core/campanha/temas/tema_ghost.gd fazem do monumental
## Fantasma (mesmo traçado e medidas do Normal) uma catedral gótica roxa e preta:
## pináculos de pedra com chama de ametista, janelas de vitral, cemitério na praça
## e nos pátios, emblema de fantasma e percurso M1 (lajes flutuantes presas por
## correntes sobre um mar de névoa; cair na névoa devolve à largada), em duas
## etapas. Montado no mundo de teste (MundoTeste); o mundo real, o save, o Ginásio
## Normal e o ginásio da jornada (ginasio_ghost.json) não mudam.

const TIPO: String = "ghost"
const LUGAR: String = "normal"
const CENOGRAFIA: String = "res://core/campanha/temas/tema_ghost.gd"
const MAX_TOCHAS: int = 11
const TOCHA: int = 9
const ESCURA: int = 33
const VERMELHO: int = 34
const BRANCO: int = 35
const PRETO: int = 36
const LANTERNA: int = 37
const LODO: int = 75
const ROSA: int = 80
const AMETISTA: int = 81
const ARDOSIA: int = 82
const NUVEM: int = 84
const TELHA_PRETA: int = 89
const SHA_NORMAL: String = "88686841fc0d68adab58cf94aa6dee01994b56ac3fef2cecd473b4a5c7f07d6a"
## Percurso do traçado (planta): x 2..67, z 96..147; divisória em x 34.
const PERCURSO := Rect2i(3, 97, 64, 50)
const CENTRO := Rect2i(81, 51, 36, 36)
## Deck da Tânia (nível 6 acima do piso) e baú do mirante.
const DECK := Vector3i(12, 8, 113)
const MIRANTE := Vector3i(57, 8, 111)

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
	assert_eq(String((tema["geradores"] as Dictionary).get("torre", "")), "agulha")
	assert_eq(String((tema["geradores"] as Dictionary).get("torre_monumental", "")), "agulha")
	assert_eq(TemaGinasio.caminho_cenografia(tema), CENOGRAFIA)
	assert_true(ResourceLoader.exists(CENOGRAFIA), "cenografia do tipo")
	assert_true(TemaGinasio.desenho_do_emblema(tema).is_valid(), "emblema por tipo")
	## O líder segue o que a jornada definiu: nome e modelo não mudam.
	var jornada: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/campanha/ginasio_ghost.json")
	)
	var lider := {}
	for npc: Dictionary in _dados()["npcs"]:
		if String(npc["id"]) == "ghost_lider":
			lider = npc
	assert_eq(String(lider.get("nome", "")), "Líder do Ginásio Fantasma")
	assert_false(jornada.has("tema"), "ginasio_ghost.json (jornada) sem tema")


func test_paleta_gotica_sem_vermelho_fora_do_centro() -> void:
	assert_gt(_contar(_mapa, TELHA_PRETA), 500, "telhados pretos")
	assert_gt(_contar(_mapa, AMETISTA), 1500, "vitrais, chamas e luzes roxas")
	assert_gt(_contar(_mapa, ARDOSIA), 3000, "ardósia")
	assert_gt(_contar(_mapa, NUVEM), 1500, "mar de névoa")
	assert_gt(_contar(_mapa, LANTERNA), 400, "lanternas acesas")
	assert_gt(_contar(_mapa, ROSA), 150, "cristal rosa dos fantasmas e dos emblemas")
	var fora := 0
	for p: Vector3i in _mapa:
		if (
			(_mapa[p] == VERMELHO or _mapa[p] == BRANCO)
			and not CENTRO.has_point(Vector2i(p.x, p.z))
		):
			fora += 1
	assert_eq(fora, 0, "vermelho/branco fora do Centro Pokémon")


func test_emblema_de_fantasma_na_fachada_e_na_arena() -> void:
	## Fachada: disco de raio 8 com aro, centro (59, 19) no plano z 10.
	var corpo := 0
	var fundo := 0
	var olhos := 0
	for x in range(51, 68):
		for y in range(11, 28):
			var id := int(_mapa.get(Vector3i(x, y, 10), 0))
			corpo += 1 if id == ROSA else 0
			fundo += 1 if id == LODO else 0
			olhos += 1 if id == PRETO and absi(x - 59) <= 3 and y in range(19, 24) else 0
	assert_gt(corpo, 50, "fantasma rosado na fachada")
	assert_gt(fundo, 30, "fundo roxo")
	assert_gt(olhos, 3, "olhos e boca escuros")
	assert_gt(_contar(_mapa, ROSA, Rect2i(82, 156, 19, 19)), 40, "fantasma no piso da arena")
	var cenografia: Script = load(CENOGRAFIA)
	assert_true(int(cenografia.call("cor_do_emblema", 0, 0, 8)) >= 0, "dentro do disco")
	assert_eq(int(cenografia.call("cor_do_emblema", 9, 9, 8)), -1, "fora do disco")
	## Só as cores do emblema: nenhuma outra em nenhum raio.
	var cores := [LODO, ROSA, PRETO, AMETISTA]
	for raio: int in [2, 3, 4, 6, 8, 9]:
		for u in range(-raio, raio + 1):
			for v in range(-raio, raio + 1):
				var cor := int(cenografia.call("cor_do_emblema", u, v, raio))
				assert_true(
					cor == -1 or cores.has(cor), "cor do emblema r%d (%d,%d)" % [raio, u, v]
				)


func test_volumetria_propria_pinaculos_torretas_e_contrafortes() -> void:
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
	## Sem folhagem verde: o cemitério tem só árvores secas e lápides.
	assert_eq(_contar(_mapa, 5, Rect2i(0, 0, 119, 50)), 0, "sem folhas")
	assert_gt(_contar(_mapa, ARDOSIA, Rect2i(2, 12, 31, 38), e + 1), 150, "lápides do pátio oeste")
	assert_gt(_contar(_mapa, ARDOSIA, Rect2i(86, 12, 31, 38), e + 1), 150, "lápides do pátio leste")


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
		assert_true(ids.has(NUVEM), "a névoa é perigo")
		assert_true(ids.has(AMETISTA) and ids.has(ROSA), "névoa roxa e almas também são perigo")
		assert_false(ids.has(ESCURA) or ids.has(PRETO) or ids.has(ARDOSIA), "lajes seguras")
		var l: Array = r["largada"]
		var rel := Vector2i(int(l[0]), int(l[1]))
		assert_true(GinasioMonumental.ret(a).has_point(rel), "largada dentro da etapa")
		## Largada segura: pisa pedra, nunca a névoa.
		var piso := int(_mapa.get(Vector3i(rel.x, int(_c["elevacao"]), rel.y), 0))
		assert_false(ids.has(piso), "largada em chão seguro")
		assert_true(GinasioFisico.retorno_do_percurso(_c, rel, NUVEM, 0).size() > 0, "M1 na névoa")
		assert_true(
			GinasioFisico.retorno_do_percurso(_c, rel, ESCURA, 0).is_empty(), "pedra é segura"
		)
	assert_eq(com_retorno, 2, "uma largada para cada etapa do percurso")
	var e := int(_c["elevacao"])
	## Mar de névoa: o piso do percurso é névoa (ou alma de cristal rosa) 1 abaixo do piso.
	var mar := 0
	for x in range(PERCURSO.position.x, PERCURSO.end.x):
		for z in range(PERCURSO.position.y, PERCURSO.end.y):
			var id := int(_mapa.get(Vector3i(x, e - 1, z), 0))
			if id == NUVEM or id == ROSA or id == AMETISTA:
				mar += 1
	assert_gt(mar, PERCURSO.size.x * PERCURSO.size.y / 2, "mar de névoa")
	assert_gt(_contar(_mapa, PRETO, PERCURSO), 300, "bordas das lajes")
	assert_gt(_contar(_mapa, AMETISTA, PERCURSO), 50, "pilares e luzes roxas")
	assert_gt(_contar(_mapa, LANTERNA, PERCURSO), 40, "lanternas penduradas")
	assert_lte(_contar(_mapa, TOCHA), MAX_TOCHAS, "orçamento de luz")
	## Deck de Hugo: pedra no pé dele e 2 livres em cima; baú sobre o mirante.
	assert_true(_mapa.has(DECK), "deck sob o Hugo")
	assert_false(_mapa.has(DECK + Vector3i(0, 1, 0)), "cabeça livre")
	assert_false(_mapa.has(DECK + Vector3i(0, 2, 0)), "cabeça livre")
	assert_true(_mapa.has(MIRANTE), "mirante sob o baú")


## Busca a pé (a do PlantaGinasio.alcancaveis) sem pisar em líquido tóxico nas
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


## false = é líquido tóxico (volta à largada, não segue daqui).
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


func test_caminho_sem_cair_ate_o_hugo_o_bau_e_a_arena() -> void:
	MundoTeste.definir(TIPO)
	var hugo := {}
	var lider := {}
	for n: Dictionary in _c["npcs"]:
		if String(n.get("arena", "")).ends_with("_hugo"):
			hugo = n
		elif String(n.get("arena", "")).begins_with("ginasio_"):
			lider = n
	var portoes: Array = PlantaGinasio.portoes(LUGAR)
	## Só o portão 1 aberto (Luna vencida): o Hugo fica no deck do alto.
	var so_1 := _alcance_sem_liquido([portoes[0]["abre"]])
	var ph: Array = hugo["pos"]
	assert_true(_perto(so_1, Vector3i(int(ph[0]), int(hugo["altura"]), int(ph[1]))), "Hugo")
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
	var vaos: Array = [[6, 102], [6, 103], [6, 109], [6, 110], [6, 116], [6, 117]]
	vaos.append_array([[37, 107], [37, 108], [37, 113], [37, 114], [37, 119], [37, 120]])
	vaos.append_array([[37, 125], [37, 126], [37, 131], [37, 132]])
	for vao: Array in vaos:
		assert_false(_mapa.has(Vector3i(vao[0], e, vao[1])), "vão %s" % [vao])
		var fundo := int(_mapa.get(Vector3i(vao[0], e - 1, vao[1]), 0))
		assert_true(fundo == NUVEM or fundo == ROSA or fundo == AMETISTA, "névoa no vão")


func test_normal_e_ginasio_da_jornada_intocados() -> void:
	assert_eq(FileAccess.get_sha256("res://data/campanha/ginasio_normal.json"), SHA_NORMAL)
	MundoTeste.definir("")
	assert_true(TemaGinasio.de(PlantaGinasio.config(LUGAR)).is_empty(), "Normal sem tema")
