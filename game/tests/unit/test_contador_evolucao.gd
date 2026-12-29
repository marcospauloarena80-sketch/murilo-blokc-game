extends GutTest
## Regra das 10 batalhas selvagens e poções de evolução (ADR-060).


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo()


func after_each() -> void:
	GameState.reiniciar_para_novo_jogo()


func _batalha_vencida(
	equipe: Array[CreatureInstance], selvagem_id: String = "sentret"
) -> BattleService:
	var batalha := BattleService.new(equipe, CreatureInstance.new(selvagem_id, 2))
	batalha.resultado = BattleService.Resultado.VITORIA
	return batalha


func test_sem_10_batalhas_nao_evolui_por_nivel() -> void:
	var charmander := CreatureInstance.new("charmander", 15)
	charmander.ganhar_xp(charmander.xp_para_proximo_nivel())
	assert_eq(charmander.nivel, 16)
	assert_eq(charmander.especie_id, "charmander", "nível sozinho não basta")
	assert_eq(charmander.batalhas_restantes(), 10)


func test_com_10_batalhas_o_nivel_so_deixa_a_evolucao_pendente() -> void:
	## Nada evolui sozinho: o nível cumprido apenas libera a pergunta ao jogador.
	var charmander := CreatureInstance.new("charmander", 15)
	charmander.batalhas_selvagens = 10
	charmander.ganhar_xp(charmander.xp_para_proximo_nivel())
	assert_eq(charmander.especie_id, "charmander", "continua Charmander até aceitar")
	assert_eq(charmander.evolucao_pendente(), "charmeleon")
	assert_true(ContadorEvolucao.aceitar(charmander, "charmeleon"))
	assert_eq(charmander.especie_id, "charmeleon")
	assert_eq(charmander.evolucao_pendente(), "", "já evoluiu: nada pendente")


func test_oferecer_avisa_sem_evoluir_e_recusar_nao_muda_nada() -> void:
	var charmander := CreatureInstance.new("charmander", 20)
	charmander.batalhas_selvagens = 10
	watch_signals(EventBus)
	assert_eq(ContadorEvolucao.oferecer(charmander), "charmeleon")
	assert_signal_emitted_with_parameters(
		EventBus, "evolucao_oferecida", [charmander, "charmeleon"]
	)
	assert_signal_not_emitted(EventBus, "pokemon_evoluiu")
	assert_eq(charmander.especie_id, "charmander", "'Ainda não' = nada acontece")


func test_aceitar_com_destino_desatualizado_nao_evolui() -> void:
	var charmander := CreatureInstance.new("charmander", 20)
	charmander.batalhas_selvagens = 10
	assert_false(ContadorEvolucao.aceitar(charmander, "charizard"))
	charmander.bloquear_evolucao = true
	assert_false(ContadorEvolucao.aceitar(charmander, "charmeleon"), "impedida depois do aviso")
	assert_eq(charmander.especie_id, "charmander")


func test_vitoria_selvagem_conta_para_quem_esteve_em_campo() -> void:
	var a := CreatureInstance.new("charmander", 10)
	var b := CreatureInstance.new("torchic", 10)
	var c := CreatureInstance.new("bulbasaur", 10)
	var equipe: Array[CreatureInstance] = [a, b, c]
	var batalha := BattleService.new(equipe, CreatureInstance.new("sentret", 2))
	batalha.trocar_ativo(1)
	batalha.resultado = BattleService.Resultado.VITORIA
	var contados := ContadorEvolucao.registrar_batalha(batalha, true)
	assert_eq(contados.size(), 2)
	assert_eq(a.batalhas_selvagens, 1)
	assert_eq(b.batalhas_selvagens, 1)
	assert_eq(c.batalhas_selvagens, 0, "quem não entrou em campo não conta")


