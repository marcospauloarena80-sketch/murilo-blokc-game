class_name MuriloPecas
extends RefCounted
## A "arte" do Murilo (ADR-056): preenche a grade de voxels de cada peça do
## corpo seguindo a capa (assets/ui/menu_inicial.jpg) e a prancha de quatro
## vistas (docs/qa/avatar/ANALISE_VISUAL.md). Células de 0,05 m; a frente é
## -Z (iz baixo) e o lado esquerdo do personagem é -X (ix baixo). Cada peça
## nasce com o pivô na origem e DESLOCAMENTO a centra: cabeça com a base no
## pivô, tronco com a base no pivô, braço e perna pendurados no pivô.
##
## Materiais tintados pelo criador (pele, cabelo, camisa, calca) recebem só um
## fator de tom (cinza <= 1) e o material multiplica pela cor escolhida; os
## demais (detalhe, metal, borracha, olhos) levam a cor real.

const DESLOCAMENTO: Dictionary = {
	"cabeca": Vector3(-4.5, 0.0, -4.5),
	"tronco": Vector3(-5.0, 0.0, -3.0),
	"braco": Vector3(-2.0, 0.0, -2.0),
	"perna": Vector3(-2.5, 0.0, -2.5),
}
## Amplitude do ruído de tom por material (MontadorVoxel.ruido).
const RUIDO: Dictionary = {
	"pele": 0.02,
	"cabelo": 0.07,
	"camisa": 0.035,
	"calca": 0.06,
	"detalhe": 0.04,
	"metal": 0.0,
	"olhos": 0.0,
	"borracha": 0.02,
}
const N_FRENTE := Vector3i(0, 0, -1)
const N_CIMA := Vector3i(0, 1, 0)
const F: float = 0.06  ## folga das placas (MontadorVoxel.FOLGA_PLACA)

## Paleta fixa (lida da capa; a prancha completa o que a capa não mostra).
const BONE := Color("#c8282a")
const BONE_CLARO := Color("#dc3b3c")
const BONE_ESCURO := Color("#8e1b1d")
const BONE_COSTURA := Color("#a92022")
const BONE_PAINEL := Color("#f1ebe4")
const SIMBOLO := Color("#c8282a")
const COLETE := Color("#d0402f")
const COLETE_CLARO := Color("#e25542")
const COLETE_ESCURO := Color("#8f261c")
const ALCA := Color("#4a6630")
const ALCA_ESCURA := Color("#33471f")
const MOCHILA := Color("#6e7b2f")
const MOCHILA_CLARO := Color("#89963c")
const MOCHILA_ESCURO := Color("#4f5a22")
const CINTO := Color("#3a2a1e")
const CINTO_ESCURO := Color("#2a1c13")
const OURO := Color("#d9a93a")
const OURO_CLARO := Color("#f0c65a")
const PRATA := Color("#b9bcc2")
const LUVA := Color("#262626")
const LUVA_CLARA := Color("#3d3d3d")
const LUVA_ESCURA := Color("#141414")
const TENIS := Color("#c62f2f")
const TENIS_ESCURO := Color("#8d1f1f")
const SOLA := Color("#efe9e2")
const BIQUEIRA := Color("#efe9e2")
const LINGUA := Color("#2b2b2b")
const CADARCO := Color("#d7d7d7")
const OLHO_BRANCO := Color("#f6f6f6")
const PUPILA := Color("#1a1512")
const BRILHO := Color("#ffffff")
const SOBRANCELHA := Color("#2a1810")
const BOCA := Color("#7a2d2d")
const BOCA_CLARA := Color("#f4eee6")
const BOCHECHA := Color(1.0, 0.92, 0.9)
const POKE_VERMELHO := Color("#d8302d")
const POKE_BRANCO := Color("#f4f4f4")
const POKE_PRETO := Color("#1c1c1c")


