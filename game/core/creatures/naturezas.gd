class_name Naturezas
extends RefCounted
## Naturezas simples (consolidação 08/nov/2026, frente MOTOR): +10% num
## atributo e -10% em outro, como nos jogos. Os ids são os das Mentas
## (data/items/menta_<id>.tres). "" = neutra (padrão de todo Pokémon: o jogo
## não sorteia natureza; só a Menta muda). "seria" também é neutra.

const BONUS: float = 1.1
const PENALIDADE: float = 0.9
## id -> [atributo que sobe, atributo que desce]
const TABELA: Dictionary = {
	"firme": ["atk", "spa"],
	"ousada": ["def", "atk"],
	"corajosa": ["atk", "spe"],
	"calma": ["spd", "atk"],
	"cuidadosa": ["spd", "spa"],
	"gentil": ["spd", "def"],
	"apressada": ["spe", "def"],
	"travessa": ["def", "spa"],
	"alegre": ["spe", "spa"],
	"descuidada": ["def", "spd"],
	"solitaria": ["atk", "def"],
	"suave": ["spa", "def"],
	"modesta": ["spa", "atk"],
	"ingenua": ["spe", "spd"],
	"levada": ["atk", "spd"],
	"quieta": ["spa", "spe"],
	"impulsiva": ["spa", "spd"],
	"tranquila": ["def", "spe"],
	"atrevida": ["spd", "spe"],
	"seria": ["", ""],
	"timida": ["spe", "atk"],
}


static func existe(natureza: String) -> bool:
	return natureza == "" or TABELA.has(natureza)


## Multiplicador da natureza num atributo (vida nunca muda).
static func multiplicador(natureza: String, nome_stat: String) -> float:
	var par: Array = TABELA.get(natureza, ["", ""])
	if nome_stat == "hp" or par[0] == par[1]:
		return 1.0
	if par[0] == nome_stat:
		return BONUS
	if par[1] == nome_stat:
		return PENALIDADE
	return 1.0


static func eh_neutra(natureza: String) -> bool:
	var par: Array = TABELA.get(natureza, ["", ""])
	return par[0] == par[1]
