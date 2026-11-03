extends GutTest
## Ver docs/01-GDD.md §11 e docs/07-DECISOES.md ADR-040.
## Construção/troca de ativo, ordem do turno e golpes (parte 2/3 dos testes de
## regras do BattleService, separados por causa do limite do gdlint).


func _rng(semente: int = 7) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = semente
	return rng


func _pokemon(especie: String, nivel: int, golpes: Array[String]) -> CreatureInstance:
	var inst := CreatureInstance.new(especie, nivel)
	inst.ataques_conhecidos.clear()
	inst.pp.clear()
	for golpe_id: String in golpes:
		inst.ataques_conhecidos.append(golpe_id)
		inst.pp[golpe_id] = AttackRegistry.get_ataque(golpe_id).pp
	return inst


func _batalha(
	equipe: Array[CreatureInstance], oponente: CreatureInstance, semente: int = 7
) -> BattleService:
	return BattleService.new(equipe, oponente, _rng(semente))


func _golpe(id: String) -> Dictionary:
	return {"tipo": "golpe", "golpe": id}


func _nada() -> Dictionary:
	return {"tipo": "nada"}


func _dupla() -> Array[CreatureInstance]:
	var equipe: Array[CreatureInstance] = [
		CreatureInstance.new("budew", 1), CreatureInstance.new("rookidee", 1)
	]
	return equipe


func test_construtor_escolhe_primeiro_nao_desmaiado_como_ativo() -> void:
	var equipe := _dupla()
	equipe[0].vida_atual = 0
	var batalha := _batalha(equipe, CreatureInstance.new("geodude", 1))
	assert_eq(batalha.indice_ativo, 1)
	assert_eq(batalha.jogador_ativo(), equipe[1])


func test_trocar_ativo_funciona_para_indice_valido() -> void:
	var batalha := _batalha(_dupla(), CreatureInstance.new("geodude", 1))
	assert_true(batalha.trocar_ativo(1))
	assert_eq(batalha.indice_ativo, 1)
	assert_true(batalha.mensagens.has("Vai, Rookidee!"))


func test_trocar_ativo_falha_pra_indice_invalido_ou_o_proprio_ativo() -> void:
	var batalha := _batalha(_dupla(), CreatureInstance.new("geodude", 1))
	assert_false(batalha.trocar_ativo(5))
	assert_false(batalha.trocar_ativo(-1))
	assert_false(batalha.trocar_ativo(0), "já é o ativo")
	assert_eq(batalha.indice_ativo, 0)


func test_trocar_ativo_falha_pra_membro_desmaiado() -> void:
	var equipe := _dupla()
	equipe[1].vida_atual = 0
	var batalha := _batalha(equipe, CreatureInstance.new("geodude", 1))
	assert_false(batalha.trocar_ativo(1))


func test_trocar_ativo_falha_apos_batalha_resolvida() -> void:
	var batalha := _batalha(_dupla(), CreatureInstance.new("geodude", 1))
	batalha.capturar()
	assert_false(batalha.trocar_ativo(1))


func test_mais_rapido_age_primeiro() -> void:
	## Rookidee nv5 (Vel 11) contra Geodude nv5 (Vel 7).
	var equipe: Array[CreatureInstance] = [_pokemon("rookidee", 5, ["tackle"])]
	var batalha := _batalha(equipe, _pokemon("geodude", 5, ["tackle"]))
	assert_gt(batalha.velocidade_efetiva(0), batalha.velocidade_efetiva(1))
	batalha.executar_turno(_golpe("tackle"), _golpe("tackle"))
	assert_eq(batalha.mensagens[0], "Rookidee usou Tackle!")


func test_oponente_mais_rapido_age_primeiro() -> void:
	var equipe: Array[CreatureInstance] = [_pokemon("geodude", 5, ["tackle"])]
	var batalha := _batalha(equipe, _pokemon("rookidee", 5, ["tackle"]))
	batalha.executar_turno(_golpe("tackle"), _golpe("tackle"))
	assert_eq(batalha.mensagens[0], "Rookidee selvagem usou Tackle!")


