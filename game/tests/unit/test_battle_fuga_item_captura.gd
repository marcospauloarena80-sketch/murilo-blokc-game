extends GutTest
## Ver docs/01-GDD.md §10/§11 e docs/07-DECISOES.md ADR-040.
## Fuga, item (poção), captura e cenário completo (parte 3/3 dos testes de
## regras do BattleService, separados por causa do limite do gdlint).


func _rng(semente: int = 7) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = semente
	return rng


func _equipe_um(especie: String, nivel: int = 5) -> Array[CreatureInstance]:
	var equipe: Array[CreatureInstance] = [CreatureInstance.new(especie, nivel)]
	return equipe


func _batalha(
	equipe: Array[CreatureInstance], oponente: CreatureInstance, semente: int = 7
) -> BattleService:
	return BattleService.new(equipe, oponente, _rng(semente))


func _batalha_vencida() -> BattleService:
	var equipe := _equipe_um("graveler", 30)
	equipe[0].ataques_conhecidos.assign(["tackle"])
	equipe[0].pp = {"tackle": 35}
	var batalha := _batalha(equipe, CreatureInstance.new("budew", 1))
	batalha.executar_turno({"tipo": "golpe", "golpe": "tackle"}, {"tipo": "nada"})
	assert_eq(batalha.resultado, BattleService.Resultado.VITORIA, "pré-condição: venceu")
	return batalha


func test_chance_de_fuga_e_50_por_cento_com_velocidade_igual() -> void:
	var batalha := _batalha(_equipe_um("budew", 5), CreatureInstance.new("budew", 5))
	assert_almost_eq(batalha.chance_de_fuga(), 0.5, 0.001)


func test_chance_de_fuga_maior_com_mais_velocidade() -> void:
	## Rookidee nv5 (Vel 11) foge melhor de Geodude nv5 (Vel 7) do que o contrário.
	var rapido := _batalha(_equipe_um("rookidee", 5), CreatureInstance.new("geodude", 5))
	var lento := _batalha(_equipe_um("geodude", 5), CreatureInstance.new("rookidee", 5))
	assert_gt(rapido.chance_de_fuga(), 0.5)
	assert_lt(lento.chance_de_fuga(), 0.5)


func test_chance_de_fuga_e_limitada_entre_0_1_e_0_95() -> void:
	var muito_rapido := _batalha(_equipe_um("rookidee", 30), CreatureInstance.new("geodude", 1))
	var muito_lento := _batalha(_equipe_um("geodude", 1), CreatureInstance.new("rookidee", 30))
	assert_almost_eq(muito_rapido.chance_de_fuga(), 0.95, 0.001)
	assert_almost_eq(muito_lento.chance_de_fuga(), 0.1, 0.001)


func test_paralisia_atrapalha_a_fuga() -> void:
	var batalha := _batalha(_equipe_um("rookidee", 5), CreatureInstance.new("geodude", 5))
	var antes := batalha.chance_de_fuga()
	batalha.jogador_ativo().status = "paralisado"
	assert_lt(batalha.chance_de_fuga(), antes)


func test_tentar_fugir_sucesso_muda_resultado() -> void:
	var batalha := _batalha(_equipe_um("budew", 5), CreatureInstance.new("budew", 5))
	var sucesso := batalha.tentar_fugir(0.1)  # bem abaixo da chance de 0.5
	assert_true(sucesso)
	assert_eq(batalha.resultado, BattleService.Resultado.FUGIU)


func test_tentar_fugir_falha_mantem_batalha_em_andamento() -> void:
	var batalha := _batalha(_equipe_um("budew", 5), CreatureInstance.new("budew", 5))
	var sucesso := batalha.tentar_fugir(0.9)  # bem acima da chance de 0.5
	assert_false(sucesso)
	assert_eq(batalha.resultado, BattleService.Resultado.EM_ANDAMENTO)


func test_tentar_fugir_falha_apos_batalha_resolvida() -> void:
	var batalha := _batalha_vencida()
	assert_false(batalha.tentar_fugir(0.0))
	assert_eq(batalha.resultado, BattleService.Resultado.VITORIA)


func test_fuga_impossivel_contra_treinador() -> void:
	var batalha := _batalha(_equipe_um("rookidee", 20), CreatureInstance.new("magikarp", 5))
	batalha.de_treinador = true
	assert_false(batalha.tentar_fugir(0.0))
	assert_eq(batalha.resultado, BattleService.Resultado.EM_ANDAMENTO)


func test_usar_pocao_cura_ate_o_maximo() -> void:
	var alvo := CreatureInstance.new("budew", 5)
	alvo.vida_atual = 1
	var batalha := _batalha(_equipe_um("rookidee"), CreatureInstance.new("geodude", 1))

	batalha.usar_pocao(alvo, 999)

	assert_eq(alvo.vida_atual, alvo.vida_maxima_efetiva())


func test_usar_pocao_nao_ultrapassa_o_maximo_com_cura_pequena() -> void:
	var alvo := CreatureInstance.new("budew", 5)
	var vida_maxima := alvo.vida_maxima_efetiva()
	alvo.vida_atual = vida_maxima - 2
	var batalha := _batalha(_equipe_um("rookidee"), CreatureInstance.new("geodude", 1))

	batalha.usar_pocao(alvo, 1)

	assert_eq(alvo.vida_atual, vida_maxima - 1)


func test_pocao_nao_revive_desmaiado() -> void:
	var alvo := CreatureInstance.new("budew", 5)
	alvo.vida_atual = 0
	var batalha := _batalha(_equipe_um("rookidee"), CreatureInstance.new("geodude", 1))

	batalha.usar_pocao(alvo, 999)

	assert_true(alvo.esta_desmaiado())


func test_item_no_turno_cura_antes_do_golpe_e_gasta_a_vez() -> void:
	## Item age antes dos golpes e ocupa a ação do jogador: o oponente não leva dano.
	var equipe := _equipe_um("rookidee", 10)
	var ativo := equipe[0]
	ativo.vida_atual = 1
	var selvagem := CreatureInstance.new("geodude", 5)
	var vida_selvagem := selvagem.vida_atual
	var batalha := _batalha(equipe, selvagem)

	batalha.executar_turno({"tipo": "item", "cura": 15}, {"tipo": "nada"})

	assert_eq(ativo.vida_atual, mini(16, ativo.vida_maxima_efetiva()))
	assert_eq(selvagem.vida_atual, vida_selvagem)
	assert_true(batalha.mensagens[0].begins_with("Rookidee recuperou"))


func test_capturar_muda_resultado() -> void:
	var batalha := _batalha(_equipe_um("budew"), CreatureInstance.new("geodude", 1))
	batalha.capturar()
	assert_eq(batalha.resultado, BattleService.Resultado.CAPTUROU)


func test_batalha_completa_ate_vitoria() -> void:
	var equipe := _equipe_um("geodude", 10)
	var selvagem := CreatureInstance.new("budew", 3)
	var batalha := _batalha(equipe, selvagem, 42)

	var guarda := 0
	while batalha.resultado == BattleService.Resultado.EM_ANDAMENTO and guarda < 50:
		batalha.executar_turno(
			{"tipo": "golpe", "golpe": "tackle"}, {"tipo": "golpe", "golpe": "absorb"}
		)
		guarda += 1

	assert_eq(batalha.resultado, BattleService.Resultado.VITORIA)
	assert_lt(guarda, 50, "não deveria travar em loop infinito")
	assert_gt(batalha.xp_ganho, 0)
