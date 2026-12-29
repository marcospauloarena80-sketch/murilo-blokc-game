extends GutTest
## F-028 (Consolidação 2): ginásio Voador. O tema data/campanha/temas/flying.json
## e a cenografia core/campanha/temas/tema_flying.gd fazem do monumental do Voador
## (mesmo traçado e medidas do Normal) um ginásio próprio: templo branco e azul com
## asas gigantes, emblema de ave, quedas d'água, ilhas flutuantes sobre a praça e o
## percurso M1 + M2 (ilhas e pontes de mármore sobre um mar de nuvens, ligadas por
## elevadores verticais; pisou numa nuvem, volta à largada). Montado no mundo de
## teste (MundoTeste, lugar do Normal); o mundo real, o save e o Normal não mudam.

const TIPO: String = "flying"
const LUGAR: String = "normal"
const TEMA: String = "res://data/campanha/temas/flying.json"
const MONUMENTAL: String = "res://data/campanha/monumentais/ginasio_flying.json"
const CENOGRAFIA: String = "res://core/campanha/temas/tema_flying.gd"
const SHA_NORMAL: String = "88686841fc0d68adab58cf94aa6dee01994b56ac3fef2cecd473b4a5c7f07d6a"
const MAX_TOCHAS: int = 11
const TOCHA: int = 9
const GELO: int = 14
const VERMELHO: int = 34
const BRANCO: int = 35
const CASCATA: int = 43
const TELHA: int = 45
const TELAO: int = 69
const TELAO_CLARO: int = 70
const MARMORE: int = 77
const ARDOSIA: int = 82
const NUVEM: int = 84
## Percurso do traçado (planta): interior x 3..66, z 97..146; divisória em x 34.
const PERCURSO := Rect2i(3, 97, 64, 50)
## Pé da Clara (ilha 1) e do baú do percurso (planta): bloco do piso.
const CLARA := Vector3i(12, 8, 113)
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


func _moveis() -> Array:
	return _ambiente("percurso").get("moveis", [])


func test_tema_preenchido_e_valido() -> void:
	var t: Dictionary = _json(TEMA)["tema"]
	assert_eq(TemaGinasio.validar(t), PackedStringArray(), "tema válido")
	assert_gt((t["materiais"] as Dictionary).size(), 8, "materiais do tipo")
	assert_eq(int((t["emblema"] as Dictionary).get("vermelho", 0)), TELAO, "fundo azul")
	assert_eq(int((t["emblema"] as Dictionary).get("branco", 0)), TELAO_CLARO, "ave clara")
	assert_true((t["emblema"] as Dictionary).has("estandarte_grande"), "estandarte de ave")
	assert_eq(String((t["geradores"] as Dictionary).get("torre_monumental", "")), "agulha")
	assert_eq(TemaGinasio.caminho_cenografia(t), CENOGRAFIA)
	assert_true(ResourceLoader.exists(CENOGRAFIA), "cenografia do tipo")


func test_monumental_gerado_traz_o_tema_o_m1_e_o_m2() -> void:
	var g := _json(MONUMENTAL)
	var t: Dictionary = _json(TEMA)["tema"].duplicate(true)
	assert_eq(JSON.stringify(g["tema"]), JSON.stringify(t), "tema do arquivo no monumental")
	var com_retorno := 0
	for a: Dictionary in g["ambientes"]:
		if not a.has(GinasioFisico.CHAVE_RETORNO):
			continue
		com_retorno += 1
		var r: Dictionary = a[GinasioFisico.CHAVE_RETORNO]
		assert_true(_tem_id(r["perigo"], NUVEM), "nuvem é perigo")
	assert_eq(com_retorno, 2, "uma largada para cada etapa do percurso")
	var p := _ambiente("percurso")
	assert_false(p.has("piscinas"), "sem piscinas")
	assert_eq(_moveis().size(), 4, "quatro elevadores")
	for mv: Dictionary in _moveis():
		assert_true(mv.has("altura_ate"), "elevador vertical (M2)")
		assert_ne(int(mv["altura"]), int(mv["altura_ate"]), "sobe ou desce")
		assert_eq(mv["de"], mv["ate"], "sem deslocamento lateral")


