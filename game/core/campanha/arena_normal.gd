class_name ArenaNormal
extends RefCounted
## Arena monumental do Ginásio Normal (Missão ARENA-01, ADR-055), a partir da
## referência oficial: campo de pedra clara com a Pokébola deitada e faixas
## vermelhas e pretas, arquibancadas vermelhas e brancas com guarda-corpo de
## vidro e escadarias acesas, parede principal com a Pokébola monumental acesa
## acima do túnel do líder, telões azuis nas laterais, estandartes, sacadas com
## jardineiras e cobertura de treliças de madeira com claraboia elevada. A casca
## (paredes, forro e telhado) vem de SalasNormal.casca; aqui fica o interior.
## Tudo é simétrico no "eixo" (o meio do vão do Portal), com o André do lado
## oposto ao da entrada. Coordenadas como em GinasioMonumental: x e z da
## planta, y 0 = piso do prédio.

const CLARA := GinasioMonumental.CLARA
const ESCURA := GinasioMonumental.ESCURA
const TIJOLO := GinasioMonumental.TIJOLO
const VERMELHO := GinasioMonumental.VERMELHO
const BRANCO := GinasioMonumental.BRANCO
const PRETO := GinasioMonumental.PRETO
const LANTERNA := GinasioMonumental.LANTERNA
const FAIXA := GinasioMonumental.FAIXA
const MADEIRA := GinasioMonumental.MADEIRA
const VIDRO := GinasioMonumental.VIDRO
const CERCA := GinasioMonumental.CERCA
const FOLHAS := GinasioMonumental.FOLHAS
const TREPADEIRA := GinasioMonumental.TREPADEIRA
const CORRENTE := GinasioMonumental.CORRENTE
const TELAO := GinasioMonumental.TELAO
const TELAO_CLARO := GinasioMonumental.TELAO_CLARO

## Fileiras de cada arquibancada (a de trás fica junto à parede lateral).
const FILEIRAS: int = 9
const RAIO_POKEBOLA_PISO: int = 9
const RAIO_POKEBOLA_PAREDE: int = 9
const Y_POKEBOLA_PAREDE: int = 17
## Telão nas paredes laterais: painel de y 14 a 23 (moldura em 13 e na sacada,
## em 24), símbolo em cima (centro em y 20, raio 3) e o placar (Label3D do
## PlacarArena) nas três linhas de baixo.
const Y_TELAO: Vector2i = Vector2i(14, 23)
const Y_SIMBOLO_TELAO: int = 20
const MEIA_LARGURA_TELAO: int = 6
const Y_SACADA_LATERAL: int = 24
const Y_SACADA_PRINCIPAL: int = 13
const Y_TRELICA: int = 27


## Interior inteiro da arena no retângulo r (as paredes da casca ficam na borda).
static func arena(a: Dictionary, r: Rect2i, m: Dictionary) -> void:
	var e := int(a["eixo"])
	var campo := GinasioMonumental.ret(a["campo"])
	var dentro := r.grow(-1)
	var corredores: Array[int] = []
	for z: Variant in a["corredores"]:
		corredores.append(int(z))
	var vao: Array = a["vao"]
	_piso(m, e, campo, dentro)
	_arquibancadas(m, e, campo, dentro, corredores)
	_parede_principal(m, e, campo, dentro)
	_parede_de_entrada(m, e, r.position.y + 1, vao)
	_laterais(m, e, campo, dentro)
	_cobertura(m, e, campo, dentro, int(a["altura"]) + 1)


## Põe o bloco em x e no espelho de x no eixo e.
static func _par(m: Dictionary, e: int, x: int, y: int, z: int, id: int) -> void:
	m[Vector3i(x, y, z)] = id
	m[Vector3i(2 * e - x, y, z)] = id


