extends RefCounted
## Cenografia do Ginásio Voador (Consolidação 2, F-028; prancha "Ginásio
## Voador_ Guia Celeste em Minecraft"), chamada por TemaGinasio.cenografia
## ("cenografia": "auto") por cima do traçado do Normal e antes do remapeamento
## de materiais (data/campanha/temas/flying.json). Mesmo traçado e medidas; o
## que muda, templo branco e azul com asas gigantes sobre ilhas flutuantes:
##   - emblema de ave (cor_do_emblema, F0a parte 3): ave branca de asas abertas
##     sobre fundo azul; o Centro Pokémon fica com a Poké Bola (preservado);
##   - asas gigantes de penas em camadas sobre o telhado do hall (dos dois lados
##     da fachada), atrás do líder na arena e nas torres do portal;
##   - praça de nuvens com calçada em xadrez azul e branco e postes de lanterna;
##     ilhas flutuantes com queda d'água e árvore sobre a praça;
##   - quedas d'água azuis (bloco 43) nas torres, laterais e fundos;
##   - hall e recepção com tapete xadrez, estátuas de ave e vasos; telhados de
##     mármore com pináculos dourados;
##   - percurso M1 + M2: um mar de nuvens (perigo: pisou numa nuvem, volta à
##     largada) com ilhas de mármore e pontes sobre ele, ligadas por elevadores
##     verticais (PlataformaMovel com altura_ate, definidos em "moveis" pelo
##     tema, ajustes_ambientes); pisos seguros (chegada, beira, largada e pouso)
##     de pedra azulada; cachoeiras que caem no mar de nuvens;
##   - arena: campo de xadrez azul e branco, ilhas suspensas sobre as
##     arquibancadas e um par de asas atrás do líder;
##   - portal do mundo de teste: asas nas torres e uma ave de mármore no arco.
## Os blocos azuis maciços (telão 69 e 70) têm tampo de tábua escura: onde o
## tampo aparece (pisos e topos baixos) a cenografia usa ardósia azulada (82) e
## lã branca.
## Coordenadas: as do mapa da planta (y já com a elevação no prédio, y 0 = praça
## fora dele). Puro e determinístico.

const AR: int = 0
const GRAMA: int = 1
const TRONCO: int = 4
const FOLHAS: int = 5
const GELO: int = 14
const AGUA: int = 16
const VIDRO: int = 24
const CERCA: int = 30
const TIJOLO: int = 31
const CLARA: int = 32
const VERMELHO: int = 34
const BRANCO: int = 35
const LANTERNA: int = 37
const MADEIRA: int = 38
const JANELA: int = 42
const CASCATA: int = 43
const FLORES: int = 44
const FAIXA: int = 46
const CORRENTE: int = 48
const TELAO: int = 69
const TELAO_CLARO: int = 70
const MARMORE: int = 77
const ARDOSIA: int = 82
const NUVEM: int = 84
const AMARELO: int = 86
const VASO_FOLHAS: int = 111

## Ave do emblema: fundo azul profundo e ave em telão claro (aceso: não escurece
## na sombra da fachada como a lã branca); no piso o telão claro vira lã branca e
## o telão vira gelo (o tampo dos dois é de tábua escura).
const FUNDO: int = TELAO
const AVE: int = TELAO_CLARO
## Aves desenhadas à mão para os raios 2 e 3 (torres, fachadas laterais e
## painéis): "R" fundo, "B" ave, "P" brilho, "." fora do disco.
const AVE_PEQUENA: Dictionary = {
	2: ["..B..", "BRBRB", "BBBBB", "RRBRR", "RRBRR"],
	3: [".RRBRR.", "BRRBRRB", "BBRBRBB", "RBBBBBR", "RRBBBRR", "RRRBRRR", ".RRBRR."],
}

## Salas com telhado: ameias e pináculos no contorno.
const COM_TELHADO: Array[String] = [
	"hall", "recepcao", "loja", "centro_pokemon", "corredor", "percurso", "vestiario"
]
## Retângulo do Centro Pokémon (fora do remapeamento e da cenografia de cor).
const CENTRO := Rect2i(81, 51, 36, 36)
## Altura máxima de uma coluna de cenografia (ALTURA_MAXIMA do monumental).
const Y_MAXIMO: int = 41

## Asas gigantes do hall: raiz no beiral do telhado (hall x 34..84), atrás das
## torres monumentais (z 10..16), crescendo para fora e para cima.
const ASA_HALL_X: Array[int] = [34, 84]
const ASA_HALL_Z: int = 20
const ASA_COMPRIMENTO: int = 26
const ASA_PROFUNDIDADE: int = 8

