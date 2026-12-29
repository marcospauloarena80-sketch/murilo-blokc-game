extends GutTest
## Arena monumental do Ginásio Normal (Missão ARENA-01, ADR-055), conferida na
## planta gerada: os blocos dos telões, o campo com a Pokébola deitada, as
## arquibancadas vermelhas e brancas com guarda-corpo de vidro e escadarias, a
## Pokébola monumental da parede principal, o túnel do líder fechado, os
## telões, os estandartes, as sacadas, a cobertura com claraboia, a luz sem
## tochas, a simetria no eixo e que a arena não mexe em nada fora dela.

const EIXO: int = 91
## Interior da arena (sem as paredes da casca) e retângulo do ambiente.
const INTERIOR: Rect2i = Rect2i(67, 153, 49, 26)
const AMBIENTE: Rect2i = Rect2i(66, 152, 51, 28)
const CORREDORES: Array[int] = [153, 154, 159, 165, 166, 172, 177, 178]
const FILEIRAS: int = 9

var _c: Dictionary
var _mapa: Dictionary = {}
var _elevacao: int


func before_all() -> void:
	_c = PlantaGinasio.config("normal")
	_elevacao = int(_c.get("elevacao", 0))
	for bloco: Dictionary in PlantaGinasio.blocos("normal"):
		_mapa[bloco["pos"]] = bloco["id"]


## id na altura y relativa ao piso do prédio (0 = ar).
func _no_piso(x: int, y: int, z: int) -> int:
	return int(_mapa.get(Vector3i(x, y + _elevacao, z), 0))


func _arena() -> Dictionary:
	for a: Dictionary in _c["ambientes"]:
		if a["tipo"] == "arena_monumental":
			return a
	return {}


func _conta(ids: Array, r: Rect2i) -> int:
	var n := 0
	for p: Vector3i in _mapa:
		if ids.has(_mapa[p]) and r.has_point(Vector2i(p.x, p.z)):
			n += 1
	return n


func test_blocos_do_telao() -> void:
	for id: int in [GinasioMonumental.TELAO, GinasioMonumental.TELAO_CLARO]:
		var b := BlockRegistry.get_block(id)
		assert_not_null(b, "bloco %d registrado" % id)
		if b == null:
			continue
		assert_gt(b.brilho, 0.0, "%s aceso" % b.nome)
		assert_eq(b.drop_id, "", "%s não dropa item" % b.nome)
		assert_gte(AtlasBlocos.indice(b.textura_lado), 0, "%s tem textura" % b.nome)
	assert_eq(BlockRegistry.get_block(GinasioMonumental.TELAO).nome, "Telão")


func test_ambiente_da_arena_atras_do_portal() -> void:
	var a := _arena()
	assert_false(a.is_empty(), "ambiente arena_monumental")
	if a.is_empty():
		return
	assert_eq(GinasioMonumental.ret(a), AMBIENTE, "retângulo da arena")
	var portal: Dictionary = {}
	for b: Dictionary in _c["ambientes"]:
		if b["tipo"] == "portal":
			portal = b
	var vao: Array = portal["portal"]["vao"]
	assert_eq(int(a["eixo"]), (int(vao[0]) + int(vao[1])) / 2, "eixo no meio do vão do Portal")
	assert_eq(
		GinasioMonumental.ret(portal).end.y - 1,
		AMBIENTE.position.y,
		"a arena começa na parede de fundo do Portal"
	)
	assert_eq(AMBIENTE.end.x - 1, 116, "encosta na divisa leste do prédio")
	assert_eq(AMBIENTE.end.y - 1, 179, "vai até o fundo do prédio")


func test_pokebola_no_piso_do_campo() -> void:
	assert_eq(_no_piso(EIXO, 0, 165), GinasioMonumental.BRANCO, "botão no centro")
	assert_eq(_no_piso(EIXO, 0, 168), GinasioMonumental.PRETO, "anel do botão")
	assert_eq(_no_piso(EIXO, 0, 170), GinasioMonumental.VERMELHO, "metade vermelha (líder)")
	assert_eq(_no_piso(EIXO, 0, 160), GinasioMonumental.BRANCO, "metade branca (entrada)")
	assert_eq(_no_piso(EIXO, 0, 174), GinasioMonumental.PRETO, "contorno")
	for x in range(84, 89):
		assert_eq(_no_piso(x, 0, 165), GinasioMonumental.PRETO, "faixa central em x %d" % x)
	## Contorno do campo e faixa vermelha com luz até as arquibancadas.
	assert_eq(_no_piso(79, 0, 160), GinasioMonumental.PRETO, "contorno oeste do campo")
	assert_eq(_no_piso(77, 0, 160), GinasioMonumental.VERMELHO, "faixa vermelha")
	assert_gt(_conta([GinasioMonumental.FAIXA], Rect2i(78, 153, 1, 26)), 6, "luz no piso")