## Estandarte (desenho de largura w) no plano z e no espelho.
static func _estandarte_par(
	m: Dictionary,
	e: int,
	x: int,
	y_topo: int,
	z: int,
	desenho: Array[String] = GinasioMonumental.ESTANDARTE
) -> void:
	var w := desenho[0].length()
	GinasioMonumental.estandarte(m, x, y_topo, z, false, 0, desenho)
	GinasioMonumental.estandarte(m, 2 * e - x - (w - 1), y_topo, z, false, 0, desenho)


# --- piso: campo, faixas e áreas dos competidores ---------------------------------


## Campo de pedra clara com juntas de tijolo de pedra a cada 4, contorno e linha
## do meio pretos e a Pokébola deitada (metade vermelha para o líder); faixa
## vermelha com luz embutida entre o campo e as arquibancadas; tapete vermelho
## com luz dos dois lados nas áreas do desafiante (entrada) e do líder.
static func _piso(m: Dictionary, e: int, campo: Rect2i, d: Rect2i) -> void:
	var fx0 := campo.position.x
	var fx1 := campo.end.x - 1
	var fz0 := campo.position.y
	var fz1 := campo.end.y - 1
	var cz := fz0 + campo.size.y / 2
	for z in range(d.position.y, d.end.y):
		_par(m, e, fx0 - 2, 0, z, VERMELHO)
		_par(m, e, fx0 - 1, 0, z, FAIXA if (z - d.position.y) % 3 == 1 else VERMELHO)
		for x in range(fx0, fx1 + 1):
			var id := CLARA
			if z < fz0 or z > fz1:
				if absi(x - e) <= 3:
					id = VERMELHO
				elif absi(x - e) == 4 and z % 2 == 0:
					id = FAIXA
			elif x == fx0 or x == fx1 or z == fz0 or z == fz1 or z == cz:
				id = PRETO
			elif (x - e) % 4 == 0 or (z - cz) % 4 == 0:
				id = TIJOLO
			m[Vector3i(x, 0, z)] = id
	GinasioMonumental.emblema_deitado(m, e, cz, 0, RAIO_POKEBOLA_PISO)
	## Lanternas cúbicas sobre pedestal escuro nos quatro cantos do campo.
	for z: int in [fz0 - 1, fz1 + 1]:
		_par(m, e, fx0 - 1, 1, z, ESCURA)
		_par(m, e, fx0 - 1, 2, z, LANTERNA)


# --- arquibancadas -----------------------------------------------------------------


## Pódio com guarda-corpo de vidro (de cima dele até o campo são 3 blocos, a
## queda segura) e friso aceso de frente para o campo e, atrás,
## FILEIRAS degraus de 1 bloco subindo até a parede lateral, com assentos
## vermelhos e brancos alternados. Nos corredores (escadarias) o pódio desce
## para 1 bloco, o vidro abre e os degraus são de pedra clara e friso aceso.
## Maciço cheio por baixo: nenhum bolsão de ar escondido.
static func _arquibancadas(
	m: Dictionary, e: int, campo: Rect2i, d: Rect2i, corredores: Array[int]
) -> void:
	var podio := campo.position.x - 3
	for z in range(d.position.y, d.end.y):
		var corredor := corredores.has(z)
		if corredor:
			_par(m, e, podio, 1, z, CLARA)
		else:
			_par(m, e, podio, 1, z, ESCURA)
			_par(m, e, podio, 2, z, FAIXA if (z - d.position.y) % 4 == 2 else CLARA)
			_par(m, e, podio, 3, z, VIDRO)
		for f in range(FILEIRAS):
			var x := podio - 1 - f
			var topo := 2 + f
			for y in range(1, topo):
				_par(m, e, x, y, z, TIJOLO)
			var id := VERMELHO if (z + f) % 2 == 0 else BRANCO
			if corredor:
				id = FAIXA if f % 2 == 0 else CLARA
			_par(m, e, x, topo, z, id)


# --- parede principal ----------------------------------------------------------------


