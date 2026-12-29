class_name TheoPecas
extends RefCounted
## A arte do Theo (ADR-057), primeiro treinador do corredor do Ginásio Normal,
## seguindo a prancha enviada pelo dono (docs/qa/theo/ANALISE_VISUAL.md):
## cabelo castanho espetado em três camadas, óculos de aventura na testa,
## jaqueta azul aberta com capuz, camiseta cinza, alça de couro com fivela,
## cinto, mochila amarela, luvas sem dedos, bermuda cargo, pernas de fora e
## tênis azuis. Mesma grade, deslocamentos e convenções de MuriloPecas (frente
## -Z, esquerdo do personagem -X, célula de 0,05 m); pele, cabelo, camiseta
## ("camisa") e bermuda ("calca") são tintados pelas cores do NpcDef.

const RUIDO: Dictionary = {
	"pele": 0.02,
	"cabelo": 0.08,
	"camisa": 0.03,
	"calca": 0.06,
	"detalhe": 0.04,
	"metal": 0.0,
	"olhos": 0.0,
	"borracha": 0.02,
	"lente": 0.0,
}
const N_FRENTE := Vector3i(0, 0, -1)
const F: float = 0.06

const JAQUETA := Color("#1f4b92")
const JAQUETA_CLARA := Color("#2c63b8")
const JAQUETA_ESCURA := Color("#163668")
const CAPUZ := Color("#e4e4e4")
const CAPUZ_SOMBRA := Color("#b9b9b9")
const BARRA_BRANCA := Color("#e9e9e9")
const CORDAO := Color("#e8b72a")
const REMENDO := Color("#e8b72a")
const ALCA_COURO := Color("#7a4a22")
const ALCA_ESCURA := Color("#5a3416")
const OURO := Color("#d9a93a")
const CINTO := Color("#2a2a2a")
const FIVELA_PRETA := Color("#3a3a3a")
const MOCHILA := Color("#e2a826")
const MOCHILA_SOMBRA := Color("#b8841b")
const MOCHILA_TAMPA := Color("#f0bd3a")
const PRATA := Color("#b9bcc2")
const LUVA := Color("#262626")
const LUVA_PLACA := Color("#8a8a8a")
const MUNHEQUEIRA := Color("#1c1c1c")
const TENIS := Color("#2a4f9a")
const TENIS_ESCURO := Color("#1d3a74")
const SOLA := Color("#efefef")
const BIQUEIRA := Color("#efefef")
const GOLA_TENIS := Color("#c9c9c9")
const DETALHE_AMARELO := Color("#e8b72a")
const CADARCO := Color("#e0e0e0")
const ARMACAO := Color("#8a8f99")
const ARMACAO_CLARA := Color("#a9aeb8")
const ARMACAO_ESCURA := Color("#4b4f58")
const LENTE := Color("#3c7bd9")
const LENTE_BRILHO := Color("#8fc4ff")
const TIRA := Color("#3a2a1e")
const OLHO_BRANCO := Color("#f6f6f6")
const PUPILA := Color("#3b2314")
const BRILHO := Color("#ffffff")
const SOBRANCELHA := Color("#2a1810")
const BOCA := Color("#7a2d2d")
const BOCA_ABERTA := Color("#4a1a1a")
const DENTES := Color("#f4eee6")
const BOCHECHA := Color(1.0, 0.92, 0.9)
const POKE_VERMELHO := Color("#d8302d")
const POKE_BRANCO := Color("#f4f4f4")
const POKE_PRETO := Color("#1c1c1c")
## Tufos do cabelo acima do topo da cabeça: célula e fator de tom.
const TUFOS: Array = [
	[Vector3i(0, 10, 1), 0.95],
	[Vector3i(2, 10, 3), 1.0],
	[Vector3i(6, 10, 2), 1.0],
	[Vector3i(8, 10, 4), 0.95],
	[Vector3i(1, 10, 6), 0.85],
	[Vector3i(3, 10, 8), 0.9],
	[Vector3i(5, 10, 5), 0.95],
	[Vector3i(7, 10, 7), 0.85],
	[Vector3i(9, 10, 0), 0.9],
	[Vector3i(-1, 10, 5), 0.85],
	[Vector3i(2, 11, 3), 1.0],
	[Vector3i(5, 11, 5), 1.0],
	[Vector3i(7, 11, 1), 0.95],
	[Vector3i(0, 11, 7), 0.9],
	[Vector3i(-2, 8, 4), 0.9],
	[Vector3i(10, 8, 3), 0.9],
	[Vector3i(-2, 9, 6), 0.85],
	[Vector3i(10, 9, 7), 0.85],
	[Vector3i(2, 10, 9), 0.9],
	[Vector3i(5, 10, 9), 0.8],
	[Vector3i(8, 10, 9), 0.9],
	[Vector3i(-1, 10, 2), 0.9],
	[Vector3i(9, 10, 7), 0.85],
]