func test_simetria_no_eixo() -> void:
	var diferentes := 0
	for x in range(INTERIOR.position.x, EIXO):
		for z in range(INTERIOR.position.y, INTERIOR.end.y):
			for y in range(0, 29):
				if _no_piso(x, y, z) != _no_piso(2 * EIXO - x, y, z):
					diferentes += 1
					if diferentes < 4:
						gut.p("assimetria em %s" % Vector3i(x, y, z))
	assert_eq(diferentes, 0, "interior espelhado no eixo")


func test_arquibancadas_em_degraus_vermelhos_e_brancos() -> void:
	var assentos := [GinasioMonumental.VERMELHO, GinasioMonumental.BRANCO]
	var degraus := [GinasioMonumental.FAIXA, GinasioMonumental.CLARA]
	for z in range(INTERIOR.position.y, INTERIOR.end.y):
		var corredor := CORREDORES.has(z)
		for f in range(FILEIRAS):
			for x: int in [75 - f, 2 * EIXO - 75 + f]:
				var topo := 2 + f
				var id := _no_piso(x, topo, z)
				assert_true(
					(degraus if corredor else assentos).has(id),
					"fileira %d em %s" % [f, Vector3i(x, topo, z)]
				)
				for y: int in [topo + 1, topo + 2]:
					assert_false(
						BlockRegistry.e_solido(_no_piso(x, y, z)),
						"cabeça livre em %s" % Vector3i(x, y, z)
					)
		## Pódio: guarda-corpo de vidro fora dos corredores, degrau de 1 nelas.
		for x: int in [76, 106]:
			if corredor:
				assert_eq(_no_piso(x, 1, z), GinasioMonumental.CLARA, "degrau do corredor")
				assert_eq(_no_piso(x, 2, z), 0, "corredor aberto")
			else:
				assert_eq(_no_piso(x, 3, z), GinasioMonumental.VIDRO, "vidro do pódio")


func test_pokebola_monumental_e_tunel_do_lider() -> void:
	var z := 179
	assert_eq(_no_piso(EIXO, 17, z), GinasioMonumental.BRANCO, "botão")
	assert_eq(_no_piso(EIXO, 22, z), GinasioMonumental.VERMELHO, "metade de cima vermelha")
	assert_eq(_no_piso(EIXO, 12, z), GinasioMonumental.BRANCO, "metade de baixo branca")
	assert_eq(_no_piso(EIXO, 26, z), GinasioMonumental.PRETO, "contorno")
	assert_eq(_no_piso(EIXO, 27, z), GinasioMonumental.FAIXA, "aro aceso")
	assert_gte(_conta([GinasioMonumental.LANTERNA], Rect2i(80, 178, 23, 1)), 7, "luz em volta")
	## Grade do túnel: em nenhuma coluna há vão de 2 blocos de altura.
	for x in range(88, 95):
		for y in range(1, 6):
			var livre := not BlockRegistry.e_solido(_no_piso(x, y, 178))
			var livre_acima := not BlockRegistry.e_solido(_no_piso(x, y + 1, 178))
			var cerca := _no_piso(x, y, 178) == GinasioMonumental.CERCA
			assert_false(livre and livre_acima and not cerca, "vão na grade em x %d y %d" % [x, y])
			assert_ne(_no_piso(x, y, 179), 0, "fundo do túnel fechado")
	## Estrado do André.
	assert_eq(_no_piso(EIXO, 1, 177), GinasioMonumental.VERMELHO, "tapete do estrado")


