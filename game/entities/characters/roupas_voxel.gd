class_name RoupasVoxel
extends RefCounted
## Ferramentas comuns das peças dos conjuntos dos ginásios (AcessoriosPecas):
## mesmas grades e coordenadas de MuriloPecas (célula de 0,05 m, frente -Z,
## esquerda do personagem -X). Cada função desenha uma silhueta-base
## parametrizada (copa, aba redonda, casaco fechado, manga longa, capa, bota,
## luva) que as peças de RoupasCabeca, RoupasCorpo e RoupasExtremidades
## completam com os detalhes próprios.

const N_FRENTE := Vector3i(0, 0, -1)
const N_COSTAS := Vector3i(0, 0, 1)
const N_CIMA := Vector3i(0, 1, 0)
const F: float = MuriloPecas.F
const PRATA := Color("#c9ccd2")


static func cor(id: String, chave: String) -> Color:
	var cores: Dictionary = GuardaRoupa.peca(id).get("cores", {})
	return Color(String(cores.get(chave, "#ff00ff")))


static func c(x: int, y: int, z: int) -> Vector3i:
	return Vector3i(x, y, z)


## Troca material e cor só das células que já existem na caixa.
static func recobrir(
	m: MontadorVoxel, de: Vector3i, tamanho: Vector3i, material: String, tom: Color
) -> void:
	for x in range(de.x, de.x + tamanho.x):
		for y in range(de.y, de.y + tamanho.y):
			for z in range(de.z, de.z + tamanho.z):
				if m.tem(Vector3i(x, y, z)):
					m.encher(Vector3i(x, y, z), Vector3i.ONE, material, tom)


## Enche só as células vazias da caixa (por baixo do que já existe).
static func encher_vazio(
	m: MontadorVoxel, de: Vector3i, tamanho: Vector3i, material: String, tom: Color
) -> void:
	for x in range(de.x, de.x + tamanho.x):
		for y in range(de.y, de.y + tamanho.y):
			for z in range(de.z, de.z + tamanho.z):
				if not m.tem(Vector3i(x, y, z)):
					m.encher(Vector3i(x, y, z), Vector3i.ONE, material, tom)


## Alças da mochila no peito, 1 u à frente da roupa (linhas 3–12).
static func alcas(m: MontadorVoxel, tom: Color, escura: Color) -> void:
	for ix: int in [2, 7]:
		m.encher(c(ix, 3, -2), c(1, 10, 1), "detalhe", tom)
		m.pintar(c(ix, 3, -2), c(1, 1, 1), escura)


# --- cabeça -------------------------------------------------------------------


## Tira o boné da capa e põe cabelo no lugar (tintado pela cor do cabelo):
## topo em três linhas, mechas no alto de trás e topete na frente, que cobre
## as placas do símbolo do boné (z -1,06, linhas 9–11).
static func sem_bone(m: MontadorVoxel) -> void:
	m.esvaziar(c(-1, 8, -5), c(11, 1, 4))
	m.esvaziar(c(-1, 11, -1), c(11, 1, 11))
	recobrir(m, c(-1, 8, -1), c(11, 3, 11), "cabelo", Color(0.8, 0.8, 0.8))
	m.pintar(c(-1, 10, -1), c(11, 1, 11), Color(0.9, 0.9, 0.9))
	for canto: Vector2i in [Vector2i(-1, -1), Vector2i(9, -1), Vector2i(-1, 9), Vector2i(9, 9)]:
		m.esvaziar(c(canto.x, 9, canto.y), c(1, 2, 1))
	for mecha: Vector3i in [c(1, 11, 5), c(4, 11, 6), c(7, 11, 4), c(2, 11, 8), c(6, 11, 8)]:
		m.encher(mecha, c(2, 1, 2), "cabelo", Color(0.95, 0.95, 0.95))
	m.encher(c(2, 9, -2), c(5, 2, 1), "cabelo", Color(0.85, 0.85, 0.85))
	m.encher(c(3, 11, -2), c(3, 1, 2), "cabelo", Color(1.0, 1.0, 1.0))
	m.encher(c(1, 8, -2), c(2, 1, 1), "cabelo", Color(0.8, 0.8, 0.8))
	m.encher(c(6, 8, -2), c(2, 1, 1), "cabelo", Color(0.8, 0.8, 0.8))


## Tira só a aba do boné da capa (para chapéus que não têm aba na frente).
static func sem_aba(m: MontadorVoxel) -> void:
	m.esvaziar(c(-1, 8, -5), c(11, 1, 3))


