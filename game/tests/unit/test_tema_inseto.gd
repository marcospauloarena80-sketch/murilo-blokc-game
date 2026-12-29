extends GutTest
## F-034 (Consolidação 2): ginásio Inseto (sem prancha: conceito próprio). O tema
## data/campanha/temas/bug.json e a cenografia core/campanha/temas/tema_bug.gd
## fazem do monumental Inseto (mesmo traçado e medidas do Normal) uma colmeia/ninho
## gigante: emblema de favo, torres de cúpula, cogumelos gigantes, teias e vagalumes
## e o percurso M3 (túneis de ninho com escadas de escalada, tudo a pé).
## Montado no mundo de teste (MundoTeste, lugar do Normal); o mundo real, o save e
## o Ginásio Normal não mudam.

const TIPO: String = "bug"
const LUGAR: String = "normal"
const TEMA: String = "res://data/campanha/temas/bug.json"
const MONUMENTAL: String = "res://data/campanha/monumentais/ginasio_bug.json"
const CENOGRAFIA: String = "res://core/campanha/temas/tema_bug.gd"
const SHA_NORMAL: String = "88686841fc0d68adab58cf94aa6dee01994b56ac3fef2cecd473b4a5c7f07d6a"
const MAX_TOCHAS: int = 11
const TOCHA: int = 9
const AMBAR: int = 15
const LA_LARANJA: int = 85
const LA_AMARELA: int = 86
const LA_LIMA: int = 88
const MUSGO: int = 74
const TIJOLO_MUSGO: int = 110
const FOLHA_FLORIDA: int = 111
const TELHA_VERDE: int = 95
const FAIXA_VERDE: int = 102
const TELA: int = 41
const VIDRO: int = 24
const COGUMELO: int = 18
const MADEIRA_ESCURA: int = 38
const ESCURA: int = 33
const ARMARIO: int = 40
const ARMARIO_EMBLEMA: int = 51
const VERMELHO: int = 34
const BRANCO: int = 35
## Percurso do traçado (planta): interior x 3..66, z 97..146; divisória em x 34.
const PERCURSO := Rect2i(3, 97, 64, 50)
const DIVISORIA: int = 34
## Pé do Felipe (plataforma da 1ª etapa) e do baú do percurso (planta).
const FELIPE := Vector3i(12, 8, 113)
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
	assert_eq(int((t["emblema"] as Dictionary).get("branco", 0)), AMBAR)
	assert_eq(int((t["emblema"] as Dictionary).get("aro", 0)), LA_LARANJA)
	assert_true((t["emblema"] as Dictionary).has("estandarte_grande"), "estandarte de favo")
	assert_eq(String((t["geradores"] as Dictionary).get("torre_monumental", "")), "cupula")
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


func test_percurso_de_tuneis_de_ninho() -> void:
	var e := int(_c["elevacao"])
	var favo := 0
	var janelas := 0
	var teto := 0
	for p: Vector3i in _mapa:
		if not PERCURSO.has_point(Vector2i(p.x, p.z)) or p.y <= e:
			continue
		var id: int = _mapa[p]
		favo += 1 if (id == AMBAR or id == LA_AMARELA or id == LA_LARANJA) else 0
		janelas += 1 if (id == VIDRO and p.y <= e + 15) else 0
		teto += 1 if (p.y >= e + 4 and id == MADEIRA_ESCURA) else 0
	gut.p("F034_FAVO=%d JANELAS=%d TETO=%d" % [favo, janelas, teto])
	assert_gt(favo, 1800, "paredes de favo dos túneis")
	assert_gt(janelas, 40, "janelas de vidro nas paredes")
	assert_gt(teto, 600, "teto dos túneis")
	assert_eq(_contar(_mapa, VERMELHO, PERCURSO), 0, "sem plataformas do Normal")
	assert_eq(_contar(_mapa, BRANCO, PERCURSO), 0, "sem plataformas do Normal")


func test_so_se_anda_dentro_dos_tuneis() -> void:
	## Tudo que se alcança a pé no percurso tem teto: não há caverna aberta pisável.
	var e := int(_c["elevacao"])
	var abertos: Array = []
	for portao: Dictionary in PlantaGinasio.portoes(LUGAR):
		abertos.append(portao["abre"])
	var alcance := PlantaGinasio.alcancaveis(LUGAR, abertos)
	var no_percurso := 0
	var sem_teto := 0
	var maior := 0
	var niveis := {}
	for q: Vector3i in alcance:
		if not Rect2i(4, 98, 62, 48).has_point(Vector2i(q.x, q.z)) or q.x == DIVISORIA:
			continue
		no_percurso += 1
		maior = maxi(maior, q.y)
		niveis[q.y] = true
		var coberto := false
		for y in range(q.y + 3, q.y + 15):
			if _mapa.has(Vector3i(q.x, y, q.z)):
				coberto = true
				break
		sem_teto += 0 if coberto else 1
	gut.p(
		(
			"F034_ALCANCADOS=%d SEM_TETO=%d MAIOR_Y=%d NIVEIS=%d"
			% [no_percurso, sem_teto, maior, niveis.size()]
		)
	)
	assert_gt(no_percurso, 400, "o percurso é longo")
	assert_eq(sem_teto, 0, "só se anda dentro dos túneis (com teto)")
	assert_gte(maior, e + 6, "escalada até as câmaras (altura 6)")
	assert_gte(niveis.size(), 7, "degraus de escalada")
	assert_lte(maior, e + 7, "sem escalar mais que a câmara (o baú é um bloco a mais)")


