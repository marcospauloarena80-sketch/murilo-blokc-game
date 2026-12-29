extends GutTest
## Ver docs/01-GDD.md §10/§12 e docs/07-DECISOES.md ADR-022.

const LaboratorioScreenScene := preload("res://ui/laboratorio_screen/laboratorio_screen.tscn")


func before_each() -> void:
	GameState.equipe_cubelins = []
	GameState.deposito_cubelins = []


func after_each() -> void:
	GameState.equipe_cubelins = []
	GameState.deposito_cubelins = []
	GameState.mudar_estado(GameState.State.PLAYING)


func test_abrir_pausa_e_mostra() -> void:
	var tela := LaboratorioScreenScene.instantiate() as LaboratorioScreen
	add_child_autofree(tela)

	tela._abrir()

	assert_true(tela.visible)
	assert_eq(GameState.current_state, GameState.State.PAUSED)


func test_fechar_despausa_e_esconde() -> void:
	var tela := LaboratorioScreenScene.instantiate() as LaboratorioScreen
	add_child_autofree(tela)
	tela._abrir()

	tela._fechar()

	assert_false(tela.visible)
	assert_eq(GameState.current_state, GameState.State.PLAYING)


func test_clicar_equipe_move_pro_deposito() -> void:
	GameState.equipe_cubelins = [CreatureInstance.new("budew", 1), CreatureInstance.new("shinx", 1)]
	var tela := LaboratorioScreenScene.instantiate() as LaboratorioScreen
	add_child_autofree(tela)
	tela._abrir()

	tela._ao_clicar_equipe(0)

	assert_eq(GameState.equipe_cubelins.size(), 1)
	assert_eq(GameState.deposito_cubelins.size(), 1)


func test_ultimo_da_equipe_nao_vai_pro_deposito() -> void:
	## Missão 2 (ADR-043): a equipe nunca fica vazia.
	GameState.equipe_cubelins = [CreatureInstance.new("budew", 1)]
	var tela := LaboratorioScreenScene.instantiate() as LaboratorioScreen
	add_child_autofree(tela)
	tela._abrir()

	tela._ao_clicar_equipe(0)

	assert_eq(GameState.equipe_cubelins.size(), 1)
	assert_eq(GameState.deposito_cubelins.size(), 0)
	assert_string_contains((tela.find_child("Mensagem", true, false) as Label).text, "pelo menos")


func test_clicar_deposito_move_pra_equipe_se_tiver_espaco() -> void:
	GameState.deposito_cubelins = [CreatureInstance.new("rookidee", 1)]
	var tela := LaboratorioScreenScene.instantiate() as LaboratorioScreen
	add_child_autofree(tela)
	tela._abrir()

	tela._ao_clicar_deposito(0)

	assert_eq(GameState.equipe_cubelins.size(), 1)
	assert_eq(GameState.deposito_cubelins.size(), 0)


func test_clicar_deposito_com_equipe_cheia_nao_faz_nada() -> void:
	## Equipe cheia = GameState.MAX_EQUIPE (6 desde o ADR-040).
	var equipe: Array[CreatureInstance] = []
	for especie_id: String in ["budew", "rookidee", "geodude", "starly", "magikarp", "buizel"]:
		equipe.append(CreatureInstance.new(especie_id, 1))
	assert_eq(equipe.size(), GameState.MAX_EQUIPE)
	GameState.equipe_cubelins = equipe
	GameState.deposito_cubelins = [CreatureInstance.new("shinx", 1)]
	var tela := LaboratorioScreenScene.instantiate() as LaboratorioScreen
	add_child_autofree(tela)
	tela._abrir()

	tela._ao_clicar_deposito(0)

	assert_eq(GameState.equipe_cubelins.size(), GameState.MAX_EQUIPE)
	assert_eq(GameState.deposito_cubelins.size(), 1)


func test_ficha_mostra_contador_e_pocao_evolui_com_confirmacao() -> void:
	## Regra das 10 batalhas (ADR-060): a ficha mostra n/10 e a Mega Poção
	## completa o contador; com o nível já atingido, evolui ao confirmar.
	GameState.reiniciar_para_novo_jogo()
	var charmander := CreatureInstance.new("charmander", 20)
	charmander.batalhas_selvagens = 3
	GameState.equipe_cubelins = [charmander]
	GameState.adicionar_item("mega_pocao_evolucao", 1)
	assert_string_contains(LaboratorioScreen.texto_ficha(charmander), "3/10")
	var tela := LaboratorioScreenScene.instantiate() as LaboratorioScreen
	add_child_autofree(tela)
	tela._abrir()
	tela.selecionar(charmander)
	var textos: Array[String] = []
	for botao: Node in tela._acoes.get_children():
		textos.append((botao as Button).text)
	assert_true(textos.any(func(t: String) -> bool: return t.begins_with("Usar Mega Poção")))

	tela.pedir_pocao(charmander, "mega_pocao_evolucao")
	tela.confirmar_acao()

	assert_eq(charmander.especie_id, "charmander", "a poção só libera: o jogador aceita")
	assert_eq(charmander.evolucao_pendente(), "charmeleon")
	assert_eq(Bolsa.contar("mega_pocao_evolucao"), 0)
	tela.evoluir_agora(charmander, "charmeleon")
	assert_eq(charmander.especie_id, "charmeleon")
	GameState.reiniciar_para_novo_jogo()


