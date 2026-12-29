class_name PlantaGinasio
extends RefCounted
# gdlint: disable=max-file-lines
## Construção física de um ginásio a partir de data/campanha/ginasio_<tipo>.json
## (ADR-043). Plantas com "ambientes" (ADR-045) são construídas por
## GinasioMonumental; as com "salas" usam os geradores abaixo. Puro e
## determinístico, no mesmo formato do Vilarejo: lista de
## {"pos": Vector3i relativo (y 0 = piso), "id": bloco}. Cada sala da planta
## usa um gerador daqui (patio, patio_rochoso, fachada, fachada_arco,
## recepcao, divisoria, jardim, corredor, obstaculos, antessala, caverna,
## escalada, arena, fundo) com a paleta do ginásio — um ginásio novo é um JSON
## novo, não uma cópia de código. O WorldGenerator aplica por chunk; o
## GinasioFisico põe NPCs, placas e baús e abre os portões (ADR-044).
## Coordenadas relativas têm z 0 na frente; "espelhar_z" vira o prédio para a
## frente ficar no z maior do mundo (ginásio ao norte do vilarejo).

const PASTA: String = "res://data/campanha/ginasio_%s.json"
## F-036: os 17 monumentais gerados (tools/campanha/gerar_ginasios_monumentais.py)
## valem no mundo real quando Zonas.monumental_implantado(); o Normal nunca troca.
const PASTA_MONUMENTAL: String = "res://data/campanha/monumentais/ginasio_%s.json"
## Ginásios com prédio no mundo: desde o ADR-061 os 18. Normal e Pedra têm
## "origem" fixa no JSON; os da jornada ficam no fundo da zona deles, que
## depende da ordem sorteada pela semente (Zonas.origem_ginasio).
const FISICOS: Array[String] = [
	"normal",
	"rock",
	"water",
	"electric",
	"fire",
	"grass",
	"flying",
	"ice",
	"bug",
	"ground",
	"psychic",
	"ghost",
	"dragon",
	"dark",
	"fairy",
	"fighting",
	"poison",
	"steel",
]
const BAU_ID: int = 8
const PORTAO_PADRAO: int = 30  ## cerca: não se pula nem se atravessa
const ALTURA_PORTAO: int = 3
const DIRECOES: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
## ADR-055: o resgate aceita o ponto de pouso se a busca chega à mesma coluna
## até 2 níveis dele (a busca é conservadora com pulos). Um bolsão fechado
## precisa de 2 livres, então o piso alcançável mais perto fica 3 ou mais acima.
const TOLERANCIA_POUSO: int = 2
## Salas da jornada (ADR-061): faixa do meio sempre livre (|x - meio| <= 3).
const FAIXA_LIVRE: int = 3
## F-003: no prédio espelhado em z a escada virada ao norte vira a do sul e
## vice-versa (telhas em escada do ADR-054); leste e oeste não mudam.
## F-004: idem para as telhas preta (91/93) e verde (97/99) do kit.
const ESPELHO_Z: Dictionary = {62: 64, 64: 62, 91: 93, 93: 91, 97: 99, 99: 97}
## F-007: bancada do Laboratório (chave "laboratorio"): madeira escura com a
## tela por cima da primeira célula, no nível do pé do NPC.
const BANCADA_PADRAO: int = 38
const TELA_BANCADA: int = 41

static var _configs: Dictionary = {}
static var _cache_blocos: Dictionary = {}  ## tipo -> Array[Dictionary]
static var _gerando: Dictionary = {}  ## tipos com blocos() em andamento (I-001)
static var _cache_por_chunk: Dictionary = {}  ## tipo -> {Vector2i chunk: Array}
static var _lugar_da_enfermeira: Dictionary = {}  ## tipo -> Vector3i
static var _portais: Dictionary = {}  ## tipo -> peças do portal (PortalZona.extrair)
## F-036: os monumentais têm ~150 mil blocos cada; um Dictionary por bloco custa
## ~0,5 KB (1 GB com os 17 no web, que para em 2 GB). Ficam compactos: tipo ->
## {"x","y","z","id": PackedInt32Array} e, por chunk, {Vector2i: mesma forma}.
static var _compacto: Dictionary = {}
static var _compacto_por_chunk: Dictionary = {}


## Esquece plantas, blocos e buscas já calculados (a geometria, o mundo de
## teste e o modo monumental mudam o que cada tipo é).
static func limpar_caches() -> void:
	_configs.clear()
	_cache_blocos.clear()
	_cache_por_chunk.clear()
	_compacto.clear()
	_compacto_por_chunk.clear()
	_lugar_da_enfermeira.clear()
	_portais.clear()
	PortalZona.limpar_cache()


## True se o tipo usa o monumental (F-036): nunca o Normal.
static func e_monumental(tipo: String) -> bool:
	return (
		tipo != MundoTeste.LUGAR
		and Zonas.monumental_implantado()
		and FileAccess.file_exists(PASTA_MONUMENTAL % tipo)
	)


static func config(tipo: String) -> Dictionary:
	if not _configs.has(tipo):
		var teste := MundoTeste.config(tipo)  ## F-010: mundo de teste (depuração)
		if not teste.is_empty():
			_configs[tipo] = teste
			return teste
		var caminho := PASTA_MONUMENTAL % tipo if e_monumental(tipo) else PASTA % tipo
		var dados: Variant = null
		if FileAccess.file_exists(caminho):
			dados = JSON.parse_string(FileAccess.get_file_as_string(caminho))
		_configs[tipo] = dados if dados is Dictionary else {}
	return _configs[tipo]


static func origem(tipo: String) -> Vector2i:
	var c := config(tipo)
	if not c.has("origem"):
		return Zonas.origem_ginasio(tipo)
	var o: Array = c["origem"]
	## F-016: o Pedra pequeno do vale sai de lá e vai para a faixa nova da zona 2.
	return Zonas.origem_realocada(tipo, Vector2i(int(o[0]), int(o[1])))


static func tamanho(tipo: String) -> Vector2i:
	var c := config(tipo)
	return Vector2i(int(c.get("largura", 0)), int(c.get("profundidade", 0)))


## Tamanho do prédio ANTIGO (molde 41 x 70 e Pedra 27 x 36, data/campanha/
## ginasio_<tipo>.json), que a migração do save (v2 -> v3) usa para listar o
## que cai nas pegadas antigas, qualquer que seja a planta em uso (F-036).
static func tamanho_legado(tipo: String) -> Vector2i:
	var caminho := PASTA % tipo
	if not FileAccess.file_exists(caminho):
		return Vector2i.ZERO
	var dados: Variant = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	if not dados is Dictionary:
		return Vector2i.ZERO
	return Vector2i(
		int((dados as Dictionary).get("largura", 0)),
		int((dados as Dictionary).get("profundidade", 0))
	)


## Colunas x,z do mundo aplainadas para o ginásio (o retângulo inteiro).
static func dentro(tipo: String, x: int, z: int) -> bool:
	var o := origem(tipo)
	var t := tamanho(tipo)
	return x >= o.x and z >= o.y and x < o.x + t.x and z < o.y + t.y


