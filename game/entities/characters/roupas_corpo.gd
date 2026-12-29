class_name RoupasCorpo
extends RefCounted
## Camisas, mochilas e acessórios de tronco dos conjuntos dos ginásios, na
## grade do tronco de MuriloPecas (camisa 10 × 14 × 6, x 0..9, y 0..13, z
## 0..5; colete em z -1/6, cinto nas linhas 0–1 com fivela em z -2, mochila
## da capa em z 7..11 das linhas 3 a 12) e, para as mangas, na do braço
## (manga y -4..1, antebraço y -10..-5, mão y -14..-11). O macacão também
## desenha nas pernas. Cores de data/roupas/pecas.json.

const V := preload("res://entities/characters/roupas_voxel.gd")
const N_FRENTE := Vector3i(0, 0, -1)
const N_COSTAS := Vector3i(0, 0, 1)
const F: float = MuriloPecas.F
const ALCA := MuriloPecas.ALCA
const ALCA_ESCURA := MuriloPecas.ALCA_ESCURA
## Raio em pixel (5 linhas, de cima para baixo): colunas preenchidas.
const RAIO: Array = [[2, 3], [1, 2], [0, 1, 2, 3], [1, 2], [0, 1]]


static func desenhar(m: MontadorVoxel, id: String, parte: String, esquerdo: bool) -> bool:
	if parte == "braco":
		return _mangas(m, id, esquerdo)
	if parte == "perna":
		if id != "macacao_metal":
			return false
		_macacao_perna(m, id)
		return true
	match id:
		"jaqueta_bombeiro":
			_jaqueta_bombeiro(m, id)
		"colete_salva_vidas":
			_colete_salva_vidas(m, id)
		"jaqueta_eletrica":
			_jaqueta_eletrica(m, id)
		"avental_jardineiro":
			_avental_jardineiro(m, id)
		"parka":
			_parka(m, id)
		"kimono":
			_kimono(m, id)
		"jaleco_toxico":
			_jaleco_toxico(m, id)
		"jaqueta_aviador":
			_jaqueta_aviador(m, id)
		"manto_estrelas":
			_manto_estrelas(m, id)
		"colete_explorador":
			_colete_explorador(m, id)
		"capa_fantasma":
			_capa_fantasma(m, id)
		"capa_escamas":
			_capa_escamas(m, id)
		"jaqueta_couro_preta":
			_jaqueta_couro_preta(m, id)
		"macacao_metal":
			_macacao_metal(m, id)
		"casaco_pastel":
			_casaco_pastel(m, id)
		_:
			return _mochilas(m, id)
	return true


static func _mochilas(m: MontadorVoxel, id: String) -> bool:
	match id:
		"mochila_bateria":
			_mochila_bateria(m, id)
		"mochila_cantil":
			_mochila_cantil(m, id)
		"mochila_ferramentas":
			_mochila_ferramentas(m, id)
		"asas_brilho":
			_asas_brilho(m, id)
		_:
			return _acessorios(m, id)
	return true


static func _acessorios(m: MontadorVoxel, id: String) -> bool:
	match id:
		"cachecol":
			_cachecol(m, id)
		"cachecol_vento":
			_cachecol_vento(m, id)
		"amuleto":
			_amuleto(m, id)
		"rede_insetos":
			_rede_insetos(m, id)
		"lanterna_espiritos":
			_lanterna_espiritos(m, id)
		_:
			return false
	return true


## Mangas longas das jaquetas e casacos (braço).
static func _mangas(m: MontadorVoxel, id: String, esquerdo: bool) -> bool:
	match id:
		"jaqueta_bombeiro":
			var faixa := V.cor(id, "faixa")
			V.manga(m, esquerdo, V.cor(id, "base"), V.cor(id, "base").darkened(0.3), -10)
			m.pintar(V.c(-1, -2, -1), V.c(6, 1, 6), faixa)
			m.pintar(V.c(-1, -7, -1), V.c(6, 1, 6), faixa)
		"jaqueta_eletrica":
			V.manga(m, esquerdo, V.cor(id, "base"), V.cor(id, "raio"), -10)
			_raio_lateral(m, esquerdo, V.cor(id, "raio"))
		"parka":
			V.manga(m, esquerdo, V.cor(id, "base"), V.cor(id, "pelo"), -10)
			m.pintar(V.c(-1, -1, -1), V.c(6, 1, 6), V.cor(id, "base").darkened(0.1))
			m.pintar(V.c(-1, -6, -1), V.c(6, 1, 6), V.cor(id, "base").darkened(0.1))
		"kimono":
			var base := V.cor(id, "base")
			V.manga(m, esquerdo, base, base.darkened(0.06), -7)
		"jaleco_toxico":
			V.manga(m, esquerdo, V.cor(id, "base"), V.cor(id, "detalhe"), -10)
		"jaqueta_aviador":
			var couro := V.cor(id, "base")
			V.manga(m, esquerdo, couro, couro.darkened(0.3), -10)
		"jaqueta_couro_preta":
			var preto := V.cor(id, "base")
			V.manga(m, esquerdo, preto, preto.lightened(0.1), -10)
			var x: float = (-1.0 - F) if esquerdo else (5.0 + F)
			var normal := Vector3i(-1 if esquerdo else 1, 0, 0)
			m.placa("metal", Vector3(x, -9.0, 1.5), normal, Vector2(0.25, 2.2), V.cor(id, "ziper"))
		"macacao_metal":
			V.manga(m, esquerdo, V.cor(id, "base"), V.cor(id, "base").darkened(0.2), -10)
			m.pintar(V.c(-1, -7, -1), V.c(6, 1, 6), V.cor(id, "faixa"))
		"casaco_pastel":
			V.manga(m, esquerdo, V.cor(id, "base"), V.cor(id, "botao"), -10)
		_:
			return false
	return true