static func cabeca(expressao: String) -> MontadorVoxel:
	var m := _novo()
	## Pele 9 × 9 × 9 com testa clara, queixo escuro e bochechas rosadas.
	m.encher(_c(0, 0, 0), _c(9, 9, 9), "pele", _tom(0.97))
	m.pintar(_c(0, 0, 0), _c(9, 1, 9), _tom(0.9))
	m.pintar(_c(0, 7, 0), _c(9, 2, 9), _tom(1.0))
	m.pintar(_c(0, 2, 0), _c(2, 2, 1), BOCHECHA)
	m.pintar(_c(7, 2, 0), _c(2, 2, 1), BOCHECHA)
	## Orelhas de 1 u sob o cabelo.
	m.encher(_c(-1, 3, 3), _c(1, 2, 2), "pele", _tom(0.92))
	m.encher(_c(9, 3, 3), _c(1, 2, 2), "pele", _tom(0.92))
	_rosto(m, expressao)
	_cabelo(m)
	_bone(m)
	return m


static func _rosto(m: MontadorVoxel, expressao: String) -> void:
	## Olhos 2 × 2: branco do lado de fora, pupila do lado de dentro, brilho.
	m.encher(_c(1, 4, 0), _c(1, 2, 1), "olhos", OLHO_BRANCO)
	m.encher(_c(2, 4, 0), _c(1, 2, 1), "olhos", PUPILA)
	m.encher(_c(6, 4, 0), _c(1, 2, 1), "olhos", PUPILA)
	m.encher(_c(7, 4, 0), _c(1, 2, 1), "olhos", OLHO_BRANCO)
	m.placa("olhos", Vector3(2.3, 5.55, -F), N_FRENTE, Vector2(0.5, 0.5), BRILHO)
	m.placa("olhos", Vector3(6.7, 5.55, -F), N_FRENTE, Vector2(0.5, 0.5), BRILHO)
	## Sobrancelhas grossas, a ponta de dentro mais baixa (olhar confiante).
	for x: float in [1.7, 7.3]:
		m.placa("detalhe", Vector3(x, 6.55, -F), N_FRENTE, Vector2(1.4, 0.7), SOBRANCELHA)
	for x: float in [2.9, 6.1]:
		m.placa("detalhe", Vector3(x, 6.2, -F), N_FRENTE, Vector2(1.2, 0.7), SOBRANCELHA)
	## Nariz: só sombra, como na capa.
	m.placa("pele", Vector3(4.5, 3.6, -F), N_FRENTE, Vector2(1.0, 1.2), _tom(0.9))
	if expressao == "feliz":
		m.placa("detalhe", Vector3(4.5, 2.3, -F), N_FRENTE, Vector2(4.4, 0.9), BOCA)
		m.placa("detalhe", Vector3(4.5, 2.5, -F * 2.0), N_FRENTE, Vector2(3.0, 0.35), BOCA_CLARA)
		for x: float in [2.1, 6.9]:
			m.placa("detalhe", Vector3(x, 2.9, -F), N_FRENTE, Vector2(0.7, 0.6), BOCA)
	else:
		## Sorriso pequeno com o canto esquerdo do personagem (-X) erguido.
		m.placa("detalhe", Vector3(4.6, 2.4, -F), N_FRENTE, Vector2(2.6, 0.55), BOCA)
		m.placa("detalhe", Vector3(3.0, 2.85, -F), N_FRENTE, Vector2(0.7, 0.55), BOCA)


static func _cabelo(m: MontadorVoxel) -> void:
	## Laterais (1 u pra fora), linhas 4–7, ponta irregular e mechas claras.
	for ix: int in [-1, 9]:
		m.encher(_c(ix, 4, 1), _c(1, 4, 8), "cabelo", _tom(0.8))
		for iz: int in [2, 5, 7]:
			m.esvaziar(_c(ix, 4, iz), _c(1, 1, 1))
		m.pintar(_c(ix, 5, 3), _c(1, 3, 1), _tom(1.0))
		m.pintar(_c(ix, 6, 6), _c(1, 2, 1), _tom(0.95))
	## Nuca em duas camadas: a de fora mais escura e mais curta.
	m.encher(_c(-1, 3, 9), _c(11, 5, 1), "cabelo", _tom(0.75))
	for ix: int in [0, 3, 6, 9]:
		m.esvaziar(_c(ix, 3, 9), _c(1, 1, 1))
	m.encher(_c(1, 4, 10), _c(7, 4, 1), "cabelo", _tom(0.65))
	m.pintar(_c(2, 5, 9), _c(1, 3, 1), _tom(1.0))
	m.pintar(_c(6, 4, 9), _c(1, 3, 1), _tom(0.95))
	m.pintar(_c(4, 6, 10), _c(1, 2, 1), _tom(0.85))
	## Franja: linha 7 inteira, linha 6 só nas pontas e numa mecha central.
	m.encher(_c(0, 7, -1), _c(9, 1, 1), "cabelo", _tom(0.85))
	for ix: int in [0, 4, 8]:
		m.encher(_c(ix, 6, -1), _c(1, 1, 1), "cabelo", _tom(0.8))
	m.pintar(_c(2, 7, -1), _c(1, 1, 1), _tom(1.0))
	m.pintar(_c(6, 7, -1), _c(1, 1, 1), _tom(1.0))


