class_name RoupasExtremidades
extends RefCounted
## Calças, calçados e acessórios de braço dos conjuntos dos ginásios. Grade da
## perna de MuriloPecas: jeans 5 × 14 × 5 (x 0..4, y -13..0, z 0..4) com a
## barra dobrada em z -1 e no lado de fora (x -1 na esquerda, 5 na direita)
## nas linhas -13..-12; tênis nas linhas -16..-14 (cadarços em placas em
## z -1,06). Grade do braço: antebraço y -10..-5, mão y -14..-11. O lado de
## dentro (que encosta na outra perna/no tronco) nunca cresce.

const V := preload("res://entities/characters/roupas_voxel.gd")
const N_FRENTE := Vector3i(0, 0, -1)
const N_CIMA := Vector3i(0, 1, 0)
const F: float = MuriloPecas.F
const PELE := Color(0.93, 0.93, 0.93)


static func desenhar(m: MontadorVoxel, id: String, parte: String, esquerdo: bool) -> bool:
	if parte == "braco":
		return _bracos(m, id, esquerdo)
	if parte != "perna":
		return false
	match id:
		"calca_kimono":
			_calca_kimono(m, id, esquerdo)
		"bermuda_cargo":
			_bermuda_cargo(m, id, esquerdo)
		"calca_rasgada":
			_calca_rasgada(m, id, esquerdo)
		"botas_antichama":
			_botas_antichama(m, id, esquerdo)
		"sandalias_aquaticas":
			_sandalias_aquaticas(m, id)
		"tenis_isolante":
			_tenis_isolante(m, id)
		"galochas":
			_galochas(m, id, esquerdo)
		"botas_neve":
			_botas_neve(m, id, esquerdo)
		"botas_borracha":
			_botas_borracha(m, id, esquerdo)
		"botas_trilha":
			_botas_trilha(m, id, esquerdo)
		"botas_veludo":
			_botas_veludo(m, id, esquerdo)
		"botas_escamas":
			_botas_escamas(m, id, esquerdo)
		"botas_aco":
			_botas_aco(m, id, esquerdo)
		"sapatilhas":
			_sapatilhas(m, id)
		_:
			return false
	return true


static func _bracos(m: MontadorVoxel, id: String, esquerdo: bool) -> bool:
	match id:
		"luvas_termicas":
			_luvas_termicas(m, id, esquerdo)
		"luvas_jardim":
			_luvas_jardim(m, id, esquerdo)
		"luvas_borracha":
			_luvas_borracha(m, id, esquerdo)
		"munhequeiras":
			_munhequeiras(m, id, esquerdo)
		"braceletes_garra":
			_braceletes_garra(m, id, esquerdo)
		_:
			return false
	return true


# --- calças -------------------------------------------------------------------


static func _calca_kimono(m: MontadorVoxel, id: String, esquerda: bool) -> void:
	## Calça branca larga de quimono: alarga para fora e para a frente da
	## coxa para baixo, vinco na frente, dentro e trás mais escuros.
	var base := V.cor(id, "base")
	var fora_ext: int = -1 if esquerda else 5
	var dentro: int = 4 if esquerda else 0
	V.recobrir(m, V.c(-1, -13, -1), V.c(7, 14, 6), "detalhe", base)
	m.encher(V.c(fora_ext, -11, 0), V.c(1, 11, 5), "detalhe", base.darkened(0.04))
	m.encher(V.c(0, -11, -1), V.c(5, 7, 1), "detalhe", base)
	m.pintar(V.c(-1, -13, 4), V.c(7, 14, 1), base.darkened(0.1))
	m.pintar(V.c(dentro, -13, -1), V.c(1, 14, 6), base.darkened(0.14))
	m.pintar(V.c(-1, -13, -1), V.c(7, 1, 6), base.darkened(0.08))
	m.pintar(V.c(-1, 0, -1), V.c(7, 1, 6), base.darkened(0.06))
	m.placa(
		"detalhe", Vector3(2.5, -7.5, -1.0 - F), N_FRENTE, Vector2(0.2, 11.0), base.darkened(0.2)
	)


