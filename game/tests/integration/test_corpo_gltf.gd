extends GutTest
## ADR-058: CorpoGltf instancia o GLB do personagem com os pés no chão do NPC,
## toca idle em laço, troca a expressão por uv1_offset e aceita o contrato dos
## outros corpos (aplicar_aparencia, definir_faixa).

const CENAS: Array = [
	"res://entities/characters/corpo_marina.tscn",
	"res://entities/characters/corpo_rafael.tscn",
	"res://entities/characters/corpo_helena.tscn",
	"res://entities/characters/corpo_andre.tscn",
	## ADR-059: NPCs de apoio.
	"res://entities/characters/corpo_lina.tscn",
	"res://entities/characters/corpo_construtor.tscn",
	"res://entities/characters/corpo_comerciante.tscn",
	"res://entities/characters/corpo_refugio.tscn",
	"res://entities/characters/corpo_lia.tscn",
	"res://entities/characters/corpo_dora.tscn",
	"res://entities/characters/corpo_bento.tscn",
	"res://entities/characters/corpo_rock_recepcao.tscn",
	"res://entities/characters/corpo_rock_enfermeira.tscn",
	"res://entities/characters/corpo_rock_vendedor.tscn",
	## NPCS-ACABAMENTO.
	"res://entities/characters/corpo_guardiao_pedra.tscn",
	"res://entities/characters/corpo_guardiao_brasa.tscn",
	"res://entities/characters/corpo_guardiao_gota.tscn",
	"res://entities/characters/corpo_guardiao_faisca.tscn",
	"res://entities/characters/corpo_guardiao_final.tscn",
	"res://entities/characters/corpo_treinador_tico.tscn",
	"res://entities/characters/corpo_treinador_bia.tscn",
	"res://entities/characters/corpo_rock_mineira.tscn",
	"res://entities/characters/corpo_rock_alpinista.tscn",
	"res://entities/characters/corpo_rock_lider.tscn",
]
const ANIMACOES: Array = ["idle", "walk", "greet", "confident", "surprised"]


func _corpo(cena: String = CENAS[0]) -> CorpoGltf:
	var corpo := (load(cena) as PackedScene).instantiate() as CorpoGltf
	corpo.position = Vector3(0.0, CorpoGltf.ALTURA_PIVO, 0.0)
	add_child_autofree(corpo)
	return corpo


func test_cada_cena_instancia_o_glb_com_os_pes_no_chao_e_dentro_do_bloco() -> void:
	for cena: String in CENAS:
		var corpo := _corpo(cena)
		var malhas := corpo.find_children("*", "MeshInstance3D", true, false)
		assert_eq(malhas.size(), 1, "%s: uma malha só" % cena)
		var malha := malhas[0] as MeshInstance3D
		var caixa := malha.global_transform * malha.get_aabb()
		assert_almost_eq(caixa.position.y, 0.0, 0.03, "%s: pés em y 0" % cena)
		assert_lte(caixa.end.y, 2.25, "%s: topo abaixo da placa de nome (2,3 m)" % cena)
		assert_gte(caixa.end.y, 1.95, "%s: cerca de 2 m" % cena)
		assert_gte(caixa.position.x, -0.62, "%s: cabe no bloco em x" % cena)
		assert_lte(caixa.end.x, 0.62, cena)
		assert_gte(caixa.position.z, -0.65, "%s: cabe no bloco em z" % cena)
		assert_lte(caixa.end.z, 0.65, cena)
		assert_lte(malha.mesh.get_surface_count(), 3, "%s: atlas + rosto" % cena)


func test_tem_esqueleto_padrao_e_as_cinco_animacoes() -> void:
	for cena: String in CENAS:
		var corpo := _corpo(cena)
		var esqueleto := (
			corpo.find_children("*", "Skeleton3D", true, false).pop_front() as Skeleton3D
		)
		assert_not_null(esqueleto, cena)
		for osso: String in ["corpo", "cabeca", "braco_dir", "braco_esq", "perna_dir", "perna_esq"]:
			assert_gte(esqueleto.find_bone(osso), 0, "%s: osso %s" % [cena, osso])
		var lista := corpo.animacoes()
		for nome: String in ANIMACOES:
			assert_true(lista.has(nome), "%s: animação %s" % [cena, nome])


func test_idle_toca_em_laco_ao_entrar_na_arvore() -> void:
	var corpo := _corpo()
	assert_eq(corpo.animacao_atual(), "idle")
	var animador := (
		corpo.find_children("*", "AnimationPlayer", true, false).pop_front() as AnimationPlayer
	)
	assert_eq(animador.get_animation("idle").loop_mode, Animation.LOOP_LINEAR)
	assert_eq(animador.get_animation("walk").loop_mode, Animation.LOOP_LINEAR)
	assert_eq(animador.get_animation("greet").loop_mode, Animation.LOOP_NONE)


func test_tocar_outra_animacao_e_voltar_ao_idle_quando_termina() -> void:
	var corpo := _corpo()
	corpo.tocar("greet")
	assert_eq(corpo.animacao_atual(), "greet")
	var animador := (
		corpo.find_children("*", "AnimationPlayer", true, false).pop_front() as AnimationPlayer
	)
	animador.seek(animador.get_animation("greet").length - 0.05, true)
	animador.advance(0.1)
	## O idle está na fila; o AnimationPlayer troca no quadro seguinte.
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(corpo.animacao_atual(), "idle")
	corpo.tocar("nao_existe")
	assert_eq(corpo.animacao_atual(), "idle", "nome desconhecido é ignorado")


func test_definir_expressao_troca_o_offset_do_rosto_e_ignora_nome_desconhecido() -> void:
	var corpo := _corpo()
	var rosto := corpo.material_do_rosto()
	assert_not_null(rosto, "material do rosto achado")
	assert_eq(rosto.uv1_offset, Vector3.ZERO, "normal = linha 0")
	corpo.definir_expressao("surpresa")
	assert_almost_eq(rosto.uv1_offset.y, 3.0 / 8.0, 0.0001, "4ª linha")
	assert_eq(corpo.expressao, "surpresa")
	corpo.definir_expressao("xyz")
	assert_eq(corpo.expressao, "surpresa", "ignorado")
	assert_almost_eq(rosto.uv1_offset.y, 3.0 / 8.0, 0.0001)
	## O material do rosto é uma cópia própria: não vaza pra outra instância.
	var outro := _corpo()
	assert_eq(outro.material_do_rosto().uv1_offset, Vector3.ZERO)


func test_contrato_dos_outros_corpos() -> void:
	var corpo := _corpo()
	corpo.aplicar_aparencia(CharacterAppearance.new())
	corpo.definir_faixa(Color.RED)
	assert_eq(corpo.cor_faixa, Color.RED)
	assert_eq(corpo.get_node("Modelo").position, Vector3(0.0, -0.95, 0.0))