func test_troca_de_volta_nao_conta_duas_vezes() -> void:
	var a := CreatureInstance.new("charmander", 10)
	var b := CreatureInstance.new("torchic", 10)
	var equipe: Array[CreatureInstance] = [a, b]
	var batalha := BattleService.new(equipe, CreatureInstance.new("sentret", 2))
	batalha.trocar_ativo(1)
	batalha.trocar_ativo(0)
	batalha.resultado = BattleService.Resultado.VITORIA
	ContadorEvolucao.registrar_batalha(batalha, true)
	assert_eq(a.batalhas_selvagens, 1)
	assert_eq(batalha.participantes.size(), 2)


func test_captura_conta_e_treinador_fuga_derrota_nao() -> void:
	var a := CreatureInstance.new("charmander", 10)
	var equipe: Array[CreatureInstance] = [a]
	var batalha := _batalha_vencida(equipe)
	assert_eq(ContadorEvolucao.registrar_batalha(batalha, false).size(), 0, "treinador")
	for resultado: BattleService.Resultado in [
		BattleService.Resultado.FUGIU,
		BattleService.Resultado.DERROTA,
		BattleService.Resultado.EM_ANDAMENTO
	]:
		batalha.resultado = resultado
		assert_eq(ContadorEvolucao.registrar_batalha(batalha, true).size(), 0)
	assert_eq(a.batalhas_selvagens, 0)
	batalha.resultado = BattleService.Resultado.CAPTUROU
	ContadorEvolucao.registrar_batalha(batalha, true)
	assert_eq(a.batalhas_selvagens, 1)


func test_contador_para_em_10() -> void:
	var a := CreatureInstance.new("charmander", 5)
	a.batalhas_selvagens = 10
	var equipe: Array[CreatureInstance] = [a]
	assert_eq(ContadorEvolucao.registrar_batalha(_batalha_vencida(equipe), true).size(), 0)
	assert_eq(a.batalhas_selvagens, 10)


func test_decima_batalha_oferece_a_quem_ja_tem_o_nivel() -> void:
	var a := CreatureInstance.new("charmander", 20)
	a.batalhas_selvagens = 9
	var equipe: Array[CreatureInstance] = [a]
	for membro: CreatureInstance in ContadorEvolucao.registrar_batalha(
		_batalha_vencida(equipe), true
	):
		ContadorEvolucao.oferecer(membro)
	assert_eq(a.especie_id, "charmander", "só oferece")
	assert_eq(a.evolucao_pendente(), "charmeleon")


func test_impedir_evolucao_segura_mesmo_com_10() -> void:
	var a := CreatureInstance.new("charmander", 20)
	a.batalhas_selvagens = 10
	a.bloquear_evolucao = true
	assert_eq(ContadorEvolucao.oferecer(a), "")
	assert_eq(a.especie_id, "charmander")


func test_pedra_e_troca_tambem_exigem_10() -> void:
	var pikachu := CreatureInstance.new("pikachu", 10)
	GameState.adicionar_item("pedra_trovao", 1)
	assert_eq(Evolucao.itens_que_servem(pikachu), [] as Array[String])
	assert_false(Evolucao.usar_item(pikachu, "pedra_trovao"))
	assert_eq(Bolsa.contar("pedra_trovao"), 1, "pedra não é gasta")
	var kadabra := CreatureInstance.new("kadabra", 20)
	assert_true(Evolucao.troca_possivel(kadabra).is_empty())
	pikachu.batalhas_selvagens = 10
	assert_true(Evolucao.usar_item(pikachu, "pedra_trovao"))
	assert_eq(pikachu.especie_id, "raichu")


func test_pocao_soma_2_e_super_soma_5() -> void:
	var a := CreatureInstance.new("charmander", 5)
	GameState.adicionar_item("pocao_evolucao", 1)
	GameState.adicionar_item("super_pocao_evolucao", 1)
	assert_eq(Evolucao.usar_pocao(a, "pocao_evolucao"), "")
	assert_eq(a.batalhas_selvagens, 2)
	assert_eq(Evolucao.usar_pocao(a, "super_pocao_evolucao"), "")
	assert_eq(a.batalhas_selvagens, 7)
	assert_eq(Bolsa.contar("pocao_evolucao"), 0)
	assert_eq(a.especie_id, "charmander", "nível 5 ainda não evolui")


