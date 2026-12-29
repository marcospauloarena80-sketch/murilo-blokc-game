class_name AcessoriosPecas
extends RefCounted
## Peças do Guarda-roupa (D16, W15) como camadas voxel por cima das grades do
## CorpoMurilo (MuriloPecas, ADR-056). Mesma grade e mesmas coordenadas da peça
## do corpo (célula de 0,05 m, frente -Z, esquerda do personagem -X, origem de
## cada parte como em MuriloPecas): a camada enche e pinta células POR CIMA
## das do corpo e o corpo-base não muda — sem peças vestidas nada daqui roda.
## Para cobrir de vez o que o corpo já tem (boné, colete, mochila, tênis da
## capa), cada peça envolve a região antiga com 1 u de folga ou repinta as
## mesmas células. Cores vêm de data/roupas/pecas.json ("cores").
##
## Normal e Pedra são desenhados aqui; os outros 16 conjuntos (64 peças) estão
## em RoupasCabeca, RoupasCorpo e RoupasExtremidades, com as silhuetas-base de
## RoupasVoxel. Todas as peças de pecas.json têm geometria; a venda de cada
## conjunto na loja continua decidida por "jogavel" em catalogo_<tipo>.json.

## id da peça -> partes do corpo em que ela desenha.
const PARTES: Dictionary = {
	"bone_treinador": ["cabeca"],
	"colete_treinador": ["tronco"],
	"tenis_corrida": ["perna"],
	"mochila_treinador": ["tronco"],
	"capacete_mineiro": ["cabeca"],
	"oculos_protecao": ["cabeca"],
	"colete_couro": ["tronco"],
	"luvas_couro": ["braco"],
	"mochila_escalada": ["tronco"],
	# Fogo
	"bandana_chamas": ["cabeca"],
	"jaqueta_bombeiro": ["tronco", "braco"],
	"botas_antichama": ["perna"],
	"luvas_termicas": ["braco"],
	# Água
	"chapeu_marinheiro": ["cabeca"],
	"oculos_mergulho": ["cabeca"],
	"colete_salva_vidas": ["tronco"],
	"sandalias_aquaticas": ["perna"],
	# Elétrico
	"viseira_raio": ["cabeca"],
	"jaqueta_eletrica": ["tronco", "braco"],
	"tenis_isolante": ["perna"],
	"mochila_bateria": ["tronco"],
	# Planta
	"chapeu_palha": ["cabeca"],
	"avental_jardineiro": ["tronco"],
	"galochas": ["perna"],
	"luvas_jardim": ["braco"],
	# Gelo
	"gorro_la": ["cabeca"],
	"parka": ["tronco", "braco"],
	"botas_neve": ["perna"],
	"cachecol": ["tronco"],
	# Lutador
	"faixa_cabeca": ["cabeca"],
	"kimono": ["tronco", "braco"],
	"calca_kimono": ["perna"],
	"munhequeiras": ["braco"],
	# Venenoso
	"mascara_gas": ["cabeca"],
	"jaleco_toxico": ["tronco", "braco"],
	"botas_borracha": ["perna"],
	"luvas_borracha": ["braco"],
	# Terra
	"chapeu_explorador": ["cabeca"],
	"bermuda_cargo": ["perna"],
	"botas_trilha": ["perna"],
	"mochila_cantil": ["tronco"],
	# Voador
	"touca_aviador": ["cabeca"],
	"oculos_aviador": ["cabeca"],
	"jaqueta_aviador": ["tronco", "braco"],
	"cachecol_vento": ["tronco"],
	# Psíquico
	"tiara_cristal": ["cabeca"],
	"manto_estrelas": ["tronco"],
	"oculos_redondos": ["cabeca"],
	"amuleto": ["tronco"],
	# Inseto
	"chapeu_safari": ["cabeca"],
	"colete_explorador": ["tronco"],
	"oculos_lupa": ["cabeca"],
	"rede_insetos": ["tronco"],
	# Fantasma
	"capuz_sombrio": ["cabeca"],
	"capa_fantasma": ["tronco"],
	"botas_veludo": ["perna"],
	"lanterna_espiritos": ["tronco"],
	# Dragão
	"elmo_dragao": ["cabeca"],
	"capa_escamas": ["tronco"],
	"botas_escamas": ["perna"],
	"braceletes_garra": ["braco"],
	# Sombrio
	"bone_aba_reta": ["cabeca"],
	"jaqueta_couro_preta": ["tronco", "braco"],
	"oculos_escuros": ["cabeca"],
	"calca_rasgada": ["perna"],
	# Aço
	"capacete_soldador": ["cabeca"],
	"macacao_metal": ["tronco", "braco", "perna"],
	"botas_aco": ["perna"],
	"mochila_ferramentas": ["tronco"],
	# Fada
	"laco_fita": ["cabeca"],
	"casaco_pastel": ["tronco", "braco"],
	"sapatilhas": ["perna"],
	"asas_brilho": ["tronco"],
}
const N_FRENTE := Vector3i(0, 0, -1)
const N_COSTAS := Vector3i(0, 0, 1)
const N_CIMA := Vector3i(0, 1, 0)
const F: float = MuriloPecas.F
const MADEIRA := Color("#8a5a32")
const MADEIRA_ESCURA := Color("#5e3a1e")
const PRATA := Color("#c9ccd2")


