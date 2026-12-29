extends RefCounted
## Cenografia do Ginásio Lutador (Consolidação 2, F-025; prancha "Infográfico do
## Ginásio Lutador Laranja"), chamada por TemaGinasio.cenografia ("cenografia":
## "auto") por cima do traçado do Normal e antes do remapeamento de materiais
## (data/campanha/temas/fighting.json). Mesmo traçado e medidas; o que muda,
## um dojô-pagode de pedra cinza e laranja:
##   - emblema do punho (cor_do_emblema, F0a parte 3): fundo escuro, punho em
##     faixa luminosa e frestas laranja; o Centro Pokémon fica com a Poké Bola;
##   - estátuas de lutadores no hall, na recepção, na praça e no portal; torrinhas
##     de pagode nos cantos dos telhados, ameias com lanternas e cascatas azuis
##     nas laterais e nos fundos;
##   - percurso das TRÊS PROVAS (mecânica M4, plano 4.4): cada prova termina num
##     baú-chave que abre o portão seguinte ("bau:<id>"). Prova 1, a subida das
##     plataformas de tatame até a ilha do 2º treinador (baú na ilha, abre o
##     portão 2); prova 2, a segunda etapa (o baú do traçado, na plataforma
##     central, abre o portão 3); prova 3, o equilíbrio no Vestiário (seis
##     pilares até o tablado, abre o portão do Portal da arena). Ringues de
##     tatame, bonecos de treino e sacos de pancada nas correntes;
##   - arena: campo de tatame laranja e creme com o punho no centro.
## Coordenadas: as do mapa da planta (x, z do traçado; y já com a elevação no
## prédio, y = e é o piso). Puro e determinístico.

const AR: int = 0
const GRAMA: int = 1
const PEDRA: int = 3
const AGUA: int = 16
const VIDRO: int = 24
const CERCA: int = 30
const TIJOLO: int = 31
const CLARA: int = 32
const ESCURA: int = 33
const VERMELHO: int = 34
const BRANCO_LA: int = 35
const PRETO: int = 36
const LANTERNA: int = 37
const MADEIRA: int = 38
const JANELA: int = 42
const CASCATA: int = 43
const TELHA: int = 45
const FAIXA: int = 46
const CORRENTE: int = 48
const BASALTO: int = 71
const TATAME: int = 83
const LARANJA: int = 85
const FAIXA_BRASA: int = 101
const AMBAR: int = 15

## Cores finais do emblema (as do tema): fundo, punho (faixa luminosa) e laranja.
const FUNDO: int = PRETO
const PUNHO_COR: int = FAIXA
const SOMBRA: int = LARANJA

## Punho (17 x 17, de cima para baixo; "." fundo e frestas, "W" punho, "O" cinta).
const PUNHO: Array[String] = [
	".................",
	".................",
	".................",
	"..WW.WWW.WWW.WW..",
	".WWW.WWW.WWW.WWW.",
	".WWW.WWW.WWW.WWW.",
	".WWW.WWW.WWW.WWW.",
	".............WWW.",
	".WWWWWWWWWWWWWWW.",
	".WWWWWWWWWWWWWWW.",
	"...........WWWWW.",
	"..WWWWWWWWWWWWW..",
	"...WWWWWWWWWWW...",
	"....WWWWWWWWW....",
	"....OOOOOOOOO....",
	"....WWWWWWWWW....",
	".................",
]
## Punhos desenhados à mão para os raios 2 e 3 (torres, fachadas laterais e
## painéis): "R" fundo, "B" punho, "P" laranja, "." fora do disco.
const PUNHO_PEQUENO: Dictionary = {
	2: ["RBBBR", "BBPBB", "BBBBB", "RBBBR", "RRBRR"],
	3: ["RBBBBBR", "BBPBPBB", "BBBBBBB", "BPPPPBB", "RBBBBBR", "RRBBBRR", "RRBPBRR"],
}

## Salas com telhado (ameias e pináculos no contorno).
const COM_TELHADO: Array[String] = ["hall", "recepcao", "loja", "corredor", "percurso", "vestiario"]
## Salas com torrinhas de pagode nos cantos (4 = os quatro; 2 = só os dos fundos).
const TORRINHAS: Dictionary = {"hall": 4, "recepcao": 4, "vestiario": 4, "loja": 2}

