class_name RoupasCabeca
extends RefCounted
## Chapéus e óculos dos conjuntos dos ginásios (slots chapeu e oculos), na
## grade da cabeça de MuriloPecas: pele 9 × 9 × 9 (x/y/z 0..8, rosto em z 0),
## boné da capa nas linhas 8–11 com aba em z -5..-2, franja em z -1 nas
## linhas 6–7, olhos nas linhas 4–5 (pupilas em x 2 e 6). Quem cobre o boné
## usa RoupasVoxel.copa (1 u de folga); quem mostra o cabelo usa
## RoupasVoxel.sem_bone. Cores de data/roupas/pecas.json.

const V := preload("res://entities/characters/roupas_voxel.gd")
const N_FRENTE := Vector3i(0, 0, -1)
const N_CIMA := Vector3i(0, 1, 0)
const F: float = MuriloPecas.F
const PUPILA := Color("#1a1512")


static func desenhar(m: MontadorVoxel, id: String) -> bool:
	match id:
		"bandana_chamas":
			_bandana_chamas(m, id)
		"chapeu_marinheiro":
			_chapeu_marinheiro(m, id)
		"viseira_raio":
			_viseira_raio(m, id)
		"chapeu_palha":
			_chapeu_palha(m, id)
		"gorro_la":
			_gorro_la(m, id)
		"faixa_cabeca":
			_faixa_cabeca(m, id)
		"chapeu_explorador":
			_chapeu_explorador(m, id)
		"touca_aviador":
			_touca_aviador(m, id)
		"tiara_cristal":
			_tiara_cristal(m, id)
		"chapeu_safari":
			_chapeu_safari(m, id)
		"capuz_sombrio":
			_capuz_sombrio(m, id)
		"elmo_dragao":
			_elmo_dragao(m, id)
		"bone_aba_reta":
			_bone_aba_reta(m, id)
		"capacete_soldador":
			_capacete_soldador(m, id)
		"laco_fita":
			_laco_fita(m, id)
		_:
			return _oculos(m, id)
	return true


static func _oculos(m: MontadorVoxel, id: String) -> bool:
	match id:
		"oculos_mergulho":
			_oculos_mergulho(m, id)
		"mascara_gas":
			_mascara_gas(m, id)
		"oculos_aviador":
			_oculos_aviador(m, id)
		"oculos_redondos":
			_oculos_redondos(m, id)
		"oculos_lupa":
			_oculos_lupa(m, id)
		"oculos_escuros":
			_oculos_escuros(m, id)
		_:
			return false
	return true


# --- chapéus ------------------------------------------------------------------


static func _bandana_chamas(m: MontadorVoxel, id: String) -> void:
	## Bandana vermelha justa sobre o boné, chamas laranja subindo da barra
	## (pontas amarelas), nó atrás com duas pontas soltas.
	var base := V.cor(id, "base")
	var chama := V.cor(id, "chama")
	V.sem_aba(m)
	V.copa(m, 8, 4, base)
	var alturas: Array[int] = [1, 2, 3, 2, 1, 2, 3, 1]
	for x in range(-2, 11):
		var h: int = alturas[(x + 2) % alturas.size()]
		m.pintar(V.c(x, 8, -2), V.c(1, h, 1), chama)
		m.pintar(V.c(x, 8 + h - 1, -2), V.c(1, 1, 1), chama.lightened(0.35))
		m.pintar(V.c(x, 8, 10), V.c(1, alturas[(x + 5) % alturas.size()], 1), chama)
	for z in range(-1, 10):
		var h: int = alturas[(z + 4) % alturas.size()]
		for x: int in [-2, 10]:
			m.pintar(V.c(x, 8, z), V.c(1, h, 1), chama)
			m.pintar(V.c(x, 8 + h - 1, z), V.c(1, 1, 1), chama.lightened(0.35))
	m.encher(V.c(3, 9, 11), V.c(3, 2, 1), "detalhe", base.darkened(0.15))
	for ponta: Vector2i in [Vector2i(3, 5), Vector2i(5, 4)]:
		m.encher(V.c(ponta.x, ponta.y, 11), V.c(1, 9 - ponta.y, 1), "detalhe", base)
		m.encher(V.c(ponta.x, ponta.y, 12), V.c(1, 1, 1), "detalhe", base.darkened(0.2))


