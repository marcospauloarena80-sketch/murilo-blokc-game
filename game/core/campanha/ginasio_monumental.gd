class_name GinasioMonumental
extends RefCounted
## Construção dos ginásios no formato "ambientes" (Missão 4, ADR-045): cada
## ambiente do JSON tem tipo e retângulo (x e z relativos, inclusivos) e este
## arquivo transforma isso em blocos. O Ginásio Normal usa este formato para
## reproduzir as referências visuais oficiais. Missão 4b (ADR-046): o exterior
## (GinasioExterior) fica no chão e o prédio sobe "elevacao" blocos sobre o
## embasamento. Expansão monumental (ADR-053): cada sala é um volume com
## pé-direito próprio ("altura"); as cascas de todas as salas saem primeiro
## (das mais baixas às mais altas, para a parede mais alta vencer na divisa) e
## depois, na ordem do JSON, o mobiliário (SalasNormal), as passagens, os
## pátios, a reserva da arena e as torres.
## Puro e determinístico: o resultado vai para o mesmo mapa Vector3i -> id que
## PlantaGinasio usa para os ginásios no formato antigo ("salas").

## Blocos de acabamento (data/blocks, ADR-045).
const GRAMA: int = 1
const TERRA: int = 2
const TRONCO: int = 4
const FOLHAS: int = 5
const TOCHA: int = 9
const CRISTAL: int = 12
const GELO: int = 14
const AMBAR: int = 15
const AGUA: int = 16
const MUDA: int = 17
const COGUMELO: int = 18
const TABUA: int = 23
const VIDRO: int = 24
const LAJE: int = 25
const CERCA: int = 30
const TIJOLO: int = 31
const CLARA: int = 32
const ESCURA: int = 33
const VERMELHO: int = 34
const BRANCO: int = 35
const PRETO: int = 36
const LANTERNA: int = 37
const MADEIRA: int = 38
const PRATELEIRA: int = 39
const ARMARIO: int = 40
const TELA: int = 41
## Exterior da Missão 4b (ADR-046).
const JANELA: int = 42
const CASCATA: int = 43
const FLORES: int = 44
const TELHA: int = 45
const FAIXA: int = 46
## Identidade arquitetônica (Missão G1, ADR-052; peças em PadraoNormal).
const TREPADEIRA: int = 47
const CORRENTE: int = 48
const PLACA: int = 49
const MEDALHAO: int = 50
## Mobiliário das salas da expansão (ADR-053).
const ARMARIO_EMBLEMA: int = 51
const ESPELHO: int = 52
const PIA: int = 53
const TOALHA: int = 54
const PRATELEIRA_BOLAS: int = 55
const CABIDE: int = 56
const MAQUINA_CURA: int = 57
const MAQUINA_VENDA: int = 58
const CRUZ: int = 59
const SETA: int = 60
## Peças parciais da identidade visual (ADR-054; desenho em ArquiteturaNormal).
const TELHA_LAJE: int = 61
const TELHA_ESCADA_N: int = 62
const TELHA_ESCADA_L: int = 63
const TELHA_ESCADA_S: int = 64
const TELHA_ESCADA_O: int = 65
const CLARA_LAJE: int = 66
const BALAUSTRE: int = 67
const CLARA_LAJE_ALTA: int = 68
## Telões da arena monumental (ADR-055).
const TELAO: int = 69
const TELAO_CLARO: int = 70

## Ambientes que ficam no chão (GinasioExterior); os outros são o prédio.
const EXTERIORES: Array[String] = ["praca", "embasamento"]
## Teto da planta: com o vilarejo no nível mais alto possível (y 38) o topo das
## bandeiras ainda cabe no chunk (80 de altura desde o ADR-054; antes 64 e 25).
const ALTURA_MAXIMA: int = 41

## Estandarte de 3 de largura, de cima para baixo: pano vermelho com o emblema
## (metade vermelha, faixa preta com o botão, metade branca) e a ponta em V.
const ESTANDARTE: Array[String] = ["RRR", "RRR", "RRR", "PBP", "BBB", "RRR", "R.R"]
## Estandarte monumental de 7 (hall e fachada, referência do hall): pano
## vermelho com o emblema inteiro dentro de um disco branco.
const ESTANDARTE_GRANDE: Array[String] = [
	"RRRRRRR",
	"RRRRRRR",
	"RRBBBRR",
	"RBPPPBR",
	"BPRRRPB",
	"BPPBPPB",
	"BPBBBPB",
	"RBPPPBR",
	"RRBBBRR",
	"RRRRRRR",
	"RRR.RRR",
	"RR...RR",
]