static func tem_forma(id: String) -> bool:
	return PARTES.has(id)


## Aplica as peças `ids` (na ordem dada: a última fica por cima) sobre a grade
## `m` da parte do corpo ("cabeca", "tronco", "braco" ou "perna").
static func vestir(m: MontadorVoxel, parte: String, esquerdo: bool, ids: Array[String]) -> void:
	for id: String in ids:
		if not (PARTES.get(id, []) as Array).has(parte):
			continue
		match id:
			"bone_treinador":
				_bone_treinador(m, id)
			"colete_treinador":
				_colete_treinador(m, id)
			"tenis_corrida":
				_tenis_corrida(m, id, esquerdo)
			"mochila_treinador":
				_mochila_treinador(m, id)
			"capacete_mineiro":
				_capacete_mineiro(m, id)
			"oculos_protecao":
				_oculos_protecao(m, id)
			"colete_couro":
				_colete_couro(m, id)
			"luvas_couro":
				_luvas_couro(m, id, esquerdo)
			"mochila_escalada":
				_mochila_escalada(m, id)
			_:
				_vestir_ginasio(m, id, parte, esquerdo)


## Peças dos outros 16 ginásios (RoupasCabeca/RoupasCorpo/RoupasExtremidades).
static func _vestir_ginasio(m: MontadorVoxel, id: String, parte: String, esquerdo: bool) -> void:
	var feito := false
	if parte == "cabeca":
		feito = RoupasCabeca.desenhar(m, id)
	else:
		feito = (
			RoupasCorpo.desenhar(m, id, parte, esquerdo)
			or RoupasExtremidades.desenhar(m, id, parte, esquerdo)
		)
	if not feito:
		push_error("Peça sem geometria em %s: %s" % [parte, id])


# --- Normal -------------------------------------------------------------------


