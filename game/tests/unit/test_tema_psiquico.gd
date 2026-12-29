extends GutTest
## F-032 (Consolidação 2): ginásio Psíquico. O tema data/campanha/temas/psychic.json
## e a cenografia core/campanha/temas/tema_psychic.gd fazem do monumental Psíquico
## (mesmo traçado e medidas do Normal) um ginásio próprio: santuário de pedra
## escura e cristal com emblema de espiral, torres de agulha com cristais, ilhas e
## cristais flutuantes, árvores magenta, cascatas de energia e o percurso M1
## (trilhas de cristal sobre o vazio roxo: pisou no vazio, volta à largada).
## Montado no mundo de teste (MundoTeste, lugar do Normal); o mundo real, o save e
## o Ginásio Normal não mudam.

const TIPO: String = "psychic"
const LUGAR: String = "normal"
const TEMA: String = "res://data/campanha/temas/psychic.json"
const MONUMENTAL: String = "res://data/campanha/monumentais/ginasio_psychic.json"
const CENOGRAFIA: String = "res://core/campanha/temas/tema_psychic.gd"
const SHA_NORMAL: String = "88686841fc0d68adab58cf94aa6dee01994b56ac3fef2cecd473b4a5c7f07d6a"
const MAX_TOCHAS: int = 11
const TOCHA: int = 9
const VAZIO: int = 75
const MARMORE: int = 77
const ROSA: int = 80
const AMETISTA: int = 81
const ARDOSIA: int = 82
const ESCURA: int = 33
const FAIXA: int = 46
const ENERGIA: int = 105
const TRONCO_RARO: int = 13
const ARMARIO: int = 40
const ARMARIO_EMBLEMA: int = 51
const VERMELHO: int = 34
const BRANCO: int = 35
## Percurso do traçado (planta): interior x 3..66, z 97..146; divisória em x 34.
const PERCURSO := Rect2i(3, 97, 64, 50)
## Pé do Vicente (plataforma da 1ª etapa) e do baú do percurso (planta).
const VICENTE := Vector3i(12, 8, 113)
const BAU := Vector3i(57, 8, 111)

var _mapa: Dictionary = {}
var _normal: Dictionary = {}
var _c: Dictionary = {}


func before_all() -> void:
	MundoTeste.definir("")
	_normal = _mapa_de(PlantaGinasio.blocos(LUGAR))
	MundoTeste.definir(TIPO)
	_c = PlantaGinasio.config(LUGAR)
	_mapa = _mapa_de(PlantaGinasio.blocos(LUGAR))


func after_all() -> void:
	MundoTeste.definir("")


func _mapa_de(lista: Array[Dictionary]) -> Dictionary:
	var m: Dictionary = {}
	for b: Dictionary in lista:
		m[b["pos"]] = int(b["id"])
	return m


func _json(caminho: String) -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	return d if d is Dictionary else {}


func _contar(m: Dictionary, id: int, r := Rect2i(), y0 := -1) -> int:
	var n := 0
	for p: Vector3i in m:
		if m[p] != id or p.y < y0:
			continue
		if r.has_area() and not r.has_point(Vector2i(p.x, p.z)):
			continue
		n += 1
	return n


func _ambiente(tipo: String) -> Dictionary:
	for a: Dictionary in _c["ambientes"]:
		if String(a["tipo"]) == tipo:
			return a
	return {}


func _tem_id(ids: Array, id: int) -> bool:
	for x: Variant in ids:
		if int(x) == id:
			return true
	return false


func test_tema_preenchido_e_valido() -> void:
	var t: Dictionary = _json(TEMA)["tema"]
	assert_eq(TemaGinasio.validar(t), PackedStringArray(), "tema válido")
	assert_gt((t["materiais"] as Dictionary).size(), 8, "materiais do tipo")
	assert_eq(int((t["emblema"] as Dictionary).get("branco", 0)), ROSA)
	assert_eq(int((t["emblema"] as Dictionary).get("aro", 0)), AMETISTA)
	assert_true((t["emblema"] as Dictionary).has("estandarte_grande"), "estandarte de espiral")
	assert_eq(String((t["geradores"] as Dictionary).get("torre_monumental", "")), "agulha")
	assert_eq(TemaGinasio.caminho_cenografia(t), CENOGRAFIA)
	assert_true(ResourceLoader.exists(CENOGRAFIA), "cenografia do tipo")


