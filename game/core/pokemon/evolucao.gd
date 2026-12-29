class_name Evolucao
extends RefCounted
## Evolução fora de batalha (ADR-043): pedra ou item usado no Laboratório e
## troca simulada com a Professora Lina (o jogo é single-player). Tudo é
## validado antes; o item só é consumido quando a evolução acontece.


## Itens evolutivos que o jogador tem e que fazem esta instância evoluir.
## Pedras e trocas também exigem as 10 batalhas selvagens (ADR-060) e
## respeitam o "Impedir evolução".
static func itens_que_servem(instancia: CreatureInstance) -> Array[String]:
	var itens: Array[String] = []
	if instancia.bloquear_evolucao:
		return itens
	for item_id: String in ItemRegistry.todos_os_ids():
		var def := ItemRegistry.get_item(item_id)
		if def == null or not def.eh_evolutivo or Bolsa.contar(item_id) <= 0:
			continue
		if instancia.evolucao_por_item(item_id) != "":
			itens.append(item_id)
	return itens


## {"para": especie, "item": item pedido ou ""}; vazio se não evolui por troca
## ou se falta o item que a espécie precisa segurar.
static func troca_possivel(instancia: CreatureInstance) -> Dictionary:
	if instancia.bloquear_evolucao or not instancia.evolucao_liberada():
		return {}
	for evolucao: Dictionary in instancia.especie_def().evolucoes:
		if String(evolucao.get("metodo", "")) != "troca":
			continue
		var item := String(evolucao.get("valor", ""))
		if item == "0":
			item = ""
		var para := String(evolucao.get("para", ""))
		if CreatureRegistry.get_creature(para) == null:
			continue
		if item == "" or Bolsa.contar(item) > 0:
			return {"para": para, "item": item}
	return {}


## Item que falta para a troca (para explicar ao jogador); "" se não falta nada.
static func item_faltando_para_troca(instancia: CreatureInstance) -> String:
	if not troca_possivel(instancia).is_empty():
		return ""
	for evolucao: Dictionary in instancia.especie_def().evolucoes:
		if String(evolucao.get("metodo", "")) == "troca":
			return String(evolucao.get("valor", ""))
	return ""


static func usar_item(instancia: CreatureInstance, item_id: String) -> bool:
	if instancia.bloquear_evolucao:
		return false
	var destino := instancia.evolucao_por_item(item_id)
	if destino == "" or not Bolsa.consumir(item_id, 1):
		return false
	var nome := ItemRegistry.get_item(item_id).nome
	instancia.registrar("Usou %s" % nome)
	instancia.evoluir_para(destino)
	EventBus.team_changed.emit()
	return true


## O Pokémon vai e volta na troca simulada: nunca sai da equipe nem do depósito.
static func trocar(instancia: CreatureInstance) -> bool:
	var troca := troca_possivel(instancia)
	if troca.is_empty():
		return false
	var item := String(troca["item"])
	if item != "" and not Bolsa.consumir(item, 1):
		return false
	instancia.registrar("Troca simulada com a Professora Lina")
	instancia.evoluir_para(String(troca["para"]))
	EventBus.team_changed.emit()
	return true


## Poções de evolução que o jogador tem e que esta instância aceita agora.
static func pocoes_que_servem(instancia: CreatureInstance) -> Array[String]:
	var pocoes: Array[String] = []
	for item_id: String in ItemRegistry.todos_os_ids():
		var def := ItemRegistry.get_item(item_id)
		if def == null or not def.eh_pocao_evolucao or Bolsa.contar(item_id) <= 0:
			continue
		if motivo_recusa_pocao(instancia, item_id) == "":
			pocoes.append(item_id)
	return pocoes


## Por que a poção não pode ser usada agora ("" = pode). Nunca consome.
static func motivo_recusa_pocao(instancia: CreatureInstance, item_id: String) -> String:
	var def := ItemRegistry.get_item(item_id)
	if def == null or not def.eh_pocao_evolucao:
		return "Isso não é uma poção de evolução."
	if not instancia.tem_evolucao():
		return "%s não evolui." % instancia.especie_def().nome
	if instancia.bloquear_evolucao:
		return "A evolução de %s está impedida." % instancia.nome_exibido()
	if instancia.evolucao_liberada():
		return (
			"%s já completou as %d batalhas."
			% [instancia.nome_exibido(), CreatureInstance.BATALHAS_NECESSARIAS]
		)
	if Bolsa.contar(item_id) <= 0:
		return "Você não tem %s." % def.nome
	return ""


## Usa a poção: soma batalhas ao contador e, se o requisito natural de nível
## já foi atingido, oferece a evolução (o jogador aceita ou adia). Devolve ""
## quando usou; senão o motivo (e nada é consumido).
static func usar_pocao(instancia: CreatureInstance, item_id: String) -> String:
	var motivo := motivo_recusa_pocao(instancia, item_id)
	if motivo != "":
		return motivo
	if not Bolsa.consumir(item_id, 1):
		return "Você não tem %s." % ItemRegistry.get_item(item_id).nome
	var def := ItemRegistry.get_item(item_id)
	var somadas := instancia.somar_batalhas_selvagens(def.batalhas_concedidas)
	instancia.registrar(
		(
			"Usou %s (+%d, %d/%d)"
			% [
				def.nome,
				somadas,
				instancia.batalhas_selvagens,
				CreatureInstance.BATALHAS_NECESSARIAS
			]
		)
	)
	ContadorEvolucao.oferecer(instancia)  ## o jogador aceita ou adia
	EventBus.team_changed.emit()
	return ""