## Pokébola monumental com aro aceso embutida na parede do fundo, acima do túnel
## do líder, com anel de lanternas à frente; pilares de pedra clara com
## estandarte estreito dos dois lados; sacadas com vidro e jardineiras e
## estandartes grandes acima delas; túnel do líder fechado por grade (só
## cenário), estrado do André com tapete e lanternas e árvores em vaso.
static func _parede_principal(m: Dictionary, e: int, campo: Rect2i, d: Rect2i) -> void:
	var fx0 := campo.position.x
	var z1 := d.end.y - 1
	var parede := d.end.y
	var y_pb := Y_POKEBOLA_PAREDE
	GinasioMonumental.emblema_com_aro(m, e, y_pb, parede, RAIO_POKEBOLA_PAREDE)
	for p: Vector2i in [Vector2i(11, 0), Vector2i(8, 8), Vector2i(8, -8), Vector2i(0, 11)]:
		_par(m, e, e + p.x, y_pb + p.y, z1, LANTERNA)
	## Pilares que emolduram a Pokébola.
	for x: int in [fx0 - 1, fx0]:
		for y in range(1, Y_TRELICA + 1):
			var id := CLARA
			if y == 1:
				id = ESCURA
			elif y % 9 == 8:
				id = FAIXA
			_par(m, e, x, y, z1, id)
		_par(m, e, x, Y_TRELICA + 1, z1, VERMELHO)
	_estandarte_par(m, e, fx0 - 2, 25, z1 - 1)
	## Sacadas da parede principal, cenográficas (sem escada): piso de madeira
	## sobre as arquibancadas, vidro na beirada, jardineiras junto à parede e
	## trepadeiras pendendo da beirada.
	var y_s := Y_SACADA_PRINCIPAL
	for x in range(d.position.x, fx0 - 2):
		for z in range(z1 - 3, z1 + 1):
			_par(m, e, x, y_s, z, MADEIRA)
		_par(m, e, x, y_s + 1, z1 - 3, VIDRO)
		if (x - d.position.x) % 3 == 0:
			_par(m, e, x, y_s + 1, z1, FOLHAS)
		elif (x - d.position.x) % 3 == 1 and x >= d.position.x + 3:
			_par(m, e, x, y_s - 1, z1 - 3, TREPADEIRA)
	_par(m, e, fx0 - 3, y_s + 2, z1 - 3, LANTERNA)
	_estandarte_par(m, e, d.position.x + 1, 27, z1, GinasioMonumental.ESTANDARTE_GRANDE)
	_tunel_do_lider(m, e, z1, parede)
	## Estrado do André, de costas para a grade: 1 bloco, borda clara, tapete e
	## lanternas na frente.
	for x in range(e - 3, e + 4):
		for z in range(z1 - 2, z1):
			m[Vector3i(x, 1, z)] = CLARA if absi(x - e) == 3 else VERMELHO
	_par(m, e, e - 3, 2, z1 - 2, LANTERNA)
	GinasioMonumental.arvore_pequena(m, fx0 + 2, z1 - 1)
	GinasioMonumental.arvore_pequena(m, 2 * e - fx0 - 2, z1 - 1)


## Túnel do líder (o "acesso principal" da referência), só cenário: pórtico
## claro de 9 x 7 junto à parede do fundo, grade de barras de cerca e travessas
## escuras (vãos de 1 bloco: ninguém passa) e, atrás, a parede escura com luz.
## Fica todo dentro do prédio (nada sai para o embasamento).
static func _tunel_do_lider(m: Dictionary, e: int, z1: int, parede: int) -> void:
	for x in range(e - 4, e + 5):
		for y in range(1, 8):
			var p := Vector3i(x, y, z1)
			if absi(x - e) == 4 or y == 7:
				m[p] = CLARA
				continue
			m[Vector3i(x, y, parede)] = ESCURA
			if (x - e + 3) % 2 == 0:
				m[p] = CERCA
			elif y % 2 == 0:
				m[p] = ESCURA
			else:
				m.erase(p)
	for x: int in [e - 2, e, e + 2]:
		m[Vector3i(x, 3, parede)] = LANTERNA