## Faixas de penas da asa [inclinação, nível na raiz, comprimento] para o
## comprimento 26: da mais alta (a borda de ataque) à mais baixa. Juntas na raiz,
## abrem em leque para fora; entre as penas fica um vão.
const ASA_FAIXAS: Array = [
	[0.50, 4, 26], [0.37, 3, 24], [0.24, 2, 21], [0.11, 1, 17], [-0.02, 0, 12]
]

# --- percurso (planta: interior x 3..66, z 97..146; divisória em x 34) -----------

const PX0: int = 3
const PX1: int = 66
const PZ0: int = 97
const PZ1: int = 146
const DIVISORIA: int = 34
const ALTURA_LIVRE: int = 18
## Pisos seguros [x0, z0, x1, z1] no nível do piso: chegada, beira da 1ª etapa,
## largada 1, pouso 1 (sob a ilha da Clara; o portão da 2ª etapa fica na ponta;
## desligado da chegada por 4 de nuvem: só se chega nele pelo elevador de descida),
## chegada e beira da 2ª etapa, largada 2 e pouso 2 (o portão da arena).
const SEGUROS: Array = [
	[5, 97, 11, 100],
	[3, 97, 5, 141],
	[4, 142, 12, 146],
	[15, 101, 33, 108],
	[35, 100, 38, 106],
	[35, 100, 37, 136],
	[36, 137, 42, 144],
	[64, 107, 66, 115],
]
## Ilhas e pontes [x0, z0, x1, z1, h, estilo]: o topo fica em y = e + h. Os vãos
## entre elas têm 1 de largura (pulo curto); os elevadores (M2) encostam na
## ilha de onde se entra (vão 0: anda-se para dentro da plataforma quando ela
## está ao nível, pulo sobre o poço passaria direto).
const ILHAS: Array = [
	[6, 136, 11, 140, 1, "ilha"],
	[13, 131, 19, 137, 2, "ilha"],
	[23, 130, 28, 136, 6, "ilha"],
	[26, 113, 28, 129, 6, "ponte"],
	[17, 113, 28, 115, 6, "ponte"],
	[8, 109, 16, 117, 6, "ilha"],
	[44, 139, 47, 143, 1, "ilha"],
	[49, 135, 52, 141, 2, "ilha"],
	[56, 134, 60, 140, 6, "ilha"],
	[59, 116, 61, 133, 6, "ponte"],
	[54, 111, 62, 115, 6, "ilha"],
	[56, 107, 58, 109, 7, "ilha"],
	[58, 99, 65, 106, 8, "ilha"],
]
## Cachoeiras nas paredes norte e sul do percurso [x0, x1, z].
const CACHOEIRAS: Array = [
	[14, 16, 97],
	[27, 29, 97],
	[40, 42, 97],
	[54, 56, 97],
	[22, 24, 146],
	[28, 30, 146],
	[52, 54, 146],
	[58, 60, 146],
]


static func cenografia(c: Dictionary, m: Dictionary) -> void:
	var e := int(c.get("elevacao", 0))
	_topos_de_piso(m, e)
	for a: Dictionary in c.get("ambientes", []):
		match String(a["tipo"]):
			"praca":
				_praca(a, m, e)
			"hall":
				_hall(a, m, e)
			"recepcao":
				_recepcao(a, m, e)
			"corredor":
				_corredor(a, m, e)
			"vestiario":
				_vestiario(a, m, e)
			"percurso":
				_percurso(a, m, e)
			"arena_monumental":
				_arena(a, m, e)
			"torre_monumental":
				_cortina_na_torre(GinasioMonumental.ret(a), m, e)
			"portal_zona":
				_portal(GinasioMonumental.ret(a), m, e)
	_asas_do_hall(m, e)
	_ilhas_do_ceu(m)
	_laterais_e_fundos(c, m, e)
	_telhados(c, m, e)
	_topos_de_gelo(m, e)


# --- emblema de ave ---------------------------------------------------------------


## Desenho do emblema do tipo (TemaGinasio.desenho_do_emblema): o gerador chama
## para cada célula do disco (d <= raio + 0,5) e põe a cor devolvida.
static func cor_do_emblema(u: int, v: int, raio: int) -> int:
	return cor_da_ave(u, v, raio)


## Cor do emblema de ave no ponto (u, v) (v para cima) do disco de raio "raio"
## (sem o aro). -1 = fora do disco (fica como está: o aro aceso).
static func cor_da_ave(u: int, v: int, raio: int) -> int:
	if Vector2(u, v).length() > raio + 0.5:
		return -1
	if AVE_PEQUENA.has(raio):
		var desenho: Array = AVE_PEQUENA[raio]
		var letra := String(desenho[raio - v])[u + raio]
		return [FUNDO, AVE, FUNDO, FUNDO]["RBP.".find(letra)]
	return AVE if _na_ave(float(u) / raio, float(v) / raio) else FUNDO