## Retângulo do Centro Pokémon (fora da cenografia de cor).
const CENTRO := Rect2i(81, 51, 36, 36)

## --- M4: as três provas ------------------------------------------------------------
## Baús-chave acrescentados ao traçado (o da prova 2 é o do próprio traçado,
## "fighting_vestiario", na plataforma central da 2ª etapa). altura = e + h.
const BAU_PROVA_1: Dictionary = {
	"id": "fighting_prova_forca",
	"pos": [15, 110],
	"altura": 8,
	"itens": {"grande_bola": 2, "moedas": 150},
}
const BAU_PROVA_2: String = "fighting_vestiario"
const BAU_PROVA_3: Dictionary = {
	"id": "fighting_prova_espirito",
	"pos": [114, 112],
	"altura": 6,
	"itens": {"ultra_bola": 1, "pocao_maior": 2, "moedas": 200},
}
## Portão (índice em "portoes") -> baú que o abre. O portão 1 (corredor) segue
## aberto pela vitória sobre o 1º treinador.
const CHAVES: Dictionary = {
	1: "bau:fighting_prova_forca",
	2: "bau:fighting_vestiario",
	3: "bau:fighting_prova_espirito",
}
## Prova 3 (Vestiário): pilares [x0, z0, x1, z1, h] do chão ao tablado, subindo no
## máximo 1 por vão de 1 e só no mesmo nível por vão de 2 (o pulo do jogo).
const PILARES_PROVA_3: Array = [
	[100, 120, 102, 122, 1],
	[100, 116, 102, 118, 2],
	[100, 111, 102, 113, 2],
	[104, 111, 106, 113, 3],
	[109, 111, 111, 113, 3],
	[113, 111, 115, 113, 4],
]
const LIMPAR_PROVA_3 := Rect2i(96, 108, 20, 16)


static func cenografia(c: Dictionary, m: Dictionary) -> void:
	var e := int(c.get("elevacao", 0))
	provas(c)
	for a: Dictionary in c.get("ambientes", []):
		match String(a["tipo"]):
			"praca":
				_praca(a, m, e)
			"hall":
				_hall(a, m, e)
			"recepcao":
				_recepcao(a, m, e)
			"percurso":
				_percurso(a, m, e)
			"vestiario":
				_vestiario(a, m, e)
			"arena_monumental":
				_arena(a, m, e)
			"torre_monumental":
				_cascatas_da_torre(GinasioMonumental.ret(a), m, e)
			"portal_zona":
				_portal(GinasioMonumental.ret(a), m, e)
	_laterais_e_fundos(c, m, e)
	_telhados(c, m, e)
	_torrinhas(c, m, e)


# --- emblema do punho ---------------------------------------------------------------


## Desenho do emblema do tipo (TemaGinasio.desenho_do_emblema): o gerador chama
## para cada célula do disco (d <= raio + 0,5) e põe a cor devolvida; -1 = fora
## do disco (fica como está: o aro aceso).
static func cor_do_emblema(u: int, v: int, raio: int) -> int:
	if Vector2(u, v).length() > raio + 0.5:
		return -1
	if PUNHO_PEQUENO.has(raio):
		var desenho: Array = PUNHO_PEQUENO[raio]
		var letra := String(desenho[raio - v])[u + raio]
		return [FUNDO, PUNHO_COR, SOMBRA, FUNDO]["RBP.".find(letra)]
	var col := clampi(roundi(8.0 + u * 8.0 / raio), 0, 16)
	var linha := clampi(roundi(8.0 - v * 8.0 / raio), 0, 16)
	var letra := String(PUNHO[linha])[col]
	return [FUNDO, PUNHO_COR, SOMBRA][".WO".find(letra)]


# --- M4: baús-chave e portões -------------------------------------------------------