static func _bone(m: MontadorVoxel) -> void:
	## Faixa escura na linha 8 em volta da cabeça, copa nas linhas 9–11.
	m.encher(_c(-1, 8, -1), _c(11, 1, 11), "detalhe", BONE_ESCURO)
	m.encher(_c(-1, 9, -1), _c(11, 3, 11), "detalhe", BONE)
	m.pintar(_c(-1, 11, -1), _c(11, 1, 11), BONE_CLARO)
	for canto: Vector2i in [Vector2i(-1, -1), Vector2i(9, -1), Vector2i(-1, 9), Vector2i(9, 9)]:
		m.esvaziar(_c(canto.x, 10, canto.y), _c(1, 2, 1))
	## Painel frontal branco com o símbolo (contorno vermelho em placas).
	m.pintar(_c(2, 9, -1), _c(5, 3, 1), BONE_PAINEL)
	m.placa("detalhe", Vector3(4.5, 11.2, -1.0 - F), N_FRENTE, Vector2(3.0, 0.4), SIMBOLO)
	m.placa("detalhe", Vector3(4.5, 9.8, -1.0 - F), N_FRENTE, Vector2(3.0, 0.4), SIMBOLO)
	m.placa("detalhe", Vector3(3.2, 10.5, -1.0 - F), N_FRENTE, Vector2(0.4, 1.8), SIMBOLO)
	m.placa("detalhe", Vector3(5.8, 10.5, -1.0 - F), N_FRENTE, Vector2(0.4, 1.8), SIMBOLO)
	## Costuras dos painéis: atrás e nas laterais.
	m.pintar(_c(4, 9, 9), _c(1, 3, 1), BONE_COSTURA)
	m.pintar(_c(-1, 9, 4), _c(1, 3, 1), BONE_COSTURA)
	m.pintar(_c(9, 9, 4), _c(1, 3, 1), BONE_COSTURA)
	## Aba: 4 u à frente (fica dentro do bloco), cantos da ponta cortados.
	m.encher(_c(-1, 8, -5), _c(11, 1, 4), "detalhe", BONE)
	m.pintar(_c(-1, 8, -5), _c(11, 1, 1), BONE_CLARO)
	m.esvaziar(_c(-1, 8, -5), _c(1, 1, 2))
	m.esvaziar(_c(9, 8, -5), _c(1, 1, 2))


static func tronco() -> MontadorVoxel:
	var m := _novo()
	## Camisa 10 × 14 × 6, mais escura atrás e nos lados, com dobras e gola.
	m.encher(_c(0, 0, 0), _c(10, 14, 6), "camisa", _tom(0.97))
	m.pintar(_c(0, 0, 5), _c(10, 14, 1), _tom(0.88))
	m.pintar(_c(4, 6, 0), _c(1, 1, 1), _tom(0.93))
	m.pintar(_c(5, 9, 0), _c(1, 1, 1), _tom(0.93))
	m.pintar(_c(4, 13, 0), _c(2, 1, 1), _tom(0.85))
	_colete(m)
	_cinto(m)
	_mochila(m)
	return m


