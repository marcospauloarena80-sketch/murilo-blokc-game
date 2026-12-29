class_name ArquiteturaNormal
extends RefCounted
## Peças de arquitetura do Ginásio Normal (ADR-054), a partir das referências
## de fachada, lateral, traseira e vista superior: cúpula de telha em meio
## degrau, telhado piramidal escalonado, borda de telhado escalonada,
## balaustrada, corpo central com ático e emblema monumental emoldurado, torre
## monumental com cúpula, ala de terraço dos pátios, cascata com espelho
## d'água, Pokébola no telhado da recepção e a Pokébola suspensa do hall.
## Funções puras sobre o mapa Vector3i -> id, nas coordenadas do prédio (y 0 =
## piso do prédio), como SalasNormal e GinasioExterior.


## Escada de telha com o degrau alto virado para dentro: "fora" é a direção de
## quem olha o telhado de fora (a parte baixa fica desse lado).
static func telha_escada(fora: Vector2i) -> int:
	if absi(fora.y) >= absi(fora.x):
		return GinasioMonumental.TELHA_ESCADA_S if fora.y < 0 else GinasioMonumental.TELHA_ESCADA_N
	return GinasioMonumental.TELHA_ESCADA_L if fora.x < 0 else GinasioMonumental.TELHA_ESCADA_O


## Direção para fora da borda do retângulo r mais próxima de p (z antes de x).
static func fora_do_ret(p: Vector2i, r: Rect2i) -> Vector2i:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	var menor := mini(mini(p.x - x0, x1 - p.x), mini(p.y - z0, z1 - p.y))
	if p.y - z0 == menor:
		return Vector2i(0, -1)
	if z1 - p.y == menor:
		return Vector2i(0, 1)
	if p.x - x0 == menor:
		return Vector2i(-1, 0)
	return Vector2i(1, 0)


## Cúpula de telha centrada no bloco (cx, cz), do anel de raio "raio" em y_base
## até o topo em y_base + int(raio). Cada nível é o anel de sqrt(raio² - dy²);
## o que fica coberto pelo nível de cima é cubo, a borda exposta vira escada
## (meio degrau) ou laje, as diagonais são nervuras de pedra branca e o miolo
## fica vazio (não se vê).
static func cupula(m: Dictionary, cx: int, cz: int, y_base: int, raio: float) -> void:
	var niveis := int(raio)
	var alcance := int(ceil(raio))
	for dy in range(niveis + 1):
		var r := sqrt(maxf(0.0, raio * raio - dy * dy))
		var r_cima := sqrt(maxf(0.0, raio * raio - (dy + 1) * (dy + 1)))
		var r_meio := sqrt(maxf(0.0, raio * raio - (dy + 0.5) * (dy + 0.5)))
		for dx in range(-alcance, alcance + 1):
			for dz in range(-alcance, alcance + 1):
				var d := Vector2(dx, dz).length()
				if d > r + 0.35 or (d <= r_cima - 1.0 and dy < niveis):
					continue
				var id := GinasioMonumental.TELHA
				if d > r_cima + 0.35:
					id = (
						telha_escada(Vector2i(dx, dz))
						if d <= r_meio + 0.35
						else GinasioMonumental.TELHA_LAJE
					)
				if absi(dx) == absi(dz) and dx != 0:
					id = (
						GinasioMonumental.CLARA_LAJE
						if id == GinasioMonumental.TELHA_LAJE
						else GinasioMonumental.BRANCO
					)
				m[Vector3i(cx + dx, y_base + dy, cz + dz)] = id


## Telhado piramidal escalonado sobre o retângulo r: cada anel para dentro sobe
## meio bloco (laje, cubo, escada virada para fora sobre cubo, ...). Devolve o
## primeiro y livre sobre o centro (onde vai a lanterna).
static func telhado_piramide(m: Dictionary, r: Rect2i, y: int) -> int:
	var topo := y
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			var p := Vector2i(x, z)
			var k := mini(
				mini(x - r.position.x, r.end.x - 1 - x), mini(z - r.position.y, r.end.y - 1 - z)
			)
			var cheios := (k + 1) / 2
			for dy in range(cheios):
				m[Vector3i(x, y + dy, z)] = GinasioMonumental.TELHA
			if k % 2 == 0:
				var peca := (
					GinasioMonumental.TELHA_LAJE if k == 0 else telha_escada(fora_do_ret(p, r))
				)
				m[Vector3i(x, y + cheios, z)] = peca
			topo = maxi(topo, y + cheios + (1 if k % 2 == 0 else 0))
	return topo


