class_name PortalZona
extends RefCounted
## Portal temático das zonas (Consolidação 2, F-008; Anexo 2, 4.5): guarita de
## LARGURA x PROFUNDIDADE em volta do portão do muro, com duas torres de
## GUARITA x GUARITA, o emblema do tema no painel sobre o vão (frente e
## costas), a coroa das torres do tema (KitTorres) e lanternas. As paredes usam
## o "muro" do tema da zona seguinte. As células do portão (vão de
## largura_portao x altura_portao no plano do muro) ficam livres: o portão do
## mundo continua o mesmo.
## Coordenadas locais: x 0..LARGURA-1 ao longo do muro, z 0..PROFUNDIDADE-1
## (o muro passa em z = Z_MURO), y 0 = chão. No mundo de teste (MundoTeste) fica
## no pátio de reserva. F-036: no mundo real cada zona 2..18 tem o portal dela
## no muro de entrada (muro n-1, n = 1..17), com o tema da zona que o muro dá
## acesso: o ginásio gera a guarita no pátio de reserva (a mesma do mundo de
## teste, com as peças próprias do tipo), as peças saem do prédio e vão para o
## muro (blocos_do_muro); o WorldGenerator aplaina o chão e as põe.

const LARGURA: int = 15
const PROFUNDIDADE: int = 12
const GUARITA: int = 5
const Z_MURO: int = 6
const TOPO_TORRE: int = 11
## Raio do emblema do painel (o de raio 2 não tem metade colorida).
const RAIO_EMBLEMA: int = 3
const LARGURA_PORTAO: int = 5
const ALTURA_PORTAO: int = 4
const MURO_PADRAO: int = 31
const COROA_PADRAO: String = "ameias"
## Pátio de reserva do prédio onde o portal é gerado (o mesmo do mundo de teste).
const PATIO := Rect2i(6, 160, LARGURA, PROFUNDIDADE)
## Peças do tipo que passam da guarita (estátuas, plumas) e saem junto.
const FOLGA_PECAS: int = 3
## Rampa de terreno em volta da guarita, até o relevo natural (WorldGenerator).
const RAMPA: int = 6
## Último muro com portal (o 18 fecha a jornada, sem portão).
const ULTIMO_MURO: int = 17
static var _cache_muro: Dictionary = {}  ## n -> {chave: Dictionary de blocos}


## Registra o gerador de ambiente "portal_zona" (mundo de teste e muros).
static func registrar() -> void:
	TemaGinasio.registrar_gerador("portal_zona", ambiente)


## Esquece os portais já montados nos muros.
static func limpar_cache() -> void:
	_cache_muro.clear()


## Ambiente "portal_zona" no pátio de reserva (para a planta do tipo gerar).
static func ambiente_do_patio() -> Dictionary:
	return {
		"tipo": "portal_zona",
		"gerador": "portal_zona",
		"x": [PATIO.position.x, PATIO.end.x - 1],
		"z": [PATIO.position.y, PATIO.end.y - 1],
	}


## Tira do mapa do prédio (coordenadas da planta, piso do pátio em y = elevacao)
## o que o pátio do portal gerou e devolve em coordenadas locais da guarita
## (x 0.., z 0.., y 0 = chão). O que é do pátio (aterro abaixo do piso e o piso
## em volta da guarita) fica no prédio.
static func extrair(mapa: Dictionary, elevacao: int) -> Dictionary:
	var area := PATIO.grow(FOLGA_PECAS)
	var local: Dictionary = {}
	for pos: Vector3i in mapa.keys():
		var y := pos.y - elevacao
		if y < 0 or not area.has_point(Vector2i(pos.x, pos.z)):
			continue
		var lx := pos.x - PATIO.position.x
		var lz := pos.z - PATIO.position.y
		var na_guarita := lx >= 0 and lx < LARGURA and lz >= 0 and lz < PROFUNDIDADE
		if y == 0 and not na_guarita:
			continue
		local[Vector3i(lx, y, lz)] = mapa[pos]
		mapa.erase(pos)
	return local


