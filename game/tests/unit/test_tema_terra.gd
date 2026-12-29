extends GutTest
## F-035 (Consolidação 2): ginásio Terra (tipo ground; SEM prancha: conceito próprio).
## O tema data/campanha/temas/ground.json e a cenografia
## core/campanha/temas/tema_ground.gd fazem do monumental Terra (mesmo traçado e
## medidas do Normal) uma mina/pedreira escavada: emblema de estratos, torres de
## adobe com cabrestante, terraços de terra, areia e barro, vigas, vagonetes e o
## percurso M3 (trincheiras entre massas de estratos, escalada em degraus, tudo a pé).
## Montado no mundo de teste (MundoTeste, lugar do Normal); o mundo real, o save e
## o Ginásio Normal não mudam.

const TIPO: String = "ground"
const LUGAR: String = "normal"
const TEMA: String = "res://data/campanha/temas/ground.json"
const MONUMENTAL: String = "res://data/campanha/monumentais/ginasio_ground.json"
const CENOGRAFIA: String = "res://core/campanha/temas/tema_ground.gd"
const SHA_NORMAL: String = "88686841fc0d68adab58cf94aa6dee01994b56ac3fef2cecd473b4a5c7f07d6a"
const MAX_TOCHAS: int = 11
const TOCHA: int = 9
const TERRA: int = 2
const AREIA: int = 6
const CARVAO: int = 10
const BARRO: int = 85
const OURO: int = 12
const ARADA: int = 22
const VIDRO: int = 24
const ESCURA: int = 33
const VERMELHO: int = 34
const BRANCO: int = 35
const MADEIRA_ESCURA: int = 38
const ARMARIO: int = 40
const ARMARIO_EMBLEMA: int = 51
const ARENITO: int = 76
const LA_VERDE: int = 87
const TELHA_PRETA: int = 89
const TABUAS: int = 112
## Percurso do traçado (planta): interior x 3..66, z 97..146; divisória em x 34.
const PERCURSO := Rect2i(3, 97, 64, 50)
const DIVISORIA: int = 34
## Pé do Lucas (plataforma da 1ª etapa) e do baú do percurso (planta).
const LUCAS := Vector3i(12, 8, 113)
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
	assert_eq(int((t["emblema"] as Dictionary).get("branco", 0)), OURO)
	assert_true((t["emblema"] as Dictionary).has("estandarte_grande"), "estandarte de picareta")
	assert_ne(String((t["geradores"] as Dictionary).get("torre", "")), "", "torres do tipo")
	assert_eq(TemaGinasio.caminho_cenografia(t), CENOGRAFIA)
	assert_true(ResourceLoader.exists(CENOGRAFIA), "cenografia do tipo")


func test_monumental_gerado_traz_o_tema_e_o_m3() -> void:
	var g := _json(MONUMENTAL)
	var t: Dictionary = _json(TEMA)["tema"].duplicate(true)
	assert_eq(JSON.stringify(g["tema"]), JSON.stringify(t), "tema do arquivo no monumental")
	var p := _ambiente("percurso")
	assert_false(
		p.has("moveis") and not (p["moveis"] as Array).is_empty(), "sem plataformas móveis"
	)
	assert_false(p.has("piscinas"), "sem piscinas")
	for a: Dictionary in g["ambientes"]:
		assert_false(a.has(GinasioFisico.CHAVE_RETORNO), "M3: nada de retorno à largada")


func test_percurso_de_trincheiras_entre_estratos() -> void:
	var e := int(_c["elevacao"])
	var estrato := 0
	var vigas := 0
	var degraus := 0
	var ouro := 0
	for p: Vector3i in _mapa:
		if not PERCURSO.has_point(Vector2i(p.x, p.z)) or p.y <= e:
			continue
		var id: int = _mapa[p]
		estrato += 1 if id in [TERRA, ARADA, ARENITO, AREIA, BARRO] else 0
		vigas += 1 if id == MADEIRA_ESCURA else 0
		degraus += 1 if id == TABUAS else 0
		ouro += 1 if id == OURO else 0
	gut.p("F035_ESTRATOS=%d VIGAS=%d TABUAS=%d OURO=%d" % [estrato, vigas, degraus, ouro])
	assert_gt(estrato, 12000, "massas de terra, areia e barro")
	assert_gt(vigas, 250, "vigas e escoras de madeira")
	assert_gt(ouro, 20, "veios de ouro nas paredes")
	assert_eq(_contar(_mapa, VERMELHO, PERCURSO), 0, "sem plataformas do Normal")
	assert_eq(_contar(_mapa, BRANCO, PERCURSO), 0, "sem plataformas do Normal")


