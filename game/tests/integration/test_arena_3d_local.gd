extends GutTest
## Batalha no local (ADR-060): a câmera da arena não fica atrás de uma parede.

const ArenaScene := preload("res://ui/battle_screen/arena_3d.tscn")


func _parede(pos: Vector3) -> StaticBody3D:
	var parede := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(20.0, 20.0, 1.0)
	forma.shape = caixa
	parede.add_child(forma)
	add_child_autofree(parede)
	parede.global_position = pos
	return parede


func _arena_no_local() -> Arena3D:
	var arena := ArenaScene.instantiate() as Arena3D
	add_child_autofree(arena)
	arena.entrar_no_palco(Transform3D.IDENTITY)
	return arena


func test_sem_obstaculo_a_camera_fica_onde_estava() -> void:
	var arena := _arena_no_local()
	await wait_physics_frames(2)
	arena.desobstruir_camera()
	assert_almost_eq(arena.get_node("Camera").position, Arena3D.CAMERA_PALCO, Vector3.ONE * 0.01)


func test_parede_atras_da_camera_vira_para_o_outro_lado() -> void:
	_parede(Vector3(0.0, 0.0, 3.0))
	var arena := _arena_no_local()
	await wait_physics_frames(2)
	arena.desobstruir_camera()
	var camera := arena.get_node("Camera") as Camera3D
	assert_lt(camera.position.z, 0.0, "foi para o lado livre")


func test_paredes_dos_dois_lados_aproxima_a_camera() -> void:
	_parede(Vector3(0.0, 0.0, 3.0))
	_parede(Vector3(0.0, 0.0, -2.5))
	var arena := _arena_no_local()
	await wait_physics_frames(2)
	arena.desobstruir_camera()
	var camera := arena.get_node("Camera") as Camera3D
	assert_lt(absf(camera.position.z), 3.0, "antes da parede")


func test_lado_em_cima_de_um_morro_pousa_no_topo_do_bloco() -> void:
	## Bloco de 1 m embaixo do lado do jogador (x = -1.4): o corpo sobe para y = 1.
	var morro := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(1.0, 1.0, 1.0)
	forma.shape = caixa
	morro.add_child(forma)
	add_child_autofree(morro)
	morro.global_position = Vector3(-1.4, 0.5, 0.0)
	await wait_physics_frames(2)
	var arena := ArenaScene.instantiate() as Arena3D
	add_child_autofree(arena)
	arena.trocar_corpo(Arena3D.Lado.JOGADOR, CreatureRegistry.get_creature("charmander"))
	arena.entrar_no_palco(Transform3D.IDENTITY)
	assert_almost_eq(arena.corpo_do_lado(Arena3D.Lado.JOGADOR).position.y, 1.0, 0.05)
	assert_almost_eq(arena._posicao_base(Arena3D.Lado.OPONENTE).y, 0.0, 0.05, "sem chão: fica")


## Relato do dono (08/nov): batalha perto de casa abria com a câmera dentro da
## parede. O palco mede o espaço livre para o BattleScreen girar até achar um lado bom.
func test_parede_entre_os_dois_lados_reduz_o_espaco_livre() -> void:
	var arena := _arena_no_local()
	await wait_physics_frames(2)
	assert_almost_eq(arena.espaco_livre(), 1.0, 0.01, "campo aberto")
	var parede := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(1.0, 20.0, 20.0)
	forma.shape = caixa
	parede.add_child(forma)
	add_child_autofree(parede)
	await wait_physics_frames(2)
	assert_lt(arena.espaco_livre(), 0.9, "parede no meio do palco")


func test_camera_dentro_de_bloco_sobe_para_ver_de_cima() -> void:
	## Paredes baixas (3 m) dos dois lados: a câmera alta enxerga por cima.
	for z: float in [3.0, -2.5]:
		var parede := StaticBody3D.new()
		var forma := CollisionShape3D.new()
		var caixa := BoxShape3D.new()
		caixa.size = Vector3(20.0, 3.0, 1.0)
		forma.shape = caixa
		parede.add_child(forma)
		add_child_autofree(parede)
		parede.global_position = Vector3(0.0, 1.0, z)
	var arena := _arena_no_local()
	await wait_physics_frames(2)
	arena.desobstruir_camera()
	var camera := arena.get_node("Camera") as Camera3D
	assert_gt(camera.position.y, 2.4, "subiu acima do muro")