## Borda escalonada do telhado de uma sala no anel k (0 = parede) com "fora" a
## direção da parede mais próxima: a parede e os dois anéis de dentro sobem em
## degraus de telha com meio degrau de escada virada para fora; o anel 2 tem o
## arremate de laje clara (o friso branco das referências). O forro fica.
static func borda_do_telhado(
	m: Dictionary, x: int, z: int, k: int, y_forro: int, fora: Vector2i
) -> void:
	for dy in range(1, k + 2):
		m[Vector3i(x, y_forro + dy, z)] = GinasioMonumental.TELHA
	m[Vector3i(x, y_forro + k + 2, z)] = (
		GinasioMonumental.CLARA_LAJE if k == 2 else telha_escada(fora)
	)


## Balaustrada em linha reta de "de" até "ate" (inclusive) no nível y: balaústres
## com pilarete de pedra clara a cada 4 e nas pontas.
static func balaustrada(m: Dictionary, de: Vector2i, ate: Vector2i, y: int) -> void:
	var passo := Vector2i(signi(ate.x - de.x), signi(ate.y - de.y))
	var n := maxi(absi(ate.x - de.x), absi(ate.y - de.y))
	for i in range(n + 1):
		var p := de + passo * i
		m[Vector3i(p.x, y, p.y)] = (
			GinasioMonumental.CLARA if i % 4 == 0 or i == n else GinasioMonumental.BALAUSTRE
		)


## Árvore de copa larga plantada no nível y (tronco de altura h).
static func arvore_em(m: Dictionary, x: int, y: int, z: int, h: int) -> void:
	for dy in range(1, h + 1):
		m[Vector3i(x, y + dy, z)] = GinasioMonumental.TRONCO
	for dx in range(-2, 3):
		for dz in range(-2, 3):
			for dy in range(-1, 2):
				var canto := absi(dx) == 2 and absi(dz) == 2
				if canto or (dy == 1 and (absi(dx) == 2 or absi(dz) == 2)):
					continue
				var p := Vector3i(x + dx, y + h + dy, z + dz)
				if not m.has(p):
					m[p] = GinasioMonumental.FOLHAS
	m[Vector3i(x, y + h + 2, z)] = GinasioMonumental.FOLHAS


# --- corpo central ------------------------------------------------------------------


## Corpo central da fachada (referências "Pôr do Sol" e "Infográfico"): ático
## branco acima do telhado do hall com pilastras, cornija de laje clara e friso
## aceso; emblema monumental de raio 8 com aro aceso numa moldura quadrada
## branca (a moldura para acima da verga da porta); jardim de cobertura sobre o
## forro, dos dois lados da claraboia e escondido atrás do ático. "r" é o hall;
## a porta é aberta depois, por cima.
static func corpo_central(m: Dictionary, r: Rect2i, y_forro: int, h_porta: int) -> void:
	var z := r.position.y
	var cx := (r.position.x + r.end.x - 1) / 2
	var topo := y_forro + 8
	for x in range(cx - 13, cx + 14):
		var borda := absi(x - cx) == 13
		for y in range(y_forro + 1, topo):
			var pilastra := borda or absi(x - cx) == 11
			m[Vector3i(x, y, z)] = GinasioMonumental.CLARA if pilastra else GinasioMonumental.BRANCO
			m[Vector3i(x, y, z + 1)] = GinasioMonumental.TIJOLO
		m[Vector3i(x, topo - 1, z - 1)] = GinasioMonumental.FAIXA
		m[Vector3i(x, topo, z - 1)] = GinasioMonumental.CLARA_LAJE
		m[Vector3i(x, topo, z)] = GinasioMonumental.CLARA
		m[Vector3i(x, topo, z + 1)] = GinasioMonumental.CLARA_LAJE
		## O beiral do hall não passa na frente do ático e do emblema.
		m.erase(Vector3i(x, y_forro - 1, z - 1))
		m.erase(Vector3i(x, y_forro, z - 1))
	for x: int in [cx - 13, cx + 13]:
		m[Vector3i(x, topo + 1, z)] = GinasioMonumental.LANTERNA
	emblema_monumental(m, cx, h_porta + 10, z, 8, 1, h_porta + 2)
	## Jardim de cobertura: árvores e canteiros de sebe no forro do hall.
	for dx: int in [-10, 10]:
		for zz: int in [z + 6, z + 14]:
			arvore_em(m, cx + dx, y_forro, zz, 3)
		for zz in range(z + 4, z + 18):
			m[Vector3i(cx + dx - 3, y_forro + 1, zz)] = GinasioMonumental.FOLHAS
			m[Vector3i(cx + dx + 3, y_forro + 1, zz)] = (
				GinasioMonumental.FOLHAS if zz % 3 else GinasioMonumental.FLORES
			)


