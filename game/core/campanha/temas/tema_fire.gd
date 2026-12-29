extends RefCounted
## Cenografia do Ginásio Fogo (Consolidação 2, F-011), chamada por
## TemaGinasio.cenografia ("cenografia": "auto") por cima do traçado do Normal
## e antes do remapeamento de materiais (data/campanha/temas/fire.json).
## Referência: prancha "Projeto Vulcânico" (fachada, lateral, traseira, hall,
## percurso, arena) e "Projeto em Minecraft" (exterior). Castelo preto e
## vermelho com:
##   - emblema de chama no lugar da Poké Bola: o gerador desenha cada disco
##     direto com cor_do_emblema (F0a parte 3); estandartes e bandeiras usam as
##     cores finais do tema (pano vermelho, chama laranja, miolo amarelo); o
##     Centro Pokémon fica com a Poké Bola (preservado pelo gerador);
##   - quedas de lava na frente das torres monumentais, nas laterais e nos
##     fundos, com bacias de magma; ameias e pináculos no alto do hall;
##   - braseiros (pedestal preto com chama, sem luz real: o limite de tochas da
##     Web fica intacto) na praça, no hall, no percurso e na arena;
##   - percurso de lajes sobre lava (M1): piso de magma, passarelas de basalto
##     da porta às largadas, quedas sem volta das ilhas (não dá para subir por
##     elas) e cascatas de lava nas paredes;
##   - arena com canais de lava dos dois lados do campo e braseiros nos cantos.
## Coordenadas: as do mapa da planta (x, z do traçado; y já com a elevação no
## prédio). Puro e determinístico.

const MAGMA: int = 72
const BASALTO: int = 71
const BASALTO_BRASA: int = 109
const PRETO: int = 36
const VERMELHO: int = 34
const BRANCO: int = 35
const ESCURA: int = 33
const FAIXA_BRASA: int = 101
const CASCATA_LAVA: int = 103
const CHAMA: int = 107
const TIJOLO_VULCANICO: int = 108
const AR: int = 0
## Chama do emblema por nível (0 fundo, 1 borda, 2 corpo, 3 miolo).
const COR_CHAMA: Array[int] = [36, 34, 85, 86]
## Chamas desenhadas para raio 2 e 3 (o miolo de lado 2r - 1, de cima para
## baixo; ". R O Y" = fundo, borda, corpo, miolo).
const CHAMA_PEQUENA: Dictionary = {
	2: [".R.", "RYR", "ROR"],
	3: ["..R..", ".ROR.", "ROYOR", "ROYOR", ".ROR."],
}

## Percurso (x, z do traçado do Normal): passarelas seguras de basalto
## [x0, z0, x1, z1]: entrada, beira oeste até a largada 1, pouso da queda da
## ilha 1 até o portão da 2ª etapa, beira da divisória até a largada 2 e pouso
## da queda da ilha 2 até a porta do Vestiário.
const PASSARELAS: Array = [
	[3, 97, 10, 100],
	[3, 97, 5, 141],
	[7, 101, 33, 108],
	[35, 101, 37, 136],
	[58, 107, 66, 110],
	[62, 107, 66, 116],
]
## Vão no guarda-corpo norte da ilha 1 (x0, x1, z): a queda para o pouso.
const VAO_ILHA_1: Array = [11, 13, 109]
## Cascatas de lava nas paredes do percurso [x0, x1, z da face de dentro].
const CASCATAS_PERCURSO: Array = [[26, 27, 97], [54, 55, 97]]
## Braseiros nas passarelas [x, z].
const BRASEIROS_PERCURSO: Array = [
	[3, 105], [3, 113], [3, 121], [3, 129], [3, 137], [35, 109], [35, 117], [35, 125], [66, 113]
]


static func cenografia(c: Dictionary, m: Dictionary) -> void:
	var e := int(c.get("elevacao", 0))
	for a: Dictionary in c.get("ambientes", []):
		match String(a["tipo"]):
			"percurso":
				_percurso(a, m, e)
			"arena_monumental":
				_arena(a, m, e)
			"hall":
				_hall(a, m, e)
			"torre_monumental":
				_queda_na_frente(GinasioMonumental.ret(a), m, e)
	_fachada(c, m, e)
	_laterais_e_fundos(c, m, e)
	_praca(c, m)


