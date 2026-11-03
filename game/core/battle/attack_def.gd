class_name AttackDef
extends Resource
## Definição data-driven de um golpe (ADR-040). Os golpes vêm de
## data/pokemon/golpes.json, com valores oficiais de tipo, categoria, poder,
## precisão, prioridade e PP. Ver docs/07-DECISOES.md ADR-021 e ADR-040.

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


func eh_dano() -> bool:
	return categoria != "status"


func efeitos() -> PackedStringArray:
	if efeito == "":
		return PackedStringArray()
	return efeito.split(";", false)
