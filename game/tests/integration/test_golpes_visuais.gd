extends GutTest
## BATALHA-UI (08/nov/2026): animação própria por golpe. Todo golpe de
## data/pokemon/golpes.json tem família visual mapeada explicitamente; cada
## família mexe o corpo do atacante; os exemplos do dono (Lança-Chamas,
## Cabeçada, Cauda de Ferro) são fiéis; e na arena o golpe anda, acerta e
## devolve as peças ao pool, com os corpos de volta ao lugar.

const ArenaScene := preload("res://ui/battle_screen/arena_3d.tscn")
const MOVIMENTOS_DO_CORPO: Array[String] = [
	"investida",
	"cabecada",
	"giro_cauda",
	"garra",
	"soco",
	"mordida",
	"rajada",
	"agarrar",
	"chute",
	"salto",
	"giro",
	"voo",
	"vulto",
	"pisotear",
	"lancar",
	"sopro",
	"rugido",
	"abrir",
	"concentrar",
	"inflar",
	"canto",
	"sacudir",
	"sumir",
]


func test_todo_golpe_do_json_tem_familia_mapeada() -> void:
	var familias := CatalogoGolpesVisuais.familias()
	var sem_mapa: Array[String] = []
	for golpe_id: String in AttackRegistry.todos_os_ids():
		var familia := CatalogoGolpesVisuais.familia_mapeada(golpe_id)
		if familia == "" or not familias.has(familia):
			sem_mapa.append(golpe_id)
	assert_eq(sem_mapa, [] as Array[String], "golpes sem visual: %s" % [sem_mapa])
	assert_gt(AttackRegistry.todos_os_ids().size(), 800, "catálogo inteiro carregado")


func test_cada_familia_mexe_o_corpo_e_tem_efeito_e_duracao() -> void:
	var familias := CatalogoGolpesVisuais.familias()
	assert_gte(familias.size(), 40, "nada de animação genérica única")
	for familia_id: String in familias:
		var f: Dictionary = familias[familia_id]
		assert_has(MOVIMENTOS_DO_CORPO, String(f["corpo"]), "%s: corpo" % familia_id)
		assert_true(String(f["efeito"]) != "", "%s: efeito" % familia_id)
		assert_has(["ataque_fisico", "ataque_especial"], String(f["anim"]), familia_id)
		assert_between(float(f["duracao_s"]), 0.6, 2.0, "%s: duração" % familia_id)
		assert_between(float(f["impacto_em"]), 0.2, 0.8, "%s: impacto" % familia_id)


func test_exemplos_do_dono_sao_fieis() -> void:
	var chamas := CatalogoGolpesVisuais.visual("flamethrower")
	assert_eq(chamas["familia_id"], "chamas_em_jato")
	assert_eq(
		[chamas["corpo"], chamas["efeito"], chamas["origem"], chamas["impacto"]],
		["sopro", "jato", "boca", "fogo"],
		"chamas da boca até o alvo, impacto de fogo"
	)
	assert_eq(chamas["cor"], TabelaTipos.cor("fire"))

	var cabecada := CatalogoGolpesVisuais.visual("headbutt")
	assert_eq(cabecada["familia_id"], "cabecada")
	assert_eq(
		[cabecada["corpo"], cabecada["efeito"], cabecada["reacao"]],
		["cabecada", "contato", "recuo"],
		"avança de cabeça, colide, alvo recua"
	)

	var cauda := CatalogoGolpesVisuais.visual("iron_tail")
	assert_eq(cauda["familia_id"], "cauda_metalica")
	assert_eq(
		[cauda["corpo"], cauda["brilho"], cauda["impacto"]],
		["giro_cauda", "metal", "metal"],
		"cauda gira com brilho metálico e impacto"
	)


func test_golpe_fora_do_mapa_usa_a_familia_da_categoria() -> void:
	assert_eq(CatalogoGolpesVisuais.visual("golpe_que_nao_existe")["familia_id"], "investida")


