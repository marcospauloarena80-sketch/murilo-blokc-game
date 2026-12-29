extends GutTest
## Teste de ouro do Ginásio Normal (Consolidação 2, F-001): o Normal é a
## referência protegida. Cada constante abaixo foi gravada a partir do código
## de 14/nov/2026, ANTES de qualquer mudança do kit dos ginásios (F-002 em
## diante). Se algum valor mudar, o Normal mudou: pare e investigue; não
## regrave o ouro sem aprovação do dono.

const TIPO: String = "normal"
const CAMINHO_JSON: String = "res://data/campanha/ginasio_normal.json"

const OURO_SHA_JSON: String = "88686841fc0d68adab58cf94aa6dee01994b56ac3fef2cecd473b4a5c7f07d6a"
const OURO_N_BLOCOS: int = 139400
const OURO_BLOCOS: String = "3636a8a942f375d54c6b5b5b43ded6ed51d42e8d64df1db1eae20688e49f63c5"
const OURO_CHUNKS: String = "032bf5cb60b41e7746c07462ae06acbd96dab1b2c0802dd9346e60d457bdc9ce"
const OURO_NPCS: String = "f07f79295aef538e23854a7c2f8c25e634537d10b608ee06062635e66b132cce"
const OURO_PORTOES: String = "be6c28d83f51745aaa0ea2a90c472f57ca97978cb74d8ab4a22520b86ee59cbd"
const OURO_BAUS: String = "52eb592fc0e6aabd15c0ddf1f8a749f6b284ccaa79d22d51e6cd9b8e56346911"
const OURO_SALAS: String = "77f9423fa29e4fa250b41539b5e9549db11db7016cffcc0f1e86e2156383b915"
const OURO_INTERACOES: String = "bbcd56c79bef2e299ae1251e3d7aa646e5b54beb71dc81f263e261401db33231"
const OURO_N_ALCANCE_FECHADO: int = 13337
const OURO_FECHADO: String = "8418a39bf2dbdb2fb4c8cf3d46e9f449cc7033e3910b9a3bdf6000c9024973ca"
const OURO_N_ALCANCE_ABERTO: int = 19782
const OURO_ABERTO: String = "e74b7ead242f8a1d774da7f169eab43ffb566bd111f892ca70d161348a173bd5"
const OURO_ENFERMEIRA: Vector3i = Vector3i(113, 2, 67)


func _sha(linhas: PackedStringArray) -> String:
	linhas.sort()
	return "\n".join(linhas).sha256_text()


static func assinatura_blocos(lista: Array) -> PackedStringArray:
	var linhas := PackedStringArray()
	for b: Dictionary in lista:
		var p: Vector3i = b["pos"]
		linhas.append("%d,%d,%d:%d" % [p.x, p.y, p.z, int(b["id"])])
	return linhas


func _relatar(nome: String, valor: Variant) -> void:
	gut.p("OURO %s = %s" % [nome, str(valor)])


func test_hash_do_json_do_normal() -> void:
	var texto := FileAccess.get_file_as_bytes(CAMINHO_JSON)
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(texto)
	var sha := ctx.finish().hex_encode()
	_relatar("SHA_JSON", sha)
	assert_eq(sha, OURO_SHA_JSON, "ginasio_normal.json não pode mudar")


func test_todos_os_blocos_gerados() -> void:
	var lista := PlantaGinasio.blocos(TIPO)
	_relatar("N_BLOCOS", lista.size())
	assert_eq(lista.size(), OURO_N_BLOCOS, "quantidade de blocos do Normal")
	var sha := _sha(assinatura_blocos(lista))
	_relatar("BLOCOS", sha)
	assert_eq(sha, OURO_BLOCOS, "posição e id de cada bloco do Normal")


func test_blocos_por_chunk_no_mundo() -> void:
	var area := PlantaGinasio.area_com_margem(TIPO)
	var linhas := PackedStringArray()
	var c0 := Vector2i(
		floori(area.position.x / float(ChunkData.SIZE_H)),
		floori(area.position.y / float(ChunkData.SIZE_H))
	)
	var c1 := Vector2i(
		floori(area.end.x / float(ChunkData.SIZE_H)), floori(area.end.y / float(ChunkData.SIZE_H))
	)
	for cx in range(c0.x, c1.x + 1):
		for cz in range(c0.y, c1.y + 1):
			for b: Dictionary in PlantaGinasio.blocos_do_chunk(TIPO, Vector2i(cx, cz)):
				var p: Vector3i = b["pos"]
				linhas.append("%d,%d:%d,%d,%d:%d" % [cx, cz, p.x, p.y, p.z, int(b["id"])])
	var sha := _sha(linhas)
	_relatar("CHUNKS", sha)
	assert_eq(sha, OURO_CHUNKS, "blocos do Normal no mundo, chunk a chunk")


func test_npcs_id_posicao_e_modelo() -> void:
	var linhas := PackedStringArray()
	for npc: Dictionary in PlantaGinasio.config(TIPO)["npcs"]:
		var no_mundo := PlantaGinasio.no_mundo(TIPO, npc["pos"], int(npc.get("altura", 0)), 0)
		(
			linhas
			. append(
				(
					"%s|%s|%s|%d|%s|%s"
					% [
						npc["id"],
						npc["nome"],
						str(npc["pos"]),
						int(npc.get("altura", 0)),
						String(npc.get("modelo", "")),
						str(no_mundo),
					]
				)
			)
		)
	var sha := _sha(linhas)
	_relatar("NPCS", sha)
	assert_eq(sha, OURO_NPCS, "NPCs do Normal: id, posição e modelo")


