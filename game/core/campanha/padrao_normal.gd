class_name PadraoNormal
extends RefCounted
## Identidade arquitetônica do Ginásio Normal (Missão G1, ADR-052; documento
## docs/12-IDENTIDADE-GINASIO-NORMAL.md). Peças que todo ambiente do prédio usa,
## para salas atuais e futuras falarem a mesma língua da referência "Detalhes
## Arquitetônicos": teto de vigas de madeira em caixotões, luminárias
## pendentes em corrente, colunas de pedra com faixa acesa e capitel vermelho,
## trepadeiras, floreiras, bancos vermelhos com lanternas, fonte, luz embutida
## no piso e placas de sinalização. Coordenadas como em GinasioMonumental (y 0 =
## piso da sala, teto da sala em y_teto).

## Distância entre vigas do teto (os caixotões ficam entre elas).
const PASSO_VIGA: int = 4


## Teto em caixotões logo abaixo do deque (y_teto): moldura de vigas de tábua
## clara junto às paredes, vigas internas a cada PASSO_VIGA nos dois sentidos,
## nó escuro onde se cruzam e luz embutida na moldura entre as vigas. Os
## caixotões entre as vigas mostram o deque escuro (ou a claraboia) acima.
static func teto_de_vigas(m: Dictionary, r: Rect2i, y_teto: int) -> void:
	var y := y_teto - 1
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			var borda := x == x0 or x == x1 or z == z0 or z == z1
			var em_x := (x - x0) % PASSO_VIGA == 0
			var em_z := (z - z0) % PASSO_VIGA == 0
			if borda:
				var ao_longo := (x - x0) if (z == z0 or z == z1) else (z - z0)
				var entre := ao_longo % PASSO_VIGA == PASSO_VIGA / 2
				m[Vector3i(x, y, z)] = GinasioMonumental.FAIXA if entre else GinasioMonumental.TABUA
			elif em_x and em_z:
				m[Vector3i(x, y, z)] = GinasioMonumental.MADEIRA
			elif em_x or em_z:
				m[Vector3i(x, y, z)] = GinasioMonumental.TABUA


## Luminária pendente no centro de um caixotão: corrente presa no teto e a
## lanterna na ponta. "grande" pendura uma cruz de 5 lanternas (lustre do
## salão, como o da referência), um bloco mais baixo.
static func pendente(
	m: Dictionary, x: int, z: int, y_teto: int, comprimento: int = 1, grande: bool = false
) -> void:
	for k in range(1, comprimento + 1):
		m[Vector3i(x, y_teto - k, z)] = GinasioMonumental.CORRENTE
	var y := y_teto - comprimento - 1
	m[Vector3i(x, y, z)] = GinasioMonumental.LANTERNA
	if grande:
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			m[Vector3i(x + d.x, y, z + d.y)] = GinasioMonumental.LANTERNA
		m[Vector3i(x, y - 1, z)] = GinasioMonumental.LANTERNA


## Coluna monumental: base escura, fuste de pedra clara, faixa acesa embaixo
## do capitel vermelho e, quando "medalhao", o símbolo aceso a meia altura
## (uso estratégico: só nas colunas que ladeiam o caminho principal).
static func coluna(
	m: Dictionary, x: int, z: int, y_topo: int, medalhao: bool = false, lanterna_em: int = -1
) -> void:
	m[Vector3i(x, 1, z)] = GinasioMonumental.ESCURA
	for y in range(2, y_topo - 1):
		m[Vector3i(x, y, z)] = GinasioMonumental.CLARA
	m[Vector3i(x, y_topo - 1, z)] = GinasioMonumental.FAIXA
	m[Vector3i(x, y_topo, z)] = GinasioMonumental.VERMELHO
	if medalhao:
		m[Vector3i(x, 4, z)] = GinasioMonumental.MEDALHAO
	if lanterna_em > 0:
		m[Vector3i(x, lanterna_em, z)] = GinasioMonumental.LANTERNA


## Trepadeira pendendo do teto (comprimento blocos para baixo a partir de y_teto - 1).
static func trepadeira(m: Dictionary, x: int, z: int, y_teto: int, comprimento: int = 2) -> void:
	for k in range(1, comprimento + 1):
		var p := Vector3i(x, y_teto - k, z)
		if not m.has(p) or not BlockRegistry.e_solido(int(m[p])):
			m[p] = GinasioMonumental.TREPADEIRA


## Floreira: caixote de madeira com flores vermelhas por cima.
static func floreira(m: Dictionary, x: int, z: int) -> void:
	m[Vector3i(x, 1, z)] = GinasioMonumental.MADEIRA
	m[Vector3i(x, 2, z)] = GinasioMonumental.FLORES


## Banco vermelho de "comprimento" assentos de x0 ao longo de x (ou de z), com
## um suporte de madeira e lanterna em cada ponta (os bancos da referência).
static func banco(
	m: Dictionary, x0: int, z0: int, comprimento: int, ao_longo_de_z: bool = false
) -> void:
	var passo := Vector2i(0, 1) if ao_longo_de_z else Vector2i(1, 0)
	for k in range(-1, comprimento + 1):
		var p := Vector2i(x0, z0) + passo * k
		if k < 0 or k == comprimento:
			m[Vector3i(p.x, 1, p.y)] = GinasioMonumental.MADEIRA
			m[Vector3i(p.x, 2, p.y)] = GinasioMonumental.LANTERNA
		else:
			m[Vector3i(p.x, 1, p.y)] = GinasioMonumental.VERMELHO


## Fonte decorativa 3×3 centrada em (cx, cz): borda de pedra clara com água
## nas laterais, lanternas nos cantos e coluna central com a queda d'água.
static func fonte(m: Dictionary, cx: int, cz: int) -> void:
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[Vector3i(cx + dx, 1, cz + dz)] = GinasioMonumental.CLARA
			if dx == 0 and dz == 0:
				continue
			m[Vector3i(cx + dx, 2, cz + dz)] = (
				GinasioMonumental.LANTERNA if absi(dx) + absi(dz) == 2 else GinasioMonumental.AGUA
			)
	m[Vector3i(cx, 2, cz)] = GinasioMonumental.CLARA
	m[Vector3i(cx, 3, cz)] = GinasioMonumental.CASCATA
	m[Vector3i(cx, 4, cz)] = GinasioMonumental.CLARA
	m[Vector3i(cx, 5, cz)] = GinasioMonumental.FLORES


## Luz embutida no piso (y 0) ao longo de uma linha, a cada "passo" blocos.
static func luz_no_piso(m: Dictionary, de: Vector2i, ate: Vector2i, passo: int = 2) -> void:
	var d := (ate - de).sign()
	var n := maxi(absi(ate.x - de.x), absi(ate.y - de.y))
	for k in range(0, n + 1, passo):
		var p := de + d * k
		m[Vector3i(p.x, 0, p.y)] = GinasioMonumental.FAIXA


## Placa de sinalização: as células da placa no plano da parede (o texto é um
## Label3D criado pelo GinasioFisico a partir da mesma entrada do JSON).
static func placa(m: Dictionary, sinal: Dictionary) -> void:
	var r := GinasioMonumental.ret(sinal)
	var y := int(sinal.get("y", 5))
	GinasioMonumental.caixa(
		m, r.position.x, r.end.x - 1, y, y, r.position.y, r.end.y - 1, GinasioMonumental.PLACA
	)