static func _bone_treinador(m: MontadorVoxel, id: String) -> void:
	## Copa branca nas linhas 9–11 com a metade da frente azul, faixa azul
	## escura na 8, painel frontal saltado 1 u (esconde o símbolo da capa) com
	## emblema dourado, aba azul de 5 u e botão no topo.
	var copa := _cor(id, "copa")
	var frente := _cor(id, "frente")
	var aba := _cor(id, "aba")
	var emblema := _cor(id, "emblema")
	m.encher(_c(-1, 8, -1), _c(11, 1, 11), "detalhe", frente.darkened(0.3))
	m.encher(_c(-1, 9, -1), _c(11, 3, 11), "detalhe", copa.darkened(0.04))
	m.pintar(_c(-1, 11, -1), _c(11, 1, 11), copa)
	m.pintar(_c(-1, 9, -1), _c(11, 3, 4), frente)
	m.pintar(_c(-1, 11, -1), _c(11, 1, 4), frente.lightened(0.12))
	for canto: Vector2i in [Vector2i(-1, -1), Vector2i(9, -1), Vector2i(-1, 9), Vector2i(9, 9)]:
		m.esvaziar(_c(canto.x, 10, canto.y), _c(1, 2, 1))
	## Costuras: atrás e nos lados, onde o azul encontra o branco.
	m.pintar(_c(4, 9, 9), _c(1, 3, 1), copa.darkened(0.15))
	m.pintar(_c(-1, 9, 3), _c(1, 3, 1), frente.darkened(0.2))
	m.pintar(_c(9, 9, 3), _c(1, 3, 1), frente.darkened(0.2))
	## Respiros nos lados.
	for x: float in [-1.0 - F, 10.0 + F]:
		var normal := Vector3i(-1 if x < 0.0 else 1, 0, 0)
		m.placa("detalhe", Vector3(x, 10.5, 6.5), normal, Vector2(0.6, 0.6), copa.darkened(0.35))
	## Painel frontal saltado e emblema: bola dourada (octógono de placas) com
	## faixa escura e botão branco.
	m.encher(_c(1, 9, -2), _c(7, 3, 1), "detalhe", frente)
	m.pintar(_c(1, 11, -2), _c(7, 1, 1), frente.lightened(0.12))
	for tamanho: Vector2 in [Vector2(2.4, 1.2), Vector2(1.2, 2.4), Vector2(2.0, 2.0)]:
		m.placa("detalhe", Vector3(4.5, 10.5, -2.0 - F), N_FRENTE, tamanho, emblema)
	m.placa(
		"detalhe",
		Vector3(4.5, 10.5, -2.0 - F * 2.0),
		N_FRENTE,
		Vector2(2.4, 0.25),
		frente.darkened(0.5)
	)
	m.placa("detalhe", Vector3(4.5, 10.5, -2.0 - F * 3.0), N_FRENTE, Vector2(0.7, 0.7), copa)
	## Aba: 5 u à frente, ponta mais clara, cantos cortados.
	m.encher(_c(-1, 8, -6), _c(11, 1, 5), "detalhe", aba)
	m.pintar(_c(-1, 8, -6), _c(11, 1, 1), aba.lightened(0.15))
	m.esvaziar(_c(-1, 8, -6), _c(1, 1, 2))
	m.esvaziar(_c(9, 8, -6), _c(1, 1, 2))
	## Botão no topo e regulador atrás.
	m.encher(_c(4, 12, 4), _c(1, 1, 1), "detalhe", frente)
	m.pintar(_c(3, 8, 9), _c(3, 1, 1), emblema.darkened(0.2))


static func _colete_treinador(m: MontadorVoxel, id: String) -> void:
	## Colete azul-petróleo sobre o da capa: lados, costas e dois painéis de
	## 3 u na frente (abertos no meio), vivo branco com zíper dourado, barra
	## escura, bolsos saltados com lapela e as alças da mochila por cima.
	var base := _cor(id, "base")
	var vivo := _cor(id, "acabamento")
	var bolso := _cor(id, "bolso")
	var ziper := _cor(id, "ziper")
	for ix: int in [0, 9]:
		m.encher(_c(ix, 2, 0), _c(1, 12, 6), "detalhe", base.darkened(0.08))
		m.pintar(_c(ix, 13, 0), _c(1, 1, 6), vivo)
	m.encher(_c(0, 2, -1), _c(3, 12, 1), "detalhe", base)
	m.encher(_c(7, 2, -1), _c(3, 12, 1), "detalhe", base)
	m.encher(_c(0, 2, 6), _c(10, 12, 1), "detalhe", base.darkened(0.12))
	m.pintar(_c(2, 2, -1), _c(1, 12, 1), vivo)
	m.pintar(_c(7, 2, -1), _c(1, 12, 1), vivo)
	m.pintar(_c(0, 2, -1), _c(10, 1, 8), base.darkened(0.35))
	for x: float in [2.5, 7.5]:
		m.placa("metal", Vector3(x, 8.0, -1.0 - F), N_FRENTE, Vector2(0.25, 11.0), ziper)
	m.placa("metal", Vector3(2.5, 11.0, -1.0 - F * 2.0), N_FRENTE, Vector2(0.6, 1.0), ziper)
	## Bolsos com lapela e botão.
	for ix: int in [0, 8]:
		m.encher(_c(ix, 4, -2), _c(2, 3, 1), "detalhe", bolso)
		m.pintar(_c(ix, 6, -2), _c(2, 1, 1), base.darkened(0.25))
		m.placa("metal", Vector3(ix + 1.0, 6.5, -2.0 - F), N_FRENTE, Vector2(0.5, 0.5), ziper)
	m.encher(_c(8, 9, -2), _c(2, 2, 1), "detalhe", bolso)
	m.pintar(_c(8, 10, -2), _c(2, 1, 1), base.darkened(0.25))
	_alcas(m, MuriloPecas.ALCA, MuriloPecas.ALCA_ESCURA)