static func cabeca(expressao: String) -> MontadorVoxel:
	var m := _novo()
	m.encher(_c(0, 0, 0), _c(9, 9, 9), "pele", _tom(0.97))
	m.pintar(_c(0, 0, 0), _c(9, 1, 9), _tom(0.9))
	m.pintar(_c(0, 7, 0), _c(9, 2, 9), _tom(1.0))
	m.pintar(_c(0, 2, 0), _c(2, 2, 1), BOCHECHA)
	m.pintar(_c(7, 2, 0), _c(2, 2, 1), BOCHECHA)
	m.encher(_c(-1, 3, 3), _c(1, 2, 2), "pele", _tom(0.92))
	m.encher(_c(9, 3, 3), _c(1, 2, 2), "pele", _tom(0.92))
	_rosto(m, expressao)
	_cabelo(m)
	_oculos(m)
	return m


static func _rosto(m: MontadorVoxel, expressao: String) -> void:
	m.encher(_c(1, 4, 0), _c(1, 2, 1), "olhos", OLHO_BRANCO)
	m.encher(_c(2, 4, 0), _c(1, 2, 1), "olhos", PUPILA)
	m.encher(_c(6, 4, 0), _c(1, 2, 1), "olhos", PUPILA)
	m.encher(_c(7, 4, 0), _c(1, 2, 1), "olhos", OLHO_BRANCO)
	m.placa("olhos", Vector3(2.3, 5.55, -F), N_FRENTE, Vector2(0.5, 0.5), BRILHO)
	m.placa("olhos", Vector3(6.7, 5.55, -F), N_FRENTE, Vector2(0.5, 0.5), BRILHO)
	## Sobrancelhas grossas, pouco inclinadas: olhar animado, não zangado.
	for x: float in [1.7, 7.3]:
		m.placa("detalhe", Vector3(x, 6.45, -F), N_FRENTE, Vector2(1.4, 0.7), SOBRANCELHA)
	for x: float in [2.9, 6.1]:
		m.placa("detalhe", Vector3(x, 6.25, -F), N_FRENTE, Vector2(1.2, 0.7), SOBRANCELHA)
	m.placa("pele", Vector3(4.5, 3.6, -F), N_FRENTE, Vector2(1.0, 1.2), _tom(0.9))
	if expressao == "feliz":
		## Boca aberta da expressão "animado": interior escuro e dentes.
		m.placa("detalhe", Vector3(4.5, 2.3, -F), N_FRENTE, Vector2(3.2, 1.4), BOCA_ABERTA)
		m.placa("detalhe", Vector3(4.5, 2.8, -F * 2.0), N_FRENTE, Vector2(2.6, 0.4), DENTES)
		for x: float in [2.5, 6.5]:
			m.placa("detalhe", Vector3(x, 2.9, -F), N_FRENTE, Vector2(0.7, 0.6), BOCA)
	else:
		## Sorriso confiante, os dois cantos erguidos.
		m.placa("detalhe", Vector3(4.5, 2.4, -F), N_FRENTE, Vector2(2.8, 0.55), BOCA)
		for x: float in [2.9, 6.1]:
			m.placa("detalhe", Vector3(x, 2.8, -F), N_FRENTE, Vector2(0.6, 0.5), BOCA)


