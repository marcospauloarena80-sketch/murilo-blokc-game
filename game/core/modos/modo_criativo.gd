class_name ModoCriativo
extends RefCounted
## Modo Criativo (D5, D9, D13): blocos sem fim, voo sem carga, sem fome e sem
## prêmios. O estado fica em GameState.modo; aqui só as regras.


static func ativo() -> bool:
	return GameState.modo == GameState.MODO_CRIATIVO


## Novo mundo Criativo: mesmo começo de um jogo novo, mais um estoque de cada
## bloco colocável (no Criativo colocar não gasta o item). A campanha é a da
## Aventura, só para saber quais ginásios estão desbloqueados.
static func iniciar(campanha_aventura: Campanha) -> void:
	GameState.reiniciar_para_novo_jogo()
	GameState.modo = GameState.MODO_CRIATIVO
	GameState.campanha = campanha_aventura
	var ids: Array = ItemRegistry.todos_os_ids()
	ids.sort()
	for item_id: String in ids:
		var def := ItemRegistry.get_item(item_id)
		if def != null and def.bloco_id != BlockRegistry.AR_ID:
			GameState.adicionar_item(item_id, def.stack_maximo)
