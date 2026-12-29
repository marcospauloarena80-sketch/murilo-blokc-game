extends GutTest
## BATALHA-UI (08/nov/2026): batalha contra líder no estilo raid — entrada
## especial (nome, frase, equipe), placa de resistência destacada, mesma
## equipe e níveis de antes, resultado final e tela de recompensas que fecha a
## batalha pelo caminho de sempre. Treinador comum não ganha nada disso.

const BattleScreenScene := preload("res://ui/battle_screen/battle_screen.tscn")


func _pokemon(especie: String, nivel: int, golpes: Array[String]) -> CreatureInstance:
	var inst := CreatureInstance.new(especie, nivel)
	inst.ataques_conhecidos.assign(golpes)
	inst.pp.clear()
	for golpe_id: String in golpes:
		inst.pp[golpe_id] = AttackRegistry.get_ataque(golpe_id).pp
	return inst


func _tela() -> BattleScreen:
	var tela := BattleScreenScene.instantiate() as BattleScreen
	add_child_autofree(tela)
	var gerador := RandomNumberGenerator.new()
	gerador.seed = 7
	tela.gerador = gerador
	return tela


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo(Campanha.FACIL)
	GameState.equipe_cubelins = [_pokemon("snorlax", 60, ["swift"])]
	GameState.inventario_hotbar = InventoryModel.new(8)
	GameState.inventario_mochila = InventoryModel.new(24)


func after_each() -> void:
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)


func _vencer(tela: BattleScreen) -> void:
	## Cada membro do líder fica com 1 de vida e cai no Swift (o turno do
	## oponente pode até acontecer; o Snorlax nv60 aguenta).
	var guarda := 0
	while tela._batalha.resultado == BattleService.Resultado.EM_ANDAMENTO and guarda < 40:
		tela._batalha.selvagem.vida_atual = 1
		tela._batalha.jogador_ativo().vida_atual = (
			tela._batalha.jogador_ativo().vida_maxima_efetiva()
		)
		tela._ao_atacar(0)
		guarda += 1


func test_entrada_batalha_e_recompensa_do_lider() -> void:
	var tela := _tela()
	var esperada := ArenaRegistry.get_arena("ginasio_normal").construir_equipe()

	tela._abrir_arena("ginasio_normal")

	## Entrada: título, nome, frase e a equipe inteira apresentada.
	assert_eq(tela.ultima_intro["nome"], "André")
	assert_string_contains(String(tela.ultima_intro["titulo"]), "LÍDER DO GINÁSIO NORMAL")
	assert_string_contains(String(tela.ultima_intro["frase"]), "Normal")
	assert_eq(int(tela.ultima_intro["equipe"]), 6)
	assert_false(tela._intro_ativa, "sem animação a entrada conclui na hora")
	assert_has(tela._linhas_log, "Derrote os 6 Pokémon do líder!")
	## Mesma dificuldade: mesmas espécies e níveis da equipe do líder.
	for i in range(esperada.size()):
		assert_eq(tela._batalha.equipe_oponente[i].especie_id, esperada[i].especie_id)
		assert_eq(tela._batalha.equipe_oponente[i].nivel, esperada[i].nivel)
	## Placa de resistência destacada e efeitos maiores.
	assert_eq(tela._barra_selvagem.custom_minimum_size.y, 24.0)
	assert_eq(tela._arena_3d.intensidade, BattleScreen.INTENSIDADE_LIDER)
	assert_string_contains(tela._label_treinador.text, "André")
	assert_string_contains(tela._label_equipe_oponente.text, "Equipe 6/6")

	_vencer(tela)

	assert_eq(tela._batalha.resultado, BattleService.Resultado.VITORIA)
	var recompensa := tela._tela_recompensa
	assert_not_null(recompensa, "tela de recompensas")
	assert_true(recompensa.visible)
	assert_has(recompensa.linhas, "Insígnia Normal")
	assert_false(tela._botao_fechar.visible, "a recompensa é que fecha a batalha")

	(recompensa.find_child("BotaoContinuar", true, false) as Button).pressed.emit()

	assert_false(tela.visible, "Continuar fecha a batalha")
	assert_eq(tela._arena_3d.intensidade, 1.0, "fim do modo líder")
	assert_true(GameState.tem_insignia("ginasio_normal"))


func test_intro_bloqueia_acoes_enquanto_aparece() -> void:
	var tela := _tela()
	tela._arena_3d.animacoes_ligadas = true
	tela._abrir_arena("ginasio_normal")
	assert_true(tela._intro_ativa)
	assert_false(tela._pode_agir(), "não ataca durante a apresentação")
	tela._intro.concluir()
	assert_false(tela._intro_ativa)
	assert_true(tela._pode_agir())


func test_treinador_comum_nao_tem_entrada_nem_recompensa_de_lider() -> void:
	var tela := _tela()
	var intermediario := ""
	for id: String in ArenaRegistry.todos_os_ids():
		var arena := ArenaRegistry.get_arena(id)
		if arena != null and not arena.da_insignia:
			intermediario = id
			break
	assert_ne(intermediario, "", "pré-condição: há treinador sem insígnia")
	tela._abrir_arena(intermediario)
	assert_true(tela.ultima_intro.is_empty())
	assert_eq(tela._arena_3d.intensidade, 1.0)
	_vencer(tela)
	assert_null(tela._tela_recompensa)
	assert_true(tela._botao_fechar.visible)