static func _bermuda_cargo(m: MontadorVoxel, id: String, esquerda: bool) -> void:
	## Bermuda cáqui até acima do joelho, barra virada, bolso lateral com
	## lapela e botão; a perna aparece abaixo (pele) até o tênis.
	var base := V.cor(id, "base")
	var bolso := V.cor(id, "bolso")
	var fora_ext: int = -1 if esquerda else 5
	var x0: int = -1 if esquerda else 0
	m.esvaziar(V.c(0, -13, -1), V.c(5, 2, 1))
	m.esvaziar(V.c(fora_ext, -13, 0), V.c(1, 2, 5))
	V.recobrir(m, V.c(0, -13, 0), V.c(5, 7, 5), "pele", PELE)
	V.recobrir(m, V.c(0, -6, 0), V.c(5, 7, 5), "detalhe", base)
	m.pintar(V.c(0, -6, 4), V.c(5, 7, 1), base.darkened(0.1))
	m.encher(V.c(x0, -6, -1), V.c(6, 1, 7), "detalhe", base.darkened(0.06))
	m.encher(V.c(fora_ext, -5, 1), V.c(1, 4, 3), "detalhe", bolso)
	m.pintar(V.c(fora_ext, -2, 1), V.c(1, 1, 3), bolso.darkened(0.25))
	var xf: float = -1.0 - F if esquerda else 6.0 + F
	var normal := Vector3i(-1 if esquerda else 1, 0, 0)
	m.placa("detalhe", Vector3(xf, -2.5, 2.5), normal, Vector2(0.5, 0.5), bolso.lightened(0.3))
	m.encher(V.c(1, -1, -1), V.c(2, 1, 1), "detalhe", bolso)


static func _calca_rasgada(m: MontadorVoxel, id: String, esquerda: bool) -> void:
	## Calça escura com rasgos (joelho numa perna, coxa e canela na outra)
	## mostrando a pele, fios claros na borda e corrente prateada do lado.
	var base := V.cor(id, "base")
	var fio := base.lightened(0.55)
	V.recobrir(m, V.c(-1, -13, -1), V.c(7, 14, 6), "detalhe", base)
	m.pintar(V.c(-1, -13, 4), V.c(7, 14, 1), base.darkened(0.15))
	m.pintar(V.c(4 if esquerda else 0, -13, -1), V.c(1, 14, 6), base.darkened(0.2))
	m.pintar(V.c(-1, -13, -1), V.c(7, 2, 1), base.lightened(0.08))
	var rasgos: Array = [[1, -8, 3]] if esquerda else [[1, -4, 2], [2, -11, 2]]
	for r: Array in rasgos:
		m.encher(V.c(r[0], r[1], 0), V.c(r[2], 1, 1), "pele", PELE)
		for y: float in [r[1] + 1.1, r[1] - 0.1]:
			var centro := Vector3(r[0] + r[2] / 2.0, y, -F)
			m.placa("detalhe", centro, N_FRENTE, Vector2(r[2] + 0.4, 0.18), fio)
	var xf: float = -F if esquerda else 5.0 + F
	var normal := Vector3i(-1 if esquerda else 1, 0, 0)
	for z: float in [0.6, 1.4, 2.2, 3.0, 3.8]:
		m.placa(
			"metal", Vector3(xf, -1.6 - absf(z - 2.2) * 0.6, z), normal, Vector2(0.5, 0.3), V.PRATA
		)


# --- calçados -----------------------------------------------------------------


static func _botas_antichama(m: MontadorVoxel, id: String, esquerda: bool) -> void:
	## Botas escuras de cano alto (até o meio da canela) com sola e biqueira
	## vermelhas grossas, alça de puxar atrás e costura lateral.
	var base := V.cor(id, "base")
	var sola := V.cor(id, "sola")
	V.bota(m, esquerda, -8, base, sola, "detalhe")
	var x0: int = -1 if esquerda else 0
	m.encher(V.c(x0, -15, -3), V.c(6, 1, 1), "borracha", sola)
	m.pintar(V.c(x0, -15, -2), V.c(6, 1, 1), sola)
	m.encher(V.c(2, -8, 6), V.c(1, 2, 1), "detalhe", base.darkened(0.3))
	var lado := V.lado_fora(esquerda)
	m.placa(
		"detalhe", Vector3(lado[0], -11.0, 2.0), lado[1], Vector2(0.2, 6.0), sola.lightened(0.2)
	)


static func _sandalias_aquaticas(m: MontadorVoxel, id: String) -> void:
	## Sandálias de tiras: pé à mostra (pele), sola preta grossa, tiras
	## verde-água nos dedos, no peito do pé e no calcanhar.
	var tira := V.cor(id, "base")
	var sola := V.cor(id, "sola")
	m.esvaziar(V.c(0, -16, -1), V.c(5, 3, 7))
	m.encher(V.c(0, -16, -2), V.c(5, 1, 8), "borracha", sola)
	m.encher(V.c(0, -15, -2), V.c(5, 2, 7), "pele", PELE)
	m.encher(V.c(0, -15, -1), V.c(5, 1, 1), "detalhe", tira)
	m.encher(V.c(0, -14, 1), V.c(5, 1, 1), "detalhe", tira)
	m.encher(V.c(0, -15, 1), V.c(5, 1, 1), "detalhe", tira)
	m.encher(V.c(0, -15, 4), V.c(5, 2, 1), "detalhe", tira)
	m.encher(V.c(0, -15, 5), V.c(5, 1, 1), "borracha", sola)
	for x: float in [0.9, 1.9, 2.9, 3.9]:
		m.placa(
			"pele", Vector3(x, -14.5, -2.0 - F), N_FRENTE, Vector2(0.12, 0.8), Color(0.8, 0.8, 0.8)
		)