# --- emblema de chama ---------------------------------------------------------


## Desenho do emblema do tipo (TemaGinasio.desenho_do_emblema): o gerador chama
## para cada célula do disco (d <= raio + 0,5) e põe a cor devolvida.
static func cor_do_emblema(u: int, v: int, raio: int) -> int:
	return cor_da_chama(u, v, raio)


## Cor do emblema de chama em (u, v) a partir do centro (v para cima). Raios
## pequenos (torres, fachadas laterais) usam a chama desenhada à mão.
static func cor_da_chama(u: int, v: int, raio: int) -> int:
	if Vector2(u, v).length() > raio - 0.5:
		return PRETO
	if CHAMA_PEQUENA.has(raio):
		var desenho: Array = CHAMA_PEQUENA[raio]
		var linha := String(desenho[raio - 1 - v])
		return COR_CHAMA[".ROY".find(linha[u + raio - 1])]
	return COR_CHAMA[nivel_da_chama(float(u) / raio, float(v) / raio)]


## 0 fora da chama, 1 borda, 2 corpo, 3 miolo; nu, nv em [-1, 1].
static func nivel_da_chama(nu: float, nv: float) -> int:
	var torcao := 0.22 * maxf(0.0, nv) * maxf(0.0, nv)
	var x := nu - torcao
	if absf(x) <= _largura(nv, -0.45, 0.24, 0.05):
		return 3
	if absf(x) <= _largura(nv, -0.35, 0.42, 0.45):
		return 2
	if absf(x) <= _largura(nv, -0.25, 0.62, 0.92):
		return 1
	return 0


## Meia-largura de uma gota: círculo de raio r em c embaixo, afinando até a ponta.
static func _largura(nv: float, c: float, r: float, ponta: float) -> float:
	if nv <= c:
		return sqrt(maxf(0.0, r * r - (nv - c) * (nv - c)))
	return r * maxf(0.0, (ponta - nv) / (ponta - c))


# --- peças ------------------------------------------------------------------------


## Braseiro: pedestal preto com a chama em cima, só em chão livre.
static func braseiro(m: Dictionary, x: int, y_piso: int, z: int, altura: int = 1) -> void:
	if not m.has(Vector3i(x, y_piso, z)):
		return
	for dy in range(1, altura + 2):
		if m.has(Vector3i(x, y_piso + dy, z)):
			return
	for dy in range(1, altura + 1):
		m[Vector3i(x, y_piso + dy, z)] = PRETO
	m[Vector3i(x, y_piso + altura + 1, z)] = CHAMA


## Queda de lava de y_alto até y_baixo na coluna (x, z), com a bacia de magma.
static func queda(m: Dictionary, x: int, z: int, y_baixo: int, y_alto: int) -> void:
	for y in range(y_baixo, y_alto + 1):
		m[Vector3i(x, y, z)] = CASCATA_LAVA
	m[Vector3i(x, y_baixo - 1, z)] = MAGMA


## Topo ocupado da coluna (x, z) a partir de y0 (-1 = vazia).
static func topo(m: Dictionary, x: int, z: int, y0: int = 0, y1: int = 60) -> int:
	for y in range(y1, y0 - 1, -1):
		if m.has(Vector3i(x, y, z)):
			return y
	return -1


# --- fachada e exterior -------------------------------------------------------------


## Torre monumental: duas quedas de lava na face da frente (abaixo do emblema)
## caindo numa bacia de magma na praça.
static func _queda_na_frente(r: Rect2i, m: Dictionary, e: int) -> void:
	var z := r.position.y - 1
	for x: int in [r.position.x + 1, r.end.x - 2]:
		queda(m, x, z, e, e + 15)
		m[Vector3i(x, e - 1, z - 1)] = MAGMA


