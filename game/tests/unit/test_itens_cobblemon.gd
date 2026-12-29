extends GutTest
## Itens do Cobblemon (W5, D10): os 492 itens do lang en_us.json do mod terminam
## mapeados para um item do jogo ou excluídos com motivo, sem id repetido, e os
## itens novos têm ItemDef coerente (data/pokemon/itens_cobblemon.json, gerado
## por tools/pokemon/gerar_itens.py).

const CAMINHO: String = "res://data/pokemon/itens_cobblemon.json"
const SEM_EFEITO: String = "Efeito ainda não implementado nesta versão."

var _dados: Dictionary


func before_all() -> void:
	_dados = JSON.parse_string(FileAccess.get_file_as_string(CAMINHO))


func test_todo_item_do_lang_tem_destino_e_nenhum_se_repete() -> void:
	var itens: Array = _dados["itens"]
	var excluidos: Array = _dados["excluidos"]
	assert_eq(
		itens.size() + excluidos.size(), int(_dados["total_lang"]), "492 itens do lang cobertos"
	)
	var vistos: Dictionary = {}
	for e: Dictionary in itens + excluidos:
		var cid := String(e["cobblemon_id"])
		assert_false(vistos.has(cid), "cobblemon_id repetido: " + cid)
		vistos[cid] = true
	for e: Dictionary in excluidos:
		assert_gt(String(e["motivo"]).length(), 10, "excluído sem motivo: %s" % e["cobblemon_id"])


func test_todo_item_mapeado_existe_no_jogo_com_icone_e_ids_novos_sao_unicos() -> void:
	var novos: Dictionary = {}
	for e: Dictionary in _dados["itens"]:
		var id := String(e["id"])
		assert_not_null(ItemRegistry.get_item(id), "%s -> %s sem ItemDef" % [e["cobblemon_id"], id])
		assert_true(IconesItens.NOMES.has(id), "%s sem ícone" % id)
		if not e["existente"]:
			assert_false(novos.has(id), "id novo repetido: " + id)
			novos[id] = true
	assert_gt(novos.size(), 300)


func test_itens_novos_tem_dados_coerentes() -> void:
	for e: Dictionary in _dados["itens"]:
		if e["existente"]:
			continue
		var def: ItemDef = ItemRegistry.get_item(String(e["id"]))
		if def == null:
			continue
		var id := def.id
		assert_eq(def.origem_cobblemon, "cobblemon:" + String(e["cobblemon_id"]), id)
		assert_true(
			ItemDef.CATEGORIAS.has(def.categoria()), "%s: categoria %s" % [id, def.categoria()]
		)
		assert_between(def.nivel_liberacao, 0, 18, id)
		assert_gt(def.valor_venda, 0, id)
		assert_true(def.raridade in ["comum", "incomum", "raro", "lendario"], id)
		assert_eq(def.efeito_implementado, bool(e["efeito_implementado"]), id)
		if def.efeito_implementado:
			assert_false(def.descricao.contains(SEM_EFEITO), id)
		else:
			assert_true(def.descricao.ends_with(SEM_EFEITO), "%s sem aviso de efeito" % id)


func test_remedios_com_efeito_sao_usaveis_e_sem_efeito_nao() -> void:
	for e: Dictionary in _dados["itens"]:
		if e["existente"]:
			continue
		var def: ItemDef = ItemRegistry.get_item(String(e["id"]))
		if def != null and def.eh_remedio:
			assert_eq(UsoItem.usavel_em_pokemon(def), def.efeito_implementado, def.id)


func test_produtos_novos_da_loja_existem() -> void:
	for produto: Dictionary in Loja.produtos():
		assert_not_null(ItemRegistry.get_item(String(produto["item"])), String(produto["item"]))