static func _tenis_corrida(m: MontadorVoxel, id: String, esquerda: bool) -> void:
	## Sola branca alta que passa 1 u à frente e atrás, calcanhar laranja,
	## cabedal azul-céu com biqueira branca, cadarços brancos, listra lateral
	## laranja em degrau e lingueta escura atrás.
	var cabedal := _cor(id, "cabedal")
	var sola := _cor(id, "sola")
	var faixa := _cor(id, "faixa")
	var calcanhar := _cor(id, "calcanhar")
	var fora: int = 0 if esquerda else 4
	var dentro: int = 4 if esquerda else 0
	m.encher(_c(0, -16, -2), _c(5, 1, 8), "borracha", sola)
	m.pintar(_c(0, -16, 3), _c(5, 1, 3), faixa)
	m.encher(_c(0, -15, -2), _c(5, 2, 7), "detalhe", cabedal)
	m.pintar(_c(0, -15, -2), _c(5, 1, 1), sola)
	m.pintar(_c(0, -15, 4), _c(5, 2, 1), calcanhar)
	m.pintar(_c(dentro, -15, 0), _c(1, 2, 4), cabedal.darkened(0.15))
	m.encher(_c(1, -15, 5), _c(3, 3, 1), "detalhe", calcanhar)
	m.pintar(_c(1, -13, 5), _c(3, 1, 1), calcanhar.darkened(0.3))
	## Listra lateral em degrau (sobe para trás).
	m.pintar(_c(fora, -15, -1), _c(1, 1, 3), faixa)
	m.pintar(_c(fora, -14, 1), _c(1, 1, 3), faixa)
	m.pintar(_c(dentro, -15, 1), _c(1, 1, 3), faixa.darkened(0.15))
	## Cadarços na frente do peito do pé e língua escura acima.
	for y: float in [-13.35, -13.8]:
		m.placa("detalhe", Vector3(2.5, y, -2.0 - F), N_FRENTE, Vector2(2.4, 0.3), sola)
	m.placa(
		"detalhe", Vector3(2.5, -13.0 + F, -1.5), N_CIMA, Vector2(2.6, 0.9), cabedal.darkened(0.45)
	)


static func _mochila_treinador(m: MontadorVoxel, id: String) -> void:
	## Mochila amarela (cobre a da capa inteira), tampa azul com lábio e
	## fecho de metal, bolso frontal com zíper, porta-garrafas nos lados e
	## alças azul-marinho no peito com presilha.
	var corpo := _cor(id, "corpo")
	var tampa := _cor(id, "tampa")
	var alca := _cor(id, "alca")
	var fecho := _cor(id, "fecho")
	m.encher(_c(0, 3, 7), _c(10, 10, 5), "detalhe", corpo)
	m.pintar(_c(0, 3, 7), _c(1, 10, 5), corpo.darkened(0.1))
	m.pintar(_c(9, 3, 7), _c(1, 10, 5), corpo.darkened(0.1))
	m.pintar(_c(0, 3, 7), _c(10, 1, 5), corpo.darkened(0.18))
	for ix: int in [0, 9]:
		m.esvaziar(_c(ix, 3, 11), _c(1, 7, 1))
	m.encher(_c(0, 10, 7), _c(10, 3, 5), "detalhe", tampa)
	m.pintar(_c(0, 12, 7), _c(10, 1, 5), tampa.lightened(0.12))
	m.encher(_c(1, 7, 12), _c(8, 4, 1), "detalhe", tampa)
	m.pintar(_c(1, 7, 12), _c(8, 1, 1), tampa.darkened(0.25))
	m.encher(_c(4, 7, 13), _c(2, 1, 1), "metal", fecho)
	## Bolso com zíper.
	m.encher(_c(2, 3, 12), _c(6, 3, 1), "detalhe", corpo.darkened(0.06))
	m.pintar(_c(2, 3, 12), _c(6, 1, 1), corpo.darkened(0.2))
	m.placa("metal", Vector3(5.0, 5.5, 13.0 + F), N_COSTAS, Vector2(5.2, 0.3), fecho)
	m.placa("metal", Vector3(6.6, 5.1, 13.0 + F * 2.0), N_COSTAS, Vector2(0.4, 0.8), fecho)
	## Porta-garrafas.
	m.encher(_c(-1, 3, 8), _c(1, 3, 3), "detalhe", tampa.darkened(0.1))
	m.encher(_c(10, 3, 8), _c(1, 3, 3), "detalhe", tampa.darkened(0.1))
	_alcas(m, alca, alca.darkened(0.3))
	m.encher(_c(3, 9, -2), _c(4, 1, 1), "detalhe", alca)
	m.encher(_c(4, 9, -3), _c(2, 1, 1), "metal", fecho)