## Silhueta (nu, nv em [-1, 1]): cabeça com bico, corpo, duas asas que sobem para
## fora com penas recortadas embaixo e a cauda em leque.
static func _na_ave(nu: float, nv: float) -> bool:
	var a := absf(nu)
	if nu * nu + (nv - 0.5) * (nv - 0.5) <= 0.15 * 0.15:
		return true
	if a <= 0.05 and nv > 0.6 and nv <= 0.72:
		return true
	var cu := nu / 0.14
	var cv := (nv - 0.05) / 0.42
	if cu * cu + cv * cv <= 1.0:
		return true
	if a > 0.10 and a <= 0.92:
		var f := (a - 0.10) / 0.82
		var topo := 0.18 + 0.62 * f
		var base := -0.02 + 0.22 * f - (0.16 if int(f * 6.0) % 2 == 0 else 0.04)
		if nv >= base and nv <= topo:
			return true
	return nv >= -0.95 and nv < -0.35 and a <= 0.10 + 0.30 * ((-0.35 - nv) / 0.6)


# --- utilidades -------------------------------------------------------------------


static func _no_centro(p: Vector3i, e: int) -> bool:
	return p.y >= e and CENTRO.has_point(Vector2i(p.x, p.z))


static func _h(x: int, y: int, z: int) -> int:
	var v := (x * 73856093) ^ (y * 19349663) ^ (z * 83492791)
	return absi(v) % 1000003


## Topo ocupado da coluna (x, z) a partir de y0 (-1 = vazia).
static func topo(m: Dictionary, x: int, z: int, y0: int = 0, y1: int = 60) -> int:
	for y in range(y1, y0 - 1, -1):
		if m.has(Vector3i(x, y, z)):
			return y
	return -1


## O vermelho do Normal vira azul (remapeamento) e o telão tem tampo de tábua
## escura: onde o tampo aparece (pisos, bordas) usa gelo. O Centro Pokémon fica
## como está.
static func _topos_de_piso(m: Dictionary, e: int) -> void:
	for p: Vector3i in m.keys():
		if m[p] != VERMELHO or _no_centro(p, e) or m.has(p + Vector3i.UP):
			continue
		m[p] = GELO


## No fim: o azul maciço com o tampo à mostra, perto do chão, vira ardósia azulada
## (emblemas deitados: fundo escuro que realça a ave): o telão claro vira lã branca.
static func _topos_de_gelo(m: Dictionary, e: int) -> void:
	for p: Vector3i in m.keys():
		var id: int = m[p]
		if (id == TELAO or id == TELAO_CLARO) and p.y <= e + 1 and not m.has(p + Vector3i.UP):
			m[p] = ARDOSIA if id == TELAO else BRANCO


# --- asas e aves ------------------------------------------------------------------


## Asa gigante de penas em leque: a raiz fica em "raiz" e a asa cresce em x para
## "lado" (+1 ou -1). Cada faixa (pena) sobe com a sua inclinação, em "profundidade"
## camadas de z (as de trás mais curtas e baixas); a raiz é dourada e a ponta é de
## nuvem.
static func asa(
	m: Dictionary, raiz: Vector3i, lado: int, comprimento: int, profundidade: int
) -> void:
	var escala := float(comprimento) / 26.0
	for j in range(ASA_FAIXAS.size()):
		var faixa: Array = ASA_FAIXAS[j]
		var comp := maxi(2, int(float(faixa[2]) * escala))
		for k in range(profundidade):
			var n := maxi(comp - 2 * k, 2)
			for i in range(n):
				var topo_y := raiz.y + int(float(faixa[1]) * escala) + int(float(faixa[0]) * i)
				topo_y -= k / 2
				var espessura := 3 if i < 4 else 2
				for y in range(topo_y - espessura + 1, topo_y + 1):
					if y < 0 or y > Y_MAXIMO:
						continue
					var id := MARMORE if j % 2 == 0 else BRANCO
					if i < 2:
						id = AMARELO
					elif i >= n - 2:
						id = NUVEM
					elif y == topo_y and j == 0 and i % 4 == 0:
						id = AMARELO
					m[Vector3i(raiz.x + lado * i, y, raiz.z + k)] = id


## Estátua de ave: relevo da silhueta do emblema (disco de raio "raio", no plano
## x-y, 2 de espessura) sobre um pedestal de mármore.
static func estatua_de_ave(m: Dictionary, base: Vector3i, raio: int) -> void:
	for dx in range(-1, 2):
		for dz in range(2):
			m[Vector3i(base.x + dx, base.y, base.z + dz)] = CLARA
			m[Vector3i(base.x + dx, base.y + 1, base.z + dz)] = MARMORE
	m[Vector3i(base.x, base.y + 2, base.z)] = AMARELO
	var cy := base.y + 3 + raio
	for u in range(-raio, raio + 1):
		for v in range(-raio, raio + 1):
			if cor_da_ave(u, v, raio) == AVE:
				m[Vector3i(base.x + u, cy + v, base.z)] = BRANCO
				m[Vector3i(base.x + u, cy + v, base.z + 1)] = MARMORE
	m[Vector3i(base.x, cy + raio + 1, base.z)] = LANTERNA


