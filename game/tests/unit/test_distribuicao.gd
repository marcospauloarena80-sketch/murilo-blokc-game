extends GutTest
## Distribuição dos selvagens por zona e prêmios dos ginásios (plano D8, D11,
## D12, §4.4; data/pokemon/distribuicao.json, tools/pokemon/gerar_distribuicao.py).

const FIXTURE_GINASIOS: String = "res://tests/fixtures/ginasios_original.json"
const FORA_DA_NATUREZA: Array[String] = [
	"zapdos", "zeraora", "mewtwo", "nihilego", "poipole", "great_tusk", "iron_treads", "type_null"
]


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo()


func after_each() -> void:
	GameState.reiniciar_para_novo_jogo()


func _especies() -> Dictionary:
	return CreatureRegistry.distribuicao()["especies"]


func _alvos_de_evolucao() -> Dictionary:
	var alvos: Dictionary = {}
	for id: String in CatalogoPokemon.especies():
		for evo: Dictionary in CatalogoPokemon.especies()[id].evolucoes:
			alvos[String(evo.get("para", ""))] = true
	return alvos


func test_selvagem_so_primeiro_estagio() -> void:
	var alvos := _alvos_de_evolucao()
	for id: String in _especies():
		var def := CreatureRegistry.get_creature(id)
		assert_not_null(def, "%s existe no catálogo" % id)
		assert_false(alvos.has(id), "%s é evolução de alguém" % id)
		assert_eq(def.estagio, 1, "%s é 1º estágio" % id)


func test_nenhum_lendario_mitico_ultracriatura_ou_paradoxo() -> void:
	for id: String in _especies():
		assert_false(CreatureRegistry.get_creature(id).eh_lendario(), id)
	for id: String in FORA_DA_NATUREZA:
		assert_false(_especies().has(id), "%s fica indisponível" % id)


func test_cada_zona_tem_pelo_menos_3_selvagens() -> void:
	var por_zona: Dictionary = {}
	for id: String in _especies():
		var tipo := String(_especies()[id]["ginasio"])
		por_zona[tipo] = int(por_zona.get(tipo, 0)) + 1
	for tipo: String in CatalogoGinasios.tipos():
		assert_gte(int(por_zona.get(tipo, 0)), 3, "zona do ginásio %s" % tipo)


func test_nenhuma_zona_repete_especie_base_de_outra() -> void:
	var zona_do_num: Dictionary = {}
	for id: String in _especies():
		var num := CreatureRegistry.get_creature(id).numero_dex
		var tipo := String(_especies()[id]["ginasio"])
		if zona_do_num.has(num):
			assert_eq(zona_do_num[num], tipo, "nº %d em duas zonas" % num)
		zona_do_num[num] = tipo


func test_zona_segue_a_sequencia_e_abre_com_a_insignia_anterior() -> void:
	GameState.campanha.iniciar(Campanha.FACIL, 42)
	var terceiro := GameState.campanha.sequencia[2]
	var de_pedra := _uma_nao_curada("rock")
	var do_terceiro := _uma_nao_curada(terceiro)
	assert_true(CreatureRegistry.ids_selvagens().has(_uma_nao_curada("normal")), "zona 1 aberta")
	assert_false(CreatureRegistry.ids_selvagens().has(de_pedra), "zona 2 fechada")
	GameState.conquistar_insignia("ginasio_normal")
	assert_true(CreatureRegistry.ids_selvagens().has(de_pedra), "zona 2 abre com a Insígnia Normal")
	assert_false(CreatureRegistry.ids_selvagens().has(do_terceiro), "zona 3 ainda fechada")
	GameState.conquistar_insignia("ginasio_rock")
	assert_true(
		CreatureRegistry.ids_selvagens().has(do_terceiro), "zona 3 abre com a Insígnia Pedra"
	)


func test_curadas_continuam_selvagens_desde_o_comeco() -> void:
	GameState.campanha.iniciar(Campanha.FACIL, 42)
	for id: String in ["geodude", "gastly", "bulbasaur", "frigibax"]:
		assert_true(CreatureRegistry.ids_selvagens().has(id), id)


func test_equipes_dos_lideres_e_intermediarios_originais_inalteradas() -> void:
	var original: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE_GINASIOS))
	for tipo: String in original:
		var antes: Dictionary = original[tipo]
		assert_eq(CatalogoGinasios.ginasio(tipo).get("lider"), antes["lider"], tipo)
		assert_eq(CatalogoGinasios.ginasio(tipo).get("equipe"), antes["equipe"], tipo)
		for treinador: Dictionary in antes.get("intermediarios", []):
			var agora := CatalogoGinasios.intermediario(String(treinador["id"]))
			assert_eq(agora.get("nome"), treinador["nome"], treinador["id"])
			assert_eq(agora.get("equipe"), treinador["equipe"], treinador["id"])


func test_todo_ginasio_tem_intermediarios_e_o_mais_forte_da_super_pocao() -> void:
	for tipo: String in CatalogoGinasios.tipos():
		var treinadores := CatalogoGinasios.intermediarios(tipo)
		assert_gte(treinadores.size(), 2, tipo)
		var itens: Dictionary = treinadores[-1].get("itens", {})
		assert_eq(int(itens.get("super_pocao_evolucao", 0)), 1, "último treinador do %s" % tipo)
		for treinador: Dictionary in treinadores:
			for par: Variant in treinador["equipe"]:
				var def := CreatureRegistry.get_creature(String((par as Array)[0]))
				assert_not_null(def, String((par as Array)[0]))


func test_flag_desliga_os_intermediarios_extras() -> void:
	var ginasio := CatalogoGinasios.ginasio("water")
	assert_eq(CatalogoGinasios.intermediarios("water").size(), 2)
	ginasio["intermediarios_extras"] = false
	assert_eq(CatalogoGinasios.intermediarios("water").size(), 0)
	ginasio["intermediarios_extras"] = true
	assert_eq(CatalogoGinasios.intermediarios("rock").size(), 2, "Pedra não é extra")


func test_lider_entrega_mega_pocao_dobrada_da_posicao_12() -> void:
	var campanha := Campanha.new()
	campanha.iniciar(Campanha.FACIL, 42)
	var premio := campanha.registrar_vitoria("ginasio_normal", false)
	assert_eq(int(premio["itens"].get("mega_pocao_evolucao", 0)), 1)
	var tardio := campanha.sequencia[Campanha.POSICAO_ITENS_DOBRADOS]
	premio = campanha.registrar_vitoria("ginasio_" + tardio, false)
	assert_eq(int(premio["itens"].get("mega_pocao_evolucao", 0)), 2, tardio)
	premio = campanha.registrar_vitoria("ginasio_normal", true)
	assert_false(premio["itens"].has("mega_pocao_evolucao"), "revanche não repete")


func _uma_nao_curada(tipo: String) -> String:
	for id: String in _especies():
		var item: Dictionary = _especies()[id]
		if String(item["ginasio"]) == tipo and not bool(item.get("curada", false)):
			return id
	return ""