func test_empate_de_velocidade_e_sorteado_pela_semente() -> void:
	## Velocidades iguais: a ordem vem do sorteio — os dois lados começam em
	## alguma semente, e a mesma semente repete a mesma ordem.
	var primeiros: Dictionary = {}
	for semente in range(1, 21):
		var ordem: Array[String] = []
		for _repeticao in range(2):
			var equipe: Array[CreatureInstance] = [_pokemon("budew", 5, ["tackle"])]
			var batalha := _batalha(equipe, _pokemon("budew", 5, ["tackle"]), semente)
			batalha.executar_turno(_golpe("tackle"), _golpe("tackle"))
			ordem.append(batalha.mensagens[0])
		assert_eq(ordem[0], ordem[1], "semente %d" % semente)
		primeiros[ordem[0]] = true
	assert_true(primeiros.has("Budew usou Tackle!"))
	assert_true(primeiros.has("Budew selvagem usou Tackle!"))


func test_golpe_reduz_a_vida_do_alvo_e_registra_no_log() -> void:
	var equipe: Array[CreatureInstance] = [_pokemon("geodude", 5, ["tackle"])]
	var selvagem := _pokemon("shinx", 5, ["tackle"])
	var vida_antes := selvagem.vida_atual
	var batalha := _batalha(equipe, selvagem)

	batalha.executar_turno(_golpe("tackle"), _nada())

	var perdida := vida_antes - selvagem.vida_atual
	assert_gt(perdida, 0)
	assert_true(batalha.mensagens.has("Shinx selvagem perdeu %d de vida." % perdida))


func test_golpe_desconhecido_nao_faz_nada() -> void:
	## Geodude nv1 ainda não conhece Rock Throw (nível 12).
	var equipe: Array[CreatureInstance] = [CreatureInstance.new("geodude", 1)]
	var selvagem := _pokemon("budew", 1, ["absorb"])
	var vida_selvagem := selvagem.vida_atual
	var vida_jogador := equipe[0].vida_atual
	var batalha := _batalha(equipe, selvagem)
	assert_false(equipe[0].ataques_conhecidos.has("rock_throw"))

	batalha.executar_turno(_golpe("rock_throw"), _golpe("mega_drain"))

	assert_eq(selvagem.vida_atual, vida_selvagem)
	assert_eq(equipe[0].vida_atual, vida_jogador, "o oponente também não usa golpe que não sabe")
	assert_eq(batalha.mensagens.size(), 0)


func test_oponente_derrota_a_equipe_inteira_muda_resultado_pra_derrota() -> void:
	var equipe: Array[CreatureInstance] = [CreatureInstance.new("budew", 1)]
	equipe[0].vida_atual = 1  ## qualquer golpe (dano mínimo 1) derruba
	var batalha := _batalha(equipe, _pokemon("geodude", 30, ["tackle"]))

	batalha.executar_turno(_nada(), _golpe("tackle"))

	assert_eq(batalha.resultado, BattleService.Resultado.DERROTA)
	assert_false(batalha.precisa_trocar())


func test_oponente_derruba_um_membro_mas_a_equipe_continua() -> void:
	var equipe: Array[CreatureInstance] = [
		CreatureInstance.new("budew", 1), CreatureInstance.new("rookidee", 30)
	]
	equipe[0].vida_atual = 1
	var batalha := _batalha(equipe, _pokemon("geodude", 30, ["tackle"]))

	batalha.executar_turno(_nada(), _golpe("tackle"))

	assert_true(equipe[0].esta_desmaiado())
	assert_eq(batalha.resultado, BattleService.Resultado.EM_ANDAMENTO)
	assert_true(batalha.precisa_trocar())
	assert_true(batalha.trocar_ativo(1), "deveria poder trocar pro sobrevivente")


func test_turno_nao_faz_nada_apos_batalha_resolvida() -> void:
	var equipe: Array[CreatureInstance] = [_pokemon("graveler", 30, ["tackle"])]
	var selvagem := _pokemon("budew", 1, ["absorb"])
	var batalha := _batalha(equipe, selvagem)
	batalha.executar_turno(_golpe("tackle"), _golpe("absorb"))
	assert_eq(batalha.resultado, BattleService.Resultado.VITORIA)

	var vida_antes := equipe[0].vida_atual
	var pp_antes := equipe[0].pp_de("tackle")
	batalha.executar_turno(_golpe("tackle"), _golpe("absorb"))

	assert_eq(equipe[0].vida_atual, vida_antes, "batalha resolvida não processa mais ações")
	assert_eq(equipe[0].pp_de("tackle"), pp_antes)
	assert_eq(batalha.mensagens.size(), 0)
