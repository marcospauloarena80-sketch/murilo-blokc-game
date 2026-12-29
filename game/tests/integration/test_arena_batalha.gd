extends GutTest
## Batalha do líder na arena monumental (ADR-055): a mesma BattleScreen e o
## mesmo BattleService de sempre, com a Arena3D levada para o campo de verdade
## e o jogador na área do desafiante; os telões mostram só dados reais.

const BattleScreenScene := preload("res://ui/battle_screen/battle_screen.tscn")
const Arena3DScene := preload("res://ui/battle_screen/arena_3d.tscn")
const ARENA: String = "ginasio_normal"


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo(Campanha.FACIL)
	GameState.mudar_estado(GameState.State.PLAYING)
	GameState.equipe_cubelins = [CreatureInstance.new("eevee", 30)]


func after_each() -> void:
	GameState.telas_abertas.clear()
	GameState.reiniciar_para_novo_jogo()


func _ginasio() -> GinasioFisico:
	var ginasio := GinasioFisico.new()
	add_child_autofree(ginasio)
	return ginasio


## Jogador (nó do corpo, 0,95 acima dos pés) na coluna relativa rel, no piso.
func _jogador_em(ginasio: GinasioFisico, rel: Array) -> Node3D:
	var jogador := Node3D.new()
	jogador.add_to_group("player")
	add_child_autofree(jogador)
	var pes := PlantaGinasio.no_mundo("normal", rel, 2, ginasio.nivel_piso())
	jogador.global_position = pes + Vector3(0, 0.95, 0)
	return jogador


func _vencer_os_quatro() -> void:
	GameState.campanha.intermediarios_vencidos.assign(["theo", "marina", "rafael_normal", "helena"])


func test_arena_3d_entra_e_sai_do_palco() -> void:
	var arena := Arena3DScene.instantiate() as Arena3D
	add_child_autofree(arena)
	var camera := arena.get_node("Camera") as Camera3D
	var camera_antes := camera.transform
	var base := Transform3D(
		Basis(Vector3.UP, -PI / 2.0).scaled(Vector3.ONE * 2.5), Vector3(10, 30, 20)
	)
	arena.entrar_no_palco(base)
	assert_true(arena.no_palco)
	assert_eq(arena.transform, base, "cena no centro do campo")
	assert_false((arena.get_node("Chao") as Node3D).visible, "sem o chão verde")
	assert_false((arena.get_node("Sol") as Node3D).visible, "sem o sol próprio")
	assert_ne(camera.transform, camera_antes, "câmera do palco")
	## +x da cena (do desafiante para o líder) vira +z do mundo.
	var oponente := arena.to_global(Arena3D.POS_OPONENTE)
	assert_almost_eq(oponente, Vector3(10, 30, 20 + 1.4 * 2.5), Vector3.ONE * 0.01)
	arena.sair_do_palco()
	assert_false(arena.no_palco)
	assert_eq(arena.transform, Transform3D.IDENTITY)
	assert_true((arena.get_node("Chao") as Node3D).visible)
	assert_true((arena.get_node("Sol") as Node3D).visible)
	assert_eq(camera.transform, camera_antes, "câmera de volta")


func test_palco_so_dentro_da_arena_e_da_arena_certa() -> void:
	var ginasio := _ginasio()
	var no_campo := _jogador_em(ginasio, [91, 170]).global_position
	var palco := ginasio.palco_da_arena(ARENA, no_campo)
	assert_false(palco.is_empty(), "dentro da arena")
	if palco.is_empty():
		return
	var centro := PlantaGinasio.no_mundo("normal", [91, 165], 2, ginasio.nivel_piso())
	var base: Transform3D = palco["base"]
	assert_almost_eq(base.origin, centro, Vector3.ONE * 0.01, "centro do campo")
	assert_almost_eq(base.basis.get_scale(), Vector3.ONE * Arena3D.ESCALA_PALCO, Vector3.ONE * 0.01)
	var desafiante := PlantaGinasio.no_mundo("normal", [91, 154], 2, ginasio.nivel_piso())
	assert_almost_eq(palco["desafiante"], desafiante + Vector3(0, 0.95, 0), Vector3.ONE * 0.01)
	var lider := PlantaGinasio.no_mundo("normal", [91, 177], 3, ginasio.nivel_piso())
	var frente: Vector3 = palco["frente"]
	assert_gt(frente.dot((lider - desafiante).normalized()), 0.99, "de frente para o André")
	var no_portal := _jogador_em(ginasio, [91, 140]).global_position
	assert_true(ginasio.palco_da_arena(ARENA, no_portal).is_empty(), "fora da arena")
	assert_true(ginasio.palco_da_arena("ginasio_rock", no_campo).is_empty(), "outra arena")