func test_percurso_mar_de_nuvens_com_ilhas() -> void:
	var e := int(_c["elevacao"])
	var nuvens := 0
	for p: Vector3i in _mapa:
		if p.y == e and PERCURSO.has_point(Vector2i(p.x, p.z)) and _mapa[p] == NUVEM:
			nuvens += 1
	gut.p("F028_NUVENS_NO_PERCURSO=%d" % nuvens)
	assert_gt(nuvens, 1800, "mar de nuvens")
	assert_gt(_contar(_mapa, MARMORE, PERCURSO), 150, "ilhas e pontes de mármore")
	assert_eq(_contar(_mapa, VERMELHO, PERCURSO), 0, "sem plataformas do Normal")
	assert_eq(_contar(_mapa, BRANCO, PERCURSO), 0, "sem plataformas do Normal")
	assert_gt(_contar(_mapa, CASCATA, PERCURSO), 150, "cachoeiras no mar de nuvens")
	for amb: Dictionary in _c["ambientes"]:
		if not amb.has(GinasioFisico.CHAVE_RETORNO):
			continue
		var l: Array = amb[GinasioFisico.CHAVE_RETORNO]["largada"]
		var q := Vector3i(int(l[0]), e, int(l[1]))
		assert_true(_mapa.has(q), "largada tem chão")
		assert_ne(_mapa.get(q, NUVEM), NUVEM, "largada segura")
		var r := GinasioFisico.retorno_do_percurso(_c, Vector2i(q.x, q.z), NUVEM, 0)
		assert_false(r.is_empty(), "M1 na nuvem")
		assert_true(GinasioMonumental.ret(amb).has_point(Vector2i(q.x, q.z)), "largada na etapa")


func test_elevadores_tem_o_poco_livre() -> void:
	var e := int(_c["elevacao"])
	for mv: Dictionary in _moveis():
		var tam: Array = mv.get("tam", [3, 3])
		var de: Array = mv["de"]
		var y0 := e + mini(int(mv["altura"]), int(mv["altura_ate"])) + 1
		var y1 := e + maxi(int(mv["altura"]), int(mv["altura_ate"])) + 3
		for dx in range(int(tam[0])):
			for dz in range(int(tam[1])):
				for y in range(y0, y1 + 1):
					var p := Vector3i(int(de[0]) + dx, y, int(de[1]) + dz)
					assert_false(_mapa.has(p), "poço do elevador livre em %s" % p)


func test_emblema_de_ave_na_fachada_e_na_arena() -> void:
	var ave := 0
	var fundo := 0
	for x in range(50, 69):
		for y in range(8, 31):
			var id := int(_mapa.get(Vector3i(x, y, 10), 0))
			ave += 1 if id == TELAO_CLARO else 0
			fundo += 1 if id == TELAO else 0
	gut.p("F028_AVE=%d FUNDO=%d" % [ave, fundo])
	assert_gt(ave, 50, "ave clara na fachada")
	assert_gt(fundo, 100, "fundo azul na fachada")
	## No piso da arena a ave é lã branca sobre ardósia azulada (o tampo do telão é escuro).
	assert_gt(_contar(_mapa, BRANCO, Rect2i(79, 155, 25, 21), 2), 120, "ave no piso da arena")
	assert_gt(_contar(_mapa, ARDOSIA, Rect2i(79, 155, 25, 21), 2), 200, "fundo do campo")
	assert_eq(_contar(_mapa, TELAO, Rect2i(79, 155, 25, 21), 2), 0, "sem tampo escuro no campo")


func test_cor_da_ave_e_simetrica_e_desenha_uma_ave() -> void:
	var tema := load(CENOGRAFIA)
	for raio: int in [4, 7, 10]:
		var claros := 0
		for u in range(-raio, raio + 1):
			for v in range(-raio, raio + 1):
				var a: int = tema.cor_da_ave(u, v, raio)
				var b: int = tema.cor_da_ave(-u, v, raio)
				assert_eq(a, b, "simetria do emblema em %d,%d (raio %d)" % [u, v, raio])
				if a == TELAO_CLARO:
					claros += 1
		assert_gt(claros, raio * 4, "ave desenhada no raio %d" % raio)
	assert_eq(tema.cor_da_ave(9, 9, 5), -1, "fora do disco")


