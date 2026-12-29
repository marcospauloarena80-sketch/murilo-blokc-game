extends GutTest
## F-030 (Consolidação 2): ginásio Dragão. O tema data/campanha/temas/dragon.json e a
## cenografia core/campanha/temas/tema_dragon.gd fazem do monumental de Dragão (mesmo
## traçado e medidas do Normal) um ginásio próprio: pagodes vermelhos, emblema de
## dragão, estátuas de dragão, torii, cascatas turquesa e o percurso M1+M2 (pontes,
## pavilhões e telhados sobre um rio: caiu, volta à largada; três barcos-lanterna
## verticais, M2, levam à plataforma da Renata e aos telhados da 2ª etapa). Montado
## no mundo de teste (MundoTeste, lugar do Normal); o mundo real, o save e o
## Ginásio Normal não mudam.

const TIPO: String = "dragon"
const LUGAR: String = "normal"
const TEMA: String = "res://data/campanha/temas/dragon.json"
const MONUMENTAL: String = "res://data/campanha/monumentais/ginasio_dragon.json"
const CENOGRAFIA: String = "res://core/campanha/temas/tema_dragon.gd"
const SHA_NORMAL: String = "88686841fc0d68adab58cf94aa6dee01994b56ac3fef2cecd473b4a5c7f07d6a"
const MAX_TOCHAS: int = 11
const TOCHA: int = 9
const AGUA: int = 16
const VERMELHO: int = 34
const BRANCO: int = 35
const PRETO: int = 36
const CASCATA: int = 43
const TELHA: int = 45
const MARMORE: int = 77
const TABUA_CLARA: int = 112
const TIJOLO: int = 31
## Percurso do traçado (planta): interior x 3..66, z 97..146; divisória em x 34.
const PERCURSO := Rect2i(3, 97, 64, 50)
## Pé da Renata (plataforma do B1) e do baú do percurso (planta).
const RENATA := Vector3i(12, 8, 113)
const BAU := Vector3i(57, 8, 111)
## Barcos: [saída de baixo (piso ao lado do poço), célula na plataforma alta].
const LIGACOES: Array = [
	[Vector3i(14, 2, 122), Vector3i(12, 8, 119)],
	[Vector3i(46, 2, 139), Vector3i(50, 8, 139)],
	[Vector3i(60, 2, 137), Vector3i(58, 8, 139)],
]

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
	assert_gt((t["materiais"] as Dictionary).size(), 5, "materiais do tipo")
	var emb: Dictionary = t["emblema"]
	assert_eq(int(emb.get("vermelho", 0)), VERMELHO)
	assert_eq(int(emb.get("branco", 0)), MARMORE)
	assert_eq(int(emb.get("aro", 0)), CASCATA)
	assert_true(emb.has("estandarte_grande"), "estandarte de dragão")
	assert_eq(String((t["geradores"] as Dictionary).get("torre", "")), "pagode")
	assert_eq(TemaGinasio.caminho_cenografia(t), CENOGRAFIA)
	assert_true(ResourceLoader.exists(CENOGRAFIA), "cenografia do tipo")


func test_monumental_gerado_traz_o_tema_m1_e_m2() -> void:
	var g := _json(MONUMENTAL)
	var t: Dictionary = _json(TEMA)["tema"].duplicate(true)
	assert_eq(JSON.stringify(g["tema"]), JSON.stringify(t), "tema do arquivo no monumental")
	var com_retorno := 0
	for a: Dictionary in g["ambientes"]:
		if not a.has(GinasioFisico.CHAVE_RETORNO):
			continue
		com_retorno += 1
		var r: Dictionary = a[GinasioFisico.CHAVE_RETORNO]
		assert_true(_tem_id(r["perigo"], AGUA), "a água do rio é perigo")
	assert_eq(com_retorno, 2, "uma largada para cada etapa do percurso")
	var p := _ambiente("percurso")
	assert_false(p.has("piscinas"), "sem piscinas do Normal")
	var moveis: Array = p.get("moveis", [])
	assert_eq(moveis.size(), 3, "três barcos-lanterna")
	for mv: Dictionary in moveis:
		assert_true(mv.has("altura_ate"), "M2: plataforma vertical")
		assert_eq(mv["de"], mv["ate"], "sobe e desce no mesmo lugar")
		assert_eq(int(mv["altura"]), 0, "de baixo: ao nível do piso")
		assert_eq(int(mv["altura_ate"]), 6, "até o nível das plataformas altas")