# --- parede de entrada -------------------------------------------------------------


## Por dentro, em volta do vão do Portal: batentes claros com friso aceso, verga
## acesa, emblema com aro acima e dois estandartes.
static func _parede_de_entrada(m: Dictionary, e: int, zi: int, vao: Array) -> void:
	var vx0 := int(vao[0])
	var hv := int(vao[2])
	for y in range(1, hv + 2):
		_par(m, e, vx0 - 1, y, zi, FAIXA if y % 3 == 0 else CLARA)
	for x in range(vx0 - 1, 2 * e - vx0 + 2):
		m[Vector3i(x, hv + 1, zi)] = FAIXA
	GinasioMonumental.emblema_com_aro(m, e, hv + 7, zi, 4)
	_estandarte_par(m, e, vx0 - 5, hv + 10, zi)


# --- paredes laterais ----------------------------------------------------------------


## Acima das arquibancadas, em cada parede lateral: telão com moldura de
## madeira e o símbolo em traço claro, estandartes dos dois lados dele, sacada
## com vidro, jardineiras, lanternas e trepadeiras e arandelas nos cantos.
## Tudo começa em y 13 ou acima, livre para quem anda no alto da arquibancada.
static func _laterais(m: Dictionary, e: int, campo: Rect2i, d: Rect2i) -> void:
	var x0 := d.position.x
	var cz := campo.position.y + campo.size.y / 2
	var w := MEIA_LARGURA_TELAO
	for z in range(cz - w - 1, cz + w + 2):
		for y in range(Y_TELAO.x - 1, Y_TELAO.y + 2):
			var borda := absi(z - cz) == w + 1 or y < Y_TELAO.x or y > Y_TELAO.y
			_par(m, e, x0, y, z, MADEIRA if borda else TELAO)
	for u in range(-3, 4):
		for v in range(-3, 4):
			var dist := Vector2(u, v).length()
			var contorno := dist > 2.5 and dist <= 3.5
			var faixa := v == 0 and dist <= 3.5
			var botao := dist > 0.5 and dist <= 1.5
			if contorno or faixa or botao:
				_par(m, e, x0, Y_SIMBOLO_TELAO + v, cz + u, TELAO_CLARO)
	for z0: int in [cz - w - 4, cz + w + 2]:
		GinasioMonumental.estandarte(m, z0, Y_SACADA_LATERAL - 2, x0, true)
		GinasioMonumental.estandarte(m, z0, Y_SACADA_LATERAL - 2, 2 * e - x0, true)
		for z in range(z0, z0 + 3):
			_par(m, e, x0, Y_SACADA_LATERAL - 1, z, MADEIRA)
	var ys := Y_SACADA_LATERAL
	var zs0 := cz - w - 4
	var zs1 := cz + w + 4
	for z in range(zs0, zs1 + 1):
		_par(m, e, x0, ys, z, MADEIRA)
		_par(m, e, x0 + 1, ys, z, MADEIRA)
		_par(m, e, x0 + 2, ys, z, MADEIRA)
		_par(m, e, x0 + 2, ys + 1, z, VIDRO)
		if (z - zs0) % 3 == 0:
			_par(m, e, x0, ys + 1, z, FOLHAS)
	for z: int in [zs0, cz, zs1]:
		_par(m, e, x0 + 2, ys + 2, z, LANTERNA)
	for z: int in [zs0 + 1, zs0 + 3, zs1 - 3, zs1 - 1]:
		_par(m, e, x0 + 2, ys - 1, z, TREPADEIRA)
		_par(m, e, x0 + 2, ys - 2, z, TREPADEIRA)
	for z: int in [d.position.y + 1, d.end.y - 5]:
		_par(m, e, x0, Y_TELAO.x, z, LANTERNA)


