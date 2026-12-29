extends GutTest
## Ver docs/01-GDD.md §9 ("XP por batalha vencida... Evolução muda modelo,
## stats e destrava ataques") e docs/07-DECISOES.md ADR-040 (curvas oficiais;
## subir de nível não cura).


func test_xp_para_proximo_nivel_cresce_com_o_nivel() -> void:
	var nivel_1 := CreatureInstance.new("budew", 1)
	nivel_1.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
	var nivel_10 := CreatureInstance.new("budew", 10)
	nivel_10.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
	assert_gt(nivel_10.xp_para_proximo_nivel(), nivel_1.xp_para_proximo_nivel())


func test_curvas_oficiais_de_experiencia() -> void:
	## Experiência total pro nível 100 em cada curva (valores dos jogos).
	assert_eq(CreatureInstance.experiencia_total("rapido", 100), 800000)
	assert_eq(CreatureInstance.experiencia_total("medio_rapido", 100), 1000000)
	assert_eq(CreatureInstance.experiencia_total("medio_lento", 100), 1059860)
	assert_eq(CreatureInstance.experiencia_total("lento", 100), 1250000)
	assert_eq(CreatureInstance.experiencia_total("medio_lento", 1), 0)


func test_ganhar_xp_abaixo_do_limiar_nao_sobe_de_nivel() -> void:
	var instancia := CreatureInstance.new("budew", 1)
	instancia.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
	var limiar := instancia.xp_para_proximo_nivel()
	instancia.ganhar_xp(limiar - 1)
	assert_eq(instancia.nivel, 1)
	assert_eq(instancia.xp, limiar - 1)


func test_ganhar_xp_no_limiar_sobe_exatamente_1_nivel() -> void:
	var instancia := CreatureInstance.new("budew", 1)
	instancia.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
	var limiar := instancia.xp_para_proximo_nivel()
	instancia.ganhar_xp(limiar)
	assert_eq(instancia.nivel, 2)
	assert_eq(instancia.xp, 0)


func test_subir_de_nivel_aumenta_a_vida_maxima_sem_curar() -> void:
	## Como nos jogos: o ganho de PS máximo entra, o dano sofrido continua.
	var instancia := CreatureInstance.new("budew", 10)
	instancia.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
	var maximo_antes := instancia.vida_maxima_efetiva()
	instancia.vida_atual = maximo_antes - 5
	instancia.ganhar_xp(instancia.xp_para_proximo_nivel())
	assert_eq(instancia.nivel, 11)
	assert_gt(instancia.vida_maxima_efetiva(), maximo_antes)
	assert_eq(instancia.vida_atual, instancia.vida_maxima_efetiva() - 5)


func test_ganhar_xp_grande_sobe_varios_niveis_de_uma_vez() -> void:
	var instancia := CreatureInstance.new("budew", 1)
	instancia.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
	instancia.ganhar_xp(1000)
	assert_gt(instancia.nivel, 2)


func test_nivel_nao_ultrapassa_o_maximo() -> void:
	var instancia := CreatureInstance.new("budew", 1)
	instancia.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
	instancia.ganhar_xp(10000000)
	assert_eq(instancia.nivel, CreatureInstance.NIVEL_MAXIMO)
	assert_eq(instancia.xp, 0)


func test_ganhar_xp_no_nivel_maximo_nao_faz_nada() -> void:
	var instancia := CreatureInstance.new("budew", CreatureInstance.NIVEL_MAXIMO)
	instancia.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
	instancia.ganhar_xp(999999)
	assert_eq(instancia.nivel, CreatureInstance.NIVEL_MAXIMO)
	assert_eq(instancia.xp, 0)


func test_geodude_evolui_pra_graveler_ao_atingir_nivel_25() -> void:
	var instancia := CreatureInstance.new("geodude", 24)
	instancia.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
	var vida_maxima_antes := instancia.vida_maxima_efetiva()
	instancia.ganhar_xp(instancia.xp_para_proximo_nivel())
	assert_eq(instancia.nivel, 25)
	assert_eq(instancia.especie_id, "geodude", "não evolui sozinho")
	assert_true(ContadorEvolucao.aceitar(instancia, instancia.evolucao_pendente()))
	assert_eq(instancia.especie_id, "graveler")
	assert_gt(instancia.vida_maxima_efetiva(), vida_maxima_antes, "evolução muda os stats")