static func _cabelo(m: MontadorVoxel) -> void:
	## Calota: laterais, nuca e topo cobrindo a cabeça inteira.
	for ix: int in [-1, 9]:
		m.encher(_c(ix, 3, 1), _c(1, 6, 8), "cabelo", _tom(0.8))
	m.encher(_c(-1, 2, 9), _c(11, 7, 1), "cabelo", _tom(0.75))
	m.encher(_c(-1, 9, -1), _c(11, 1, 11), "cabelo", _tom(0.85))
	for canto: Vector2i in [Vector2i(-1, -1), Vector2i(9, -1), Vector2i(-1, 9), Vector2i(9, 9)]:
		m.esvaziar(_c(canto.x, 9, canto.y), _c(1, 1, 1))
	## Segunda camada, mais escura e irregular, nas laterais e na nuca.
	for ix: int in [-2, 10]:
		m.encher(_c(ix, 4, 2), _c(1, 4, 6), "cabelo", _tom(0.68))
		for iz: int in [3, 5, 7]:
			m.esvaziar(_c(ix, 4, iz), _c(1, 1, 1))
	m.encher(_c(0, 3, 10), _c(9, 5, 1), "cabelo", _tom(0.65))
	for ix: int in [1, 4, 7]:
		m.esvaziar(_c(ix, 3, 10), _c(1, 1, 1))
	## Tufos espetados acima do topo e nas pontas.
	for tufo: Array in TUFOS:
		m.encher(tufo[0], _c(1, 1, 1), "cabelo", _tom(tufo[1]))
	## Franja irregular sobre a testa, com mechas claras.
	m.encher(_c(0, 6, -1), _c(9, 2, 1), "cabelo", _tom(0.9))
	for ix: int in [1, 3, 6]:
		m.esvaziar(_c(ix, 6, -1), _c(1, 1, 1))
	for ix: int in [0, 4, 8]:
		m.pintar(_c(ix, 7, -1), _c(1, 1, 1), _tom(1.0))


static func _oculos(m: MontadorVoxel) -> void:
	## Óculos de aventura no alto da cabeça, entre os tufos: tira escura dando
	## a volta na calota (linha 9), cabelo por baixo (linha 8 na frente) e duas
	## armações 5 × 2 com lente 3 × 2 nas linhas 10–11, 1 u à frente da
	## testa, ponte no meio e o aro fino de cima e de baixo em placas.
	m.encher(_c(0, 8, -1), _c(9, 1, 1), "cabelo", _tom(0.85))
	m.encher(_c(-1, 9, -1), _c(11, 1, 1), "detalhe", TIRA)
	m.encher(_c(-1, 9, 9), _c(11, 1, 1), "detalhe", TIRA)
	for ix: int in [-1, 9]:
		m.encher(_c(ix, 9, 0), _c(1, 1, 9), "detalhe", TIRA)
	for x0: int in [-1, 5]:
		m.encher(_c(x0, 10, -2), _c(5, 2, 2), "detalhe", ARMACAO)
		m.encher(_c(x0 + 1, 10, -2), _c(3, 2, 2), "lente", LENTE)
		m.pintar(_c(x0 + 1, 11, -2), _c(1, 1, 2), LENTE_BRILHO)
		var meio: float = float(x0) + 2.5
		m.placa(
			"detalhe", Vector3(meio, 11.8, -2.0 - F), N_FRENTE, Vector2(5.0, 0.4), ARMACAO_CLARA
		)
		m.placa(
			"detalhe", Vector3(meio, 10.2, -2.0 - F), N_FRENTE, Vector2(5.0, 0.4), ARMACAO_ESCURA
		)
	m.encher(_c(4, 10, -2), _c(1, 2, 2), "detalhe", ARMACAO_ESCURA)