static func _colete(m: MontadorVoxel) -> void:
	## Lados inteiros, painéis da frente 1 u à frente, costas 1 u atrás.
	for ix: int in [0, 9]:
		m.encher(_c(ix, 2, 0), _c(1, 12, 6), "detalhe", COLETE)
		m.pintar(_c(ix, 2, 0), _c(1, 1, 6), COLETE_ESCURO)
	m.encher(_c(0, 2, -1), _c(2, 12, 1), "detalhe", COLETE)
	m.encher(_c(8, 2, -1), _c(2, 12, 1), "detalhe", COLETE)
	m.encher(_c(0, 2, 6), _c(10, 12, 1), "detalhe", COLETE)
	m.pintar(_c(0, 5, -1), _c(1, 7, 1), COLETE_CLARO)
	m.pintar(_c(9, 5, -1), _c(1, 7, 1), COLETE_CLARO)
	m.pintar(_c(0, 2, -1), _c(2, 1, 1), COLETE_ESCURO)
	m.pintar(_c(8, 2, -1), _c(2, 1, 1), COLETE_ESCURO)
	m.pintar(_c(0, 2, 6), _c(10, 1, 1), COLETE_ESCURO)
	## Gola vermelha em volta do pescoço, aberta no meio (a camisa aparece).
	m.encher(_c(2, 13, -1), _c(2, 1, 1), "detalhe", COLETE)
	m.encher(_c(6, 13, -1), _c(2, 1, 1), "detalhe", COLETE)
	## Alças da mochila descendo pelo peito, do lado de dentro do colete.
	for ix: int in [2, 7]:
		m.encher(_c(ix, 2, -1), _c(1, 11, 1), "detalhe", ALCA)
	m.pintar(_c(2, 6, -1), _c(1, 1, 1), ALCA_ESCURA)
	m.pintar(_c(7, 9, -1), _c(1, 1, 1), ALCA_ESCURA)


static func _cinto(m: MontadorVoxel) -> void:
	m.encher(_c(0, 0, 0), _c(10, 2, 6), "detalhe", CINTO)
	m.encher(_c(1, 0, -1), _c(8, 2, 1), "detalhe", CINTO)
	m.encher(_c(4, 0, -2), _c(2, 2, 1), "metal", OURO)
	m.pintar(_c(4, 1, -2), _c(2, 1, 1), OURO_CLARO)


static func _mochila(m: MontadorVoxel) -> void:
	## Corpo 8 × 8 × 4 atrás do colete, tampa mais larga com lábio pendente,
	## bolso frontal, duas presilhas com fecho de metal e o símbolo na tampa.
	m.encher(_c(1, 3, 7), _c(8, 8, 4), "detalhe", MOCHILA)
	m.pintar(_c(1, 3, 10), _c(1, 7, 1), MOCHILA_ESCURO)
	m.pintar(_c(8, 3, 10), _c(1, 7, 1), MOCHILA_ESCURO)
	m.encher(_c(0, 10, 7), _c(10, 3, 4), "detalhe", MOCHILA_CLARO)
	m.encher(_c(1, 8, 11), _c(8, 2, 1), "detalhe", MOCHILA_CLARO)
	m.pintar(_c(1, 8, 11), _c(8, 1, 1), MOCHILA_ESCURO)
	m.encher(_c(2, 3, 11), _c(6, 3, 1), "detalhe", MOCHILA)
	m.pintar(_c(2, 5, 11), _c(6, 1, 1), MOCHILA_CLARO)
	for ix: int in [3, 6]:
		m.encher(_c(ix, 7, 11), _c(1, 1, 1), "detalhe", CINTO_ESCURO)
		m.encher(_c(ix, 6, 11), _c(1, 1, 1), "metal", PRATA)
	m.pintar(_c(3, 12, 10), _c(3, 1, 1), POKE_VERMELHO)
	m.pintar(_c(3, 11, 10), _c(1, 1, 1), POKE_PRETO)
	m.pintar(_c(4, 11, 10), _c(1, 1, 1), POKE_BRANCO)
	m.pintar(_c(5, 11, 10), _c(1, 1, 1), POKE_PRETO)
	m.pintar(_c(3, 10, 10), _c(3, 1, 1), POKE_BRANCO)