## As três provas: acrescenta os baús-chave 1 e 3 ao traçado e liga os portões 2,
## 3 e 4 aos baús (idempotente). O gerador do kit não traz baús nem portões do
## tema (Pedido 1 do relatório F-025), então a cenografia, que roda na primeira
## geração dos blocos, faz o ajuste na própria configuração; os baús novos são
## avisados ao GinasioFisico se ele já montou os seus (a lista é montada no _ready).
static func provas(c: Dictionary) -> void:
	var baus: Array = c.get("baus", [])
	for bau: Dictionary in [BAU_PROVA_1, BAU_PROVA_3]:
		if not _tem_bau(baus, String(bau["id"])):
			baus.append(bau.duplicate(true))
	c["baus"] = baus
	var portoes: Array = c.get("portoes", [])
	if portoes.size() >= 4:
		for i: int in CHAVES:
			(portoes[i] as Dictionary)["abre"] = String(CHAVES[i])
	_avisar_ginasio_fisico(c, baus)


static func _tem_bau(baus: Array, id: String) -> bool:
	for bau: Dictionary in baus:
		if String(bau.get("id", "")) == id:
			return true
	return false


static func _avisar_ginasio_fisico(c: Dictionary, baus: Array) -> void:
	var arvore := Engine.get_main_loop() as SceneTree
	if arvore == null or arvore.root == null:
		return
	var no := arvore.get_first_node_in_group(GinasioFisico.GRUPO)
	if no == null or not no.has_method("posicao_do_bau"):
		return
	var registro: Variant = no.get("_baus")
	if not registro is Dictionary:
		return
	var estado := arvore.root.get_node_or_null("GameState")
	if estado == null:
		return
	var lugar := String(c.get("tipo", ""))
	for bau: Dictionary in baus:
		var chave: String = estado.call("chave_posicao", no.call("posicao_do_bau", lugar, bau))
		if not (registro as Dictionary).has(chave):
			(registro as Dictionary)[chave] = {"tipo": lugar, "bau": bau}


# --- utilidades ---------------------------------------------------------------------


## Topo ocupado da coluna (x, z) a partir de y0 (-1 = vazia).
static func topo(m: Dictionary, x: int, z: int, y0: int = 0, y1: int = 60) -> int:
	for y in range(y1, y0 - 1, -1):
		if m.has(Vector3i(x, y, z)):
			return y
	return -1


## Pilar de tatame: fuste de basalto do chão (y_base) até h, friso aceso logo
## abaixo do topo, borda laranja e miolo de tatame.
static func pilar(m: Dictionary, r: Rect2i, y_base: int, y_topo: int) -> void:
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			for y in range(y_base, y_topo):
				m[Vector3i(x, y, z)] = (
					FAIXA if y == y_topo - 1 and y_topo - y_base >= 2 else BASALTO
				)
			var borda := (
				x == r.position.x or x == r.end.x - 1 or z == r.position.y or z == r.end.y - 1
			)
			m[Vector3i(x, y_topo, z)] = LARANJA if borda else TATAME


## Estátua de lutador em guarda (3 x 3 de base, 9 de altura): pedestal, pernas
## afastadas, cinto laranja, tronco, braços com luvas laranja e cabeça. Só em
## chão livre (devolve false se não couber).
static func estatua(m: Dictionary, x: int, y_piso: int, z: int) -> bool:
	for dx in range(-2, 3):
		for dy in range(1, 10):
			if m.has(Vector3i(x + dx, y_piso + dy, z)):
				return false
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			if m.has(Vector3i(x + dx, y_piso + 1, z + dz)):
				return false
			m[Vector3i(x + dx, y_piso + 1, z + dz)] = ESCURA
			m[Vector3i(x + dx, y_piso + 2, z + dz)] = BASALTO
	for lado: int in [-1, 1]:
		m[Vector3i(x + lado, y_piso + 3, z)] = PEDRA
		m[Vector3i(x + lado, y_piso + 4, z)] = PEDRA
		m[Vector3i(x + lado, y_piso + 3, z + 1)] = LANTERNA
	m[Vector3i(x, y_piso + 4, z)] = PEDRA
	for dx in range(-1, 2):
		m[Vector3i(x + dx, y_piso + 5, z)] = LARANJA
		m[Vector3i(x + dx, y_piso + 6, z)] = PEDRA
		m[Vector3i(x + dx, y_piso + 7, z)] = PEDRA
	for lado: int in [-2, 2]:
		m[Vector3i(x + lado, y_piso + 6, z)] = PEDRA
		m[Vector3i(x + lado, y_piso + 7, z)] = PEDRA
		m[Vector3i(x + lado, y_piso + 8, z)] = LARANJA
	m[Vector3i(x, y_piso + 8, z)] = PEDRA
	m[Vector3i(x, y_piso + 9, z)] = BASALTO
	return true