func test_paleta_branca_e_azul_sem_vermelho_fora_do_centro() -> void:
	assert_gt(_contar(_mapa, MARMORE), 8000, "mármore")
	assert_gt(_contar(_mapa, NUVEM), 3000, "nuvens")
	assert_gt(_contar(_mapa, GELO), 2000, "gelo azul")
	var centro := GinasioMonumental.ret(_ambiente("centro_pokemon"))
	var fora := 0
	for p: Vector3i in _mapa:
		if (_mapa[p] == VERMELHO or _mapa[p] == TELHA) and not centro.has_point(Vector2i(p.x, p.z)):
			fora += 1
	assert_eq(fora, 0, "vermelho e telha vermelha fora do Centro Pokémon")


func test_tochas_no_limite_da_web() -> void:
	var n := _contar(_mapa, TOCHA)
	assert_lte(n, MAX_TOCHAS, "no máximo %d tochas de luz real" % MAX_TOCHAS)
	assert_lte(n, _contar(_normal, TOCHA), "nenhuma tocha a mais que o Normal")


func test_normal_intocado_e_medidas() -> void:
	_medidas_e_teto()
	assert_eq(FileAccess.get_sha256(PlantaGinasio.PASTA % "normal"), SHA_NORMAL)
	assert_eq(_contar(_normal, NUVEM, PERCURSO), 0, "nada do Voador no Normal")


func _medidas_e_teto() -> void:
	var t := PlantaGinasio.tamanho(LUGAR)
	assert_eq(t, Vector2i(119, 182), "mesmas medidas do Normal")
	var topo := 0
	for p: Vector3i in _mapa:
		topo = maxi(topo, p.y)
		assert_true(p.x >= 0 and p.z >= 0 and p.x < t.x and p.z < t.y, "dentro da planta")
	assert_lte(topo, GinasioMonumental.ALTURA_MAXIMA, "teto do monumental")


func test_nao_e_troca_de_textura() -> void:
	_ilhas_sobre_a_praca()
	var diferentes := 0
	for p: Vector3i in _mapa:
		if not _normal.has(p):
			diferentes += 1
	for p: Vector3i in _normal:
		if not _mapa.has(p):
			diferentes += 1
	gut.p("F028_VOLUME_DIFERENTE=%d" % diferentes)
	assert_gt(diferentes, 3000, "volumetria própria")
	assert_gt(_contar(_mapa, CASCATA), 800, "quedas d'água azuis")
	## Asas gigantes: mármore e lã branca acima do telhado do hall, dos dois lados.
	var e := int(_c["elevacao"])
	var asas := 0
	for p: Vector3i in _mapa:
		if p.y >= e + 22 and p.z >= 20 and p.z <= 27 and (p.x < 34 or p.x > 84):
			asas += 1 if [MARMORE, BRANCO, NUVEM].has(_mapa[p]) else 0
	gut.p("F028_ASAS=%d" % asas)
	assert_gt(asas, 600, "asas gigantes")
	for lado: Array in [[2, 33], [85, 116]]:
		var n := 0
		for p: Vector3i in _mapa:
			if p.y >= e + 22 and p.z >= 20 and p.z <= 27 and p.x >= lado[0] and p.x <= lado[1]:
				n += 1 if _mapa[p] == MARMORE else 0
		assert_gt(n, 120, "uma asa de cada lado")


func _ilhas_sobre_a_praca() -> void:
	var folhas := 0
	for p: Vector3i in _mapa:
		if p.y >= 14 and p.z <= 9 and _mapa[p] == 5:
			folhas += 1
	assert_gt(folhas, 20, "árvores das ilhas flutuantes")
	assert_gt(_contar(_mapa, NUVEM, Rect2i(0, 0, 119, 10), 0), 200, "nuvens na praça")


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


func test_ilha_da_clara_e_bau_no_lugar() -> void:
	assert_true(_mapa.has(CLARA), "piso sob a Clara")
	assert_false(_mapa.has(CLARA + Vector3i(0, 1, 0)), "cabeça livre")
	assert_false(_mapa.has(CLARA + Vector3i(0, 2, 0)), "cabeça livre")
	assert_true(_mapa.has(BAU), "piso sob o baú")
	assert_eq(_mapa.get(BAU + Vector3i(0, 1, 0), 0), 8, "baú no lugar")


