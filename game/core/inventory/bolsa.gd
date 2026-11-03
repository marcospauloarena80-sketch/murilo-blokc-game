class_name Bolsa
extends RefCounted
## Itens do jogador somando barra e mochila (ADR-043): contar e consumir em um
## lugar só, para evolução, loja e troca usarem a mesma regra. Consumir é tudo
## ou nada: sem quantidade suficiente, nada sai do inventário.


static func contar(item_id: String) -> int:
	return (
		GameState.inventario_hotbar.contar(item_id) + GameState.inventario_mochila.contar(item_id)
	)


## Junta pilhas iguais e ordena por categoria e nome; durabilidade preservada.
static func organizar(modelo: InventoryModel) -> void:
	var slots: Array = modelo.serializar().filter(
		func(s: Dictionary) -> bool: return not s.is_empty()
	)
	var juntos: Array = []
	for slot: Dictionary in slots:
		var def := ItemRegistry.get_item(String(slot["item_id"]))
		var pilha_aberta: Dictionary = {}
		if def != null and not slot.has("durabilidade_restante"):
			for outro: Dictionary in juntos:
				if (
					outro["item_id"] == slot["item_id"]
					and not outro.has("durabilidade_restante")
					and int(outro["quantidade"]) < def.stack_maximo
				):
					pilha_aberta = outro
					break
		if pilha_aberta.is_empty():
			juntos.append(slot.duplicate())
			continue
		var total := int(pilha_aberta["quantidade"]) + int(slot["quantidade"])
		pilha_aberta["quantidade"] = mini(total, def.stack_maximo)
		if total > def.stack_maximo:
			var resto := slot.duplicate()
			resto["quantidade"] = total - def.stack_maximo
			juntos.append(resto)
	juntos.sort_custom(_antes)
	modelo.carregar_serializado(juntos)


static func _antes(a: Dictionary, b: Dictionary) -> bool:
	var def_a := ItemRegistry.get_item(String(a["item_id"]))
	var def_b := ItemRegistry.get_item(String(b["item_id"]))
	var cat_a := ItemDef.CATEGORIAS.find(def_a.categoria()) if def_a else 99
	var cat_b := ItemDef.CATEGORIAS.find(def_b.categoria()) if def_b else 99
	if cat_a != cat_b:
		return cat_a < cat_b
	return String(a["item_id"]) < String(b["item_id"])


static func consumir(item_id: String, quantidade: int = 1) -> bool:
	if quantidade <= 0 or contar(item_id) < quantidade:
		return false
	var da_barra: int = mini(quantidade, GameState.inventario_hotbar.contar(item_id))
	if da_barra > 0:
		GameState.inventario_hotbar.remover(item_id, da_barra)
	var resto := quantidade - da_barra
	if resto > 0:
		GameState.inventario_mochila.remover(item_id, resto)
	return true
