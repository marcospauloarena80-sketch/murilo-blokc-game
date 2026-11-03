extends GutTest
## ADR-033: na tela, quando o oponente é mais rápido e derruba o ativo, o ativo
## desmaiado não contra-ataca. Reproduz o cenário do playtest (Rookidee nível 1
## contra o Shinx do Diego) sem depender de sorteio: o Shinx só conhece Tackle
## (nunca erra) e o Rookidee está com 1 de vida, então o golpe é sempre letal.

const BattleScreenScene := preload("res://ui/battle_screen/battle_screen.tscn")


func before_each() -> void:
	GameState.equipe_cubelins = [
		CreatureInstance.new("rookidee", 1), CreatureInstance.new("graveler", 30)
	]
	GameState.deposito_cubelins = []
	GameState.inventario_hotbar = InventoryModel.new(8)
	GameState.inventario_mochila = InventoryModel.new(24)


func after_each() -> void:
	GameState.equipe_cubelins = []
	GameState.mudar_estado(GameState.State.PLAYING)


func test_oponente_mais_rapido_derruba_e_o_desmaiado_nao_contra_ataca() -> void:
	var tela := BattleScreenScene.instantiate() as BattleScreen
	add_child_autofree(tela)
	var gerador := RandomNumberGenerator.new()
	gerador.seed = 7
	tela.gerador = gerador
	tela._abrir_arena("faisca")  ## Shinx nv.14 é bem mais rápido que o Rookidee nv.1
	var oponente := tela._batalha.selvagem
	oponente.ataques_conhecidos.assign(["tackle"])
	oponente.pp = {"tackle": 35}
	var vida_do_oponente := oponente.vida_atual
	var rookidee := GameState.equipe_cubelins[0]
	rookidee.vida_atual = 1
	assert_gt(
		tela._batalha.velocidade_efetiva(1),
		tela._batalha.velocidade_efetiva(0),
		"pré-condição do cenário"
	)

	tela._ao_atacar(0)

	assert_true(rookidee.esta_desmaiado())
	assert_eq(rookidee.xp, 0)
	assert_eq(oponente.vida_atual, vida_do_oponente, "o desmaiado não causou dano")
	for linha: String in tela._batalha.mensagens:
		assert_false(linha.begins_with("Rookidee usou"), "sem contra-ataque do desmaiado: " + linha)
	assert_true(tela._batalha.precisa_trocar())
	assert_true(tela._painel_escolha.visible, "a tela pede a troca forçada")
	assert_null(tela._painel_escolha.get_node_or_null("BotaoVoltar"))
