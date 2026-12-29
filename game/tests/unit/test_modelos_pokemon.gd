extends GutTest
## W3 (D1/D3): o índice data/pokemon/modelos.json gerado pelo conversor é coerente com os
## arquivos: todo .glb existe (ou vai num pacote g<N>), baseScale > 0, a altura vem da pose de
## repouso e as animações mapeadas existem no GLB para uma amostra.

const AMOSTRA: Array[String] = [
	"bulbasaur",
	"pikachu",
	"gyarados",
	"raichu_alola",
	"rotom_wash",
	"budew",
	"geodude",
	"onix",
	"charizard",
	"wailord",
	"lucario",
	"garchomp",
	"decidueye_hisui",
	"sprigatito",
]
const PACOTES: Array[String] = ["principal", "g1", "g2", "g3", "g4", "g5", "g6", "g7", "g8", "g9"]


func test_indice_tem_as_especies_implementadas() -> void:
	assert_gt(ModelosPokemon.modelos().size(), 800, "esperado ~905 espécies + formas")


func test_todo_glb_existe_ou_esta_num_pacote() -> void:
	var ruins: Array[String] = []
	for slug: String in ModelosPokemon.modelos():
		var d := ModelosPokemon.dados(slug)
		var glb := String(d.get("glb", ""))
		var pacote := String(d.get("pacote", ""))
		if not PACOTES.has(pacote):
			ruins.append("%s pacote %s" % [slug, pacote])
		elif not (FileAccess.file_exists(glb) or pacote.begins_with("g")):
			ruins.append("%s sem %s" % [slug, glb])
		elif pacote == "principal" and not glb.contains("/principal/"):
			ruins.append("%s principal fora da pasta principal" % slug)
		elif pacote.begins_with("g") and not glb.contains("/%s/" % pacote):
			ruins.append("%s fora da pasta %s" % [slug, pacote])
	assert_eq(ruins, [] as Array[String])


func test_base_scale_e_altura_positivos() -> void:
	var ruins: Array[String] = []
	for slug: String in ModelosPokemon.modelos():
		var d := ModelosPokemon.dados(slug)
		if float(d.get("base_scale", 0.0)) <= 0.0:
			ruins.append(slug + " base_scale")
		if d.get("altura_m") == null or float(d["altura_m"]) <= 0.0:
			ruins.append(slug + " altura_m")
	assert_eq(ruins, [] as Array[String])


func test_altura_e_da_pose_de_repouso_com_base_scale() -> void:
	## Bulbasaur: 15 px de pé no geo (0,93 m) x baseScale 0,85.
	var d := ModelosPokemon.dados("bulbasaur")
	assert_almost_eq(float(d["base_scale"]), 0.85, 0.001)
	assert_between(float(d["altura_m"]), 0.65, 0.9)
	## Gyarados: na AABB do bind pose daria 11 m; em pé fica perto do hitbox (3,3 m).
	assert_lt(float(ModelosPokemon.dados("gyarados")["altura_m"]), 6.0)


func test_iniciais_e_selvagens_vao_no_pacote_principal() -> void:
	for slug: String in [
		"bulbasaur", "charmander", "squirtle", "pikachu", "budew", "geodude", "onix", "eevee"
	]:
		assert_eq(ModelosPokemon.pacote(slug), "principal", slug)
	assert_eq(ModelosPokemon.pacote("raichu_alola"), "g1")
	assert_eq(ModelosPokemon.geracao_do_pacote("g7"), 7)
	assert_eq(ModelosPokemon.geracao_do_pacote("principal"), 0)


func test_animacoes_mapeadas_existem_no_glb_da_amostra() -> void:
	for slug: String in AMOSTRA:
		var d := ModelosPokemon.dados(slug)
		assert_false(d.is_empty(), slug + " sem entrada")
		if d.is_empty():
			continue
		var cena := load(String(d["glb"])) as PackedScene
		assert_not_null(cena, slug + " não carrega")
		if cena == null:
			continue
		var raiz := cena.instantiate()
		var animadores := raiz.find_children("*", "AnimationPlayer", true, false)
		var animador := animadores[0] as AnimationPlayer if not animadores.is_empty() else null
		var mapa: Dictionary = d.get("animacoes", {})
		for logico: String in mapa:
			var real := String(mapa[logico])
			if real == "":
				continue
			assert_not_null(animador, slug + " sem AnimationPlayer")
			if animador != null:
				assert_true(animador.has_animation(real), "%s: %s -> %s" % [slug, logico, real])
		raiz.free()


func test_forma_sem_geo_usa_o_modelo_da_base() -> void:
	var d := ModelosPokemon.dados("gyarados_mega")
	if d.is_empty():
		pass_test("sem entrada para a forma")
		return
	assert_true(bool(d.get("forma_sem_geo", false)))
	assert_eq(String(d["glb"]), ModelosPokemon.caminho("gyarados"))


func test_modelos_proprios_carregam_e_tem_idle_em_laco() -> void:
	## W10: modelos de produção própria (tools/pokemon/modelos_proprios) carregam, têm repouso em
	## laço (pos_import lê o _registro.json) e as animações mínimas mapeadas.
	var proprios: Array[String] = []
	for slug: String in ModelosPokemon.modelos():
		if String(ModelosPokemon.dados(slug).get("origem", "")) == "proprio":
			proprios.append(slug)
	assert_gt(proprios.size(), 0, "nenhuma entrada com origem proprio")
	for slug: String in proprios:
		var d := ModelosPokemon.dados(slug)
		var cena := load(String(d["glb"])) as PackedScene
		assert_not_null(cena, slug + " não carrega")
		if cena == null:
			continue
		var raiz := cena.instantiate()
		var animadores := raiz.find_children("*", "AnimationPlayer", true, false)
		assert_false(animadores.is_empty(), slug + " sem AnimationPlayer")
		if not animadores.is_empty():
			var animador := animadores[0] as AnimationPlayer
			var mapa: Dictionary = d.get("animacoes", {})
			for logico: String in ["idle", "walk", "dano", "desmaio", "feliz"]:
				var real := String(mapa.get(logico, ""))
				assert_true(
					real != "" and animador.has_animation(real),
					"%s: %s -> '%s'" % [slug, logico, real]
				)
			var idle := String(mapa.get("idle", ""))
			if animador.has_animation(idle):
				assert_eq(
					animador.get_animation(idle).loop_mode,
					Animation.LOOP_LINEAR,
					slug + " idle sem laço"
				)
		raiz.free()


func test_pacotes_baixam_com_o_jogo_pausado() -> void:
	## Playtest Web (08/nov): com a batalha/Pokédex abertas o jogo pausa e o
	## download parava; o nó dos pacotes processa sempre.
	var pacotes := PacotesModelos.instancia(get_tree())
	assert_eq(pacotes.process_mode, Node.PROCESS_MODE_ALWAYS)