static func tronco() -> MontadorVoxel:
	var m := _novo()
	## Camiseta cinza (tintada) por baixo de tudo.
	m.encher(_c(0, 0, 0), _c(10, 14, 6), "camisa", _tom(0.95))
	m.pintar(_c(0, 0, 5), _c(10, 14, 1), _tom(0.85))
	m.pintar(_c(4, 13, 0), _c(2, 1, 1), _tom(0.8))
	_jaqueta(m)
	_alca_e_cinto(m)
	_mochila(m)
	return m


static func _jaqueta(m: MontadorVoxel) -> void:
	## Laterais e costas azuis, painéis frontais 1 u à frente deixando a
	## camiseta aparecer no meio; destaque claro, sombra e barra branca.
	for ix: int in [0, 9]:
		m.encher(_c(ix, 2, 0), _c(1, 12, 6), "detalhe", JAQUETA)
	m.encher(_c(0, 2, 5), _c(10, 12, 1), "detalhe", JAQUETA)
	m.encher(_c(0, 2, -1), _c(3, 12, 1), "detalhe", JAQUETA)
	m.encher(_c(7, 2, -1), _c(3, 12, 1), "detalhe", JAQUETA)
	m.pintar(_c(1, 4, -1), _c(1, 9, 1), JAQUETA_CLARA)
	m.pintar(_c(8, 4, -1), _c(1, 9, 1), JAQUETA_CLARA)
	m.pintar(_c(2, 3, -1), _c(1, 11, 1), JAQUETA_ESCURA)
	m.pintar(_c(7, 3, -1), _c(1, 11, 1), JAQUETA_ESCURA)
	m.pintar(_c(0, 2, -1), _c(3, 1, 1), BARRA_BRANCA)
	m.pintar(_c(7, 2, -1), _c(3, 1, 1), BARRA_BRANCA)
	m.pintar(_c(0, 2, 0), _c(1, 1, 6), BARRA_BRANCA)
	m.pintar(_c(9, 2, 0), _c(1, 1, 6), BARRA_BRANCA)
	m.pintar(_c(0, 2, 5), _c(10, 1, 1), BARRA_BRANCA)
	## Capuz branco-cinza dobrado nas costas, com a gola erguida atrás do pescoço.
	m.encher(_c(0, 12, 6), _c(10, 2, 3), "detalhe", CAPUZ)
	m.pintar(_c(1, 12, 6), _c(8, 1, 2), CAPUZ_SOMBRA)
	m.encher(_c(0, 14, 8), _c(10, 2, 1), "detalhe", CAPUZ)
	m.pintar(_c(1, 14, 8), _c(8, 1, 1), CAPUZ_SOMBRA)
	## Cordões amarelos pendentes na frente, com os nós na ponta.
	for x: float in [2.6, 7.4]:
		m.placa("detalhe", Vector3(x, 10.0, -1.0 - F), N_FRENTE, Vector2(0.5, 4.0), CORDAO)
		m.placa("detalhe", Vector3(x, 7.7, -1.0 - F), N_FRENTE, Vector2(0.8, 0.5), CORDAO)


static func _alca_e_cinto(m: MontadorVoxel) -> void:
	## Alça de couro do ombro direito (+X) ao quadril esquerdo (-X), 2 u de
	## largura, à frente dos painéis; fivela dourada onde cruza o peito.
	for iy in range(2, 14):
		var centro: int = int(round(1.0 + float(iy - 2) * 7.0 / 11.0))
		for ix: int in [centro - 1, centro]:
			var iz: int = -2 if (ix <= 2 or ix >= 7) else -1
			m.encher(_c(ix, iy, iz), _c(1, 1, 1), "detalhe", ALCA_COURO)
		m.pintar(_c(centro - 1, iy, -2), _c(1, 1, 1), ALCA_ESCURA)
		m.pintar(_c(centro - 1, iy, -1), _c(1, 1, 1), ALCA_ESCURA)
	m.encher(_c(4, 7, -2), _c(2, 2, 1), "metal", OURO)
	## Cinto escuro com fivela preta.
	m.encher(_c(0, 0, 0), _c(10, 2, 6), "detalhe", CINTO)
	m.encher(_c(1, 0, -1), _c(8, 2, 1), "detalhe", CINTO)
	m.encher(_c(4, 0, -2), _c(2, 2, 1), "metal", FIVELA_PRETA)


