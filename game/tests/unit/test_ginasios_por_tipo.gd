extends GutTest
## Testes por tipo dos 17 monumentais (Consolidação 2, F-010), montados no
## mundo de teste (MundoTeste, lugar do Normal): blocos registrados e com
## textura, teto da planta, tochas, NPCs de apoio (recepção, enfermeira que
## cura, loja, laboratório, líder do tipo), portões e baús, tema válido com o
## kit, e o líder alcançável a pé só com os portões abertos.

const TIPOS: Array[String] = [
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
const MAX_TOCHAS: int = 11
const TOCHA: int = 9
const AGUA: int = 16  ## sem tile: desenhada pelo shader da água


func after_all() -> void:
	MundoTeste.definir("")


func _lider(c: Dictionary, tipo: String) -> Dictionary:
	for npc: Dictionary in c["npcs"]:
		if String(npc.get("arena", "")) == Campanha.PREFIXO_GINASIO + tipo:
			return npc
	return {}


func test_planta_do_tipo(p: Variant = use_parameters(TIPOS)) -> void:
	var tipo: String = p
	MundoTeste.definir(tipo)
	assert_true(MundoTeste.ativo(), tipo)
	var c := PlantaGinasio.config("normal")
	assert_eq(TemaGinasio.validar(c.get("tema", {})), PackedStringArray(), "%s: tema" % tipo)
	var tochas := 0
	var sem_registro := 0
	var acima := 0
	for b: Dictionary in PlantaGinasio.blocos("normal"):
		var id := int(b["id"])
		var def := BlockRegistry.get_block(id)
		if def == null or (id != AGUA and AtlasBlocos.indice(def.textura_lado) < 0):
			sem_registro += 1
		if id == TOCHA:
			tochas += 1
		if (b["pos"] as Vector3i).y > GinasioMonumental.ALTURA_MAXIMA:
			acima += 1
	assert_eq(sem_registro, 0, "%s: blocos registrados e com textura" % tipo)
	assert_eq(acima, 0, "%s: dentro do teto" % tipo)
	assert_lte(tochas, MAX_TOCHAS, "%s: tochas" % tipo)


func test_npcs_de_apoio(p: Variant = use_parameters(TIPOS)) -> void:
	var tipo: String = p
	MundoTeste.definir(tipo)
	var c := PlantaGinasio.config("normal")
	var npcs := GinasioFisico.npcs_da_planta(c, "normal")
	var cura := 0
	var loja := 0
	var laboratorio := 0
	for npc: Dictionary in npcs:
		cura += 1 if bool(npc.get("cura", false)) else 0
		loja += 1 if bool(npc.get("loja", false)) else 0
		laboratorio += 1 if bool(npc.get("laboratorio", false)) else 0
	assert_eq(cura, 1, "%s: enfermeira" % tipo)
	assert_eq(loja, 1, "%s: loja" % tipo)
	assert_eq(laboratorio, 1, "%s: laboratório" % tipo)
	assert_false(_lider(c, tipo).is_empty(), "%s: líder do tipo" % tipo)
	assert_gte(PlantaGinasio.lugar_da_enfermeira("normal").x, 0, "%s: lugar da enfermeira" % tipo)


func test_portoes_baus_e_percurso(p: Variant = use_parameters(TIPOS)) -> void:
	var tipo: String = p
	MundoTeste.definir(tipo)
	var c := PlantaGinasio.config("normal")
	var portoes := PlantaGinasio.portoes("normal")
	assert_eq(portoes.size(), 4, "%s: 4 portões" % tipo)
	## I-001: o Lutador (M4) acrescenta 2 baús-chave aos 4 do traçado.
	assert_gte((c["baus"] as Array).size(), 4, "%s: ao menos 4 baús" % tipo)
	var mapa: Dictionary = {}
	for b: Dictionary in PlantaGinasio.blocos("normal"):
		mapa[b["pos"]] = b["id"]
	for bau: Dictionary in c["baus"]:
		var pos: Array = bau["pos"]
		var cel := Vector3i(int(pos[0]), 1 + int(bau.get("altura", 0)), int(pos[1]))
		assert_eq(int(mapa.get(cel, 0)), PlantaGinasio.BAU_ID, "%s: baú %s" % [tipo, bau["id"]])
	var lider := _lider(c, tipo)
	var coluna := Vector2i(int(lider["pos"][0]), int(lider["pos"][1]))
	var abertos: Array = []
	for portao: Dictionary in portoes:
		abertos.append(portao["abre"])
	assert_true(
		_chega(PlantaGinasio.alcancaveis("normal", abertos, coluna), coluna),
		"%s: líder alcançável com os portões abertos" % tipo
	)
	assert_false(
		_chega(PlantaGinasio.alcancaveis("normal", [], coluna), coluna),
		"%s: portões fechados seguram" % tipo
	)


func _chega(alcancados: Dictionary, coluna: Vector2i) -> bool:
	for p: Vector3i in alcancados:
		if p.x == coluna.x and p.z == coluna.y:
			return true
	return false


func test_kit_aceito_em_todos_os_temas() -> void:
	for tipo: String in TIPOS:
		var dados: Dictionary = JSON.parse_string(
			FileAccess.get_file_as_string(MundoTeste.PASTA % tipo)
		)
		var tema: Dictionary = (dados.get("tema", {}) as Dictionary).duplicate(true)
		tema["geradores"] = {"torre": "pagode", "torre_monumental": "domo_vidro"}
		assert_eq(TemaGinasio.validar(tema), PackedStringArray(), "%s com o kit" % tipo)