## Retângulo do prédio (as torres sabem qual face dá para fora).
static var _predio := Rect2i()
## Ganchos de tema (F-002, TemaGinasio): vazios fora de gerar() e sem "tema".
static var _tema: Dictionary = {}
static var _cores: Dictionary = {}
## Desenho do emblema do tipo (F0a parte 3): cor_do_emblema(u, v, raio) do
## script do tema; vazio = Poké Bola nas cores do tema.
static var _desenho: Callable = Callable()
## Dentro de um ambiente preservado (Centro Pokémon): Poké Bola e cores do Normal.
static var _preservando: bool = false


static func gerar(c: Dictionary, mapa: Dictionary) -> void:
	_tema = TemaGinasio.de(c)
	_cores = TemaGinasio.cores_do_emblema(_tema)
	_desenho = TemaGinasio.desenho_do_emblema(_tema)
	_gerar(c, mapa)
	_tema = {}
	_cores = {}
	_desenho = Callable()


static func _gerar(c: Dictionary, mapa: Dictionary) -> void:
	var elevacao := int(c.get("elevacao", 0))
	_predio = Rect2i()
	var volumes: Array = []
	for a: Dictionary in c.get("ambientes", []):
		if String(a["tipo"]) == "embasamento":
			_predio = ret(a["predio"])
		if SalasNormal.SALAS.has(String(a["tipo"])):
			volumes.append(a)
	var predio: Dictionary = {}
	## Cascas primeiro, das mais baixas às mais altas: na parede de divisa a
	## sala mais alta vence, e o mobiliário vem depois, por cima.
	var ordem := volumes.duplicate()
	ordem.sort_custom(
		func(p: Dictionary, q: Dictionary) -> bool: return int(p["altura"]) < int(q["altura"])
	)
	for a: Dictionary in ordem:
		SalasNormal.casca(a, predio, volumes)
	var preservados: Array = TemaGinasio.ambientes_preservados(_tema)
	for a: Dictionary in c.get("ambientes", []):
		if EXTERIORES.has(String(a["tipo"])):
			_gerar_exterior(a, mapa, elevacao)
		else:
			_preservando = preservados.has(String(a["tipo"]))
			_gerar_predio(a, predio, elevacao)
			_preservando = false
	## Placas de sinalização no plano das paredes internas (ADR-052).
	for sinal: Dictionary in c.get("sinalizacao", []):
		PadraoNormal.placa(predio, sinal)
	_acabamentos(c, predio)
	for pos: Vector3i in predio:
		mapa[pos + Vector3i(0, elevacao, 0)] = predio[pos]
	## Tema (F-002): cenografia do tipo por cima e, por último, o remapeamento.
	if not _tema.is_empty():
		TemaGinasio.cenografia(_tema, c, mapa)
		TemaGinasio.remapear(_tema, mapa, c)
	## Copas e beirais que passariam da borda do terreno ficam de fora.
	var limite := Rect2i(0, 0, int(c["largura"]), int(c["profundidade"]))
	for pos: Vector3i in mapa.keys():
		if pos.y < 0 or pos.y > ALTURA_MAXIMA or not limite.has_point(Vector2i(pos.x, pos.z)):
			mapa.erase(pos)


## Acabamentos de fora que dependem da sala (ADR-054): emblema e estandartes
## em relevo, um bloco fora das fachadas laterais da Loja e do Centro (o plano
## da parede tem as placas de dentro), e a Pokébola deitada no telhado
## da recepção, em volta da claraboia (vista superior).
static func _acabamentos(c: Dictionary, m: Dictionary) -> void:
	for a: Dictionary in c.get("ambientes", []):
		var r := ret(a)
		var meio := r.position.y + r.size.y / 2
		var lados: Array = [r.position.y + 6, r.end.y - 9]
		match String(a["tipo"]):
			"loja":
				ArquiteturaNormal.fachada_lateral(m, r.position.x - 1, meio, 8, lados)
			"centro_pokemon":
				ArquiteturaNormal.fachada_lateral(m, r.end.x, meio, 8, lados)
			"recepcao":
				var claraboia := ret(a["claraboias"][0])
				ArquiteturaNormal.pokebola_no_telhado(m, claraboia, int(a["altura"]) + 2, 10)


