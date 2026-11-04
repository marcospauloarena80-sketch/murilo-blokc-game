extends GutTest
## Auditoria QA-020: o mundo carrega em fluxo (ADR-026) e, antes do chunk de
## cada NPC ficar pronto, ele estava no Y aproximado do main.tscn, flutuando
## no céu atrás da tela de criação (as placas dos ginásios também). Agora só
## aparecem quando o chunk embaixo deles está pronto, já no chão.

const MainScene := preload("res://scenes/main.tscn")
const PERTO_DO_INICIO: Array[String] = ["NpcLina", "NpcComerciante", "NpcConstrutor"]


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo()


func after_each() -> void:
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.BOOT)


## NPCs do vilarejo e tudo que o GinasioFisico põe no mundo (NPCs e placas).
func _a_espera_do_chao(main: Node) -> Array[Node3D]:
	var nos: Array[Node3D] = []
	for no: Node in get_tree().get_nodes_in_group("npc"):
		nos.append(no as Node3D)
	for no: Node in main.get_node("GinasioFisico").get_children():
		if no is Node3D and not nos.has(no):
			nos.append(no as Node3D)
	return nos


func test_npcs_e_placas_so_aparecem_com_o_chao_pronto() -> void:
	var main := MainScene.instantiate()
	var cm: ChunkManager = main.get_node("ChunkManager")
	## Só os 3x3 chunks em volta do jogador: o resto do mundo nunca fica pronto.
	cm.raio_chunks = 1
	add_child_autofree(main)
	var nos := _a_espera_do_chao(main)
	assert_gt(nos.size(), PERTO_DO_INICIO.size())
	for no: Node3D in nos:
		assert_false(no.visible, "%s escondido antes de qualquer chunk" % no.name)
	while cm.tem_chunks_pendentes():
		cm._process(0.0)
	var escondidos := 0
	for no: Node3D in nos:
		if not no.visible:
			escondidos += 1
			continue
		assert_true(
			cm.chunk_pronto_em(no.global_position), "%s aparece só no chunk pronto" % no.name
		)
		if no.is_in_group("npc") and not no.has_meta("posicao_fixa"):
			var embaixo := Vector3i(no.global_position.floor()) + Vector3i.DOWN
			assert_true(BlockRegistry.e_solido(cm.get_block(embaixo)), "%s no chão" % no.name)
	for nome: String in PERTO_DO_INICIO:
		assert_true((main.get_node(nome) as Node3D).visible, nome + " aparece perto do início")
	assert_gt(escondidos, 0, "longe do jogador segue escondido até o chunk ficar pronto")
