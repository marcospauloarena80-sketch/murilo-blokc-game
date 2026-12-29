extends GutTest
## Mundo de teste isolado (Consolidação 2, F-010): só com a opção de
## depuração; o lugar do Normal recebe o monumental do tipo escolhido, com o
## portal temático e o mostruário no pátio de reserva e, com "kit", as seis
## coroas e as mecânicas M1/M2/M4. Sem a opção, a planta do Normal é a do
## JSON (o teste de ouro cobre a geometria).


func after_each() -> void:
	MundoTeste.definir("")


func _json_normal() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(PlantaGinasio.PASTA % "normal"))


func _conta(lista: Array, id: int) -> int:
	var n := 0
	for b: Dictionary in lista:
		if int(b["id"]) == id:
			n += 1
	return n


func test_desligado_por_padrao_e_o_normal_e_o_do_json() -> void:
	MundoTeste.definir("")
	assert_false(MundoTeste.ativo())
	assert_eq(JSON.stringify(PlantaGinasio.config("normal")), JSON.stringify(_json_normal()))


func test_recusa_o_normal_e_tipos_sem_monumental() -> void:
	for t: String in ["normal", "nao_existe", ""]:
		MundoTeste.definir(t)
		assert_false(MundoTeste.ativo(), "recusa '%s'" % t)


func test_monumental_no_lugar_do_normal() -> void:
	MundoTeste.definir("fire")
	var c := PlantaGinasio.config("normal")
	assert_eq(String(c.get("mundo_teste", "")), "fire")
	assert_eq(PlantaGinasio.origem("normal"), Vector2i(5, 85), "terreno do Normal")
	assert_eq(PlantaGinasio.tamanho("normal"), Vector2i(119, 182))
	assert_false(PlantaGinasio.espelhado("normal"), "frente para o vilarejo")
	assert_true(String(c["npcs"][0]["id"]).begins_with("fire_"), "NPCs do Fogo")
	assert_eq(PlantaGinasio.config("fire").get("mundo_teste", ""), "", "a jornada não muda")


func test_portal_e_mostruario_no_patio_de_reserva() -> void:
	MundoTeste.definir("grass")
	var blocos := PlantaGinasio.blocos("normal")
	for id in range(MundoTeste.PRIMEIRO_NOVO, MundoTeste.ULTIMO_NOVO + 1):
		assert_gt(_conta(blocos, id), 0, "bloco %d no mostruário" % id)
	var elevacao := int(PlantaGinasio.config("normal")["elevacao"])
	var no_vao := 0
	for b: Dictionary in blocos:
		var p: Vector3i = b["pos"]
		for cel: Vector3i in PortalZona.celulas_do_portao():
			var mundo := Vector3i(
				MundoTeste.PORTAL.position.x, elevacao, MundoTeste.PORTAL.position.y
			)
			if p == mundo + cel:
				no_vao += 1
	assert_eq(no_vao, 0, "vão do portal livre")


func test_kit_monta_coroas_e_mecanicas() -> void:
	MundoTeste.definir("fire", true)
	assert_true(MundoTeste.kit())
	var c := PlantaGinasio.config("normal")
	var coroas: Array[String] = []
	var percurso: Dictionary = {}
	for a: Dictionary in c["ambientes"]:
		if String(a["tipo"]).begins_with("torre"):
			coroas.append(String(a.get("gerador", "")))
		if a["tipo"] == "percurso":
			percurso = a
	assert_eq(coroas, KitTorres.GERADORES, "uma coroa por torre")
	assert_true(percurso.has(GinasioFisico.CHAVE_RETORNO), "M1")
	var elevador := false
	for movel: Dictionary in percurso["moveis"]:
		elevador = elevador or movel.has("altura_ate")
	assert_true(elevador, "M2")
	assert_eq(String(c["portoes"][3]["abre"]), "bau:fire_vestiario", "M4")
	assert_eq(TemaGinasio.validar(c["tema"]), PackedStringArray())
	var blocos := PlantaGinasio.blocos("normal")
	assert_gt(_conta(blocos, KitTorres.VIDRO_ESTUFA), 50, "domo de vidro numa torre")
	assert_gt(_conta(blocos, KitTorres.CHAMA), 0, "chaminé numa torre")


func test_desligar_volta_ao_normal() -> void:
	MundoTeste.definir("fire", true)
	PlantaGinasio.blocos("normal")
	MundoTeste.definir("")
	assert_eq(JSON.stringify(PlantaGinasio.config("normal")), JSON.stringify(_json_normal()))


func test_libera_nao_monta_o_kit() -> void:
	MundoTeste.definir("fire", false, true)
	assert_true(MundoTeste.libera())
	assert_false(MundoTeste.kit())
	var c := PlantaGinasio.config("normal")
	for a: Dictionary in c["ambientes"]:
		assert_false(String(a.get("gerador", "")) in KitTorres.GERADORES, "sem coroa do kit")
		if a["tipo"] == "percurso":
			for movel: Dictionary in a.get("moveis", []):
				assert_false(movel.has("altura_ate"), "sem elevador do kit")
	assert_ne(String(c["portoes"][3]["abre"]), "bau:fire_vestiario", "portão 4 do tema")
	MundoTeste.definir("")
	assert_false(MundoTeste.libera())
