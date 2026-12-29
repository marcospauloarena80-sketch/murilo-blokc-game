extends GutTest
## F-003 (Consolidação 2): ginásio com "espelhar_z" vira z ao contrário no
## mundo; a telha em escada virada ao norte (62) tem de virar a do sul (64) e
## vice-versa, senão o telhado do prédio espelhado sobe para dentro. Leste e
## oeste não mudam. O Normal não é espelhado: ids iguais aos da planta.

const TIPO: String = "teste_espelho"


func before_all() -> void:
	var c: Dictionary = PlantaGinasio.config("normal").duplicate(true)
	c["tipo"] = TIPO
	c["espelhar_z"] = true
	c["origem"] = [5, 400]
	PlantaGinasio._configs[TIPO] = c


func after_all() -> void:
	PlantaGinasio._configs.erase(TIPO)
	PlantaGinasio._cache_blocos.erase(TIPO)
	for chave: String in PlantaGinasio._cache_por_chunk.keys():
		if chave.begins_with(TIPO + "@"):
			PlantaGinasio._cache_por_chunk.erase(chave)


func _no_mundo(tipo: String) -> Dictionary:
	var area := PlantaGinasio.area_com_margem(tipo)
	var mundo: Dictionary = {}
	for cx in range(floori(area.position.x / 16.0) - 1, floori(area.end.x / 16.0) + 2):
		for cz in range(floori(area.position.y / 16.0) - 1, floori(area.end.y / 16.0) + 2):
			for b: Dictionary in PlantaGinasio.blocos_do_chunk(tipo, Vector2i(cx, cz)):
				mundo[b["pos"]] = int(b["id"])
	return mundo


func test_escadas_norte_e_sul_trocam_no_espelho() -> void:
	var mundo := _no_mundo(TIPO)
	var trocas := {
		GinasioMonumental.TELHA_ESCADA_N: GinasioMonumental.TELHA_ESCADA_S,
		GinasioMonumental.TELHA_ESCADA_S: GinasioMonumental.TELHA_ESCADA_N,
	}
	var conferidas := 0
	for b: Dictionary in PlantaGinasio.blocos(TIPO):
		var rel: Vector3i = b["pos"]
		var id: int = b["id"]
		var coluna := PlantaGinasio.coluna_no_mundo(TIPO, rel.x, rel.z)
		var no_mundo: int = mundo.get(Vector3i(coluna.x, rel.y, coluna.y), -1)
		assert_eq(no_mundo, int(trocas.get(id, id)), "bloco %d em %s" % [id, rel])
		if trocas.has(id):
			conferidas += 1
		if no_mundo != int(trocas.get(id, id)):
			return
	assert_gt(conferidas, 0, "a planta tem telhas em escada norte/sul")


func test_normal_sem_espelho_mantem_os_ids() -> void:
	var mundo := _no_mundo("normal")
	for b: Dictionary in PlantaGinasio.blocos("normal"):
		var rel: Vector3i = b["pos"]
		var coluna := PlantaGinasio.coluna_no_mundo("normal", rel.x, rel.z)
		if mundo.get(Vector3i(coluna.x, rel.y, coluna.y), -1) != int(b["id"]):
			fail_test("Normal mudou em %s" % rel)
			return
	pass_test("Normal igual à planta")


func test_id_no_mundo() -> void:
	assert_eq(PlantaGinasio.id_no_mundo(TIPO, GinasioMonumental.TELHA_ESCADA_N), 64)
	assert_eq(PlantaGinasio.id_no_mundo(TIPO, GinasioMonumental.TELHA_ESCADA_L), 63)
	assert_eq(PlantaGinasio.id_no_mundo("normal", GinasioMonumental.TELHA_ESCADA_N), 62)