func test_batalha_do_andre_na_arena_usa_o_campo_e_os_teloes() -> void:
	var ginasio := _ginasio()
	_vencer_os_quatro()
	var jogador := _jogador_em(ginasio, [91, 174])
	var tela := BattleScreenScene.instantiate() as BattleScreen
	add_child_autofree(tela)
	var gerador := RandomNumberGenerator.new()
	gerador.seed = 3
	tela.gerador = gerador
	EventBus.arena_challenge_started.emit(ARENA)
	assert_true(tela._arena_3d.no_palco, "Arena3D no campo")
	var palco := ginasio.palco_da_arena(ARENA, jogador.global_position)
	assert_almost_eq(jogador.global_position, palco["desafiante"], Vector3.ONE * 0.01)
	assert_eq(tela._batalha.equipe_oponente.size(), 6, "equipe do André")
	assert_true(tela._batalha.de_treinador, "batalha de treinador de sempre")
	var placares := get_tree().get_nodes_in_group(PlacarArena.GRUPO)
	## F-036: cada ginásio com arena monumental tem o seu placar; o do André é o do Normal.
	var do_normal: Array = []
	for candidato: PlacarArena in placares:
		if candidato.tipo == "normal":
			do_normal.append(candidato)
	assert_eq(do_normal.size(), 1, "um placar com os dois telões no Normal")
	var placar := do_normal[0] as PlacarArena
	var nome := tela._batalha.oponente_ativo().nome_exibido().to_upper()
	assert_string_contains(placar.texto(), nome, "telão mostra o Pokémon do André")
	assert_string_contains(placar.texto(), "EM CAMPO  1  ×  6", "quantos lutam")
	tela._encerrar()
	assert_false(tela._arena_3d.no_palco, "saiu do palco")
	assert_false(placar.em_batalha)
	assert_string_contains(placar.texto(), "DESAFIO LIBERADO")


func test_batalha_fora_da_arena_fica_no_palco_padrao() -> void:
	var ginasio := _ginasio()
	_vencer_os_quatro()
	_jogador_em(ginasio, [91, 140])
	var tela := BattleScreenScene.instantiate() as BattleScreen
	add_child_autofree(tela)
	EventBus.arena_challenge_started.emit(ARENA)
	assert_false(tela._arena_3d.no_palco)
	tela._encerrar()


func test_placar_mostra_o_progresso_real() -> void:
	var ginasio := _ginasio()
	var placar := get_tree().get_nodes_in_group(PlacarArena.GRUPO)[0] as PlacarArena
	assert_string_contains(placar.texto(), "6 POKÉMON")
	assert_string_contains(placar.texto(), "TREINADORES 0/4")
	GameState.campanha.intermediarios_vencidos.assign(["theo", "marina"])
	placar.mostrar_progresso()
	assert_string_contains(placar.texto(), "TREINADORES 2/4")
	_vencer_os_quatro()
	placar.mostrar_progresso()
	assert_string_contains(placar.texto(), "DESAFIO LIBERADO")
	GameState.campanha.ginasios_vencidos.append("normal")
	placar.mostrar_progresso()
	assert_string_contains(placar.texto(), "INSÍGNIA CONQUISTADA")
	assert_not_null(ginasio)


func test_placar_na_frente_dos_teloes() -> void:
	var ginasio := _ginasio()
	var placar := get_tree().get_nodes_in_group(PlacarArena.GRUPO)[0] as PlacarArena
	var labels := placar.get_children()
	assert_eq(labels.size(), 2, "um texto por telão")
	var o := PlantaGinasio.origem("normal")
	var oeste := labels[0] as Label3D
	var leste := labels[1] as Label3D
	assert_almost_eq(oeste.global_position.x, o.x + 68.04, 0.001, "na frente do telão oeste")
	assert_almost_eq(leste.global_position.x, o.x + 115 - 0.04, 0.001, "na frente do telão leste")
	## A frente do Label3D (+z local) aponta para dentro da arena.
	assert_gt(oeste.global_transform.basis.z.x, 0.99)
	assert_lt(leste.global_transform.basis.z.x, -0.99)
	var y := ginasio.nivel_piso() + 2 + ArenaNormal.Y_TELAO.x + 1.5
	assert_almost_eq(oeste.global_position.y, float(y), 0.001, "nas linhas de baixo do telão")