# --- Pedra --------------------------------------------------------------------


static func _capacete_mineiro(m: MontadorVoxel, id: String) -> void:
	## Casco em domo que envolve o boné da capa (1 u de folga), dois andares
	## que estreitam, frisos no topo, aba larga em volta (mais longa na frente,
	## por cima da aba do boné), tira escura da lanterna e a lanterna com lente
	## acesa (material "olhos", sem sombra).
	var casco := _cor(id, "casco")
	var friso := _cor(id, "friso")
	var lanterna := _cor(id, "lanterna")
	var luz := _cor(id, "luz")
	m.encher(_c(-3, 8, -5), _c(15, 1, 17), "detalhe", casco.darkened(0.12))
	for canto: Vector3i in [_c(-3, 8, -5), _c(10, 8, -5), _c(-3, 8, 10), _c(10, 8, 10)]:
		m.esvaziar(canto, _c(2, 1, 2))
	m.pintar(_c(-3, 8, -5), _c(15, 1, 1), casco.darkened(0.2))
	m.encher(_c(-2, 9, -2), _c(13, 3, 13), "detalhe", casco)
	for canto: Vector2i in [Vector2i(-2, -2), Vector2i(10, -2), Vector2i(-2, 10), Vector2i(10, 10)]:
		m.esvaziar(_c(canto.x, 9, canto.y), _c(1, 3, 1))
	m.encher(_c(-1, 12, -1), _c(11, 1, 11), "detalhe", casco.lightened(0.06))
	for canto: Vector2i in [Vector2i(-1, -1), Vector2i(9, -1), Vector2i(-1, 9), Vector2i(9, 9)]:
		m.esvaziar(_c(canto.x, 12, canto.y), _c(1, 1, 1))
	m.encher(_c(1, 13, 1), _c(7, 1, 7), "detalhe", casco.lightened(0.12))
	## Frisos de reforço de frente a trás.
	for ix: int in [2, 4, 6]:
		m.pintar(_c(ix, 13, 1), _c(1, 1, 7), friso)
	m.encher(_c(4, 12, -2), _c(1, 1, 1), "detalhe", friso)
	m.pintar(_c(4, 12, 9), _c(1, 1, 2), friso)
	## Tira elástica da lanterna em volta do casco (couro escuro).
	m.pintar(_c(-2, 9, -2), _c(13, 1, 13), casco.darkened(0.6))
	## Lanterna: caixa de metal 3 × 3 saltada 2 u, aro prateado e lente acesa
	## (material sem sombra) com reflexo; bateria no lado direito.
	m.encher(_c(3, 9, -3), _c(3, 3, 1), "metal", lanterna)
	m.encher(_c(3, 9, -4), _c(3, 3, 1), "metal", PRATA)
	m.pintar(_c(3, 11, -4), _c(3, 1, 1), PRATA.lightened(0.2))
	m.placa("olhos", Vector3(4.5, 10.5, -4.0 - F), N_FRENTE, Vector2(2.2, 2.2), luz)
	m.placa("olhos", Vector3(4.5, 10.5, -4.0 - F * 2.0), N_FRENTE, Vector2(1.2, 1.2), Color.WHITE)
	m.encher(_c(6, 9, -3), _c(2, 2, 1), "metal", lanterna.lightened(0.15))


