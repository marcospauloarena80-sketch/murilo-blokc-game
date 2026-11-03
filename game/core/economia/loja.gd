class_name Loja
extends RefCounted
## Loja da Aventura (ADR-043), lida de data/loja/catalogo.json. Compra em uma
## chamada só, com todas as verificações antes de mexer em qualquer coisa:
## modo, insígnias, limite por campanha, saldo e espaço no inventário. Só
## depois debita, entrega e registra. Devolve "" ou o motivo da recusa.

const CAMINHO: String = "res://data/loja/catalogo.json"

static var _produtos: Array[Dictionary] = []


static func produtos() -> Array[Dictionary]:
	if _produtos.is_empty():
		var dados: Variant = JSON.parse_string(FileAccess.get_file_as_string(CAMINHO))
		for bruto: Variant in (dados as Dictionary).get("produtos", []):
			var produto: Dictionary = bruto
			if ItemRegistry.get_item(String(produto["item"])) == null:
				continue
			(
				_produtos
				. append(
					{
						"item": String(produto["item"]),
						"preco": int(produto["preco"]),
						"insignias": int(produto.get("insignias", 0)),
						"limite": int(produto.get("limite", 0)),
					}
				)
			)
	return _produtos


static func produto(item_id: String) -> Dictionary:
	for p: Dictionary in produtos():
		if p["item"] == item_id:
			return p
	return {}


static func restante(item_id: String) -> int:
	var p := produto(item_id)
	if p.is_empty() or int(p["limite"]) <= 0:
		return -1  ## sem limite
	return maxi(0, int(p["limite"]) - int(GameState.campanha.compras.get(item_id, 0)))


static func motivo_recusa(item_id: String, quantidade: int = 1) -> String:
	var p := produto(item_id)
	var motivo := ""
	if ModoCriativo.ativo():
		motivo = "No Criativo os itens já são livres: a loja é da Aventura."
	elif p.is_empty() or quantidade <= 0:
		motivo = "Produto indisponível."
	elif GameState.insignias_conquistadas.size() < int(p["insignias"]):
		motivo = "Precisa de %d insígnia(s) para comprar." % int(p["insignias"])
	elif restante(item_id) >= 0 and quantidade > restante(item_id):
		motivo = "Item único: já comprado."
	elif GameState.moedas < int(p["preco"]) * quantidade:
		motivo = "Moedas insuficientes."
	elif not cabe(item_id, quantidade):
		motivo = "Sem espaço na barra e na mochila."
	return motivo


## Simula a entrega em cópias do inventário: nada muda se não couber tudo.
static func cabe(item_id: String, quantidade: int) -> bool:
	var barra := InventoryModel.new(GameState.inventario_hotbar.tamanho)
	barra.carregar_serializado(GameState.inventario_hotbar.serializar())
	var mochila := InventoryModel.new(GameState.inventario_mochila.tamanho)
	mochila.carregar_serializado(GameState.inventario_mochila.serializar())
	## Mesma ordem do GameState.adicionar_item: mochila primeiro, depois a barra.
	return barra.adicionar(item_id, mochila.adicionar(item_id, quantidade)) == 0


static func comprar(item_id: String, quantidade: int = 1) -> String:
	var motivo := motivo_recusa(item_id, quantidade)
	if motivo != "":
		return motivo
	var p := produto(item_id)
	GameState.moedas -= int(p["preco"]) * quantidade
	GameState.adicionar_item(item_id, quantidade)
	if int(p["limite"]) > 0:
		GameState.campanha.compras[item_id] = (
			int(GameState.campanha.compras.get(item_id, 0)) + quantidade
		)
	return ""
