extends GutTest
## Ver docs/01-GDD.md §11 e docs/07-DECISOES.md ADR-040. Testa a orquestração
## direto (padrão chest_screen/inventory_screen) — sorteio de fuga/captura é
## injetável nos métodos privados e o gerador da batalha tem semente fixa,
## justamente pra isso ser determinístico.

const BattleScreenScene := preload("res://ui/battle_screen/battle_screen.tscn")
const CreatureScene := preload("res://entities/creatures/creature.tscn")
const PlayerScene := preload("res://entities/player/player.tscn")


func _criatura_selvagem(especie_id: String) -> Creature:
	var criatura := CreatureScene.instantiate() as Creature
	add_child_autofree(criatura)
	criatura.configurar(CreatureRegistry.get_creature(especie_id))
	return criatura


## Pokémon com golpes escolhidos (Tackle nunca erra o alvo comum e é sempre dano).
func _pokemon(especie: String, nivel: int, golpes: Array[String] = ["tackle"]) -> CreatureInstance:
	var inst := CreatureInstance.new(especie, nivel)
	inst.ataques_conhecidos.clear()
	inst.pp.clear()
	for golpe_id: String in golpes:
		inst.ataques_conhecidos.append(golpe_id)
		inst.pp[golpe_id] = AttackRegistry.get_ataque(golpe_id).pp
	return inst


func _tela() -> BattleScreen:
	var tela := BattleScreenScene.instantiate() as BattleScreen
	add_child_autofree(tela)
	var gerador := RandomNumberGenerator.new()
	gerador.seed = 7
	tela.gerador = gerador
	return tela


func _alguem_usou(tela: BattleScreen, prefixo: String) -> bool:
	for linha: String in tela._batalha.mensagens:
		if linha.begins_with(prefixo):
			return true
	return false


func before_each() -> void:
	GameState.equipe_cubelins = []
	GameState.deposito_cubelins = []
	GameState.inventario_hotbar = InventoryModel.new(8)
	GameState.inventario_mochila = InventoryModel.new(24)


func after_each() -> void:
	GameState.equipe_cubelins = []
	GameState.deposito_cubelins = []
	GameState.mudar_estado(GameState.State.PLAYING)


func test_abrir_pausa_o_jogo_e_cria_a_batalha() -> void:
	GameState.equipe_cubelins = [_pokemon("geodude", 20)]
	var tela := _tela()

	tela._abrir(_criatura_selvagem("budew"))

	assert_true(tela.visible)
	assert_eq(GameState.current_state, GameState.State.PAUSED)
	assert_not_null(tela._batalha)
	assert_eq(tela._batalha.selvagem.especie_id, "budew")
	assert_false(tela._batalha.de_treinador)
	assert_eq(tela._linhas_log, ["Um Budew selvagem apareceu!"] as Array[String])


func test_fechar_despausa_e_esconde() -> void:
	GameState.equipe_cubelins = [_pokemon("geodude", 20)]
	var tela := _tela()
	tela._abrir(_criatura_selvagem("budew"))

	tela._fechar()

	assert_false(tela.visible)
	assert_eq(GameState.current_state, GameState.State.PLAYING)
	assert_null(tela._batalha)


## Estilo GO (MOTOR/BATALHA-UI, 08/nov): o botão 0 é o ataque rápido — causa
## dano, não gasta PP e enche a energia do super ataque (botão 1).
func test_ataque_rapido_causa_dano_e_enche_a_energia() -> void:
	GameState.equipe_cubelins = [_pokemon("geodude", 10)]
	var tela := _tela()
	tela._abrir(_criatura_selvagem("budew"))
	var vida_antes := tela._batalha.selvagem.vida_atual

	tela._ao_atacar(0)

	assert_lt(tela._batalha.selvagem.vida_atual, vida_antes)
	assert_eq(tela._batalha.jogador_ativo().pp_de("tackle"), 35, "rápido não gasta PP")
	assert_gt(tela._batalha.energia_do_lado(0), 0, "ganhou energia")


func test_trocar_abre_a_escolha_e_troca_o_ativo() -> void:
	GameState.equipe_cubelins = [_pokemon("geodude", 1), _pokemon("rookidee", 1)]
	var tela := _tela()
	tela._abrir(_criatura_selvagem("budew"))

	tela._ao_trocar()

	assert_true(tela._painel_escolha.visible)
	assert_eq(tela._painel_escolha.get_child_count(), 2, "Rookidee + Voltar")
	tela._escolher_troca(1)
	assert_eq(tela._batalha.indice_ativo, 1)
	assert_false(tela._painel_escolha.visible)


