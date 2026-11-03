extends GutTest
## Ver docs/01-GDD.md §11/§12 e docs/07-DECISOES.md ADR-022.


func before_each() -> void:
	GameState.equipe_cubelins = []


func after_each() -> void:
	GameState.equipe_cubelins = []


func test_curar_no_refugio_restaura_vida_fome_e_energia_do_jogador() -> void:
	GameState.vida_atual = 1
	GameState.fome_atual = 2
	GameState.energia_atual = 3

	GameState.curar_no_refugio()

	assert_eq(GameState.vida_atual, GameState.vida_maxima)
	assert_eq(GameState.fome_atual, GameState.fome_maxima)
	assert_eq(GameState.energia_atual, GameState.energia_maxima)


func test_curar_no_refugio_restaura_a_equipe_inteira() -> void:
	## Vida, PP e condição de todos — inclusive de quem desmaiou.
	var ativo := CreatureInstance.new("geodude", 5)
	ativo.vida_atual = 1
	var golpe_id: String = ativo.ataques_conhecidos[0]
	ativo.pp[golpe_id] = 0
	ativo.status = "envenenado"
	var desmaiado := CreatureInstance.new("budew", 5)
	desmaiado.vida_atual = 0
	GameState.equipe_cubelins = [ativo, desmaiado]

	GameState.curar_no_refugio()

	assert_eq(ativo.vida_atual, ativo.vida_maxima_efetiva())
	assert_eq(ativo.pp_de(golpe_id), AttackRegistry.get_ataque(golpe_id).pp)
	assert_eq(ativo.status, "")
	assert_eq(desmaiado.vida_atual, desmaiado.vida_maxima_efetiva())