# --- camisas ------------------------------------------------------------------


static func _jaqueta_bombeiro(m: MontadorVoxel, id: String) -> void:
	## Jaqueta escura fechada, faixas refletivas amarelas (com friso prateado)
	## no peito, na barriga e nas mangas, fecho central e gola alta.
	var base := V.cor(id, "base")
	var faixa := V.cor(id, "faixa")
	V.casaco(m, base, base.darkened(0.3))
	for y: int in [3, 9]:
		m.pintar(V.c(0, y, -1), V.c(10, 2, 8), faixa)
		m.placa("metal", Vector3(5.0, y + 1.0, -1.0 - F), N_FRENTE, Vector2(10.0, 0.25), V.PRATA)
		m.placa("metal", Vector3(5.0, y + 1.0, 7.0 + F), N_COSTAS, Vector2(10.0, 0.25), V.PRATA)
	m.encher(V.c(4, 0, -2), V.c(2, 13, 1), "detalhe", base.lightened(0.08))
	for y: float in [2.5, 5.5, 8.5, 11.5]:
		m.placa("metal", Vector3(5.0, y, -2.0 - F), N_FRENTE, Vector2(0.9, 0.4), V.PRATA)
	m.encher(V.c(1, 13, -2), V.c(3, 1, 1), "detalhe", base.darkened(0.2))
	m.encher(V.c(6, 13, -2), V.c(3, 1, 1), "detalhe", base.darkened(0.2))
	V.alcas(m, ALCA, ALCA_ESCURA)


static func _colete_salva_vidas(m: MontadorVoxel, id: String) -> void:
	## Colete salva-vidas laranja de painéis grossos (2 u), almofada atrás do
	## pescoço, duas faixas brancas com fecho escuro e alças da mochila por
	## cima.
	var base := V.cor(id, "base")
	var faixa := V.cor(id, "faixa")
	V.recobrir(m, V.c(0, 2, 0), V.c(10, 12, 7), "detalhe", base.darkened(0.08))
	m.encher(V.c(0, 2, -2), V.c(4, 11, 2), "detalhe", base)
	m.encher(V.c(6, 2, -2), V.c(4, 11, 2), "detalhe", base)
	m.esvaziar(V.c(0, 12, -2), V.c(1, 1, 1))
	m.esvaziar(V.c(9, 12, -2), V.c(1, 1, 1))
	m.pintar(V.c(0, 2, -2), V.c(10, 1, 2), base.darkened(0.2))
	m.encher(V.c(0, 13, 6), V.c(10, 1, 4), "detalhe", base)
	m.encher(V.c(1, 14, 8), V.c(8, 1, 2), "detalhe", base.lightened(0.08))
	m.encher(V.c(1, 13, -1), V.c(2, 1, 7), "detalhe", base.darkened(0.1))
	m.encher(V.c(7, 13, -1), V.c(2, 1, 7), "detalhe", base.darkened(0.1))
	for ix: int in [2, 7]:
		m.encher(V.c(ix, 3, -3), V.c(1, 10, 1), "detalhe", ALCA)
	for y: int in [4, 8]:
		m.encher(V.c(0, y, -3), V.c(10, 1, 1), "detalhe", faixa)
		m.pintar(V.c(0, y, -2), V.c(1, 1, 9), faixa)
		m.pintar(V.c(9, y, -2), V.c(1, 1, 9), faixa)
		m.encher(V.c(4, y, -4), V.c(2, 1, 1), "metal", Color("#2b2b2b"))
	m.placa("metal", Vector3(1.5, 11.0, -2.0 - F), N_FRENTE, Vector2(1.2, 0.8), V.PRATA)


static func _jaqueta_eletrica(m: MontadorVoxel, id: String) -> void:
	## Jaqueta preta com raios amarelos no peito e nas costas, zíper e gola
	## amarelos.
	var base := V.cor(id, "base")
	var raio := V.cor(id, "raio")
	V.casaco(m, base, base.lightened(0.15))
	_raio(m, 6, 11, -1, raio)
	_raio(m, 1, 6, -1, raio)
	_raio(m, 3, 10, 6, raio)
	_raio(m, 4, 5, 6, raio)
	m.placa("metal", Vector3(5.0, 7.0, -1.0 - F), N_FRENTE, Vector2(0.3, 12.5), raio)
	m.encher(V.c(1, 13, -2), V.c(3, 1, 1), "detalhe", raio)
	m.encher(V.c(6, 13, -2), V.c(3, 1, 1), "detalhe", raio)
	V.alcas(m, ALCA, ALCA_ESCURA)


static func _avental_jardineiro(m: MontadorVoxel, id: String) -> void:
	## Avental verde de jardineiro: peitilho com bolso, alças nos ombros, cós
	## escuro amarrado atrás, saia até o meio da coxa com dois bolsos e o cabo
	## de uma pazinha saindo do bolso esquerdo.
	var base := V.cor(id, "base")
	var bolso := V.cor(id, "bolso")
	m.encher(V.c(3, 7, -2), V.c(4, 6, 1), "detalhe", base)
	for ix: int in [2, 7]:
		m.encher(V.c(ix, 3, -2), V.c(1, 10, 1), "detalhe", base.darkened(0.15))
		m.encher(V.c(ix, 13, -2), V.c(1, 1, 9), "detalhe", base.darkened(0.15))
	m.encher(V.c(3, 9, -3), V.c(4, 2, 1), "detalhe", bolso)
	m.pintar(V.c(3, 10, -3), V.c(4, 1, 1), bolso.lightened(0.12))
	m.esvaziar(V.c(4, 0, -2), V.c(2, 2, 1))
	m.encher(V.c(0, -5, -2), V.c(10, 8, 1), "detalhe", base)
	m.encher(V.c(0, 2, -2), V.c(10, 1, 1), "detalhe", bolso.darkened(0.2))
	m.pintar(V.c(0, 2, -1), V.c(1, 1, 8), bolso.darkened(0.2))
	m.pintar(V.c(9, 2, -1), V.c(1, 1, 8), bolso.darkened(0.2))
	m.encher(V.c(3, 2, 6), V.c(4, 1, 2), "detalhe", bolso.darkened(0.2))
	m.encher(V.c(4, 0, 7), V.c(2, 2, 1), "detalhe", bolso.darkened(0.2))
	m.pintar(V.c(0, -5, -2), V.c(10, 1, 1), base.darkened(0.2))
	for ix: int in [1, 6]:
		m.encher(V.c(ix, -3, -3), V.c(3, 3, 1), "detalhe", bolso)
		m.pintar(V.c(ix, -1, -3), V.c(3, 1, 1), bolso.lightened(0.15))
	m.encher(V.c(2, 0, -3), V.c(1, 2, 1), "detalhe", AcessoriosPecas.MADEIRA)
	m.encher(V.c(2, 2, -3), V.c(1, 1, 1), "metal", V.PRATA)