func test_shinx_evolui_pra_luxio_ao_atingir_nivel_15() -> void:
	var instancia := CreatureInstance.new("shinx", 14)
	instancia.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
	instancia.ganhar_xp(instancia.xp_para_proximo_nivel())
	assert_eq(instancia.nivel, 15)
	assert_eq(instancia.evolucao_pendente(), "luxio")
	ContadorEvolucao.aceitar(instancia, "luxio")
	assert_eq(instancia.especie_id, "luxio")


func test_evolucao_destrava_golpe_da_nova_forma() -> void:
	## Combusken aprende Double Kick no nível 16, o mesmo da evolução do Torchic.
	var instancia := CreatureInstance.new("torchic", 15)
	instancia.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
	assert_false(instancia.ataques_conhecidos.has("double_kick"))
	instancia.ganhar_xp(instancia.xp_para_proximo_nivel())
	assert_true(ContadorEvolucao.aceitar(instancia, "combusken"))
	assert_eq(instancia.especie_id, "combusken")
	assert_true(instancia.ataques_conhecidos.has("double_kick"))
	assert_true(instancia.golpes_novos.has("double_kick"))


func test_especie_sem_evolucao_por_nivel_nunca_evolui_com_xp() -> void:
	## Pikachu só evolui com Pedra Trovão; Gyarados é forma final.
	for especie_id: String in ["pikachu", "gyarados"]:
		var instancia := CreatureInstance.new(especie_id, 1)
		instancia.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
		instancia.ganhar_xp(10000000)
		assert_eq(instancia.especie_id, especie_id)
	var pikachu := CreatureInstance.new("pikachu", 10)
	assert_eq(pikachu.evolucao_por_item("pedra_trovao"), "", "sem as 10 batalhas (ADR-060)")
	pikachu.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS
	assert_eq(pikachu.evolucao_por_item("pedra_trovao"), "raichu")


func test_batalha_vencida_da_xp_pro_ativo() -> void:
	var graveler := CreatureInstance.new("graveler", 20)
	graveler.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
	graveler.ataques_conhecidos.assign(["tackle"])
	graveler.pp = {"tackle": 35}
	var equipe: Array[CreatureInstance] = [graveler]
	var selvagem := CreatureInstance.new("budew", 5)
	selvagem.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var batalha := BattleService.new(equipe, selvagem, rng)
	var xp_antes := graveler.xp

	batalha.executar_turno({"tipo": "golpe", "golpe": "tackle"}, {"tipo": "nada"})

	assert_eq(batalha.resultado, BattleService.Resultado.VITORIA)
	var ganho := BattleService.calcular_recompensa_xp(selvagem)
	assert_eq(graveler.xp, xp_antes + ganho)
	assert_eq(batalha.xp_ganho, ganho)


func test_log_da_batalha_diz_qual_golpe_saiu_e_qual_entrou() -> void:
	## Auditoria QA-012: com 4 golpes, o log conta o esquecido e o aprendido.
	var lucario := CreatureInstance.new("lucario", 23)
	lucario.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
	var golpes: Array[String] = ["aura_sphere", "force_palm", "swords_dance", "bullet_punch"]
	lucario.ataques_conhecidos.assign(golpes)
	lucario.pp.clear()
	for golpe_id: String in golpes:
		lucario.pp[golpe_id] = AttackRegistry.get_ataque(golpe_id).pp
	lucario.xp = lucario.xp_para_proximo_nivel() - 1
	var equipe: Array[CreatureInstance] = [lucario]
	var selvagem := CreatureInstance.new("budew", 1)
	selvagem.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
	selvagem.vida_atual = 1
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var batalha := BattleService.new(equipe, selvagem, rng)

	batalha.executar_turno({"tipo": "golpe", "golpe": "aura_sphere"}, {"tipo": "nada"})

	assert_eq(batalha.resultado, BattleService.Resultado.VITORIA)
	assert_has(batalha.mensagens, "Lucario esqueceu Swords Dance e aprendeu Brick Break!")


func test_amizade_de_dia_e_de_noite_decide_a_evolucao_do_eevee() -> void:
	var antes := GameState.ciclo_dia_noite_seg
	for caso: Array in [[0.1, "espeon"], [0.9, "umbreon"]]:
		GameState.ciclo_dia_noite_seg = GameState.DURACAO_CICLO_SEG * float(caso[0])
		var eevee := CreatureInstance.new("eevee", 20)
		eevee.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
		eevee.amizade = CreatureInstance.AMIZADE_EVOLUCAO
		eevee.ganhar_xp(eevee.xp_para_proximo_nivel())
		assert_eq(eevee.evolucao_pendente(), caso[1])
		ContadorEvolucao.aceitar(eevee, caso[1])
		assert_eq(eevee.especie_id, caso[1])
	GameState.ciclo_dia_noite_seg = antes