static func dentro_de_algum(x: int, z: int) -> bool:
	for tipo: String in FISICOS:
		if dentro(tipo, x, z):
			return true
	return false


## Coluna do prédio ou da rampa de terreno dos lados e do fundo (ADR-053): o
## gerador mexe no chão das duas.
static func terreno_de_algum(x: int, z: int) -> bool:
	for tipo: String in FISICOS:
		if area_com_margem(tipo).has_point(Vector2i(x, z)):
			return true
	return false


## Tipo do ginásio cujo prédio ocupa a coluna x,z do mundo ("" = nenhum).
static func tipo_em(x: int, z: int) -> String:
	for tipo: String in FISICOS:
		if dentro(tipo, x, z):
			return tipo
	return ""


## Blocos do prédio (do piso para cima) não se quebram nem recebem blocos na
## Aventura: o caminho é pelas portas, na ordem dos treinadores (ADR-044).
static func protegido(pos: Vector3i, nivel_piso: int) -> bool:
	return pos.y >= nivel_piso and dentro_de_algum(pos.x, pos.z)


static func espelhado(tipo: String) -> bool:
	return bool(config(tipo).get("espelhar_z", false))


## z relativo (contínuo, em blocos) para o z do mundo.
static func z_mundo(tipo: String, z_rel: float) -> float:
	var o := origem(tipo)
	if espelhado(tipo):
		return float(o.y) + float(tamanho(tipo).y) - z_rel
	return float(o.y) + z_rel


## Coluna relativa (x, z) para a coluna do mundo.
static func coluna_no_mundo(tipo: String, x: int, z: int) -> Vector2i:
	var o := origem(tipo)
	var zm := o.y + z
	if espelhado(tipo):
		zm = o.y + tamanho(tipo).y - 1 - z
	return Vector2i(o.x + x, zm)


## Coluna do mundo para a relativa (inverso de coluna_no_mundo).
static func coluna_relativa(tipo: String, x: int, z: int) -> Vector2i:
	var o := origem(tipo)
	var zr := z - o.y
	if espelhado(tipo):
		zr = tamanho(tipo).y - 1 - (z - o.y)
	return Vector2i(x - o.x, zr)


## Posição no mundo dos pés de um NPC/baú da planta, dado o nível do piso.
static func no_mundo(tipo: String, rel: Array, altura: int, nivel_piso: int) -> Vector3:
	var coluna := coluna_no_mundo(tipo, int(rel[0]), int(rel[1]))
	return Vector3(float(coluna.x) + 0.5, float(nivel_piso + 1 + altura), float(coluna.y) + 0.5)


## Células (relativas) do portão de cada passagem: [{"abre": cond, "celulas": []}].
## Formato antigo: "z" e a largura da "porta"; formato "ambientes" (ADR-045):
## "x" e "z" como intervalos, para portões em paredes nos dois sentidos; "y" é
## o piso da sala (prédio sobre embasamento, ADR-046).
static func portoes(tipo: String) -> Array[Dictionary]:
	var c := config(tipo)
	## I-001: a cenografia do tema pode ajustar os portões e os baús da própria
	## configuração (ex.: M4 do Lutador) na primeira geração dos blocos; gerar
	## antes de ler os portões garante o mesmo resultado em qualquer ordem.
	if (
		c.has("ambientes")
		and not _cache_blocos.has(tipo)
		and not _compacto.has(tipo)
		and not _gerando.has(tipo)
	):
		_gerando[tipo] = true
		_garantir_blocos(tipo)
		_gerando.erase(tipo)
	var lista: Array[Dictionary] = []
	for portao: Dictionary in c.get("portoes", []):
		var xs: Array = portao.get("x", c["porta"])
		var zs: Variant = portao["z"]
		var z0 := int(zs[0]) if zs is Array else int(zs)
		var z1 := int(zs[1]) if zs is Array else int(zs)
		var celulas: Array[Vector3i] = []
		var piso := int(portao.get("y", 0))
		## "altura" opcional: a grade do Portal da arena fecha o vão inteiro (ADR-053).
		var altura := int(portao.get("altura", ALTURA_PORTAO))
		for x in range(int(xs[0]), int(xs[1]) + 1):
			for z in range(z0, z1 + 1):
				for y in range(piso + 1, piso + altura + 1):
					celulas.append(Vector3i(x, y, z))
		lista.append({"abre": String(portao["abre"]), "z": z0, "celulas": celulas})
	return lista


static func id_portao(tipo: String) -> int:
	return int((config(tipo).get("paleta", {}) as Dictionary).get("portao", PORTAO_PADRAO))


static func blocos(tipo: String) -> Array[Dictionary]:
	_garantir_blocos(tipo)
	if _cache_blocos.has(tipo):
		return _cache_blocos[tipo]
	## Monumental (F-036): a lista de Dictionary é montada na hora e não guardada.
	var lista: Array[Dictionary] = []
	var k: Dictionary = _compacto.get(tipo, {})
	var xs: PackedInt32Array = k.get("x", PackedInt32Array())
	for i in xs.size():
		lista.append({"pos": Vector3i(xs[i], k["y"][i], k["z"][i]), "id": k["id"][i]})
	return lista


## Gera os blocos do tipo uma vez (cache comum, ou compacto no monumental).
static func _garantir_blocos(tipo: String) -> void:
	if _cache_blocos.has(tipo) or _compacto.has(tipo):
		return
	var c := config(tipo)
	var lista: Array[Dictionary] = []
	if c.is_empty():
		_cache_blocos[tipo] = lista
		return
	var mapa: Dictionary = {}  ## Vector3i -> id (o último gerador vence)
	if c.has("ambientes"):
		## F-036: o monumental gera o portal do tipo no pátio de reserva (peças
		## do tema incluídas); ele sai do prédio para o muro (PortalZona).
		var ambientes: Array = c["ambientes"]
		var com_portal := e_monumental(tipo)
		if com_portal:
			PortalZona.registrar()
			ambientes.append(PortalZona.ambiente_do_patio())
		GinasioMonumental.gerar(c, mapa)
		if com_portal:
			ambientes.pop_back()
			_portais[tipo] = PortalZona.extrair(mapa, int(c.get("elevacao", 0)))
	else:
		for sala: Dictionary in c.get("salas", []):
			_gerar_sala(c, sala, mapa)
		_paredes_laterais(c, mapa)
		if bool(c.get("coberto", false)):
			_cobrir(c, mapa)
	for portao: Dictionary in portoes(String(c.get("tipo", ""))):
		for celula: Vector3i in portao["celulas"]:
			mapa[celula] = int((c["paleta"] as Dictionary).get("portao", PORTAO_PADRAO))
	for bau: Dictionary in c.get("baus", []):
		var p: Array = bau["pos"]
		var altura := int(bau.get("altura", 0))
		mapa[Vector3i(int(p[0]), 1 + altura, int(p[1]))] = BAU_ID
	var npcs: Array = c.get("npcs", []).duplicate()
	if c.has("laboratorio"):
		_bancada(c["laboratorio"], mapa)
		npcs.append(c["laboratorio"])
	for npc: Dictionary in npcs:
		## Garante o lugar do NPC livre (2 de altura) mesmo se a sala pôs algo ali.
		var p: Array = npc["pos"]
		var altura := int(npc.get("altura", 0))
		for dy in range(1, 3):
			mapa.erase(Vector3i(int(p[0]), altura + dy, int(p[1])))
	if e_monumental(tipo):
		var k := {
			"x": PackedInt32Array(),
			"y": PackedInt32Array(),
			"z": PackedInt32Array(),
			"id": PackedInt32Array()
		}
		for pos: Vector3i in mapa:
			_empilhar(k, pos, int(mapa[pos]))
		_compacto[tipo] = k
		return
	for pos: Vector3i in mapa:
		lista.append({"pos": pos, "id": mapa[pos]})
	_cache_blocos[tipo] = lista


