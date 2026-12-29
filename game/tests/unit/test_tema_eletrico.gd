extends GutTest
## F-023 (Consolidação 2): ginásio Elétrico. O tema data/campanha/temas/electric.json
## e a cenografia core/campanha/temas/tema_electric.gd fazem do monumental de
## Elétrico (mesmo traçado e medidas do Normal) um ginásio próprio: castelo preto
## e amarelo com emblema de raio, torres de energia, bobinas, cascatas e o percurso
## M1 (pontes luminosas sobre um piso de painéis de energia: pisou num painel,
## volta à largada). Montado no mundo de teste (MundoTeste, lugar do Normal); o
## mundo real, o save e o Ginásio Normal não mudam.

const TIPO: String = "electric"
const LUGAR: String = "normal"
const TEMA: String = "res://data/campanha/temas/electric.json"
const MONUMENTAL: String = "res://data/campanha/monumentais/ginasio_electric.json"
const CENOGRAFIA: String = "res://core/campanha/temas/tema_electric.gd"
const SHA_NORMAL: String = "88686841fc0d68adab58cf94aa6dee01994b56ac3fef2cecd473b4a5c7f07d6a"
const MAX_TOCHAS: int = 11
const TOCHA: int = 9
const PAINEL: int = 79
const ARDOSIA: int = 82
const AMARELO: int = 86
const PRETO: int = 36
const FAIXA: int = 46
const CASCATA_ENERGIA: int = 105
const VERMELHO: int = 34
const BRANCO: int = 35
## Percurso do traçado (planta): interior x 3..66, z 97..146; divisória em x 34.
const PERCURSO := Rect2i(3, 97, 64, 50)
## Pé do Otávio (plataforma da Usina) e do baú do percurso (planta).
const OTAVIO := Vector3i(12, 8, 113)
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
	assert_eq(int((t["emblema"] as Dictionary).get("branco", 0)), AMARELO)
	assert_eq(int((t["emblema"] as Dictionary).get("aro", 0)), FAIXA)
	assert_true((t["emblema"] as Dictionary).has("estandarte_grande"), "estandarte de raio")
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
		assert_true(_tem_id(r["perigo"], PAINEL), "painel de energia é perigo")
	assert_eq(com_retorno, 2, "uma largada para cada etapa do percurso")
	var p := _ambiente("percurso")
	assert_false(
		p.has("moveis") and not (p["moveis"] as Array).is_empty(), "sem plataformas móveis"
	)
	assert_false(p.has("piscinas"), "sem piscinas")


func test_percurso_de_paineis_de_energia() -> void:
	var e := int(_c["elevacao"])
	var paineis := 0
	var luminosas := 0
	for p: Vector3i in _mapa:
		if p.y != e or not PERCURSO.has_point(Vector2i(p.x, p.z)):
			continue
		paineis += 1 if _mapa[p] == PAINEL else 0
		luminosas += 1 if _mapa[p] == AMARELO else 0
	gut.p("F023_PAINEIS=%d LUMINOSAS=%d" % [paineis, luminosas])
	assert_gt(paineis, 1200, "piso de painéis de energia")
	assert_gt(luminosas, 300, "pontes luminosas")
	assert_eq(_contar(_mapa, VERMELHO, PERCURSO), 0, "sem plataformas do Normal")
	assert_eq(_contar(_mapa, BRANCO, PERCURSO), 0, "sem plataformas do Normal")
	for amb: Dictionary in _c["ambientes"]:
		if not amb.has(GinasioFisico.CHAVE_RETORNO):
			continue
		var l: Array = amb[GinasioFisico.CHAVE_RETORNO]["largada"]
		var q := Vector3i(int(l[0]), e, int(l[1]))
		assert_true(_mapa.has(q), "largada tem chão")
		assert_ne(_mapa.get(q, PAINEL), PAINEL, "largada segura")
		var r := GinasioFisico.retorno_do_percurso(_c, Vector2i(q.x, q.z), PAINEL, 0)
		assert_false(r.is_empty(), "M1 no painel")