## A estátua cabe: pedestal e disco da ave (2 de espessura) livres.
static func cabe_estatua(m: Dictionary, base: Vector3i, raio: int) -> bool:
	for dx in range(-raio, raio + 1):
		for dz in range(2):
			for y in range(base.y, base.y + 4 + 2 * raio):
				if m.has(Vector3i(base.x + dx, y, base.z + dz)):
					return false
	return true


## Lugar livre: sem bloco de y0 a y1 numa caixa de raio "r" em volta de (x, z).
static func _livre(m: Dictionary, x: int, z: int, y0: int, y1: int, r: int) -> bool:
	for dx in range(-r, r + 1):
		for dz in range(-r, r + 1):
			for y in range(y0, y1 + 1):
				if m.has(Vector3i(x + dx, y, z + dz)):
					return false
	return true


## Vaso de árvore: canteiro de pedra clara, tronco e copa de folhas floridas.
static func vaso(m: Dictionary, x: int, y_piso: int, z: int) -> void:
	if not _livre(m, x, z, y_piso + 1, y_piso + 6, 1):
		return
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[Vector3i(x + dx, y_piso + 1, z + dz)] = CLARA
	m[Vector3i(x, y_piso + 2, z)] = GRAMA
	for dy in range(2, 4):
		m[Vector3i(x, y_piso + dy + 1, z)] = TRONCO
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for dy in range(4, 6):
				if absi(dx) + absi(dz) <= 1 or dy == 4:
					m[Vector3i(x + dx, y_piso + dy + 1, z + dz)] = VASO_FOLHAS


## Pináculo dourado: fuste de mármore, bola dourada e lanterna no alto.
static func pinaculo(m: Dictionary, x: int, y: int, z: int, altura: int) -> void:
	for dy in range(altura):
		m[Vector3i(x, y + dy, z)] = MARMORE
	m[Vector3i(x, y + altura, z)] = AMARELO
	m[Vector3i(x, y + altura + 1, z)] = LANTERNA


## Ilha flutuante: topo de nuvem e grama de raio "raio" em y, cone de pedra clara
## embaixo ("fundo" de profundidade), árvore e lanterna, e uma queda d'água que
## desce da borda até y_chao (bacia de água), se y_chao >= 0.
static func ilha_flutuante(
	m: Dictionary, cx: int, y: int, cz: int, raio: int, fundo: int, y_chao: int
) -> void:
	for dx in range(-raio, raio + 1):
		for dz in range(-raio, raio + 1):
			var d := Vector2(dx, dz).length()
			if d > raio + 0.4:
				continue
			m[Vector3i(cx + dx, y, cz + dz)] = GRAMA if d < raio - 0.6 else NUVEM
	for k in range(1, fundo + 1):
		var r := float(raio) * (1.0 - float(k) / (fundo + 1)) + 0.4
		for dx in range(-raio, raio + 1):
			for dz in range(-raio, raio + 1):
				if Vector2(dx, dz).length() <= r:
					m[Vector3i(cx + dx, y - k, cz + dz)] = CLARA if k % 2 == 1 else NUVEM
	for dy in range(1, 4):
		m[Vector3i(cx, y + dy, cz)] = TRONCO
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for dy in range(3, 5):
				m[Vector3i(cx + dx, y + dy, cz + dz)] = FOLHAS
	m[Vector3i(cx, y + 5, cz)] = FOLHAS
	m[Vector3i(cx + raio - 1, y + 1, cz)] = LANTERNA
	if y_chao >= 0:
		var qx := cx + raio
		for yy in range(y_chao + 1, y):
			m[Vector3i(qx, yy, cz)] = CASCATA
		m[Vector3i(qx, y_chao, cz)] = AGUA
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				if dx != 0 or dz != 0:
					m[Vector3i(qx + dx, y_chao, cz + dz)] = GELO


## Ilhas flutuantes sobre a praça (z 0..9), dos dois lados da fachada: a de baixo
## com queda d'água até o chão da praça, a de cima só de nuvem.
static func _ilhas_do_ceu(m: Dictionary) -> void:
	ilha_flutuante(m, 8, 16, 4, 4, 4, 0)
	ilha_flutuante(m, 110, 16, 4, 4, 4, 0)
	ilha_flutuante(m, 19, 27, 3, 3, 3, -1)
	ilha_flutuante(m, 99, 27, 3, 3, 3, -1)