static func _parka(m: MontadorVoxel, id: String) -> void:
	## Parka branca acolchoada (gomos marcados) até o quadril, gola de pelo
	## volumosa em volta do pescoço e atrás, bolsos com lapela e zíper.
	var base := V.cor(id, "base")
	var pelo := V.cor(id, "pelo")
	V.casaco(m, base, base.darkened(0.12))
	V.barra_longa(m, -3, base, base.darkened(0.15))
	for y: int in [4, 8]:
		m.pintar(V.c(0, y, -1), V.c(10, 1, 8), base.darkened(0.1))
	m.pintar(V.c(0, -1, -1), V.c(10, 1, 8), base.darkened(0.1))
	m.encher(V.c(0, 12, -2), V.c(10, 2, 1), "detalhe", pelo)
	m.encher(V.c(0, 13, 6), V.c(10, 1, 3), "detalhe", pelo)
	m.encher(V.c(0, 14, 8), V.c(10, 2, 1), "detalhe", pelo.lightened(0.05))
	V.recobrir(m, V.c(0, 12, -1), V.c(10, 2, 8), "detalhe", pelo)
	for x in range(0, 10, 2):
		m.pintar(V.c(x, 12, -2), V.c(1, 1, 1), pelo.lightened(0.1))
		m.pintar(V.c(x + 1, 13, -2), V.c(1, 1, 1), pelo.darkened(0.08))
	for ix: int in [1, 7]:
		m.encher(V.c(ix, 1, -2), V.c(2, 2, 1), "detalhe", base.darkened(0.06))
		m.pintar(V.c(ix, 2, -2), V.c(2, 1, 1), base.darkened(0.18))
	m.placa("metal", Vector3(5.0, 5.0, -1.0 - F), N_FRENTE, Vector2(0.3, 13.0), V.PRATA)
	V.alcas(m, ALCA, ALCA_ESCURA)


static func _kimono(m: MontadorVoxel, id: String) -> void:
	## Quimono branco: gola em V com a pele aparecendo, lapela cruzada, saia
	## curta e faixa preta com nó e duas pontas caídas na frente.
	var base := V.cor(id, "base")
	var faixa := V.cor(id, "faixa")
	V.casaco(m, base, base.darkened(0.08))
	V.barra_longa(m, -3, base, base.darkened(0.12))
	m.encher(V.c(4, -3, -1), V.c(2, 3, 1), "detalhe", base.darkened(0.04))
	for y in range(3, 14):
		var x: int = 6 - int((13 - y) / 3.0)
		m.pintar(V.c(x, y, -1), V.c(1, 1, 1), base.darkened(0.15))
	m.encher(V.c(4, 10, -1), V.c(2, 4, 1), "pele", Color(0.93, 0.93, 0.93))
	m.encher(V.c(3, 12, -1), V.c(1, 2, 1), "pele", Color(0.95, 0.95, 0.95))
	m.encher(V.c(6, 12, -1), V.c(1, 2, 1), "pele", Color(0.95, 0.95, 0.95))
	m.pintar(V.c(0, 1, -1), V.c(10, 2, 8), faixa)
	m.encher(V.c(4, 1, -2), V.c(2, 2, 1), "detalhe", faixa.lightened(0.08))
	m.encher(V.c(3, -4, -2), V.c(1, 5, 1), "detalhe", faixa)
	m.encher(V.c(6, -3, -2), V.c(1, 4, 1), "detalhe", faixa)
	V.alcas(m, ALCA, ALCA_ESCURA)


static func _jaleco_toxico(m: MontadorVoxel, id: String) -> void:
	## Jaleco claro aberto na frente (a camisa aparece), lapelas com vivo
	## roxo, bolsos com borda roxa, símbolo de perigo roxo no peito, botões
	## roxos e barra comprida.
	var base := V.cor(id, "base")
	var roxo := V.cor(id, "detalhe")
	V.casaco(m, base, base.darkened(0.08))
	m.esvaziar(V.c(4, 2, -1), V.c(2, 12, 1))
	m.encher(V.c(4, 2, 0), V.c(2, 12, 1), "camisa", Color(0.97, 0.97, 0.97))
	m.encher(V.c(4, 0, 0), V.c(2, 2, 1), "detalhe", MuriloPecas.CINTO)
	m.esvaziar(V.c(4, 0, -1), V.c(2, 2, 1))
	m.pintar(V.c(3, 0, -1), V.c(1, 14, 1), roxo)
	m.pintar(V.c(6, 0, -1), V.c(1, 14, 1), roxo)
	for ix: int in [2, 6]:
		m.encher(V.c(ix, 10, -2), V.c(2, 4, 1), "detalhe", base.darkened(0.05))
	V.barra_longa(m, -6, base, roxo)
	for ix: int in [0, 7]:
		m.encher(V.c(ix, 2, -2), V.c(3, 3, 1), "detalhe", base.darkened(0.04))
		m.pintar(V.c(ix, 4, -2), V.c(3, 1, 1), roxo)
	m.encher(V.c(7, 7, -2), V.c(2, 2, 1), "detalhe", base.darkened(0.04))
	m.pintar(V.c(7, 8, -2), V.c(2, 1, 1), roxo)
	for p: Vector2 in [Vector2(1.5, 9.6), Vector2(1.0, 8.7), Vector2(2.0, 8.7)]:
		m.placa("detalhe", Vector3(p.x, p.y, -1.0 - F), N_FRENTE, Vector2(0.7, 0.7), roxo)
	m.placa("detalhe", Vector3(1.5, 9.0, -1.0 - F * 2.0), N_FRENTE, Vector2(0.35, 0.35), base)
	for y: float in [3.5, 6.5, 9.5]:
		m.placa("detalhe", Vector3(3.5, y, -1.0 - F), N_FRENTE, Vector2(0.45, 0.45), roxo)
	V.alcas(m, ALCA, ALCA_ESCURA)