func test_monumental_gerado_traz_o_tema_e_o_m1() -> void:
	var g := _json(MONUMENTAL)
	var t: Dictionary = _json(TEMA)["tema"].duplicate(true)
	assert_eq(JSON.stringify(g["tema"]), JSON.stringify(t), "tema do arquivo no monumental")
	var com_retorno := 0
	for a: Dictionary in g["ambientes"]:
		if not a.has(GinasioFisico.CHAVE_RETORNO):
			continue
		com_retorno += 1
		var r: Dictionary = a[GinasioFisico.CHAVE_RETORNO]
		assert_true(_tem_id(r["perigo"], VAZIO), "o vazio é perigo")
	assert_eq(com_retorno, 2, "uma largada para cada etapa do percurso")
	var p := _ambiente("percurso")
	assert_false(
		p.has("moveis") and not (p["moveis"] as Array).is_empty(), "sem plataformas móveis"
	)
	assert_false(p.has("piscinas"), "sem piscinas")


func test_percurso_de_cristais_sobre_o_vazio() -> void:
	var e := int(_c["elevacao"])
	var vazio := 0
	var cristais := 0
	for p: Vector3i in _mapa:
		if p.y != e or not PERCURSO.has_point(Vector2i(p.x, p.z)):
			continue
		vazio += 1 if _mapa[p] == VAZIO else 0
		cristais += 1 if (_mapa[p] == AMETISTA or _mapa[p] == ROSA) else 0
	gut.p("F032_VAZIO=%d CRISTAIS=%d" % [vazio, cristais])
	assert_gt(vazio, 1200, "piso de vazio roxo")
	assert_gt(cristais, 300, "trilhas de cristal")
	assert_eq(_contar(_mapa, VERMELHO, PERCURSO), 0, "sem plataformas do Normal")
	assert_eq(_contar(_mapa, BRANCO, PERCURSO), 0, "sem plataformas do Normal")
	## O vazio só existe como piso do percurso: nenhum lodo pisável acima do piso.
	var pisavel := 0
	for p: Vector3i in _mapa:
		if (
			_mapa[p] == VAZIO
			and p.y > e
			and p.y <= e + 7
			and PERCURSO.has_point(Vector2i(p.x, p.z))
		):
			pisavel += 1 if not _mapa.has(p + Vector3i.UP) else 0
	assert_eq(pisavel, 0, "vazio só no piso")
	for amb: Dictionary in _c["ambientes"]:
		if not amb.has(GinasioFisico.CHAVE_RETORNO):
			continue
		var l: Array = amb[GinasioFisico.CHAVE_RETORNO]["largada"]
		var q := Vector3i(int(l[0]), e, int(l[1]))
		assert_true(_mapa.has(q), "largada tem chão")
		assert_ne(_mapa.get(q, VAZIO), VAZIO, "largada segura")
		var r := GinasioFisico.retorno_do_percurso(_c, Vector2i(q.x, q.z), VAZIO, 0)
		assert_false(r.is_empty(), "M1 no vazio")


func test_emblema_de_espiral_na_fachada_e_na_arena() -> void:
	var rosa := 0
	var fundo := 0
	for x in range(51, 68):
		for y in range(11, 28):
			var id := int(_mapa.get(Vector3i(x, y, 10), 0))
			rosa += 1 if id == ROSA else 0
			fundo += 1 if id == VAZIO else 0
	assert_gt(rosa, 25, "espiral rosa na fachada")
	assert_gt(fundo, 60, "fundo roxo na fachada")
	var faixa := 0
	for x in range(52, 67):
		if int(_mapa.get(Vector3i(x, 19, 10), 0)) == ROSA:
			faixa += 1
	assert_lt(faixa, 12, "sem a faixa da Poké Bola")
	assert_gt(_contar(_mapa, ROSA, Rect2i(82, 156, 19, 19)), 20, "espiral no piso da arena")


func test_cor_do_emblema_e_so_roxo_e_rosa() -> void:
	var ids := {}
	for raio: int in [2, 3, 5, 8]:
		for u in range(-raio, raio + 1):
			for v in range(-raio, raio + 1):
				var id: int = load(CENOGRAFIA).cor_do_emblema(u, v, raio)
				if Vector2(u, v).length() > raio + 0.5:
					assert_eq(id, -1, "fora do disco")
				else:
					ids[id] = true
	for id: int in ids:
		assert_true(id in [VAZIO, ROSA, ESCURA], "só as cores do emblema (id %d)" % id)
	assert_true(ids.has(ROSA) and ids.has(VAZIO), "espiral e fundo")