## Asas do hall: uma de cada lado do telhado, atrás das torres monumentais.
static func _asas_do_hall(m: Dictionary, e: int) -> void:
	var y := e + 22
	asa(m, Vector3i(ASA_HALL_X[0] - 1, y, ASA_HALL_Z), -1, ASA_COMPRIMENTO, ASA_PROFUNDIDADE)
	asa(m, Vector3i(ASA_HALL_X[1] + 1, y, ASA_HALL_Z), 1, ASA_COMPRIMENTO, ASA_PROFUNDIDADE)


# --- praça: nuvens, calçada e postes ----------------------------------------------


## Praça (y 0): os gramados viram nuvem (sem as flores), a calçada central vira
## xadrez azul e branco (sem apagar o emblema deitado) com postes de lanterna.
static func _praca(a: Dictionary, m: Dictionary, _e: int) -> void:
	var r := GinasioMonumental.ret(a)
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	var meio := int((a["mosaico"] as Array)[0])
	var cz := int((a["mosaico"] as Array)[1])
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			if int(m.get(Vector3i(x, 0, z), AR)) == GRAMA:
				m[Vector3i(x, 0, z)] = NUVEM
			if int(m.get(Vector3i(x, 1, z), AR)) == FLORES:
				m.erase(Vector3i(x, 1, z))
	for x in range(meio - 4, meio + 5):
		for z in range(z0, z1 + 1):
			if Vector2(x - meio, z - cz).length() <= 3.5:
				continue
			var dx := absi(x - meio)
			var id := GELO
			if dx == 2:
				id = MARMORE
			elif dx >= 3:
				id = MARMORE if (x + z) % 2 == 0 else GELO
			m[Vector3i(x, 0, z)] = id
	for x: int in [meio - 6, meio + 6]:
		for z: int in [z0 + 1, z0 + 5]:
			if not m.has(Vector3i(x, 1, z)):
				m[Vector3i(x, 0, z)] = CLARA
				m[Vector3i(x, 1, z)] = CLARA
				m[Vector3i(x, 2, z)] = CLARA
				m[Vector3i(x, 3, z)] = LANTERNA


# --- fachada, laterais e fundos ---------------------------------------------------


## Cortina d'água (bloco 43, animado) na coluna (x, z) de y_baixo a y_alto, com a
## bacia de água embaixo.
static func cortina(m: Dictionary, x: int, z: int, y_baixo: int, y_alto: int) -> void:
	for y in range(y_baixo, y_alto + 1):
		m[Vector3i(x, y, z)] = CASCATA
	m[Vector3i(x, y_baixo - 1, z)] = AGUA


## Torre monumental: cortina de 3 de largura na frente, abaixo do emblema, caindo
## numa bacia de água rasa na praça.
static func _cortina_na_torre(r: Rect2i, m: Dictionary, e: int) -> void:
	var z := r.position.y - 1
	var cx := r.position.x + r.size.x / 2
	for x in range(cx - 1, cx + 2):
		for y in range(1, e + 17):
			m[Vector3i(x, y, z)] = CASCATA
		m[Vector3i(x, 0, z)] = AGUA
		m[Vector3i(x, 0, z - 1)] = AGUA
		m.erase(Vector3i(x, 1, z - 1))
	for dx in range(-2, 3):
		var q := Vector3i(cx + dx, 0, z - 2)
		m[q] = MARMORE
		m.erase(q + Vector3i.UP)


## Cortinas nas fachadas laterais (de fora do prédio) e nos fundos (atrás da
## arena), caindo em bacias de água no embasamento.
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
		for lado: Vector2i in [Vector2i(xo, 1), Vector2i(xl, -1)]:
			var t := topo(m, lado.x + lado.y, z, e)
			if t > e + 3:
				for dz in range(2):
					cortina(m, lado.x, z + dz, e, t - 1)
	var zf := predio.end.y
	if arena.size != Vector2i.ZERO:
		for x in range(arena.position.x + 6, arena.end.x - 4, 10):
			var t := topo(m, x, zf - 1, e)
			if t > e + 3:
				for dx in range(3):
					cortina(m, x + dx, zf, e, t - 1 - dx % 2)


# --- telhados -----------------------------------------------------------------------


## Nível do telhado da coluna (x, z) da sala de altura "altura": o bloco mais alto
## até 3 acima do forro; -1 se não há ou se passa disso (torre, outra sala).
static func _telhado_em(m: Dictionary, x: int, z: int, e: int, altura: int) -> int:
	if m.has(Vector3i(x, e + altura + 5, z)):
		return -1
	for y in range(e + altura + 4, e + altura - 1, -1):
		if m.has(Vector3i(x, y, z)):
			return y
	return -1