## Copa que envolve o boné da capa com 1 u de folga (x/z -2..10), da linha
## `y0` com `altura` linhas, quinas aparadas e o topo um degrau para dentro.
static func copa(m: MontadorVoxel, y0: int, altura: int, tom: Color) -> void:
	m.encher(c(-2, y0, -2), c(13, altura, 13), "detalhe", tom)
	for canto: Vector2i in [Vector2i(-2, -2), Vector2i(10, -2), Vector2i(-2, 10), Vector2i(10, 10)]:
		m.esvaziar(c(canto.x, y0, canto.y), c(1, altura, 1))
	m.encher(c(-1, y0 + altura, -1), c(11, 1, 11), "detalhe", tom.lightened(0.08))
	for canto: Vector2i in [Vector2i(-1, -1), Vector2i(9, -1), Vector2i(-1, 9), Vector2i(9, 9)]:
		m.esvaziar(c(canto.x, y0 + altura, canto.y), c(1, 1, 1))


## Aba redonda na linha `y`: células a até `raio` do centro da cabeça, borda
## (último anel) no tom `borda`. Tira a aba do boné da capa antes.
static func aba_redonda(m: MontadorVoxel, y: int, raio: float, tom: Color, borda: Color) -> void:
	m.esvaziar(c(-1, 8, -5), c(11, 1, 3))
	var r := int(ceil(raio))
	for x in range(4 - r, 6 + r):
		for z in range(4 - r, 6 + r):
			var d := Vector2(x + 0.5, z + 0.5).distance_to(Vector2(4.5, 4.5))
			if d <= raio:
				m.encher(c(x, y, z), Vector3i.ONE, "detalhe", borda if d > raio - 1.0 else tom)


## Anel horizontal de 1 u em volta da caixa x -2..10 / z -2..10 (faixas de
## chapéu, tiras de óculos), só nas células da casca.
static func anel_cabeca(m: MontadorVoxel, y: int, altura: int, tom: Color) -> void:
	m.encher(c(-2, y, -2), c(13, altura, 1), "detalhe", tom)
	m.encher(c(-2, y, 10), c(13, altura, 1), "detalhe", tom)
	m.encher(c(-2, y, -1), c(1, altura, 11), "detalhe", tom)
	m.encher(c(10, y, -1), c(1, altura, 11), "detalhe", tom)
	m.esvaziar(c(-2, y, -2), c(1, altura, 1))
	m.esvaziar(c(10, y, -2), c(1, altura, 1))
	m.esvaziar(c(-2, y, 10), c(1, altura, 1))
	m.esvaziar(c(10, y, 10), c(1, altura, 1))


## Pupila e brilho desenhados por cima de uma lente opaca (z da face da
## lente), para o rosto continuar com olhar.
static func pupilas(m: MontadorVoxel, z: float, tom: Color) -> void:
	for x: float in [2.5, 6.5]:
		m.placa("olhos", Vector3(x, 4.9, z - F), N_FRENTE, Vector2(0.8, 1.5), tom)
		m.placa(
			"olhos", Vector3(x - 0.2, 5.35, z - F * 2.0), N_FRENTE, Vector2(0.4, 0.4), Color.WHITE
		)


# --- tronco -------------------------------------------------------------------


## Casaco fechado: recobre camisa, colete, cinto e gola da capa e fecha a
## frente (z -1) e as costas (z 6) das linhas 0 a 13; barra escura embaixo.
static func casaco(m: MontadorVoxel, tom: Color, escura: Color) -> void:
	recobrir(m, c(0, 0, 0), c(10, 14, 6), "detalhe", tom.darkened(0.06))
	m.encher(c(0, 0, -1), c(10, 14, 1), "detalhe", tom)
	m.encher(c(0, 0, 6), c(10, 14, 1), "detalhe", tom.darkened(0.12))
	m.esvaziar(c(4, 0, -2), c(2, 2, 1))
	m.pintar(c(0, 0, -1), c(10, 1, 8), escura)


## Saia do casaco abaixo do tronco (frente e costas, sem os lados, para as
## pernas balançarem): linhas `ate_y`..-1.
static func barra_longa(m: MontadorVoxel, ate_y: int, tom: Color, escura: Color) -> void:
	var altura := -ate_y
	m.encher(c(0, ate_y, -1), c(4, altura, 1), "detalhe", tom)
	m.encher(c(6, ate_y, -1), c(4, altura, 1), "detalhe", tom)
	m.encher(c(0, ate_y, 6), c(10, altura, 1), "detalhe", tom.darkened(0.12))
	m.pintar(c(0, ate_y, -1), c(10, 1, 8), escura)