func test_voltar_da_escolha_de_troca_nao_gasta_o_turno() -> void:
	var ativo := _pokemon("geodude", 1)
	GameState.equipe_cubelins = [ativo, _pokemon("rookidee", 1)]
	var tela := _tela()
	tela._abrir(_criatura_selvagem("budew"))
	tela._ao_trocar()

	(tela._painel_escolha.get_node("BotaoVoltar") as Button).pressed.emit()

	assert_false(tela._painel_escolha.visible)
	assert_eq(tela._batalha.indice_ativo, 0)
	assert_eq(ativo.vida_atual, ativo.vida_maxima_efetiva(), "o selvagem não agiu")


func test_usar_pocao_cura_o_ativo_e_consome_o_item() -> void:
	GameState.equipe_cubelins = [_pokemon("geodude", 20)]
	GameState.inventario_hotbar.adicionar("pocao_cura", 1)
	var tela := _tela()
	tela._abrir(_criatura_selvagem("rookidee"))  # passivo, contra-ataque fraco
	tela._batalha.jogador_ativo().vida_atual = 1

	tela._ao_usar_pocao()
	## O botão abre a escolha das poções (auditoria QA-015); a 1ª é a de Cura.
	(tela._painel_escolha.get_child(0) as Button).pressed.emit()

	assert_gt(tela._batalha.jogador_ativo().vida_atual, 1)
	assert_eq(GameState.inventario_hotbar.contar("pocao_cura"), 0)


func test_usar_bola_com_sorteio_baixo_captura() -> void:
	GameState.equipe_cubelins = [_pokemon("geodude", 20)]
	GameState.inventario_hotbar.adicionar("poke_bola", 1)
	var tela := _tela()
	tela._abrir(_criatura_selvagem("budew"))

	tela._usar_bola_com_sorteio("poke_bola", 0.0)

	assert_eq(tela._batalha.resultado, BattleService.Resultado.CAPTUROU)
	assert_eq(GameState.inventario_hotbar.contar("poke_bola"), 0)
	assert_eq(GameState.equipe_cubelins.size(), 2, "budew capturado deveria entrar na equipe")


func test_usar_bola_com_sorteio_alto_falha_consome_a_bola_e_gasta_o_turno() -> void:
	GameState.equipe_cubelins = [_pokemon("geodude", 20)]
	GameState.inventario_hotbar.adicionar("poke_bola", 1)
	var tela := _tela()
	tela._abrir(_criatura_selvagem("budew"))

	tela._usar_bola_com_sorteio("poke_bola", 0.999)

	assert_eq(
		GameState.inventario_hotbar.contar("poke_bola"), 0, "a bola é consumida mesmo na falha"
	)
	assert_eq(GameState.equipe_cubelins.size(), 1, "captura falhou, ninguém novo na equipe")
	assert_eq(tela._batalha.resultado, BattleService.Resultado.EM_ANDAMENTO)
	assert_true(_alguem_usou(tela, "Budew selvagem usou"), "o selvagem age depois da falha")


func test_escolha_de_bola_lista_as_da_mochila_e_usa_so_a_escolhida() -> void:
	## Grande Bola (bônus 1,5) tem chance melhor (ADR-040, D16): o jogador
	## escolhe qual bola lançar e só ela é gasta.
	GameState.equipe_cubelins = [_pokemon("geodude", 20)]
	GameState.inventario_hotbar.adicionar("poke_bola", 1)
	GameState.inventario_hotbar.adicionar("grande_bola", 1)
	var tela := _tela()
	tela._abrir(_criatura_selvagem("budew"))

	tela._ao_usar_bola()
	assert_eq(tela._painel_escolha.get_child_count(), 3, "Poké Bola + Grande Bola + Voltar")
	tela._usar_bola_com_sorteio("grande_bola", 0.0)

	assert_eq(GameState.inventario_hotbar.contar("grande_bola"), 0)
	assert_eq(GameState.inventario_hotbar.contar("poke_bola"), 1, "a outra não é tocada")
	assert_eq(tela._batalha.resultado, BattleService.Resultado.CAPTUROU)


func test_fugir_com_sorteio_baixo_sucesso() -> void:
	GameState.equipe_cubelins = [_pokemon("geodude", 20)]
	var tela := _tela()
	tela._abrir(_criatura_selvagem("budew"))

	tela._fugir_com_sorteio(0.0)

	assert_eq(tela._batalha.resultado, BattleService.Resultado.FUGIU)