static func _mochila(m: MontadorVoxel) -> void:
	## Mochila amarela: corpo, tampa mais larga com lábio, bolso frontal,
	## bolsos laterais, presilhas de couro com fecho e o símbolo na tampa.
	m.encher(_c(1, 2, 7), _c(8, 8, 4), "detalhe", MOCHILA)
	m.pintar(_c(1, 2, 7), _c(8, 3, 4), MOCHILA_SOMBRA)
	m.pintar(_c(1, 2, 10), _c(1, 8, 1), MOCHILA_SOMBRA)
	m.pintar(_c(8, 2, 10), _c(1, 8, 1), MOCHILA_SOMBRA)
	m.encher(_c(0, 9, 7), _c(10, 3, 4), "detalhe", MOCHILA_TAMPA)
	m.encher(_c(1, 7, 11), _c(8, 2, 1), "detalhe", MOCHILA_TAMPA)
	m.pintar(_c(1, 7, 11), _c(8, 1, 1), MOCHILA_SOMBRA)
	m.encher(_c(2, 2, 11), _c(6, 3, 1), "detalhe", MOCHILA)
	m.pintar(_c(2, 4, 11), _c(6, 1, 1), MOCHILA_TAMPA)
	m.encher(_c(0, 3, 8), _c(1, 4, 2), "detalhe", MOCHILA_SOMBRA)
	m.encher(_c(9, 3, 8), _c(1, 4, 2), "detalhe", MOCHILA_SOMBRA)
	for ix: int in [3, 6]:
		m.encher(_c(ix, 6, 11), _c(1, 1, 1), "detalhe", ALCA_ESCURA)
		m.encher(_c(ix, 5, 11), _c(1, 1, 1), "metal", PRATA)
	m.pintar(_c(3, 11, 10), _c(3, 1, 1), POKE_VERMELHO)
	m.pintar(_c(3, 10, 10), _c(1, 1, 1), POKE_PRETO)
	m.pintar(_c(4, 10, 10), _c(1, 1, 1), POKE_BRANCO)
	m.pintar(_c(5, 10, 10), _c(1, 1, 1), POKE_PRETO)
	m.pintar(_c(3, 9, 10), _c(3, 1, 1), POKE_BRANCO)


static func braco(esquerdo: bool) -> MontadorVoxel:
	var m := _novo()
	## Manga curta azul 5 × 5 × 6 puxada 1 u pro tronco, ombro chanfrado,
	## punho claro e sombra atrás; remendo amarelo no ombro esquerdo.
	var x0: int = 0 if esquerdo else -1
	m.encher(_c(x0, -3, -1), _c(5, 5, 6), "detalhe", JAQUETA)
	for canto: Vector2i in [
		Vector2i(x0, -1), Vector2i(x0 + 4, -1), Vector2i(x0, 4), Vector2i(x0 + 4, 4)
	]:
		m.esvaziar(_c(canto.x, 1, canto.y), _c(1, 1, 1))
	m.pintar(_c(x0, -3, -1), _c(5, 1, 6), JAQUETA_CLARA)
	m.pintar(_c(x0, -2, 4), _c(5, 3, 1), JAQUETA_ESCURA)
	var normal_fora := Vector3i(-1 if esquerdo else 1, 0, 0)
	var x_fora: float = (0.0 - F) if esquerdo else (4.0 + F)
	if esquerdo:
		m.placa("detalhe", Vector3(x_fora, -0.5, 1.5), normal_fora, Vector2(1.2, 1.6), REMENDO)
	## Antebraço de pele, munhequeira escura e luva preta sem dedos com a
	## placa cinza nos nós dos dedos e as pontas dos dedos de fora.
	m.encher(_c(0, -10, 0), _c(4, 7, 4), "pele", _tom(0.96))
	m.encher(_c(0, -11, 0), _c(4, 1, 4), "detalhe", MUNHEQUEIRA)
	m.encher(_c(0, -14, 0), _c(4, 3, 4), "detalhe", LUVA)
	m.placa("detalhe", Vector3(x_fora, -12.8, 2.0), normal_fora, Vector2(2.0, 1.2), LUVA_PLACA)
	m.encher(_c(0, -14, 0), _c(4, 1, 4), "pele", _tom(0.9))
	var dentro: int = 3 if esquerdo else 0
	m.encher(_c(dentro, -13, -1), _c(1, 1, 1), "detalhe", LUVA)
	return m


