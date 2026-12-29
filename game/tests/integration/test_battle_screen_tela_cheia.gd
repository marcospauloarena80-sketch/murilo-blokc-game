extends GutTest
## BATALHA-UI (08/nov/2026): tela de batalha única e imersiva — Arena3D em tela
## cheia e HUD por cima (placas dos combatentes nos cantos, painel de ações
## embaixo). Em 16:9 (1280x720), no celular deitado (812x375) e em pé
## (375x812): nada sai da tela, as placas e o painel não se sobrepõem, nenhum
## texto fica cortado e sobra espaço para ver a arena.

const BattleScreenScene := preload("res://ui/battle_screen/battle_screen.tscn")
const CreatureScene := preload("res://entities/creatures/creature.tscn")
const TAMANHOS: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(812, 375), Vector2i(375, 812)]


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo(Campanha.FACIL)
	GameState.inventario_hotbar = InventoryModel.new(8)
	GameState.inventario_mochila = InventoryModel.new(24)
	GameState.inventario_hotbar.adicionar("pocao_cura", 2)
	GameState.inventario_hotbar.adicionar("poke_bola", 3)


func after_each() -> void:
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)


func _equipe() -> Array[CreatureInstance]:
	var lider := CreatureInstance.new("charizard", 36)
	lider.ataques_conhecidos.assign(["flamethrower", "clanging_scales", "iron_tail", "headbutt"])
	lider.pp.clear()
	for golpe_id: String in lider.ataques_conhecidos:
		lider.pp[golpe_id] = AttackRegistry.get_ataque(golpe_id).pp
	var equipe: Array[CreatureInstance] = [lider]
	for especie: String in ["bulbasaur", "buizel", "rookidee", "budew", "geodude"]:
		equipe.append(CreatureInstance.new(especie, 12))
	return equipe


func _tela_na_janela(tamanho: Vector2i) -> BattleScreen:
	var janela := SubViewport.new()
	janela.size = tamanho
	add_child_autofree(janela)
	GameState.equipe_cubelins = _equipe()
	var tela := BattleScreenScene.instantiate() as BattleScreen
	janela.add_child(tela)
	return tela


func _selvagem(especie: String) -> Creature:
	var criatura := CreatureScene.instantiate() as Creature
	add_child_autofree(criatura)
	criatura.configurar(CreatureRegistry.get_creature(especie))
	return criatura


func _blocos(tela: BattleScreen) -> Dictionary:
	var blocos := {"painel": tela.get_node("Control/Painel") as Control}
	for nome: String in ["PlacaOponente", "PlacaJogador"]:
		var placa := tela.get_node("Control/" + nome) as Control
		if placa.is_visible_in_tree():
			blocos[nome] = placa
	return blocos


## Texto inteiro: rótulo/botão sem quebra cabe na largura; com quebra, todas
## as linhas aparecem.
func _assert_texto_inteiro(no: Control, caso: String) -> void:
	if no is Label:
		var rotulo := no as Label
		if rotulo.text == "":
			return
		if rotulo.autowrap_mode == TextServer.AUTOWRAP_OFF:
			var fonte := rotulo.get_theme_font("font")
			var largura := (
				fonte
				. get_multiline_string_size(
					rotulo.text,
					HORIZONTAL_ALIGNMENT_LEFT,
					-1,
					rotulo.get_theme_font_size("font_size")
				)
				. x
			)
			assert_lte(largura, rotulo.size.x + 1.0, "%s: '%s' cortado" % [caso, rotulo.text])
		else:
			assert_lte(rotulo.get_line_count(), maxi(rotulo.get_visible_line_count(), 1))
	elif no is Button:
		var botao := no as Button
		var minimo := botao.get_minimum_size()
		assert_lte(minimo.x, botao.size.x + 1.0, "%s: botão '%s' largo" % [caso, botao.text])
		assert_lte(minimo.y, botao.size.y + 1.0, "%s: botão '%s' alto" % [caso, botao.text])