func test_emblema_de_favo_na_fachada_e_na_arena() -> void:
	var ambar := 0
	var fundo := 0
	for x in range(51, 68):
		for y in range(11, 28):
			var id := int(_mapa.get(Vector3i(x, y, 10), 0))
			ambar += 1 if id == AMBAR else 0
			fundo += 1 if id == MADEIRA_ESCURA else 0
	assert_gt(ambar, 40, "favo âmbar na fachada")
	assert_gt(fundo, 60, "fundo escuro do emblema")
	var faixa := 0
	for x in range(52, 67):
		if int(_mapa.get(Vector3i(x, 19, 10), 0)) == AMBAR:
			faixa += 1
	assert_lt(faixa, 12, "sem a faixa da Poké Bola")
	assert_gt(_contar(_mapa, AMBAR, Rect2i(82, 156, 19, 19)), 20, "favo no piso da arena")


func test_cor_do_emblema_e_so_ambar_e_escuro() -> void:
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
		assert_true(id in [MADEIRA_ESCURA, AMBAR, ESCURA], "só as cores do emblema (id %d)" % id)
	assert_true(ids.has(AMBAR) and ids.has(MADEIRA_ESCURA), "favo e fundo")


func test_paleta_de_ninho_sem_vermelho_fora_do_centro() -> void:
	assert_gt(_contar(_mapa, AMBAR), 1500, "âmbar")
	assert_gt(_contar(_mapa, TELHA_VERDE), 200, "telhado verde")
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
	assert_eq(armarios, 0, "sem armário vermelho: viram favo")
	var vest := GinasioMonumental.ret(_ambiente("vestiario"))
	assert_gt(_contar(_mapa, AMBAR, vest), 40, "armários de favo no vestiário")


func test_tochas_no_limite_da_web() -> void:
	var n := _contar(_mapa, TOCHA)
	assert_lte(n, MAX_TOCHAS, "no máximo %d tochas de luz real" % MAX_TOCHAS)
	assert_lte(n, _contar(_normal, TOCHA), "nenhuma tocha a mais que o Normal")


func test_normal_intocado() -> void:
	assert_eq(FileAccess.get_sha256(PlantaGinasio.PASTA % "normal"), SHA_NORMAL)
	assert_eq(_contar(_normal, TIJOLO_MUSGO), 0, "nada do Inseto no Normal")
	assert_eq(_contar(_normal, FAIXA_VERDE), 0, "nada do Inseto no Normal")


func test_nao_e_troca_de_textura() -> void:
	var diferentes := 0
	for p: Vector3i in _mapa:
		if not _normal.has(p):
			diferentes += 1
	for p: Vector3i in _normal:
		if not _mapa.has(p):
			diferentes += 1
	gut.p("F034_VOLUME_DIFERENTE=%d" % diferentes)
	assert_gt(diferentes, 6000, "volumetria própria")
	## Cogumelos gigantes (chapéu de lã laranja ou lima) e colmeias fora do percurso.
	var chapeus := 0
	for p: Vector3i in _mapa:
		if (
			not PERCURSO.has_point(Vector2i(p.x, p.z))
			and (_mapa[p] == LA_LARANJA or _mapa[p] == LA_LIMA)
		):
			chapeus += 1
	gut.p("F034_CHAPEUS=%d" % chapeus)
	assert_gt(chapeus, 700, "cogumelos gigantes e colmeias")
	assert_gt(_contar(_mapa, FAIXA_VERDE), 150, "vagalumes e faixas luminosas")
	assert_gt(_contar(_mapa, TELA), 150, "teias")
	assert_gt(_contar(_mapa, COGUMELO), 60, "cogumelos pequenos")


func test_colmeias_gigantes_na_praca() -> void:
	## Duas colmeias (cestos de favo) na praça, de cada lado da porta.
	for cx: int in [20, 98]:
		var n := 0
		for x in range(cx - 7, cx + 8):
			for y in range(1, 16):
				for z in range(0, 10):
					var id := int(_mapa.get(Vector3i(x, y, z), 0))
					n += 1 if (id == AMBAR or id == LA_AMARELA) else 0
		assert_gt(n, 150, "colmeia em x %d" % cx)