## Capa presa nos ombros: passa por cima da mochila (linha 13) e cai atrás
## dela em duas camadas (z 12 forro, z 13 fora) até a linha `ate_y`, com as
## bordas dobradas mostrando o forro e o fecho dourado na frente.
static func capa(m: MontadorVoxel, tom: Color, forro: Color, ate_y: int, fecho: Color) -> void:
	m.encher(c(0, 13, -1), c(10, 1, 14), "detalhe", tom)
	m.encher(c(-1, ate_y, 12), c(12, 13 - ate_y, 1), "detalhe", forro)
	m.encher(c(-1, ate_y, 13), c(12, 13 - ate_y, 1), "detalhe", tom)
	m.encher(c(-1, ate_y, 11), c(1, 12 - ate_y, 1), "detalhe", forro)
	m.encher(c(10, ate_y, 11), c(1, 12 - ate_y, 1), "detalhe", forro)
	m.pintar(c(-1, ate_y, 13), c(12, 1, 1), tom.darkened(0.25))
	for ix: int in [0, 8]:
		m.encher(c(ix, 12, -2), c(2, 2, 1), "metal", fecho)
	m.placa("metal", Vector3(5.0, 12.5, -2.0 - F), N_FRENTE, Vector2(6.0, 0.3), fecho)


## Manga longa: recobre a manga curta e o antebraço até a linha `ate_y` e
## põe um punho de 2 linhas com 1 u de folga (menos do lado do tronco).
static func manga(m: MontadorVoxel, esquerdo: bool, tom: Color, punho: Color, ate_y: int) -> void:
	var x0: int = 0 if esquerdo else -1
	recobrir(m, c(x0, -4, -1), c(5, 6, 6), "detalhe", tom)
	m.pintar(c(x0, -4, 4), c(5, 6, 1), tom.darkened(0.1))
	recobrir(m, c(0, ate_y, 0), c(4, -4 - ate_y, 4), "detalhe", tom.darkened(0.04))
	var xp: int = -1 if esquerdo else 0
	m.encher(c(xp, ate_y, -1), c(5, 2, 6), "detalhe", punho)


# --- pernas e braços ----------------------------------------------------------


## Bota: caixa do pé (y -15..-13, z -2..5) e cano (y -12..`topo`, z -1..5),
## 1 u para fora só do lado de fora da perna, e sola na linha -16.
static func bota(
	m: MontadorVoxel, esquerda: bool, topo: int, tom: Color, sola: Color, material: String
) -> void:
	var x0: int = -1 if esquerda else 0
	m.encher(c(x0, -16, -2), c(6, 1, 8), "borracha", sola)
	m.encher(c(x0, -15, -2), c(6, 3, 8), material, tom)
	if topo >= -12:
		m.encher(c(x0, -12, -1), c(6, topo + 13, 7), material, tom)
	m.pintar(c(x0, topo, -1), c(6, 1, 7), tom.lightened(0.12))
	m.pintar(c(x0, -15, 5), c(6, 2, 1), tom.darkened(0.2))
	m.esvaziar(c(x0 if esquerda else x0 + 5, -15, -2), c(1, 1, 1))


## Lado de fora da perna (x da face e normal) para placas laterais.
static func lado_fora(esquerda: bool) -> Array:
	return [-1.0 - F if esquerda else 6.0 + F, Vector3i(-1 if esquerda else 1, 0, 0)]


## Luva: recobre a mão da capa (y -14..-11) e o polegar; com `grossa`, a mão
## cresce 1 u para fora, frente, trás e embaixo. Punho de 2 linhas acima.
static func luva(
	m: MontadorVoxel, esquerdo: bool, tom: Color, punho: Color, grossa: bool, material: String
) -> void:
	var dentro: int = 3 if esquerdo else 0
	recobrir(m, c(0, -14, 0), c(4, 4, 4), material, tom)
	m.encher(c(dentro, -13, -1), c(1, 2, 1), material, tom.lightened(0.06))
	var xp: int = -1 if esquerdo else 0
	if grossa:
		m.encher(c(xp, -15, -1), c(5, 5, 6), material, tom)
		m.pintar(c(xp, -15, -1), c(5, 1, 6), tom.darkened(0.15))
		m.encher(c(dentro, -13, -2), c(1, 2, 1), material, tom.lightened(0.06))
	m.encher(c(xp, -10, -1), c(5, 2, 6), "detalhe", punho)
	m.pintar(c(xp, -9, -1), c(5, 1, 6), punho.lightened(0.1))