static func _empilhar(k: Dictionary, pos: Vector3i, id: int) -> void:
	k["x"].append(pos.x)
	k["y"].append(pos.y)
	k["z"].append(pos.z)
	k["id"].append(id)


## Peças do portal temático do tipo (F-036), em coordenadas locais da guarita;
## vazio se o tipo não é monumental no mundo real.
static func portal_do_tipo(tipo: String) -> Dictionary:
	if not e_monumental(tipo):
		return {}
	blocos(tipo)
	return _portais.get(tipo, {})


## Bancada do Laboratório (F-007): "bancada" = células [x, z] no nível
## "altura" + 1; "bloco_bancada" troca a madeira; a tela fica na primeira.
static func _bancada(lab: Dictionary, mapa: Dictionary) -> void:
	var y := int(lab.get("altura", 0)) + 1
	var celulas: Array = lab.get("bancada", [])
	for cel: Array in celulas:
		mapa[Vector3i(int(cel[0]), y, int(cel[1]))] = int(lab.get("bloco_bancada", BANCADA_PADRAO))
	if not celulas.is_empty():
		var primeira: Array = celulas[0]
		mapa[Vector3i(int(primeira[0]), y + 1, int(primeira[1]))] = TELA_BANCADA


## Blocos já separados por chunk (coordenadas do mundo em x,z e y relativo).
static func blocos_do_chunk(tipo: String, coord: Vector2i) -> Array:
	## A chave leva a origem: o prédio da jornada muda de lugar com a semente.
	var o := origem(tipo)
	var chave := "%s@%d,%d" % [tipo, o.x, o.y]
	_garantir_blocos(tipo)
	if _compacto.has(tipo):
		return _blocos_compactos_do_chunk(tipo, chave, coord)
	if not _cache_por_chunk.has(chave):
		var por_chunk: Dictionary = {}
		for bloco: Dictionary in blocos(tipo):
			var rel: Vector3i = bloco["pos"]
			var coluna := coluna_no_mundo(tipo, rel.x, rel.z)
			var mundo := Vector3i(coluna.x, rel.y, coluna.y)
			var c := Vector2i(
				floori(mundo.x / float(ChunkData.SIZE_H)), floori(mundo.z / float(ChunkData.SIZE_H))
			)
			if not por_chunk.has(c):
				por_chunk[c] = []
			por_chunk[c].append({"pos": mundo, "id": id_no_mundo(tipo, bloco["id"])})
		_cache_por_chunk[chave] = por_chunk
	return _cache_por_chunk[chave].get(coord, [])


## Monumental (F-036): separa por chunk uma vez, em arrays compactos, e monta os
## Dictionary só do chunk pedido (o consumidor lê "pos" e "id").
static func _blocos_compactos_do_chunk(tipo: String, chave: String, coord: Vector2i) -> Array:
	if not _compacto_por_chunk.has(chave):
		var por_chunk: Dictionary = {}
		var k: Dictionary = _compacto[tipo]
		var xs: PackedInt32Array = k["x"]
		var ys: PackedInt32Array = k["y"]
		var zs: PackedInt32Array = k["z"]
		var ids: PackedInt32Array = k["id"]
		for i in xs.size():
			var coluna := coluna_no_mundo(tipo, xs[i], zs[i])
			var c := Vector2i(
				floori(coluna.x / float(ChunkData.SIZE_H)),
				floori(coluna.y / float(ChunkData.SIZE_H))
			)
			if not por_chunk.has(c):
				por_chunk[c] = {
					"x": PackedInt32Array(),
					"y": PackedInt32Array(),
					"z": PackedInt32Array(),
					"id": PackedInt32Array()
				}
			_empilhar(por_chunk[c], Vector3i(coluna.x, ys[i], coluna.y), id_no_mundo(tipo, ids[i]))
		_compacto_por_chunk[chave] = por_chunk
	var dados: Dictionary = (_compacto_por_chunk[chave] as Dictionary).get(coord, {})
	var lista: Array = []
	var px: PackedInt32Array = dados.get("x", PackedInt32Array())
	for i in px.size():
		lista.append({"pos": Vector3i(px[i], dados["y"][i], dados["z"][i]), "id": dados["id"][i]})
	return lista


## Id do bloco no mundo: o da planta, com as escadas norte/sul trocadas no
## prédio espelhado (F-003).
static func id_no_mundo(tipo: String, id: int) -> int:
	if espelhado(tipo):
		return int(ESPELHO_Z.get(id, id))
	return id


## Retângulo do mundo (x, z) do prédio mais a rampa de terreno ("margem").
static func area_com_margem(tipo: String) -> Rect2i:
	var o := origem(tipo)
	var t := tamanho(tipo)
	var m := int(config(tipo).get("margem_terreno", 0))
	if espelhado(tipo):
		## Jornada (ADR-061): rampa nos quatro lados.
		return Rect2i(o.x - m, o.y - m, t.x + 2 * m, t.y + 2 * m)
	return Rect2i(o.x - m, o.y, t.x + 2 * m, t.y + m)