static func _gerar_exterior(a: Dictionary, mapa: Dictionary, elevacao: int) -> void:
	var r := ret(a)
	if _despachar(a, r, mapa, elevacao):
		return
	match String(a["tipo"]):
		"praca":
			GinasioExterior.praca(a, r, mapa)
		"embasamento":
			GinasioExterior.embasamento(a, r, mapa, elevacao)


static func _gerar_predio(a: Dictionary, mapa: Dictionary, elevacao: int) -> void:
	var r := ret(a)
	if _despachar(a, r, mapa, elevacao):
		return
	match String(a["tipo"]):
		"hall":
			SalasNormal.hall(a, r, mapa, elevacao)
		"recepcao":
			SalasNormal.recepcao(a, r, mapa)
		"loja":
			SalasNormal.loja(a, r, mapa)
		"centro_pokemon":
			SalasNormal.centro_pokemon(a, r, mapa)
		"corredor":
			SalasNormal.corredor(a, r, mapa)
		"percurso":
			SalasNormal.percurso(a, r, mapa)
		"vestiario":
			SalasNormal.vestiario(a, r, mapa)
		"portal":
			SalasNormal.portal(a, r, mapa)
		"arena_monumental":
			ArenaNormal.arena(a, r, mapa)
		"passagem":
			SalasNormal.passagem(a, r, mapa)
		"patio":
			GinasioExterior.patio(a, r, mapa)
		"reserva":
			GinasioExterior.reserva(a, r, mapa)
		"torre":
			_torre(r, int(a.get("base", 10)), int(a.get("topo", 17)), mapa)
		"torre_monumental":
			ArquiteturaNormal.torre_monumental(mapa, r, Vector2i(0, -1))


## Retângulo do prédio da geração em curso (F-005: o kit de torres sabe qual
## face da torre dá para fora).
static func predio() -> Rect2i:
	return _predio


## Tema da geração em curso (vazio fora de gerar()); F-008 (portal temático).
static func tema_atual() -> Dictionary:
	return _tema


## Roda f com as cores do emblema do tema (peças fora de gerar(), como o
## portal temático, F-008) e devolve o estado de antes.
static func com_tema(tema: Dictionary, f: Callable) -> void:
	var tema_antes := _tema
	var cores_antes := _cores
	var desenho_antes := _desenho
	_tema = tema
	_cores = TemaGinasio.cores_do_emblema(tema)
	_desenho = TemaGinasio.desenho_do_emblema(tema)
	f.call()
	_tema = tema_antes
	_cores = cores_antes
	_desenho = desenho_antes


## Despacho por gerador/estilo do tema (F-002): true = o gerador do tema fez.
static func _despachar(a: Dictionary, r: Rect2i, mapa: Dictionary, elevacao: int) -> bool:
	var g := TemaGinasio.gerador(_tema, a)
	if not g.is_valid():
		return false
	g.call(a, r, mapa, elevacao)
	return true


## Cor do emblema sob o tema (sem tema ou no Centro Pokémon, a própria).
static func _cor(id: int) -> int:
	if _preservando:
		return id
	return int(_cores.get(id, id))


## Cor do emblema sob o tema, para peças de fora (ArquiteturaNormal).
static func cor(id: int) -> int:
	return _cor(id)


## Desenho do emblema do tipo ativo (fora do Centro Pokémon); vazio = Poké Bola.
static func desenho_do_tipo() -> Callable:
	return Callable() if _preservando else _desenho


## Retângulo do ambiente: Rect2i com x/z inclusivos (position = x0, z0).
static func ret(a: Dictionary) -> Rect2i:
	var x: Array = a["x"]
	var z: Array = a["z"]
	return Rect2i(int(x[0]), int(z[0]), int(x[1]) - int(x[0]) + 1, int(z[1]) - int(z[0]) + 1)


# --- primitivas ---------------------------------------------------------------


static func caixa(
	m: Dictionary, x0: int, x1: int, y0: int, y1: int, z0: int, z1: int, id: int
) -> void:
	for x in range(x0, x1 + 1):
		for y in range(y0, y1 + 1):
			for z in range(z0, z1 + 1):
				m[Vector3i(x, y, z)] = id


static func limpar(m: Dictionary, x0: int, x1: int, y0: int, y1: int, z0: int, z1: int) -> void:
	for x in range(x0, x1 + 1):
		for y in range(y0, y1 + 1):
			for z in range(z0, z1 + 1):
				m.erase(Vector3i(x, y, z))