## W5/ADR-060: doces e remédios do Cobblemon usados pela ficha do Laboratório.
func test_ficha_usa_doce_raro_e_reviver_gastando_so_quando_serve() -> void:
	GameState.reiniciar_para_novo_jogo()
	var alvo := CreatureInstance.new("budew", 5)
	GameState.equipe_cubelins = [alvo]
	var lab := LaboratorioScreenScene.instantiate() as LaboratorioScreen
	add_child_autofree(lab)
	lab._abrir()
	GameState.adicionar_item("doce_raro", 1)
	GameState.adicionar_item("reviver", 1)
	assert_true(lab.itens_de_uso().has("doce_raro"))
	var nivel := alvo.nivel
	lab.usar_item_no_pokemon(alvo, "doce_raro")
	assert_eq(alvo.nivel, nivel + 1)
	assert_eq(Bolsa.contar("doce_raro"), 0)
	lab.usar_item_no_pokemon(alvo, "reviver")
	assert_eq(Bolsa.contar("reviver"), 1, "não está desmaiado: não gasta")


## Consolidação 08/nov: Discos de troca de golpe e item segurado na ficha.
func test_ficha_troca_golpe_com_disco_e_da_item_para_segurar() -> void:
	GameState.reiniciar_para_novo_jogo()
	var alvo := CreatureInstance.new("charmander", 30)
	GameState.equipe_cubelins = [alvo]
	var lab := LaboratorioScreenScene.instantiate() as LaboratorioScreen
	add_child_autofree(lab)
	lab._abrir()
	GameState.adicionar_item("disco_super_golpe", 1)
	var disco := ItemRegistry.get_item("disco_super_golpe")
	var opcoes := UsoItem.golpes_para_troca(disco, alvo)
	if opcoes.is_empty():
		assert_false(lab.discos_que_servem(alvo).has("disco_super_golpe"))
	else:
		assert_true(lab.discos_que_servem(alvo).has("disco_super_golpe"))
		lab.usar_disco(alvo, "disco_super_golpe", opcoes[0])
		assert_eq(alvo.golpe_super, opcoes[0])
		assert_eq(Bolsa.contar("disco_super_golpe"), 0)
	GameState.adicionar_item("disco_golpe_rapido", 1)
	lab.usar_disco(alvo, "disco_golpe_rapido", "golpe_inexistente")
	assert_eq(Bolsa.contar("disco_golpe_rapido"), 1, "troca inválida não gasta")
	GameState.adicionar_item("agua_mistica", 1)
	assert_true(lab.itens_para_segurar().has("agua_mistica"))
	lab.dar_item_para_segurar(alvo, "agua_mistica")
	assert_eq(alvo.item_segurado, "agua_mistica")
	assert_eq(Bolsa.contar("agua_mistica"), 0)
	lab.tirar_item_segurado(alvo)
	assert_eq(alvo.item_segurado, "")
	assert_eq(Bolsa.contar("agua_mistica"), 1, "volta para a mochila")


## Playtest 08/nov: depois do Doce Raro a lista da equipe seguia "Nv.4" (só a
## ficha atualizava). A linha da equipe acompanha o nível novo.
func test_doce_raro_atualiza_a_lista_da_equipe() -> void:
	GameState.reiniciar_para_novo_jogo()
	var alvo := CreatureInstance.new("budew", 5)
	GameState.equipe_cubelins = [alvo]
	var lab := LaboratorioScreenScene.instantiate() as LaboratorioScreen
	add_child_autofree(lab)
	lab._abrir()
	GameState.adicionar_item("doce_raro", 1)
	lab.usar_item_no_pokemon(alvo, "doce_raro")
	assert_true(_algum_texto_contem(lab._grid_equipe, "Nv.6"), "lista mostra Nv.6")


func _algum_texto_contem(no: Node, trecho: String) -> bool:
	if (no is Button or no is Label) and String(no.get("text")).contains(trecho):
		return true
	for filho: Node in no.get_children():
		if _algum_texto_contem(filho, trecho):
			return true
	return false


func test_ficha_com_contador_completo_diz_o_que_falta_para_evoluir() -> void:
	## Contador 10/10 mas nível abaixo do pedido: a ficha não pode sugerir que
	## há um botão de evoluir; diz o nível que falta e como chegar lá.
	var charmander := CreatureInstance.new("charmander", 9)
	charmander.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS
	var texto := LaboratorioScreen.texto_ficha(charmander)
	assert_string_contains(texto, "10/10")
	assert_string_contains(texto, "nível 16")
	assert_string_contains(texto, "faltam 7")
	assert_string_contains(texto, "Doce Raro")