## Poste de lanterna: pilar de basalto de "altura" com a lanterna em cima.
static func poste(m: Dictionary, x: int, y_piso: int, z: int, altura: int = 2) -> void:
	if m.has(Vector3i(x, y_piso + 1, z)):
		return
	for dy in range(1, altura + 1):
		m[Vector3i(x, y_piso + dy, z)] = BASALTO
	m[Vector3i(x, y_piso + altura + 1, z)] = LANTERNA


## Cortina d'água (bloco 43, animado) na coluna (x, z) de y_baixo a y_alto, com a
## bacia de água embaixo.
static func cortina(m: Dictionary, x: int, z: int, y_baixo: int, y_alto: int) -> void:
	for y in range(y_baixo, y_alto + 1):
		m[Vector3i(x, y, z)] = CASCATA
	m[Vector3i(x, y_baixo - 1, z)] = AGUA


## Ringue de treino: tatame creme com a borda laranja acesa e um poste de
## lanterna em cada canto (só em chão de vidro livre).
static func ringue(m: Dictionary, e: int, r: Rect2i) -> void:
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			var p := Vector3i(x, e, z)
			if int(m.get(p, AR)) != VIDRO or m.has(p + Vector3i.UP):
				continue
			var borda := (
				x == r.position.x or x == r.end.x - 1 or z == r.position.y or z == r.end.y - 1
			)
			m[p] = FAIXA_BRASA if borda else TATAME
	for k: Vector2i in [
		Vector2i(r.position.x, r.position.y),
		Vector2i(r.end.x - 1, r.position.y),
		Vector2i(r.position.x, r.end.y - 1),
		Vector2i(r.end.x - 1, r.end.y - 1)
	]:
		poste(m, k.x, e, k.y, 1)


## Boneco de treino: tronco de madeira escura de 3 com a travessa de cerca e uma
## faixa laranja, sobre uma base de basalto.
static func boneco(m: Dictionary, x: int, y_piso: int, z: int) -> void:
	for dy in range(1, 5):
		if m.has(Vector3i(x, y_piso + dy, z)):
			return
	m[Vector3i(x, y_piso + 1, z)] = BASALTO
	m[Vector3i(x, y_piso + 2, z)] = MADEIRA
	m[Vector3i(x, y_piso + 3, z)] = LARANJA
	m[Vector3i(x, y_piso + 4, z)] = MADEIRA
	for lado: int in [-1, 1]:
		m[Vector3i(x + lado, y_piso + 3, z)] = CERCA


# --- praça e fachada ----------------------------------------------------------------


## Praça: estátuas de lutadores dos dois lados da calçada, postes de lanterna
## altos e cerca de madeira na beira da calçada central.
static func _praca(a: Dictionary, m: Dictionary, _e: int) -> void:
	var r := GinasioMonumental.ret(a)
	var meio := int((a["mosaico"] as Array)[0])
	var z0 := r.position.y
	for dx: int in [-17, 17]:
		var t := topo(m, meio + dx, z0 + 2, 0, 6)
		if t >= 0 and t <= 1:
			estatua(m, meio + dx, t, z0 + 2)
	for dx: int in [-7, 7]:
		for z in range(z0 + 1, r.end.y - 1, 4):
			var t := topo(m, meio + dx, z, 0, 4)
			if t == 0:
				poste(m, meio + dx, 0, z, 2)


## Torre monumental: cortinas azuis de cada lado do emblema, caindo em bacias
## na praça (as cachoeiras das laterais da fachada, na prancha).
static func _cascatas_da_torre(r: Rect2i, m: Dictionary, e: int) -> void:
	var z := r.position.y - 1
	for x: int in [r.position.x - 1, r.end.x]:
		for y in range(1, e + 15):
			if not m.has(Vector3i(x, y, z)):
				m[Vector3i(x, y, z)] = CASCATA
		m[Vector3i(x, 0, z)] = AGUA
		m.erase(Vector3i(x, 1, z - 1))
		m[Vector3i(x, 0, z - 1)] = AGUA


## Cortinas nas fachadas laterais e nos fundos, caindo em bacias de água.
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