## Posições (x, y do bloco pisado, z) alcançáveis a pé a partir da frente da
## porta, com os portões de "abertos" (condições) livres e os outros fechados:
## pulo de 1 bloco com espaço para a cabeça, pulo por cima de vão (ADR-053),
## queda livre, 2 de altura livre e cerca não se pisa. Serve para saber se o
## jogador ficou preso (ADR-045); com "ate" (coluna x,z) a busca para ao chegar
## nela, porque o resgate só quer saber daquela coluna, e com "ate_nivel" só
## quando chega nela até TOLERANCIA_POUSO níveis dele (ADR-055).
static func alcancaveis(
	tipo: String, abertos: Array, ate := Vector2i(-1, -1), ate_nivel := -1
) -> Dictionary:
	var g := _grade(tipo, abertos)
	var porta: Array = config(tipo)["porta"]
	var inicio := Vector3i(int(porta[0]), 0, 0)
	var t := tamanho(tipo)
	var visitados := {inicio: true}
	var fila: Array[Vector3i] = [inicio]
	var i := 0
	while i < fila.size():
		var p: Vector3i = fila[i]
		i += 1
		if (
			p.x == ate.x
			and p.z == ate.y
			and (ate_nivel < 0 or absi(p.y - ate_nivel) <= TOLERANCIA_POUSO)
		):
			break
		for d: Vector2i in DIRECOES:
			var nx := p.x + d.x
			var nz := p.z + d.y
			if nx < 0 or nz < 0 or nx >= t.x or nz >= t.y:
				continue
			var pisou := -1
			for ns in range(p.y + 1, -1, -1):
				if ns == p.y + 1 and g.bloqueia(p.x, p.y + 3, p.z):
					continue
				if ns < p.y - 1 and g.bloqueia(nx, ns + 3, nz):
					break
				if g.da_pra_ficar(nx, ns, nz):
					pisou = ns
					var q := Vector3i(nx, ns, nz)
					if not visitados.has(q):
						visitados[q] = true
						fila.append(q)
					break
			## Vizinho no mesmo nível ou 1 acima: o que o pulo alcançaria dá para
			## alcançar andando (ou pulando) a partir dele.
			if pisou >= p.y:
				continue
			for q: Vector3i in pulos(g, p, d, t):
				if not visitados.has(q):
					visitados[q] = true
					fila.append(q)
	return visitados


## ADR-055: nível (y do bloco pisado, relativo à praça) onde o corpo de quem
## está na coluna em "nivel" pararia: sobe enquanto o corpo (2 blocos) estiver
## dentro de bloco, como o Player.desencalhar(), e desce até onde dá para
## ficar. -1 = nada embaixo dentro da planta.
static func ponto_de_pouso(tipo: String, abertos: Array, coluna: Vector2i, nivel: int) -> int:
	var g := _grade(tipo, abertos)
	var s := maxi(nivel, 0)
	while (
		s < g.tam.y
		and (g.bloqueia(coluna.x, s + 1, coluna.y) or g.bloqueia(coluna.x, s + 2, coluna.y))
	):
		s += 1
	while s >= 0 and not g.da_pra_ficar(coluna.x, s, coluna.y):
		s -= 1
	return s


## Auditoria QA-013: onde reaparece quem perde uma batalha no prédio — a posição
## (x, y do bloco pisado, z) mais perto da enfermeira (NPC com "cura") entre as
## alcançáveis da porta sem abrir portão. (-1, -1, -1) = ginásio sem enfermeira.
## A busca roda uma vez por sessão.
static func lugar_da_enfermeira(tipo: String) -> Vector3i:
	if _lugar_da_enfermeira.has(tipo):
		return _lugar_da_enfermeira[tipo]
	var lugar := Vector3i(-1, -1, -1)
	for npc: Dictionary in config(tipo).get("npcs", []):
		if not bool(npc.get("cura", false)):
			continue
		var p: Array = npc["pos"]
		var alvo := Vector3i(int(p[0]), int(npc.get("altura", 0)), int(p[1]))
		var melhor := -1
		for q: Vector3i in alcancaveis(tipo, [], Vector2i(alvo.x, alvo.z)):
			var distancia := (q - alvo).length_squared()
			if q != alvo and (melhor < 0 or distancia < melhor):
				melhor = distancia
				lugar = q
		break
	_lugar_da_enfermeira[tipo] = lugar
	return lugar


## Pulos em linha reta por cima de um vão de 1 ou 2 colunas (o pulo do jogador
## sobe 1,28 e anda 5 blocos no ar): vão de 1 cai até 1 acima, vão de 2 só no
## mesmo nível ou abaixo; o arco precisa de 3 livres sobre o ponto de partida
## e sobre o vão. Destino = a primeira coluna onde dá para ficar ao descer.
static func pulos(g: Grade, p: Vector3i, d: Vector2i, t: Vector2i) -> Array[Vector3i]:
	var destinos: Array[Vector3i] = []
	if g.bloqueia(p.x, p.y + 3, p.z):
		return destinos
	for k in range(2, 4):
		var mx := p.x + d.x * (k - 1)
		var mz := p.z + d.y * (k - 1)
		for y in range(p.y + 1, p.y + 4):
			if g.bloqueia(mx, y, mz):
				return destinos
		var nx := p.x + d.x * k
		var nz := p.z + d.y * k
		if nx < 0 or nz < 0 or nx >= t.x or nz >= t.y:
			return destinos
		if g.bloqueia(nx, p.y + 3, nz):
			return destinos
		if k == 2 and g.da_pra_ficar(nx, p.y + 1, nz):
			destinos.append(Vector3i(nx, p.y + 1, nz))
			continue
		if g.bloqueia(nx, p.y + 1, nz) or g.bloqueia(nx, p.y + 2, nz):
			continue
		for ns in range(p.y, -1, -1):
			if g.da_pra_ficar(nx, ns, nz):
				destinos.append(Vector3i(nx, ns, nz))
				break
			if g.bloqueia(nx, ns, nz):
				break
	return destinos


## Planta com os portões do momento numa grade (x, y, z) só do que importa
## para andar: a busca consulta cada célula muitas vezes e a grade é bem mais
## rápida que o dicionário de blocos (ADR-053).
static func _grade(tipo: String, abertos: Array) -> Grade:
	var topo := 0
	for bloco: Dictionary in blocos(tipo):
		topo = maxi(topo, (bloco["pos"] as Vector3i).y)
	var t := tamanho(tipo)
	var g := Grade.new(Vector3i(t.x, topo + 1, t.y))
	g.preencher(blocos(tipo))
	for portao: Dictionary in portoes(tipo):
		var id := 0 if abertos.has(portao["abre"]) else id_portao(tipo)
		for celula: Vector3i in portao["celulas"]:
			g.marcar(celula, id)
	return g


## Célula: 0 livre, 1 sólido que se pisa, 2 sólido que não se pisa (cerca).
class Grade:
	var tam: Vector3i
	var celulas := PackedByteArray()

	func _init(tamanho_grade: Vector3i) -> void:
		tam = tamanho_grade
		celulas.resize(tam.x * tam.y * tam.z)

	func preencher(lista: Array[Dictionary]) -> void:
		var valor_do_id: Dictionary = {}
		for bloco: Dictionary in lista:
			var pos: Vector3i = bloco["pos"]
			var id: int = bloco["id"]
			if not valor_do_id.has(id):
				valor_do_id[id] = _valor(id)
			if pos.x >= 0 and pos.y >= 0 and pos.z >= 0 and pos.x < tam.x and pos.z < tam.z:
				celulas[(pos.y * tam.z + pos.z) * tam.x + pos.x] = valor_do_id[id]

	func marcar(pos: Vector3i, id: int) -> void:
		if (
			pos.x < 0
			or pos.y < 0
			or pos.z < 0
			or pos.x >= tam.x
			or pos.y >= tam.y
			or pos.z >= tam.z
		):
			return
		celulas[(pos.y * tam.z + pos.z) * tam.x + pos.x] = _valor(id)

	static func _valor(id: int) -> int:
		if id == 0 or not BlockRegistry.e_solido(id):
			return 0
		return 2 if id == PORTAO_PADRAO else 1

	func bloqueia(x: int, y: int, z: int) -> bool:
		if x < 0 or y < 0 or z < 0 or x >= tam.x or y >= tam.y or z >= tam.z:
			return false
		return celulas[(y * tam.z + z) * tam.x + x] != 0

	func da_pra_ficar(x: int, s: int, z: int) -> bool:
		if x < 0 or s < 0 or z < 0 or x >= tam.x or s >= tam.y or z >= tam.z:
			return false
		var i := (s * tam.z + z) * tam.x + x
		var andar := tam.x * tam.z
		if celulas[i] != 1:
			return false
		if s + 1 < tam.y and celulas[i + andar] != 0:
			return false
		return s + 2 >= tam.y or celulas[i + 2 * andar] == 0