## Muro n (1..17) tem portal no mundo real (F-036).
static func tem_no_muro(n: int) -> bool:
	return Zonas.monumental_implantado() and n >= 1 and n <= ULTIMO_MURO


## Tipo (tema) do portal do muro n: o da zona que ele dá acesso.
static func tipo_do_muro(n: int) -> String:
	return Zonas.tipo_da_zona(n + 1)


## Coluna x do canto da guarita no muro (o vão fica sobre o portão do mundo).
static func x_no_muro() -> int:
	var faixa: Array = Zonas.divisa()["portao_x"]
	return int(faixa[0]) - (LARGURA - LARGURA_PORTAO) / 2


## Posição do mundo (x, y relativo ao piso, z) de uma peça local da guarita no
## muro n. A frente (z local pequeno) olha para o sul, de onde se chega.
static func no_mundo(n: int, local: Vector3i) -> Vector3i:
	return Vector3i(x_no_muro() + local.x, local.y, Zonas.z_da_divisa(n) + Z_MURO - local.z)


## Retângulo de colunas (x, z do mundo) da guarita no muro n, sem as peças.
static func area_no_muro(n: int) -> Rect2i:
	var z := Zonas.z_da_divisa(n)
	return Rect2i(x_no_muro(), z - (PROFUNDIDADE - 1 - Z_MURO), LARGURA, PROFUNDIDADE)


## Blocos do portal do muro n no mundo (x, y relativo ao piso, z) -> id. Vazio
## sem portal. O vão do portão fica livre.
static func blocos_do_muro(n: int) -> Dictionary:
	if not tem_no_muro(n):
		return {}
	var tipo := tipo_do_muro(n)
	var chave := "%s@%d" % [tipo, Zonas.z_da_divisa(n)]
	if not _cache_muro.has(chave):
		var mundo: Dictionary = {}
		var local := PlantaGinasio.portal_do_tipo(tipo)
		for p: Vector3i in local:
			mundo[no_mundo(n, p)] = local[p]
		_cache_muro[chave] = mundo
	return _cache_muro[chave]


## Gerador de ambiente (TemaGinasio): a guarita no canto do retângulo, no chão
## do prédio; o remapeamento do tema vem depois, no fim de GinasioMonumental.
static func ambiente(a: Dictionary, r: Rect2i, m: Dictionary, _elevacao: int) -> void:
	var local := _desenhar(GinasioMonumental.tema_atual(), a.get("portal", {}))
	for p: Vector3i in local:
		m[Vector3i(r.position.x + p.x, p.y, r.position.y + p.z)] = local[p]


## Guarita pronta, com as cores do emblema e o remapeamento de materiais do
## tema. opcoes: "muro" (id), "coroa" (nome do KitTorres), "largura_portao".
static func gerar(tema: Dictionary, opcoes: Dictionary = {}) -> Dictionary:
	var m: Dictionary = {}
	GinasioMonumental.com_tema(tema, func() -> void: m.merge(_desenhar(tema, opcoes), true))
	TemaGinasio.remapear(tema, m)
	return m


## Células do vão do portão (livres), no plano z = Z_MURO.
static func celulas_do_portao(opcoes: Dictionary = {}) -> Array[Vector3i]:
	var largura := int(opcoes.get("largura_portao", LARGURA_PORTAO))
	var x0 := (LARGURA - largura) / 2
	var celulas: Array[Vector3i] = []
	for x in range(x0, x0 + largura):
		for y in range(1, ALTURA_PORTAO + 1):
			celulas.append(Vector3i(x, y, Z_MURO))
	return celulas


static func muro(tema: Dictionary, opcoes: Dictionary = {}) -> int:
	if opcoes.has("muro"):
		return int(opcoes["muro"])
	if tema.has("muro"):
		return int(tema["muro"])
	return MURO_PADRAO


static func coroa(tema: Dictionary, opcoes: Dictionary = {}) -> String:
	var nome := String(opcoes.get("coroa", ""))
	if nome == "":
		nome = String((tema.get("geradores", {}) as Dictionary).get("torre", ""))
	return nome if KitTorres.GERADORES.has(nome) else COROA_PADRAO