static func _tenis_isolante(m: MontadorVoxel, id: String) -> void:
	## Tênis amarelo de sola de borracha preta bem grossa (2 u), biqueira
	## preta, cano curto e cadarços escuros.
	var base := V.cor(id, "base")
	var sola := V.cor(id, "sola")
	m.encher(V.c(0, -16, -2), V.c(5, 2, 8), "borracha", sola)
	m.encher(V.c(0, -14, -1), V.c(5, 1, 6), "detalhe", base)
	m.encher(V.c(0, -14, -2), V.c(5, 1, 1), "borracha", sola)
	m.encher(V.c(0, -13, 1), V.c(5, 1, 4), "detalhe", base)
	m.pintar(V.c(0, -13, 4), V.c(5, 1, 1), base.darkened(0.3))
	m.pintar(V.c(0, -15, -2), V.c(5, 1, 8), sola.lightened(0.2))
	for x: float in [-F, 5.0 + F]:
		var normal := Vector3i(-1 if x < 0.0 else 1, 0, 0)
		m.placa("detalhe", Vector3(x, -13.5, 1.5), normal, Vector2(3.0, 0.3), sola)


static func _galochas(m: MontadorVoxel, id: String, esquerda: bool) -> void:
	## Galochas de borracha verde lisas, cano alto com borda clara virada e
	## alça de puxar atrás, sola preta.
	var base := V.cor(id, "base")
	var sola := V.cor(id, "sola")
	V.bota(m, esquerda, -7, base, sola, "borracha")
	var x0: int = -1 if esquerda else 0
	m.encher(V.c(x0, -7, -1), V.c(6, 1, 7), "borracha", base.lightened(0.18))
	m.encher(V.c(2, -6, 5), V.c(1, 1, 1), "borracha", base.darkened(0.2))
	var lado := V.lado_fora(esquerda)
	m.placa(
		"borracha", Vector3(lado[0], -10.0, 1.0), lado[1], Vector2(0.5, 3.0), base.lightened(0.3)
	)


static func _botas_neve(m: MontadorVoxel, id: String, esquerda: bool) -> void:
	## Botas marrons forradas: cano médio com o pelo branco saltando para
	## fora no alto (fofo), sola grossa escura e cadarço.
	var base := V.cor(id, "base")
	var pelo := V.cor(id, "pelo")
	V.bota(m, esquerda, -10, base, base.darkened(0.5), "detalhe")
	var x0: int = -2 if esquerda else 0
	m.encher(V.c(x0, -10, -2), V.c(7, 2, 9), "detalhe", pelo)
	for x in range(-2, 7):
		for z in range(-2, 6):
			if (x + z) % 2 == 0:
				m.pintar(V.c(x, -9, z), V.c(1, 1, 1), pelo.darkened(0.08))
	for y: float in [-12.5, -13.5]:
		m.placa("detalhe", Vector3(2.0, y, -2.0 - F), N_FRENTE, Vector2(2.2, 0.3), pelo)


static func _botas_borracha(m: MontadorVoxel, id: String, esquerda: bool) -> void:
	## Botas de borracha roxas: cano até o meio da canela com dois frisos,
	## biqueira e sola pretas.
	var base := V.cor(id, "base")
	var sola := V.cor(id, "sola")
	V.bota(m, esquerda, -8, base, sola, "borracha")
	var x0: int = -1 if esquerda else 0
	m.encher(V.c(x0, -15, -2), V.c(6, 2, 1), "borracha", sola)
	for y: int in [-10, -11]:
		m.pintar(V.c(x0, y, -1), V.c(6, 1, 7), base.darkened(0.25))


