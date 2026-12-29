extends RefCounted
## Cenografia do Ginásio Água (Consolidação 2, F-022; prancha "Ginásio Água_
## Arquitetura Aquática em Minecraft"), chamada por TemaGinasio.cenografia
## ("cenografia": "auto") por cima do traçado do Normal e antes do remapeamento
## de materiais (data/campanha/temas/water.json). Mesmo traçado e medidas; o
## que muda, palácio azul e branco sobre a água:
##   - emblema de gota (cor_do_emblema, F0a parte 3) com fundo azul profundo e
##     gota branca; o Centro Pokémon fica com a Poké Bola (preservado);
##   - praça com lagos dos dois lados da calçada em xadrez azul e branco;
##   - cortinas d'água (bloco 43, animado) na frente das torres monumentais, nas
##     laterais e nos fundos, caindo em bacias de água;
##   - aquários (vidro, água animada e coral) no hall, na recepção e no percurso;
##   - percurso M0: as plataformas do Normal viram palafitas (convés de tábuas
##     claras sobre estacas de madeira, água embaixo), as jangadas e as piscinas
##     do Normal ficam, jatos d'água caem do forro nas piscinas;
##   - arena: campo de xadrez azul e branco com a gota numa poça (água rasa) e
##     canais d'água dos dois lados do campo, com cortinas nos fundos;
##   - portal do mundo de teste com cortinas d'água e bacias.
## Os blocos azuis maciços (telão 69 e 70) têm tampo de tábua escura: onde o
## tampo aparece (pisos e topos) a cenografia usa gelo (14), azul-claro.
## Coordenadas: as do mapa da planta (y já com a elevação no prédio, y 0 = praça
## fora dele). Puro e determinístico.

const GRAMA: int = 1
const TERRA: int = 2
const AREIA: int = 6
const AGUA: int = 16
const GELO: int = 14
const VIDRO: int = 24
const CERCA: int = 30
const TIJOLO: int = 31
const CLARA: int = 32
const ESCURA: int = 33
const VERMELHO: int = 34
const BRANCO: int = 35
const LANTERNA: int = 37
const MADEIRA: int = 38
const JANELA: int = 42
const CASCATA: int = 43
const FAIXA: int = 46
const TELAO: int = 69
const TELAO_CLARO: int = 70
const ARDOSIA: int = 82
const MARMORE: int = 77
const CORAL_ROSA: int = 80
const CORAL_AMETISTA: int = 81
const TABUAS: int = 112
const AR: int = 0

## Gota do emblema: azul profundo (fundo) e a gota em telão claro (aceso: não
## escurece na sombra da fachada como a lã branca); no piso o telão claro vira
## lã branca e o telão vira gelo (o tampo dos dois é de tábua escura).
const FUNDO: int = TELAO
const GOTA: int = TELAO_CLARO
const BRILHO: int = TELAO
## Gotas desenhadas à mão para os raios 2 e 3 (torres, fachadas laterais e
## painéis): "R" fundo, "B" gota, "P" brilho, "." fora do disco.
const GOTA_PEQUENA: Dictionary = {
	2: ["..B..", "RRBRR", "RBBBR", "RBBBR", "RRBRR"],
	3: [".RRBRR.", "RRRBRRR", "RRBBBRR", "RBBBBBR", "RBBBBBR", "RRBBBRR", ".RRRRR."],
}

## Salas com telhado: ameias e pináculos no contorno.
const COM_TELHADO: Array[String] = [
	"hall", "recepcao", "loja", "centro_pokemon", "corredor", "percurso", "vestiario"
]

## Salas com torrinhas nos cantos do telhado (4 cantos; 2 = só os dos fundos).
const TORRINHAS: Dictionary = {
	"hall": 4, "recepcao": 4, "vestiario": 4, "loja": 2, "centro_pokemon": 2
}

## Retângulo do Centro Pokémon (fora do remapeamento e da cenografia de cor).
const CENTRO := Rect2i(81, 51, 36, 36)
## Folga mínima, em blocos, entre um jato d'água e qualquer plataforma.
const FOLGA_JATO: int = 3
## Altura dos aquários de salão (plataforma, água e tampo); o hall tem um beiral
## corrido a partir de 10 acima do piso (x 35 e 36) que limita a altura.
const ALTURA_AQUARIO: int = 5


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
			"percurso":
				_percurso(a, m, e)
			"arena_monumental":
				_arena(a, m, e)
			"torre_monumental":
				_cortina_na_torre(GinasioMonumental.ret(a), m, e)
			"portal_zona":
				_portal(GinasioMonumental.ret(a), m, e)
	_laterais_e_fundos(c, m, e)
	_telhados(c, m, e)
	_torrinhas(c, m, e)
	_topos_de_gelo(m)