static func _desenhar(tema: Dictionary, opcoes: Dictionary) -> Dictionary:
	var m: Dictionary = {}
	var id_muro := muro(tema, opcoes)
	var vao := celulas_do_portao(opcoes)
	var x_vao0 := vao[0].x
	var x_vao1 := vao[vao.size() - 1].x
	## Chão: pedra escura com o caminho claro passando pelo vão.
	for x in range(LARGURA):
		for z in range(PROFUNDIDADE):
			var caminho := x >= x_vao0 and x <= x_vao1
			m[Vector3i(x, 0, z)] = GinasioMonumental.CLARA if caminho else GinasioMonumental.ESCURA
	var z0 := Z_MURO - GUARITA / 2
	var torres: Array[Rect2i] = [
		Rect2i(0, z0, GUARITA, GUARITA), Rect2i(LARGURA - GUARITA, z0, GUARITA, GUARITA)
	]
	for t: Rect2i in torres:
		_torre(m, t, id_muro)
		KitTorres.coroa(coroa(tema, opcoes), m, t, TOPO_TORRE + 1)
	## Arco e painel sobre o vão (3 de espessura), com o emblema nas duas faces.
	for x in range(GUARITA, LARGURA - GUARITA):
		for z in range(Z_MURO - 1, Z_MURO + 2):
			for y in range(ALTURA_PORTAO + 1, TOPO_TORRE + 1):
				var friso := y == ALTURA_PORTAO + 1 or y == TOPO_TORRE
				m[Vector3i(x, y, z)] = GinasioMonumental.CLARA if friso else id_muro
	var cx := LARGURA / 2
	var cy := ALTURA_PORTAO + 1 + RAIO_EMBLEMA
	GinasioMonumental.emblema_em_pe(m, cx, cy, Z_MURO - 2, RAIO_EMBLEMA)
	GinasioMonumental.emblema_em_pe(m, cx, cy, Z_MURO + 2, RAIO_EMBLEMA)
	for x in range(GUARITA - 1, LARGURA - GUARITA + 1):
		m[Vector3i(x, TOPO_TORRE + 1, Z_MURO - 2)] = GinasioMonumental.FAIXA
		m[Vector3i(x, TOPO_TORRE + 1, Z_MURO + 2)] = GinasioMonumental.FAIXA
	## Postes de lanterna na frente e atrás, de cada lado do caminho.
	for z: int in [0, PROFUNDIDADE - 1]:
		for x: int in [x_vao0 - 1, x_vao1 + 1]:
			m[Vector3i(x, 1, z)] = GinasioMonumental.CERCA
			m[Vector3i(x, 2, z)] = GinasioMonumental.LANTERNA
	for p: Vector3i in vao:
		m.erase(p)
	return m


## Torre da guarita: oca, cantos e cintas de pedra clara, muro do tema,
## seteira acesa nas faces e lanternas nas quinas de fora.
static func _torre(m: Dictionary, r: Rect2i, id_muro: int) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	var cx := (x0 + x1) / 2
	var cz := (z0 + z1) / 2
	for y in range(1, TOPO_TORRE + 1):
		for x in range(x0, x1 + 1):
			for z in range(z0, z1 + 1):
				if x != x0 and x != x1 and z != z0 and z != z1:
					continue
				var canto := (x == x0 or x == x1) and (z == z0 or z == z1)
				var id := id_muro
				if canto or y == 1 or y == ALTURA_PORTAO + 1 or y == TOPO_TORRE:
					id = GinasioMonumental.CLARA
				elif (x == cx or z == cz) and (y == 3 or y == 7 or y == 8):
					id = GinasioMonumental.JANELA
				m[Vector3i(x, y, z)] = id
	for canto: Vector2i in [
		Vector2i(x0, z0 - 1), Vector2i(x1, z0 - 1), Vector2i(x0, z1 + 1), Vector2i(x1, z1 + 1)
	]:
		m[Vector3i(canto.x, 3, canto.y)] = GinasioMonumental.LANTERNA