static func _chapeu_marinheiro(m: MontadorVoxel, id: String) -> void:
	## Chapéu branco de copa redonda, aba virada para cima em volta e faixa
	## azul-marinho com uma âncora na frente.
	var base := V.cor(id, "base")
	var faixa := V.cor(id, "faixa")
	V.sem_aba(m)
	m.encher(V.c(-3, 8, -3), V.c(15, 2, 15), "detalhe", base.darkened(0.04))
	m.esvaziar(V.c(-3, 8, -3), V.c(1, 2, 1))
	m.esvaziar(V.c(11, 8, -3), V.c(1, 2, 1))
	m.esvaziar(V.c(-3, 8, 11), V.c(1, 2, 1))
	m.esvaziar(V.c(11, 8, 11), V.c(1, 2, 1))
	V.copa(m, 10, 2, base)
	m.encher(V.c(1, 13, 1), V.c(7, 1, 7), "detalhe", base.lightened(0.05))
	V.anel_cabeca(m, 10, 1, faixa)
	m.pintar(V.c(-3, 9, -3), V.c(15, 1, 15), base)
	for p: Array in [
		[Vector2(4.5, 10.7), Vector2(0.3, 1.4)], [Vector2(4.5, 11.2), Vector2(1.0, 0.25)]
	]:
		m.placa("detalhe", Vector3(p[0].x, p[0].y, -3.0 - F), N_FRENTE, p[1], base)
	m.placa("detalhe", Vector3(4.5, 9.4, -3.0 - F), N_FRENTE, Vector2(1.4, 0.3), faixa)
	m.placa("detalhe", Vector3(4.5, 9.8, -3.0 - F), N_FRENTE, Vector2(0.3, 0.9), faixa)


static func _viseira_raio(m: MontadorVoxel, id: String) -> void:
	## Viseira amarela: faixa em volta da cabeça (o cabelo aparece por cima),
	## pala longa e curva, raio preto na pala e na frente da faixa.
	var base := V.cor(id, "base")
	var raio := V.cor(id, "raio")
	V.sem_bone(m)
	V.anel_cabeca(m, 8, 2, base)
	m.encher(V.c(-1, 8, -7), V.c(11, 1, 5), "detalhe", base)
	m.pintar(V.c(-1, 8, -7), V.c(11, 1, 1), base.darkened(0.15))
	for canto: Vector2i in [Vector2i(-1, -7), Vector2i(9, -7)]:
		m.esvaziar(V.c(canto.x, 8, canto.y), V.c(1, 1, 2))
	for celula: Vector2i in [
		Vector2i(5, -3),
		Vector2i(4, -4),
		Vector2i(5, -4),
		Vector2i(3, -5),
		Vector2i(4, -5),
		Vector2i(5, -5),
		Vector2i(4, -6),
		Vector2i(3, -6),
		Vector2i(3, -7)
	]:
		m.pintar(V.c(celula.x, 8, celula.y), V.c(1, 1, 1), raio)
	m.placa("detalhe", Vector3(5.0, 9.6, -2.0 - F), N_FRENTE, Vector2(0.5, 0.8), raio)
	m.placa("detalhe", Vector3(4.5, 9.0, -2.0 - F), N_FRENTE, Vector2(1.4, 0.3), raio)
	m.placa("detalhe", Vector3(4.0, 8.4, -2.0 - F), N_FRENTE, Vector2(0.5, 0.8), raio)


static func _chapeu_palha(m: MontadorVoxel, id: String) -> void:
	## Chapéu de palha de aba larga trançada (xadrez claro/escuro, borda
	## desfiada), copa com faixa verde e laço do lado.
	var base := V.cor(id, "base")
	var faixa := V.cor(id, "faixa")
	V.aba_redonda(m, 8, 7.5, base, base.darkened(0.15))
	for x in range(-4, 14):
		for z in range(-4, 14):
			if not m.tem(V.c(x, 8, z)):
				continue
			if (x + z) % 2 == 0:
				m.pintar(V.c(x, 8, z), V.c(1, 1, 1), base.lightened(0.1))
			var d := Vector2(x + 0.5, z + 0.5).distance_to(Vector2(4.5, 4.5))
			if d > 6.6 and (x * 7 + z * 3) % 5 == 0:
				m.esvaziar(V.c(x, 8, z), V.c(1, 1, 1))
	V.copa(m, 9, 3, base)
	m.pintar(V.c(-2, 9, -2), V.c(13, 1, 13), faixa)
	m.encher(V.c(10, 9, 3), V.c(1, 2, 2), "detalhe", faixa.darkened(0.15))


