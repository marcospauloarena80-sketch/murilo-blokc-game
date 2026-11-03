extends GutTest
## Ver docs/01-GDD.md §11 e docs/07-DECISOES.md ADR-040. Balanço da missão
## quest_05_tutorial_de_combate (derrotar um Geodude): ela vem depois da
## quest_06 (capturar um Budew), então a equipe do jogador nesse ponto é o
## presente da Lina (Charmander) mais o Budew capturado. A missão precisa ser
## vencível mesmo com a sorte toda contra: rolagem mínima pro jogador,
## máxima pro selvagem, sem crítico, e o selvagem sempre com o golpe mais forte.

const ROLAGEM_MIN: float = 0.85
const ROLAGEM_MAX: float = 1.0


func _maior_dano(atacante: CreatureInstance, alvo: CreatureInstance, rolagem: float) -> int:
	var maior := 0
	for golpe_id: String in atacante.ataques_conhecidos:
		var golpe := AttackRegistry.get_ataque(golpe_id)
		var dano := BattleService.calcular_dano(atacante, alvo, golpe, 1.0, 1.0, "", false, rolagem)
		maior = maxi(maior, dano)
	return maior


func _sofrer(alvo: CreatureInstance, dano: int) -> void:
	alvo.vida_atual = maxi(0, alvo.vida_atual - dano)


func test_missao_5_e_vencivel_no_pior_caso() -> void:
	var quest := QuestRegistry.get_quest("quest_05_tutorial_de_combate")
	var presente := CreatureInstance.new(
		QuestRegistry.get_quest("quest_04_mineracao").recompensa_cubelin,
		QuestTracker.NIVEL_CUBELIN_PRESENTE
	)
	var capturado := CreatureInstance.new(
		QuestRegistry.get_quest("quest_06_primeira_captura").alvo_id,
		BattleScreen.NIVEL_SELVAGEM_PADRAO
	)
	var selvagem := CreatureInstance.new(quest.alvo_id, BattleScreen.NIVEL_SELVAGEM_PADRAO)
	assert_false(presente.esta_desmaiado())

	## Turno 1: troca voluntária pro Budew; o selvagem bate de graça.
	_sofrer(capturado, _maior_dano(selvagem, capturado, ROLAGEM_MAX))
	## Depois: empate de velocidade conta a favor do selvagem (pior caso).
	var jogador_primeiro := capturado.stat("spe") > selvagem.stat("spe")
	var guarda := 0
	while not capturado.esta_desmaiado() and not selvagem.esta_desmaiado() and guarda < 50:
		if jogador_primeiro:
			_sofrer(selvagem, _maior_dano(capturado, selvagem, ROLAGEM_MIN))
			if not selvagem.esta_desmaiado():
				_sofrer(capturado, _maior_dano(selvagem, capturado, ROLAGEM_MAX))
		else:
			_sofrer(capturado, _maior_dano(selvagem, capturado, ROLAGEM_MAX))
			if not capturado.esta_desmaiado():
				_sofrer(selvagem, _maior_dano(capturado, selvagem, ROLAGEM_MIN))
		guarda += 1

	assert_true(selvagem.esta_desmaiado(), "missão 5 precisa ser vencível")
	assert_false(capturado.esta_desmaiado(), "o Budew deveria sobreviver no pior caso")