func test_fugir_com_sorteio_alto_falha_e_gasta_o_turno() -> void:
	GameState.equipe_cubelins = [_pokemon("geodude", 20)]
	var tela := _tela()
	tela._abrir(_criatura_selvagem("budew"))

	tela._fugir_com_sorteio(0.999)

	assert_eq(tela._batalha.resultado, BattleService.Resultado.EM_ANDAMENTO)
	assert_true(tela._linhas_log.has("Não conseguiu fugir!"))
	assert_true(_alguem_usou(tela, "Budew selvagem usou"))


func test_vitoria_remove_a_criatura_do_mundo() -> void:
	GameState.equipe_cubelins = [_pokemon("graveler", 20)]  # derruba num golpe
	var tela := _tela()
	var criatura := _criatura_selvagem("budew")
	tela._abrir(criatura)
	var vitorias_antes := int(GameState.medalhas.get(Insignias.SELVAGENS, 0))

	tela._ao_atacar(0)

	assert_eq(tela._batalha.resultado, BattleService.Resultado.VITORIA)
	assert_true(criatura.is_queued_for_deletion())
	assert_eq(
		int(GameState.medalhas.get(Insignias.SELVAGENS, 0)),
		vitorias_antes + 1,
		"vitória selvagem conta na medalha"
	)


func test_fechar_apos_derrota_teleporta_pro_refugio_e_cura() -> void:
	var equipe := CreatureInstance.new("budew", 1)
	GameState.equipe_cubelins = [equipe]
	var tela := _tela()
	tela._abrir(_criatura_selvagem("geodude"))
	equipe.vida_atual = 1  # qualquer golpe (dano mínimo 1) derruba
	tela._batalha.executar_turno({"tipo": "nada"}, {"tipo": "golpe", "golpe": "tackle"})
	assert_eq(tela._batalha.resultado, BattleService.Resultado.DERROTA)

	var jogador := PlayerScene.instantiate() as Player
	add_child_autofree(jogador)
	jogador.global_position = Vector3(1, 1, 1)

	tela._fechar()

	assert_eq(jogador.global_position, GameState.PONTO_REFUGIO)
	assert_false(equipe.esta_desmaiado())


func test_troca_forcada_com_ativo_desmaiado_nao_da_golpe_gratis_ao_selvagem() -> void:
	## Com o ativo desmaiado a troca é a única ação possível — o selvagem já
	## gastou o turno dele derrubando o Pokémon, não ganha outro de graça.
	var reserva := _pokemon("graveler", 20)
	GameState.equipe_cubelins = [_pokemon("geodude", 1), reserva]
	var tela := _tela()
	tela._abrir(_criatura_selvagem("budew"))
	tela._batalha.jogador_ativo().vida_atual = 0

	tela._ao_trocar()
	assert_null(tela._painel_escolha.get_node_or_null("BotaoVoltar"), "troca forçada não volta")
	tela._escolher_troca(1)

	assert_eq(tela._batalha.indice_ativo, 1)
	assert_eq(
		reserva.vida_atual, reserva.vida_maxima_efetiva(), "troca obrigatória não custa turno"
	)
	assert_true(tela._linhas_log.has("Vai, Graveler!"))
	assert_false(_alguem_usou(tela, "Budew selvagem usou"))


func test_troca_voluntaria_com_ativo_vivo_da_o_turno_ao_selvagem() -> void:
	GameState.equipe_cubelins = [_pokemon("geodude", 1), _pokemon("graveler", 20)]
	var tela := _tela()
	tela._abrir(_criatura_selvagem("budew"))

	tela._ao_trocar()
	tela._escolher_troca(1)

	assert_eq(tela._batalha.indice_ativo, 1)
	assert_true(_alguem_usou(tela, "Budew selvagem usou"), "troca voluntária gasta o turno")


func test_abrir_usa_o_nivel_da_criatura() -> void:
	GameState.equipe_cubelins = [CreatureInstance.new("budew", 5)]
	var tela := _tela()
	var criatura := _criatura_selvagem("budew")
	criatura.definir_nivel(9)

	tela._abrir(criatura)

	assert_eq(tela._batalha.selvagem.nivel, 9)


func test_abrir_sem_nivel_usa_o_padrao() -> void:
	GameState.equipe_cubelins = [CreatureInstance.new("budew", 5)]
	var tela := _tela()

	tela._abrir(_criatura_selvagem("budew"))

	assert_eq(tela._batalha.selvagem.nivel, BattleScreen.NIVEL_SELVAGEM_PADRAO)