static func _gorro_la(m: MontadorVoxel, id: String) -> void:
	## Gorro de lã azul: barra dobrada canelada, ponto de tricô alternado,
	## topo arredondado e pompom branco.
	var base := V.cor(id, "base")
	var pompom := V.cor(id, "pompom")
	V.sem_aba(m)
	V.copa(m, 8, 4, base)
	for y in range(10, 12):
		for x in range(-2, 11):
			if (x + y) % 2 == 0:
				m.pintar(V.c(x, y, -2), V.c(1, 1, 13), base.lightened(0.07))
	V.anel_cabeca(m, 8, 2, base.darkened(0.12))
	for x in range(-2, 11, 2):
		m.pintar(V.c(x, 8, -2), V.c(1, 2, 1), base.darkened(0.25))
		m.pintar(V.c(x, 8, 10), V.c(1, 2, 1), base.darkened(0.25))
	for z in range(-1, 10, 2):
		m.pintar(V.c(-2, 8, z), V.c(1, 2, 1), base.darkened(0.25))
		m.pintar(V.c(10, 8, z), V.c(1, 2, 1), base.darkened(0.25))
	m.encher(V.c(1, 13, 1), V.c(7, 1, 7), "detalhe", base.lightened(0.1))
	m.encher(V.c(3, 14, 3), V.c(3, 3, 3), "detalhe", pompom)
	for canto: Vector2i in [Vector2i(3, 3), Vector2i(5, 3), Vector2i(3, 5), Vector2i(5, 5)]:
		m.esvaziar(V.c(canto.x, 16, canto.y), V.c(1, 1, 1))
	m.pintar(V.c(3, 14, 3), V.c(3, 1, 3), pompom.darkened(0.1))


static func _faixa_cabeca(m: MontadorVoxel, id: String) -> void:
	## Faixa branca na testa (por cima da franja) com o ponto vermelho na
	## frente e nó atrás com as pontas caindo sobre a nuca.
	var base := V.cor(id, "base")
	var ponto := V.cor(id, "detalhe")
	V.sem_bone(m)
	V.anel_cabeca(m, 7, 2, base)
	m.pintar(V.c(-2, 7, -2), V.c(13, 1, 13), base.darkened(0.06))
	for tamanho: Vector2 in [Vector2(2.0, 1.0), Vector2(1.0, 2.0), Vector2(1.7, 1.7)]:
		m.placa("detalhe", Vector3(4.5, 8.0, -2.0 - F), N_FRENTE, tamanho, ponto)
	m.encher(V.c(4, 7, 11), V.c(1, 2, 1), "detalhe", base.darkened(0.1))
	m.encher(V.c(3, 3, 11), V.c(1, 4, 1), "detalhe", base)
	m.encher(V.c(5, 2, 11), V.c(1, 5, 1), "detalhe", base)
	m.encher(V.c(5, 2, 12), V.c(1, 1, 1), "detalhe", base.darkened(0.1))


static func _chapeu_explorador(m: MontadorVoxel, id: String) -> void:
	## Chapéu cáqui de aba média, copa alta com vinco no meio, faixa marrom
	## com fivela e aba caída nos lados.
	var base := V.cor(id, "base")
	var faixa := V.cor(id, "faixa")
	V.aba_redonda(m, 8, 7.0, base, base.darkened(0.15))
	for z in range(-1, 10):
		for x: int in [-4, -3, 12, 13]:
			if m.tem(V.c(x, 8, z)):
				m.esvaziar(V.c(x, 8, z), V.c(1, 1, 1))
				m.encher(V.c(x, 7, z), V.c(1, 1, 1), "detalhe", base.darkened(0.15))
	V.copa(m, 9, 3, base)
	m.esvaziar(V.c(3, 12, 0), V.c(3, 1, 9))
	m.pintar(V.c(-2, 9, -2), V.c(13, 1, 13), faixa)
	m.encher(V.c(-3, 9, 3), V.c(1, 1, 2), "metal", V.PRATA)