# --- geradores de sala ------------------------------------------------------


static func _p(c: Dictionary, chave: String) -> int:
	return int((c["paleta"] as Dictionary).get(chave, 3))


static func _gerar_sala(c: Dictionary, sala: Dictionary, mapa: Dictionary) -> void:
	var z0 := int(sala["z"][0])
	var z1 := int(sala["z"][1])
	match String(sala["tipo"]):
		"patio":
			_patio(c, z0, z1, mapa)
		"patio_rochoso":
			_patio_rochoso(c, z0, z1, mapa)
		"fachada":
			_parede_cheia(c, z0, int(c["altura_parede"]) + 2, mapa)
			_fachada(c, z0, mapa)
		"fachada_arco":
			_parede_cheia(c, z0, int(c["altura_parede"]) + 2, mapa)
			_fachada_arco(c, z0, mapa)
		"recepcao":
			_recepcao(c, z0, z1, mapa)
		"divisoria":
			_parede_cheia(c, z0, int(c["altura_parede"]), mapa)
		"jardim":
			_jardim(c, z0, z1, mapa)
		"corredor":
			_corredor(c, z0, z1, mapa)
		"obstaculos":
			_obstaculos(c, z0, z1, mapa)
		"antessala":
			_antessala(c, z0, z1, mapa)
		"arena":
			_arena(c, z0, z1, mapa)
			if String(sala.get("estilo", "")) == "rochas":
				_rochas_da_arena(c, z0, z1, mapa)
			elif String(sala.get("estilo", "")) == "tema":
				_enfeites_da_arena(c, z0, z1, mapa)
		"lago":
			_lago(c, z0, z1, mapa)
		"salao_colunas":
			_salao_colunas(c, z0, z1, mapa, String(sala.get("estilo", "colunas")))
		"bosque":
			_bosque(c, z0, z1, mapa)
		"caverna":
			_caverna(c, z0, z1, mapa)
		"escalada":
			_escalada(c, z0, z1, mapa)
		"fundo":
			_parede_cheia(c, z0, int(c["altura_parede"]) + 3, mapa, false)
			_mural(c, z0, mapa)


static func _largura(c: Dictionary) -> int:
	return int(c["largura"])


static func _na_porta(c: Dictionary, x: int) -> bool:
	return x >= int(c["porta"][0]) and x <= int(c["porta"][1])


static func _piso(c: Dictionary, z0: int, z1: int, id: int, mapa: Dictionary) -> void:
	for x in range(_largura(c)):
		for z in range(z0, z1 + 1):
			mapa[Vector3i(x, 0, z)] = id


## Parede de lado a lado; com_porta abre a passagem de 3 de altura.
static func _parede_cheia(
	c: Dictionary, z: int, altura: int, mapa: Dictionary, com_porta: bool = true
) -> void:
	for x in range(_largura(c)):
		mapa[Vector3i(x, 0, z)] = _p(c, "parede")
		for y in range(1, altura + 1):
			if com_porta and _na_porta(c, x) and y <= 3:
				continue
			mapa[Vector3i(x, y, z)] = _p(c, "parede")
	## Colunas de madeira nos dois lados da passagem.
	if com_porta:
		for x: int in [int(c["porta"][0]) - 1, int(c["porta"][1]) + 1]:
			for y in range(1, altura + 1):
				mapa[Vector3i(x, y, z)] = _p(c, "coluna")


static func _paredes_laterais(c: Dictionary, mapa: Dictionary) -> void:
	var altura := int(c["altura_parede"])
	var inicio := 3  ## da fachada para trás; o pátio fica aberto
	for z in range(inicio, int(c["profundidade"])):
		for x: int in [0, _largura(c) - 1]:
			mapa[Vector3i(x, 0, z)] = _p(c, "parede")
			for y in range(1, altura + 1):
				var id := _p(c, "parede")
				if z % 4 == 0:
					id = _p(c, "coluna")
				elif y == 3 and z % 4 == 2:
					id = _p(c, "janela")
				mapa[Vector3i(x, y, z)] = id


static func _patio(c: Dictionary, z0: int, z1: int, mapa: Dictionary) -> void:
	_piso(c, z0, z1, _p(c, "jardim"), mapa)
	var l := _largura(c)
	for z in range(z0, z1 + 1):
		for x in range(l):
			if _na_porta(c, x):
				mapa[Vector3i(x, 0, z)] = _p(c, "parede")
	## Espelhos d'água nos dois lados do caminho, com borda de pedra.
	for x0: int in [4, l - 7]:
		for x in range(x0, x0 + 3):
			mapa[Vector3i(x, 0, z0 + 1)] = _p(c, "agua")
	## Torres de pedra nos cantos, com ameias.
	for x0: int in [0, l - 3]:
		for x in range(x0, x0 + 3):
			for z in range(z0, z1 + 1):
				for y in range(1, int(c["altura_parede"]) + 5):
					mapa[Vector3i(x, y, z)] = _p(c, "parede")
				if (x + z) % 2 == 0:
					mapa[Vector3i(x, int(c["altura_parede"]) + 5, z)] = _p(c, "parede")
	## Tochas na entrada e sebes baixas ao longo da frente.
	mapa[Vector3i(int(c["porta"][0]) - 1, 1, z0)] = _p(c, "tocha")
	mapa[Vector3i(int(c["porta"][1]) + 1, 1, z0)] = _p(c, "tocha")
	for x in range(3, l - 3):
		if not _na_porta(c, x) and absi(x - (l - 1) / 2) > 2:
			mapa[Vector3i(x, 1, z0)] = _p(c, "sebe")


static func _fachada(c: Dictionary, z: int, mapa: Dictionary) -> void:
	var l := _largura(c)
	var topo := int(c["altura_parede"]) + 2
	for x in range(l):
		if x % 4 == 0 and not _na_porta(c, x):
			for y in range(1, topo + 2):
				mapa[Vector3i(x, y, z)] = _p(c, "coluna")
		elif not _na_porta(c, x) and (x % 4 == 2):
			mapa[Vector3i(x, 3, z)] = _p(c, "janela")
			mapa[Vector3i(x, 4, z)] = _p(c, "janela")
	## Frontão escalonado acima da entrada.
	var meio := (l - 1) / 2
	for i in range(4):
		for x in range(meio - 3 + i, meio + 4 - i):
			mapa[Vector3i(x, topo + 1 + i, z)] = _p(c, "parede")
	mapa[Vector3i(meio, topo + 5, z)] = _p(c, "janela")