## Cor do emblema no ponto (u, v) a partir do centro, raio raio (v > 0 é a
## metade vermelha). -1 = fora do círculo. Com desenho do tipo (F0a parte 3),
## a cor vem dele, sem recolorir depois na cenografia.
static func _cor_do_emblema(u: int, v: int, raio: int) -> int:
	var d := Vector2(u, v).length()
	if d > raio + 0.5:
		return -1
	var desenho := desenho_do_tipo()
	if desenho.is_valid():
		return int(desenho.call(u, v, raio))
	var botao := maxi(1, raio / 3)
	if d > raio - 0.5:
		return _cor(PRETO)
	if d <= botao - 0.5:
		return _cor(BRANCO)
	if d <= botao + 0.5 or absi(v) == 0:
		return _cor(PRETO)
	return _cor(VERMELHO) if v > 0 else _cor(BRANCO)


## Emblema em pé no plano z (largura em x, altura em y) ou, ao_longo_de_z, no
## plano x (largura em z).
static func emblema_em_pe(
	m: Dictionary, cu: int, cy: int, plano: int, raio: int, ao_longo_de_z: bool = false
) -> void:
	for u in range(-raio, raio + 1):
		for v in range(-raio, raio + 1):
			var id := _cor_do_emblema(u, v, raio)
			if id < 0:
				continue
			if ao_longo_de_z:
				m[Vector3i(plano, cy + v, cu + u)] = id
			else:
				m[Vector3i(cu + u, cy + v, plano)] = id


## Emblema deitado no nível y; a metade vermelha fica para o z maior.
static func emblema_deitado(m: Dictionary, cx: int, cz: int, y: int, raio: int) -> void:
	for u in range(-raio, raio + 1):
		for v in range(-raio, raio + 1):
			var id := _cor_do_emblema(u, v, raio)
			if id >= 0:
				m[Vector3i(cx + u, y, cz + v)] = id


## Estandarte com o topo em y_topo, a partir de "a" (x no plano z, ou z no
## plano x quando ao_longo_de_z). "corte" pula as primeiras linhas (mais curto
## sobre passagens); "desenho" é ESTANDARTE (3 de largura) ou ESTANDARTE_GRANDE.
static func estandarte(
	m: Dictionary,
	a: int,
	y_topo: int,
	plano: int,
	ao_longo_de_z: bool = false,
	corte: int = 0,
	desenho: Array[String] = ESTANDARTE
) -> void:
	if not _tema.is_empty():
		desenho = TemaGinasio.desenho_estandarte(_tema, desenho)
	for linha in range(corte, desenho.size()):
		var texto := desenho[linha]
		for k in range(texto.length()):
			var ch := texto[k]
			if ch == ".":
				continue
			var id := _cor(VERMELHO)
			if ch == "P":
				id = _cor(PRETO)
			elif ch == "B":
				id = _cor(BRANCO)
			var y := y_topo - linha + corte
			if ao_longo_de_z:
				m[Vector3i(plano, y, a + k)] = id
			else:
				m[Vector3i(a + k, y, plano)] = id


## Emblema em pé com aro de friso aceso em volta (visível à noite), no plano z
## (largura em x) ou, ao_longo_de_z, no plano x (largura em z).
static func emblema_com_aro(
	m: Dictionary, cu: int, cy: int, plano: int, raio: int, ao_longo_de_z: bool = false
) -> void:
	for u in range(-raio - 1, raio + 2):
		for v in range(-raio - 1, raio + 2):
			var id := _cor_do_emblema(u, v, raio)
			if id < 0:
				var d := Vector2(u, v).length()
				if d > raio + 1.5:
					continue
				id = _cor(FAIXA)
			if ao_longo_de_z:
				m[Vector3i(plano, cy + v, cu + u)] = id
			else:
				m[Vector3i(cu + u, cy + v, plano)] = id


## Mastro com bandeira vermelha e branca (topo das torres).
static func _bandeira(m: Dictionary, x: int, y: int, z: int) -> void:
	m[Vector3i(x, y, z)] = CERCA
	m[Vector3i(x, y + 1, z)] = CERCA
	m[Vector3i(x + 1, y + 1, z)] = _cor(VERMELHO)
	m[Vector3i(x + 2, y + 1, z)] = _cor(VERMELHO)
	m[Vector3i(x + 1, y, z)] = _cor(BRANCO)
	m[Vector3i(x + 2, y, z)] = _cor(BRANCO)