func test_so_se_anda_dentro_das_trincheiras() -> void:
	## Tudo que se alcança a pé no percurso (fora das câmaras abertas) tem parede
	## alta a até 4 blocos: não há terraço pisável solto.
	var e := int(_c["elevacao"])
	var abertos: Array = []
	for portao: Dictionary in PlantaGinasio.portoes(LUGAR):
		abertos.append(portao["abre"])
	var alcance := PlantaGinasio.alcancaveis(LUGAR, abertos)
	var no_percurso := 0
	var sem_parede := 0
	var maior := 0
	var niveis := {}
	for q: Vector3i in alcance:
		if not Rect2i(4, 98, 62, 48).has_point(Vector2i(q.x, q.z)) or q.x == DIVISORIA:
			continue
		no_percurso += 1
		maior = maxi(maior, q.y)
		niveis[q.y] = true
		var parede := false
		for dx in range(-4, 5):
			for dz in range(-4, 5):
				if _mapa.has(Vector3i(q.x + dx, q.y + 3, q.z + dz)):
					parede = true
		sem_parede += 0 if parede else 1
	gut.p(
		(
			"F035_ALCANCADOS=%d SEM_PAREDE=%d MAIOR_Y=%d NIVEIS=%d"
			% [no_percurso, sem_parede, maior, niveis.size()]
		)
	)
	assert_gt(no_percurso, 400, "o percurso é longo")
	assert_eq(sem_parede, 0, "só se anda entre paredes de estrato")
	assert_gte(maior, e + 6, "escalada até as câmaras (altura 6)")
	assert_gte(niveis.size(), 7, "degraus de escalada")
	assert_lte(maior, e + 7, "sem escalar mais que a câmara (o baú é um bloco a mais)")


func test_emblema_de_estratos_na_fachada_e_na_arena() -> void:
	var ouro := 0
	var arada := 0
	var areia := 0
	for x in range(51, 68):
		for y in range(11, 28):
			var id := int(_mapa.get(Vector3i(x, y, 10), 0))
			ouro += 1 if id == OURO else 0
			arada += 1 if id == ARADA else 0
			areia += 1 if id == AREIA else 0
	assert_gt(ouro, 8, "pepita de ouro no emblema")
	assert_gt(arada, 15, "estrato escuro do emblema")
	assert_gt(areia, 30, "estrato claro do emblema")
	assert_gt(_contar(_mapa, OURO, Rect2i(82, 156, 19, 19)), 6, "ouro no piso da arena")
	assert_gt(_contar(_mapa, ARADA, Rect2i(82, 156, 19, 19)), 20, "estratos no piso da arena")


func test_cor_do_emblema_so_tem_as_cores_do_tipo() -> void:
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
		assert_true(id in [ARADA, TERRA, ARENITO, AREIA, OURO, CARVAO], "só as cores (id %d)" % id)
	assert_true(ids.has(OURO) and ids.has(ARADA) and ids.has(AREIA), "ouro e estratos")


func test_paleta_de_terra_sem_vermelho_fora_do_centro() -> void:
	assert_gt(_contar(_mapa, TERRA) + _contar(_mapa, ARADA), 8000, "terra")
	assert_gt(_contar(_mapa, AREIA), 1500, "areia")
	assert_gt(_contar(_mapa, ARENITO), 2000, "arenito e adobe")
	assert_gt(_contar(_mapa, TELHA_PRETA), 200, "telhado")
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
	assert_eq(armarios, 0, "sem armário vermelho: viram barro")
	var vest := GinasioMonumental.ret(_ambiente("vestiario"))
	assert_gt(_contar(_mapa, BARRO, vest), 40, "armários de barro no vestiário")


func test_tochas_no_limite_da_web() -> void:
	var n := _contar(_mapa, TOCHA)
	assert_lte(n, MAX_TOCHAS, "no máximo %d tochas de luz real" % MAX_TOCHAS)
	assert_lte(n, _contar(_normal, TOCHA), "nenhuma tocha a mais que o Normal")


func test_normal_intocado() -> void:
	assert_eq(FileAccess.get_sha256(PlantaGinasio.PASTA % "normal"), SHA_NORMAL)
	assert_eq(_contar(_normal, TELHA_PRETA), 0, "nada do Terra no Normal")


func test_nao_e_troca_de_textura() -> void:
	var diferentes := 0
	for p: Vector3i in _mapa:
		if not _normal.has(p):
			diferentes += 1
	for p: Vector3i in _normal:
		if not _mapa.has(p):
			diferentes += 1
	gut.p("F035_VOLUME_DIFERENTE=%d" % diferentes)
	assert_gt(diferentes, 6000, "volumetria própria")
	assert_gt(_contar(_mapa, LA_VERDE), 80, "cactos")
	assert_gt(_contar(_mapa, BARRO), 400, "vagonetes, silos e barro")
	assert_gt(_contar(_mapa, TABUAS), 40, "escadas e passarelas de tábua")


func test_cabrestantes_e_dunas_na_praca() -> void:
	## Um cabrestante (torre de madeira da mina) de cada lado da porta.
	for cx: int in [20, 98]:
		var madeira := 0
		for x in range(cx - 6, cx + 7):
			for y in range(1, 20):
				for z in range(0, 10):
					madeira += 1 if int(_mapa.get(Vector3i(x, y, z), 0)) == MADEIRA_ESCURA else 0
		assert_gt(madeira, 35, "cabrestante em x %d" % cx)
	assert_gt(_contar(_mapa, AREIA, Rect2i(0, 0, 120, 10)), 150, "areia e dunas na praça")


