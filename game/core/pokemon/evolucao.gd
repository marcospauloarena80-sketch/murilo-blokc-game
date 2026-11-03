class_name Evolucao
extends RefCounted
## Evolução fora de batalha (ADR-043): pedra ou item usado no Laboratório e
## troca simulada com a Professora Lina (o jogo é single-player). Tudo é
## validado antes; o item só é consumido quando a evolução acontece.


## Itens evolutivos que o jogador tem e que fazem esta instância evoluir.
static func itens_que_servem(instancia: CreatureInstance) -> Array[String]:
	var itens: Array[String] = []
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