# --- emblema de gota ------------------------------------------------------------


## Desenho do emblema do tipo (TemaGinasio.desenho_do_emblema): o gerador chama
## para cada célula do disco (d <= raio + 0,5) e põe a cor devolvida.
static func cor_do_emblema(u: int, v: int, raio: int) -> int:
	return cor_da_gota(u, v, raio)


## Cor do emblema de gota no ponto (u, v) (v para cima) do disco de raio "raio"
## (sem o aro): fundo azul, gota branca com a ponta no alto e o bojo embaixo,
## e, nos discos grandes, o sorriso da prancha.
## -1 = fora do disco (fica como está: o aro aceso).
static func cor_da_gota(u: int, v: int, raio: int) -> int:
	if Vector2(u, v).length() > raio + 0.5:
		return -1
	if GOTA_PEQUENA.has(raio):
		var desenho: Array = GOTA_PEQUENA[raio]
		var letra := String(desenho[raio - v])[u + raio]
		return [FUNDO, GOTA, BRILHO, FUNDO]["RBP.".find(letra)]
	var nu := float(u) / raio
	var nv := float(v) / raio
	if not _na_gota(nu, nv):
		return FUNDO
	if raio >= 6 and _no_sorriso(nu, nv):
		return FUNDO
	return GOTA


static func _na_gota(nu: float, nv: float) -> bool:
	## Bojo: círculo de raio 0,56 centrado em -0,26; ponta em 0,86.
	var cy := -0.26
	var r := 0.56
	if nu * nu + (nv - cy) * (nv - cy) <= r * r:
		return true
	if nv > cy and nv <= 0.86:
		return absf(nu) <= r * (0.86 - nv) / (0.86 - cy) * 0.78
	return false


## Sorriso: arco baixo no bojo (recorte azul dentro da gota).
static func _no_sorriso(nu: float, nv: float) -> bool:
	return absf(nu) <= 0.3 and absf(nv - (-0.42 + 1.6 * nu * nu)) <= 0.075


# --- cores e topos ----------------------------------------------------------------


static func _no_centro(p: Vector3i, e: int) -> bool:
	return p.y >= e and CENTRO.has_point(Vector2i(p.x, p.z))


## O vermelho do Normal vira azul (remapeamento) e o telão tem tampo de tábua
## escura: onde o tampo aparece (pisos, bordas, topos) usa gelo. Faixa luminosa
## de piso também (largadas e frisos baixos). O Centro Pokémon fica como está.
static func _topos_de_piso(m: Dictionary, e: int) -> void:
	for p: Vector3i in m.keys():
		var id: int = m[p]
		if id != VERMELHO and id != FAIXA:
			continue
		if _no_centro(p, e) or m.has(p + Vector3i.UP):
			continue
		if id == VERMELHO or p.y <= e + 9:
			m[p] = GELO


## No fim: o azul maciço com o tampo à mostra vira gelo (emblemas deitados,
## ilhas, calçadas): azul vira gelo e a gota (telão claro) vira lã branca.
static func _topos_de_gelo(m: Dictionary) -> void:
	for p: Vector3i in m.keys():
		var id: int = m[p]
		if (id == TELAO or id == TELAO_CLARO) and not m.has(p + Vector3i.UP):
			m[p] = GELO if id == TELAO else BRANCO


# --- praça: lagos e calçada --------------------------------------------------------


## Praça (y 0): os canteiros do meio viram lagos de 1 de fundo (seguros) entre as
## trilhas, a calçada central vira xadrez azul e branco, com lanternas nos postes.
static func _praca(a: Dictionary, m: Dictionary, _e: int) -> void:
	var r := GinasioMonumental.ret(a)
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	var meio := int((a["mosaico"] as Array)[0])
	var cz := int((a["mosaico"] as Array)[1])
	for faixa: Array in [[x0 + 12, meio - 15], [meio + 15, x1 - 12]]:
		for x in range(int(faixa[0]), int(faixa[1]) + 1):
			for z in range(z0 + 2, z1):
				_lago(m, x, z)
	## Calçada central: azul e branco, sem apagar o emblema deitado.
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