static func _touca_aviador(m: MontadorVoxel, id: String) -> void:
	## Touca de couro justa com costura no topo, abas das orelhas forradas de
	## pelo, debrum de pelo na testa e tira de queixo com fivela.
	var base := V.cor(id, "base")
	var pelo := V.cor(id, "pelo")
	V.sem_aba(m)
	V.copa(m, 8, 4, base)
	m.pintar(V.c(4, 8, -2), V.c(1, 5, 13), base.darkened(0.25))
	m.pintar(V.c(-2, 8, -2), V.c(13, 1, 1), pelo)
	for x: int in [-2, 10]:
		m.encher(V.c(x, 2, 1), V.c(1, 6, 7), "detalhe", base.darkened(0.08))
		m.pintar(V.c(x, 2, 1), V.c(1, 1, 7), pelo)
		m.pintar(V.c(x, 2, 1), V.c(1, 6, 1), pelo)
		var normal := Vector3i(-1 if x < 0 else 1, 0, 0)
		var xf: float = -2.0 - F if x < 0 else 11.0 + F
		m.placa("metal", Vector3(xf, 5.5, 4.5), normal, Vector2(0.5, 0.5), V.PRATA)
	m.encher(V.c(-2, 0, 4), V.c(1, 2, 1), "detalhe", base.darkened(0.3))
	m.encher(V.c(-2, 0, 3), V.c(1, 1, 1), "metal", V.PRATA)


static func _tiara_cristal(m: MontadorVoxel, id: String) -> void:
	## Tiara dourada em arco por cima do cabelo, com um cristal rosa em
	## losango no alto e duas pontas menores.
	var ouro := V.cor(id, "base")
	var cristal := V.cor(id, "cristal")
	V.sem_bone(m)
	m.encher(V.c(-2, 7, 1), V.c(1, 4, 2), "detalhe", ouro)
	m.encher(V.c(10, 7, 1), V.c(1, 4, 2), "detalhe", ouro)
	m.encher(V.c(-1, 11, 1), V.c(11, 1, 2), "detalhe", ouro)
	for x: int in [2, 6]:
		m.encher(V.c(x, 12, 1), V.c(1, 1, 1), "detalhe", ouro.lightened(0.15))
		m.encher(V.c(x, 13, 1), V.c(1, 1, 1), "detalhe", cristal.darkened(0.1))
	m.encher(V.c(4, 12, 1), V.c(1, 4, 1), "detalhe", cristal)
	m.encher(V.c(3, 13, 1), V.c(3, 2, 1), "detalhe", cristal)
	m.pintar(V.c(3, 13, 1), V.c(1, 2, 1), cristal.darkened(0.15))
	m.encher(V.c(4, 12, 0), V.c(1, 1, 1), "detalhe", ouro)
	m.placa("olhos", Vector3(4.2, 14.4, 1.0 - F), N_FRENTE, Vector2(0.5, 0.7), Color.WHITE)


static func _chapeu_safari(m: MontadorVoxel, id: String) -> void:
	## Capacete colonial verde-claro: domo em degraus com botão no topo, aba
	## inclinada para baixo nas bordas e faixa verde-escura.
	var base := V.cor(id, "base")
	var faixa := V.cor(id, "faixa")
	V.aba_redonda(m, 8, 6.0, base, base.darkened(0.08))
	for x in range(-4, 14):
		for z in range(-4, 14):
			var d := Vector2(x + 0.5, z + 0.5).distance_to(Vector2(4.5, 4.5))
			if d > 6.0 and d <= 7.5:
				m.encher(V.c(x, 7, z), V.c(1, 1, 1), "detalhe", base.darkened(0.15))
	V.copa(m, 9, 3, base)
	m.encher(V.c(1, 13, 1), V.c(7, 1, 7), "detalhe", base.lightened(0.12))
	m.encher(V.c(4, 14, 4), V.c(1, 1, 1), "detalhe", faixa)
	m.pintar(V.c(-2, 9, -2), V.c(13, 1, 13), faixa)
	for x: float in [-2.0 - F, 11.0 + F]:
		var normal := Vector3i(-1 if x < 0.0 else 1, 0, 0)
		m.placa("detalhe", Vector3(x, 11.0, 4.5), normal, Vector2(0.7, 0.7), faixa)


