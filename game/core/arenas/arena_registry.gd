class_name ArenaRegistry
extends RefCounted
## Registro estático das ArenaDef por arena_id (String). Ver docs/02-ARQUITETURA.md §4.2.
## Não é autoload (ADR: máximo 5) — acesso via métodos estáticos.

## Elemento como os guardiões falam ("Sou o Guardião da Arena de Faísca.").
const NOMES_ELEMENTO: Dictionary = {
	"pedra": "Pedra", "brasa": "Brasa", "gota": "Gota", "faisca": "Faísca"
}

static var _arenas: Dictionary = {
	"pedra": preload("res://data/arenas/pedra.tres"),
	"brasa": preload("res://data/arenas/brasa.tres"),
	"gota": preload("res://data/arenas/gota.tres"),
	"faisca": preload("res://data/arenas/faisca.tres"),
	"coracao_dourado": preload("res://data/arenas/coracao_dourado.tres"),
	"treinador_tico": preload("res://data/arenas/treinador_tico.tres"),
	"treinador_bia": preload("res://data/arenas/treinador_bia.tres"),
}


static func get_arena(arena_id: String) -> ArenaDef:
	## Ginásios e treinadores da campanha são montados na hora, pela posição
	## na sequência e pela dificuldade (ADR-041).
	if Campanha.eh_arena_de_campanha(arena_id):
		return GameState.campanha.construir_arena(arena_id)
	if Lendarios.eh_arena(arena_id):
		return Lendarios.construir_arena(GameState.campanha, arena_id)
	return _arenas.get(arena_id, null)


## Auditoria QA-029: como nos ginásios (QA-014), a insígnia tem o nome do
## lugar, não do guardião: "Insígnia da Arena de Pedra" no log e na receita.
static func nome_da_insignia(arena_id: String) -> String:
	if arena_id.begins_with(Campanha.PREFIXO_GINASIO):
		return CatalogoGinasios.nome_da_insignia(arena_id.trim_prefix(Campanha.PREFIXO_GINASIO))
	var arena: ArenaDef = _arenas.get(arena_id, null)
	var elemento := arena.elemento if arena != null else arena_id
	return "Insígnia da Arena de %s" % NOMES_ELEMENTO.get(elemento, elemento.capitalize())


static func ids_com_insignia() -> Array[String]:
	## Arenas que dão insígnia e não são o desafio final: as que o Coração Dourado exige.
	var ids: Array[String] = []
	for id: String in _arenas:
		var arena: ArenaDef = _arenas[id]
		if arena.da_insignia and not arena.requer_todas_insignias:
			ids.append(id)
	return ids


static func todos_os_ids() -> Array:
	return _arenas.keys()
