class_name CatalogoGolpesVisuais
extends RefCounted
## Catálogo de animação por golpe (BATALHA-UI, 08/nov/2026): cada golpe de
## data/pokemon/golpes.json aponta para uma família visual (movimento do corpo,
## efeito até o alvo, impacto, reação, som e duração) em golpes_visuais.json,
## gerado por gerar_golpes_visuais.py. Golpe fora do mapa usa a família padrão
## da categoria (nunca fica sem animação).

const ARQUIVO: String = "res://ui/battle_screen/efeitos/golpes_visuais.json"
const FAMILIA_FISICA_PADRAO: String = "investida"
const FAMILIA_ESPECIAL_PADRAO: String = "esfera_de_energia"
const FAMILIA_STATUS_PADRAO: String = "aumento_de_poder"

static var _dados: Dictionary = {}


static func dados() -> Dictionary:
	if _dados.is_empty():
		var texto := FileAccess.get_file_as_string(ARQUIVO)
		var lido: Variant = JSON.parse_string(texto)
		_dados = lido if lido is Dictionary else {"familias": {}, "golpes": {}}
	return _dados


static func familias() -> Dictionary:
	return dados()["familias"]


## Nome da família mapeada explicitamente ("" = golpe sem mapeamento).
static func familia_mapeada(golpe_id: String) -> String:
	return String(dados()["golpes"].get(golpe_id, ""))


## Família do golpe, com a cor do tipo dele em "cor" e o id em "familia_id".
static func visual(golpe_id: String) -> Dictionary:
	var ataque := AttackRegistry.get_ataque(golpe_id)
	var familia_id := familia_mapeada(golpe_id)
	if familia_id == "" or not familias().has(familia_id):
		familia_id = _familia_padrao(ataque)
	var visual_do_golpe: Dictionary = (familias()[familia_id] as Dictionary).duplicate()
	visual_do_golpe["familia_id"] = familia_id
	var tipo := ataque.tipo if ataque != null else "normal"
	visual_do_golpe["cor"] = TabelaTipos.cor(tipo)
	visual_do_golpe["tipo"] = tipo
	return visual_do_golpe


static func _familia_padrao(ataque: AttackDef) -> String:
	if ataque == null or ataque.categoria == "fisico":
		return FAMILIA_FISICA_PADRAO
	if ataque.categoria == "especial":
		return FAMILIA_ESPECIAL_PADRAO
	return FAMILIA_STATUS_PADRAO