func test_pecas_proprias_do_portal_e_do_hall() -> void:
	_estatuas_no_hall()
	## Ave de mármore sobre o arco (z 166, eixo x 13) e asas nas torres.
	var e := int(_c["elevacao"])
	var ave := 0
	for y in range(e + 12, e + 20):
		for x in range(6, 21):
			ave += 1 if [MARMORE, BRANCO].has(int(_mapa.get(Vector3i(x, y, 166), 0))) else 0
	assert_gt(ave, 14, "ave de mármore no arco")
	var asas := 0
	for p: Vector3i in _mapa:
		if p.z >= 164 and p.z <= 168 and p.y >= e + 6 and (p.x < 6 or p.x > 20):
			asas += 1 if [MARMORE, BRANCO, NUVEM].has(_mapa[p]) else 0
	assert_gt(asas, 25, "asas nas torres do portal")


func _estatuas_no_hall() -> void:
	var e := int(_c["elevacao"])
	var dourado := 0
	for p: Vector3i in _mapa:
		if p.y >= e + 3 and p.y <= e + 7 and p.z >= 10 and p.z <= 30 and p.x >= 34 and p.x <= 84:
			dourado += 1 if _mapa[p] == 86 else 0
	assert_gt(dourado, 0, "bico dourado das estátuas de ave")


## Busca a pé (a do PlantaGinasio.alcancaveis) sem pisar em nuvem dentro das zonas
## de retorno, com os elevadores (M2): cada ponta do poço é um piso (virtual) e quem
## está num deles pode estar no outro. Sem elevadores, "com_elevadores" falso.
func _alcance_sem_nuvens(abertos: Array, com_elevadores: bool = true) -> Dictionary:
	var g := PlantaGinasio._grade(LUGAR, abertos)
	var e := int(_c["elevacao"])
	var viagens: Dictionary = {}
	if com_elevadores:
		for mv: Dictionary in _moveis():
			var tam: Array = mv.get("tam", [3, 3])
			var de: Array = mv["de"]
			for dx in range(int(tam[0])):
				for dz in range(int(tam[1])):
					var baixo := Vector3i(int(de[0]) + dx, e + int(mv["altura"]), int(de[1]) + dz)
					var alto := Vector3i(baixo.x, e + int(mv["altura_ate"]), baixo.z)
					g.marcar(baixo, MARMORE)
					g.marcar(alto, MARMORE)
					viagens[baixo] = alto
					viagens[alto] = baixo
	var porta: Array = _c["porta"]
	var inicio := Vector3i(int(porta[0]), 0, 0)
	var t := PlantaGinasio.tamanho(LUGAR)
	var visitados := {inicio: true}
	var fila: Array[Vector3i] = [inicio]
	var i := 0
	while i < fila.size():
		var p: Vector3i = fila[i]
		i += 1
		if viagens.has(p):
			_visitar(viagens[p], visitados, fila)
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


## false = é nuvem (volta à largada, não segue daqui).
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


func _lider_e_clara() -> Array[Dictionary]:
	var clara: Dictionary = {}
	var lider: Dictionary = {}
	for n: Dictionary in _c["npcs"]:
		if String(n.get("arena", "")).ends_with("_clara"):
			clara = n
		elif String(n.get("arena", "")).begins_with("ginasio_"):
			lider = n
	return [clara, lider]


