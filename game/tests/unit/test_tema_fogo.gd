extends GutTest
## Piloto Fogo (Consolidação 2, F-011): tema data/campanha/temas/fire.json,
## cenografia core/campanha/temas/tema_fire.gd e o monumental gerado
## data/campanha/monumentais/ginasio_fire.json, montados no mundo de teste
## (MundoTeste, lugar do Normal). Castelo preto e vermelho, quedas de lava,
## emblema de chama, torres agulha e chaminé e percurso de lajes sobre lava
## (M1: pisou na lava, volta à largada). O Normal não muda (teste de ouro).

const TEMA: String = "res://data/campanha/temas/fire.json"
const MONUMENTAL: String = "res://data/campanha/monumentais/ginasio_fire.json"
const CENOGRAFIA: String = "res://core/campanha/temas/tema_fire.gd"
const SHA_NORMAL: String = "88686841fc0d68adab58cf94aa6dee01994b56ac3fef2cecd473b4a5c7f07d6a"
const MAGMA: int = 72
const CASCATA_LAVA: int = 103
const CHAMA: int = 107
const TIJOLO_VULCANICO: int = 108
const TELHA_PRETA: int = 89
const TOCHA: int = 9
const MAX_TOCHAS: int = 11
## Marcas do emblema (cores provisórias trocadas pela cenografia).
const MARCAS: Array[int] = [85, 86, 87]

var _fogo: Dictionary = {}  ## Vector3i -> id (planta do Fogo no mundo de teste)
var _normal: Dictionary = {}  ## Vector3i -> id (planta do Normal)
var _c: Dictionary = {}


func before_all() -> void:
	MundoTeste.definir("")
	_normal = _mapa(PlantaGinasio.blocos("normal"))
	MundoTeste.definir("fire")
	_c = PlantaGinasio.config("normal")
	_fogo = _mapa(PlantaGinasio.blocos("normal"))


func after_all() -> void:
	MundoTeste.definir("")


func _mapa(lista: Array) -> Dictionary:
	var m: Dictionary = {}
	for b: Dictionary in lista:
		m[b["pos"]] = int(b["id"])
	return m


func _json(caminho: String) -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	return d if d is Dictionary else {}


func _conta(m: Dictionary, id: int) -> int:
	var n := 0
	for p: Vector3i in m:
		if m[p] == id:
			n += 1
	return n


func _ambiente(tipo: String) -> Dictionary:
	for a: Dictionary in _c["ambientes"]:
		if String(a["tipo"]) == tipo:
			return a
	return {}


func test_tema_valido_com_materiais_emblema_e_torres() -> void:
	var t: Dictionary = _json(TEMA)["tema"]
	assert_eq(TemaGinasio.validar(t), PackedStringArray(), "tema válido")
	assert_gt((t["materiais"] as Dictionary).size(), 8, "mapa de materiais preenchido")
	assert_eq(String(t["geradores"]["torre"]), "agulha")
	assert_eq(String(t["geradores"]["torre_monumental"]), "chamine")
	assert_true((t["emblema"] as Dictionary).has("estandarte_grande"), "estandarte de chama")
	assert_true(ResourceLoader.exists(CENOGRAFIA), "cenografia do Fogo")
	assert_eq(TemaGinasio.caminho_cenografia(t), CENOGRAFIA)


func test_monumental_gerado_traz_o_tema_e_o_m1() -> void:
	var g := _json(MONUMENTAL)
	var t: Dictionary = _json(TEMA)["tema"].duplicate(true)
	t["tipo"] = "fire"
	assert_eq(JSON.stringify(g["tema"]), JSON.stringify(t), "tema do arquivo no monumental")
	## F0a parte 3: o gerador aplica os "ajustes_ambientes" do tema no JSON
	## gerado (antes a cenografia mexia na configuração montada).
	var com_retorno := 0
	for a: Dictionary in _c["ambientes"]:
		if not a.has(GinasioFisico.CHAVE_RETORNO):
			continue
		com_retorno += 1
		var r: Dictionary = a[GinasioFisico.CHAVE_RETORNO]
		assert_true(_tem_id(r["perigo"], MAGMA), "lava é perigo")
		var l: Array = r["largada"]
		assert_true(GinasioMonumental.ret(a).has_point(Vector2i(int(l[0]), int(l[1]))))
	assert_eq(com_retorno, 2, "uma largada para cada metade do percurso")


