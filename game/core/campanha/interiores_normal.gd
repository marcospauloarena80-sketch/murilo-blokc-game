class_name InterioresNormal
extends RefCounted
## Elementos marcantes dos interiores do Ginásio Normal (ADR-054), um por sala,
## sem mudar dimensões, portas, NPCs nem a altura dos balcões: Núcleo Pokébola
## da recepção, balcão-vitrine da loja, estação de cura do Centro, parede de
## troféus do vestiário e pórtico em camadas do Portal. Coordenadas como em
## SalasNormal (y 0 = piso do prédio).


## Núcleo Pokébola da recepção: o balcão vira um anel em volta da Lia (centro
## c), que de cima é uma Pokébola — metade da frente branca e baixa (1 bloco:
## quem chega mira a Lia por cima), metade de trás vermelha com 2 blocos e
## friso aceso, postes pretos com lanterna no "equador" e o emblema no piso
## do miolo, com a Lia no botão; halo de luz no piso em volta.
static func nucleo_pokebola(m: Dictionary, c: Vector2i, raio: float) -> void:
	var alcance := int(ceil(raio))
	for dx in range(-alcance, alcance + 1):
		for dz in range(-alcance, alcance + 1):
			var d := Vector2(dx, dz).length()
			if d > raio or d <= raio - 1.0:
				continue
			var p := Vector3i(c.x + dx, 1, c.y + dz)
			if dz == 0:
				m[p] = GinasioMonumental.PRETO
				m[p + Vector3i.UP] = GinasioMonumental.LANTERNA
			elif dz < 0:
				m[p] = GinasioMonumental.BRANCO
			else:
				m[p] = GinasioMonumental.VERMELHO
				m[p + Vector3i.UP] = GinasioMonumental.FAIXA
	GinasioMonumental.emblema_deitado(m, c.x, c.y, 0, int(raio) - 1)
	## Halo de luz no piso em volta do anel (onde quem chega fica).
	for dx in range(-alcance - 2, alcance + 3):
		for dz in range(-alcance - 2, alcance + 3):
			var d := Vector2(dx, dz).length()
			if d > raio + 1.0 and d <= raio + 2.0:
				m[Vector3i(c.x + dx, 0, c.y + dz)] = GinasioMonumental.FAIXA


## Balcão-vitrine da loja (diferente do balcão da recepção): frente de 1 bloco
## com prateleiras de Poké Bolas e de poções alternadas (o Bento continua à
## vista), cabeceiras com Poké Bola acesa em pedestal escuro e luz no piso de
## quem compra. O toldo listrado fica por cima, como antes.
static func balcao_vitrine(m: Dictionary, xb: int, cz: int, frente: int) -> void:
	for z in range(cz - 5, cz + 6):
		var id := GinasioMonumental.PRATELEIRA_BOLAS
		if z % 2 != 0:
			id = GinasioMonumental.PRATELEIRA
		m[Vector3i(xb, 1, z)] = id
	for z: int in [cz - 6, cz + 6]:
		m[Vector3i(xb, 1, z)] = GinasioMonumental.ESCURA
		m[Vector3i(xb, 2, z)] = GinasioMonumental.MEDALHAO
	PadraoNormal.luz_no_piso(m, Vector2i(xb + frente, cz - 4), Vector2i(xb + frente, cz + 4), 2)


## Estação de cura do Centro (referência do Centro): atrás da Dora, banco de
## máquinas de cura com Poké Bolas acesas e a cruz por cima e friso aceso no piso;
## cruz grande vermelha e branca no piso da frente do balcão, onde quem chega
## para curar fica.
static func estacao_de_cura(m: Dictionary, x_parede: int, cz: int, x_cruz: int) -> void:
	for z in range(cz - 2, cz + 3):
		m[Vector3i(x_parede, 1, z)] = GinasioMonumental.MAQUINA_CURA
		m[Vector3i(x_parede, 2, z)] = (
			GinasioMonumental.MEDALHAO if z != cz else GinasioMonumental.CRUZ
		)
		m[Vector3i(x_parede - 1, 0, z)] = GinasioMonumental.FAIXA
	for u in range(-3, 4):
		for v in range(-3, 4):
			if absi(u) > 1 and absi(v) > 1:
				continue
			var borda := absi(u) == 3 or absi(v) == 3
			var id := GinasioMonumental.BRANCO if borda else GinasioMonumental.VERMELHO
			m[Vector3i(x_cruz + u, 0, cz + v)] = id


## Parede de troféus do vestiário no plano z (largura em x, de cx - 4 a cx + 4,
## o trecho sem armários): nichos acesos em duas prateleiras com cristais,
## âmbar e Poké Bolas acesas, moldura de friso aceso e o emblema por cima.
static func parede_de_trofeus(m: Dictionary, cx: int, z: int) -> void:
	var trofeus: Array[int] = [
		GinasioMonumental.CRISTAL, GinasioMonumental.MEDALHAO, GinasioMonumental.AMBAR
	]
	for x in range(cx - 4, cx + 5):
		var i := x - cx + 4
		m[Vector3i(x, 1, z)] = GinasioMonumental.ESCURA
		m[Vector3i(x, 2, z)] = trofeus[i % 3]
		m[Vector3i(x, 3, z)] = GinasioMonumental.TABUA
		m[Vector3i(x, 4, z)] = trofeus[(i + 1) % 3]
		m[Vector3i(x, 5, z)] = GinasioMonumental.FAIXA
	for x: int in [cx - 5, cx + 5]:
		for y in range(1, 6):
			m[Vector3i(x, y, z)] = GinasioMonumental.FAIXA
	PadraoNormal.luz_no_piso(m, Vector2i(cx - 4, z + 1), Vector2i(cx + 4, z + 1), 2)


## Pórtico em camadas do Portal da Arena (só visual; vão, grade e lógica
## iguais): anéis concêntricos em volta do vão na face da frente (friso aceso,
## vermelho, branco), pilones escalonados dos dois lados com faixas vermelhas
## e lanterna no alto e arremate de laje clara acima do pórtico.
static func portico_em_camadas(
	m: Dictionary, vao: Vector2i, hv: int, frente: int, lados: Vector2i, topo: int
) -> void:
	for camada in range(2, 4):
		var id := GinasioMonumental.VERMELHO if camada == 2 else GinasioMonumental.BRANCO
		for y in range(1, hv + camada + 1):
			m[Vector3i(vao.x - camada, y, frente)] = id
			m[Vector3i(vao.y + camada, y, frente)] = id
		for x in range(vao.x - camada, vao.y + camada + 1):
			m[Vector3i(x, hv + camada, frente)] = id
	for x0: int in [lados.x - 3, lados.y + 1]:
		for x in range(x0, x0 + 3):
			for z in range(frente, frente + 5):
				for y in range(1, topo + 1):
					var recuo := y > topo - 3 and (x == x0 or x == x0 + 2)
					if recuo:
						continue
					var id := GinasioMonumental.CLARA
					if y % 5 == 0:
						id = GinasioMonumental.VERMELHO
					elif x == x0 + 1 and z == frente and y > 2:
						id = GinasioMonumental.FAIXA
					m[Vector3i(x, y, z)] = id
		m[Vector3i(x0 + 1, topo + 1, frente + 2)] = GinasioMonumental.LANTERNA
	for x in range(vao.x - 3, vao.y + 4):
		m[Vector3i(x, topo + 1, frente)] = GinasioMonumental.CLARA_LAJE