## Telhados: ameias de pedra com pináculos e lanterna no contorno de cada sala.
static func _telhados(c: Dictionary, m: Dictionary, e: int) -> void:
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
			if (q.x + q.y) % 2 == 0:
				m[Vector3i(q.x, t + 1, q.y)] = PEDRA
			if (q.x + q.y) % 12 == 0:
				for dy in range(1, 4):
					m[Vector3i(q.x, t + dy, q.y)] = PEDRA
				m[Vector3i(q.x, t + 4, q.y)] = LANTERNA


static func _telhado_em(m: Dictionary, x: int, z: int, e: int, altura: int) -> int:
	if m.has(Vector3i(x, e + altura + 5, z)):
		return -1
	for y in range(e + altura + 4, e + altura - 1, -1):
		if m.has(Vector3i(x, y, z)):
			return y
	return -1


## Torrinhas de pagode nos cantos dos telhados: fuste oco de 5 x 5 com seteiras
## acesas e a coroa "pagode" do kit de torres.
static func _torrinhas(c: Dictionary, m: Dictionary, e: int) -> void:
	for a: Dictionary in c.get("ambientes", []):
		var tipo := String(a["tipo"])
		if not TORRINHAS.has(tipo):
			continue
		var r := GinasioMonumental.ret(a)
		var y := e + int(a["altura"]) + 2
		var fuste := mini(5, GinasioMonumental.ALTURA_MAXIMA - y - 12)
		if fuste < 3:
			continue
		var xs: Array[int] = [r.position.x + 1, r.end.x - 6]
		var zs: Array[int] = [r.position.y + 1, r.end.y - 6]
		if int(TORRINHAS[tipo]) == 2:
			zs = [r.end.y - 6]
		for x: int in xs:
			for z: int in zs:
				_torrinha(m, Rect2i(x, z, 5, 5), y, fuste)


static func _torrinha(m: Dictionary, r: Rect2i, y: int, fuste: int) -> void:
	for dy in range(fuste):
		for x in range(r.position.x, r.end.x):
			for z in range(r.position.y, r.end.y):
				if (
					x != r.position.x
					and x != r.end.x - 1
					and z != r.position.y
					and z != r.end.y - 1
				):
					continue
				var meio := x == r.position.x + 2 or z == r.position.y + 2
				var janela := meio and dy >= 1 and dy < fuste - 1
				m[Vector3i(x, y + dy, z)] = JANELA if janela else BASALTO
	KitTorres.coroa("pagode", m, r, y + fuste)


# --- salões -------------------------------------------------------------------------


## Hall: estátuas de lutadores em guarda dos dois lados da nave, entre as colunas.
static func _hall(a: Dictionary, m: Dictionary, e: int) -> void:
	var colunas: Dictionary = a.get("colunas", {})
	if colunas.is_empty():
		return
	var zs: Array = colunas["z"]
	for k in range(zs.size() - 1):
		var z := (int(zs[k]) + int(zs[k + 1])) / 2
		for x: int in [47, 71]:
			estatua(m, x, e, z)


