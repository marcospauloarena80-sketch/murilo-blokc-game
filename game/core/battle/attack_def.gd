class_name AttackDef
extends Resource
## Definição data-driven de um golpe (ADR-040). Os golpes vêm de
## data/pokemon/golpes.json, com valores oficiais de tipo, categoria, poder,
## precisão, prioridade e PP. Ver docs/07-DECISOES.md ADR-021 e ADR-040.

const GO_RAPIDO: String = "rapido"
const GO_SUPER: String = "super"

@export var ataque_id: String = ""
@export var nome: String = ""
@export var tipo: String = "normal"  ## um dos 18 tipos de TabelaTipos
@export var categoria: String = "fisico"  ## fisico | especial | status
@export var poder: int = 0
@export var precisao: int = 100  ## 0 = nunca erra
@export var prioridade: int = 0
@export var pp: int = 10
## Efeitos separados por ";" (vocabulário em EfeitosGolpe); "" = nenhum.
@export var efeito: String = ""
@export var chance: int = 0  ## % do efeito secundário

## --- Estilo Pokémon GO (consolidação 08/nov/2026, frente MOTOR) -------------
## Cada Pokémon leva 2 golpes para a batalha: 1 ataque rápido (dano menor, GERA
## energia) e 1 super ataque (dano maior, GASTA energia). Classificação
## determinística, a mesma de tools/pokemon/catalogo/golpes_go.py:
##   status                       -> super, custo 30
##   dano fixo pelo nível         -> super, custo 40
##   dano com poder <= 60         -> rápido; ganho 12 (<=25), 10 (<=45), 8 (<=60)
##     (exceto recuo garantido, como Fake Out: vira super de custo 35)
##   dano com poder 61..80        -> super, custo 35
##   81..100 -> 50 | 101..120 -> 65 | 121+ -> 80
##   super com poder >= 150 tem recarga 1 (descansa o turno seguinte).
## duracao = turnos que o golpe ocupa (1 em todos neste motor por turnos).

@export var categoria_go: String = ""  ## rapido | super ("" = derivar pela regra)
@export var energia: int = 0  ## rápido: energia ganha; super: energia gasta
@export var duracao: int = 1
@export var recarga: int = 0


func eh_dano() -> bool:
	return categoria != "status"


func efeitos() -> PackedStringArray:
	if efeito == "":
		return PackedStringArray()
	return efeito.split(";", false)


func eh_rapido() -> bool:
	return categoria_go == GO_RAPIDO


func eh_super() -> bool:
	return categoria_go == GO_SUPER


## Energia que o golpe gasta quando ocupa a vaga do super. Golpe da faixa de
## super paga o próprio custo; golpe da faixa de rápido (poder <= 60) que vira
## super por falta de opção (Consolidação 2, B-004) paga a energia da faixa de
## super do poder dele (a primeira: 35), nunca o ganho de energia de rápido.
func custo_como_super() -> int:
	if categoria_go != GO_RAPIDO:
		return energia
	return int(AttackDef.regra_go(categoria, maxi(poder, 61), efeito, chance)["energia"])


## Lê os campos GO do JSON; ausentes = calculados pela regra acima.
func aplicar_go(dados: Dictionary) -> void:
	var regra := AttackDef.regra_go(categoria, poder, efeito, chance)
	categoria_go = String(dados.get("categoria_go", regra["categoria_go"]))
	energia = int(dados.get("energia", regra["energia"]))
	duracao = int(dados.get("duracao", regra["duracao"]))
	recarga = int(dados.get("recarga", regra["recarga"]))


static func regra_go(
	cat: String, poder_base: int, efeitos_txt: String, chance_efeito: int = 0
) -> Dictionary:
	var r := {"categoria_go": GO_SUPER, "energia": 30, "duracao": 1, "recarga": 0}
	## Recuo garantido (Fake Out) como rápido travaria o oponente todo turno.
	var recuo_garantido := efeitos_txt.contains("recuo") and chance_efeito >= 100
	if cat == "status":
		return r
	if efeitos_txt.contains("dano_nivel"):
		r["energia"] = 40
		return r
	if poder_base <= 60 and not recuo_garantido:
		r["categoria_go"] = GO_RAPIDO
		r["energia"] = 12 if poder_base <= 25 else (10 if poder_base <= 45 else 8)
		return r
	if poder_base <= 80:
		r["energia"] = 35  ## inclui o recuo garantido de poder baixo
	elif poder_base <= 100:
		r["energia"] = 50
	elif poder_base <= 120:
		r["energia"] = 65
	else:
		r["energia"] = 80
	r["recarga"] = 1 if poder_base >= 150 else 0
	return r