func test_emblema_de_dragao_desenho() -> void:
	var tema: GDScript = load(CENOGRAFIA)
	for raio: int in [2, 3, 4, 6, 8, 9]:
		var dragao := 0
		var fundo := 0
		var olho := 0
		for u in range(-raio, raio + 1):
			for v in range(-raio, raio + 1):
				var cor: int = tema.call("cor_do_dragao", u, v, raio)
				if Vector2(u, v).length() > raio + 0.5:
					assert_eq(cor, -1, "fora do disco")
					continue
				dragao += 1 if cor == CASCATA else 0
				fundo += 1 if cor == PRETO else 0
				olho += 1 if cor == VERMELHO else 0
		assert_gt(dragao, raio * 2, "dragão aceso no raio %d" % raio)
		assert_gt(fundo, raio, "fundo escuro no raio %d" % raio)
		assert_gte(olho, 1, "olho no raio %d" % raio)


func test_percurso_de_rio_pontes_e_pocos() -> void:
	var e := int(_c["elevacao"])
	var agua := 0
	var tabuas := 0
	for p: Vector3i in _mapa:
		if not PERCURSO.has_point(Vector2i(p.x, p.z)):
			continue
		if p.y == e:
			agua += 1 if _mapa[p] == AGUA else 0
		tabuas += 1 if _mapa[p] == TABUA_CLARA else 0
	gut.p("F030_AGUA=%d TABUAS=%d" % [agua, tabuas])
	assert_gt(agua, 1500, "rio sob as pontes")
	assert_gt(tabuas, 40, "pontes de tábua")
	for amb: Dictionary in _c["ambientes"]:
		if not amb.has(GinasioFisico.CHAVE_RETORNO):
			continue
		var l: Array = amb[GinasioFisico.CHAVE_RETORNO]["largada"]
		var q := Vector3i(int(l[0]), e, int(l[1]))
		assert_true(_mapa.has(q), "largada tem chão")
		assert_ne(_mapa.get(q, AGUA), AGUA, "largada segura")
		var r := GinasioFisico.retorno_do_percurso(_c, Vector2i(q.x, q.z), AGUA, 0)
		assert_false(r.is_empty(), "M1 na água")


func test_pocos_dos_barcos_livres_e_com_saidas() -> void:
	var e := int(_c["elevacao"])
	var moveis: Array = _ambiente("percurso")["moveis"]
	for i in range(moveis.size()):
		var mv: Dictionary = moveis[i]
		var x0 := int((mv["de"] as Array)[0])
		var z0 := int((mv["de"] as Array)[1])
		for x in range(x0, x0 + 3):
			for z in range(z0, z0 + 3):
				## Sem piso no nível do chão e água um bloco abaixo: quem entra com a
				## plataforma fora do lugar cai e volta à largada, nunca fica preso.
				assert_false(_mapa.has(Vector3i(x, e, z)), "poço sem piso %d,%d" % [x, z])
				assert_eq(_mapa.get(Vector3i(x, e - 1, z), 0), AGUA, "água no fundo do poço")
				for y in range(e + 1, e + 10):
					assert_false(_mapa.has(Vector3i(x, y, z)), "poço livre %d,%d,%d" % [x, y, z])
		## Saída de baixo (ponte no piso) e de cima (plataforma a 6 do piso).
		var baixo: Vector3i = LIGACOES[i][0]
		var alto: Vector3i = LIGACOES[i][1]
		assert_true(_mapa.has(baixo), "saída de baixo %s" % baixo)
		assert_ne(_mapa.get(baixo, AGUA), AGUA, "saída de baixo seca")
		assert_true(_mapa.has(alto), "saída de cima %s" % alto)
		assert_false(_mapa.has(alto + Vector3i.UP), "cabeça livre na saída de cima")
		## Sob a plataforma alta é rio: não há atalho a pé por baixo dela.
		assert_eq(_mapa.get(Vector3i(alto.x, e, alto.z), AGUA), AGUA, "rio sob a plataforma")


