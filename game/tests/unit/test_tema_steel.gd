extends GutTest
## F-029 (Consolidação 2): ginásio Metal. O tema data/campanha/temas/steel.json e a
## cenografia core/campanha/temas/tema_steel.gd fazem do monumental de Metal (mesmo
## traçado e medidas do Normal) um ginásio próprio: fortaleza de aço com emblema
## de engrenagem, chaminés, cascatas azuis e o percurso M1+M2 (esteiras sobre um
## fosso de fluido azul: caiu, volta à largada; três elevadores verticais, M2,
## levam à plataforma da Vera e à passarela elevada da 2ª etapa). Montado no
## mundo de teste (MundoTeste, lugar do Normal); o mundo real, o save e o Ginásio
## Normal não mudam.

const TIPO: String = "steel"
const LUGAR: String = "normal"
const TEMA: String = "res://data/campanha/temas/steel.json"
const MONUMENTAL: String = "res://data/campanha/monumentais/ginasio_steel.json"
const CENOGRAFIA: String = "res://core/campanha/temas/tema_steel.gd"
const SHA_NORMAL: String = "88686841fc0d68adab58cf94aa6dee01994b56ac3fef2cecd473b4a5c7f07d6a"
const MAX_TOCHAS: int = 11
const TOCHA: int = 9
const AGUA: int = 16
const CASCATA: int = 43
const FAIXA: int = 46
const PRETO: int = 36
const MARMORE: int = 77
const PLACA: int = 78
const ARDOSIA: int = 82
const VERMELHO: int = 34
const BRANCO: int = 35
## Percurso do traçado (planta): interior x 3..66, z 97..146; divisória em x 34.
const PERCURSO := Rect2i(3, 97, 64, 50)
## Pé da Vera (plataforma do E1) e do baú do percurso (planta).
const VERA := Vector3i(12, 8, 113)
const BAU := Vector3i(57, 8, 111)
## Elevadores: [probe no chão (bloco de apoio), célula na plataforma alta].
const LIGACOES: Array = [
	[Vector3i(12, 2, 123), Vector3i(12, 8, 119)],
	[Vector3i(48, 2, 139), Vector3i(52, 8, 139)],
	[Vector3i(60, 2, 137), Vector3i(58, 8, 139)],
]

var _mapa: Dictionary = {}
var _normal: Dictionary = {}
var _c: Dictionary = {}
var _com_elevadores: bool = true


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
	assert_eq(int((t["emblema"] as Dictionary).get("branco", 0)), MARMORE)
	assert_eq(int((t["emblema"] as Dictionary).get("aro", 0)), FAIXA)
	assert_true((t["emblema"] as Dictionary).has("estandarte_grande"), "estandarte de engrenagem")
	assert_eq(String((t["geradores"] as Dictionary).get("torre", "")), "ameias")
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
		assert_true(_tem_id(r["perigo"], AGUA), "o fluido (água) é perigo")
	assert_eq(com_retorno, 2, "uma largada para cada etapa do percurso")
	var p := _ambiente("percurso")
	assert_false(p.has("piscinas"), "sem piscinas do Normal")
	var moveis: Array = p.get("moveis", [])
	assert_eq(moveis.size(), 3, "três elevadores")
	for mv: Dictionary in moveis:
		assert_true(mv.has("altura_ate"), "M2: plataforma vertical")
		assert_eq(mv["de"], mv["ate"], "sobe e desce no mesmo lugar")
		assert_eq(int(mv["altura"]), 0, "de baixo: ao nível do piso")
		assert_eq(int(mv["altura_ate"]), 6, "até o nível das plataformas altas")


func test_percurso_de_fosso_esteiras_e_pocos() -> void:
	var e := int(_c["elevacao"])
	var fluido := 0
	var placas := 0
	for p: Vector3i in _mapa:
		if p.y != e or not PERCURSO.has_point(Vector2i(p.x, p.z)):
			continue
		fluido += 1 if _mapa[p] == AGUA else 0
		placas += 1 if _mapa[p] == PLACA else 0
	gut.p("F029_FLUIDO=%d PLACAS=%d" % [fluido, placas])
	assert_gt(fluido, 1200, "fosso de fluido")
	assert_gt(placas, 200, "esteiras e passarelas de placa")
	assert_eq(_contar(_mapa, VERMELHO, PERCURSO), 0, "sem plataformas do Normal")
	assert_eq(_contar(_mapa, BRANCO, PERCURSO), 0, "sem plataformas do Normal")
	for amb: Dictionary in _c["ambientes"]:
		if not amb.has(GinasioFisico.CHAVE_RETORNO):
			continue
		var l: Array = amb[GinasioFisico.CHAVE_RETORNO]["largada"]
		var q := Vector3i(int(l[0]), e, int(l[1]))
		assert_true(_mapa.has(q), "largada tem chão")
		assert_ne(_mapa.get(q, AGUA), AGUA, "largada segura")
		var r := GinasioFisico.retorno_do_percurso(_c, Vector2i(q.x, q.z), AGUA, 0)
		assert_false(r.is_empty(), "M1 no fluido")