static func _oculos_protecao(m: MontadorVoxel, id: String) -> void:
	## Óculos levantados na testa (linhas 6–8, 1 u à frente da franja): duas
	## armações de couro 4 × 3 com lente acesa no meio, ponte, rebites e a tira
	## em volta da cabeça na linha 7.
	var armacao := _cor(id, "armacao")
	var lente := _cor(id, "lente")
	var tira := _cor(id, "tira")
	m.encher(_c(-2, 7, -1), _c(1, 1, 12), "detalhe", tira)
	m.encher(_c(10, 7, -1), _c(1, 1, 12), "detalhe", tira)
	m.encher(_c(-2, 7, 11), _c(13, 1, 1), "detalhe", tira)
	m.encher(_c(-1, 7, -2), _c(1, 1, 1), "detalhe", tira)
	m.encher(_c(9, 7, -2), _c(1, 1, 1), "detalhe", tira)
	for ix: int in [0, 5]:
		m.encher(_c(ix, 6, -2), _c(4, 3, 1), "detalhe", armacao)
		m.pintar(_c(ix, 8, -2), _c(4, 1, 1), armacao.lightened(0.12))
		m.encher(_c(ix + 1, 7, -3), _c(2, 1, 1), "olhos", lente)
		m.encher(_c(ix + 1, 7, -2), _c(2, 1, 1), "metal", PRATA)
		m.placa(
			"olhos", Vector3(ix + 1.6, 7.65, -3.0 - F), N_FRENTE, Vector2(0.5, 0.35), Color.WHITE
		)
		for x: float in [ix + 0.5, ix + 3.5]:
			m.placa("metal", Vector3(x, 7.5, -2.0 - F), N_FRENTE, Vector2(0.4, 0.4), PRATA)
	m.encher(_c(4, 7, -2), _c(1, 1, 1), "detalhe", armacao.darkened(0.2))


static func _colete_couro(m: MontadorVoxel, id: String) -> void:
	## Colete de couro marrom: painéis da frente de 4 u (abertura de 2 u),
	## gola virada, costuras claras em placas, bolsos com lapela e duas tiras
	## com fivela cruzando a abertura.
	var couro := _cor(id, "couro")
	var escuro := _cor(id, "couro_escuro")
	var costura := _cor(id, "costura")
	var fivela := _cor(id, "fivela")
	for ix: int in [0, 9]:
		m.encher(_c(ix, 2, 0), _c(1, 12, 6), "detalhe", couro.darkened(0.1))
	m.encher(_c(0, 2, -1), _c(4, 12, 1), "detalhe", couro)
	m.encher(_c(6, 2, -1), _c(4, 12, 1), "detalhe", couro)
	m.encher(_c(0, 2, 6), _c(10, 12, 1), "detalhe", couro.darkened(0.15))
	m.pintar(_c(0, 2, -1), _c(10, 1, 8), escuro)
	m.pintar(_c(0, 13, 0), _c(1, 1, 6), escuro)
	m.pintar(_c(9, 13, 0), _c(1, 1, 6), escuro)
	## Gola virada (lapelas) saltada 1 u.
	for ix: int in [2, 6]:
		m.encher(_c(ix, 11, -2), _c(2, 3, 1), "detalhe", escuro)
	m.pintar(_c(2, 11, -2), _c(1, 1, 1), escuro.darkened(0.2))
	m.pintar(_c(7, 11, -2), _c(1, 1, 1), escuro.darkened(0.2))
	## Costuras: bordas da abertura e barra.
	for x: float in [3.75, 6.25]:
		m.placa("detalhe", Vector3(x, 6.5, -1.0 - F), N_FRENTE, Vector2(0.18, 8.6), costura)
	for x: float in [2.0, 8.0]:
		m.placa("detalhe", Vector3(x, 3.25, -1.0 - F), N_FRENTE, Vector2(3.6, 0.18), costura)
	## Bolsos com lapela e costura.
	for ix: int in [0, 8]:
		m.encher(_c(ix, 4, -2), _c(2, 3, 1), "detalhe", couro.darkened(0.06))
		m.pintar(_c(ix, 6, -2), _c(2, 1, 1), escuro)
		m.placa("detalhe", Vector3(ix + 1.0, 4.2, -2.0 - F), N_FRENTE, Vector2(1.6, 0.15), costura)
	## Tiras com fivela cruzando a abertura.
	for iy: int in [6, 9]:
		m.encher(_c(3, iy, -2), _c(4, 1, 1), "detalhe", escuro)
		m.encher(_c(4, iy, -3), _c(2, 1, 1), "metal", fivela)
		m.placa("detalhe", Vector3(5.0, iy + 0.5, -3.0 - F), N_FRENTE, Vector2(0.8, 0.4), escuro)
	_alcas(m, MuriloPecas.ALCA, MuriloPecas.ALCA_ESCURA)


