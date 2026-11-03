class_name MigracaoCubelin
extends RefCounted
## Correspondência das espécies e itens antigos (Cubelins, Cubos) com os
## Pokémon e Poké Bolas que os substituíram (ADR-040, D1). Usada pela migração
## de save (schema 1 -> 2): mesmo elemento, mesmo papel e mesma linha
## evolutiva sempre que possível.

const ESPECIES: Dictionary = {
	"brotinho": "budew",
	"folhaz": "bulbasaur",
	"folharaiz": "ivysaur",
	"brasita": "charmander",
	"chamote": "torchic",
	"chamarao": "combusken",
	"gotelo": "buizel",
	"maruja": "magikarp",
	"marejao": "gyarados",
	"ventim": "rookidee",
	"brisim": "starly",
	"brisura": "staravia",
	"centelha": "pikachu",
	"faiscolt": "shinx",
	"faiscozap": "luxio",
	"pedrolim": "geodude",
	"pedrargo": "graveler",
	"rochedo": "onix",
}
const ITENS: Dictionary = {
	"cubo_captura": "poke_bola",
	"cubo_captura_avancado": "grande_bola",
}


static func especie(id_antigo: String) -> String:
	return String(ESPECIES.get(id_antigo, id_antigo))


static func item(id_antigo: String) -> String:
	return String(ITENS.get(id_antigo, id_antigo))