func test_pocos_dos_elevadores_livres_e_com_saidas() -> void:
	var e := int(_c["elevacao"])
	var moveis: Array = _ambiente("percurso")["moveis"]
	for i in range(moveis.size()):
		var mv: Dictionary = moveis[i]
		var x0 := int((mv["de"] as Array)[0])
		var z0 := int((mv["de"] as Array)[1])
		for x in range(x0, x0 + 3):
			for z in range(z0, z0 + 3):
				## Sem piso no nível do chão e fluido um bloco abaixo: quem entra com a
				## plataforma fora do lugar cai e volta à largada, nunca fica preso.
				assert_false(_mapa.has(Vector3i(x, e, z)), "poço sem piso %d,%d" % [x, z])
				assert_eq(_mapa.get(Vector3i(x, e - 1, z), 0), AGUA, "fluido no fundo do poço")
				for y in range(e + 1, e + 10):
					assert_false(_mapa.has(Vector3i(x, y, z)), "poço livre %d,%d,%d" % [x, y, z])
		## Saída de baixo (esteira no piso) e de cima (plataforma a 6 do piso).
		var baixo: Vector3i = LIGACOES[i][0]
		var alto: Vector3i = LIGACOES[i][1]
		assert_true(_mapa.has(baixo), "saída de baixo %s" % baixo)
		assert_ne(_mapa.get(baixo, AGUA), AGUA, "saída de baixo seca")
		assert_true(_mapa.has(alto), "saída de cima %s" % alto)
		assert_false(_mapa.has(alto + Vector3i.UP), "cabeça livre na saída de cima")
		## Sob a plataforma alta é fosso: não há atalho a pé por baixo dela.
		assert_eq(_mapa.get(Vector3i(alto.x, e, alto.z), AGUA), AGUA, "fosso sob a plataforma")


func test_emblema_de_engrenagem_na_fachada_e_na_arena() -> void:
	var branco := 0
	var preto := 0
	for x in range(51, 68):
		for y in range(11, 28):
			var id := int(_mapa.get(Vector3i(x, y, 10), 0))
			branco += 1 if id == MARMORE else 0
			preto += 1 if id == PRETO else 0
	assert_gt(branco, 40, "engrenagem branca na fachada")
	assert_gt(preto, 60, "fundo preto na fachada")
	var faixa := 0
	for x in range(52, 67):
		if int(_mapa.get(Vector3i(x, 19, 10), 0)) == MARMORE:
			faixa += 1
	assert_lt(faixa, 12, "sem a faixa da Poké Bola")
	assert_gt(_contar(_mapa, MARMORE, Rect2i(82, 156, 19, 19)), 20, "engrenagem no piso da arena")


func test_paleta_de_aco_sem_vermelho_fora_do_centro() -> void:
	assert_gt(_contar(_mapa, ARDOSIA), 3000, "ardósia")
	assert_gt(_contar(_mapa, PLACA), 1500, "placas de metal")
	assert_gt(_contar(_mapa, 89), 200, "telhado preto")
	assert_eq(_contar(_mapa, 38, PERCURSO, 20), 0, "sem forro de tábua escura marrom")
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
	assert_eq(_contar(_normal, MARMORE, Rect2i(82, 156, 19, 19)), 0, "nada do Metal no Normal")


func test_nao_e_troca_de_textura() -> void:
	var diferentes := 0
	for p: Vector3i in _mapa:
		if not _normal.has(p):
			diferentes += 1
	for p: Vector3i in _normal:
		if not _mapa.has(p):
			diferentes += 1
	gut.p("F029_VOLUME_DIFERENTE=%d" % diferentes)
	assert_gt(diferentes, 3000, "volumetria própria")
	assert_gt(_contar(_mapa, CASCATA), 250, "cascatas azuis (tubos de energia e fachadas)")
	assert_gt(_contar(_mapa, FAIXA), 1000, "faixas luminosas")
	## Chaminés de vapor na praça (planta): cintas laranja no fuste.
	var chamines := 0
	for x: int in [14, 40, 78, 104]:
		for y in range(2, 14):
			chamines += 1 if _mapa.get(Vector3i(x, y, 3), 0) == FAIXA else 0
	assert_gte(chamines, 8, "chaminés na praça")
	## Engrenagens de relevo nas paredes de fora (laterais): dentes de ardósia.
	assert_gt(_contar(_mapa, PLACA, Rect2i(0, 10, 2, 170)), 40, "engrenagens nas laterais")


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