## Água de 1 de fundo no nível da praça (sebe e flor do canteiro saem).
static func _lago(m: Dictionary, x: int, z: int) -> void:
	m[Vector3i(x, 0, z)] = AGUA
	m.erase(Vector3i(x, 1, z))
	m.erase(Vector3i(x, 2, z))


# --- fachada, laterais e fundos ---------------------------------------------------


## Cortina d'água (bloco 43, animado) na coluna (x, z) de y_baixo a y_alto, com a
## bacia de água embaixo.
static func cortina(m: Dictionary, x: int, z: int, y_baixo: int, y_alto: int) -> void:
	for y in range(y_baixo, y_alto + 1):
		m[Vector3i(x, y, z)] = CASCATA
	m[Vector3i(x, y_baixo - 1, z)] = AGUA


static func _topo(m: Dictionary, x: int, z: int, y0: int = 0, y1: int = 60) -> int:
	for y in range(y1, y0 - 1, -1):
		if m.has(Vector3i(x, y, z)):
			return y
	return -1


## Torre monumental: cortina de 3 de largura na frente, abaixo do emblema, caindo
## no lago da praça (a face do embasamento vira água corrente).
static func _cortina_na_torre(r: Rect2i, m: Dictionary, e: int) -> void:
	var z := r.position.y - 1
	var cx := r.position.x + r.size.x / 2
	for x in range(cx - 1, cx + 2):
		for y in range(1, e + 17):
			m[Vector3i(x, y, z)] = CASCATA
		m[Vector3i(x, 0, z)] = AGUA
		m[Vector3i(x, 0, z - 1)] = AGUA
		m.erase(Vector3i(x, 1, z - 1))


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
			var t := _topo(m, lado.x + lado.y, z, e)
			if t > e + 3:
				for dz in range(2):
					cortina(m, lado.x, z + dz, e, t - 1)
	var zf := predio.end.y
	if arena.size != Vector2i.ZERO:
		for x in range(arena.position.x + 6, arena.end.x - 4, 10):
			var t := _topo(m, x, zf - 1, e)
			if t > e + 3:
				for dx in range(3):
					cortina(m, x + dx, zf, e, t - 1 - dx % 2)


# --- salões: pisos e aquários -----------------------------------------------------


## Aquário: "w" x "d" (x, z) a partir de (x0, e+1, z0), altura "h". Plataforma
## de mármore, água animada (cascata) dentro de vidro nas faces que dão para o
## salão ("frente": +x, -x, +z ou -z; a de trás encosta na parede), corais no
## fundo, estacas de madeira nos cantos da frente e tampo com lanternas. Só
## entra em lugar livre; devolve se foi construído.
static func aquario(
	m: Dictionary, e: int, origem: Vector2i, tam: Vector2i, h: int, frente: Vector2i
) -> bool:
	for dx in range(tam.x):
		for dz in range(tam.y):
			for dy in range(0, h + 2):
				if m.has(Vector3i(origem.x + dx, e + 1 + dy, origem.y + dz)):
					return false
	for dx in range(tam.x):
		for dz in range(tam.y):
			var x := origem.x + dx
			var z := origem.y + dz
			var lado_x := dx == 0 or dx == tam.x - 1
			var lado_z := dz == 0 or dz == tam.y - 1
			m[Vector3i(x, e + 1, z)] = MARMORE
			for dy in range(1, h):
				var casca := lado_x or lado_z
				var id := VIDRO if casca else CASCATA
				if not casca and dy == 1:
					id = _coral(x, z)
				elif not casca and dy == 2 and _h(x, 4, z) % 5 < 2:
					id = CORAL_AMETISTA if _h(x, 5, z) % 2 == 0 else CORAL_ROSA
				m[Vector3i(x, e + 1 + dy, z)] = id
			m[Vector3i(x, e + 1 + h, z)] = MARMORE
	## Estacas de madeira nos dois cantos da frente e lanternas no tampo.
	var cantos: Array[Vector2i] = []
	for dx: int in [0, tam.x - 1]:
		for dz: int in [0, tam.y - 1]:
			var voltado := (
				(frente.x > 0 and dx == tam.x - 1)
				or (frente.x < 0 and dx == 0)
				or (frente.y > 0 and dz == tam.y - 1)
				or (frente.y < 0 and dz == 0)
			)
			var q := Vector2i(origem.x + dx, origem.y + dz)
			if voltado:
				cantos.append(q)
				for dy in range(1, h):
					m[Vector3i(q.x, e + 1 + dy, q.y)] = MADEIRA
	for q: Vector2i in cantos:
		m[Vector3i(q.x, e + 2 + h, q.y)] = LANTERNA
	return true