func test_emblema_de_dragao_na_fachada_e_na_arena() -> void:
	var dragao := 0
	var preto := 0
	var olho := 0
	for x in range(51, 68):
		for y in range(11, 28):
			var id := int(_mapa.get(Vector3i(x, y, 10), 0))
			dragao += 1 if id == CASCATA else 0
			preto += 1 if id == PRETO else 0
			olho += 1 if id == VERMELHO else 0
	assert_gt(dragao, 40, "dragão turquesa na fachada")
	assert_gt(preto, 60, "fundo escuro na fachada")
	assert_gt(olho, 0, "olho vermelho na fachada")
	var faixa := 0
	for x in range(52, 67):
		if int(_mapa.get(Vector3i(x, 19, 10), 0)) == MARMORE:
			faixa += 1
	assert_lt(faixa, 8, "sem a faixa branca da Poké Bola")
	assert_gt(_contar(_mapa, CASCATA, Rect2i(82, 156, 19, 19), 2), 20, "dragão no piso da arena")


func test_paleta_vermelho_laca_sem_branco_nem_tijolo_fora_do_centro() -> void:
	assert_gt(_contar(_mapa, VERMELHO), 8000, "laca vermelha")
	assert_gt(_contar(_mapa, TELHA), 2000, "telhados de pagode")
	assert_gt(_contar(_mapa, 95), 100, "telhas verdes (turquesa) nos pagodes")
	var centro := GinasioMonumental.ret(_ambiente("centro_pokemon"))
	var fora := 0
	for p: Vector3i in _mapa:
		if (_mapa[p] == BRANCO or _mapa[p] == TIJOLO) and not centro.has_point(Vector2i(p.x, p.z)):
			fora += 1
	assert_eq(fora, 0, "branco e tijolo do Normal fora do Centro Pokémon")


func test_tochas_no_limite_da_web() -> void:
	var n := _contar(_mapa, TOCHA)
	assert_lte(n, MAX_TOCHAS, "no máximo %d tochas de luz real" % MAX_TOCHAS)
	assert_lte(n, _contar(_normal, TOCHA), "nenhuma tocha a mais que o Normal")


func test_normal_intocado() -> void:
	assert_eq(FileAccess.get_sha256(PlantaGinasio.PASTA % "normal"), SHA_NORMAL)
	assert_eq(_contar(_normal, CASCATA, Rect2i(82, 156, 19, 19), 2), 0, "nada do Dragão no Normal")


func test_nao_e_troca_de_textura() -> void:
	var diferentes := 0
	for p: Vector3i in _mapa:
		if not _normal.has(p):
			diferentes += 1
	for p: Vector3i in _normal:
		if not _mapa.has(p):
			diferentes += 1
	gut.p("F030_VOLUME_DIFERENTE=%d" % diferentes)
	assert_gt(diferentes, 6000, "volumetria própria")
	assert_gt(_contar(_mapa, CASCATA), 1500, "cascatas e dragões turquesa")
	## Torii na praça (plano z = 5): pilares vermelhos e travessa escura em y = 8.
	var pilares := 0
	for y in range(3, 9):
		pilares += 1 if _mapa.get(Vector3i(53, y, 5), 0) == VERMELHO else 0
		pilares += 1 if _mapa.get(Vector3i(65, y, 5), 0) == VERMELHO else 0
	assert_gte(pilares, 10, "pilares do torii")
	var viga := 0
	for x in range(49, 70):
		viga += 1 if _mapa.get(Vector3i(x, 9, 5), 0) == PRETO else 0
	assert_gte(viga, 14, "travessa do torii")
	## Estátuas de dragão nos pátios (14 e 104, z 36): mandíbula e juba turquesa.
	for x: int in [14, 104]:
		assert_gt(_contar(_mapa, CASCATA, Rect2i(x - 4, 36, 9, 8), 9), 4, "juba da estátua %d" % x)
		assert_gt(
			_contar(_mapa, MARMORE, Rect2i(x - 4, 36, 9, 8), 6), 3, "presas da estátua %d" % x
		)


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