## Telhados planos de mármore, ameias claras no contorno e pináculos dourados.
static func _telhados(c: Dictionary, m: Dictionary, e: int) -> void:
	for p: Vector3i in m.keys():
		if (
			m[p] == MADEIRA
			and p.y >= e + 10
			and not m.has(p + Vector3i.UP)
			and not _no_centro(p, e)
		):
			m[p] = MARMORE
	for a: Dictionary in c.get("ambientes", []):
		var tipo := String(a["tipo"])
		if not COM_TELHADO.has(tipo):
			continue
		var r := GinasioMonumental.ret(a)
		var altura := int(a["altura"])
		var borda: Array[Vector2i] = []
		for x in range(r.position.x, r.end.x):
			borda.append(Vector2i(x, r.position.y))
			borda.append(Vector2i(x, r.end.y - 1))
		for z in range(r.position.y + 1, r.end.y - 1):
			borda.append(Vector2i(r.position.x, z))
			borda.append(Vector2i(r.end.x - 1, z))
		for q: Vector2i in borda:
			var t := _telhado_em(m, q.x, q.y, e, altura)
			if t < 0 or m.has(Vector3i(q.x, t + 1, q.y)):
				continue
			var k := (q.x + q.y) % 8
			if k % 2 == 0:
				m[Vector3i(q.x, t + 1, q.y)] = MARMORE
				m[Vector3i(q.x, t + 2, q.y)] = BRANCO
			if k == 0 and (q.x + q.y) % 16 == 0:
				pinaculo(m, q.x, t + 3, q.y, 3)


# --- salões: tapetes, estátuas e vasos --------------------------------------------


## Calçada em xadrez de gelo e mármore sobre a pedra clara do piso (y = e), com
## friso dourado nas bordas do tapete.
static func _calcada(m: Dictionary, e: int, r: Rect2i) -> void:
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			var p := Vector3i(x, e, z)
			if m.get(p, AR) != CLARA:
				continue
			var borda := x == r.position.x or x == r.end.x - 1
			if borda:
				m[p] = AMARELO
			else:
				m[p] = GELO if (x / 2 + z / 2) % 2 == 0 else MARMORE


