class_name CreatureRegistry
extends RefCounted
## Registro estático dos CreatureDef por especie_id (String). Ver docs/02-ARQUITETURA.md §4.2.
## Não é autoload (ADR: máximo 5) — acesso via métodos estáticos. As espécies
## Pokémon vêm de data/pokemon/*.json via CatalogoPokemon (ADR-040).

## Animais (Ciclo 8, 8B) ficam à parte: não são Pokémon (sem batalha nem
## captura), então não entram em todos_os_ids().
static var _animais: Dictionary = {
	"lanugo": preload("res://data/creatures/lanugo.tres"),
	"saltitao": preload("res://data/creatures/saltitao.tres"),
}


static func get_creature(especie_id: String) -> CreatureDef:
	var especies := CatalogoPokemon.especies()
	if especies.has(especie_id):
		return especies[especie_id]
	return _animais.get(especie_id, null)


static func ids_animais() -> Array:
	return _animais.keys()


static func todos_os_ids() -> Array:
	return CatalogoPokemon.especies().keys()


## Espécies que nascem soltas no mundo (formas básicas, sem lendários).
static func ids_selvagens() -> Array[String]:
	var ids: Array[String] = []
	for id: String in CatalogoPokemon.especies():
		var def: CreatureDef = CatalogoPokemon.especies()[id]
		if def.pode_ser_selvagem and not def.eh_lendario():
			ids.append(id)
	return ids