## Emblema monumental no plano z (largura em x): emblema com aro aceso sobre
## fundo de vidro, numa moldura quadrada de pedra branca a "folga" do aro, com
## cantos de pedra clara; abaixo de "y_min" nada desce (a porta fica livre).
static func emblema_monumental(
	m: Dictionary, cx: int, cy: int, z: int, raio: int, folga: int, y_min: int
) -> void:
	var lado := raio + 1 + folga
	for u in range(-lado + 1, lado):
		for v in range(-lado + 1, lado):
			if cy + v >= y_min:
				m[Vector3i(cx + u, cy + v, z)] = GinasioMonumental.VIDRO
	GinasioMonumental.emblema_com_aro(m, cx, cy, z, raio)
	for u in range(-lado, lado + 1):
		for v in range(-lado, lado + 1):
			if maxi(absi(u), absi(v)) != lado or cy + v < y_min:
				continue
			var canto := absi(u) == lado and absi(v) == lado
			m[Vector3i(cx + u, cy + v, z)] = (
				GinasioMonumental.CLARA if canto else GinasioMonumental.BRANCO
			)


## Fachada lateral de fora (Loja e Centro): emblema com aro no eixo e dois
## estandartes em relevo no plano x (largura em z), por cima da passarela.
static func fachada_lateral(m: Dictionary, x: int, cz: int, cy: int, estandartes: Array) -> void:
	GinasioMonumental.emblema_com_aro(m, cz, cy, x, 3, true)
	for e: int in estandartes:
		GinasioMonumental.estandarte(m, e, cy + 4, x, true)


## Pokébola deitada no telhado em volta da claraboia (a claraboia de vidro é o
## botão; vista superior): anel preto em volta do vidro, metade vermelha para
## o z maior, faixa preta no meio e borda preta, no nível y acima do forro.
## Sob tema (F0a parte 3): cores do emblema do tema, ou o desenho do tipo.
static func pokebola_no_telhado(m: Dictionary, claraboia: Rect2i, y: int, raio: int) -> void:
	var c := claraboia.position + claraboia.size / 2
	var r_botao := maxf(claraboia.size.x, claraboia.size.y) * 0.5 + 0.5
	var desenho := GinasioMonumental.desenho_do_tipo()
	for u in range(-raio, raio + 1):
		for v in range(-raio, raio + 1):
			var p := Vector2i(c.x + u, c.y + v)
			var d := Vector2(u, v).length()
			if d > raio + 0.5 or claraboia.has_point(p):
				continue
			var id := GinasioMonumental.VERMELHO if v > 0 else GinasioMonumental.BRANCO
			if d <= r_botao or d > raio - 0.5 or v == 0:
				id = GinasioMonumental.PRETO
			id = GinasioMonumental.cor(id)
			if desenho.is_valid():
				id = int(desenho.call(u, v, raio))
			m[Vector3i(p.x, y, p.y)] = id


# --- torre monumental ------------------------------------------------------------