func test_nao_e_troca_de_textura() -> void:
	## Volume: células ocupadas num e vazias no outro (não só cor trocada).
	var diferentes := 0
	for p: Vector3i in _fogo:
		if not _normal.has(p):
			diferentes += 1
	for p: Vector3i in _normal:
		if not _fogo.has(p):
			diferentes += 1
	gut.p("F011_VOLUME_DIFERENTE=%d" % diferentes)
	assert_gt(diferentes, 3000, "volumetria própria")
	assert_gt(_conta(_fogo, TIJOLO_VULCANICO), 2000, "tijolo vulcânico")
	assert_gt(_conta(_fogo, TELHA_PRETA), 200, "telhado preto")
	assert_gt(_conta(_fogo, CASCATA_LAVA), 150, "quedas de lava")
	assert_gt(_conta(_fogo, CHAMA), 40, "braseiros")
	var centro := GinasioMonumental.ret(_ambiente("centro_pokemon"))
	var telha_normal := 0
	for p: Vector3i in _fogo:
		if _fogo[p] == GinasioMonumental.TELHA and not centro.has_point(Vector2i(p.x, p.z)):
			telha_normal += 1
	assert_eq(telha_normal, 0, "sem telha vermelha do Normal fora do Centro Pokémon")


func test_tochas_no_limite_da_web() -> void:
	var n := _conta(_fogo, TOCHA)
	gut.p("F011_TOCHAS=%d NORMAL=%d" % [n, _conta(_normal, TOCHA)])
	assert_true(n <= MAX_TOCHAS, "no máximo %d tochas de luz real" % MAX_TOCHAS)
	assert_true(n <= _conta(_normal, TOCHA), "nenhuma tocha a mais que o Normal")


func test_emblema_de_chama_e_centro_pokemon_preservado() -> void:
	var mostruario := MundoTeste.MOSTRUARIO
	for p: Vector3i in _fogo:
		if MARCAS.has(_fogo[p]) and _fogo[p] == 87:
			assert_true(mostruario.has_point(Vector2i(p.x, p.z)), "marca restante em %s" % p)
	## Centro Pokémon igual ao Normal (vermelho e branco) do piso para cima.
	var centro := GinasioMonumental.ret(_ambiente("centro_pokemon"))
	var e := int(_c["elevacao"])
	var iguais := 0
	var total := 0
	for p: Vector3i in _normal:
		if p.y >= e and centro.has_point(Vector2i(p.x, p.z)):
			total += 1
			if _fogo.get(p, -1) == _normal[p]:
				iguais += 1
	assert_gt(total, 0)
	assert_true(iguais * 100 >= total * 95, "Centro Pokémon preservado (%d/%d)" % [iguais, total])
	## Chama no piso da arena: o centro do campo não é mais o botão branco.
	var arena := _ambiente("arena_monumental")
	var campo := GinasioMonumental.ret(arena["campo"])
	var meio := Vector3i(int(arena["eixo"]), e, campo.position.y + campo.size.y / 2)
	assert_true([85, 86, 34].has(_fogo.get(meio, -1)), "chama no centro do campo")


## F0a parte 3: o JSON lê os ids como float (72.0); o GinasioFisico compara
## como inteiro, então a lava vinda do JSON devolve à largada.
func test_perigo_em_inteiros_para_o_m1() -> void:
	for amb: Dictionary in _c["ambientes"]:
		if amb.has(GinasioFisico.CHAVE_RETORNO):
			var r: Dictionary = amb[GinasioFisico.CHAVE_RETORNO]
			assert_true(_tem_id(r["perigo"], MAGMA))
			var l: Array = r["largada"]
			var rel := Vector2i(int(l[0]), int(l[1]))
			assert_false(GinasioFisico.retorno_do_percurso(_c, rel, MAGMA, 0).is_empty())


func _tem_id(ids: Array, id: int) -> bool:
	for x: Variant in ids:
		if int(x) == id:
			return true
	return false