## Recepção: um par de estátuas de cada lado do arco do hall.
static func _recepcao(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	for x: int in [r.position.x + 6, r.end.x - 7]:
		estatua(m, x, e, r.position.y + 4)


## Vestiário: tablado e pilares da prova 3 (equilíbrio), com o baú-chave no alto.
static func _vestiario(_a: Dictionary, m: Dictionary, e: int) -> void:
	var r := LIMPAR_PROVA_3
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			for y in range(e + 1, e + 14):
				m.erase(Vector3i(x, y, z))
	for p: Array in PILARES_PROVA_3:
		var pr := Rect2i(int(p[0]), int(p[1]), int(p[2]) - int(p[0]) + 1, int(p[3]) - int(p[1]) + 1)
		pilar(m, pr, e, e + int(p[4]))
	GinasioMonumental.emblema_deitado(m, 114, 112, e + 4, 1)
	for k: Vector2i in [
		Vector2i(113, 111), Vector2i(115, 111), Vector2i(113, 113), Vector2i(115, 113)
	]:
		m[Vector3i(k.x, e + 5, k.y)] = LANTERNA


# --- percurso das três provas -------------------------------------------------------


static func _percurso(a: Dictionary, m: Dictionary, e: int) -> void:
	var y_forro := e + int(a["altura"]) + 1
	var plataformas: Array = a.get("plataformas", [])
	var piscinas: Array = a.get("piscinas", [])
	## Fustes de basalto e topos de tatame com a borda laranja (o miolo branco do
	## Normal vira tatame); sem o friso de tijolo claro.
	for p: Array in plataformas:
		var h := int(p[4])
		var suspensa := p.size() > 5 and String(p[5]) == "suspensa"
		for x in range(int(p[0]), int(p[2]) + 1):
			for z in range(int(p[1]), int(p[3]) + 1):
				for y in range(e - 1 if not suspensa else e + h - 1, e + h):
					if int(m.get(Vector3i(x, y, z), AR)) == TIJOLO:
						m[Vector3i(x, y, z)] = BASALTO
				var cima := Vector3i(x, e + h, z)
				if int(m.get(cima, AR)) == BRANCO_LA:
					m[cima] = TATAME
	## Ringues de treino no chão livre e bonecos junto das paredes.
	ringue(m, e, Rect2i(6, 99, 8, 8))
	ringue(m, e, Rect2i(37, 99, 8, 8))
	for k: Vector2i in [Vector2i(4, 118), Vector2i(4, 126), Vector2i(36, 118), Vector2i(36, 126)]:
		boneco(m, k.x, e, k.y)
	## Sacos de pancada: corrente do forro e saco de madeira, longe das plataformas.
	for x in range(10, 64, 6):
		for z in range(104, 144, 8):
			if _folga(plataformas, x, z) < 4 or not _em_piscina(piscinas, x, z):
				continue
			if m.has(Vector3i(x, y_forro - 2, z)):
				continue
			for y in range(y_forro - 1, e + 10, -1):
				m[Vector3i(x, y, z)] = CORRENTE
			m[Vector3i(x, e + 10, z)] = MADEIRA
			m[Vector3i(x, e + 9, z)] = LARANJA
			m[Vector3i(x, e + 8, z)] = MADEIRA


static func _em_piscina(piscinas: Array, x: int, z: int) -> bool:
	for p: Array in piscinas:
		if x >= int(p[0]) and x <= int(p[2]) and z >= int(p[1]) and z <= int(p[3]):
			return true
	return false


## Menor distância (em blocos) de (x, z) até uma plataforma.
static func _folga(plataformas: Array, x: int, z: int) -> int:
	var menor := 99
	for p: Array in plataformas:
		var dx := maxi(maxi(int(p[0]) - x, x - int(p[2])), 0)
		var dz := maxi(maxi(int(p[1]) - z, z - int(p[3])), 0)
		menor = mini(menor, maxi(dx, dz))
	return menor


# --- arena e portal -----------------------------------------------------------------


## Arena: campo de tatame laranja e creme (xadrez de 3) em volta do punho do
## centro, lanternas em postes de pedra nos cantos do campo.
static func _arena(a: Dictionary, m: Dictionary, e: int) -> void:
	var campo := GinasioMonumental.ret(a["campo"])
	for x in range(campo.position.x, campo.end.x):
		for z in range(campo.position.y, campo.end.y):
			var p := Vector3i(x, e, z)
			var id := int(m.get(p, AR))
			if id == CLARA or id == TIJOLO:
				m[p] = TATAME if (x / 3 + z / 3) % 2 == 0 else LARANJA
	for k: Vector2i in [
		Vector2i(campo.position.x - 1, campo.position.y - 1),
		Vector2i(campo.end.x, campo.position.y - 1),
		Vector2i(campo.position.x - 1, campo.end.y),
		Vector2i(campo.end.x, campo.end.y)
	]:
		poste(m, k.x, e, k.y, 2)


## Guarita do portal (PortalZona): uma estátua de lutador na frente de cada torre
## e postes de lanterna junto do vão (peça própria do tipo).
static func _portal(r: Rect2i, m: Dictionary, e: int) -> void:
	var z := r.position.y + PortalZona.Z_MURO - PortalZona.GUARITA / 2 - 3
	for x0: int in [r.position.x + PortalZona.GUARITA / 2, r.end.x - 1 - PortalZona.GUARITA / 2]:
		estatua(m, x0, e, z)
		poste(m, x0 + (3 if x0 < r.position.x + 8 else -3), e, z, 3)