func test_arena_e_arquibancadas_proprias() -> void:
	var e := int(_c["elevacao"])
	var arena := GinasioMonumental.ret(_ambiente("arena_monumental"))
	var casulos := 0
	for p: Vector3i in _mapa:
		if not arena.has_point(Vector2i(p.x, p.z)) or p.y <= e + 1:
			continue
		if (p.x < 79 or p.x >= 103) and _mapa[p] == LA_AMARELA and not _normal.has(p):
			casulos += 1
	gut.p("F034_CASULOS_ARQUIBANCADA=%d" % casulos)
	assert_gt(casulos, 20, "casulos nas arquibancadas")
	assert_gt(_contar(_mapa, FAIXA_VERDE, arena), 40, "vagalumes na arena")


func test_saloes_com_piso_proprio() -> void:
	var e := int(_c["elevacao"])
	for tipo: String in ["recepcao", "corredor", "vestiario"]:
		var r := GinasioMonumental.ret(_ambiente(tipo))
		var piso := 0
		for x in range(r.position.x, r.end.x):
			for z in range(r.position.y, r.end.y):
				var id := int(_mapa.get(Vector3i(x, e, z), 0))
				piso += 1 if (id == TIJOLO_MUSGO or id == MUSGO) else 0
		assert_gt(piso, 40, "piso de musgo em %s" % tipo)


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


func test_camaras_do_felipe_e_do_bau() -> void:
	assert_true(_mapa.has(FELIPE), "piso sob o Felipe")
	assert_false(_mapa.has(FELIPE + Vector3i(0, 1, 0)), "cabeça livre")
	assert_false(_mapa.has(FELIPE + Vector3i(0, 2, 0)), "cabeça livre")
	assert_true(_mapa.has(BAU), "piso sob o baú")
	assert_eq(_mapa.get(BAU + Vector3i(0, 1, 0), 0), 8, "baú no lugar")


func test_peca_propria_do_portal() -> void:
	## Duas colmeias de cera nas torres da guarita e o favo (hexágono) sobre o arco.
	var colmeia := 0
	for y in range(2, 30):
		for x: int in [6, 7, 8, 9, 10, 16, 17, 18, 19, 20]:
			var id := int(_mapa.get(Vector3i(x, y, 166), 0))
			colmeia += 1 if (id == AMBAR or id == LA_AMARELA or id == LA_LARANJA) else 0
	assert_gt(colmeia, 20, "colmeias do portal")
	var favo := 0
	for x in range(8, 19):
		for y in range(14, 34):
			favo += 1 if int(_mapa.get(Vector3i(x, y, 166), 0)) == AMBAR else 0
	assert_gt(favo, 10, "favo sobre o arco do portal")


func _perto(alcance: Dictionary, alvo: Vector3i) -> bool:
	for q: Vector3i in alcance:
		if absi(q.x - alvo.x) + absi(q.z - alvo.z) <= 2 and absi(q.y - alvo.y) <= 1:
			return true
	return false


func test_caminho_a_pe_ate_felipe_o_bau_e_a_arena() -> void:
	var felipe: Dictionary = {}
	var lider: Dictionary = {}
	for n: Dictionary in _c["npcs"]:
		if String(n.get("arena", "")).ends_with("_felipe"):
			felipe = n
		elif String(n.get("arena", "")).begins_with("ginasio_"):
			lider = n
	## Só o portão da Joana aberto: o Felipe fica na câmara do ninho, a 6 de altura.
	var fechado := PlantaGinasio.alcancaveis(LUGAR, [PlantaGinasio.portoes(LUGAR)[0]["abre"]])
	var po: Array = felipe["pos"]
	assert_true(_perto(fechado, Vector3i(int(po[0]), int(felipe["altura"]), int(po[1]))), "Felipe")
	## A 2ª etapa (além do portão 2) só vale depois da vitória sobre o Felipe.
	var etapa_2 := Rect2i(35, 97, 32, 50)
	var entrou := 0
	for q: Vector3i in fechado:
		entrou += 1 if etapa_2.has_point(Vector2i(q.x, q.z)) else 0
	assert_eq(entrou, 0, "2ª etapa fechada até a vitória sobre o Felipe")
	var abertos: Array = []
	for portao: Dictionary in PlantaGinasio.portoes(LUGAR):
		abertos.append(portao["abre"])
	var aberto := PlantaGinasio.alcancaveis(LUGAR, abertos)
	assert_true(_perto(aberto, BAU), "baú do percurso")
	var pd: Array = lider["pos"]
	assert_true(_perto(aberto, Vector3i(int(pd[0]), int(lider["altura"]), int(pd[1]))), "arena")
	for l: Vector3i in [Vector3i(8, 2, 99), Vector3i(37, 2, 102)]:
		assert_true(aberto.has(l), "largada alcançável %s" % l)