func test_plataformas_da_renata_e_do_bau() -> void:
	## Renata: piso no pé e cabeça livre; baú no piso do mirante da 2ª etapa.
	assert_true(_mapa.get(RENATA, 0) in [MARMORE, 82], "plataforma sob a Renata")
	assert_false(_mapa.has(RENATA + Vector3i(0, 1, 0)), "cabeça livre")
	assert_false(_mapa.has(RENATA + Vector3i(0, 2, 0)), "cabeça livre")
	assert_true(_mapa.get(BAU, 0) in [MARMORE, 82], "plataforma sob o baú")
	assert_eq(_mapa.get(BAU + Vector3i(0, 1, 0), 0), 8, "baú no lugar")
	## Guarda-corpo nas bordas das plataformas altas (cerca em y = e + 7).
	assert_gt(_contar(_mapa, 30, Rect2i(9, 108, 8, 12), 9), 15, "cerca na plataforma da Renata")
	assert_gt(_contar(_mapa, 30, Rect2i(54, 105, 5, 9), 9), 8, "cerca no mirante")
	## Telhado de pagode sobre o mirante e sobre os pavilhões.
	assert_gt(_contar(_mapa, TELHA, Rect2i(53, 104, 7, 11), 12), 20, "pagode do mirante")


func test_peca_propria_do_portal() -> void:
	## Pilares vermelhos coroados dos dois lados da guarita e o emblema do dragão.
	var laca := 0
	for y in range(2, 20):
		laca += 1 if _mapa.get(Vector3i(4, y, 163), 0) == VERMELHO else 0
		laca += 1 if _mapa.get(Vector3i(22, y, 163), 0) == VERMELHO else 0
	assert_gte(laca, 16, "pilares do portal")
	assert_gt(_contar(_mapa, CASCATA, Rect2i(6, 160, 17, 6), 22), 30, "dragão sobre o pórtico")


## Busca a pé (a do PlantaGinasio.alcancaveis) sem cair na água dentro das zonas
## de retorno. Com "elevadores", cada poço liga a saída de baixo à de cima (M2: o
## elevador leva quem espera nele; aqui só se confere que as duas saídas existem
## e se tocam com a plataforma).
func _alcance_sem_agua(abertos: Array, elevadores: bool) -> Dictionary:
	var g := PlantaGinasio._grade(LUGAR, abertos)
	var porta: Array = _c["porta"]
	var inicio := Vector3i(int(porta[0]), 0, 0)
	var t := PlantaGinasio.tamanho(LUGAR)
	var visitados := {inicio: true}
	var fila: Array[Vector3i] = [inicio]
	var i := 0
	var mudou := true
	while mudou:
		mudou = false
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
		if not elevadores:
			break
		for lig: Array in LIGACOES:
			var baixo: Vector3i = lig[0]
			var alto: Vector3i = lig[1]
			if visitados.has(baixo) and not visitados.has(alto):
				_visitar(alto, visitados, fila)
				mudou = true
			elif visitados.has(alto) and not visitados.has(baixo):
				_visitar(baixo, visitados, fila)
				mudou = true
	return visitados


## false = é água (volta à largada, não segue daqui).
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