func test_percurso_de_lava_e_largadas_seguras() -> void:
	var a := _ambiente("percurso")
	var d := GinasioMonumental.ret(a).grow(-1)
	var e := int(_c["elevacao"])
	var lava := 0
	for x in range(d.position.x, d.end.x):
		for z in range(d.position.y, d.end.y):
			if _fogo.get(Vector3i(x, e, z), -1) == MAGMA:
				lava += 1
	assert_gt(lava, d.size.x * d.size.y / 2, "piso de lava")
	for amb: Dictionary in _c["ambientes"]:
		if not amb.has(GinasioFisico.CHAVE_RETORNO):
			continue
		var l: Array = amb[GinasioFisico.CHAVE_RETORNO]["largada"]
		var p := Vector3i(int(l[0]), e, int(l[1]))
		assert_false([MAGMA, CASCATA_LAVA].has(_fogo.get(p, 0)), "largada segura")
		assert_true(_fogo.has(p), "largada tem chão")
		## Pisar na lava da metade devolve a uma largada.
		var r := GinasioFisico.retorno_do_percurso(_c, Vector2i(int(l[0]), int(l[1])), MAGMA, 0)
		assert_false(r.is_empty(), "M1 na lava")


## Busca a pé (a do PlantaGinasio.alcancaveis) sem pisar em perigo dentro das
## zonas de retorno: o caminho da porta à Lara e à arena existe sem lava.
func _alcance_sem_lava(abertos: Array) -> Dictionary:
	var g := PlantaGinasio._grade("normal", abertos)
	var porta: Array = _c["porta"]
	var inicio := Vector3i(int(porta[0]), 0, 0)
	var t := PlantaGinasio.tamanho("normal")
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
					## Na lava não se anda: o pulo por cima do vão vale.
					if _visitar(Vector3i(nx, ns, nz), visitados, fila):
						pisou = ns
					break
			if pisou >= p.y:
				continue
			for q: Vector3i in PlantaGinasio.pulos(g, p, dd, t):
				if not _visitar(q, visitados, fila):
					continue  ## caiu na lava
	return visitados


## false = é lava (volta à largada, não segue daqui).
func _visitar(q: Vector3i, visitados: Dictionary, fila: Array[Vector3i]) -> bool:
	if not (
		GinasioFisico
		. retorno_do_percurso(
			_c, Vector2i(q.x, q.z), _fogo.get(q, 0), _fogo.get(q + Vector3i.UP, 0)
		)
		. is_empty()
	):
		return false
	if not visitados.has(q):
		visitados[q] = true
		fila.append(q)
	return true


func _perto(alcance: Dictionary, alvo: Vector3i) -> bool:
	for q: Vector3i in alcance:
		if absi(q.x - alvo.x) + absi(q.z - alvo.z) <= 2 and absi(q.y - alvo.y) <= 1:
			if (
				GinasioFisico
				. retorno_do_percurso(_c, Vector2i(q.x, q.z), _fogo.get(q, 0), 0)
				. is_empty()
			):
				return true
	return false


func test_caminho_sem_lava_ate_lara_e_ate_a_arena() -> void:
	var lara: Dictionary = {}
	var lider: Dictionary = {}
	for n: Dictionary in _c["npcs"]:
		if String(n.get("arena", "")).ends_with("_lara"):
			lara = n
		elif String(n.get("arena", "")).begins_with("ginasio_"):
			lider = n
	## Só o portão do 1º treinador (Tiago) aberto: a Lara fica no alto da ilha 1.
	var fechado := _alcance_sem_lava([PlantaGinasio.portoes("normal")[0]["abre"]])
	var pl: Array = lara["pos"]
	assert_true(_perto(fechado, Vector3i(int(pl[0]), int(lara["altura"]), int(pl[1]))), "Lara")
	var abertos: Array = []
	for portao: Dictionary in PlantaGinasio.portoes("normal"):
		abertos.append(portao["abre"])
	var aberto := _alcance_sem_lava(abertos)
	var pd: Array = lider["pos"]
	assert_true(_perto(aberto, Vector3i(int(pd[0]), int(lider["altura"]), int(pd[1]))), "arena")


func test_normal_intacto() -> void:
	var sha := FileAccess.get_sha256(PlantaGinasio.PASTA % "normal")
	assert_eq(sha, SHA_NORMAL, "ginasio_normal.json sem mudança")
	assert_eq(_conta(_normal, TIJOLO_VULCANICO), 0, "nada do Fogo no Normal")