func test_teloes_nas_paredes_laterais() -> void:
	for x: int in [67, 115]:
		var telao := 0
		var simbolo := 0
		for z in range(159, 172):
			for y in range(14, 24):
				var id := _no_piso(x, y, z)
				if id == GinasioMonumental.TELAO:
					telao += 1
				elif id == GinasioMonumental.TELAO_CLARO:
					simbolo += 1
				else:
					fail_test("telão furado em %s" % Vector3i(x, y, z))
		assert_gt(telao, 80, "tela azul em x %d" % x)
		assert_gt(simbolo, 20, "símbolo no telão em x %d" % x)
		assert_eq(_no_piso(x, 20, 165), GinasioMonumental.TELAO_CLARO, "botão do símbolo")
		assert_eq(_no_piso(x, 13, 165), GinasioMonumental.MADEIRA, "moldura")


func test_estandartes_vermelhos_e_brancos() -> void:
	## Canto de cima e a faixa branca (4 linhas abaixo) de cada estandarte.
	var estreitos: Array[Vector3i] = [
		Vector3i(77, 25, 177),
		Vector3i(105, 25, 177),
		Vector3i(80, 22, 153),
		Vector3i(102, 22, 153),
		Vector3i(67, 22, 155),
		Vector3i(67, 22, 175),
		Vector3i(115, 22, 155),
		Vector3i(115, 22, 175),
	]
	for p: Vector3i in estreitos:
		assert_eq(_no_piso(p.x, p.y, p.z), GinasioMonumental.VERMELHO, "estandarte em %s" % p)
		var meio := p + (Vector3i(0, -4, 0))
		assert_eq(_no_piso(meio.x, meio.y, meio.z), GinasioMonumental.BRANCO, "branco em %s" % meio)
	for x: int in [68, 114]:
		assert_eq(_no_piso(x, 27, 178), GinasioMonumental.VERMELHO, "estandarte grande em x %d" % x)


func test_sacadas_com_vidro_e_jardineiras() -> void:
	for z in range(155, 176):
		assert_eq(_no_piso(69, 25, z), GinasioMonumental.VIDRO, "vidro da sacada oeste z %d" % z)
		assert_eq(_no_piso(113, 25, z), GinasioMonumental.VIDRO, "vidro da sacada leste z %d" % z)
	for x in range(67, 77):
		assert_eq(_no_piso(x, 14, 175), GinasioMonumental.VIDRO, "vidro da sacada do fundo")
	assert_gte(_conta([GinasioMonumental.FOLHAS], INTERIOR), 20, "jardineiras e árvores")
	assert_gte(_conta([GinasioMonumental.TREPADEIRA], INTERIOR), 10, "trepadeiras")


func test_cobertura_com_trelicas_e_claraboia() -> void:
	assert_ne(_no_piso(70, 29, 160), 0, "forro fechado fora da claraboia")
	assert_ne(_no_piso(EIXO, 29, 153), 0, "forro fechado na frente")
	assert_eq(_no_piso(90, 30, 164), 0, "claraboia aberta sobre o campo")
	assert_eq(_no_piso(86, 33, 158), GinasioMonumental.VIDRO, "vidro do lanternim")
	assert_eq(_no_piso(EIXO, 33, 165), GinasioMonumental.MADEIRA, "caixilho do lanternim")
	assert_eq(_no_piso(83, 30, 158), GinasioMonumental.VIDRO, "lateral de vidro do lanternim")
	for z: int in [157, 161, 165, 169, 173]:
		assert_eq(_no_piso(70, 27, z), GinasioMonumental.MADEIRA, "treliça em z %d" % z)
	var correntes := _conta([GinasioMonumental.CORRENTE], INTERIOR)
	assert_gte(correntes, 20, "lanternas penduradas")


func test_luz_sem_tochas() -> void:
	assert_eq(_conta([GinasioMonumental.TOCHA], AMBIENTE), 0, "sem tocha (OmniLight) na arena")
	assert_gte(_conta([GinasioMonumental.LANTERNA], INTERIOR), 40, "lanternas cúbicas")
	assert_gte(_conta([GinasioMonumental.FAIXA], INTERIOR), 60, "frisos acesos")