func _todos_os_portoes() -> Array:
	var abertos: Array = []
	for portao: Dictionary in PlantaGinasio.portoes(LUGAR):
		abertos.append(portao["abre"])
	return abertos


func _npc(prefixo: String, sufixo: String) -> Dictionary:
	for n: Dictionary in _c["npcs"]:
		var arena := String(n.get("arena", ""))
		if arena.begins_with(prefixo) and arena.ends_with(sufixo):
			return n
	return {}


func test_caminho_ate_renata_o_bau_e_a_arena_com_barcos() -> void:
	var renata := _npc("intermediario_", "_renata")
	var lider := _npc("ginasio_", "")
	## Só o portão do 1º treinador (Tomás) aberto: a Renata fica na plataforma do B1.
	var fechado := _alcance_sem_agua([PlantaGinasio.portoes(LUGAR)[0]["abre"]], true)
	var po: Array = renata["pos"]
	assert_true(_perto(fechado, Vector3i(int(po[0]), int(renata["altura"]), int(po[1]))), "Renata")
	## A 2ª etapa (além do portão 2) só vale depois da vitória sobre a Renata.
	var etapa_2 := Rect2i(35, 97, 32, 50)
	var entrou := 0
	for q: Vector3i in fechado:
		entrou += 1 if etapa_2.has_point(Vector2i(q.x, q.z)) else 0
	assert_eq(entrou, 0, "2ª etapa fechada até a vitória sobre a Renata")
	var aberto := _alcance_sem_agua(_todos_os_portoes(), true)
	assert_true(_perto(aberto, BAU), "baú do percurso")
	assert_true(_perto(aberto, Vector3i(64, 2, 113)), "pátio do portão 3")
	assert_true(_perto(aberto, Vector3i(31, 2, 102)), "pátio do portão 2")
	var pd: Array = lider["pos"]
	assert_true(_perto(aberto, Vector3i(int(pd[0]), int(lider["altura"]), int(pd[1]))), "arena")
	for l: Vector3i in [Vector3i(8, 2, 99), Vector3i(37, 2, 102)]:
		assert_true(aberto.has(l), "largada alcançável %s" % l)
	## Os telhados só se atravessam pelos dois barcos (B2 sobe, B3 desce).
	assert_true(aberto.has(Vector3i(55, 8, 139)), "telhado alcançável")


func test_sem_barcos_nao_ha_caminho() -> void:
	## M2 é obrigatório: sem os barcos a Renata e o portão 3 ficam fora do alcance a
	## pé (a escada do mirante do baú é a única subida, e não leva ao portão).
	var renata := _npc("intermediario_", "_renata")
	var sem := _alcance_sem_agua(_todos_os_portoes(), false)
	var po: Array = renata["pos"]
	assert_false(_perto(sem, Vector3i(int(po[0]), int(renata["altura"]), int(po[1]))), "Renata")
	assert_false(_perto(sem, Vector3i(64, 2, 113)), "pátio do portão 3")
	assert_true(_perto(sem, BAU), "o mirante do baú tem escada, sem barco")


func test_vaos_obrigam_pulo_e_ponte_cortada_isola() -> void:
	## Vãos de 2 blocos (pulo) nas pontes: o meio é água.
	for v: Vector3i in [Vector3i(18, 2, 99), Vector3i(19, 2, 100), Vector3i(21, 2, 120)]:
		assert_eq(_mapa.get(v, 0), AGUA, "vão de água %s" % v)
	## Cortando a ponte leste da largada, a busca não chega à 2ª etapa nem ao baú.
	var cortada := _mapa.duplicate()
	for x in range(12, 18):
		for z in range(99, 101):
			cortada[Vector3i(x, 2, z)] = AGUA
	var antes := _mapa
	_mapa = cortada
	var sem := _alcance_sem_agua(_todos_os_portoes(), true)
	_mapa = antes
	assert_false(_perto(sem, BAU), "ponte cortada: o baú fica longe")