func test_plataformas_da_vera_e_do_bau() -> void:
	## Vera: piso de placa no pé e cabeça livre; baú no piso do mirante da 2ª etapa.
	assert_true(_mapa.get(VERA, 0) in [PLACA, 33], "plataforma sob a Vera")
	assert_false(_mapa.has(VERA + Vector3i(0, 1, 0)), "cabeça livre")
	assert_false(_mapa.has(VERA + Vector3i(0, 2, 0)), "cabeça livre")
	assert_true(_mapa.get(BAU, 0) in [PLACA, 33], "plataforma sob o baú")
	assert_eq(_mapa.get(BAU + Vector3i(0, 1, 0), 0), 8, "baú no lugar")
	## Guarda-corpo nas bordas das plataformas altas (cerca em y = e + 7).
	assert_gt(_contar(_mapa, 30, Rect2i(9, 108, 8, 12), 9), 15, "cerca na plataforma da Vera")
	assert_gte(_contar(_mapa, 30, Rect2i(52, 138, 7, 4), 9), 12, "cerca na passarela elevada")


func test_peca_propria_do_portal() -> void:
	## Chaminés altas dos dois lados da guarita e o arco de aço com a engrenagem.
	var faixa := 0
	var arco := 0
	for y in range(2, 24):
		faixa += 1 if _mapa.get(Vector3i(4, y, 163), 0) == FAIXA else 0
		faixa += 1 if _mapa.get(Vector3i(22, y, 163), 0) == FAIXA else 0
	for x in range(5, 22):
		for y in range(22, 24):
			arco += 1 if _mapa.get(Vector3i(x, y, 163), 0) in [PLACA, 33] else 0
	assert_gte(faixa, 8, "chaminés do portal")
	assert_gt(arco, 12, "arco de aço")
	assert_gt(_contar(_mapa, PLACA, Rect2i(6, 160, 17, 6), 25), 30, "engrenagem sobre o arco")


## Busca a pé (a do PlantaGinasio.alcancaveis) sem cair no fluido dentro das zonas
## de retorno. Com "elevadores", cada poço liga a saída de baixo à de cima (M2: o
## elevador leva quem espera nele; aqui só se confere que as duas saídas existem
## e se tocam com a plataforma).
func _alcance_sem_fluido(abertos: Array, elevadores: bool) -> Dictionary:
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


## false = é fluido (volta à largada, não segue daqui).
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


func test_caminho_ate_vera_o_bau_e_a_arena_com_elevadores() -> void:
	var vera := _npc("intermediario_", "_vera")
	var lider := _npc("ginasio_", "")
	## Só o portão do 1º treinador (Igor) aberto: a Vera fica na plataforma do E1, a 6 de altura.
	var fechado := _alcance_sem_fluido([PlantaGinasio.portoes(LUGAR)[0]["abre"]], true)
	var po: Array = vera["pos"]
	assert_true(_perto(fechado, Vector3i(int(po[0]), int(vera["altura"]), int(po[1]))), "Vera")
	## A 2ª etapa (além do portão 2) só vale depois da vitória sobre a Vera.
	var etapa_2 := Rect2i(35, 97, 32, 50)
	var entrou := 0
	for q: Vector3i in fechado:
		entrou += 1 if etapa_2.has_point(Vector2i(q.x, q.z)) else 0
	assert_eq(entrou, 0, "2ª etapa fechada até a vitória sobre a Vera")
	var aberto := _alcance_sem_fluido(_todos_os_portoes(), true)
	assert_true(_perto(aberto, BAU), "baú do percurso")
	assert_true(_perto(aberto, Vector3i(64, 2, 113)), "pad do portão 3")
	var pd: Array = lider["pos"]
	assert_true(_perto(aberto, Vector3i(int(pd[0]), int(lider["altura"]), int(pd[1]))), "arena")
	for l: Vector3i in [Vector3i(8, 2, 99), Vector3i(37, 2, 102)]:
		assert_true(aberto.has(l), "largada alcançável %s" % l)
	## A passarela elevada só se atravessa pelos dois elevadores (E2 sobe, E3 desce).
	assert_true(aberto.has(Vector3i(55, 8, 139)), "passarela elevada alcançável")


func test_sem_elevadores_nao_ha_caminho() -> void:
	## M2 é obrigatório: sem os elevadores a Vera e o portão 3 ficam fora do alcance
	## a pé (a escada do mirante do baú é a única subida, e não leva ao portão).
	var vera := _npc("intermediario_", "_vera")
	var sem := _alcance_sem_fluido(_todos_os_portoes(), false)
	var po: Array = vera["pos"]
	assert_false(_perto(sem, Vector3i(int(po[0]), int(vera["altura"]), int(po[1]))), "Vera")
	assert_false(_perto(sem, Vector3i(64, 2, 113)), "pad do portão 3")
	assert_true(_perto(sem, BAU), "o mirante do baú tem escada, sem elevador")


func test_ponte_cortada_isola_o_fim_do_percurso() -> void:
	## O percurso só tem passagem pelas esteiras: cortando a esteira leste da largada
	## a busca não chega à 2ª etapa nem ao baú.
	var cortada := _mapa.duplicate()
	for x in range(18, 24):
		for z in range(100, 102):
			cortada[Vector3i(x, 2, z)] = AGUA
	var antes := _mapa
	_mapa = cortada
	var sem := _alcance_sem_fluido(_todos_os_portoes(), true)
	_mapa = antes
	assert_false(_perto(sem, BAU), "esteira cortada: o baú fica longe")