## Playtest 08/nov: perto de casa o Bulbasaur pousava no telhado (o raio
## começava 6 m acima e pegava o bloco mais alto). Chão perto do encontro vence.
func test_telhado_acima_nao_vira_chao() -> void:
	var chao := StaticBody3D.new()
	var forma_chao := CollisionShape3D.new()
	var caixa_chao := BoxShape3D.new()
	caixa_chao.size = Vector3(20.0, 1.0, 20.0)
	forma_chao.shape = caixa_chao
	chao.add_child(forma_chao)
	add_child_autofree(chao)
	chao.global_position = Vector3(0.0, -0.5, 0.0)
	var telhado := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(3.0, 1.0, 3.0)
	forma.shape = caixa
	telhado.add_child(forma)
	add_child_autofree(telhado)
	telhado.global_position = Vector3(-1.4, 4.5, 0.0)
	await wait_physics_frames(2)
	var arena := ArenaScene.instantiate() as Arena3D
	add_child_autofree(arena)
	arena.trocar_corpo(Arena3D.Lado.JOGADOR, CreatureRegistry.get_creature("charmander"))
	arena.entrar_no_palco(Transform3D.IDENTITY)
	assert_almost_eq(arena.corpo_do_lado(Arena3D.Lado.JOGADOR).position.y, 0.0, 0.05)


## H-004: um Pokémon pequeno (Igglybuff 0,39 m, Zigzagoon) sumia atrás de folhas
## ou parede: a linha da câmera até o centro do palco estava livre, mas a linha
## até o corpo baixo de um dos lados não. A câmera agora confere os dois lados.
func _parede_estreita(centro: Vector3, tamanho: Vector3) -> void:
	var parede := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = tamanho
	forma.shape = caixa
	parede.add_child(forma)
	add_child_autofree(parede)
	parede.global_position = centro


func test_parede_na_linha_do_corpo_pequeno_muda_a_camera() -> void:
	## Cobre só a linha câmera -> Pokémon do jogador (x = -1,4); o centro fica livre.
	_parede_estreita(Vector3(-0.75, 1.0, 2.5), Vector3(0.9, 3.0, 0.3))
	var arena := _arena_no_local()
	await wait_physics_frames(2)
	arena.desobstruir_camera()
	var camera := arena.get_node("Camera") as Camera3D
	assert_lt(camera.position.z, 0.0, "foi para o lado em que o corpo aparece")


func test_corpo_oculto_dos_dois_lados_sobe_a_camera() -> void:
	## As duas câmeras baixas escondem o corpo (o centro ainda aparece): vai para cima.
	_parede_estreita(Vector3(-0.75, 1.0, 2.5), Vector3(0.9, 3.0, 0.3))
	_parede_estreita(Vector3(-0.75, 1.0, -2.5), Vector3(0.9, 3.0, 0.3))
	var arena := _arena_no_local()
	await wait_physics_frames(2)
	arena.desobstruir_camera()
	var camera := arena.get_node("Camera") as Camera3D
	assert_gt(camera.position.y, 2.4, "câmera alta, por cima das paredes")


func test_corpo_do_oponente_tambem_conta() -> void:
	_parede_estreita(Vector3(0.75, 1.0, 2.5), Vector3(0.9, 3.0, 0.3))
	var arena := _arena_no_local()
	await wait_physics_frames(2)
	arena.desobstruir_camera()
	var camera := arena.get_node("Camera") as Camera3D
	assert_lt(camera.position.z, 0.0, "foi para o lado em que o corpo aparece")


func test_tronco_na_frente_e_atras_gira_a_camera_em_vez_de_apertar() -> void:
	## Troncos (2 m de largura) em frente e atrás do palco: as câmeras de lado e as
	## altas ficam atrás deles; uma câmera girada vê os dois corpos.
	_parede_estreita(Vector3(0.0, 5.0, 3.0), Vector3(2.0, 20.0, 0.4))
	_parede_estreita(Vector3(0.0, 5.0, -3.0), Vector3(2.0, 20.0, 0.4))
	var arena := _arena_no_local()
	await wait_physics_frames(2)
	assert_almost_eq(arena.espaco_livre(), 1.0, 0.01, "existe câmera com os dois corpos à vista")
	arena.desobstruir_camera()
	var camera := arena.get_node("Camera") as Camera3D
	assert_gt(absf(camera.position.x), 1.5, "câmera girada, não encostada no tronco")
	assert_gt(camera.position.length(), 4.0, "e à distância normal")
