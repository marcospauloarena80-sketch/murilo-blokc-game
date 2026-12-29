class_name MissoesMapa
extends RefCounted
## Marcadores de missão no minimapa (consolidação 08/nov). Regras puras: lê
## GameState, os NPCs do mundo e as entradas dos ginásios físicos e devolve a
## lista de marcadores. Quem desenha é a CamadaMapa.
##
## Estados: "disponivel" (NPC com missão a oferecer, o mesmo "!" de Npc, ou o
## ginásio da vez), "ativa" (missão em andamento, no alvo quando há um lugar:
## o treinador de "vencer_treinador"; senão em quem deu a missão) e
## "concluida" (discreta, nunca pulsa). Prioridade: ativa > ginásio da vez >
## missão disponível > concluída; só a de maior prioridade pulsa. Ginásio
## ainda trancado não aparece (não revela o que vem depois).

const DISPONIVEL: String = "disponivel"
const ATIVA: String = "ativa"
const CONCLUIDA: String = "concluida"
const PRIORIDADE_ATIVA: int = 3
const PRIORIDADE_GINASIO: int = 2
const PRIORIDADE_DISPONIVEL: int = 1
const PRIORIDADE_CONCLUIDA: int = 0


## npcs: nós Npc (grupo "npc"); entradas: tipo do ginásio -> Vector3 da porta.
static func coletar(npcs: Array, entradas: Dictionary) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	var usados: Dictionary = {}  ## Npc -> true (um marcador por NPC)
	var ativa := _marcador_ativo(npcs)
	if not ativa.is_empty():
		usados[ativa["no"]] = true
		lista.append(ativa)
	for no: Variant in npcs:
		var npc := no as Npc
		if npc == null or npc.def == null or usados.has(npc) or npc.def.oferece_quest_id == "":
			continue
		var quest := QuestRegistry.get_quest(npc.def.oferece_quest_id)
		if quest == null or GameState.quest_atual_id == quest.quest_id:
			continue
		if GameState.quests_concluidas.has(quest.quest_id):
			if not quest.repetivel:
				lista.append(_novo(npc, quest.nome, "Missão concluída.", CONCLUIDA, npc))
			continue
		if QuestRegistry.liberada(quest.quest_id):
			var texto := "%s tem uma missão: %s" % [npc.def.nome, quest.descricao]
			lista.append(_novo(npc, quest.nome, texto, DISPONIVEL, npc))
	for tipo: String in entradas:
		var m := _marcador_ginasio(tipo, entradas[tipo] as Vector3)
		if not m.is_empty():
			lista.append(m)
	return lista


## Índice do marcador que pulsa (maior prioridade, fora as concluídas); -1 = nenhum.
static func principal(lista: Array[Dictionary]) -> int:
	var melhor := -1
	for i in range(lista.size()):
		var p := int(lista[i]["prioridade"])
		if p <= PRIORIDADE_CONCLUIDA:
			continue
		if melhor < 0 or p > int(lista[melhor]["prioridade"]):
			melhor = i
	return melhor


static func _marcador_ativo(npcs: Array) -> Dictionary:
	var quest := GameState.quest_atual()
	if quest == null:
		return {}
	var alvo: Npc = null
	var doador: Npc = null
	for no: Variant in npcs:
		var npc := no as Npc
		if npc == null or npc.def == null:
			continue
		if quest.tipo == "vencer_treinador" and npc.def.abre_arena == quest.alvo_id:
			alvo = npc
		if npc.def.npc_id == quest.npc_id:
			doador = npc
	var lugar := alvo if alvo != null else doador
	if lugar == null:
		return {}
	var texto := (
		"%s (%d/%d)" % [quest.descricao, GameState.progresso_quest_atual, quest.quantidade_alvo]
	)
	if alvo == null:
		texto += "\nQuem deu a missão: %s." % doador.def.nome
	return _novo(lugar, quest.nome, texto, ATIVA, lugar)


static func _marcador_ginasio(tipo: String, entrada: Vector3) -> Dictionary:
	var campanha := GameState.campanha
	if campanha.posicao(tipo) < 0:
		return {}
	var nome := "Ginásio %s" % TabelaTipos.nome(tipo)
	var m := {
		"id": "ginasio_" + tipo,
		"titulo": nome,
		"x": entrada.x,
		"z": entrada.z,
		"ginasio": true,
		"no": null,
	}
	if campanha.ginasios_vencidos.has(tipo):
		m["estado"] = CONCLUIDA
		m["prioridade"] = PRIORIDADE_CONCLUIDA
		m["detalhe"] = "Insígnia conquistada."
		return m
	if not GinasioFisico.ginasio_liberado(tipo):
		return {}
	m["estado"] = DISPONIVEL
	m["prioridade"] = PRIORIDADE_GINASIO
	m["detalhe"] = "Próximo desafio: vença o líder do %s." % nome
	return m


static func _novo(
	lugar: Node3D, titulo: String, detalhe: String, estado: String, no: Node
) -> Dictionary:
	var prioridade := PRIORIDADE_DISPONIVEL
	if estado == ATIVA:
		prioridade = PRIORIDADE_ATIVA
	elif estado == CONCLUIDA:
		prioridade = PRIORIDADE_CONCLUIDA
	return {
		"id": String(no.name),
		"titulo": titulo,
		"detalhe": detalhe,
		"estado": estado,
		"prioridade": prioridade,
		"x": lugar.global_position.x,
		"z": lugar.global_position.z,
		"ginasio": false,
		"no": no,
	}