static func _capuz_sombrio(m: MontadorVoxel, id: String) -> void:
	## Capuz roxo-escuro em volta da cabeça, aberto no rosto (forro escuro na
	## borda), ponta caída atrás e a barra apoiada nos ombros.
	var base := V.cor(id, "base")
	var forro := base.darkened(0.5)
	V.sem_aba(m)
	m.encher(V.c(-2, 1, 11), V.c(13, 12, 1), "detalhe", base.darkened(0.1))
	m.encher(V.c(-2, 12, -2), V.c(13, 1, 13), "detalhe", base.lightened(0.06))
	for x: int in [-2, 10]:
		m.encher(V.c(x, 1, -2), V.c(1, 11, 13), "detalhe", base)
		m.pintar(V.c(x, 1, -2), V.c(1, 11, 1), forro)
	m.encher(V.c(-1, 8, -2), V.c(11, 4, 1), "detalhe", base)
	m.pintar(V.c(-1, 8, -2), V.c(11, 1, 1), forro)
	m.encher(V.c(-1, 1, 10), V.c(11, 2, 1), "detalhe", base.darkened(0.1))
	m.encher(V.c(3, 13, 5), V.c(3, 1, 7), "detalhe", base.lightened(0.04))
	m.encher(V.c(4, 14, 8), V.c(1, 1, 4), "detalhe", base)
	m.encher(V.c(4, 13, 12), V.c(1, 1, 1), "detalhe", base.darkened(0.1))
	m.pintar(V.c(-2, 1, -2), V.c(13, 1, 14), base.darkened(0.2))


static func _elmo_dragao(m: MontadorVoxel, id: String) -> void:
	## Elmo azul de escamas: casco com crista, sobrancelha saltada, protetor
	## de nariz, bochecheiras, guarda-nuca e dois chifres claros curvados
	## para trás.
	var base := V.cor(id, "base")
	var chifre := V.cor(id, "chifre")
	V.sem_aba(m)
	V.copa(m, 8, 4, base)
	for y in range(8, 12):
		for x in range(-2, 11):
			if (x + y * 2) % 3 == 0:
				m.pintar(V.c(x, y, -2), V.c(1, 1, 13), base.lightened(0.12))
	m.encher(V.c(4, 13, -1), V.c(1, 1, 11), "detalhe", base.darkened(0.25))
	m.encher(V.c(-1, 8, -3), V.c(11, 1, 1), "detalhe", base.darkened(0.25))
	m.encher(V.c(4, 5, -2), V.c(1, 3, 1), "metal", base.darkened(0.2))
	for x: int in [-2, 10]:
		m.encher(V.c(x, 2, -1), V.c(1, 6, 7), "detalhe", base.darkened(0.08))
		m.pintar(V.c(x, 2, -1), V.c(1, 1, 7), base.darkened(0.3))
	m.encher(V.c(-1, 3, 11), V.c(11, 5, 1), "detalhe", base.darkened(0.12))
	for lado: int in [-1, 1]:
		var xb: int = -3 if lado < 0 else 11
		var xp: int = -4 if lado < 0 else 12
		m.encher(V.c(xb, 10, 3), V.c(1, 2, 2), "detalhe", chifre.darkened(0.1))
		m.encher(V.c(xp, 11, 4), V.c(1, 2, 2), "detalhe", chifre)
		m.encher(V.c(xp, 13, 5), V.c(1, 1, 2), "detalhe", chifre.lightened(0.05))
		m.encher(V.c(xp, 14, 6), V.c(1, 1, 2), "detalhe", chifre.lightened(0.1))
		m.encher(V.c(xp, 15, 7), V.c(1, 1, 1), "detalhe", chifre.lightened(0.2))


static func _bone_aba_reta(m: MontadorVoxel, id: String) -> void:
	## Boné preto de aba reta e larga: painel frontal saltado com logotipo
	## vermelho, borda vermelha na aba, adesivo prateado, botão e regulador
	## vermelhos.
	var base := V.cor(id, "base")
	var detalhe := V.cor(id, "detalhe")
	m.encher(V.c(-1, 8, -1), V.c(11, 1, 11), "detalhe", detalhe)
	m.encher(V.c(-1, 9, -1), V.c(11, 3, 11), "detalhe", base)
	m.pintar(V.c(-1, 11, -1), V.c(11, 1, 11), base.lightened(0.08))
	for canto: Vector2i in [Vector2i(-1, -1), Vector2i(9, -1), Vector2i(-1, 9), Vector2i(9, 9)]:
		m.esvaziar(V.c(canto.x, 10, canto.y), V.c(1, 2, 1))
	m.encher(V.c(1, 9, -2), V.c(7, 3, 1), "detalhe", base)
	m.placa("detalhe", Vector3(4.5, 10.5, -2.0 - F), N_FRENTE, Vector2(3.4, 1.6), detalhe)
	m.placa("detalhe", Vector3(4.5, 10.5, -2.0 - F * 2.0), N_FRENTE, Vector2(2.4, 0.5), base)
	m.encher(V.c(-1, 8, -7), V.c(11, 1, 6), "detalhe", base)
	m.pintar(V.c(-1, 8, -7), V.c(11, 1, 1), detalhe)
	m.placa("detalhe", Vector3(6.6, 9.0 + F, -5.0), N_CIMA, Vector2(1.4, 1.4), V.PRATA)
	m.encher(V.c(4, 12, 4), V.c(1, 1, 1), "detalhe", detalhe)
	m.pintar(V.c(3, 8, 9), V.c(3, 1, 1), detalhe.lightened(0.15))