## Torre monumental com cúpula (referências "Pôr do Sol" e "Infográfico"),
## quadrada e de lado ímpar (eixo no meio): fuste com pilastras de pedra clara
## nos cantos, janelas acesas altas no eixo de cada face, faixas claras,
## emblema de raio 3 na face "frente", duas sacadas com balaustrada, cornija com
## friso aceso, tambor com janelas, cúpula de telha com nervuras, lanterna e
## bandeira. As sacadas param onde já há outra construção.
static func torre_monumental(m: Dictionary, r: Rect2i, frente: Vector2i) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	var cx := (x0 + x1) / 2
	var cz := (z0 + z1) / 2
	var fuste := 26
	var sacadas: Array[int] = [10, 19]
	var ocupado := m.duplicate()
	for y in range(0, fuste + 1):
		for x in range(x0, x1 + 1):
			for z in range(z0, z1 + 1):
				if x != x0 and x != x1 and z != z0 and z != z1:
					continue
				var t := absi(x - cx) if z == z0 or z == z1 else absi(z - cz)
				var canto := (x == x0 or x == x1) and (z == z0 or z == z1)
				var id := GinasioMonumental.TIJOLO
				if y <= 1:
					id = GinasioMonumental.ESCURA
				elif canto or t == 1 or y == 2 or y == fuste or sacadas.has(y + 1):
					id = GinasioMonumental.CLARA
				elif t == 0 and ((y >= 3 and y <= 8) or (y >= 21 and y <= 24)):
					id = GinasioMonumental.JANELA
				m[Vector3i(x, y, z)] = id
	if frente.y != 0:
		GinasioMonumental.emblema_em_pe(m, cx, 15, z0 if frente.y < 0 else z1, 3)
	else:
		GinasioMonumental.emblema_em_pe(m, cz, 15, x0 if frente.x < 0 else x1, 3, true)
	for ys: int in sacadas:
		for x in range(x0 - 1, x1 + 2):
			for z in range(z0 - 1, z1 + 2):
				var borda := x == x0 - 1 or x == x1 + 1 or z == z0 - 1 or z == z1 + 1
				var livre := not ocupado.has(Vector3i(x, ys, z))
				if not borda or not livre or ocupado.has(Vector3i(x, ys + 1, z)):
					continue
				m[Vector3i(x, ys - 1, z)] = GinasioMonumental.FAIXA
				m[Vector3i(x, ys, z)] = GinasioMonumental.CLARA
				var canto := (x == x0 - 1 or x == x1 + 1) and (z == z0 - 1 or z == z1 + 1)
				m[Vector3i(x, ys + 1, z)] = (
					GinasioMonumental.LANTERNA if canto else GinasioMonumental.BALAUSTRE
				)
	## Cornija (laje clara com friso aceso por baixo), tambor com janelas no eixo
	## e cúpula.
	for x in range(x0 - 1, x1 + 2):
		for z in range(z0 - 1, z1 + 2):
			var borda := x == x0 - 1 or x == x1 + 1 or z == z0 - 1 or z == z1 + 1
			m[Vector3i(x, fuste + 1, z)] = (
				GinasioMonumental.CLARA_LAJE if borda else GinasioMonumental.CLARA
			)
			if borda:
				m[Vector3i(x, fuste, z)] = GinasioMonumental.FAIXA
	for y in range(fuste + 2, fuste + 5):
		for x in range(x0, x1 + 1):
			for z in range(z0, z1 + 1):
				if x != x0 and x != x1 and z != z0 and z != z1:
					continue
				var no_eixo := x == cx or z == cz
				var janela := no_eixo and y < fuste + 4
				m[Vector3i(x, y, z)] = (
					GinasioMonumental.JANELA if janela else GinasioMonumental.CLARA
				)
	var y_cupula := fuste + 5
	cupula(m, cx, cz, y_cupula, 3.2)
	m[Vector3i(cx, y_cupula + 4, cz)] = GinasioMonumental.LANTERNA
	GinasioMonumental._bandeira(m, cx, y_cupula + 5, cz)


# --- pátios: ala de terraço, cascata e espelho d'água --------------------------------


## Ala de terraço na frente do pátio (referência lateral): arcada com vidro
## entre pilares claros e o portão do caminho aberto, loggia coberta por baixo,
## deque no alto com balaustrada, vasos e escada de blocos (um pulo por degrau,
## como as do embasamento) do pátio até o deque. "ala": retângulo x/z;
## "portao": [x0, x1]; "escada": [x, z do pé] (2 de largura, sobe para -z).
static func ala_de_terraco(m: Dictionary, ala: Rect2i, portao: Vector2i, escada: Vector2i) -> void:
	var x0 := ala.position.x
	var x1 := ala.end.x - 1
	var z0 := ala.position.y
	var z1 := ala.end.y - 1
	var deque := 6
	var pilares: Array[int] = [x0, portao.x - 1, portao.y + 1, x1]
	for x in range(x0, x1 + 1):
		GinasioMonumental.limpar(m, x, x, 1, deque + 1, z0, z1)
		for z in range(z0, z1 + 1):
			m[Vector3i(x, 0, z)] = GinasioMonumental.CLARA
			m[Vector3i(x, deque, z)] = GinasioMonumental.CLARA
			m[Vector3i(x, deque - 1, z)] = (
				GinasioMonumental.FAIXA if z == z0 or z == z1 else GinasioMonumental.MADEIRA
			)
		var no_portao := x >= portao.x and x <= portao.y
		if no_portao:
			continue
		if pilares.has(x) or (x - x0) % 4 == 0:
			for y in range(1, deque - 1):
				m[Vector3i(x, y, z0)] = (
					GinasioMonumental.LANTERNA if y == 3 else GinasioMonumental.CLARA
				)
				m[Vector3i(x, y, z1)] = GinasioMonumental.CLARA
		else:
			for y in range(1, deque - 1):
				m[Vector3i(x, y, z0)] = (
					GinasioMonumental.VIDRO if y <= 3 else GinasioMonumental.CLARA
				)
	## Balaustrada do deque: frente, pontas e fundo (o fundo abre na escada).
	balaustrada(m, Vector2i(x0, z0), Vector2i(x1, z0), deque + 1)
	balaustrada(m, Vector2i(x0, z0), Vector2i(x0, z1), deque + 1)
	balaustrada(m, Vector2i(x1, z0), Vector2i(x1, z1), deque + 1)
	for x in range(x0 + 1, x1):
		if x != escada.x and x != escada.x + 1:
			m[Vector3i(x, deque + 1, z1)] = GinasioMonumental.BALAUSTRE
	for i in range(deque):
		var z := escada.y - i
		for x: int in [escada.x, escada.x + 1]:
			GinasioMonumental.limpar(m, x, x, 1, deque + 2, z, z)
			for y in range(1, i + 2):
				m[Vector3i(x, y, z)] = GinasioMonumental.CLARA
	for x in range(x0 + 2, x1 - 1, 4):
		if x < escada.x - 1 or x > escada.x + 2:
			m[Vector3i(x, deque + 1, z0 + 1)] = GinasioMonumental.FOLHAS


