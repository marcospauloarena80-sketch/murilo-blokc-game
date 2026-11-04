extends GutTest
## Auditoria QA-031: durante o GUT, tudo que o jogo grava em user:// fica numa
## pasta só desta execução (tests/gancho_pre_execucao.gd), para duas execuções
## simultâneas de checkouts diferentes não pisarem uma na outra nem no save
## real; no jogo, os caminhos continuam exatamente os de antes.


func _caminhos() -> Array[String]:
	return [
		SaveManager.SAVE_PATH,
		SaveManager.BACKUP_PATH,
		SaveManager.CRIATIVO_PATH,
		SaveManager.CRIATIVO_BACKUP_PATH,
		SaveManager.PASTA_LEGADO,
		DesbloqueioDificuldade.CAMINHO_PADRAO,
		Opcoes.CAMINHO_PADRAO,
		ControlesToque.CAMINHO_PADRAO,
	]


func test_nos_testes_o_save_fica_na_pasta_da_execucao() -> void:
	var pasta := "user://testes/%d/" % OS.get_process_id()
	assert_ne(SaveManager.SAVE_PATH, "user://saves/slot1.json")
	assert_string_contains(SaveManager.SAVE_PATH, str(OS.get_process_id()))
	assert_eq(SaveManager.SAVE_PATH, pasta + "saves/slot1.json")
	var caminhos := _caminhos()
	caminhos.append(DesbloqueioDificuldade.caminho)  ## reapontado pelo gancho
	for caminho in caminhos:
		assert_true(caminho.begins_with(pasta), "%s fora de %s" % [caminho, pasta])


func test_no_jogo_os_caminhos_sao_os_de_sempre() -> void:
	var raiz_da_execucao := PastaUsuario.raiz
	PastaUsuario.raiz = PastaUsuario.PADRAO
	var caminhos := _caminhos()
	## Volta antes de qualquer outra coisa: só se leram os nomes, nada foi gravado.
	PastaUsuario.raiz = raiz_da_execucao
	assert_eq(PastaUsuario.PADRAO, "user://")
	var esperados: Array[String] = [
		"user://saves/slot1.json",
		"user://saves/slot1.bak.json",
		"user://saves/criativo.json",
		"user://saves/criativo.bak.json",
		"user://saves/legado",
		"user://saves/dificuldades.json",
		"user://opcoes.cfg",
		"user://controles_toque.cfg",
	]
	assert_eq(caminhos, esperados)