static func _teto(c: Dictionary, z0: int, z1: int, mapa: Dictionary) -> void:
	var y := int(c["altura_parede"]) + 1
	var l := _largura(c)
	for x in range(l):
		for z in range(z0, z1 + 1):
			var claraboia := x > l / 3 and x < l - 1 - l / 3
			mapa[Vector3i(x, y, z)] = _p(c, "janela") if claraboia else _p(c, "telhado")


static func _recepcao(c: Dictionary, z0: int, z1: int, mapa: Dictionary) -> void:
	_piso(c, z0, z1, _p(c, "piso"), mapa)
	_teto(c, z0, z1, mapa)
	var l := _largura(c)
	var balcao_z := z0 + 2
	for x in range(2, 9):
		mapa[Vector3i(x, 1, balcao_z)] = _p(c, "piso")
	for x in range(l - 9, l - 2):
		mapa[Vector3i(x, 1, balcao_z)] = _p(c, "piso")
	for canto: Vector2i in [
		Vector2i(1, z0), Vector2i(l - 2, z0), Vector2i(1, z1), Vector2i(l - 2, z1)
	]:
		mapa[Vector3i(canto.x, 1, canto.y)] = _p(c, "tocha")


static func _jardim(c: Dictionary, z0: int, z1: int, mapa: Dictionary) -> void:
	_piso(c, z0, z1, _p(c, "jardim"), mapa)
	var l := _largura(c)
	for z in range(z0, z1 + 1):
		for x in range(l):
			if _na_porta(c, x):
				mapa[Vector3i(x, 0, z)] = _p(c, "parede")
	## Sebes em canteiros; o canto (1, z1) fica fechado por sebe de 2 de altura:
	## o baú secreto só aparece para quem abre caminho entre as folhas.
	for x in range(2, 9):
		mapa[Vector3i(x, 1, z0 + 1)] = _p(c, "sebe")
	for x in range(l - 9, l - 2):
		mapa[Vector3i(x, 1, z1 - 1)] = _p(c, "sebe")
	for bloco: Vector2i in [Vector2i(2, z1), Vector2i(2, z1 - 1), Vector2i(1, z1 - 1)]:
		for y in range(1, 3):
			mapa[Vector3i(bloco.x, y, bloco.y)] = _p(c, "sebe")
	for flor: Vector2i in [
		Vector2i(4, z0 + 3), Vector2i(9, z1), Vector2i(l - 5, z0), Vector2i(l - 4, z0 + 2)
	]:
		mapa[Vector3i(flor.x, 1, flor.y)] = _p(c, "flor")
	mapa[Vector3i(int(c["porta"][0]) - 1, 1, z0)] = _p(c, "tocha")
	mapa[Vector3i(int(c["porta"][1]) + 1, 1, z1)] = _p(c, "tocha")


static func _corredor(c: Dictionary, z0: int, z1: int, mapa: Dictionary) -> void:
	_piso(c, z0, z1, _p(c, "parede"), mapa)
	var l := _largura(c)
	for z: int in [z0, z1]:
		for x: int in [8, l - 9]:
			for y in range(1, int(c["altura_parede"]) + 1):
				mapa[Vector3i(x, y, z)] = _p(c, "coluna")
	for x in range(int(c["porta"][0]), int(c["porta"][1]) + 1):
		for z in range(z0, z1 + 1):
			mapa[Vector3i(x, 0, z)] = _p(c, "piso")  ## tapete de madeira
	mapa[Vector3i(9, 1, z0 + 1)] = _p(c, "tocha")
	mapa[Vector3i(l - 10, 1, z1 - 1)] = _p(c, "tocha")


## Degrau de 1, plataforma de 2 e descida: quem vem precisa pular duas vezes.
static func _obstaculos(c: Dictionary, z0: int, z1: int, mapa: Dictionary) -> void:
	_piso(c, z0, z1, _p(c, "piso"), mapa)
	var l := _largura(c)
	for x in range(1, l - 1):
		mapa[Vector3i(x, 1, z0 + 1)] = _p(c, "parede")
		for z in range(z0 + 2, z1):
			mapa[Vector3i(x, 1, z)] = _p(c, "parede")
			mapa[Vector3i(x, 2, z)] = _p(c, "piso")
	## Cercas na borda da plataforma: o caminho é pelo degrau do meio.
	for x in range(1, l - 1):
		if absi(x - (l - 1) / 2) > 4:
			mapa[Vector3i(x, 2, z0 + 1)] = _p(c, "cerca")
	mapa[Vector3i(1, 3, z0 + 2)] = _p(c, "tocha")
	mapa[Vector3i(l - 2, 3, z1 - 1)] = _p(c, "tocha")


static func _antessala(c: Dictionary, z0: int, z1: int, mapa: Dictionary) -> void:
	_piso(c, z0, z1, _p(c, "piso"), mapa)
	var l := _largura(c)
	for x in range(l - 7, l - 3):
		mapa[Vector3i(x, 1, z0 + 1)] = _p(c, "piso")  ## banco do vestiário
	mapa[Vector3i(1, 1, z0)] = _p(c, "tocha")
	mapa[Vector3i(l - 2, 1, z1)] = _p(c, "tocha")


static func _arena(c: Dictionary, z0: int, z1: int, mapa: Dictionary) -> void:
	_piso(c, z0, z1, _p(c, "parede"), mapa)
	var l := _largura(c)
	## Campo de batalha de areia com borda de pedra.
	for x in range(7, l - 7):
		for z in range(z0 + 1, z1 - 1):
			mapa[Vector3i(x, 0, z)] = _p(c, "campo")
	for x in range(7, l - 7):
		mapa[Vector3i(x, 0, (z0 + z1) / 2)] = _p(c, "piso")  ## linha do meio
	## Arquibancadas em degraus nos dois lados.
	## Degraus de 1 bloco: dá para subir pulando.
	for degrau in range(3):
		for z in range(z0 + 1, z1):
			for y in range(1, 3 - degrau):
				mapa[Vector3i(1 + degrau, y, z)] = _p(c, "parede")
				mapa[Vector3i(l - 2 - degrau, y, z)] = _p(c, "parede")
			mapa[Vector3i(1 + degrau, 3 - degrau, z)] = _p(c, "piso")
			mapa[Vector3i(l - 2 - degrau, 3 - degrau, z)] = _p(c, "piso")
	for z: int in [z0 + 1, z1 - 1]:
		mapa[Vector3i(5, 1, z)] = _p(c, "tocha")
		mapa[Vector3i(l - 6, 1, z)] = _p(c, "tocha")


