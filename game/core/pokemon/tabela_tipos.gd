class_name TabelaTipos
extends RefCounted
## Os 18 tipos oficiais e a tabela de efetividade da geração VI em diante
## (D1/D21, ADR-040). Só as entradas diferentes de 1 estão listadas: 2.0 é
## super efetivo, 0.5 pouco efetivo e 0.0 imunidade. Tipo duplo multiplica
## os dois valores (ex.: Elétrico contra Água/Voador = 4.0).

const TIPOS: Array[String] = [
	"normal",
	"fire",
	"water",
	"electric",
	"grass",
	"ice",
	"fighting",
	"poison",
	"ground",
	"flying",
	"psychic",
	"bug",
	"rock",
	"ghost",
	"dragon",
	"dark",
	"steel",
	"fairy",
]

const NOMES: Dictionary = {
	"normal": "Normal",
	"fire": "Fogo",
	"water": "Água",
	"electric": "Elétrico",
	"grass": "Planta",
	"ice": "Gelo",
	"fighting": "Lutador",
	"poison": "Venenoso",
	"ground": "Terrestre",
	"flying": "Voador",
	"psychic": "Psíquico",
	"bug": "Inseto",
	"rock": "Pedra",
	"ghost": "Fantasma",
	"dragon": "Dragão",
	"dark": "Sombrio",
	"steel": "Metal",
	"fairy": "Fada",
}

## Cor de cada tipo, usada no corpo em blocos e nos selos da interface.
const CORES: Dictionary = {
	"normal": Color(0.66, 0.66, 0.47),
	"fire": Color(0.93, 0.51, 0.19),
	"water": Color(0.39, 0.56, 0.94),
	"electric": Color(0.97, 0.82, 0.17),
	"grass": Color(0.48, 0.78, 0.30),
	"ice": Color(0.59, 0.85, 0.84),
	"fighting": Color(0.76, 0.18, 0.16),
	"poison": Color(0.64, 0.24, 0.63),
	"ground": Color(0.89, 0.75, 0.40),
	"flying": Color(0.66, 0.56, 0.95),
	"psychic": Color(0.98, 0.33, 0.53),
	"bug": Color(0.65, 0.73, 0.10),
	"rock": Color(0.71, 0.63, 0.21),
	"ghost": Color(0.45, 0.34, 0.59),
	"dragon": Color(0.44, 0.21, 0.99),
	"dark": Color(0.44, 0.34, 0.27),
	"steel": Color(0.72, 0.72, 0.81),
	"fairy": Color(0.84, 0.52, 0.68),
}

const EFETIVIDADE: Dictionary = {
	"normal": {"rock": 0.5, "ghost": 0.0, "steel": 0.5},
	"fire":
	{
		"fire": 0.5,
		"water": 0.5,
		"grass": 2.0,
		"ice": 2.0,
		"bug": 2.0,
		"rock": 0.5,
		"dragon": 0.5,
		"steel": 2.0,
	},
	"water":
	{"fire": 2.0, "water": 0.5, "grass": 0.5, "ground": 2.0, "rock": 2.0, "dragon": 0.5},
	"electric":
	{
		"water": 2.0,
		"electric": 0.5,
		"grass": 0.5,
		"ground": 0.0,
		"flying": 2.0,
		"dragon": 0.5,
	},
	"grass":
	{
		"fire": 0.5,
		"water": 2.0,
		"grass": 0.5,
		"poison": 0.5,
		"ground": 2.0,
		"flying": 0.5,
		"bug": 0.5,
		"rock": 2.0,
		"dragon": 0.5,
		"steel": 0.5,
	},
	"ice":
	{
		"fire": 0.5,
		"water": 0.5,
		"grass": 2.0,
		"ice": 0.5,
		"ground": 2.0,
		"flying": 2.0,
		"dragon": 2.0,
		"steel": 0.5,
	},
	"fighting":
	{
		"normal": 2.0,
		"ice": 2.0,
		"poison": 0.5,
		"flying": 0.5,
		"psychic": 0.5,
		"bug": 0.5,
		"rock": 2.0,
		"ghost": 0.0,
		"dark": 2.0,
		"steel": 2.0,
		"fairy": 0.5,
	},
	"poison":
	{
		"grass": 2.0,
		"poison": 0.5,
		"ground": 0.5,
		"rock": 0.5,
		"ghost": 0.5,
		"steel": 0.0,
		"fairy": 2.0,
	},
	"ground":
	{
		"fire": 2.0,
		"electric": 2.0,
		"grass": 0.5,
		"poison": 2.0,
		"flying": 0.0,
		"bug": 0.5,
		"rock": 2.0,
		"steel": 2.0,
	},
	"flying":
	{"electric": 0.5, "grass": 2.0, "fighting": 2.0, "bug": 2.0, "rock": 0.5, "steel": 0.5},
	"psychic": {"fighting": 2.0, "poison": 2.0, "psychic": 0.5, "dark": 0.0, "steel": 0.5},
	"bug":
	{
		"fire": 0.5,
		"grass": 2.0,
		"fighting": 0.5,
		"poison": 0.5,
		"flying": 0.5,
		"psychic": 2.0,
		"ghost": 0.5,
		"dark": 2.0,
		"steel": 0.5,
		"fairy": 0.5,
	},
	"rock":
	{
		"fire": 2.0,
		"ice": 2.0,
		"fighting": 0.5,
		"ground": 0.5,
		"flying": 2.0,
		"bug": 2.0,
		"steel": 0.5,
	},
	"ghost": {"normal": 0.0, "psychic": 2.0, "ghost": 2.0, "dark": 0.5},
	"dragon": {"dragon": 2.0, "steel": 0.5, "fairy": 0.0},
	"dark": {"fighting": 0.5, "psychic": 2.0, "ghost": 2.0, "dark": 0.5, "fairy": 0.5},
	"steel":
	{
		"fire": 0.5,
		"water": 0.5,
		"electric": 0.5,
		"ice": 2.0,
		"rock": 2.0,
		"steel": 0.5,
		"fairy": 2.0,
	},
	"fairy":
	{
		"fire": 0.5,
		"fighting": 2.0,
		"poison": 0.5,
		"dragon": 2.0,
		"dark": 2.0,
		"steel": 0.5,
	},
}


static func eh_tipo(tipo: String) -> bool:
	return TIPOS.has(tipo)


static func nome(tipo: String) -> String:
	return String(NOMES.get(tipo, tipo))


static func cor(tipo: String) -> Color:
	return CORES.get(tipo, Color.WHITE)


## Multiplicador de um tipo de golpe contra um tipo defensor. Tipo
## desconhecido (de qualquer lado) vale 1.0 — nunca super efetivo por engano.
static func contra(tipo_golpe: String, tipo_alvo: String) -> float:
	if not EFETIVIDADE.has(tipo_golpe) or not eh_tipo(tipo_alvo):
		return 1.0
	return float(EFETIVIDADE[tipo_golpe].get(tipo_alvo, 1.0))


## Multiplicador contra um Pokémon de um ou dois tipos (produto dos dois).
static func multiplicador(tipo_golpe: String, tipos_alvo: Array[String]) -> float:
	var total := 1.0
	for tipo_alvo: String in tipos_alvo:
		total *= contra(tipo_golpe, tipo_alvo)
	return total


static func texto_efetividade(mult: float) -> String:
	if mult == 0.0:
		return "Não teve efeito..."
	if mult > 1.0:
		return "É super efetivo!"
	if mult < 1.0:
		return "Não é muito efetivo..."
	return ""