func test_paleta_roxa_sem_vermelho_fora_do_centro() -> void:
	assert_gt(_contar(_mapa, ARDOSIA), 3000, "ardósia")
	assert_gt(_contar(_mapa, 89), 200, "telhado preto")
	var centro := GinasioMonumental.ret(_ambiente("centro_pokemon"))
	var fora := 0
	var armarios := 0
	for p: Vector3i in _mapa:
		var id: int = _mapa[p]
		if centro.has_point(Vector2i(p.x, p.z)):
			continue
		if id == VERMELHO or id == BRANCO:
			fora += 1
		if id == ARMARIO or id == ARMARIO_EMBLEMA:
			armarios += 1
	assert_eq(fora, 0, "vermelho/branco fora do Centro Pokémon")
	assert_eq(armarios, 0, "sem armário vermelho: viram roxo")
	## Vestiário: armários e bancos roxos (lodo e mármore) no lugar dos vermelhos.
	var vest := GinasioMonumental.ret(_ambiente("vestiario"))
	assert_gt(_contar(_mapa, VAZIO, vest), 40, "armários roxos no vestiário")


func test_tochas_no_limite_da_web() -> void:
	var n := _contar(_mapa, TOCHA)
	assert_lte(n, MAX_TOCHAS, "no máximo %d tochas de luz real" % MAX_TOCHAS)
	assert_lte(n, _contar(_normal, TOCHA), "nenhuma tocha a mais que o Normal")


func test_normal_intocado() -> void:
	assert_eq(FileAccess.get_sha256(PlantaGinasio.PASTA % "normal"), SHA_NORMAL)
	assert_eq(_contar(_normal, VAZIO), 0, "nada do Psíquico no Normal")
	assert_eq(_contar(_normal, ENERGIA), 0, "nada do Psíquico no Normal")


func test_nao_e_troca_de_textura() -> void:
	var diferentes := 0
	for p: Vector3i in _mapa:
		if not _normal.has(p):
			diferentes += 1
	for p: Vector3i in _normal:
		if not _mapa.has(p):
			diferentes += 1
	gut.p("F032_VOLUME_DIFERENTE=%d" % diferentes)
	assert_gt(diferentes, 6000, "volumetria própria")
	assert_gt(_contar(_mapa, ENERGIA), 150, "cascatas de energia")
	## Cristais e ilhas flutuantes no céu (y 12 para cima), árvores de tronco raro.
	var no_ceu := 0
	for p: Vector3i in _mapa:
		if p.y >= 12 and (_mapa[p] == AMETISTA or _mapa[p] == ROSA):
			no_ceu += 1
	gut.p("F032_CRISTAIS_NO_CEU=%d" % no_ceu)
	assert_gt(no_ceu, 800, "cristais flutuantes")
	assert_gt(_contar(_mapa, TRONCO_RARO), 40, "árvores de tronco raro")
	assert_gt(_contar(_mapa, FAIXA), 600, "faixas luminosas")


func test_arena_e_arquibancadas_proprias() -> void:
	## Espigas de cristal nos assentos (as arquibancadas do Normal não têm) e cascatas
	## de energia na parede do fundo.
	var e := int(_c["elevacao"])
	var arena := GinasioMonumental.ret(_ambiente("arena_monumental"))
	var espigas := 0
	for p: Vector3i in _mapa:
		if not arena.has_point(Vector2i(p.x, p.z)) or p.y <= e + 1:
			continue
		if (p.x < 79 or p.x >= 103) and _mapa[p] == AMETISTA and not _normal.has(p):
			espigas += 1
	gut.p("F032_ESPIGAS_ARQUIBANCADA=%d" % espigas)
	assert_gt(espigas, 20, "cristais nas arquibancadas")
	assert_gt(_contar(_mapa, ENERGIA, arena), 60, "cascatas de energia na arena")


func test_saloes_com_piso_proprio() -> void:
	## Recepção, corredor e vestiário: xadrez de ardósia e tapete de cristal.
	var e := int(_c["elevacao"])
	for tipo: String in ["recepcao", "corredor", "vestiario"]:
		var r := GinasioMonumental.ret(_ambiente(tipo))
		var ardosia := 0
		for x in range(r.position.x, r.end.x):
			for z in range(r.position.y, r.end.y):
				ardosia += 1 if _mapa.get(Vector3i(x, e, z), 0) == ARDOSIA else 0
		assert_gt(ardosia, 40, "piso de ardósia em %s" % tipo)


func test_centro_pokemon_preservado() -> void:
	var centro := GinasioMonumental.ret(_ambiente("centro_pokemon"))
	var e := int(_c["elevacao"])
	var iguais := 0
	var total := 0
	for p: Vector3i in _normal:
		if p.y >= e and centro.has_point(Vector2i(p.x, p.z)):
			total += 1
			if _mapa.get(p, -1) == _normal[p]:
				iguais += 1
	assert_gt(total, 0)
	assert_true(iguais * 100 >= total * 95, "Centro Pokémon preservado (%d/%d)" % [iguais, total])