## Hall: tapete xadrez no eixo, estátuas de ave junto da porta e vasos de árvore
## ao longo das paredes.
static func _hall(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	var eixo := r.position.x + r.size.x / 2
	_calcada(m, e, Rect2i(eixo - 6, r.position.y + 1, 13, r.size.y - 2))
	## Estátuas de ave dos dois lados da porta e do fundo do hall (primeiro lugar livre).
	for zs: Array in [
		range(r.position.y + 1, r.position.y + 6), range(r.end.y - 2, r.end.y - 8, -1)
	]:
		for x: int in [eixo - 12, eixo + 12]:
			for z: int in zs:
				if cabe_estatua(m, Vector3i(x, e + 1, z), 4):
					estatua_de_ave(m, Vector3i(x, e + 1, z), 4)
					break
	for z in range(r.position.y + 4, r.end.y - 3, 8):
		vaso(m, r.position.x + 2, e, z)
		vaso(m, r.end.x - 3, e, z)


## Recepção: tapete xadrez e duas estátuas de ave nas paredes de fundo.
static func _recepcao(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	var eixo := r.position.x + r.size.x / 2
	_calcada(m, e, Rect2i(eixo - 2, r.position.y + 1, 5, 14))
	for x: int in [eixo - 8, eixo + 8]:
		for z in range(r.position.y + 2, r.position.y + 12):
			if cabe_estatua(m, Vector3i(x, e + 1, z), 3):
				estatua_de_ave(m, Vector3i(x, e + 1, z), 3)
				break
	for x: int in [r.position.x + 2, r.end.x - 3]:
		vaso(m, x, e, r.end.y - 4)


static func _corredor(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	_calcada(m, e, Rect2i(r.position.x + 1, r.position.y + 3, r.size.x - 2, 5))


## Vestiário: os bancos brancos viram bancos de gelo (azuis) e o tapete central
## vira xadrez azul e branco (os armários azuis vêm do remapeamento).
static func _vestiario(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	for x in range(r.position.x + 1, r.end.x - 1):
		for z in range(r.position.y + 1, r.end.y - 1):
			var p := Vector3i(x, e + 1, z)
			if m.get(p, AR) == BRANCO and m.get(p + Vector3i.DOWN, AR) == CLARA:
				m[p] = GELO


# --- percurso M1 + M2: ilhas sobre o mar de nuvens --------------------------------


## Percurso de desafios: o piso do Normal (vidro sobre água) e tudo o que estava no
## vão saem; o chão vira um mar de nuvens (perigo, M1) com pisos seguros de pedra
## azulada, ilhas e pontes de mármore flutuando sobre ele e os elevadores do tema
## (M2, "moveis") entre elas.
static func _percurso(a: Dictionary, m: Dictionary, e: int) -> void:
	_limpar_percurso(m, e)
	var andavel := _celulas_andaveis(a)
	_mar_de_nuvens(m, e, andavel)
	for s: Array in SEGUROS:
		_seguro(m, e, s)
	for ilha: Array in ILHAS:
		_ilha(m, e, ilha)
	for movel: Dictionary in a.get("moveis", []):
		_poco_do_elevador(m, e, movel)
	## Parapeito de vidro na borda leste da ilha do baú: sem atalho de pulo até o pouso 2.
	for z in range(111, 116):
		for dy in range(1, 3):
			m[Vector3i(62, e + 6 + dy, z)] = VIDRO
	_cachoeiras(m, e)
	_lanternas_pendentes(m, e)


static func _limpar_percurso(m: Dictionary, e: int) -> void:
	for x in range(PX0, PX1 + 1):
		if x == DIVISORIA:
			continue
		for z in range(PZ0, PZ1 + 1):
			var parede := z == PZ0 or z == PZ1
			for y in range(e + 1, e + ALTURA_LIVRE + 1):
				if parede and y > e + 5:
					continue
				m.erase(Vector3i(x, y, z))
			m[Vector3i(x, e - 1, z)] = NUVEM
			m[Vector3i(x, e, z)] = NUVEM


## Colunas (x, z) de pisos seguros, ilhas, pontes e elevadores.
static func _celulas_andaveis(a: Dictionary) -> Dictionary:
	var d: Dictionary = {}
	for s: Array in SEGUROS:
		_marcar(d, int(s[0]), int(s[1]), int(s[2]), int(s[3]))
	for ilha: Array in ILHAS:
		_marcar(d, int(ilha[0]), int(ilha[1]), int(ilha[2]), int(ilha[3]))
	for movel: Dictionary in a.get("moveis", []):
		var de: Array = movel["de"]
		var tam: Array = movel.get("tam", [3, 3])
		_marcar(
			d, int(de[0]), int(de[1]), int(de[0]) + int(tam[0]) - 1, int(de[1]) + int(tam[1]) - 1
		)
	return d


static func _marcar(d: Dictionary, x0: int, z0: int, x1: int, z1: int) -> void:
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			d[Vector2i(x, z)] = true


static func _perto_de_andavel(d: Dictionary, x: int, z: int, folga: int) -> bool:
	for dx in range(-folga, folga + 1):
		for dz in range(-folga, folga + 1):
			if d.has(Vector2i(x + dx, z + dz)):
				return true
	return false


## Montes de nuvem no mar (1 a 2 de altura, longe de tudo o que se anda): o mar
## não é uma lâmina lisa. Pisar neles também devolve à largada.
static func _mar_de_nuvens(m: Dictionary, e: int, andavel: Dictionary) -> void:
	for x in range(PX0, PX1 + 1):
		if x == DIVISORIA:
			continue
		for z in range(PZ0 + 1, PZ1):
			if _h(x, 7, z) % 19 != 0 or _perto_de_andavel(andavel, x, z, 2):
				continue
			m[Vector3i(x, e + 1, z)] = NUVEM
			if _h(x, 9, z) % 3 == 0:
				m[Vector3i(x, e + 2, z)] = NUVEM


## Piso seguro: pedra azulada em xadrez (gelo e pedra clara) com borda dourada.
static func _seguro(m: Dictionary, e: int, s: Array) -> void:
	for x in range(int(s[0]), int(s[2]) + 1):
		for z in range(int(s[1]), int(s[3]) + 1):
			var borda := x == int(s[0]) or x == int(s[2]) or z == int(s[1]) or z == int(s[3])
			var id := GELO if (x + z) % 2 == 0 else CLARA
			if borda and (x + z) % 4 == 0:
				id = AMARELO
			m[Vector3i(x, e, z)] = id
			m[Vector3i(x, e - 1, z)] = CLARA


## Ilha ou ponte: tampo de mármore e gelo com borda de ouro, camada de pedra clara e
## uma base em degraus que afina para baixo (não chega ao mar).
static func _ilha(m: Dictionary, e: int, ilha: Array) -> void:
	var x0 := int(ilha[0])
	var z0 := int(ilha[1])
	var x1 := int(ilha[2])
	var z1 := int(ilha[3])
	var y := e + int(ilha[4])
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			var borda := x == x0 or x == x1 or z == z0 or z == z1
			var id := GELO if (x + z) % 2 == 0 else MARMORE
			if borda:
				id = AMARELO if (x + z) % 2 == 0 else MARMORE
			m[Vector3i(x, y, z)] = id
	var altura := int(ilha[4])
	for k in range(1, mini(altura, 4)):
		var ax0 := x0 + k
		var az0 := z0 + k
		var ax1 := x1 - k
		var az1 := z1 - k
		if ax0 > ax1 or az0 > az1:
			break
		for x in range(ax0, ax1 + 1):
			for z in range(az0, az1 + 1):
				m[Vector3i(x, y - k, z)] = CLARA if k % 2 == 1 else MARMORE


## Poço do elevador: quatro colunas douradas nos cantos de fora do tampo (nunca
## nas linhas de entrada), lanterna no alto e nada dentro do vão.
static func _poco_do_elevador(m: Dictionary, e: int, movel: Dictionary) -> void:
	var de: Array = movel["de"]
	var tam: Array = movel.get("tam", [3, 3])
	var x0 := int(de[0])
	var z0 := int(de[1])
	var x1 := x0 + int(tam[0]) - 1
	var z1 := z0 + int(tam[1]) - 1
	var alto := maxi(int(movel["altura"]), int(movel.get("altura_ate", movel["altura"])))
	var y_topo := e + alto + 4
	for x: int in [x0 - 1, x1 + 1]:
		for z: int in [z0 - 1, z1 + 1]:
			if x < PX0 or x > PX1 or z < PZ0 or z > PZ1:
				continue
			for y in range(e + 1, y_topo):
				m[Vector3i(x, y, z)] = AMARELO if (y - e) % 3 == 0 else MARMORE
			m[Vector3i(x, y_topo, z)] = LANTERNA


## Cachoeiras nas paredes norte e sul: caem do forro até o mar de nuvens.
static func _cachoeiras(m: Dictionary, e: int) -> void:
	for c: Array in CACHOEIRAS:
		for x in range(int(c[0]), int(c[1]) + 1):
			for y in range(e + 1, e + ALTURA_LIVRE - 1):
				m[Vector3i(x, y, int(c[2]))] = CASCATA


## Lanternas penduradas do forro por correntes (luz "assada", sem tocha), longe
## de tudo o que se anda (o forro fica bem acima das ilhas).
static func _lanternas_pendentes(m: Dictionary, e: int) -> void:
	var forro := e + ALTURA_LIVRE
	for x in range(8, PX1, 9):
		for z in range(102, PZ1, 10):
			if x == DIVISORIA or m.has(Vector3i(x, forro - 3, z)):
				continue
			m[Vector3i(x, forro, z)] = CORRENTE
			m[Vector3i(x, forro - 1, z)] = CORRENTE
			m[Vector3i(x, forro - 2, z)] = LANTERNA


# --- arena ------------------------------------------------------------------------


## Arena: campo de xadrez azul e branco (o disco da ave fica como o gerador
## desenhou), ilhas suspensas sobre as arquibancadas e um par de asas atrás do
## líder.
static func _arena(a: Dictionary, m: Dictionary, e: int) -> void:
	var campo := GinasioMonumental.ret(a["campo"])
	var eixo := int(a["eixo"])
	for x in range(campo.position.x, campo.end.x):
		for z in range(campo.position.y, campo.end.y):
			var p := Vector3i(x, e, z)
			var id := int(m.get(p, AR))
			if id == CLARA or id == TIJOLO:
				m[p] = GELO if (x / 3 + z / 3) % 2 == 0 else BRANCO
	for z: int in [160, 170]:
		ilha_flutuante(m, eixo - 17, e + 17, z, 3, 3, -1)
		ilha_flutuante(m, eixo + 17, e + 17, z, 3, 3, -1)
	var zf := GinasioMonumental.ret(a).end.y - 3
	asa(m, Vector3i(eixo - 7, e + 9, zf), -1, 14, 2)
	asa(m, Vector3i(eixo + 7, e + 9, zf), 1, 14, 2)


# --- portal do mundo de teste ------------------------------------------------------


## Guarita do portal (PortalZona: torres de 5 x 5 de cada lado do vão): uma asa em
## cada torre (para fora) e uma ave de mármore sobre o arco (peça própria do tipo).
static func _portal(r: Rect2i, m: Dictionary, e: int) -> void:
	var z0 := r.position.y + PortalZona.Z_MURO - PortalZona.GUARITA / 2
	var x_esq := r.position.x
	var x_dir := r.position.x + PortalZona.LARGURA - 1
	asa(m, Vector3i(x_esq - 1, e + 6, z0 + 1), -1, 6, 3)
	asa(m, Vector3i(x_dir + 1, e + 6, z0 + 1), 1, 6, 3)
	var cx := r.position.x + PortalZona.LARGURA / 2
	estatua_de_ave(
		m, Vector3i(cx, e + PortalZona.TOPO_TORRE + 1, r.position.y + PortalZona.Z_MURO - 1), 3
	)