static func _jaqueta_aviador(m: MontadorVoxel, id: String) -> void:
	## Jaqueta de couro marrom com gola de pelo larga (lapelas e atrás do
	## pescoço), zíper, barra canelada e asas bordadas no peito.
	var couro := V.cor(id, "base")
	var gola := V.cor(id, "gola")
	V.casaco(m, couro, couro.darkened(0.3))
	for x in range(0, 10, 2):
		m.pintar(V.c(x, 0, -1), V.c(1, 1, 8), couro.darkened(0.4))
	for ix: int in [0, 6]:
		m.encher(V.c(ix, 10, -2), V.c(4, 4, 1), "detalhe", gola)
	m.esvaziar(V.c(3, 10, -2), V.c(1, 2, 1))
	m.esvaziar(V.c(6, 10, -2), V.c(1, 2, 1))
	m.encher(V.c(0, 13, 6), V.c(10, 1, 3), "detalhe", gola)
	m.encher(V.c(0, 14, 8), V.c(10, 2, 1), "detalhe", gola.lightened(0.05))
	V.recobrir(m, V.c(0, 13, -1), V.c(10, 1, 7), "detalhe", gola)
	m.placa("metal", Vector3(5.0, 5.0, -1.0 - F), N_FRENTE, Vector2(0.3, 9.5), V.PRATA)
	for x: float in [7.0, 8.4]:
		m.placa("detalhe", Vector3(x, 8.0, -1.0 - F), N_FRENTE, Vector2(1.2, 0.35), gola)
	m.placa("detalhe", Vector3(7.7, 7.6, -1.0 - F), N_FRENTE, Vector2(0.6, 0.6), gola)
	V.alcas(m, ALCA, ALCA_ESCURA)


static func _manto_estrelas(m: MontadorVoxel, id: String) -> void:
	## Manto roxo: túnica fechada com barra até a coxa, capa longa nas costas
	## com forro escuro e estrelas douradas na frente e na capa.
	var base := V.cor(id, "base")
	var estrela := V.cor(id, "estrela")
	V.casaco(m, base, base.darkened(0.2))
	V.barra_longa(m, -4, base, estrela)
	m.encher(V.c(4, -4, -1), V.c(2, 4, 1), "detalhe", base)
	m.pintar(V.c(4, -4, -1), V.c(2, 1, 1), estrela)
	V.capa(m, base, base.darkened(0.4), -10, estrela)
	m.pintar(V.c(-1, -10, 13), V.c(12, 1, 1), estrela)
	for p: Vector2 in [Vector2(2.0, 9.0), Vector2(7.5, 4.0), Vector2(3.0, 1.5), Vector2(8.0, 11.0)]:
		_estrela(m, Vector3(p.x, p.y, -1.0 - F), N_FRENTE, estrela, 1.0)
	for p: Vector2 in [
		Vector2(1.5, 9.0),
		Vector2(6.5, 7.0),
		Vector2(3.5, 2.0),
		Vector2(8.5, -3.0),
		Vector2(2.0, -6.0),
		Vector2(6.0, -8.0),
		Vector2(9.0, 10.5),
		Vector2(4.5, 11.0)
	]:
		_estrela(m, Vector3(p.x, p.y, 14.0 + F), N_COSTAS, estrela, 1.4)


static func _colete_explorador(m: MontadorVoxel, id: String) -> void:
	## Colete verde-oliva de explorador com muitos bolsos: três bolsos com
	## lapela de cada lado, dois bolsinhos no peito, argolas de metal e as
	## alças da mochila no meio.
	var base := V.cor(id, "base")
	var bolso := V.cor(id, "bolso")
	for ix: int in [0, 9]:
		m.encher(V.c(ix, 2, 0), V.c(1, 12, 6), "detalhe", base.darkened(0.08))
	m.encher(V.c(0, 2, -1), V.c(4, 12, 1), "detalhe", base)
	m.encher(V.c(6, 2, -1), V.c(4, 12, 1), "detalhe", base)
	m.encher(V.c(0, 2, 6), V.c(10, 12, 1), "detalhe", base.darkened(0.12))
	m.pintar(V.c(0, 2, -1), V.c(10, 1, 8), base.darkened(0.3))
	m.pintar(V.c(3, 2, -1), V.c(1, 12, 1), base.darkened(0.2))
	m.pintar(V.c(6, 2, -1), V.c(1, 12, 1), base.darkened(0.2))
	for ix: int in [0, 8]:
		for iy: int in [2, 5, 8]:
			m.encher(V.c(ix, iy, -2), V.c(2, 3, 1), "detalhe", bolso)
			m.pintar(V.c(ix, iy + 2, -2), V.c(2, 1, 1), bolso.darkened(0.25))
			m.placa(
				"metal", Vector3(ix + 1.0, iy + 2.5, -2.0 - F), N_FRENTE, Vector2(0.4, 0.4), V.PRATA
			)
	for ix: int in [3, 6]:
		m.encher(V.c(ix, 10, -2), V.c(1, 2, 1), "detalhe", bolso.lightened(0.1))
	for ix: int in [1, 8]:
		m.encher(V.c(ix, 12, -2), V.c(1, 1, 1), "metal", V.PRATA)
	V.alcas(m, ALCA, ALCA_ESCURA)