func test_arena_e_arquibancadas_proprias() -> void:
	var e := int(_c["elevacao"])
	var arena := GinasioMonumental.ret(_ambiente("arena_monumental"))
	var estalactites := 0
	var vagonetes := 0
	for p: Vector3i in _mapa:
		if not arena.has_point(Vector2i(p.x, p.z)) or _normal.has(p):
			continue
		var id: int = _mapa[p]
		if p.y >= e + 12 and (id == ARENITO or id == ARADA or id == TERRA):
			estalactites += 1
		if p.y <= e + 6 and (p.x < 79 or p.x >= 103) and id == BARRO:
			vagonetes += 1
	gut.p("F035_ESTALACTITES=%d VAGONETES=%d" % [estalactites, vagonetes])
	assert_gt(estalactites, 150, "estalactites no forro")
	assert_gt(vagonetes, 30, "vagonetes nas arquibancadas")


func test_saloes_com_piso_proprio() -> void:
	var e := int(_c["elevacao"])
	for tipo: String in ["recepcao", "corredor", "vestiario"]:
		var r := GinasioMonumental.ret(_ambiente(tipo))
		var piso := 0
		for x in range(r.position.x, r.end.x):
			for z in range(r.position.y, r.end.y):
				var id := int(_mapa.get(Vector3i(x, e, z), 0))
				piso += 1 if (id == ARADA or id == AREIA or id == TERRA) else 0
		assert_gt(piso, 40, "piso de terra em %s" % tipo)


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


func test_camaras_do_lucas_e_do_bau() -> void:
	assert_true(_mapa.has(LUCAS), "piso sob o Lucas")
	assert_false(_mapa.has(LUCAS + Vector3i(0, 1, 0)), "cabeça livre")
	assert_false(_mapa.has(LUCAS + Vector3i(0, 2, 0)), "cabeça livre")
	assert_true(_mapa.has(BAU), "piso sob o baú")
	assert_eq(_mapa.get(BAU + Vector3i(0, 1, 0), 0), 8, "baú no lugar")


func test_peca_propria_do_portal() -> void:
	## Um vagonete de minério sobre cada torre da guarita e o diamante de ouro sobre o arco.
	var vagonete := 0
	for y in range(8, 30):
		for x: int in [6, 7, 8, 9, 10, 16, 17, 18, 19, 20]:
			var id := int(_mapa.get(Vector3i(x, y, 166), 0))
			vagonete += 1 if (id == BARRO or id == CARVAO) else 0
	assert_gt(vagonete, 12, "vagonetes do portal")
	var ouro := 0
	for x in range(8, 19):
		for y in range(14, 34):
			ouro += 1 if int(_mapa.get(Vector3i(x, y, 166), 0)) == OURO else 0
	assert_gt(ouro, 10, "diamante de ouro sobre o arco do portal")


func _perto(alcance: Dictionary, alvo: Vector3i) -> bool:
	for q: Vector3i in alcance:
		if absi(q.x - alvo.x) + absi(q.z - alvo.z) <= 2 and absi(q.y - alvo.y) <= 1:
			return true
	return false


func test_caminho_a_pe_ate_lucas_o_bau_e_a_arena() -> void:
	var lucas: Dictionary = {}
	var lider: Dictionary = {}
	for n: Dictionary in _c["npcs"]:
		if String(n.get("arena", "")).ends_with("_lucas"):
			lucas = n
		elif String(n.get("arena", "")).begins_with("ginasio_"):
			lider = n
	## Só o portão da Beatriz aberto: o Lucas fica na plataforma alta, a 6 de altura.
	var fechado := PlantaGinasio.alcancaveis(LUGAR, [PlantaGinasio.portoes(LUGAR)[0]["abre"]])
	var po: Array = lucas["pos"]
	assert_true(_perto(fechado, Vector3i(int(po[0]), int(lucas["altura"]), int(po[1]))), "Lucas")
	## A 2ª etapa (além do portão 2) só vale depois da vitória sobre o Lucas.
	var etapa_2 := Rect2i(35, 97, 32, 50)
	var entrou := 0
	for q: Vector3i in fechado:
		entrou += 1 if etapa_2.has_point(Vector2i(q.x, q.z)) else 0
	assert_eq(entrou, 0, "2ª etapa fechada até a vitória sobre o Lucas")
	var abertos: Array = []
	for portao: Dictionary in PlantaGinasio.portoes(LUGAR):
		abertos.append(portao["abre"])
	var aberto := PlantaGinasio.alcancaveis(LUGAR, abertos)
	assert_true(_perto(aberto, BAU), "baú do percurso")
	var pd: Array = lider["pos"]
	assert_true(_perto(aberto, Vector3i(int(pd[0]), int(lider["altura"]), int(pd[1]))), "arena")
	for l: Vector3i in [Vector3i(8, 2, 99), Vector3i(37, 2, 102)]:
		assert_true(aberto.has(l), "largada alcançável %s" % l)