static func arvore(m: Dictionary, x: int, z: int, altura: int) -> void:
	for y in range(1, altura + 1):
		m[Vector3i(x, y, z)] = TRONCO
	for dx in range(-2, 3):
		for dz in range(-2, 3):
			for dy in range(-1, 2):
				var canto := absi(dx) == 2 and absi(dz) == 2
				if canto or (dy == 1 and (absi(dx) == 2 or absi(dz) == 2)):
					continue
				var p := Vector3i(x + dx, altura + dy, z + dz)
				if not m.has(p) or m[p] == GRAMA:
					m[p] = FOLHAS
	m[Vector3i(x, altura + 2, z)] = FOLHAS


static func arvore_pequena(m: Dictionary, x: int, z: int) -> void:
	m[Vector3i(x, 1, z)] = MADEIRA
	m[Vector3i(x, 2, z)] = TRONCO
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[Vector3i(x + dx, 3, z + dz)] = FOLHAS
	m[Vector3i(x, 4, z)] = FOLHAS


## Vaso de planta: caixote de madeira e folhagem.
static func vaso(m: Dictionary, x: int, z: int) -> void:
	m[Vector3i(x, 1, z)] = MADEIRA
	m[Vector3i(x, 2, z)] = FOLHAS


## Lustre pendurado do teto (corrente e lanterna ou tocha na ponta).
static func lustre(m: Dictionary, x: int, z: int, y_teto: int, luz: int = LANTERNA) -> void:
	m[Vector3i(x, y_teto - 1, z)] = CORRENTE
	m[Vector3i(x, y_teto - 2, z)] = luz


# --- torres ---------------------------------------------------------------------


## Torre: cantos e faixas claras, tijolo, janelas acesas, o emblema com aro
## aceso na face lateral de fora, cornija com friso aceso, telhado de telha em
## degraus, lanterna e bandeira no alto. Sobre o telhado (base alta) ganha
## sacada com guarda-corpo de vidro; no chão do pátio, não.
static func _torre(r: Rect2i, base: int, topo: int, m: Dictionary) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	var cx := (x0 + x1) / 2
	var cz := (z0 + z1) / 2
	var face_x := x0 if x0 == _predio.position.x else x1
	for y in range(base, topo + 1):
		for x in range(x0, x1 + 1):
			for z in range(z0, z1 + 1):
				if x != x0 and x != x1 and z != z0 and z != z1:
					continue
				var canto := (x == x0 or x == x1) and (z == z0 or z == z1)
				var id := TIJOLO
				if canto or y == topo or y == base + 1:
					id = CLARA
				elif (absi(x - cx) <= 1 or absi(z - cz) <= 1) and y >= base + 3 and y <= topo - 2:
					id = JANELA if (x == cx or z == cz) else CLARA
				m[Vector3i(x, y, z)] = id
	emblema_com_aro(m, cz, topo - 3, face_x, 2, true)
	if base > 1:
		_sacada_da_torre(r, base, m)
	## Cornija com friso aceso por baixo e telhado de telha em degraus.
	for x in range(x0 - 1, x1 + 2):
		for z in range(z0 - 1, z1 + 2):
			var borda := x == x0 - 1 or x == x1 + 1 or z == z0 - 1 or z == z1 + 1
			m[Vector3i(x, topo + 1, z)] = CLARA if borda else TELHA
			if borda:
				m[Vector3i(x, topo, z)] = FAIXA
	## ADR-054: telhado piramidal escalonado (pavilhão de canto da vista superior).
	var y_lanterna := ArquiteturaNormal.telhado_piramide(m, r, topo + 2)
	m[Vector3i(cx, y_lanterna, cz)] = LANTERNA
	_bandeira(m, cx, y_lanterna + 1, cz)


## Sacada na base da torre: piso claro, guarda-corpo de vidro do lado de dentro
## do telhado e lanternas nos cantos.
static func _sacada_da_torre(r: Rect2i, base: int, m: Dictionary) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	var dentro := _predio.grow(-2)
	for x in range(x0 - 1, x1 + 2):
		for z in range(z0 - 1, z1 + 2):
			var fora := x == x0 - 1 or x == x1 + 1 or z == z0 - 1 or z == z1 + 1
			if not fora or not dentro.has_point(Vector2i(x, z)):
				continue
			m[Vector3i(x, base, z)] = CLARA
			m[Vector3i(x, base + 1, z)] = VIDRO
	for canto: Vector2i in [
		Vector2i(x0 - 1, z0 - 1),
		Vector2i(x1 + 1, z0 - 1),
		Vector2i(x0 - 1, z1 + 1),
		Vector2i(x1 + 1, z1 + 1)
	]:
		if dentro.has_point(canto):
			m[Vector3i(canto.x, base + 1, canto.y)] = LANTERNA