## Mural da insígnia na parede do fundo. Desenho e cores vêm do JSON
## ("mural": linhas; "#" escuro, "o" claro, "P" prata, "." vazio); sem
## desenho no JSON usa o losango do Normal.
static func _mural(c: Dictionary, z: int, mapa: Dictionary) -> void:
	var desenho: Array = c.get("mural", ["..#..", ".#o#.", "#oPo#", ".#o#.", "..#.."])
	var meio := (_largura(c) - 1) / 2
	for linha in range(desenho.size()):
		var texto := String(desenho[linha])
		for coluna in range(texto.length()):
			var ch := texto[coluna]
			var id := _p(c, "mural_escuro")
			if ch == "o":
				id = _p(c, "mural_claro")
			elif ch == "P":
				id = _p(c, "mural_prata")
			elif ch == ".":
				continue
			var x := meio - texto.length() / 2 + coluna
			mapa[Vector3i(x, int(c["altura_parede"]) + 2 - linha, z)] = id


## Teto em todas as salas fechadas (da fachada ao fundo), com claraboias: sem
## ele o jogador entraria pulando do alto de uma torre construída por fora.
static func _cobrir(c: Dictionary, mapa: Dictionary) -> void:
	var z_fachada := 0
	var z_fundo := int(c["profundidade"]) - 1
	for sala: Dictionary in c.get("salas", []):
		if String(sala["tipo"]).begins_with("fachada"):
			z_fachada = int(sala["z"][0])
	var y := int(c["altura_parede"]) + 1
	var l := _largura(c)
	for z in range(z_fachada + 1, z_fundo):
		for x in range(l):
			var celula := Vector3i(x, y, z)
			if mapa.has(celula):
				continue
			var claraboia := x > l / 3 and x < l - 1 - l / 3 and z % 3 != 0
			mapa[celula] = _p(c, "janela") if claraboia else _p(c, "telhado")


## Um valor fixo por célula (0..99), para variar pedras sem sorteio.
static func _ruido(x: int, z: int, salto: int = 0) -> int:
	return absi(hash(Vector3i(x, salto, z))) % 100


static func _patio_rochoso(c: Dictionary, z0: int, z1: int, mapa: Dictionary) -> void:
	_piso(c, z0, z1, _p(c, "jardim"), mapa)
	var l := _largura(c)
	for z in range(z0, z1 + 1):
		for x in range(l):
			if _na_porta(c, x):
				mapa[Vector3i(x, 0, z)] = _p(c, "piso")
	## Rochedos dos dois lados do caminho, com veios de minério.
	for x0: int in [1, l - 6]:
		for x in range(x0, x0 + 5):
			for z in range(z0, z1 + 1):
				var altura := 1 + _ruido(x, z) % 3
				for y in range(1, altura + 1):
					var veio := _ruido(x, z, y) < 18
					mapa[Vector3i(x, y, z)] = _p(c, "minerio") if veio else _p(c, "parede")
	## Pilares de entrada com tocha no alto.
	for x: int in [int(c["porta"][0]) - 2, int(c["porta"][1]) + 2]:
		for y in range(1, 4):
			mapa[Vector3i(x, y, z0)] = _p(c, "coluna")
		mapa[Vector3i(x, 4, z0)] = _p(c, "tocha")


## Entrada em arco com dentes de pedra no alto (pedreira).
static func _fachada_arco(c: Dictionary, z: int, mapa: Dictionary) -> void:
	var l := _largura(c)
	var topo := int(c["altura_parede"]) + 2
	var p0 := int(c["porta"][0])
	var p1 := int(c["porta"][1])
	## Arco: aduelas em degrau por cima da passagem.
	for x in range(p0 - 1, p1 + 2):
		mapa[Vector3i(x, 4, z)] = _p(c, "coluna")
	mapa[Vector3i(p0 - 1, 5, z)] = _p(c, "coluna")
	mapa[Vector3i(p1 + 1, 5, z)] = _p(c, "coluna")
	mapa[Vector3i((p0 + p1) / 2, 5, z)] = _p(c, "cristal")
	## Faixas de minério e janelas estreitas ao longo da parede.
	for x in range(l):
		if _na_porta(c, x) or absi(x - (p0 + p1) / 2) <= 2:
			continue
		if x % 5 == 2:
			mapa[Vector3i(x, 3, z)] = _p(c, "janela")
		elif x % 5 == 0:
			mapa[Vector3i(x, 2, z)] = _p(c, "minerio")
	## Dentes de pedra irregulares no alto.
	for x in range(l):
		var dente := _ruido(x, z) % 3
		for y in range(topo + 1, topo + 1 + dente):
			mapa[Vector3i(x, y, z)] = _p(c, "parede")


## Gruta: chão de terra, estalactites, pilares e minério. O caminho serpenteia
## entre os pilares (sempre sobra a faixa da porta e uma volta pelo lado).
static func _caverna(c: Dictionary, z0: int, z1: int, mapa: Dictionary) -> void:
	_piso(c, z0, z1, _p(c, "chao_caverna"), mapa)
	var l := _largura(c)
	var teto := int(c["altura_parede"])
	for x in range(1, l - 1):
		for z in range(z0, z1 + 1):
			if _ruido(x, z, 7) < 22:
				mapa[Vector3i(x, teto, z)] = _p(c, "parede")  ## estalactite
				if _ruido(x, z, 8) < 40:
					mapa[Vector3i(x, teto - 1, z)] = _p(c, "parede")
	## Duas fileiras de pilares: a primeira fecha o meio (passa-se pelos lados),
	## a segunda fecha os lados (volta-se ao meio).
	var meio := (l - 1) / 2
	for x in range(1, l - 1):
		if absi(x - meio) <= 6:
			for y in range(1, teto + 1):
				mapa[Vector3i(x, y, z0 + 2)] = _p(c, "parede")
		if absi(x - meio) > 2:
			for y in range(1, teto + 1):
				mapa[Vector3i(x, y, z1 - 2)] = _p(c, "parede")
	for z in range(z0, z1 + 1):
		if _ruido(1, z, 3) < 35:
			mapa[Vector3i(1, 2, z)] = _p(c, "minerio")
		if _ruido(l - 2, z, 3) < 35:
			mapa[Vector3i(l - 2, 2, z)] = _p(c, "cristal")
	mapa[Vector3i(meio - 3, 1, z0)] = _p(c, "tocha")
	mapa[Vector3i(meio + 3, 1, z1)] = _p(c, "tocha")
	mapa[Vector3i(3, 1, z1 - 1)] = _p(c, "tocha")
	mapa[Vector3i(l - 4, 1, z0 + 1)] = _p(c, "tocha")


