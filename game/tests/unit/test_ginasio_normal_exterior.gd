extends GutTest
## Exterior do Ginásio Normal (Missão 4b, ADR-046): embasamento com escadas,
## cascatas, telhados vermelhos com faixa de luz, janelas acesas, bandeiras,
## jardins com flores e o mosaico da praça. Blocos 42 a 46 só existem aqui.

var _c: Dictionary
var _mapa: Dictionary = {}
var _conta: Dictionary = {}


func before_all() -> void:
	_c = PlantaGinasio.config("normal")
	for bloco: Dictionary in PlantaGinasio.blocos("normal"):
		_mapa[bloco["pos"]] = bloco["id"]
		_conta[bloco["id"]] = int(_conta.get(bloco["id"], 0)) + 1


func _id(x: int, y: int, z: int) -> int:
	return int(_mapa.get(Vector3i(x, y, z), 0))


func test_blocos_novos_registrados_com_textura_e_sem_item() -> void:
	for id in range(42, 47):
		var b := BlockRegistry.get_block(id)
		assert_not_null(b, "bloco %d" % id)
		if b != null:
			assert_eq(b.drop_id, "", "%s não dropa item" % b.nome)
			assert_gte(BlockRegistry.tabela_texturas()[id], 0, "%s tem textura" % b.nome)
	assert_gt(BlockRegistry.tabela_brilhos()[GinasioMonumental.FAIXA], 0.5, "faixa brilha")
	assert_gt(BlockRegistry.tabela_brilhos()[GinasioMonumental.JANELA], 0.0, "janela acesa")
	assert_true(BlockRegistry.e_cruz(GinasioMonumental.FLORES), "flores em cruz")


func test_elementos_do_exterior_presentes() -> void:
	var minimos := {
		GinasioMonumental.TELHA: 200,
		GinasioMonumental.FAIXA: 100,
		GinasioMonumental.JANELA: 50,
		GinasioMonumental.CASCATA: 20,
		GinasioMonumental.FLORES: 50,
		GinasioMonumental.LANTERNA: 40,
	}
	for id: int in minimos:
		assert_gte(int(_conta.get(id, 0)), int(minimos[id]), "quantidade do bloco %d" % id)


func test_escada_central_do_embasamento_sobe_um_bloco_por_vez() -> void:
	var elevacao := int(_c.get("elevacao", 0))
	assert_eq(elevacao, 2, "prédio sobre embasamento de 2")
	## Praça (z 4) com topo 0, degrau (z 5) com topo 1, piso do prédio (z 6) com topo 2:
	## cada passo sobe um bloco e tem dois blocos livres em cima.
	for x in range(38, 43):
		for passo in range(3):
			var z := 4 + passo
			assert_true(BlockRegistry.e_solido(_id(x, passo, z)), "chão em x %d z %d" % [x, z])
			for dy in range(1, 3):
				var livre := not BlockRegistry.e_solido(_id(x, passo + dy, z))
				assert_true(livre, "livre acima em x %d z %d" % [x, z])


func test_escadas_laterais_e_traseiras_existem() -> void:
	for a: Dictionary in _c["ambientes"]:
		if a["tipo"] == "embasamento":
			assert_gte((a["degraus"] as Array).size(), 5, "frente, dois lados e fundos")
			assert_gte((a["cascatas"] as Array).size(), 7, "cascatas em volta")


func test_mosaico_do_emblema_na_praca() -> void:
	var cores := {}
	for x in range(37, 44):
		for z in range(0, 6):
			cores[_id(x, 0, z)] = true
	assert_true(cores.has(GinasioMonumental.VERMELHO), "mosaico vermelho")
	assert_true(cores.has(GinasioMonumental.BRANCO), "mosaico branco")
	assert_true(cores.has(GinasioMonumental.PRETO), "mosaico preto")


func test_bandeiras_no_alto_das_torres() -> void:
	var altas := 0
	for p: Vector3i in _mapa:
		if _mapa[p] == GinasioMonumental.VERMELHO and p.y >= 21:
			altas += 1
	assert_gte(altas, 4, "uma bandeira por torre")


func test_portoes_ficam_no_piso_do_predio() -> void:
	for portao: Dictionary in PlantaGinasio.portoes("normal"):
		for celula: Vector3i in portao["celulas"]:
			assert_gte(celula.y, 3, "portão acima do piso elevado")