static func _capacete_soldador(m: MontadorVoxel, id: String) -> void:
	## Capacete cinza de soldador com a máscara levantada na testa: placa
	## grande com o visor escuro, dobradiças de metal nos lados.
	var base := V.cor(id, "base")
	var visor := V.cor(id, "visor")
	V.sem_aba(m)
	V.copa(m, 8, 4, base)
	m.encher(V.c(-1, 10, -3), V.c(11, 5, 1), "detalhe", base.darkened(0.08))
	m.encher(V.c(-1, 15, -2), V.c(11, 1, 2), "detalhe", base.darkened(0.08))
	m.encher(V.c(-1, 12, -2), V.c(11, 3, 1), "detalhe", base.darkened(0.15))
	m.pintar(V.c(-1, 10, -3), V.c(11, 1, 1), base.darkened(0.3))
	m.encher(V.c(1, 11, -4), V.c(7, 3, 1), "detalhe", base.darkened(0.25))
	m.encher(V.c(2, 12, -4), V.c(5, 1, 1), "detalhe", visor)
	m.placa("detalhe", Vector3(3.2, 12.6, -4.0 - F), N_FRENTE, Vector2(0.8, 0.3), Color.WHITE)
	for x: int in [-3, 11]:
		m.encher(V.c(x, 9, 1), V.c(1, 2, 2), "metal", V.PRATA)
		m.encher(V.c(x, 10, -2), V.c(1, 1, 3), "detalhe", base.darkened(0.2))


static func _laco_fita(m: MontadorVoxel, id: String) -> void:
	## Laço de fita rosa grande no alto da cabeça: nó no meio, duas alças
	## abertas com o miolo escuro e faixa rosa na volta da cabeça.
	var base := V.cor(id, "base")
	V.sem_bone(m)
	V.anel_cabeca(m, 8, 1, base.darkened(0.1))
	m.encher(V.c(4, 11, 3), V.c(1, 2, 2), "detalhe", base.darkened(0.15))
	for lado: int in [-1, 1]:
		var fileiras: Array = [[1, 12, 1], [2, 11, 3], [3, 11, 4], [4, 10, 5]]
		for f: Array in fileiras:
			var x: int = 4 + lado * int(f[0])
			m.encher(V.c(x, f[1], 3), V.c(1, f[2], 2), "detalhe", base)
		m.pintar(V.c(4 + lado * 2, 12, 3), V.c(1, 1, 2), base.darkened(0.25))
		m.pintar(V.c(4 + lado * 3, 12, 3), V.c(1, 2, 2), base.darkened(0.2))
		m.pintar(V.c(4 + lado * 4, 14, 3), V.c(1, 1, 2), base.lightened(0.15))
	m.encher(V.c(3, 9, 5), V.c(1, 2, 1), "detalhe", base)
	m.encher(V.c(5, 9, 5), V.c(1, 2, 1), "detalhe", base)


# --- óculos e máscaras --------------------------------------------------------