static func perna(esquerda: bool) -> MontadorVoxel:
	var m := _novo()
	## Bermuda cargo (tintada) até o joelho: frente clara, costas e costura
	## de dentro escuras, cós, barra mais larga e bolso lateral saliente.
	m.encher(_c(0, -8, 0), _c(5, 9, 5), "calca", _tom(0.9))
	m.pintar(_c(0, -8, 0), _c(5, 9, 1), _tom(0.96))
	m.pintar(_c(0, -8, 4), _c(5, 9, 1), _tom(0.8))
	var dentro: int = 4 if esquerda else 0
	var fora_ext: int = -1 if esquerda else 5
	m.pintar(_c(dentro, -8, 0), _c(1, 9, 5), _tom(0.72))
	m.pintar(_c(0, 0, 0), _c(5, 1, 1), _tom(0.86))
	m.encher(_c(0, -8, -1), _c(5, 1, 1), "calca", _tom(0.85))
	m.encher(_c(fora_ext, -8, 0), _c(1, 1, 5), "calca", _tom(0.84))
	m.encher(_c(fora_ext, -7, 1), _c(1, 4, 3), "calca", _tom(0.95))
	m.pintar(_c(fora_ext, -4, 1), _c(1, 1, 3), _tom(0.6))
	m.pintar(_c(fora_ext, -7, 1), _c(1, 1, 3), _tom(0.75))
	## Perna de fora, em pele, do joelho ao tênis.
	m.encher(_c(0, -13, 0), _c(5, 5, 5), "pele", _tom(0.95))
	m.pintar(_c(0, -9, 0), _c(5, 1, 1), _tom(1.0))
	## Tênis azul de cano médio: solado branco, biqueira branca, gola cinza,
	## língua e calcanhar escuros, detalhe amarelo na lateral e cadarços.
	m.encher(_c(0, -16, -1), _c(5, 1, 7), "borracha", SOLA)
	m.encher(_c(0, -15, -1), _c(5, 2, 6), "detalhe", TENIS)
	m.pintar(_c(0, -15, -1), _c(5, 1, 1), BIQUEIRA)
	m.pintar(_c(0, -14, 0), _c(5, 1, 5), GOLA_TENIS)
	m.pintar(_c(1, -14, -1), _c(3, 1, 1), TENIS_ESCURO)
	m.pintar(_c(0, -15, 4), _c(5, 1, 1), TENIS_ESCURO)
	var normal_fora := Vector3i(-1 if esquerda else 1, 0, 0)
	var x_fora: float = (0.0 - F) if esquerda else (5.0 + F)
	m.placa("detalhe", Vector3(x_fora, -14.6, 2.0), normal_fora, Vector2(1.6, 0.6), DETALHE_AMARELO)
	m.placa("detalhe", Vector3(2.5, -14.4, -1.0 - F), N_FRENTE, Vector2(2.2, 0.35), CADARCO)
	m.placa("detalhe", Vector3(2.5, -14.85, -1.0 - F), N_FRENTE, Vector2(2.2, 0.35), CADARCO)
	return m


static func _novo() -> MontadorVoxel:
	var m := MontadorVoxel.new()
	m.ruido = RUIDO
	return m


static func _c(x: int, y: int, z: int) -> Vector3i:
	return Vector3i(x, y, z)


static func _tom(v: float) -> Color:
	return Color(v, v, v, 1.0)