static func braco(esquerdo: bool) -> MontadorVoxel:
	var m := _novo()
	## Manga 5 × 6 × 6 puxada 1 u pro lado do tronco (entra nele, sem vão
	## quando o braço balança), cantos de cima chanfrados, bainha escura.
	var x0: int = 0 if esquerdo else -1
	m.encher(_c(x0, -4, -1), _c(5, 6, 6), "camisa", _tom(0.97))
	for canto: Vector2i in [
		Vector2i(x0, -1), Vector2i(x0 + 4, -1), Vector2i(x0, 4), Vector2i(x0 + 4, 4)
	]:
		m.esvaziar(_c(canto.x, 1, canto.y), _c(1, 1, 1))
	m.pintar(_c(x0, -4, -1), _c(5, 1, 6), _tom(0.88))
	m.pintar(_c(x0, -3, 4), _c(5, 4, 1), _tom(0.9))
	## Antebraço em pele com o cotovelo marcado atrás.
	m.encher(_c(0, -10, 0), _c(4, 6, 4), "pele", _tom(0.96))
	m.pintar(_c(0, -7, 3), _c(4, 1, 1), _tom(0.9))
	## Luva preta sem dedos: punho escuro, nós dos dedos claros no lado de
	## fora, pontas dos dedos em pele e polegar à frente, do lado de dentro.
	m.encher(_c(0, -14, 0), _c(4, 4, 4), "detalhe", LUVA)
	m.pintar(_c(0, -11, 0), _c(4, 1, 4), LUVA_ESCURA)
	var fora: int = 0 if esquerdo else 3
	var normal_fora := Vector3i(-1 if esquerdo else 1, 0, 0)
	var x_fora: float = 0.0 if esquerdo else 4.0
	m.pintar(_c(fora, -12, 0), _c(1, 1, 4), LUVA_CLARA)
	m.encher(_c(0, -14, 0), _c(4, 1, 4), "pele", _tom(0.9))
	for z: float in [1.0, 2.0, 3.0]:
		var centro := Vector3(x_fora + (-F if esquerdo else F), -12.5, z)
		m.placa("detalhe", centro, normal_fora, Vector2(0.3, 1.0), LUVA_ESCURA)
	var dentro: int = 3 if esquerdo else 0
	m.encher(_c(dentro, -13, -1), _c(1, 2, 1), "detalhe", LUVA)
	return m


static func perna(esquerda: bool) -> MontadorVoxel:
	var m := _novo()
	## Jeans 5 × 14 × 5: frente clara, costas e costura de dentro escuras,
	## cós e bolso marcados, joelho claro, dobra e barra mais larga.
	m.encher(_c(0, -13, 0), _c(5, 14, 5), "calca", _tom(0.9))
	m.pintar(_c(0, -13, 0), _c(5, 14, 1), _tom(0.96))
	m.pintar(_c(0, -13, 4), _c(5, 14, 1), _tom(0.8))
	var dentro: int = 4 if esquerda else 0
	var fora: int = 0 if esquerda else 4
	m.pintar(_c(dentro, -13, 0), _c(1, 14, 5), _tom(0.72))
	m.pintar(_c(fora, -12, 2), _c(1, 12, 1), _tom(0.78))
	m.pintar(_c(0, -1, 0), _c(5, 2, 1), _tom(0.86))
	m.pintar(_c(0, -8, 0), _c(5, 2, 1), _tom(1.0))
	m.pintar(_c(0, -9, 0), _c(5, 1, 1), _tom(0.85))
	m.encher(_c(0, -13, -1), _c(5, 2, 1), "calca", _tom(0.88))
	var fora_ext: int = -1 if esquerda else 5
	m.encher(_c(fora_ext, -13, 0), _c(1, 2, 5), "calca", _tom(0.84))
	## Tênis: solado branco que avança 1 u à frente e atrás, cabedal vermelho,
	## biqueira branca, língua escura, calcanhar escuro e dois cadarços claros.
	m.encher(_c(0, -16, -1), _c(5, 1, 7), "borracha", SOLA)
	m.encher(_c(0, -15, -1), _c(5, 2, 6), "detalhe", TENIS)
	m.pintar(_c(0, -15, -1), _c(5, 1, 1), BIQUEIRA)
	m.pintar(_c(1, -14, -1), _c(3, 1, 1), LINGUA)
	m.pintar(_c(0, -14, 4), _c(5, 1, 1), TENIS_ESCURO)
	m.placa("detalhe", Vector3(2.5, -13.4, -1.0 - F), N_FRENTE, Vector2(2.2, 0.35), CADARCO)
	m.placa("detalhe", Vector3(2.5, -13.85, -1.0 - F), N_FRENTE, Vector2(2.2, 0.35), CADARCO)
	return m


static func _novo() -> MontadorVoxel:
	var m := MontadorVoxel.new()
	m.ruido = RUIDO
	return m


static func _c(x: int, y: int, z: int) -> Vector3i:
	return Vector3i(x, y, z)


static func _tom(v: float) -> Color:
	return Color(v, v, v, 1.0)
