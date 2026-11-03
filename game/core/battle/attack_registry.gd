class_name AttackRegistry
extends RefCounted
## Registro estático dos AttackDef por ataque_id (String). Ver docs/02-ARQUITETURA.md §4.2.
## Não é autoload (ADR: máximo 5) — acesso via métodos estáticos. Os golpes
## vêm de data/pokemon/golpes.json via CatalogoPokemon (ADR-040).


static func get_ataque(ataque_id: String) -> AttackDef:
	return CatalogoPokemon.golpes().get(ataque_id, null)


static func todos_os_ids() -> Array:
	return CatalogoPokemon.golpes().keys()