func _arena() -> Arena3D:
	var arena := ArenaScene.instantiate() as Arena3D
	add_child_autofree(arena)
	arena.animacoes_ligadas = true
	arena.trocar_corpo(Arena3D.Lado.JOGADOR, CreatureRegistry.get_creature("charmander"))
	arena.trocar_corpo(Arena3D.Lado.OPONENTE, CreatureRegistry.get_creature("bulbasaur"))
	return arena


func test_headless_nao_anima_nem_gasta_pecas() -> void:
	var arena := _arena()
	arena.animacoes_ligadas = false
	assert_eq(arena.animar_golpe(Arena3D.Lado.JOGADOR, "flamethrower"), "")
	assert_eq(arena.efeitos.pecas_em_uso(), 0)


## Na arena: o atacante sai do lugar no meio do golpe, as peças aparecem e,
## no fim, voltam todas ao pool e os corpos ficam no lugar de antes.
func test_golpes_andam_acertam_e_devolvem_o_pool() -> void:
	var arena := _arena()
	var jogador := arena.corpo_do_lado(Arena3D.Lado.JOGADOR)
	var oponente := arena.corpo_do_lado(Arena3D.Lado.OPONENTE)
	var base_j := jogador.position
	var base_o := oponente.position
	var impactos: Array[int] = []
	arena.efeitos.impacto.connect(func(lado: int) -> void: impactos.append(lado))
	for caso: Array in [
		["headbutt", "cabecada", Arena3D.Lado.JOGADOR],
		["flamethrower", "chamas_em_jato", Arena3D.Lado.JOGADOR],
		["iron_tail", "cauda_metalica", Arena3D.Lado.OPONENTE],
		["earthquake", "tremor_de_terra", Arena3D.Lado.JOGADOR],
		["sleep_powder", "po_esporos", Arena3D.Lado.OPONENTE],
		["swords_dance", "aumento_de_poder", Arena3D.Lado.JOGADOR],
	]:
		var lado: int = caso[2]
		var corpo := arena.corpo_do_lado(lado)
		var base := corpo.position
		var giro := corpo.rotation
		var escala := corpo.scale
		assert_eq(arena.animar_golpe(lado, caso[0]), caso[1], caso[0])
		var visual := CatalogoGolpesVisuais.visual(caso[0])
		var duracao := float(visual["duracao_s"])
		await wait_seconds(duracao * float(visual["impacto_em"]) - 0.05)
		var mexeu := (
			not corpo.position.is_equal_approx(base)
			or not corpo.rotation.is_equal_approx(giro)
			or not corpo.scale.is_equal_approx(escala)
		)
		assert_true(mexeu, "%s: o corpo do atacante se mexe" % caso[0])
		assert_gt(arena.efeitos.pecas_em_uso(), 0, "%s: efeito visível" % caso[0])
		await wait_seconds(duracao * (1.0 - float(visual["impacto_em"])) + 0.6)
		assert_eq(arena.efeitos.pecas_em_uso(), 0, "%s: peças voltaram ao pool" % caso[0])
	assert_almost_eq(jogador.position, base_j, Vector3.ONE * 0.001, "jogador no lugar")
	assert_almost_eq(oponente.position, base_o, Vector3.ONE * 0.001, "oponente no lugar")
	assert_almost_eq(jogador.rotation.y, -PI / 2.0, 0.001, "jogador de frente")
	assert_eq(impactos.size(), 5, "um impacto por golpe de dano/status no alvo (dança é própria)")


func test_pool_reaproveita_as_pecas() -> void:
	var arena := _arena()
	arena.animar_golpe(Arena3D.Lado.JOGADOR, "flamethrower")
	await wait_seconds(1.8)
	var total := arena.efeitos.pecas_no_pool()
	arena.animar_golpe(Arena3D.Lado.JOGADOR, "flamethrower")
	await wait_seconds(1.8)
	assert_eq(arena.efeitos.pecas_no_pool(), total, "segundo golpe não cria peças novas")
	assert_lte(total, EfeitosGolpe.POOL_MAXIMO)