func _assert_hud_ok(tela: BattleScreen, tamanho: Vector2i, caso: String) -> void:
	await wait_process_frames(4)
	var tela_rect := Rect2(Vector2.ZERO, tamanho)
	var arena := tela.get_node("Control/ArenaContainer") as Control
	assert_eq(arena.get_global_rect(), tela_rect, "%s: arena em tela cheia" % caso)
	var blocos := _blocos(tela)
	var nomes: Array = blocos.keys()
	for i in range(nomes.size()):
		var ret := (blocos[nomes[i]] as Control).get_global_rect()
		assert_true(tela_rect.encloses(ret), "%s: %s %s dentro da tela" % [caso, nomes[i], ret])
		for j in range(i + 1, nomes.size()):
			var outro := (blocos[nomes[j]] as Control).get_global_rect()
			assert_false(
				ret.intersects(outro), "%s: %s %s x %s %s" % [caso, nomes[i], ret, nomes[j], outro]
			)
		for no: Node in (blocos[nomes[i]] as Control).find_children("*", "Control", true, false):
			var controle := no as Control
			if not controle.is_visible_in_tree():
				continue
			assert_true(
				ret.grow(1.0).encloses(controle.get_global_rect()),
				"%s: %s dentro de %s" % [caso, controle.name, nomes[i]]
			)
			_assert_texto_inteiro(controle, caso)
	## Sobra uma faixa livre para ver as criaturas (entre as placas de cima e o painel).
	var painel := (blocos["painel"] as Control).get_global_rect()
	var topo := (blocos["PlacaOponente"] as Control).get_global_rect().end.y
	if tamanho.x > tamanho.y:
		topo = maxf(topo, (blocos["PlacaJogador"] as Control).get_global_rect().end.y)
		if tamanho.y >= 600:
			topo = (blocos["PlacaOponente"] as Control).get_global_rect().end.y
	assert_gt(painel.position.y - topo, tamanho.y * 0.12, "%s: faixa livre da arena" % caso)


func test_batalha_selvagem_cabe_sem_sobrepor() -> void:
	for tamanho: Vector2i in TAMANHOS:
		var tela := _tela_na_janela(tamanho)
		tela._abrir(_selvagem("budew"))
		await _assert_hud_ok(tela, tamanho, "%s selvagem" % tamanho)
		tela._mostrar_troca(false)
		await _assert_hud_ok(tela, tamanho, "%s troca" % tamanho)
		tela._esconder_escolhas()
		tela._ao_usar_pocao()
		await _assert_hud_ok(tela, tamanho, "%s itens" % tamanho)


func test_batalha_de_lider_cabe_sem_sobrepor() -> void:
	for tamanho: Vector2i in TAMANHOS:
		var tela := _tela_na_janela(tamanho)
		tela._abrir_arena("ginasio_normal")
		await _assert_hud_ok(tela, tamanho, "%s líder" % tamanho)
		assert_gt(tela._barra_selvagem.size.y, tela._barra_jogador.size.y, "barra destacada")


## Estilo GO: dois botões grandes — ataque rápido e super ataque — com nome,
## tipo (cor), poder e energia; a barra de energia do super enche com os
## rápidos e o botão acende quando chega ao custo. A dica diz onde trocar.
func test_botoes_rapido_e_super_com_energia() -> void:
	var tela := _tela_na_janela(Vector2i(1280, 720))
	var lider := GameState.equipe_cubelins[0]
	lider.golpe_rapido = "ember"
	lider.golpe_super = "flamethrower"
	tela._abrir(_selvagem("budew"))
	await wait_process_frames(2)
	var rapido := tela._botoes_ataque[0]
	var super_botao := tela._botoes_ataque[1]
	assert_false(tela._botoes_ataque[2].visible, "só dois botões de golpe")
	assert_false(tela._botoes_ataque[3].visible)
	assert_string_contains(rapido.text, "Ember")
	assert_string_contains(rapido.text, "Fogo")
	assert_string_contains(rapido.text, "Poder %d" % AttackRegistry.get_ataque("ember").poder)
	assert_string_contains(super_botao.text, "Flamethrower")
	assert_string_contains(super_botao.text, "Poder 90")
	var custo := AttackRegistry.get_ataque("flamethrower").energia
	assert_string_contains(super_botao.text, "Energia 0/%d" % custo)
	assert_true(super_botao.disabled, "sem energia o super fica apagado")
	var barra := super_botao.get_node("Energia") as ProgressBar
	assert_true(barra.is_visible_in_tree(), "barra de energia aparece")
	assert_eq(barra.max_value, float(custo))
	var estilo := super_botao.get_theme_stylebox("normal") as StyleBoxFlat
	assert_eq(estilo.bg_color, TabelaTipos.cor("fire").darkened(0.25), "cor do tipo")
	assert_true(tela._dica_golpes.is_visible_in_tree())
	assert_string_contains(tela._dica_golpes.text, "Laboratório")
	assert_string_contains(tela._dica_golpes.text, "Disco")

	tela._batalha.somar_energia(lider, custo)
	tela._atualizar()
	assert_false(super_botao.disabled, "com energia o super acende")
	assert_eq(barra.value, float(custo))
	tela._ao_atacar(1)
	assert_true(
		(
			tela._batalha.mensagens.has("Charizard usou Flamethrower!")
			or tela._linhas_log.has("Charizard usou Flamethrower!")
		),
		"super usado"
	)
	assert_lt(tela._batalha.energia_do_lado(0), custo, "gastou energia")