static func _capa_fantasma(m: MontadorVoxel, id: String) -> void:
	## Capa longa quase preta com forro roxo, barra esfarrapada e gola alta
	## atrás da cabeça (roxa por dentro).
	var base := V.cor(id, "base")
	var forro := V.cor(id, "forro")
	V.capa(m, base, forro, -9, V.PRATA)
	for x in range(-1, 11):
		var corte: int = [2, 0, 1][(x + 1) % 3]
		if corte > 0:
			m.esvaziar(V.c(x, -9, 11), V.c(1, corte, 3))
	m.encher(V.c(-1, 14, 10), V.c(12, 3, 1), "detalhe", forro)
	m.encher(V.c(-1, 14, 11), V.c(12, 3, 1), "detalhe", base)
	m.encher(V.c(-1, 17, 11), V.c(2, 1, 1), "detalhe", base)
	m.encher(V.c(9, 17, 11), V.c(2, 1, 1), "detalhe", base)
	m.encher(V.c(0, 13, 10), V.c(10, 1, 1), "detalhe", forro)


static func _capa_escamas(m: MontadorVoxel, id: String) -> void:
	## Capa azul de escamas douradas em fileiras alternadas, barra em pontas
	## e fecho dourado.
	var base := V.cor(id, "base")
	var escama := V.cor(id, "escama")
	V.capa(m, base, base.darkened(0.35), -7, escama)
	for y in range(-7, 13):
		for x in range(-1, 11):
			if y % 2 == 0 and (x + int(y / 2.0)) % 2 == 0:
				m.pintar(V.c(x, y, 13), V.c(1, 1, 1), escama)
			elif y % 2 != 0 and (x + int(y / 2.0)) % 2 == 0:
				m.pintar(V.c(x, y, 13), V.c(1, 1, 1), base.lightened(0.12))
	for x in range(-1, 11, 3):
		m.encher(V.c(x, -8, 12), V.c(1, 1, 2), "detalhe", escama)
	m.pintar(V.c(-1, -7, 12), V.c(12, 1, 2), escama.darkened(0.15))


static func _jaqueta_couro_preta(m: MontadorVoxel, id: String) -> void:
	## Jaqueta preta de motoqueiro: lapelas largas, zíper principal fora do
	## centro, bolsos com zíper, cinto na barra com fivela e dragonas.
	var base := V.cor(id, "base")
	var ziper := V.cor(id, "ziper")
	V.casaco(m, base, base.lightened(0.1))
	for ix: int in [1, 7]:
		m.encher(V.c(ix, 9, -2), V.c(2, 5, 1), "detalhe", base.lightened(0.08))
	m.placa("metal", Vector3(6.2, 6.5, -1.0 - F), N_FRENTE, Vector2(0.3, 13.0), ziper)
	m.placa("metal", Vector3(6.2, 11.6, -1.0 - F * 2.0), N_FRENTE, Vector2(0.6, 0.9), ziper)
	m.placa("metal", Vector3(2.5, 7.5, -1.0 - F), N_FRENTE, Vector2(2.4, 0.25), ziper)
	m.placa("metal", Vector3(8.0, 4.0, -1.0 - F), N_FRENTE, Vector2(2.0, 0.25), ziper)
	m.pintar(V.c(0, 0, -1), V.c(10, 2, 8), base.lightened(0.06))
	m.encher(V.c(1, 0, -2), V.c(2, 2, 1), "metal", ziper)
	for ix: int in [0, 8]:
		m.encher(V.c(ix, 13, 0), V.c(2, 1, 5), "detalhe", base.lightened(0.12))
	V.alcas(m, ALCA, ALCA_ESCURA)


static func _macacao_metal(m: MontadorVoxel, id: String) -> void:
	## Macacão cinza de trabalho: fechado, faixas amarelas refletivas no peito
	## e na cintura, bolso no peito com caneta, zíper e cinto do macacão.
	var base := V.cor(id, "base")
	var faixa := V.cor(id, "faixa")
	V.casaco(m, base, base.darkened(0.2))
	m.pintar(V.c(0, 9, -1), V.c(10, 1, 8), faixa)
	m.pintar(V.c(0, 4, -1), V.c(10, 1, 8), faixa)
	m.pintar(V.c(0, 1, -1), V.c(10, 1, 8), base.darkened(0.3))
	m.encher(V.c(6, 10, -2), V.c(3, 2, 1), "detalhe", base.darkened(0.08))
	m.encher(V.c(7, 12, -2), V.c(1, 1, 1), "detalhe", faixa)
	m.placa("metal", Vector3(5.0, 7.0, -1.0 - F), N_FRENTE, Vector2(0.3, 13.0), V.PRATA)
	m.placa("metal", Vector3(2.0, 11.0, -1.0 - F), N_FRENTE, Vector2(1.6, 0.8), V.PRATA)
	V.alcas(m, ALCA, ALCA_ESCURA)