func test_portoes() -> void:
	var linhas := PackedStringArray()
	for portao: Dictionary in PlantaGinasio.portoes(TIPO):
		for celula: Vector3i in portao["celulas"]:
			linhas.append("%s:%d,%d,%d" % [portao["abre"], celula.x, celula.y, celula.z])
	linhas.append("id_portao:%d" % PlantaGinasio.id_portao(TIPO))
	var sha := _sha(linhas)
	_relatar("PORTOES", sha)
	assert_eq(sha, OURO_PORTOES, "portões do Normal")


func test_baus() -> void:
	var linhas := PackedStringArray()
	for bau: Dictionary in PlantaGinasio.config(TIPO)["baus"]:
		linhas.append(
			(
				"%s|%s|%d|%s"
				% [
					bau["id"],
					str(bau["pos"]),
					int(bau.get("altura", 0)),
					JSON.stringify(bau.get("itens", {}), "", true)
				]
			)
		)
	var sha := _sha(linhas)
	_relatar("BAUS", sha)
	assert_eq(sha, OURO_BAUS, "baús do Normal")


func test_salas() -> void:
	var c := PlantaGinasio.config(TIPO)
	var linhas := PackedStringArray()
	var i := 0
	for a: Dictionary in c["ambientes"]:
		linhas.append(
			"%03d|%s|%s|%d" % [i, a["tipo"], str(GinasioMonumental.ret(a)), int(a.get("altura", 0))]
		)
		i += 1
	linhas.append("origem:%s" % str(PlantaGinasio.origem(TIPO)))
	linhas.append("tamanho:%s" % str(PlantaGinasio.tamanho(TIPO)))
	linhas.append("espelhado:%s" % str(PlantaGinasio.espelhado(TIPO)))
	linhas.append("margem:%s" % str(PlantaGinasio.area_com_margem(TIPO)))
	var sha := _sha(linhas)
	_relatar("SALAS", sha)
	assert_eq(sha, OURO_SALAS, "ambientes do Normal")


## Interações: quem cura, quem vende, quem abre arena ou laboratório, placas
## e sinalização.
func test_interacoes() -> void:
	var c := PlantaGinasio.config(TIPO)
	var linhas := PackedStringArray()
	for npc: Dictionary in c["npcs"]:
		(
			linhas
			. append(
				(
					"npc|%s|cura=%s|loja=%s|arena=%s|lab=%s"
					% [
						npc["id"],
						str(bool(npc.get("cura", false))),
						str(bool(npc.get("loja", false))),
						String(npc.get("arena", "")),
						str(bool(npc.get("laboratorio", false))),
					]
				)
			)
		)
	for placa: Dictionary in c.get("placas", []):
		linhas.append("placa|%s|%s" % [placa["texto"], str(placa["pos"])])
	for sinal: Dictionary in c.get("sinalizacao", []):
		linhas.append(
			(
				"sinal|%s|%s|%s"
				% [sinal["texto"], str(GinasioMonumental.ret(sinal)), sinal.get("face", "")]
			)
		)
	linhas.append("tem_laboratorio:%s" % str(c.has("laboratorio")))
	linhas.append("tem_tema:%s" % str(c.has("tema")))
	var sha := _sha(linhas)
	_relatar("INTERACOES", sha)
	assert_eq(sha, OURO_INTERACOES, "interações do Normal")


func _assinatura_alcance(alcance: Dictionary) -> String:
	var linhas := PackedStringArray()
	for p: Vector3i in alcance:
		linhas.append("%d,%d,%d" % [p.x, p.y, p.z])
	return _sha(linhas)


func test_validador_de_percurso_com_portoes_fechados() -> void:
	var alcance := PlantaGinasio.alcancaveis(TIPO, [])
	_relatar("N_ALCANCE_FECHADO", alcance.size())
	var sha := _assinatura_alcance(alcance)
	_relatar("ALCANCE_FECHADO", sha)
	assert_eq(alcance.size(), OURO_N_ALCANCE_FECHADO)
	assert_eq(sha, OURO_FECHADO, "percurso com os portões fechados")


func test_validador_de_percurso_com_portoes_abertos() -> void:
	var abertos: Array = []
	for portao: Dictionary in PlantaGinasio.portoes(TIPO):
		abertos.append(portao["abre"])
	var alcance := PlantaGinasio.alcancaveis(TIPO, abertos)
	_relatar("N_ALCANCE_ABERTO", alcance.size())
	var sha := _assinatura_alcance(alcance)
	_relatar("ALCANCE_ABERTO", sha)
	assert_eq(alcance.size(), OURO_N_ALCANCE_ABERTO)
	assert_eq(sha, OURO_ABERTO, "percurso com os portões abertos")


func test_lugar_da_enfermeira() -> void:
	var lugar := PlantaGinasio.lugar_da_enfermeira(TIPO)
	_relatar("ENFERMEIRA", lugar)
	assert_eq(lugar, OURO_ENFERMEIRA)