## Paredão de escalada: um platô de altura 3 de parede a parede. Sobe-se por
## degraus de 1 bloco na esquerda (fileira da frente) e desce-se pela direita
## (fileiras do fundo); o treinador fica lá em cima.
static func _escalada(c: Dictionary, z0: int, z1: int, mapa: Dictionary) -> void:
	_piso(c, z0, z1, _p(c, "piso"), mapa)
	var l := _largura(c)
	for x in range(1, l - 1):
		for z in range(z0 + 2, z0 + 5):
			for y in range(1, 4):
				mapa[Vector3i(x, y, z)] = _p(c, "parede")
	## Subida: (2, z0+1) altura 1 e (3, z0+1) altura 2; dali para o platô.
	for degrau in range(2):
		for y in range(1, degrau + 2):
			mapa[Vector3i(2 + degrau, y, z0 + 1)] = _p(c, "parede")
	## Descida: (l-4, z0+5) altura 2 e (l-4, z0+6) altura 1.
	for degrau in range(2):
		for y in range(1, 3 - degrau):
			mapa[Vector3i(l - 4, y, z0 + 5 + degrau)] = _p(c, "parede")
	## Cerca na beira da frente do platô, menos onde a escada chega.
	for x in range(5, l - 1):
		mapa[Vector3i(x, 4, z0 + 2)] = _p(c, "cerca")
	mapa[Vector3i(l - 2, 4, z0 + 4)] = _p(c, "tocha")
	mapa[Vector3i(1, 1, z0)] = _p(c, "tocha")
	mapa[Vector3i(l - 2, 1, z1)] = _p(c, "tocha")


## Formações de pedra nos quatro cantos do campo e cristais na borda.
static func _rochas_da_arena(c: Dictionary, z0: int, z1: int, mapa: Dictionary) -> void:
	var l := _largura(c)
	for canto: Vector2i in [
		Vector2i(7, z0 + 1), Vector2i(l - 8, z0 + 1), Vector2i(7, z1 - 2), Vector2i(l - 8, z1 - 2)
	]:
		for dx in range(2):
			for dz in range(2):
				var altura := 2 + _ruido(canto.x + dx, canto.y + dz) % 2
				for y in range(1, altura + 1):
					mapa[Vector3i(canto.x + dx, y, canto.y + dz)] = _p(c, "parede")
		mapa[Vector3i(canto.x, 4, canto.y)] = _p(c, "cristal")


# --- salas da jornada (ADR-061) -------------------------------------------------
## Todas deixam livre a faixa do meio (|x - meio| <= FAIXA_LIVRE), do portão de
## entrada ao de saída, e a última fileira (z1): o treinador fica na faixa e
## os baús na última fileira, sempre alcançáveis a pé.


static func _meio(c: Dictionary) -> int:
	return (_largura(c) - 1) / 2


## Lago: espelho no piso (água, gelo, magma ou lodo, conforme a paleta) dos
## dois lados da passarela, com ilhotas e tochas nas margens.
static func _lago(c: Dictionary, z0: int, z1: int, mapa: Dictionary) -> void:
	_piso(c, z0, z1, _p(c, "piso"), mapa)
	_teto(c, z0, z1, mapa)
	var l := _largura(c)
	var meio := _meio(c)
	for x in range(3, l - 3):
		if absi(x - meio) <= FAIXA_LIVRE:
			continue
		for z in range(z0 + 2, z1 - 1):
			mapa[Vector3i(x, 0, z)] = _p(c, "agua")
	## Ilhotas de 2x2 no meio do espelho, uma de cada lado.
	for x0: int in [meio - 10, meio + 9]:
		for dx in range(2):
			for dz in range(2):
				mapa[Vector3i(x0 + dx, 0, (z0 + z1) / 2 + dz)] = _p(c, "coluna")
				mapa[Vector3i(x0 + dx, 1, (z0 + z1) / 2 + dz)] = _p(c, "cristal")
	for z: int in [z0 + 1, z1 - 1]:
		mapa[Vector3i(meio - FAIXA_LIVRE - 1, 1, z)] = _p(c, "tocha")
		mapa[Vector3i(meio + FAIXA_LIVRE + 1, 1, z)] = _p(c, "tocha")


## Salão com colunas (estilo "colunas": do piso ao teto; "maquinas": blocos de
## 2 de altura com o enfeite aceso por cima) em grade, fora da faixa do meio.
static func _salao_colunas(
	c: Dictionary, z0: int, z1: int, mapa: Dictionary, estilo: String
) -> void:
	_piso(c, z0, z1, _p(c, "piso"), mapa)
	_teto(c, z0, z1, mapa)
	var l := _largura(c)
	var meio := _meio(c)
	var topo := int(c["altura_parede"]) if estilo == "colunas" else 2
	for x in range(3, l - 3, 5):
		if absi(x - meio) <= FAIXA_LIVRE + 1:
			continue
		for z in range(z0 + 2, z1 - 1, 4):
			for y in range(1, topo + 1):
				mapa[Vector3i(x, y, z)] = _p(c, "coluna")
			mapa[Vector3i(x, topo + 1, z)] = _p(c, "enfeite")
	for z: int in [z0 + 1, z1 - 1]:
		mapa[Vector3i(1, 1, z)] = _p(c, "tocha")
		mapa[Vector3i(l - 2, 1, z)] = _p(c, "tocha")


## Bosque coberto: chão de jardim, árvores pequenas e flores fora da faixa.
static func _bosque(c: Dictionary, z0: int, z1: int, mapa: Dictionary) -> void:
	_piso(c, z0, z1, _p(c, "jardim"), mapa)
	_teto(c, z0, z1, mapa)
	var l := _largura(c)
	var meio := _meio(c)
	for x in range(4, l - 4, 6):
		if absi(x - meio) <= FAIXA_LIVRE + 2:
			continue
		for z in range(z0 + 2, z1 - 2, 5):
			for y in range(1, 5):
				mapa[Vector3i(x, y, z)] = _p(c, "tronco")
			for dx in range(-1, 2):
				for dz in range(-1, 2):
					for y in range(4, 6):
						if dx != 0 or dz != 0 or y == 5:
							mapa[Vector3i(x + dx, y, z + dz)] = _p(c, "folhas")
	for z in range(z0 + 1, z1):
		for x: int in [meio - FAIXA_LIVRE - 1, meio + FAIXA_LIVRE + 1]:
			if _ruido(x, z, 5) < 45:
				mapa[Vector3i(x, 1, z)] = _p(c, "flor")
	mapa[Vector3i(2, 1, z0 + 1)] = _p(c, "tocha")
	mapa[Vector3i(l - 3, 1, z1 - 1)] = _p(c, "tocha")


## Arena com a cara do tipo: pilares de 2 do "enfeite" nos quatro cantos do
## campo, com o "cristal" aceso no topo.
static func _enfeites_da_arena(c: Dictionary, z0: int, z1: int, mapa: Dictionary) -> void:
	var l := _largura(c)
	for canto: Vector2i in [
		Vector2i(7, z0 + 1), Vector2i(l - 8, z0 + 1), Vector2i(7, z1 - 2), Vector2i(l - 8, z1 - 2)
	]:
		for y in range(1, 3):
			mapa[Vector3i(canto.x, y, canto.y)] = _p(c, "enfeite")
		mapa[Vector3i(canto.x, 3, canto.y)] = _p(c, "cristal")