static func _oculos_mergulho(m: MontadorVoxel, id: String) -> void:
	## Máscara de mergulho azul: aro grosso das linhas 3 a 7, vidro claro
	## inteiro (pupilas desenhadas por cima), bolsa do nariz, tira em volta
	## da cabeça e snorkel preso do lado esquerdo.
	var armacao := V.cor(id, "armacao")
	var lente := V.cor(id, "lente")
	m.encher(V.c(-1, 3, -1), V.c(11, 5, 1), "detalhe", armacao.darkened(0.15))
	m.encher(V.c(-1, 3, -2), V.c(11, 5, 1), "detalhe", armacao)
	m.encher(V.c(0, 4, -2), V.c(9, 3, 1), "olhos", lente)
	m.encher(V.c(3, 2, -2), V.c(3, 1, 2), "detalhe", armacao)
	V.pupilas(m, -2.0, PUPILA)
	m.placa("olhos", Vector3(1.0, 6.3, -2.0 - F), N_FRENTE, Vector2(1.2, 0.3), Color.WHITE)
	for x: int in [-2, 10]:
		m.encher(V.c(x, 5, -1), V.c(1, 2, 12), "detalhe", armacao.darkened(0.3))
	m.encher(V.c(-1, 5, 11), V.c(11, 2, 1), "detalhe", armacao.darkened(0.3))
	m.encher(V.c(-3, 4, 4), V.c(1, 9, 1), "detalhe", armacao.lightened(0.15))
	m.encher(V.c(-3, 13, 4), V.c(1, 1, 1), "detalhe", lente.darkened(0.3))
	m.encher(V.c(-3, 3, 3), V.c(1, 1, 2), "detalhe", armacao.lightened(0.15))


static func _mascara_gas(m: MontadorVoxel, id: String) -> void:
	## Máscara de gás cinza cobrindo nariz e boca, filtro roxo redondo na
	## frente com respiros, dois filtros menores e tira atrás da cabeça.
	var base := V.cor(id, "base")
	var filtro := V.cor(id, "filtro")
	m.encher(V.c(0, 0, -1), V.c(9, 4, 1), "detalhe", base)
	m.encher(V.c(1, 0, -2), V.c(7, 3, 1), "detalhe", base.darkened(0.1))
	m.pintar(V.c(0, 3, -1), V.c(9, 1, 1), base.darkened(0.25))
	for x: int in [-1, 9]:
		m.encher(V.c(x, 0, 0), V.c(1, 3, 3), "detalhe", base.darkened(0.08))
	m.encher(V.c(3, 0, -4), V.c(3, 3, 2), "detalhe", filtro)
	for canto: Vector2i in [Vector2i(3, 0), Vector2i(5, 0), Vector2i(3, 2), Vector2i(5, 2)]:
		m.esvaziar(V.c(canto.x, canto.y, -4), V.c(1, 1, 1))
	m.pintar(V.c(3, 0, -3), V.c(3, 3, 1), filtro.darkened(0.25))
	for y: float in [0.6, 1.5, 2.4]:
		m.placa(
			"detalhe", Vector3(4.5, y, -4.0 - F), N_FRENTE, Vector2(1.6, 0.2), base.darkened(0.5)
		)
	for x: int in [0, 7]:
		m.encher(V.c(x, 0, -3), V.c(2, 2, 1), "detalhe", filtro.darkened(0.1))
	for x: int in [-2, 10]:
		m.encher(V.c(x, 3, 0), V.c(1, 1, 10), "detalhe", base.darkened(0.4))
	m.encher(V.c(-1, 3, 10), V.c(11, 1, 1), "detalhe", base.darkened(0.4))


static func _oculos_aviador(m: MontadorVoxel, id: String) -> void:
	## Óculos de aviador: lentes marrons em gota, aro e ponte dupla dourados,
	## hastes até as orelhas.
	var armacao := V.cor(id, "armacao")
	var lente := V.cor(id, "lente")
	for ix: int in [0, 5]:
		m.encher(V.c(ix, 3, -1), V.c(4, 3, 1), "detalhe", lente)
		m.esvaziar(V.c(ix + 3 if ix == 0 else ix, 3, -1), V.c(1, 1, 1))
		m.encher(V.c(ix, 6, -1), V.c(4, 1, 1), "detalhe", armacao)
		var lado: int = -1 if ix == 0 else 9
		m.encher(V.c(lado, 4, -1), V.c(1, 3, 1), "detalhe", armacao)
		m.placa(
			"detalhe", Vector3(ix + 1.2, 5.2, -1.0 - F), N_FRENTE, Vector2(0.8, 0.4), Color.WHITE
		)
	m.encher(V.c(4, 5, -1), V.c(1, 2, 1), "detalhe", armacao)
	for x: int in [-2, 10]:
		m.encher(V.c(x, 5, -1), V.c(1, 1, 6), "detalhe", armacao.darkened(0.1))