## Fundo do aquário: corais rosa e ametista e areia entre eles.
static func _coral(x: int, z: int) -> int:
	var k := _h(x, 3, z) % 7
	if k < 2:
		return CORAL_ROSA
	if k < 4:
		return CORAL_AMETISTA
	return AREIA


## Hall: piso de calçada azul e branca no eixo e aquários dos dois lados da nave,
## junto das paredes (entre a passagem dos pátios e as colunas).
static func _hall(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	var eixo := r.position.x + r.size.x / 2
	_calcada(m, e, Rect2i(eixo - 6, r.position.y + 1, 13, r.size.y - 2), eixo)
	## As trepadeiras do beiral pendem a cada 6 de z (z 12 + 6k na esquerda, 14 + 6k
	## na direita): os tanques ficam entre elas.
	for z: int in [13, 19, 37, 43]:
		aquario(m, e, Vector2i(r.position.x + 1, z), Vector2i(4, 5), ALTURA_AQUARIO, Vector2i(1, 0))
	for z: int in [15, 21, 33, 39]:
		aquario(m, e, Vector2i(r.end.x - 6, z), Vector2i(4, 5), ALTURA_AQUARIO, Vector2i(-1, 0))


## Recepção: calçada em xadrez e dois aquários grandes nas paredes de fundo.
static func _recepcao(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	var eixo := r.position.x + r.size.x / 2
	var z := r.position.y + 10
	aquario(m, e, Vector2i(r.position.x + 1, z), Vector2i(4, 5), ALTURA_AQUARIO, Vector2i(1, 0))
	aquario(m, e, Vector2i(r.end.x - 5, z), Vector2i(4, 5), ALTURA_AQUARIO, Vector2i(-1, 0))
	_calcada(m, e, Rect2i(eixo - 2, r.position.y + 1, 5, 14), eixo)


static func _corredor(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	_calcada(m, e, Rect2i(r.position.x + 1, r.position.y + 3, r.size.x - 2, 5), 0)


## Calçada em xadrez de gelo e branco sobre a pedra clara do piso (y = e).
static func _calcada(m: Dictionary, e: int, r: Rect2i, _eixo: int) -> void:
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			var p := Vector3i(x, e, z)
			if m.get(p, AR) != CLARA:
				continue
			m[p] = GELO if (x / 2 + z / 2) % 2 == 0 else BRANCO


# --- percurso M0: palafitas, jangadas e jatos --------------------------------------


## Percurso de desafios (M0): as plataformas do Normal viram palafitas e há jatos
## d'água do forro nas piscinas. Jangadas (moveis) e piscinas ficam como no
## Normal: a queda cai em água de 2 de fundo, com o degrau raso de saída.
static func _percurso(a: Dictionary, m: Dictionary, e: int) -> void:
	var plataformas: Array = a.get("plataformas", [])
	var piscinas: Array = a.get("piscinas", [])
	for p: Array in plataformas:
		_palafita(m, e, p, piscinas)
	_leito_sob_o_vidro(a, m, e)
	var y_forro := e + int(a["altura"]) + 1
	for pis: Array in piscinas:
		_jato(m, e, pis, plataformas, y_forro)
	_aquarios_do_percurso(m, e)


## O piso de vidro do Normal tem água por baixo que o jogo não desenha sob o vidro
## (aparece a terra): o leito vira cascata (bloco 43, azul e animado), que se vê
## pelo vidro como água corrente. As linhas da grade (faixa, de tampo escuro) viram gelo.
static func _leito_sob_o_vidro(a: Dictionary, m: Dictionary, e: int) -> void:
	var d := GinasioMonumental.ret(a).grow(-1)
	for x in range(d.position.x, d.end.x):
		for z in range(d.position.y, d.end.y):
			if m.get(Vector3i(x, e, z), AR) != VIDRO:
				continue
			var baixo := Vector3i(x, e - 1, z)
			var id := int(m.get(baixo, AR))
			if id == AGUA:
				m[baixo] = CASCATA
			elif id == FAIXA:
				m[baixo] = GELO


static func _na_piscina(piscinas: Array, x: int, z: int) -> int:
	## 0 = fora, 1 = fundo, 2 = degrau raso.
	for pis: Array in piscinas:
		if x < int(pis[0]) or x > int(pis[2]) or z < int(pis[1]) or z > int(pis[3]):
			continue
		if pis.size() > 4:
			var s: Array = pis[4]
			if x >= int(s[0]) and x <= int(s[2]) and z >= int(s[1]) and z <= int(s[3]):
				return 2
		return 1
	return 0


## Plataforma [x0, z0, x1, z1, h, estilo?] vira palafita: o pilar de pedra sai, a
## água (ou o vidro do piso) volta embaixo, estacas de madeira nos cantos e meio
## dos lados (tábuas claras), cinta de madeira escura sob o convés de tábuas
## claras. A ilha de chegada do treinador mantém o topo do Normal (gota deitada)
## sobre as estacas.
static func _palafita(m: Dictionary, e: int, p: Array, piscinas: Array) -> void:
	var x0 := int(p[0])
	var z0 := int(p[1])
	var x1 := int(p[2])
	var z1 := int(p[3])
	var h := int(p[4])
	var estilo := String(p[5]) if p.size() > 5 else "pilar"
	var topo := e + h
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			var borda := x == x0 or x == x1 or z == z0 or z == z1
			if estilo != "suspensa":
				for y in range(e - 1, topo):
					m.erase(Vector3i(x, y, z))
				var fundo := _na_piscina(piscinas, x, z)
				m[Vector3i(x, e, z)] = VIDRO if fundo == 0 else AGUA
				m[Vector3i(x, e - 1, z)] = CLARA if fundo == 2 else AGUA
				if h >= 2 and borda:
					m[Vector3i(x, topo - 1, z)] = MADEIRA
			if estilo != "ilha":
				var miolo := x == (x0 + x1) / 2 and z == (z0 + z1) / 2 and x1 - x0 < 4
				m[Vector3i(x, topo, z)] = GELO if (miolo or (borda and x1 - x0 >= 4)) else TABUAS
	if estilo == "suspensa" or h < 2:
		return
	## Estacas: cantos e a cada 4 blocos ao longo dos lados.
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			var canto := (x == x0 or x == x1) and (z == z0 or z == z1)
			var meio := (
				((x == x0 or x == x1) and (z - z0) % 4 == 0)
				or ((z == z0 or z == z1) and (x - x0) % 4 == 0)
			)
			if not canto and not meio:
				continue
			for y in range(e - 1, topo):
				m[Vector3i(x, y, z)] = TABUAS


## Jato d'água: coluna 2 x 2 de cortina do forro até a água, num ponto do fundo
## da piscina longe (FOLGA_JATO) das plataformas, das bordas e do degrau raso.
static func _jato(m: Dictionary, e: int, pis: Array, plataformas: Array, y_forro: int) -> void:
	var melhor := Vector2i(-1, -1)
	var folga_melhor := -1
	for x in range(int(pis[0]) + 2, int(pis[2]) - 2):
		for z in range(int(pis[1]) + 2, int(pis[3]) - 2):
			var d := _folga(plataformas, pis, x, z)
			if d > folga_melhor:
				folga_melhor = d
				melhor = Vector2i(x, z)
	if folga_melhor < FOLGA_JATO:
		return
	for dx in range(2):
		for dz in range(2):
			for y in range(e + 1, y_forro - 1):
				m[Vector3i(melhor.x + dx, y, melhor.y + dz)] = CASCATA
	## Anel de espuma (gelo) no alto, preso ao forro.
	for dx in range(-1, 3):
		for dz in range(-1, 3):
			var q := Vector3i(melhor.x + dx, y_forro - 2, melhor.y + dz)
			if not m.has(q):
				m[q] = GELO


## Menor distância (Chebyshev) do 2 x 2 em (x, z) a uma plataforma, à borda da
## piscina e ao degrau raso; 99 se não há.
static func _folga(plataformas: Array, pis: Array, x: int, z: int) -> int:
	var d := 99
	for q: Array in plataformas:
		var dx := maxi(maxi(int(q[0]) - (x + 1), x - int(q[2])), 0)
		var dz := maxi(maxi(int(q[1]) - (z + 1), z - int(q[3])), 0)
		d = mini(d, maxi(dx, dz))
	if pis.size() > 4:
		var s: Array = pis[4]
		var dx := maxi(maxi(int(s[0]) - (x + 1), x - int(s[2])), 0)
		var dz := maxi(maxi(int(s[1]) - (z + 1), z - int(s[3])), 0)
		d = mini(d, maxi(dx, dz))
	return d


## Aquários no alto das paredes de fundo do percurso (sul), entre as largadas.
static func _aquarios_do_percurso(m: Dictionary, e: int) -> void:
	for x: int in [15, 24, 46, 55]:
		aquario(m, e, Vector2i(x, 144), Vector2i(7, 3), 7, Vector2i(0, -1))


# --- telhados: ameias, pináculos, pirâmide de cristal e lagos de cobertura -----------


## Nível do telhado da coluna (x, z) da sala de altura "altura": o bloco mais alto
## até 3 acima do forro; -1 se não há ou se passa disso (torre, outra sala).
static func _telhado_em(m: Dictionary, x: int, z: int, e: int, altura: int) -> int:
	if m.has(Vector3i(x, e + altura + 5, z)):
		return -1
	for y in range(e + altura + 4, e + altura - 1, -1):
		if m.has(Vector3i(x, y, z)):
			return y
	return -1


static func _telhados(c: Dictionary, m: Dictionary, e: int) -> void:
	## Tampo dos telhados planos: ardósia no lugar da tábua escura.
	for p: Vector3i in m.keys():
		if (
			m[p] == MADEIRA
			and p.y >= e + 10
			and not m.has(p + Vector3i.UP)
			and not _no_centro(p, e)
		):
			m[p] = ARDOSIA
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
				m[Vector3i(q.x, t + 1, q.y)] = CLARA
				m[Vector3i(q.x, t + 2, q.y)] = CLARA
			if k == 0 and (q.x + q.y) % 16 == 0:
				for dy in range(3, 6):
					m[Vector3i(q.x, t + dy, q.y)] = CLARA
				m[Vector3i(q.x, t + 6, q.y)] = LANTERNA
		if tipo == "recepcao":
			_piramide(
				m,
				Vector2i(r.position.x + r.size.x / 2, r.position.y + r.size.y / 2),
				e + altura + 1,
				9
			)
		elif tipo == "loja":
			_lago_de_cobertura(
				m, Rect2i(r.position.x + 3, r.position.y + 3, 11, 11), e + altura + 1
			)
		elif tipo == "centro_pokemon":
			_lago_de_cobertura(m, Rect2i(r.end.x - 14, r.position.y + 3, 11, 11), e + altura + 1)


## Pirâmide de cristal (vidro com arestas de madeira escura) em degraus sobre o
## telhado, de meia-largura "meia" no nível y_base, com a agulha e a lanterna.
static func _piramide(m: Dictionary, c: Vector2i, y_base: int, meia: int) -> void:
	for k in range(meia):
		var h := meia - k
		for dx in range(-h, h + 1):
			for dz in range(-h, h + 1):
				if absi(dx) != h and absi(dz) != h:
					continue
				var aresta := absi(dx) == h and absi(dz) == h
				var p := Vector3i(c.x + dx, y_base + k, c.y + dz)
				if not m.has(p):
					m[p] = MADEIRA if aresta or k % 3 == 0 else VIDRO
	var topo := y_base + meia
	for dy in range(3):
		m[Vector3i(c.x, topo + dy, c.y)] = CERCA
	m[Vector3i(c.x, topo + 3, c.y)] = LANTERNA


## Lago de cobertura: borda de pedra clara de 2, água de 1 de fundo e pináculos
## com lanterna nos cantos.
static func _lago_de_cobertura(m: Dictionary, r: Rect2i, y: int) -> void:
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			var borda := (
				x == r.position.x or x == r.end.x - 1 or z == r.position.y or z == r.end.y - 1
			)
			if borda:
				m[Vector3i(x, y, z)] = CLARA
				m[Vector3i(x, y + 1, z)] = CLARA
			else:
				m[Vector3i(x, y, z)] = AGUA
				m[Vector3i(x, y - 1, z)] = GELO
	for k: Vector2i in [
		Vector2i(r.position.x, r.position.y),
		Vector2i(r.end.x - 1, r.position.y),
		Vector2i(r.position.x, r.end.y - 1),
		Vector2i(r.end.x - 1, r.end.y - 1)
	]:
		for dy in range(2, 5):
			m[Vector3i(k.x, y + dy, k.y)] = CLARA
		m[Vector3i(k.x, y + 5, k.y)] = LANTERNA


## Torrinhas de agulha nos cantos dos telhados (as flechas finas da prancha): fuste
## oco de 5 x 5 com seteiras acesas e a coroa "agulha" do kit de torres. Hall,
## recepção e vestiário nos 4 cantos; Loja e Centro só nos cantos dos fundos (os
## da frente têm o lago de cobertura).
static func _torrinhas(c: Dictionary, m: Dictionary, e: int) -> void:
	for a: Dictionary in c.get("ambientes", []):
		var tipo := String(a["tipo"])
		if not TORRINHAS.has(tipo):
			continue
		var r := GinasioMonumental.ret(a)
		var y := e + int(a["altura"]) + 2
		var fuste := mini(6, GinasioMonumental.ALTURA_MAXIMA - y - 12)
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
				var janela := meio and dy >= 2 and dy < fuste - 1
				m[Vector3i(x, y + dy, z)] = JANELA if janela else CLARA
	KitTorres.coroa("agulha", m, r, y + fuste)


# --- arena ------------------------------------------------------------------------


## Arena: campo de xadrez azul e branco; o disco da gota (fundo azul) vira água de
## 1 de fundo e a gota fica em ilhas de piso branco; canais d'água no lugar das
## faixas vermelhas dos dois lados do campo e cortinas nos fundos.
static func _arena(a: Dictionary, m: Dictionary, e: int) -> void:
	var campo := GinasioMonumental.ret(a["campo"])
	var eixo := int(a["eixo"])
	var d := GinasioMonumental.ret(a).grow(-1)
	for x in range(campo.position.x, campo.end.x):
		for z in range(campo.position.y, campo.end.y):
			var p := Vector3i(x, e, z)
			var id := int(m.get(p, AR))
			if id == TELAO:
				m[p] = AGUA
				m[p + Vector3i.DOWN] = GELO
			elif id == CLARA or id == TIJOLO:
				m[p] = GELO if (x / 3 + z / 3) % 2 == 0 else BRANCO
	## Canais d'água nas duas faixas de cada lado do campo.
	var fx0 := campo.position.x
	for z in range(d.position.y, d.end.y):
		for x: int in [fx0 - 2, fx0 - 1, 2 * eixo - fx0 + 2, 2 * eixo - fx0 + 1]:
			var p := Vector3i(x, e, z)
			var id := int(m.get(p, AR))
			if id == VERMELHO or id == FAIXA or id == GELO:
				m[p] = AGUA
				m[p + Vector3i.DOWN] = GELO
	## Cortinas na parede do fundo, caindo em bacias (água rasa).
	var zf := d.end.y - 1
	for x: int in [72, 73, 74, 108, 109, 110, 83, 84, 98, 99]:
		if _topo(m, x, zf + 1, e) < e + 10:
			continue
		for y in range(e + 1, e + 17):
			if not m.has(Vector3i(x, y, zf)):
				m[Vector3i(x, y, zf)] = CASCATA
		for dz in range(3):
			m[Vector3i(x, e, zf - dz)] = AGUA
			m[Vector3i(x, e - 1, zf - dz)] = GELO


# --- portal do mundo de teste ------------------------------------------------------


## Guarita do portal (PortalZona: torres de 5 x 5 de cada lado do vão): cortina
## d'água de 3 de largura na frente de cada torre, caindo numa bacia de água
## (peça própria do tipo Água).
static func _portal(r: Rect2i, m: Dictionary, e: int) -> void:
	var z := r.position.y + PortalZona.Z_MURO - PortalZona.GUARITA / 2 - 1
	for x0: int in [r.position.x, r.position.x + PortalZona.LARGURA - PortalZona.GUARITA]:
		for dx in range(1, PortalZona.GUARITA - 1):
			for y in range(e + 1, e + PortalZona.TOPO_TORRE + 1):
				m[Vector3i(x0 + dx, y, z)] = CASCATA
		for dx in range(0, PortalZona.GUARITA):
			for dz in range(0, 3):
				m[Vector3i(x0 + dx, e, z - dz)] = AGUA
				m[Vector3i(x0 + dx, e - 1, z - dz)] = GELO


# --- utilidades -------------------------------------------------------------------


static func _h(x: int, y: int, z: int) -> int:
	var v := (x * 73856093) ^ (y * 19349663) ^ (z * 83492791)
	return absi(v) % 1000003