static func _macacao_perna(m: MontadorVoxel, id: String) -> void:
	## Perna do macacão: recobre o jeans, faixa amarela abaixo do joelho e
	## joelheira escura.
	var base := V.cor(id, "base")
	V.recobrir(m, V.c(-1, -13, -1), V.c(7, 14, 6), "detalhe", base)
	m.pintar(V.c(-1, -13, 4), V.c(7, 14, 1), base.darkened(0.1))
	m.pintar(V.c(-1, -13, -1), V.c(7, 1, 6), base.darkened(0.2))
	m.pintar(V.c(-1, -11, -1), V.c(7, 1, 6), V.cor(id, "faixa"))
	m.encher(V.c(1, -8, -1), V.c(3, 2, 1), "detalhe", base.darkened(0.3))


static func _casaco_pastel(m: MontadorVoxel, id: String) -> void:
	## Casaco rosa-claro trespassado: gola redonda branca, duas fileiras de
	## botões brancos, bolsos com lapela e saia curta com barra recortada.
	var base := V.cor(id, "base")
	var botao := V.cor(id, "botao")
	V.casaco(m, base, base.darkened(0.1))
	V.barra_longa(m, -3, base, base.darkened(0.12))
	for x in range(0, 10, 2):
		m.esvaziar(V.c(x, -3, -1), V.c(1, 1, 1))
		m.esvaziar(V.c(x, -3, 6), V.c(1, 1, 1))
	for ix: int in [1, 6]:
		m.encher(V.c(ix, 12, -2), V.c(3, 2, 1), "detalhe", botao)
	m.esvaziar(V.c(1, 12, -2), V.c(1, 1, 1))
	m.esvaziar(V.c(8, 12, -2), V.c(1, 1, 1))
	for x: int in [3, 6]:
		for y: int in [3, 6, 9]:
			m.encher(V.c(x, y, -2), V.c(1, 1, 1), "detalhe", botao)
	for ix: int in [0, 8]:
		m.pintar(V.c(ix, 4, -1), V.c(2, 1, 1), base.darkened(0.15))
	V.alcas(m, ALCA, ALCA_ESCURA)


# --- mochilas -----------------------------------------------------------------


static func _mochila_bateria(m: MontadorVoxel, id: String) -> void:
	## Mochila cinza em forma de pilha: corpo de quinas arredondadas, polo
	## positivo de metal em cima, polo escuro embaixo, medidor de carga com
	## barras acesas atrás e filetes de luz nos lados.
	var base := V.cor(id, "base")
	var luz := V.cor(id, "luz")
	m.encher(V.c(0, 3, 7), V.c(10, 10, 5), "detalhe", base)
	m.esvaziar(V.c(0, 3, 11), V.c(1, 10, 1))
	m.esvaziar(V.c(9, 3, 11), V.c(1, 10, 1))
	m.pintar(V.c(0, 3, 7), V.c(10, 2, 5), base.darkened(0.35))
	m.pintar(V.c(0, 12, 7), V.c(10, 1, 5), base.lightened(0.12))
	m.encher(V.c(3, 13, 8), V.c(4, 1, 3), "metal", V.PRATA)
	m.encher(V.c(2, 4, 12), V.c(6, 8, 1), "detalhe", base.darkened(0.4))
	for iy: int in [5, 7, 9]:
		m.encher(V.c(3, iy, 12), V.c(4, 1, 1), "olhos", luz)
	m.encher(V.c(3, 11, 12), V.c(4, 1, 1), "detalhe", luz.darkened(0.6))
	for ix: int in [0, 9]:
		m.encher(V.c(ix, 5, 9), V.c(1, 6, 1), "olhos", luz)
	m.placa("metal", Vector3(5.0, 14.0 + F, 9.5), Vector3i(0, 1, 0), Vector2(1.6, 0.4), base)
	V.alcas(m, base.darkened(0.3), base.darkened(0.5))
	m.encher(V.c(3, 9, -2), V.c(4, 1, 1), "detalhe", base.darkened(0.3))
	m.encher(V.c(4, 9, -3), V.c(2, 1, 1), "olhos", luz)


static func _mochila_cantil(m: MontadorVoxel, id: String) -> void:
	## Mochila cáqui com tampa dobrada, duas correias de couro com fivela,
	## bolso da frente e um cantil de metal redondo pendurado do lado direito.
	var base := V.cor(id, "base")
	var cantil := V.cor(id, "cantil")
	var couro := base.darkened(0.45)
	m.encher(V.c(0, 3, 7), V.c(10, 10, 5), "detalhe", base)
	m.pintar(V.c(0, 3, 7), V.c(10, 1, 5), base.darkened(0.2))
	m.encher(V.c(0, 10, 7), V.c(10, 3, 5), "detalhe", base.darkened(0.08))
	m.encher(V.c(1, 7, 12), V.c(8, 6, 1), "detalhe", base.darkened(0.08))
	m.pintar(V.c(1, 7, 12), V.c(8, 1, 1), base.darkened(0.25))
	m.encher(V.c(2, 3, 12), V.c(6, 3, 1), "detalhe", base.lightened(0.05))
	for ix: int in [2, 7]:
		m.encher(V.c(ix, 5, 13), V.c(1, 6, 1), "detalhe", couro)
		m.encher(V.c(ix, 7, 14), V.c(1, 1, 1), "metal", V.PRATA)
	m.encher(V.c(10, 3, 8), V.c(2, 5, 3), "metal", cantil)
	m.esvaziar(V.c(11, 3, 8), V.c(1, 1, 1))
	m.esvaziar(V.c(11, 7, 8), V.c(1, 1, 1))
	m.esvaziar(V.c(11, 3, 10), V.c(1, 1, 1))
	m.esvaziar(V.c(11, 7, 10), V.c(1, 1, 1))
	m.pintar(V.c(10, 5, 8), V.c(2, 1, 3), cantil.darkened(0.3))
	m.encher(V.c(10, 8, 9), V.c(1, 1, 1), "detalhe", couro)
	m.encher(V.c(10, 9, 9), V.c(1, 2, 1), "detalhe", couro)
	V.alcas(m, couro, couro.darkened(0.3))