static func _oculos_redondos(m: MontadorVoxel, id: String) -> void:
	## Óculos redondos de aro preto com lentes rosadas (pupilas por cima),
	## ponte e hastes.
	var armacao := V.cor(id, "armacao")
	var lente := V.cor(id, "lente")
	for ix: int in [0, 5]:
		_aro_redondo(m, ix, armacao, lente)
	m.encher(V.c(4, 5, -1), V.c(1, 1, 1), "detalhe", armacao)
	for x: int in [-2, 10]:
		m.encher(V.c(x, 5, -1), V.c(1, 1, 6), "detalhe", armacao)
	m.encher(V.c(-1, 5, -1), V.c(1, 1, 1), "detalhe", armacao)
	m.encher(V.c(9, 5, -1), V.c(1, 1, 1), "detalhe", armacao)
	V.pupilas(m, -1.0, lente.darkened(0.75))


static func _oculos_lupa(m: MontadorVoxel, id: String) -> void:
	## Óculos de aro preto: lente comum no olho esquerdo e uma lupa grossa
	## saltada no direito, com a pupila aumentada.
	var armacao := V.cor(id, "armacao")
	var lente := V.cor(id, "lente")
	_aro_redondo(m, 0, armacao, lente)
	m.placa("olhos", Vector3(2.5, 4.9, -1.0 - F), N_FRENTE, Vector2(0.8, 1.5), PUPILA)
	m.encher(V.c(4, 2, -3), V.c(6, 6, 3), "detalhe", armacao)
	for canto: Vector2i in [Vector2i(4, 2), Vector2i(9, 2), Vector2i(4, 7), Vector2i(9, 7)]:
		m.esvaziar(V.c(canto.x, canto.y, -3), V.c(1, 1, 3))
	m.encher(V.c(5, 3, -3), V.c(4, 4, 1), "olhos", lente)
	m.esvaziar(V.c(5, 3, -2), V.c(4, 4, 2))
	m.placa("olhos", Vector3(6.6, 4.8, -3.0 - F), N_FRENTE, Vector2(1.6, 2.6), PUPILA)
	m.placa("olhos", Vector3(6.0, 5.7, -3.0 - F * 2.0), N_FRENTE, Vector2(0.7, 0.7), Color.WHITE)
	m.encher(V.c(-2, 5, -1), V.c(1, 1, 6), "detalhe", armacao)
	m.encher(V.c(-1, 5, -1), V.c(1, 1, 1), "detalhe", armacao)
	m.encher(V.c(10, 5, -2), V.c(1, 1, 7), "detalhe", armacao)


static func _oculos_escuros(m: MontadorVoxel, id: String) -> void:
	## Óculos escuros largos: barra grossa em cima, lentes escuras com
	## reflexo, ponte e hastes pretas.
	var armacao := V.cor(id, "armacao")
	var lente := V.cor(id, "lente")
	m.encher(V.c(-1, 6, -1), V.c(11, 1, 1), "detalhe", armacao)
	for ix: int in [0, 5]:
		m.encher(V.c(ix, 4, -1), V.c(4, 2, 1), "detalhe", lente)
		m.encher(V.c(ix + 1, 3, -1), V.c(2, 1, 1), "detalhe", lente)
		m.placa(
			"olhos", Vector3(ix + 1.0, 5.5, -1.0 - F), N_FRENTE, Vector2(0.5, 0.25), Color.WHITE
		)
		m.placa(
			"olhos", Vector3(ix + 1.6, 5.1, -1.0 - F), N_FRENTE, Vector2(0.3, 0.25), Color.WHITE
		)
	m.encher(V.c(4, 5, -1), V.c(1, 1, 1), "detalhe", armacao)
	m.encher(V.c(-1, 4, -1), V.c(1, 2, 1), "detalhe", armacao)
	m.encher(V.c(9, 4, -1), V.c(1, 2, 1), "detalhe", armacao)
	for x: int in [-2, 10]:
		m.encher(V.c(x, 6, -1), V.c(1, 1, 6), "detalhe", armacao)


## Aro redondo 4 × 4 (octógono) em z -1 a partir de x `ix`, lente 2 × 2.
static func _aro_redondo(m: MontadorVoxel, ix: int, armacao: Color, lente: Color) -> void:
	m.encher(V.c(ix, 3, -1), V.c(4, 4, 1), "detalhe", armacao)
	for canto: Vector2i in [
		Vector2i(ix, 3), Vector2i(ix + 3, 3), Vector2i(ix, 6), Vector2i(ix + 3, 6)
	]:
		m.esvaziar(V.c(canto.x, canto.y, -1), V.c(1, 1, 1))
	m.encher(V.c(ix + 1, 4, -1), V.c(2, 2, 1), "olhos", lente)
