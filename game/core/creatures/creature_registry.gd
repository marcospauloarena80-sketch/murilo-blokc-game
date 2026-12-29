class_name CreatureRegistry
extends RefCounted
## Registro estático dos CreatureDef por especie_id (String). Ver docs/02-ARQUITETURA.md §4.2.
## Não é autoload (ADR: máximo 5) — acesso via métodos estáticos. As espécies
## Pokémon vêm de data/pokemon/*.json via CatalogoPokemon (ADR-040).

const DISTRIBUICAO: String = "res://data/pokemon/distribuicao.json"

## Animais (Ciclo 8, 8B) ficam à parte: não são Pokémon (sem batalha nem
## captura), então não entram em todos_os_ids().
static var _animais: Dictionary = {
	"lanugo": preload("res://data/creatures/lanugo.tres"),
	"saltitao": preload("res://data/creatures/saltitao.tres"),
}

static var _distribuicao: Dictionary = {}


static func get_creature(especie_id: String) -> CreatureDef:
	var especies := CatalogoPokemon.especies()
	if especies.has(especie_id):
		return especies[especie_id]
	return _animais.get(especie_id, null)


static func ids_animais() -> Array:
	return _animais.keys()


static func todos_os_ids() -> Array:
	return CatalogoPokemon.especies().keys()


## Espécies que nascem soltas no mundo (formas básicas, sem lendários): as
## curadas de sempre + as de data/pokemon/distribuicao.json cuja zona já abriu.
static func ids_selvagens() -> Array[String]:
	var ids: Array[String] = []
	for id: String in CatalogoPokemon.especies():
		var def: CreatureDef = CatalogoPokemon.especies()[id]
		if def.pode_ser_selvagem and not def.eh_lendario():
			ids.append(id)
	var abertas: Dictionary = {}
	var especies: Dictionary = distribuicao().get("especies", {})
	for id: String in especies:
		var tipo := String(especies[id]["ginasio"])
		if not abertas.has(tipo):
			abertas[tipo] = Zonas.zona_liberada(tipo)
		if (
			abertas[tipo]
			and not especies[id].get("curada", false)
			and CatalogoPokemon.especies().has(id)
		):
			ids.append(id)
	return ids


static func distribuicao() -> Dictionary:
	if _distribuicao.is_empty():
		var lido: Variant = JSON.parse_string(FileAccess.get_file_as_string(DISTRIBUICAO))
		_distribuicao = lido if lido is Dictionary else {"especies": {}}
	return _distribuicao