static func _luvas_couro(m: MontadorVoxel, id: String, esquerdo: bool) -> void:
	## Luva inteira marrom (cobre a luva sem dedos e as pontas em pele), punho
	## largo dobrado com cantos arredondados, polegar, palma mais clara e
	## rebites de metal nos nós dos dedos, do lado de fora.
	var couro := _cor(id, "couro")
	var punho := _cor(id, "punho")
	var rebite := _cor(id, "rebite")
	m.encher(_c(0, -14, 0), _c(4, 4, 4), "detalhe", couro)
	m.pintar(_c(0, -14, 0), _c(4, 1, 4), couro.darkened(0.15))
	var dentro: int = 3 if esquerdo else 0
	var fora: int = 0 if esquerdo else 3
	m.pintar(_c(dentro, -13, 0), _c(1, 3, 4), couro.lightened(0.1))
	m.encher(_c(dentro, -13, -1), _c(1, 2, 1), "detalhe", couro.lightened(0.05))
	m.encher(_c(-1, -11, -1), _c(6, 2, 6), "detalhe", punho)
	m.pintar(_c(-1, -10, -1), _c(6, 1, 6), punho.lightened(0.1))
	for canto: Vector2i in [Vector2i(-1, -1), Vector2i(4, -1), Vector2i(-1, 4), Vector2i(4, 4)]:
		m.esvaziar(_c(canto.x, -11, canto.y), _c(1, 2, 1))
	var normal_fora := Vector3i(-1 if esquerdo else 1, 0, 0)
	var x_fora: float = (0.0 - F * 2.0) if esquerdo else (4.0 + F * 2.0)
	m.pintar(_c(fora, -12, 0), _c(1, 1, 4), couro.darkened(0.08))
	for z: float in [0.6, 1.6, 2.6, 3.4]:
		m.placa("metal", Vector3(x_fora, -11.6, z), normal_fora, Vector2(0.45, 0.45), rebite)
	## Dedos marcados na ponta.
	for z: float in [1.0, 2.0, 3.0]:
		var centro := Vector3(x_fora, -13.5, z)
		m.placa("detalhe", centro, normal_fora, Vector2(0.15, 1.0), couro.darkened(0.35))


