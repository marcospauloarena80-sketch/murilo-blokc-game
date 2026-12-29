extends GutTest
## W3: CorpoPokemon instancia o modelo do Cobblemon (escala, pivô, animações por nome lógico),
## cai na caixa quando a espécie não tem modelo e troca caixa -> modelo quando o pacote chega.

const CreatureScene := preload("res://entities/creatures/creature.tscn")


func after_each() -> void:
	ModelosPokemon.simular_pacote_ausente("principal", false)


func _def(slug: String) -> CreatureDef:
	var def := CreatureDef.new()
	def.especie_id = slug
	def.nome = slug
	def.numero_dex = 1
	def.cor = Color(0.3, 0.7, 0.25)
	return def


func _animador(corpo: CorpoPokemon) -> AnimationPlayer:
	var lista := corpo.find_children("*", "AnimationPlayer", true, false)
	return lista[0] as AnimationPlayer if not lista.is_empty() else null


func test_bulbasaur_com_modelo_escala_pivo_e_idle_em_laco() -> void:
	var corpo := CorpoPokemon.criar(_def("bulbasaur"))
	add_child_autofree(corpo)
	assert_true(corpo.tem_modelo())
	assert_eq(corpo.name, &"Corpo")
	assert_not_null(corpo.get_node_or_null("Modelo"))
	assert_null(corpo.get_node_or_null("Caixa"), "com modelo não há caixa")
	var modelo := corpo.get_node("Modelo") as Node3D
	assert_almost_eq(modelo.scale.x, 0.85, 0.001, "baseScale do Cobblemon")
	var animador := _animador(corpo)
	assert_not_null(animador)
	assert_eq(animador.current_animation, "ground_idle")
	assert_eq(animador.get_animation("ground_idle").loop_mode, Animation.LOOP_LINEAR)
	assert_between(corpo.altura(), 0.65, 0.9)


func test_tocar_por_nome_logico_e_fallback_procedural() -> void:
	var corpo := CorpoPokemon.criar(_def("bulbasaur"))
	add_child_autofree(corpo)
	assert_true(corpo.tocar("walk"))
	assert_eq(_animador(corpo).current_animation, "ground_walk")
	assert_true(corpo.tocar("run"), "sem ground_run usa a caminhada")
	assert_false(corpo.tocar("ataque_fisico"), "bulbasaur não tem physical: avanço procedural")
	corpo.piscar_dano()
	corpo.balancar()
	corpo.virar_para(corpo.global_position + Vector3(5.0, 0.0, 0.0))
	assert_almost_eq(corpo.global_rotation.y, -PI / 2.0, 0.01, "frente -Z virada para +X")


func test_pikachu_tem_ataques_do_modelo() -> void:
	var corpo := CorpoPokemon.criar(_def("pikachu"))
	add_child_autofree(corpo)
	assert_true(corpo.tocar("ataque_fisico"))
	assert_eq(_animador(corpo).current_animation, "physical")


func test_slug_sem_modelo_monta_a_caixa() -> void:
	var corpo := CorpoPokemon.criar(_def("nao_existe_xyz"))
	add_child_autofree(corpo)
	assert_false(corpo.tem_modelo())
	var caixa := corpo.get_node_or_null("Caixa") as MeshInstance3D
	assert_not_null(caixa)
	assert_not_null(caixa.get_node_or_null("OlhoEsquerdo"))
	assert_false(corpo.tocar("ataque_fisico"))
	corpo.piscar_dano()


func test_troca_caixa_por_modelo_quando_o_pacote_chega() -> void:
	ModelosPokemon.simular_pacote_ausente("principal")
	var corpo := CorpoPokemon.criar(_def("bulbasaur"))
	add_child_autofree(corpo)
	watch_signals(corpo)
	assert_false(corpo.tem_modelo())
	assert_not_null(corpo.get_node_or_null("Caixa"))

	ModelosPokemon.simular_pacote_ausente("principal", false)
	EventBus.pacote_modelos_carregado.emit(0)

	assert_true(corpo.tem_modelo())
	assert_signal_emitted(corpo, "modelo_carregado")
	assert_null(corpo.get_node_or_null("Caixa"))
	assert_eq(_animador(corpo).current_animation, "ground_idle")


func test_criatura_do_mundo_usa_o_modelo_e_mantem_a_caixa_escondida() -> void:
	var criatura := CreatureScene.instantiate() as Creature
	var def := _def("budew")
	def.cor_secundaria = Color(0.3, 0.7, 0.25)
	criatura.configurar(def)
	add_child_autofree(criatura)
	var corpo := criatura.get_node_or_null("Corpo") as CorpoPokemon
	assert_not_null(corpo)
	assert_true(corpo.tem_modelo())
	var caixa := criatura.get_node("MeshInstance3D") as MeshInstance3D
	assert_false(caixa.visible, "a caixa some quando o modelo aparece")
	assert_not_null(
		criatura.get_node_or_null("MeshInstance3D/Faixa"), "contrato dos testes antigos"
	)
	criatura._physics_process(1.0 / 60.0)


func test_criatura_troca_caixa_por_modelo_no_sinal() -> void:
	ModelosPokemon.simular_pacote_ausente("principal")
	var criatura := CreatureScene.instantiate() as Creature
	criatura.configurar(_def("bulbasaur"))
	add_child_autofree(criatura)
	var caixa := criatura.get_node("MeshInstance3D") as MeshInstance3D
	assert_true(caixa.visible)

	ModelosPokemon.simular_pacote_ausente("principal", false)
	EventBus.pacote_modelos_carregado.emit(0)

	assert_false(caixa.visible)
	assert_true((criatura.get_node("Corpo") as CorpoPokemon).tem_modelo())