static func _mochila_ferramentas(m: MontadorVoxel, id: String) -> void:
	## Mochila cinza de ferramentas: alça de presilhas atrás com chave inglesa
	## e chave de fenda presas, martelo do lado direito e duas chaves
	## pequenas penduradas embaixo.
	var base := V.cor(id, "base")
	var ferro := V.cor(id, "ferramenta")
	var escuro := base.darkened(0.45)
	m.encher(V.c(0, 3, 7), V.c(10, 10, 5), "detalhe", base)
	m.pintar(V.c(0, 3, 7), V.c(1, 10, 5), base.darkened(0.1))
	m.pintar(V.c(9, 3, 7), V.c(1, 10, 5), base.darkened(0.1))
	m.pintar(V.c(0, 12, 7), V.c(10, 1, 5), base.lightened(0.1))
	m.encher(V.c(0, 7, 12), V.c(10, 1, 1), "detalhe", escuro)
	m.encher(V.c(2, 4, 12), V.c(1, 6, 1), "metal", ferro)
	m.encher(V.c(1, 10, 12), V.c(3, 2, 1), "metal", ferro)
	m.esvaziar(V.c(2, 11, 12), V.c(1, 1, 1))
	m.encher(V.c(7, 5, 12), V.c(1, 4, 1), "metal", ferro)
	m.encher(V.c(7, 9, 12), V.c(1, 3, 1), "detalhe", escuro)
	m.encher(V.c(10, 3, 9), V.c(1, 6, 1), "detalhe", escuro)
	m.encher(V.c(10, 9, 8), V.c(1, 1, 4), "metal", ferro)
	for ix: int in [3, 6]:
		m.encher(V.c(ix, 2, 11), V.c(1, 1, 1), "metal", ferro.darkened(0.2))
		m.encher(V.c(ix, 0, 11), V.c(1, 2, 1), "metal", ferro)
		m.encher(V.c(ix - 1, 0, 11), V.c(1, 1, 1), "metal", ferro)
	V.alcas(m, escuro, escuro.darkened(0.3))


static func _asas_brilho(m: MontadorVoxel, id: String) -> void:
	## Asinhas de fada lilás no lugar da mochila: par de cima maior e par de
	## baixo menor, nervura escura, borda clara e pontos cintilantes acesos.
	var base := V.cor(id, "base")
	var brilho := V.cor(id, "brilho")
	m.esvaziar(V.c(0, 3, 7), V.c(10, 10, 5))
	m.encher(V.c(4, 5, 7), V.c(2, 7, 2), "detalhe", base.darkened(0.2))
	for lado: int in [-1, 1]:
		for u in range(1, 9):
			var x: int = 4 - u if lado < 0 else 5 + u
			var baixo: int = 8 + int(u / 3.0)
			var alto: int = mini(10 + u, 17 - maxi(0, u - 6) * 2)
			for y in range(baixo, alto + 1):
				var borda: bool = y == alto or u == 8
				m.encher(
					V.c(x, y, 8), Vector3i.ONE, "detalhe", base.lightened(0.15) if borda else base
				)
			if u <= 5:
				for y in range(2 + int(u / 2.0), 8):
					m.encher(V.c(x, y, 8), Vector3i.ONE, "detalhe", base.darkened(0.04))
			m.pintar(V.c(x, 9 + int(u * 0.6), 8), V.c(1, 1, 1), base.darkened(0.25))
		for p: Vector2i in [Vector2i(3, 12), Vector2i(6, 15), Vector2i(7, 11), Vector2i(2, 5)]:
			var x: int = 4 - p.x if lado < 0 else 5 + p.x
			m.encher(V.c(x, p.y, 8), Vector3i.ONE, "olhos", brilho)


# --- acessórios de tronco -----------------------------------------------------


static func _cachecol(m: MontadorVoxel, id: String) -> void:
	## Cachecol listrado de vermelho e branco em volta do pescoço, com uma
	## ponta comprida caída no peito e franja.
	var base := V.cor(id, "base")
	var listra := V.cor(id, "listra")
	_volta_cachecol(m, base, listra)
	for y in range(3, 12):
		m.encher(V.c(6, y, -3), V.c(2, 1, 1), "detalhe", listra if y % 3 == 0 else base)
	for x: int in [6, 7]:
		m.encher(V.c(x, 2, -3), V.c(1, 1, 1), "detalhe", listra)
	m.encher(V.c(2, 7, -3), V.c(2, 5, 1), "detalhe", base.darkened(0.08))
	m.pintar(V.c(2, 9, -3), V.c(2, 1, 1), listra)


static func _cachecol_vento(m: MontadorVoxel, id: String) -> void:
	## Cachecol branco comprido: volta no pescoço, uma ponta curta na frente e
	## a outra longa esvoaçando para trás, ondulando.
	var base := V.cor(id, "base")
	_volta_cachecol(m, base, base.darkened(0.06))
	m.encher(V.c(2, 6, -3), V.c(2, 6, 1), "detalhe", base)
	m.pintar(V.c(2, 6, -3), V.c(2, 1, 1), base.darkened(0.12))
	for i in range(0, 14):
		var x: int = 6 + int(round(sin(i * 0.8) * 1.5))
		var y: int = 13 - int(i / 3.0) + int(round(sin(i * 0.6)))
		var tom := base if i % 2 == 0 else base.darkened(0.07)
		m.encher(V.c(x, maxi(y, 13 if i < 4 else 9), 8 + i), V.c(2, 1, 1), "detalhe", tom)


