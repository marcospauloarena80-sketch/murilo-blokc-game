class_name DesafioLendario
extends RefCounted
## Liga os desafios lendários (Lendarios, lógica pura) ao jogo: conquista ao
## vencer a batalha "lendario_<espécie>", contagem de usos quando o lendário
## entra em campo e bloqueio do esgotado. No Criativo nada disto vale: não se
## conquista lendário e o limite não se aplica (a campanha do Criativo é só uma
## cópia de leitura da Aventura; o save da Aventura não muda).

## Batalha que está sendo vigiada e os Pokémon dela já contados (cada um conta
## uma vez por batalha).
static var _vigiada: BattleService = null
static var _contados: Array[CreatureInstance] = []


## Chamado uma vez pelo GameState ao iniciar.
static func ligar() -> void:
	if not EventBus.treinador_vencido.is_connected(_ao_vencer):
		EventBus.treinador_vencido.connect(_ao_vencer)
	if not EventBus.pokemon_evoluiu.is_connected(_ao_evoluir):
		EventBus.pokemon_evoluiu.connect(_ao_evoluir)


static func _ao_vencer(arena_id: String) -> void:
	if Lendarios.eh_arena(arena_id):
		conquistar_pela_vitoria(arena_id)


static func _ao_evoluir(_instancia: RefCounted, de: String, para: String) -> void:
	if not ModoCriativo.ativo():
		Lendarios.transferir_evolucao(GameState.campanha.lendarios, de, para)


## Vitória no desafio: captura garantida (vai para a equipe ou o depósito),
## registro na Pokédex e ficha de usos. Devolve o Pokémon (null se não valeu).
static func conquistar_pela_vitoria(arena_id: String) -> CreatureInstance:
	if ModoCriativo.ativo():
		EventBus.aviso.emit("Treino no Criativo: o lendário não é conquistado.")
		return null
	var campanha := GameState.campanha
	var especie := arena_id.trim_prefix(Lendarios.PREFIXO_ARENA)
	if Lendarios.motivo_bloqueio(campanha, especie) != "":
		return null
	var nivel := Lendarios.nivel_do_desafio(campanha, especie)
	var conquistado := CreatureInstance.new(especie, nivel)
	conquistado.registrar(
		(
			"Conquistado no Desafio Lendário do Ginásio %s no Nv.%d"
			% [TabelaTipos.nome(String(Lendarios.entrada(especie)["mundo"])), nivel]
		)
	)
	Lendarios.conquistar(campanha.lendarios, especie, campanha)
	GameState.adicionar_cubelin(conquistado)
	EventBus.creature_captured.emit(especie)
	EventBus.aviso.emit(
		(
			"%s foi conquistado! Ele pode lutar em até %d batalhas."
			% [conquistado.especie_def().nome, Lendarios.LIMITE_USOS]
		)
	)
	return conquistado


## Fora do Criativo, o lendário esgotado (ou sem ficha) não conta como apto.
static func pode_lutar(membro: CreatureInstance) -> bool:
	if ModoCriativo.ativo():
		return true
	return Lendarios.pode_entrar_em_campo(GameState.campanha.lendarios, membro.especie_id)


## Chamado pela BattleScreen a cada atualização. Na 1ª vez de cada batalha tira
## da equipe da batalha os lendários que não podem lutar; depois conta 1 uso
## para cada lendário que entrou em campo (BattleService.participantes).
## Devolve as linhas novas para o log da batalha.
static func vigiar_batalha(batalha: BattleService) -> Array[String]:
	var linhas: Array[String] = []
	if batalha == null or ModoCriativo.ativo():
		return linhas
	var registro := GameState.campanha.lendarios
	if not is_same(batalha, _vigiada):
		_vigiada = batalha
		_contados.clear()
		linhas.append_array(_tirar_quem_nao_pode_lutar(batalha, registro))
	for membro: CreatureInstance in batalha.participantes:
		if _contados.has(membro):
			continue
		_contados.append(membro)
		var ficha := Lendarios.registrar_uso(registro, membro.especie_id)
		if not ficha.is_empty():
			linhas.append(
				(
					"%s entrou em campo: batalha de lendário %d/%d."
					% [membro.nome_exibido(), int(ficha["utilizacoes"]), Lendarios.LIMITE_USOS]
				)
			)
	return linhas


static func _tirar_quem_nao_pode_lutar(
	batalha: BattleService, registro: Dictionary
) -> Array[String]:
	var linhas: Array[String] = []
	var aptos: Array[CreatureInstance] = []
	for membro: CreatureInstance in batalha.equipe:
		if Lendarios.pode_entrar_em_campo(registro, membro.especie_id):
			aptos.append(membro)
		else:
			linhas.append(Lendarios.motivo_fora_de_campo(registro, membro.especie_id))
	if linhas.is_empty():
		return linhas
	## Cópia da equipe sem os bloqueados: a equipe do jogador não muda.
	batalha.equipe = aptos
	batalha.indice_ativo = -1
	for i in range(aptos.size()):
		if not aptos[i].esta_desmaiado():
			batalha.indice_ativo = i
			break
	batalha.participantes.clear()
	if batalha.indice_ativo >= 0:
		batalha.participantes.append(aptos[batalha.indice_ativo])
	return linhas