## A arena só mexe no próprio retângulo (crescido de 1: as paredes de divisa
## e o beiral do Portal, que deixa de ser de fora) e nas bordas do telhado do
## Portal, que agora encostam numa sala mais alta.
func test_arena_nao_mexe_fora_do_proprio_retangulo() -> void:
	var com := PlantaGinasio.config("normal").duplicate(true)
	var sem := com.duplicate(true)
	var ambientes: Array = sem["ambientes"]
	for i in range(ambientes.size() - 1, -1, -1):
		if ambientes[i]["tipo"] == "arena_monumental":
			ambientes.remove_at(i)
	var m_com: Dictionary = {}
	var m_sem: Dictionary = {}
	GinasioMonumental.gerar(com, m_com)
	GinasioMonumental.gerar(sem, m_sem)
	var permitido := AMBIENTE.grow(1)
	## Borda do telhado do Portal (x 76 a 106), até 3 para dentro, acima do forro dele.
	var telhado_do_portal := Rect2i(75, 149, 33, 4)
	var fora := 0
	var chaves := m_com.keys()
	chaves.append_array(m_sem.keys())
	for p: Vector3i in chaves:
		if m_com.get(p, 0) == m_sem.get(p, 0):
			continue
		var c := Vector2i(p.x, p.z)
		if permitido.has_point(c):
			continue
		if telhado_do_portal.has_point(c) and p.y >= 18 + _elevacao:
			continue
		fora += 1
		if fora < 5:
			gut.p("mudou fora da arena: %s %d -> %d" % [p, m_sem.get(p, 0), m_com.get(p, 0)])
	assert_eq(fora, 0, "nada fora da arena mudou")


# --- circulação -------------------------------------------------------------------


func _todos_os_portoes() -> Array:
	var abertos: Array = []
	for p: Dictionary in _c["portoes"]:
		abertos.append(p["abre"])
	return abertos


## y das posições é o do bloco pisado, relativo à praça (piso do prédio = 2).
func test_do_portal_ao_andre_e_as_arquibancadas_a_pe() -> void:
	var alc := PlantaGinasio.alcancaveis("normal", _todos_os_portoes())
	var piso := _elevacao
	for alvo: Vector3i in [
		Vector3i(EIXO, piso, 153),
		Vector3i(EIXO, piso, 165),
		Vector3i(EIXO, piso, 175),
		Vector3i(EIXO, piso + 1, 176),
		Vector3i(67, piso + 10, 165),
		Vector3i(115, piso + 10, 165),
		Vector3i(67, piso + 10, 177),
		Vector3i(70, piso + 7, 160),
	]:
		assert_true(alc.has(alvo), "alcança %s" % alvo)
	for longe: Vector3i in [
		Vector3i(68, piso + ArenaNormal.Y_SACADA_LATERAL, 165),
		Vector3i(70, piso + 13, 177),
		Vector3i(EIXO, piso + 6, 178),
	]:
		assert_false(alc.has(longe), "sacada/túnel cenográfico %s fora do alcance" % longe)
	for q: Vector3i in alc:
		if q.z >= 178 and q.z <= 179 and absi(q.x - EIXO) <= 3 and q.y > _elevacao:
			fail_test("dentro do túnel do líder em %s" % q)


## Sem a Helena vencida, ninguém chega à arena (a progressão continua valendo).
func test_sem_a_helena_a_arena_fica_fechada() -> void:
	var abertos := _todos_os_portoes()
	abertos.erase("intermediario_helena")
	for q: Vector3i in PlantaGinasio.alcancaveis("normal", abertos):
		if AMBIENTE.has_point(Vector2i(q.x, q.z)):
			fail_test("arena alcançável sem a Helena em %s" % q)
			return
	pass_test("arena fechada sem a Helena")


## De todo ponto alcançável da arena, sair andando para qualquer lado cai no
## máximo 3 blocos (queda segura do Player): ninguém despenca da arquibancada.
func test_nenhuma_queda_alta_na_arena() -> void:
	var altas: Array[String] = []
	for q: Vector3i in PlantaGinasio.alcancaveis("normal", _todos_os_portoes()):
		if not AMBIENTE.has_point(Vector2i(q.x, q.z)):
			continue
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n := Vector2i(q.x + d.x, q.z + d.y)
			var corpo_livre := true
			for y: int in [q.y + 1, q.y + 2]:
				corpo_livre = corpo_livre and not BlockRegistry.e_solido(_id(n.x, y, n.y))
			if not corpo_livre:
				continue
			var chao := q.y
			while chao >= 0 and not BlockRegistry.e_solido(_id(n.x, chao, n.y)):
				chao -= 1
			if q.y - chao > 3:
				altas.append("%s -> %s (%d)" % [q, n, q.y - chao])
	assert_eq(altas, [] as Array[String], "quedas de mais de 3 blocos")


func _id(x: int, y: int, z: int) -> int:
	return int(_mapa.get(Vector3i(x, y, z), 0))
