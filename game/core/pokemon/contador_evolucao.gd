class_name ContadorEvolucao
extends RefCounted
## Regra das 10 batalhas selvagens (Universo Pokémon, ADR-060). Uma batalha é
## válida quando é contra Pokémon selvagem (não treinador nem líder) e termina
## em vitória ou captura; conta uma vez para cada Pokémon do jogador que
## esteve em campo nela (BattleService.participantes). Fuga, derrota e
## batalha abandonada não contam.


## Soma 1 ao contador de cada participante e devolve quem contou.
static func registrar_batalha(batalha: BattleService, selvagem: bool) -> Array[CreatureInstance]:
	var contados: Array[CreatureInstance] = []
	if batalha == null or not selvagem:
		return contados
	if batalha.resultado not in [BattleService.Resultado.VITORIA, BattleService.Resultado.CAPTUROU]:
		return contados
	for membro: CreatureInstance in batalha.participantes:
		if membro.evolucao_liberada():
			continue
		membro.somar_batalhas_selvagens(1)
		membro.registrar(
			(
				"Venceu batalha selvagem (%d/%d)"
				% [membro.batalhas_selvagens, CreatureInstance.BATALHAS_NECESSARIAS]
			)
		)
		contados.append(membro)
	return contados


## Avisa o jogador que este Pokémon já pode evoluir (por nível ou amizade, com
## o contador completo). Não evolui: o aviso pergunta e o jogador decide
## (aceitar). Devolve a espécie oferecida ou "".
static func oferecer(instancia: CreatureInstance) -> String:
	var destino := instancia.evolucao_pendente()
	if destino != "":
		EventBus.evolucao_oferecida.emit(instancia, destino)
	return destino


## Oferece a evolução a todos da equipe que já podem evoluir.
static func oferecer_equipe() -> Array[CreatureInstance]:
	var oferecidos: Array[CreatureInstance] = []
	for membro: CreatureInstance in GameState.equipe_cubelins:
		if oferecer(membro) != "":
			oferecidos.append(membro)
	return oferecidos


## O jogador aceitou: evolui para o destino oferecido (se ainda valer).
static func aceitar(instancia: CreatureInstance, destino: String) -> bool:
	if destino == "" or instancia.evolucao_pendente() != destino:
		return false
	var de := instancia.especie_id
	instancia.evoluir_para(destino)
	EventBus.pokemon_evoluiu.emit(instancia, de, destino)
	EventBus.team_changed.emit()
	EventBus.aviso.emit(
		(
			"%s evoluiu para %s!"
			% [CreatureRegistry.get_creature(de).nome, instancia.especie_def().nome]
		)
	)
	return true