## Parede d'água: espelho d'água raso de borda de laje clara (retângulo
## "espelho", aberto do lado da parede onde a água cai) e cascata no plano
## z_parede de x0 a x1, de y 0 até y_topo, com bica de laje clara, friso aceso e
## pilares claros com lanterna dos dois lados.
static func cascata_com_espelho(
	m: Dictionary, x0: int, x1: int, z_parede: int, y_topo: int, espelho: Rect2i
) -> void:
	var z_perto := espelho.position.y if z_parede < espelho.position.y else espelho.end.y - 1
	for x in range(espelho.position.x, espelho.end.x):
		for z in range(espelho.position.y, espelho.end.y):
			GinasioMonumental.limpar(m, x, x, 1, 2, z, z)
			var borda := (
				x == espelho.position.x
				or x == espelho.end.x - 1
				or z == espelho.position.y
				or z == espelho.end.y - 1
			)
			if z == z_perto and x >= x0 and x <= x1:
				borda = false
			if borda:
				m[Vector3i(x, 0, z)] = GinasioMonumental.CLARA
				m[Vector3i(x, 1, z)] = GinasioMonumental.CLARA_LAJE
			else:
				m[Vector3i(x, 0, z)] = GinasioMonumental.AGUA
	for x in range(x0, x1 + 1):
		for y in range(0, y_topo + 1):
			m[Vector3i(x, y, z_parede)] = GinasioMonumental.CASCATA
		m[Vector3i(x, y_topo + 1, z_parede)] = GinasioMonumental.CLARA_LAJE
		m[Vector3i(x, y_topo + 2, z_parede)] = GinasioMonumental.FAIXA
	for x: int in [x0 - 1, x1 + 1]:
		for y in range(0, y_topo + 3):
			m[Vector3i(x, y, z_parede)] = GinasioMonumental.CLARA
		m[Vector3i(x, y_topo + 3, z_parede)] = GinasioMonumental.LANTERNA


# --- hall ---------------------------------------------------------------------------


## Pokébola suspensa (casca de esfera de raio "raio" no centro c), pendurada do
## forro por duas correntes: metade de cima vermelha, de baixo branca, faixa
## preta no meio e botão aceso (Medalhão) nas faces da frente e de trás.
static func pokebola_suspensa(m: Dictionary, c: Vector3i, raio: int, y_forro: int) -> void:
	for dx in range(-raio, raio + 1):
		for dy in range(-raio, raio + 1):
			for dz in range(-raio, raio + 1):
				var d := Vector3(dx, dy, dz).length()
				if d > raio + 0.4 or d < raio - 1.2:
					continue
				var id := GinasioMonumental.VERMELHO if dy > 0 else GinasioMonumental.BRANCO
				if dy == 0:
					id = GinasioMonumental.PRETO
				if absi(dx) <= 1 and absi(dy) <= 1 and absi(dz) >= raio - 1:
					id = (
						GinasioMonumental.MEDALHAO
						if dx == 0 and dy == 0
						else GinasioMonumental.PRETO
					)
				m[Vector3i(c.x + dx, c.y + dy, c.z + dz)] = id
	for y in range(c.y + raio + 1, y_forro):
		for dx: int in [-1, 1]:
			m[Vector3i(c.x + dx, y, c.z)] = GinasioMonumental.CORRENTE