func test_emblema_de_raio_na_fachada_e_na_arena() -> void:
	var amarelo := 0
	var preto := 0
	for x in range(51, 68):
		for y in range(11, 28):
			var id := int(_mapa.get(Vector3i(x, y, 10), 0))
			amarelo += 1 if id == AMARELO else 0
			preto += 1 if id == PRETO else 0
	assert_gt(amarelo, 25, "raio amarelo na fachada")
	assert_gt(preto, 60, "fundo preto na fachada")
	var faixa := 0
	for x in range(52, 67):
		if int(_mapa.get(Vector3i(x, 19, 10), 0)) == AMARELO:
			faixa += 1
	assert_lt(faixa, 8, "sem a faixa da Poké Bola")
	assert_gt(_contar(_mapa, AMARELO, Rect2i(82, 156, 19, 19)), 20, "raio no piso da arena")


func test_paleta_preta_e_amarela_sem_vermelho_fora_do_centro() -> void:
	assert_gt(_contar(_mapa, ARDOSIA), 3000, "ardósia")
	assert_gt(_contar(_mapa, 89), 200, "telhado preto")
	var centro := GinasioMonumental.ret(_ambiente("centro_pokemon"))
	var fora := 0
	for p: Vector3i in _mapa:
		if (
			(_mapa[p] == VERMELHO or _mapa[p] == BRANCO)
			and not centro.has_point(Vector2i(p.x, p.z))
		):
			fora += 1
	assert_eq(fora, 0, "vermelho/branco fora do Centro Pokémon")


func test_tochas_no_limite_da_web() -> void:
	var n := _contar(_mapa, TOCHA)
	assert_lte(n, MAX_TOCHAS, "no máximo %d tochas de luz real" % MAX_TOCHAS)
	assert_lte(n, _contar(_normal, TOCHA), "nenhuma tocha a mais que o Normal")


func test_normal_intocado() -> void:
	assert_eq(FileAccess.get_sha256(PlantaGinasio.PASTA % "normal"), SHA_NORMAL)
	assert_eq(_contar(_normal, PAINEL), 0, "nada do Elétrico no Normal")


func test_nao_e_troca_de_textura() -> void:
	var diferentes := 0
	for p: Vector3i in _mapa:
		if not _normal.has(p):
			diferentes += 1
	for p: Vector3i in _normal:
		if not _mapa.has(p):
			diferentes += 1
	gut.p("F023_VOLUME_DIFERENTE=%d" % diferentes)
	assert_gt(diferentes, 3000, "volumetria própria")
	assert_gt(_contar(_mapa, CASCATA_ENERGIA), 150, "cascatas de energia")
	assert_gt(_contar(_mapa, 43), 100, "cascatas de água nas fachadas")
	assert_gt(_contar(_mapa, FAIXA), 1000, "faixas luminosas")
	## Bobinas de energia: hastes pretas com cintas amarelas na praça (planta).
	var bobinas := 0
	for x: int in [14, 40, 78, 104]:
		for y in range(2, 14):
			bobinas += 1 if _mapa.get(Vector3i(x, y, 3), 0) == AMARELO else 0
	assert_gt(bobinas, 8, "bobinas na praça")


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


func test_plataformas_do_otavio_e_do_bau() -> void:
	## Otávio: piso aceso no pé e cabeça livre; baú no piso da plataforma da 2ª etapa.
	assert_eq(_mapa.get(OTAVIO, 0), AMARELO, "plataforma sob o Otávio")
	assert_false(_mapa.has(OTAVIO + Vector3i(0, 1, 0)), "cabeça livre")
	assert_false(_mapa.has(OTAVIO + Vector3i(0, 2, 0)), "cabeça livre")
	assert_eq(_mapa.get(BAU, 0), AMARELO, "plataforma sob o baú")
	assert_eq(_mapa.get(BAU + Vector3i(0, 1, 0), 0), 8, "baú no lugar")