func test_caminho_sem_nuvens_ate_a_clara_o_bau_e_a_arena() -> void:
	var nn := _lider_e_clara()
	var clara: Dictionary = nn[0]
	var lider: Dictionary = nn[1]
	## Só o portão do 1º treinador (Pedro) aberto: a Clara fica na ilha 1, a 6 de altura.
	var fechado := _alcance_sem_nuvens([PlantaGinasio.portoes(LUGAR)[0]["abre"]])
	var pc: Array = clara["pos"]
	assert_true(_perto(fechado, Vector3i(int(pc[0]), int(clara["altura"]), int(pc[1]))), "Clara")
	## A 2ª etapa (além do portão 2) só vale depois da vitória sobre a Clara.
	var etapa_2 := Rect2i(35, 97, 32, 50)
	var entrou := 0
	for q: Vector3i in fechado:
		entrou += 1 if etapa_2.has_point(Vector2i(q.x, q.z)) else 0
	assert_eq(entrou, 0, "2ª etapa fechada até a vitória sobre a Clara")
	var abertos: Array = []
	for portao: Dictionary in PlantaGinasio.portoes(LUGAR):
		abertos.append(portao["abre"])
	var aberto := _alcance_sem_nuvens(abertos)
	assert_true(_perto(aberto, BAU), "baú do percurso")
	var pd: Array = lider["pos"]
	assert_true(_perto(aberto, Vector3i(int(pd[0]), int(lider["altura"]), int(pd[1]))), "arena")
	for l: Vector3i in [Vector3i(8, 2, 144), Vector3i(39, 2, 140)]:
		assert_true(aberto.has(l), "largada alcançável %s" % l)
	## A 2ª ilha (a de cima, a 8 de altura) é alcançada pela escada de ilhas.
	assert_true(_perto(aberto, Vector3i(61, int(_c["elevacao"]) + 8, 102)), "ilha 2")


func test_sem_elevador_nao_ha_caminho_ate_a_clara() -> void:
	## O M2 é obrigatório: sem os elevadores a busca não chega à Clara nem ao baú.
	var nn := _lider_e_clara()
	var clara: Dictionary = nn[0]
	var abertos: Array = []
	for portao: Dictionary in PlantaGinasio.portoes(LUGAR):
		abertos.append(portao["abre"])
	var sem := _alcance_sem_nuvens(abertos, false)
	var pc: Array = clara["pos"]
	assert_false(_perto(sem, Vector3i(int(pc[0]), int(clara["altura"]), int(pc[1]))), "Clara")
	assert_false(_perto(sem, BAU), "baú do percurso")


## Flood a pé sobre o piso (y = e) sem nuvem nem pulo: quem chega do portão da chegada.
func _chao_seguro_a_partir_de(inicio: Vector3i) -> Dictionary:
	var vistos := {inicio: true}
	var fila: Array[Vector3i] = [inicio]
	var i := 0
	while i < fila.size():
		var p: Vector3i = fila[i]
		i += 1
		for dd: Vector2i in PlantaGinasio.DIRECOES:
			var q := Vector3i(p.x + dd.x, p.y, p.z + dd.y)
			if vistos.has(q) or not _mapa.has(q) or _mapa[q] == NUVEM:
				continue
			if _mapa.has(q + Vector3i.UP) and _mapa[q + Vector3i.UP] != 8:
				continue
			vistos[q] = true
			fila.append(q)
	return vistos


func test_pouso_1_so_se_alcanca_pelo_elevador_de_descida() -> void:
	var e := int(_c["elevacao"])
	var da_chegada := _chao_seguro_a_partir_de(Vector3i(8, e, 98))
	assert_true(da_chegada.has(Vector3i(8, e, 144)), "a chegada leva à largada 1 pela beira")
	assert_false(da_chegada.has(Vector3i(25, e, 104)), "o pouso 1 não é alcançável a pé da chegada")
	var do_pouso := _chao_seguro_a_partir_de(Vector3i(25, e, 104))
	assert_true(do_pouso.has(Vector3i(33, e, 102)), "o pouso 1 leva ao portão da 2ª etapa")
	assert_true(do_pouso.has(Vector3i(16, e, 106)), "o poço do elevador de descida está no pouso")


func test_ponte_cortada_isola_a_clara() -> void:
	## O percurso só passa pelas pontes: cortando a ponte leste da ilha 1 com nuvem a busca
	## não chega à Clara.
	var cortada := _mapa.duplicate()
	for x in range(20, 24):
		for z in range(113, 116):
			cortada[Vector3i(x, 8, z)] = NUVEM
	var antes := _mapa
	_mapa = cortada
	var nn := _lider_e_clara()
	var clara: Dictionary = nn[0]
	var sem := _alcance_sem_nuvens([PlantaGinasio.portoes(LUGAR)[0]["abre"]])
	_mapa = antes
	var pc: Array = clara["pos"]
	assert_false(_perto(sem, Vector3i(int(pc[0]), int(clara["altura"]), int(pc[1]))), "Clara")