static func _volta_cachecol(m: MontadorVoxel, base: Color, listra: Color) -> void:
	m.encher(V.c(0, 12, -2), V.c(10, 2, 2), "detalhe", base)
	m.encher(V.c(0, 12, 6), V.c(10, 2, 2), "detalhe", base)
	V.recobrir(m, V.c(0, 12, 0), V.c(10, 2, 6), "detalhe", base)
	for x in range(0, 10, 2):
		m.pintar(V.c(x, 12, -2), V.c(1, 2, 2), listra)
		m.pintar(V.c(x, 12, 6), V.c(1, 2, 2), listra)
	for z in range(0, 6, 2):
		m.pintar(V.c(0, 12, z), V.c(1, 2, 1), listra)
		m.pintar(V.c(9, 12, z), V.c(1, 2, 1), listra)


static func _amuleto(m: MontadorVoxel, id: String) -> void:
	## Colar de corrente dourada em V até o meio do peito com uma pedra rosa
	## acesa num engaste dourado.
	var ouro := V.cor(id, "base")
	var pedra := V.cor(id, "pedra")
	for p: Vector2i in [Vector2i(3, 12), Vector2i(3, 11), Vector2i(3, 10), Vector2i(4, 9)]:
		m.encher(V.c(p.x, p.y, -2), Vector3i.ONE, "detalhe", ouro)
		m.encher(V.c(9 - p.x, p.y, -2), Vector3i.ONE, "detalhe", ouro)
	m.encher(V.c(4, 5, -2), V.c(2, 4, 1), "detalhe", ouro)
	m.encher(V.c(4, 5, -3), V.c(2, 3, 1), "detalhe", ouro.darkened(0.1))
	m.encher(V.c(4, 6, -4), V.c(2, 2, 1), "olhos", pedra)
	m.placa("olhos", Vector3(4.6, 7.5, -4.0 - F), N_FRENTE, Vector2(0.45, 0.45), Color.WHITE)


static func _rede_insetos(m: MontadorVoxel, id: String) -> void:
	## Rede de caçar insetos presa nas costas: cabo longo de madeira na
	## diagonal, aro acima do ombro direito com a rede branca em trama, e a
	## alça transversal no peito.
	var cabo := V.cor(id, "cabo")
	var rede := V.cor(id, "rede")
	for t in range(0, 19):
		var x: int = -1 + int(round(t * 12.0 / 18.0))
		m.encher(V.c(x, -2 + t, 12), Vector3i.ONE, "detalhe", cabo)
	var centro := Vector2(14.0, 21.0)
	for x in range(9, 20):
		for y in range(16, 27):
			var d := Vector2(x + 0.5, y + 0.5).distance_to(centro)
			if d >= 3.2 and d <= 4.3:
				m.encher(V.c(x, y, 12), Vector3i.ONE, "detalhe", cabo.darkened(0.15))
			elif d < 3.2 and (x + y) % 2 == 0:
				m.encher(V.c(x, y, 12), Vector3i.ONE, "detalhe", rede)
				if d < 2.0:
					m.encher(V.c(x, y, 13), Vector3i.ONE, "detalhe", rede.darkened(0.08))
	for t in range(0, 6):
		m.encher(V.c(1 + t, 12 - t * 2, -2), V.c(1, 2, 1), "detalhe", cabo.darkened(0.35))


static func _lanterna_espiritos(m: MontadorVoxel, id: String) -> void:
	## Lanterna cinza presa ao cinto na frente do quadril direito: gancho,
	## tampa, armação com janelas e a chama azul acesa dentro.
	var base := V.cor(id, "base")
	var chama := V.cor(id, "chama")
	m.encher(V.c(8, -1, -2), V.c(1, 3, 1), "metal", base.darkened(0.2))
	m.encher(V.c(8, -1, -3), V.c(1, 1, 1), "metal", base.darkened(0.2))
	m.encher(V.c(7, -2, -5), V.c(3, 1, 3), "metal", base.darkened(0.1))
	m.encher(V.c(8, -1, -4), V.c(1, 1, 1), "metal", base)
	m.encher(V.c(7, -6, -5), V.c(3, 4, 3), "metal", base)
	m.encher(V.c(8, -5, -5), V.c(1, 2, 1), "olhos", chama)
	m.encher(V.c(7, -5, -4), V.c(1, 2, 1), "olhos", chama.lightened(0.2))
	m.encher(V.c(9, -5, -4), V.c(1, 2, 1), "olhos", chama.lightened(0.2))
	m.encher(V.c(8, -5, -3), V.c(1, 2, 1), "olhos", chama)
	m.encher(V.c(7, -7, -5), V.c(3, 1, 3), "metal", base.darkened(0.25))
	m.placa("olhos", Vector3(8.5, -4.2, -5.0 - F), N_FRENTE, Vector2(0.4, 0.7), Color.WHITE)


# --- comuns -------------------------------------------------------------------


## Raio em pixel com o canto de cima à esquerda em (x, y), na face z.
static func _raio(m: MontadorVoxel, x: int, y: int, z: int, tom: Color) -> void:
	for linha in range(RAIO.size()):
		for coluna: int in RAIO[linha]:
			m.pintar(V.c(x + coluna, y - linha, z), V.c(1, 1, 1), tom)


## Raio na face de fora da manga (plano y/z).
static func _raio_lateral(m: MontadorVoxel, esquerdo: bool, tom: Color) -> void:
	var x: int = 0 if esquerdo else 3
	for linha in range(RAIO.size()):
		for coluna: int in RAIO[linha]:
			m.pintar(V.c(x, -1 - linha, coluna), V.c(1, 1, 1), tom)


static func _estrela(
	m: MontadorVoxel, centro: Vector3, normal: Vector3i, tom: Color, s: float
) -> void:
	m.placa("detalhe", centro, normal, Vector2(1.4, 0.35) * s, tom)
	m.placa("detalhe", centro, normal, Vector2(0.35, 1.4) * s, tom)
	var dentro := centro + Vector3(normal) * F
	m.placa("detalhe", dentro, normal, Vector2(0.7, 0.7) * s, tom.lightened(0.2))
