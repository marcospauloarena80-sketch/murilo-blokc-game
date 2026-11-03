extends GutTest
## Ver docs/01-GDD.md §9/§13 e docs/07-DECISOES.md ADR-023/ADR-024/ADR-040.
## As espécies das arenas da F10 viraram Pokémon oficiais (MigracaoCubelin):
## formas básicas nascem selvagens no seu habitat, formas evoluídas nunca —
## por isso o Pikachu (evolução do Pichu) saiu da lista de selvagens.

const ESPECIES_DAS_ARENAS := [
	"charmander",
	"buizel",
	"onix",
	"pikachu",
	"bulbasaur",
	"ivysaur",
	"starly",
	"staravia",
	"torchic",
	"combusken",
	"magikarp",
	"gyarados"
]
const ESPECIES_BASE_F10 := [
	"charmander", "buizel", "onix", "bulbasaur", "starly", "torchic", "magikarp"
]
## base -> [evolução, nível oficial]
const EVOLUCOES_F10 := {
	"bulbasaur": ["ivysaur", 16],
	"starly": ["staravia", 14],
	"torchic": ["combusken", 16],
	"magikarp": ["gyarados", 20],
}


func _evolucao_por_nivel(def: CreatureDef) -> Array:
	for evolucao: Dictionary in def.evolucoes:
		if String(evolucao["metodo"]) == "nivel":
			return [String(evolucao["para"]), int(evolucao["valor"])]
	return []


func test_especies_das_arenas_existem() -> void:
	for id: String in ESPECIES_DAS_ARENAS:
		assert_not_null(CreatureRegistry.get_creature(id), "espécie '%s' deveria existir" % id)


func test_cada_tipo_tem_especie_selvagem() -> void:
	var tipos_selvagens: Dictionary = {}
	for id: String in CreatureRegistry.ids_selvagens():
		for tipo: String in CreatureRegistry.get_creature(id).tipos:
			tipos_selvagens[tipo] = true
	for tipo: String in TabelaTipos.TIPOS:
		assert_true(tipos_selvagens.has(tipo), "tipo '%s' deveria ter espécie selvagem" % tipo)


func test_especies_base_da_f10_spawnam_selvagens_no_seu_habitat() -> void:
	for id: String in ESPECIES_BASE_F10:
		var def := CreatureRegistry.get_creature(id)
		assert_true(def.pode_ser_selvagem, "%s é forma básica — deveria poder spawnar" % id)
		assert_false(def.habitat.is_empty(), "%s precisa de habitat" % id)


func test_pikachu_e_evolucao_e_o_pichu_nasce_no_lugar() -> void:
	assert_false(CreatureRegistry.get_creature("pikachu").pode_ser_selvagem)
	var pichu := CreatureRegistry.get_creature("pichu")
	assert_true(pichu.pode_ser_selvagem)
	assert_eq(String(pichu.evolucoes[0]["para"]), "pikachu")


func test_formas_evoluidas_f10_nunca_spawnam_selvagens() -> void:
	for par: Array in EVOLUCOES_F10.values():
		var def := CreatureRegistry.get_creature(par[0])
		assert_false(def.pode_ser_selvagem, "%s é evolução — nunca spawna selvagem" % par[0])


func test_evolucoes_f10_acontecem_no_nivel_oficial() -> void:
	for base_id: String in EVOLUCOES_F10:
		var def := CreatureRegistry.get_creature(base_id)
		assert_eq(_evolucao_por_nivel(def), EVOLUCOES_F10[base_id], base_id)
		assert_not_null(CreatureRegistry.get_creature(EVOLUCOES_F10[base_id][0]))


func test_segunda_evolucao_exige_nivel_maior_que_a_primeira() -> void:
	for base_id: String in EVOLUCOES_F10:
		var primeira: Array = EVOLUCOES_F10[base_id]
		var segunda := _evolucao_por_nivel(CreatureRegistry.get_creature(primeira[0]))
		if segunda.is_empty():
			continue  ## Gyarados é forma final
		assert_gt(int(segunda[1]), int(primeira[1]), "%s evolui de novo depois" % primeira[0])
	assert_eq(CreatureRegistry.get_creature("gyarados").evolucoes.size(), 0)


func test_especies_das_arenas_referenciam_golpes_validos() -> void:
	for id: String in ESPECIES_DAS_ARENAS:
		var def := CreatureRegistry.get_creature(id)
		assert_false(def.golpes_por_nivel.is_empty(), id)
		for par: Array in def.golpes_por_nivel:
			assert_not_null(
				AttackRegistry.get_ataque(String(par[1])), "%s referencia golpe inexistente" % id
			)