static func _botas_trilha(m: MontadorVoxel, id: String, esquerda: bool) -> void:
	## Botas de trilha de cano médio: couro marrom, colarinho acolchoado
	## escuro, biqueira reforçada, ilhoses de metal com cadarço e sola preta
	## de cravos.
	var base := V.cor(id, "base")
	var sola := V.cor(id, "sola")
	V.bota(m, esquerda, -10, base, sola, "detalhe")
	var x0: int = -1 if esquerda else 0
	m.pintar(V.c(x0, -11, -1), V.c(6, 2, 7), base.darkened(0.35))
	m.pintar(V.c(x0, -15, -2), V.c(6, 1, 2), base.darkened(0.2))
	for x in range(x0, x0 + 6, 2):
		m.pintar(V.c(x, -16, -2), V.c(1, 1, 8), sola.lightened(0.25))
	for y: float in [-12.5, -13.5, -14.5]:
		m.placa(
			"detalhe", Vector3(2.0, y, -2.0 - F), N_FRENTE, Vector2(2.2, 0.25), sola.lightened(0.5)
		)
		for x: float in [0.8, 3.2]:
			m.placa("metal", Vector3(x, y, -2.0 - F * 2.0), N_FRENTE, Vector2(0.35, 0.35), V.PRATA)
	for y: float in [-9.5, -10.5, -11.5]:
		m.placa(
			"detalhe", Vector3(2.0, y, -1.0 - F), N_FRENTE, Vector2(2.2, 0.25), sola.lightened(0.5)
		)


static func _botas_veludo(m: MontadorVoxel, id: String, esquerda: bool) -> void:
	## Botas de veludo roxo-escuro de cano alto, barra dobrada no alto e bico
	## fino curvado para cima (passos silenciosos).
	var base := V.cor(id, "base")
	V.bota(m, esquerda, -6, base, base.darkened(0.45), "detalhe")
	var x0: int = -1 if esquerda else 0
	m.pintar(V.c(x0, -7, -1), V.c(6, 2, 7), base.lightened(0.18))
	m.encher(V.c(1, -15, -3), V.c(3, 1, 1), "detalhe", base)
	m.encher(V.c(2, -14, -4), V.c(1, 1, 2), "detalhe", base.lightened(0.1))
	m.encher(V.c(2, -16, -3), V.c(1, 1, 1), "borracha", base.darkened(0.45))


static func _botas_escamas(m: MontadorVoxel, id: String, esquerda: bool) -> void:
	## Botas azuis escamadas (fileiras alternadas claras e escuras), garras
	## claras na ponta e espinhos atrás do cano.
	var base := V.cor(id, "base")
	V.bota(m, esquerda, -9, base, base.darkened(0.45), "detalhe")
	var x0: int = -1 if esquerda else 0
	for y in range(-15, -8):
		for x in range(x0, x0 + 6):
			for z in range(-2, 6):
				if (x + z + (y % 2)) % 2 == 0:
					m.pintar(V.c(x, y, z), V.c(1, 1, 1), base.lightened(0.08))
	for x: int in [0, 2, 4]:
		m.encher(V.c(x, -16, -3), V.c(1, 1, 1), "detalhe", base.lightened(0.6))
	for y: int in [-9, -11, -13]:
		m.encher(V.c(2, y, 6), V.c(1, 1, 1), "detalhe", base.darkened(0.3))


static func _botas_aco(m: MontadorVoxel, id: String, esquerda: bool) -> void:
	## Botas de segurança escuras de cano médio com biqueira de aço saltada,
	## placa de metal na canela e rebites.
	var base := V.cor(id, "base")
	var biqueira := V.cor(id, "biqueira")
	V.bota(m, esquerda, -10, base, base.darkened(0.35), "detalhe")
	var x0: int = -1 if esquerda else 0
	m.encher(V.c(x0, -15, -3), V.c(6, 2, 2), "metal", biqueira)
	m.esvaziar(V.c(x0, -14, -3), V.c(1, 1, 1))
	m.esvaziar(V.c(x0 + 5, -14, -3), V.c(1, 1, 1))
	m.encher(V.c(1, -12, -2), V.c(3, 3, 1), "metal", biqueira.darkened(0.15))
	for x: float in [1.4, 3.6]:
		m.placa("metal", Vector3(x, -9.5, -1.0 - F), N_FRENTE, Vector2(0.4, 0.4), biqueira)


