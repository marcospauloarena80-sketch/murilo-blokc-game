extends GutTest
## Ver docs/01-GDD.md §9 e docs/07-DECISOES.md ADR-040: espécies oficiais
## carregadas de data/pokemon/especies_*.json; animais continuam em .tres.

const METODOS_DE_EVOLUCAO: Array[String] = ["nivel", "pedra", "amizade", "troca", "especial"]
## Espécies que oficialmente não têm golpe de dano no nível 1 (lutam com Struggle
## do motor). Lista gerada por tools/pokemon/gerar_catalogo.py
## (docs/pesquisa/catalogo_contagens.md); Abra e Magikarp curados já têm golpe de dano.
const SEM_GOLPE_DE_DANO_NV1: Array[String] = [
	"bonsly",
	"bounsweet",
	"burmy",
	"cosmoem",
	"cosmog",
	"ditto",
	"shaymin",
	"shaymin_sky",
	"smeargle",
	"wailmer",
]


## [para, método, valor inteiro] — o JSON guarda números como float.
func _primeira_evolucao(especie_id: String) -> Array:
	var evolucao: Dictionary = CreatureRegistry.get_creature(especie_id).evolucoes[0]
	return [String(evolucao["para"]), String(evolucao["metodo"]), int(evolucao["valor"])]


func test_4_especies_iniciais_existem() -> void:
	var ids := ["budew", "rookidee", "geodude", "shinx"]
	for id: String in ids:
		assert_not_null(CreatureRegistry.get_creature(id), "espécie '%s' deveria existir" % id)


func test_catalogo_tem_pelo_menos_200_pokemon_e_animais_ficam_de_fora() -> void:
	var ids := CreatureRegistry.todos_os_ids()
	assert_gte(ids.size(), 200)
	for id: String in ids:
		assert_true(CreatureRegistry.get_creature(id).eh_pokemon(), "%s sem número" % id)
	for animal: String in CreatureRegistry.ids_animais():
		assert_false(ids.has(animal), "%s não é Pokémon" % animal)
		assert_not_null(CreatureRegistry.get_creature(animal))


func test_formas_evoluidas_nao_spawnam_selvagens() -> void:
	for id: String in ["graveler", "luxio"]:
		var def := CreatureRegistry.get_creature(id)
		assert_not_null(def)
		assert_false(def.pode_ser_selvagem, "%s não deveria spawnar selvagem" % id)
	for id: String in CreatureRegistry.todos_os_ids():
		for evolucao: Dictionary in CreatureRegistry.get_creature(id).evolucoes:
			var destino := CreatureRegistry.get_creature(String(evolucao["para"]))
			assert_false(destino.pode_ser_selvagem, "%s é evolução de %s" % [destino.nome, id])


func test_especie_inexistente_retorna_null() -> void:
	assert_null(CreatureRegistry.get_creature("nao_existe"))


func test_especies_passivas_nao_sao_agressivas() -> void:
	for id: String in ["budew", "rookidee"]:
		assert_false(CreatureRegistry.get_creature(id).eh_agressivo, "%s é passivo" % id)


func test_ameacas_noturnas_do_vilarejo_seguem_o_desenho_original() -> void:
	## Pedrolim e Faiscolt eram os agressivos noturnos perto do vilarejo
	## (missão 5, "Cuidado com a Noite"); Geodude e Shinx herdam esse papel.
	for id: String in CreatureSpawner.AGRESSIVOS_PERTO_DO_VILAREJO:
		var def := CreatureRegistry.get_creature(id)
		assert_true(def.eh_agressivo, "%s é agressivo" % id)
		assert_eq(def.periodo_spawn, "noite", id)


func test_especies_agressivas_causam_dano_de_contato() -> void:
	var agressivas := 0
	for id: String in CreatureRegistry.todos_os_ids():
		var def := CreatureRegistry.get_creature(id)
		assert_true(["dia", "noite"].has(def.periodo_spawn), "%s sem período" % id)
		if def.eh_agressivo:
			agressivas += 1
			assert_gt(def.dano_contato, 0, "%s agressivo deveria causar dano de contato" % id)
	assert_gt(agressivas, 0, "o mundo precisa de espécies agressivas")


func test_especies_sem_evolucao_nunca_evoluem_por_nivel() -> void:
	for id: String in ["gyarados", "snorlax"]:
		var def := CreatureRegistry.get_creature(id)
		assert_eq(def.evolucoes.size(), 0, id)
		assert_eq(CreatureInstance.new(id, 100).evolucao_por_nivel(), "", id)


func test_geodude_evolui_pra_graveler_no_nivel_oficial_25() -> void:
	assert_eq(_primeira_evolucao("geodude"), ["graveler", "nivel", 25])


func test_shinx_evolui_pra_luxio_no_nivel_oficial_15() -> void:
	assert_eq(_primeira_evolucao("shinx"), ["luxio", "nivel", 15])


func test_charmander_evolui_pra_charmeleon_no_nivel_oficial_16() -> void:
	assert_eq(_primeira_evolucao("charmander"), ["charmeleon", "nivel", 16])


func test_todas_as_especies_tem_golpe_de_dano_desde_o_nivel_1() -> void:
	for id: String in CreatureRegistry.todos_os_ids():
		if SEM_GOLPE_DE_DANO_NV1.has(id):
			continue
		var instancia := CreatureInstance.new(id, 1)
		var tem_dano := false
		for golpe_id: String in instancia.ataques_conhecidos:
			tem_dano = tem_dano or AttackRegistry.get_ataque(golpe_id).eh_dano()
		assert_true(tem_dano, "%s deveria ter golpe de dano no nível 1" % id)


func test_toda_evolucao_aponta_pra_especie_existente_com_metodo_valido() -> void:
	for id: String in CreatureRegistry.todos_os_ids():
		for evolucao: Dictionary in CreatureRegistry.get_creature(id).evolucoes:
			var para := String(evolucao.get("para", ""))
			var metodo := String(evolucao.get("metodo", ""))
			assert_not_null(CreatureRegistry.get_creature(para), "%s -> %s" % [id, para])
			assert_true(METODOS_DE_EVOLUCAO.has(metodo), "%s: método %s" % [id, metodo])
			if metodo == "nivel":
				assert_between(int(evolucao["valor"]), 2, 100, "%s -> %s" % [id, para])
			elif metodo == "especial":
				var valor: Variant = evolucao.get("valor", 0)
				assert_true(valor is int or valor is float, "%s -> %s: valor numérico" % [id, para])
				assert_gt(int(valor), 0, "%s -> %s: nível do gatilho especial" % [id, para])
				assert_eq(float(int(valor)), float(valor), "%s -> %s: nível inteiro" % [id, para])


func test_lista_sem_golpe_de_dano_so_tem_quem_realmente_nao_tem() -> void:
	for id: String in SEM_GOLPE_DE_DANO_NV1:
		assert_not_null(CreatureRegistry.get_creature(id), id)
		var instancia := CreatureInstance.new(id, 1)
		for golpe_id: String in instancia.ataques_conhecidos:
			assert_false(
				AttackRegistry.get_ataque(golpe_id).eh_dano(), "%s tem dano: tire da lista" % id
			)
