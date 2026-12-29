extends GutTest
## Doces por linha evolutiva (Consolidação 2, E-002): chave da linha, saldo com
## limite e persistência tolerante na campanha (sem subir a versão do save).


func before_each() -> void:
	GameState.campanha = Campanha.new()


func after_each() -> void:
	GameState.campanha = Campanha.new()


func test_linha_e_a_especie_base_da_cadeia() -> void:
	assert_eq(Doces.linha("charmander"), "charmander")
	assert_eq(Doces.linha("charmeleon"), "charmander")
	assert_eq(Doces.linha("charizard"), "charmander")


func test_linha_desconhecida_devolve_o_proprio_id() -> void:
	assert_eq(Doces.linha("nao_existe"), "nao_existe")


func test_saldo_comeca_zerado_e_soma() -> void:
	assert_eq(Doces.saldo("charmander"), 0)
	assert_eq(Doces.adicionar("charmander", 3), 3)
	assert_eq(Doces.saldo("charmander"), 3)


func test_limite_de_999_por_linha() -> void:
	Doces.adicionar("eevee", 998)
	assert_eq(Doces.adicionar("eevee", 5), 1, "só entra o que cabe")
	assert_eq(Doces.saldo("eevee"), Doces.LIMITE)
	assert_eq(Doces.adicionar("eevee", 3), 0)


func test_gastar_so_com_saldo() -> void:
	Doces.adicionar("eevee", 4)
	assert_false(Doces.gastar("eevee", 5))
	assert_eq(Doces.saldo("eevee"), 4)
	assert_true(Doces.gastar("eevee", 4))
	assert_eq(Doces.saldo("eevee"), 0)


func test_ida_e_volta_pela_campanha_e_json() -> void:
	Doces.adicionar("charmander", 7)
	Doces.registrar("Teste de registro")
	var texto := JSON.stringify(GameState.campanha.serializar())
	var volta := Campanha.carregar_serializado(JSON.parse_string(texto))
	GameState.campanha = volta
	assert_eq(Doces.saldo("charmander"), 7)
	assert_eq(Doces.registro(), ["Teste de registro"])


func test_save_antigo_sem_doces_carrega_zerado() -> void:
	var dados := GameState.campanha.serializar()
	dados.erase("doces")
	GameState.campanha = Campanha.carregar_serializado(dados)
	assert_eq(Doces.saldo("charmander"), 0)
	assert_eq(Doces.registro(), [])


func test_leitura_tolerante_a_lixo() -> void:
	var dados := GameState.campanha.serializar()
	dados["doces"] = {"saldo": {"charmander": "abc", "eevee": -5, "x": 99999.0}, "registro": 3}
	GameState.campanha = Campanha.carregar_serializado(dados)
	assert_eq(Doces.saldo("charmander"), 0)
	assert_eq(Doces.saldo("eevee"), 0)
	assert_eq(Doces.saldo("x"), Doces.LIMITE)
	assert_eq(Doces.registro(), [])
	dados["doces"] = "lixo"
	GameState.campanha = Campanha.carregar_serializado(dados)
	assert_eq(Doces.saldo("charmander"), 0)


func test_registro_guarda_so_os_ultimos() -> void:
	for i in range(Doces.REGISTRO_MAX + 5):
		Doces.registrar("e%d" % i)
	assert_eq(Doces.registro().size(), Doces.REGISTRO_MAX)
	assert_eq(Doces.registro()[-1], "e%d" % (Doces.REGISTRO_MAX + 4))


func test_versao_do_save_e_a_da_proposta_a() -> void:
	## F-016: o esquema subiu de 2 para 3 (zonas de 368, MigracaoSave.v2_para_v3).
	## Os Doces seguem sem versão própria: o campo é tolerante e atravessa a
	## migração (test_save_manager_migracao_v3.gd).
	assert_eq(SaveManager.SCHEMA_VERSION, 3)


func test_quantidade_em_portugues() -> void:
	assert_eq(Doces.quantidade(1), "1 Doce")
	assert_eq(Doces.quantidade(0), "0 Doces")
	assert_eq(Doces.quantidade(12), "12 Doces")