# --- cobertura --------------------------------------------------------------------------


## Por baixo do forro de caixotões da casca: treliças transversais de madeira
## escura a cada 4 com mãos-francesas, longarinas nas bordas da claraboia e a
## claraboia elevada ("lanternim") sobre o campo: laterais de madeira com vidro
## e cobertura de vidro com caixilhos. Quatro lanternas cúbicas grandes pendem
## das longarinas e quatro lustres das treliças, sobre as arquibancadas.
static func _cobertura(m: Dictionary, e: int, campo: Rect2i, d: Rect2i, y_forro: int) -> void:
	var x0 := d.position.x
	var x1 := d.end.x - 1
	var cz := campo.position.y + campo.size.y / 2
	var xl := e - 8
	for z in range(d.position.y + 4, d.end.y - 3, 4):
		for x in range(x0, x1 + 1):
			m[Vector3i(x, Y_TRELICA, z)] = MADEIRA
		_par(m, e, x0, Y_TRELICA - 1, z, MADEIRA)
		_par(m, e, x0 + 1, Y_TRELICA - 1, z, MADEIRA)
	for z in range(d.position.y, d.end.y):
		_par(m, e, xl, Y_TRELICA, z, MADEIRA)
	## Lanternim: abre o forro sobre o campo e sobe 4 blocos.
	var zl0 := cz - 10
	var zl1 := cz + 10
	var y_topo := y_forro + 4
	for x in range(xl, 2 * e - xl + 1):
		for z in range(zl0, zl1 + 1):
			var anel := x == xl or x == 2 * e - xl or z == zl0 or z == zl1
			if not anel:
				GinasioMonumental.limpar(m, x, x, y_forro, y_topo - 1, z, z)
				var caixilho := (x - e) % 4 == 0 or (z - cz) % 4 == 0
				m[Vector3i(x, y_topo, z)] = MADEIRA if caixilho else VIDRO
				continue
			for y in range(y_forro, y_topo + 1):
				var ao_longo := (z - zl0) if (x == xl or x == 2 * e - xl) else (x - xl)
				var montante := ao_longo % 4 == 0 or y == y_forro or y >= y_topo - 1
				m[Vector3i(x, y, z)] = MADEIRA if montante else VIDRO
	for z: int in [cz - 6, cz + 6]:
		_lanterna_grande(m, xl, z, Y_TRELICA - 1)
		_lanterna_grande(m, 2 * e - xl, z, Y_TRELICA - 1)
	for z: int in [cz - 4, cz + 4]:
		var xp := x0 + 6
		PadraoNormal.pendente(m, xp, z, Y_TRELICA, 2, true)
		PadraoNormal.pendente(m, 2 * e - xp, z, Y_TRELICA, 2, true)


## Lanterna cúbica grande da referência: corrente presa em y_cima e corpo de
## 3x3x3 com cantos de madeira escura (moldura), faces de friso aceso e
## lanternas no meio de cada face lateral, tampa de madeira com o engate aceso
## (a corrente segura uma lanterna) e lanterna embaixo. O miolo é madeira.
static func _lanterna_grande(m: Dictionary, x: int, z: int, y_cima: int) -> void:
	var y_base := y_cima - 9
	for y in range(y_base + 5, y_cima + 1):
		m[Vector3i(x, y, z)] = CORRENTE
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var canto := absi(dx) == 1 and absi(dz) == 1
			var meio := dx == 0 and dz == 0
			m[Vector3i(x + dx, y_base + 4, z + dz)] = LANTERNA if meio else MADEIRA
			m[Vector3i(x + dx, y_base, z + dz)] = LANTERNA if meio else MADEIRA
			for y in range(y_base + 1, y_base + 4):
				var id := FAIXA
				if canto or meio:
					id = MADEIRA
				elif y == y_base + 2:
					id = LANTERNA
				m[Vector3i(x + dx, y, z + dz)] = id