static func _sapatilhas(m: MontadorVoxel, id: String) -> void:
	## Sapatilhas rosa baixas: o peito do pé aparece (pele), tira fina por
	## cima, lacinho na ponta e sola mais escura.
	var base := V.cor(id, "base")
	m.esvaziar(V.c(0, -16, -1), V.c(5, 3, 7))
	m.encher(V.c(0, -16, -2), V.c(5, 1, 8), "borracha", base.darkened(0.3))
	m.encher(V.c(0, -15, -2), V.c(5, 1, 8), "detalhe", base)
	m.encher(V.c(0, -14, -2), V.c(5, 1, 3), "pele", PELE)
	m.encher(V.c(0, -14, 1), V.c(5, 1, 5), "detalhe", base)
	m.encher(V.c(0, -14, 0), V.c(5, 1, 1), "detalhe", base.darkened(0.1))
	m.encher(V.c(2, -15, -3), V.c(1, 1, 1), "detalhe", base.lightened(0.15))
	for x: float in [1.8, 3.2]:
		m.placa(
			"detalhe", Vector3(x, -14.5, -3.0 - F), N_FRENTE, Vector2(0.8, 0.6), base.lightened(0.1)
		)


# --- braços -------------------------------------------------------------------


static func _luvas_termicas(m: MontadorVoxel, id: String, esquerdo: bool) -> void:
	## Luvas laranja grossas (mão 1 u maior em volta), costuras acolchoadas
	## no dorso e punho preto largo.
	var base := V.cor(id, "base")
	V.luva(m, esquerdo, base, V.cor(id, "punho"), true, "detalhe")
	var x: float = -1.0 - F if esquerdo else 5.0 + F
	var normal := Vector3i(-1 if esquerdo else 1, 0, 0)
	for y: float in [-12.0, -13.5]:
		m.placa("detalhe", Vector3(x, y, 1.5), normal, Vector2(5.4, 0.2), base.darkened(0.25))


static func _luvas_jardim(m: MontadorVoxel, id: String, esquerdo: bool) -> void:
	## Luvas de lona bege com o punho verde largo e os dedos marcados.
	var base := V.cor(id, "base")
	V.luva(m, esquerdo, base, V.cor(id, "punho"), false, "detalhe")
	var x: float = -F if esquerdo else 4.0 + F
	var normal := Vector3i(-1 if esquerdo else 1, 0, 0)
	for z: float in [1.0, 2.0, 3.0]:
		m.placa("detalhe", Vector3(x, -13.5, z), normal, Vector2(0.15, 1.0), base.darkened(0.3))


static func _luvas_borracha(m: MontadorVoxel, id: String, esquerdo: bool) -> void:
	## Luvas de borracha verdes compridas até o cotovelo, com a borda
	## enrolada.
	var base := V.cor(id, "base")
	V.luva(m, esquerdo, base, base.darkened(0.1), false, "borracha")
	V.recobrir(m, V.c(0, -10, 0), V.c(4, 5, 4), "borracha", base)
	var xp: int = -1 if esquerdo else 0
	m.encher(V.c(xp, -10, -1), V.c(5, 2, 6), "borracha", base.darkened(0.06))
	m.encher(V.c(xp, -6, -1), V.c(5, 1, 6), "borracha", base.lightened(0.15))


static func _munhequeiras(m: MontadorVoxel, id: String, esquerdo: bool) -> void:
	## Munhequeiras vermelhas atoalhadas no pulso (1 u de folga), caneladas.
	var base := V.cor(id, "base")
	var xp: int = -1 if esquerdo else 0
	m.encher(V.c(xp, -10, -1), V.c(5, 3, 6), "detalhe", base)
	for x in range(xp, xp + 5, 2):
		m.pintar(V.c(x, -10, -1), V.c(1, 3, 6), base.darkened(0.15))
	m.pintar(V.c(xp, -9, -1), V.c(5, 1, 6), base.lightened(0.12))


static func _braceletes_garra(m: MontadorVoxel, id: String, esquerdo: bool) -> void:
	## Braceletes dourados largos no antebraço com três garras saltando do
	## lado de fora e rebites.
	var ouro := V.cor(id, "base")
	var xp: int = -1 if esquerdo else 0
	m.encher(V.c(xp, -8, -1), V.c(5, 3, 6), "detalhe", ouro)
	m.pintar(V.c(xp, -7, -1), V.c(5, 1, 6), ouro.darkened(0.2))
	var xg: int = -2 if esquerdo else 5
	for z: int in [0, 2, 4]:
		m.encher(V.c(xg, -7, z), V.c(1, 1, 1), "detalhe", ouro.lightened(0.25))
		m.encher(
			V.c(xg + (-1 if esquerdo else 1), -8, z), V.c(1, 1, 1), "detalhe", ouro.lightened(0.4)
		)
	for x: float in [0.5, 2.5]:
		var rebite := ouro.lightened(0.3)
		m.placa("detalhe", Vector3(x, -7.5, -1.0 - F), N_FRENTE, Vector2(0.4, 0.4), rebite)
		m.placa("detalhe", Vector3(x, -7.5, 5.0 + F), Vector3i(0, 0, 1), Vector2(0.4, 0.4), rebite)