## Fachada do hall: ameias alternadas e pináculos com chama no alto da frente
## e braseiros dos dois lados da porta.
static func _fachada(c: Dictionary, m: Dictionary, e: int) -> void:
	for a: Dictionary in c.get("ambientes", []):
		if String(a["tipo"]) != "hall":
			continue
		var r := GinasioMonumental.ret(a)
		var z := r.position.y
		var y_topo := topo(m, r.position.x, z, e)
		for x in range(r.position.x, r.end.x):
			var t := topo(m, x, z, e)
			if t < 0 or t < y_topo - 1:
				continue
			if (x - r.position.x) % 2 == 0:
				m[Vector3i(x, t + 1, z)] = TIJOLO_VULCANICO
			if (x - r.position.x) % 10 == 0:
				for dy in range(1, 5):
					m[Vector3i(x, t + dy, z)] = TIJOLO_VULCANICO
				m[Vector3i(x, t + 5, z)] = MAGMA
				m[Vector3i(x, t + 6, z)] = CHAMA
		var porta: Array = a["porta"]
		for x: int in [int(porta[0]) - 3, int(porta[1]) + 3]:
			braseiro(m, x, e, z - 1, 2)


## Quedas de lava nas fachadas laterais (Loja e Centro, fora do vão do emblema)
## e nos fundos (atrás da arena), com bacia de magma no embasamento.
static func _laterais_e_fundos(c: Dictionary, m: Dictionary, e: int) -> void:
	var predio := Rect2i()
	var arena := Rect2i()
	for a: Dictionary in c.get("ambientes", []):
		if String(a["tipo"]) == "embasamento":
			predio = GinasioMonumental.ret(a["predio"])
		elif String(a["tipo"]) == "arena_monumental":
			arena = GinasioMonumental.ret(a)
	if predio.size == Vector2i.ZERO:
		return
	var xo := predio.position.x - 1
	var xl := predio.end.x
	for z: int in [53, 84, 100, 124]:
		for x: int in [xo, xl]:
			var t := topo(m, x - signi(x - xo) if x == xl else x + 1, z, e)
			if t > e + 3:
				queda(m, x, z, e, t - 1)
	var zf := predio.end.y
	if arena.size != Vector2i.ZERO:
		for x in range(arena.position.x + 6, arena.end.x - 4, 10):
			var t := topo(m, x, zf - 1, e)
			if t > e + 3:
				queda(m, x, zf, e, t - 1)
				queda(m, x + 1, zf, e, t - 2)


## Praça: braseiros na beira de fora e rochas vulcânicas nos dois cantos
## (prancha "Projeto em Minecraft": rochas e jatos de lava em volta).
static func _praca(c: Dictionary, m: Dictionary) -> void:
	for a: Dictionary in c.get("ambientes", []):
		if String(a["tipo"]) != "praca":
			continue
		var r := GinasioMonumental.ret(a)
		for x in range(r.position.x + 4, r.end.x - 3, 8):
			var t := topo(m, x, r.position.y, 0, 3)
			if t >= 0:
				braseiro(m, x, t, r.position.y)
		rocha_vulcanica(m, r.position.x + 6, r.position.y + 3, 5, 8, 1)
		rocha_vulcanica(m, r.end.x - 7, r.position.y + 3, 5, 8, -1)


## Rocha vulcânica: cone escalonado de basalto com veios de brasa, cratera de
## magma no alto e uma queda de lava descendo para o lado "lado" (x).
static func rocha_vulcanica(
	m: Dictionary, cx: int, cz: int, raio: int, altura: int, lado: int
) -> void:
	for y in range(1, altura + 1):
		var r := raio * (1.0 - float(y - 1) / (altura + 1)) + 0.5
		for dx in range(-raio, raio + 1):
			for dz in range(-raio, raio + 1):
				var dd := Vector2(dx, dz).length()
				if dd > r:
					continue
				var veio := (dx * 3 + dz * 5 + y * 7) % 11 == 0
				m[Vector3i(cx + dx, y, cz + dz)] = BASALTO_BRASA if veio else BASALTO
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[Vector3i(cx + dx, altura, cz + dz)] = MAGMA
	m[Vector3i(cx, altura + 1, cz)] = CHAMA
	for y in range(1, altura):
		var r := raio * (1.0 - float(y - 1) / (altura + 1)) + 0.5
		m[Vector3i(cx + lado * (int(r) + 1), y, cz)] = CASCATA_LAVA
	m[Vector3i(cx + lado * (raio + 1), 0, cz)] = MAGMA