static func _mochila_escalada(m: MontadorVoxel, id: String) -> void:
	## Mochila alta laranja (cobre a da capa), extensão acima dos ombros só
	## atrás da cabeça, colchonete azul enrolado no topo com tiras, corda em
	## rolo nas costas, picareta presa no lado direito, mosquetões no esquerdo,
	## alças com presilha no peito e abas do cinto de quadril.
	var corpo := _cor(id, "corpo")
	var colchonete := _cor(id, "colchonete")
	var corda := _cor(id, "corda")
	var picareta := _cor(id, "picareta")
	var escuro := corpo.darkened(0.45)
	m.encher(_c(0, 2, 7), _c(10, 11, 5), "detalhe", corpo)
	m.pintar(_c(0, 2, 7), _c(1, 11, 5), corpo.darkened(0.1))
	m.pintar(_c(9, 2, 7), _c(1, 11, 5), corpo.darkened(0.1))
	m.pintar(_c(0, 2, 7), _c(10, 1, 5), corpo.darkened(0.25))
	for iy: int in [5, 9]:
		m.pintar(_c(0, iy, 7), _c(1, 1, 5), escuro)
		m.pintar(_c(9, iy, 7), _c(1, 1, 5), escuro)
	m.encher(_c(1, 13, 9), _c(8, 1, 3), "detalhe", corpo.lightened(0.05))
	## Tampa com lábio e duas tiras de fecho.
	m.encher(_c(1, 9, 12), _c(8, 4, 1), "detalhe", corpo.darkened(0.15))
	m.pintar(_c(1, 9, 12), _c(8, 1, 1), escuro)
	for ix: int in [2, 7]:
		m.encher(_c(ix, 6, 12), _c(1, 3, 1), "detalhe", escuro)
		m.encher(_c(ix, 7, 13), _c(1, 1, 1), "metal", PRATA)
	## Colchonete: rolo 12 × 3 × 3 com seção em cruz, pontas e tiras escuras.
	m.encher(_c(-1, 14, 9), _c(12, 3, 3), "detalhe", colchonete)
	for y: int in [14, 16]:
		for z: int in [9, 11]:
			m.esvaziar(_c(-1, y, z), _c(12, 1, 1))
	m.pintar(_c(-1, 14, 9), _c(1, 3, 3), colchonete.darkened(0.25))
	m.pintar(_c(10, 14, 9), _c(1, 3, 3), colchonete.darkened(0.25))
	m.pintar(_c(0, 16, 9), _c(10, 1, 3), colchonete.lightened(0.1))
	for ix: int in [1, 8]:
		m.pintar(_c(ix, 14, 9), _c(1, 3, 3), escuro)
	## Corda em rolo nas costas (anel de raio ~2,3 com torção em dois tons).
	for x in range(1, 9):
		for y in range(1, 9):
			var d := Vector2(x + 0.5, y + 0.5).distance_to(Vector2(5.0, 5.0))
			if d >= 1.4 and d <= 3.3:
				var tom := corda if int(d * 2.0) % 2 == 0 else corda.darkened(0.22)
				m.encher(_c(x, y, 12), _c(1, 1, 1), "detalhe", tom)
	m.encher(_c(4, 1, 12), _c(2, 1, 1), "detalhe", corda.darkened(0.3))
	## Picareta: cabo de madeira no lado direito, cabeça de metal no alto.
	m.encher(_c(10, 2, 10), _c(1, 12, 1), "detalhe", MADEIRA)
	m.pintar(_c(10, 2, 10), _c(1, 3, 1), MADEIRA_ESCURA)
	m.encher(_c(10, 14, 7), _c(1, 1, 7), "metal", picareta)
	m.encher(_c(10, 13, 7), _c(1, 1, 1), "metal", picareta.darkened(0.2))
	m.encher(_c(10, 13, 13), _c(1, 1, 1), "metal", picareta.darkened(0.2))
	m.encher(_c(10, 6, 10), _c(1, 1, 1), "detalhe", escuro)
	## Mosquetões no lado esquerdo.
	for iy: int in [5, 8]:
		m.encher(_c(-1, iy, 9), _c(1, 2, 1), "metal", PRATA)
	## Alças, presilha do peito e abas do cinto de quadril.
	_alcas(m, escuro, escuro.darkened(0.3))
	m.encher(_c(3, 10, -2), _c(4, 1, 1), "detalhe", escuro)
	m.encher(_c(4, 10, -3), _c(2, 1, 1), "metal", PRATA)
	m.encher(_c(-1, 0, 1), _c(1, 2, 5), "detalhe", escuro)
	m.encher(_c(10, 0, 1), _c(1, 2, 5), "detalhe", escuro)


# --- comuns -------------------------------------------------------------------


## Alças da mochila no peito, 1 u à frente do colete (linhas 3–12).
static func _alcas(m: MontadorVoxel, cor: Color, escura: Color) -> void:
	for ix: int in [2, 7]:
		m.encher(_c(ix, 3, -2), _c(1, 10, 1), "detalhe", cor)
		m.pintar(_c(ix, 3, -2), _c(1, 1, 1), escura)


static func _cor(id: String, chave: String) -> Color:
	var cores: Dictionary = GuardaRoupa.peca(id).get("cores", {})
	return Color(String(cores.get(chave, "#ff00ff")))


static func _c(x: int, y: int, z: int) -> Vector3i:
	return Vector3i(x, y, z)