func test_mega_completa_e_oferece_na_hora_se_ja_tem_nivel() -> void:
	var a := CreatureInstance.new("charmander", 20)
	GameState.adicionar_item("mega_pocao_evolucao", 1)
	assert_eq(Evolucao.usar_pocao(a, "mega_pocao_evolucao"), "")
	assert_eq(a.batalhas_selvagens, 10)
	assert_eq(a.especie_id, "charmander", "oferece; o jogador decide")
	assert_eq(a.evolucao_pendente(), "charmeleon")


func test_mega_nao_pula_requisito_natural() -> void:
	var a := CreatureInstance.new("charmander", 5)
	GameState.adicionar_item("mega_pocao_evolucao", 1)
	assert_eq(Evolucao.usar_pocao(a, "mega_pocao_evolucao"), "")
	assert_eq(a.especie_id, "charmander")
	var pikachu := CreatureInstance.new("pikachu", 10)
	GameState.adicionar_item("mega_pocao_evolucao", 1)
	assert_eq(Evolucao.usar_pocao(pikachu, "mega_pocao_evolucao"), "")
	assert_eq(pikachu.especie_id, "pikachu", "ainda precisa da Pedra Trovão")


func test_pocao_recusada_nao_e_consumida() -> void:
	GameState.adicionar_item("pocao_evolucao", 3)
	var gyarados := CreatureInstance.new("gyarados", 30)
	assert_ne(Evolucao.usar_pocao(gyarados, "pocao_evolucao"), "", "sem evolução")
	var bloqueado := CreatureInstance.new("charmander", 5)
	bloqueado.bloquear_evolucao = true
	assert_ne(Evolucao.usar_pocao(bloqueado, "pocao_evolucao"), "", "impedido")
	var cheio := CreatureInstance.new("charmander", 5)
	cheio.batalhas_selvagens = 10
	assert_ne(Evolucao.usar_pocao(cheio, "pocao_evolucao"), "", "já completo")
	assert_ne(Evolucao.usar_pocao(cheio, "pedra_fogo"), "", "não é poção")
	assert_eq(Bolsa.contar("pocao_evolucao"), 3)
	var sem := CreatureInstance.new("torchic", 5)
	assert_ne(Evolucao.usar_pocao(sem, "super_pocao_evolucao"), "", "não tem")
	assert_eq(sem.batalhas_selvagens, 0)


func test_pocoes_que_servem_lista_so_as_validas() -> void:
	var a := CreatureInstance.new("charmander", 5)
	assert_eq(Evolucao.pocoes_que_servem(a), [] as Array[String])
	GameState.adicionar_item("pocao_evolucao", 1)
	assert_eq(Evolucao.pocoes_que_servem(a), ["pocao_evolucao"] as Array[String])
	a.batalhas_selvagens = 10
	assert_eq(Evolucao.pocoes_que_servem(a), [] as Array[String])


func test_save_guarda_contador_e_save_antigo_comeca_em_zero() -> void:
	var a := CreatureInstance.new("charmander", 5)
	a.batalhas_selvagens = 6
	var dados := a.serializar()
	assert_eq(CreatureInstance.carregar_serializado(dados).batalhas_selvagens, 6)
	dados.erase("batalhas_selvagens")
	assert_eq(CreatureInstance.carregar_serializado(dados).batalhas_selvagens, 0)
	dados["batalhas_selvagens"] = 99
	assert_eq(CreatureInstance.carregar_serializado(dados).batalhas_selvagens, 10)


func test_turno_conta_turnos_jogados() -> void:
	var equipe: Array[CreatureInstance] = [CreatureInstance.new("charmander", 10)]
	var batalha := BattleService.new(equipe, CreatureInstance.new("sentret", 2))
	assert_eq(batalha.turno, 0)
	batalha.executar_turno({"tipo": "nada"}, {"tipo": "nada"})
	assert_eq(batalha.turno, 1)