# --- interiores ---------------------------------------------------------------------


## Hall: braseiros altos ao lado de dentro das colunas, entre elas.
static func _hall(a: Dictionary, m: Dictionary, e: int) -> void:
	var colunas: Dictionary = a.get("colunas", {})
	if colunas.is_empty():
		return
	var xs: Array = colunas["x"]
	var zs: Array = colunas["z"]
	for k in range(zs.size() - 1):
		var z := (int(zs[k]) + int(zs[k + 1])) / 2
		braseiro(m, int(xs[0]) + 2, e, z, 2)
		braseiro(m, int(xs[1]) - 2, e, z, 2)


## Percurso de lajes sobre lava (M1): o piso de vidro sobre água vira magma;
## passarelas de basalto com friso de brasa ligam a porta às largadas e as
## quedas das ilhas às saídas; cascatas de lava nas paredes; braseiros.
static func _percurso(a: Dictionary, m: Dictionary, e: int) -> void:
	var d := GinasioMonumental.ret(a).grow(-1)
	for x in range(d.position.x, d.end.x):
		for z in range(d.position.y, d.end.y):
			var p := Vector3i(x, e, z)
			var id := int(m.get(p, AR))
			if id == GinasioMonumental.VIDRO or id == GinasioMonumental.AGUA:
				m[p] = MAGMA
				m[p + Vector3i.DOWN] = TIJOLO_VULCANICO
	for s: Array in PASSARELAS:
		for x in range(int(s[0]), int(s[2]) + 1):
			for z in range(int(s[1]), int(s[3]) + 1):
				var p := Vector3i(x, e, z)
				if m.get(p, AR) != MAGMA:
					continue
				var borda := x == int(s[0]) or x == int(s[2]) or z == int(s[1]) or z == int(s[3])
				m[p] = FAIXA_BRASA if borda and (x + z) % 2 == 0 else BASALTO
	## Vão no guarda-corpo da ilha 1: a queda (sem volta) para o pouso.
	for x in range(int(VAO_ILHA_1[0]), int(VAO_ILHA_1[1]) + 1):
		for dy in range(7, 9):
			m.erase(Vector3i(x, e + dy, int(VAO_ILHA_1[2])))
	var y_forro := e + int(a["altura"])
	for cas: Array in CASCATAS_PERCURSO:
		for x in range(int(cas[0]), int(cas[1]) + 1):
			var z := int(cas[2])
			for y in range(e + 1, y_forro - 1):
				var p := Vector3i(x, y, z)
				if not m.has(p):
					m[p] = CASCATA_LAVA
	for b: Array in BRASEIROS_PERCURSO:
		braseiro(m, int(b[0]), e, int(b[1]))


## Arena: canais de lava nos dois lados do campo (a faixa vermelha de fora) e
## chamas sobre as lanternas dos quatro cantos.
static func _arena(a: Dictionary, m: Dictionary, e: int) -> void:
	var campo := GinasioMonumental.ret(a["campo"])
	var eixo := int(a["eixo"])
	var d := GinasioMonumental.ret(a).grow(-1)
	var fx0 := campo.position.x
	for z in range(d.position.y, d.end.y):
		for x: int in [fx0 - 2, 2 * eixo - (fx0 - 2)]:
			var p := Vector3i(x, e, z)
			if m.get(p, AR) == VERMELHO:
				m[p] = MAGMA
	for z: int in [campo.position.y - 1, campo.end.y]:
		for x: int in [fx0 - 1, 2 * eixo - (fx0 - 1)]:
			var p := Vector3i(x, e + 3, z)
			if m.get(p + Vector3i.DOWN, AR) == GinasioMonumental.LANTERNA and not m.has(p):
				m[p] = CHAMA
