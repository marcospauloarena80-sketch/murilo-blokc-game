class_name RecompensasPokedex
extends RefCounted
## Marcos da Pokédex (ADR-043): ao registrar N espécies capturadas, um prêmio
## único por campanha (id "pokedex_N" em Campanha.recompensas_recebidas — o
## mesmo registro que impede repetir prêmio de ginásio). A Bola Mestra só sai
## daqui, uma vez. O Criativo não ganha prêmios (D5).

const MARCOS: Array[Dictionary] = [
	{"capturadas": 10, "moedas": 200, "itens": {"grande_bola": 5}},
	{"capturadas": 25, "moedas": 500, "itens": {"ultra_bola": 3, "disco_golpe_rapido": 1}},
	{"capturadas": 50, "moedas": 1000, "itens": {"bola_mestra": 1, "disco_super_golpe": 1}},
	{"capturadas": 100, "moedas": 2000, "itens": {"ultra_bola": 10}},
]


static func id_do_marco(marco: Dictionary) -> String:
	return "pokedex_%d" % int(marco["capturadas"])


## Entrega os marcos alcançados ainda não recebidos; devolve os ids entregues.
static func verificar() -> Array[String]:
	var entregues: Array[String] = []
	if ModoCriativo.ativo():
		return entregues
	var campanha := GameState.campanha
	var total := GameState.especies_capturadas.size()
	for marco: Dictionary in MARCOS:
		var id := id_do_marco(marco)
		if total < int(marco["capturadas"]) or campanha.recompensas_recebidas.has(id):
			continue
		campanha.recompensas_recebidas.append(id)
		GameState.moedas += int(marco["moedas"])
		var itens: Dictionary = marco["itens"]
		for item_id: String in itens:
			LootSpawner.entregar_premio(item_id, int(itens[item_id]))
		entregues.append(id)
		EventBus.aviso.emit(
			(
				"Pokédex: %d espécies! Prêmio: %d moedas e itens."
				% [marco["capturadas"], marco["moedas"]]
			)
		)
	return entregues


## Próximo marco ainda não alcançado (para mostrar na Pokédex); {} se acabou.
static func proximo() -> Dictionary:
	for marco: Dictionary in MARCOS:
		if GameState.especies_capturadas.size() < int(marco["capturadas"]):
			return marco
	return {}