func test_plataformas_do_vicente_e_do_bau() -> void:
	assert_true(_mapa.has(VICENTE), "plataforma sob o Vicente")
	assert_ne(_mapa.get(VICENTE, VAZIO), VAZIO, "plataforma não é vazio")
	assert_false(_mapa.has(VICENTE + Vector3i(0, 1, 0)), "cabeça livre")
	assert_false(_mapa.has(VICENTE + Vector3i(0, 2, 0)), "cabeça livre")
	assert_true(_mapa.has(BAU), "plataforma sob o baú")
	assert_ne(_mapa.get(BAU, VAZIO), VAZIO, "plataforma não é vazio")
	assert_eq(_mapa.get(BAU + Vector3i(0, 1, 0), 0), 8, "baú no lugar")


func test_peca_propria_do_portal() -> void:
	## Duas agulhas de cristal nas torres da guarita e o anel de espiral sobre o arco.
	var cristal := 0
	for y in range(2, 30):
		for x: int in [7, 8, 9, 17, 18, 19]:
			var id := int(_mapa.get(Vector3i(x, y, 166), 0))
			cristal += 1 if (id == AMETISTA or id == ROSA) else 0
	assert_gt(cristal, 20, "agulhas de cristal do portal")
	var anel := 0
	for x in range(8, 19):
		for y in range(14, 34):
			var id := int(_mapa.get(Vector3i(x, y, 166), 0))
			anel += 1 if id == ROSA else 0
	assert_gt(anel, 10, "espiral sobre o arco do portal")


## Busca a pé (a do PlantaGinasio.alcancaveis) sem pisar em vazio
## dentro das zonas de retorno: o caminho da porta ao Vicente, ao baú e à arena
## existe só por cima das pontes luminosas.
func _alcance_sem_vazio(abertos: Array) -> Dictionary:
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


## false = é vazio (volta à largada, não segue daqui).
func _visitar(q: Vector3i, visitados: Dictionary, fila: Array[Vector3i]) -> bool:
	var perigo := GinasioFisico.retorno_do_percurso(
		_c, Vector2i(q.x, q.z), _mapa.get(q, 0), _mapa.get(q + Vector3i.UP, 0)
	)
	if not perigo.is_empty():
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


func test_caminho_sem_vazio_ate_vicente_o_bau_e_a_arena() -> void:
	var vicente: Dictionary = {}
	var lider: Dictionary = {}
	for n: Dictionary in _c["npcs"]:
		if String(n.get("arena", "")).ends_with("_vicente"):
			vicente = n
		elif String(n.get("arena", "")).begins_with("ginasio_"):
			lider = n
	## Só o portão do 1º treinador (Alice) aberto: o Vicente fica na plataforma, a 6 de altura.
	var fechado := _alcance_sem_vazio([PlantaGinasio.portoes(LUGAR)[0]["abre"]])
	var po: Array = vicente["pos"]
	assert_true(
		_perto(fechado, Vector3i(int(po[0]), int(vicente["altura"]), int(po[1]))), "Vicente"
	)
	## A 2ª etapa (além do portão 2) só vale depois da vitória sobre o Vicente.
	var etapa_2 := Rect2i(35, 97, 32, 50)
	var entrou := 0
	for q: Vector3i in fechado:
		entrou += 1 if etapa_2.has_point(Vector2i(q.x, q.z)) else 0
	assert_eq(entrou, 0, "2ª etapa fechada até a vitória sobre o Vicente")
	var abertos: Array = []
	for portao: Dictionary in PlantaGinasio.portoes(LUGAR):
		abertos.append(portao["abre"])
	var aberto := _alcance_sem_vazio(abertos)
	assert_true(_perto(aberto, BAU), "baú do percurso")
	var pd: Array = lider["pos"]
	assert_true(_perto(aberto, Vector3i(int(pd[0]), int(lider["altura"]), int(pd[1]))), "arena")
	for l: Vector3i in [Vector3i(8, 2, 99), Vector3i(37, 2, 102)]:
		assert_true(aberto.has(l), "largada alcançável %s" % l)


func test_sem_trilha_nao_ha_caminho_sem_pulo_no_vazio() -> void:
	## O percurso só tem passagem pelas pontes: com o vazio proibido a busca
	## não chega à 2ª etapa nem ao baú se a ponte leste da largada for cortada.
	var cortada := _mapa.duplicate()
	for x in range(18, 24):
		for z in range(100, 102):
			cortada[Vector3i(x, 2, z)] = VAZIO
	var antes := _mapa
	_mapa = cortada
	var abertos: Array = []
	for portao: Dictionary in PlantaGinasio.portoes(LUGAR):
		abertos.append(portao["abre"])
	var sem := _alcance_sem_vazio(abertos)
	_mapa = antes
	assert_false(_perto(sem, BAU), "ponte cortada: o baú fica longe")