func test_peca_propria_do_portal() -> void:
	## Bobinas altas dos dois lados da guarita e o arco de energia por cima.
	var amarelo := 0
	var arco := 0
	for y in range(2, 24):
		amarelo += 1 if _mapa.get(Vector3i(4, y, 163), 0) == AMARELO else 0
		amarelo += 1 if _mapa.get(Vector3i(22, y, 163), 0) == AMARELO else 0
	for x in range(5, 22):
		for y in range(20, 23):
			arco += 1 if _mapa.get(Vector3i(x, y, 163), 0) == FAIXA else 0
	assert_gt(amarelo, 8, "bobinas do portal")
	assert_gt(arco, 12, "arco de energia")


## Busca a pé (a do PlantaGinasio.alcancaveis) sem pisar em painel de energia
## dentro das zonas de retorno: o caminho da porta ao Otávio, ao baú e à arena
## existe só por cima das pontes luminosas.
func _alcance_sem_paineis(abertos: Array) -> Dictionary:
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


## false = é painel de energia (volta à largada, não segue daqui).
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


func test_caminho_sem_paineis_ate_otavio_o_bau_e_a_arena() -> void:
	var otavio: Dictionary = {}
	var lider: Dictionary = {}
	for n: Dictionary in _c["npcs"]:
		if String(n.get("arena", "")).ends_with("_otavio"):
			otavio = n
		elif String(n.get("arena", "")).begins_with("ginasio_"):
			lider = n
	## Só o portão do 1º treinador (Elisa) aberto: o Otávio fica na Usina, a 6 de altura.
	var fechado := _alcance_sem_paineis([PlantaGinasio.portoes(LUGAR)[0]["abre"]])
	var po: Array = otavio["pos"]
	assert_true(_perto(fechado, Vector3i(int(po[0]), int(otavio["altura"]), int(po[1]))), "Otávio")
	## A 2ª etapa (além do portão 2) só vale depois da vitória sobre o Otávio.
	var etapa_2 := Rect2i(35, 97, 32, 50)
	var entrou := 0
	for q: Vector3i in fechado:
		entrou += 1 if etapa_2.has_point(Vector2i(q.x, q.z)) else 0
	assert_eq(entrou, 0, "2ª etapa fechada até a vitória sobre o Otávio")
	var abertos: Array = []
	for portao: Dictionary in PlantaGinasio.portoes(LUGAR):
		abertos.append(portao["abre"])
	var aberto := _alcance_sem_paineis(abertos)
	assert_true(_perto(aberto, BAU), "baú do percurso")
	var pd: Array = lider["pos"]
	assert_true(_perto(aberto, Vector3i(int(pd[0]), int(lider["altura"]), int(pd[1]))), "arena")
	for l: Vector3i in [Vector3i(8, 2, 99), Vector3i(37, 2, 102)]:
		assert_true(aberto.has(l), "largada alcançável %s" % l)


func test_sem_ponte_nao_ha_caminho_sem_pulo_no_painel() -> void:
	## O percurso só tem passagem pelas pontes: com os painéis proibidos a busca
	## não chega à 2ª etapa nem ao baú se a ponte leste da largada for cortada.
	var cortada := _mapa.duplicate()
	for x in range(18, 24):
		for z in range(100, 102):
			cortada[Vector3i(x, 2, z)] = PAINEL
	var antes := _mapa
	_mapa = cortada
	var abertos: Array = []
	for portao: Dictionary in PlantaGinasio.portoes(LUGAR):
		abertos.append(portao["abre"])
	var sem := _alcance_sem_paineis(abertos)
	_mapa = antes
	assert_false(_perto(sem, BAU), "ponte cortada: o baú fica longe")
