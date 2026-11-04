extends GutTest
## Ciclo 9, Frente 9B: barras de vida, log das últimas linhas (LINHAS_LOG) e
## arena 3D. Batalhas com gerador de semente fixa (ADR-040).

const BattleScreenScene := preload("res://ui/battle_screen/battle_screen.tscn")
const CreatureScene := preload("res://entities/creatures/creature.tscn")


func _criatura_selvagem(especie_id: String) -> Creature:
	var criatura := CreatureScene.instantiate() as Creature
	add_child_autofree(criatura)
	criatura.configurar(CreatureRegistry.get_creature(especie_id))
	return criatura


func _tela(
	especie_jogador: String, nivel: int, especie_selvagem: String, golpes: Array[String] = []
) -> BattleScreen:
	var inst := CreatureInstance.new(especie_jogador, nivel)
	if not golpes.is_empty():
		inst.ataques_conhecidos.assign(golpes)
		inst.pp.clear()
		for golpe_id: String in golpes:
			inst.pp[golpe_id] = AttackRegistry.get_ataque(golpe_id).pp
	GameState.equipe_cubelins = [inst]
	var tela := BattleScreenScene.instantiate() as BattleScreen
	add_child_autofree(tela)
	var gerador := RandomNumberGenerator.new()
	gerador.seed = 7
	tela.gerador = gerador
	tela._abrir(_criatura_selvagem(especie_selvagem))
	return tela


func before_each() -> void:
	GameState.equipe_cubelins = []
	GameState.deposito_cubelins = []
	GameState.inventario_hotbar = InventoryModel.new(8)
	GameState.inventario_mochila = InventoryModel.new(24)


func after_each() -> void:
	GameState.equipe_cubelins = []
	GameState.deposito_cubelins = []
	GameState.mudar_estado(GameState.State.PLAYING)


func test_barras_refletem_a_vida() -> void:
	var tela := _tela("geodude", 20, "budew")
	var jogador := tela._batalha.jogador_ativo()
	var selvagem := tela._batalha.selvagem
	tela._atualizar()
	assert_eq(int(tela._barra_jogador.max_value), jogador.vida_maxima_efetiva())
	assert_eq(int(tela._barra_selvagem.value), selvagem.vida_atual)

	selvagem.vida_atual = 1
	jogador.vida_atual = 2
	tela._atualizar()

	assert_eq(int(tela._barra_selvagem.value), 1)
	assert_eq(int(tela._barra_jogador.value), 2)


func test_log_recebe_linha_apos_atacar() -> void:
	## Geodude nv20 derruba o Budew nv5 num Tackle: usou, perdeu, desmaiou, XP.
	var tela := _tela("geodude", 20, "budew", ["tackle"])

	tela._ao_atacar(0)

	assert_string_contains(tela._log.text, "Geodude usou Tackle!")
	assert_string_contains(tela._log.text, "Budew selvagem perdeu")
	assert_string_contains(tela._log.text, "de vida.")


func test_log_guarda_so_as_ultimas_linhas() -> void:
	var tela := _tela("geodude", 20, "budew")
	var esperadas: Array[String] = []
	for i in range(BattleScreen.LINHAS_LOG + 2):
		tela._adicionar_log("linha %d" % i)
		esperadas.append("linha %d" % i)

	var ultimas := esperadas.slice(esperadas.size() - BattleScreen.LINHAS_LOG)
	assert_eq(tela._log.text, "\n".join(PackedStringArray(ultimas)))


## Tela de batalha numa janela do tamanho dado (a CanvasLayer usa o SubViewport).
func _tela_na_janela(tamanho: Vector2i) -> BattleScreen:
	var janela := SubViewport.new()
	janela.size = tamanho
	add_child_autofree(janela)
	GameState.equipe_cubelins = [CreatureInstance.new("geodude", 20)]
	var tela := BattleScreenScene.instantiate() as BattleScreen
	janela.add_child(tela)
	tela._abrir(_criatura_selvagem("budew"))
	return tela


## Linha inteira na caixa do log: começa e termina dentro da parte visível.
func _linha_inteira(log: RichTextLabel, linha: int) -> bool:
	var barra := log.get_v_scroll_bar()
	var topo := log.get_line_offset(linha)
	var fim := topo + log.get_line_height(linha)
	return topo >= barra.value - 0.5 and fim <= barra.value + barra.page + 0.5


## Auditoria QA-009: a caixa do log mostrava ~2,5 linhas (a última cortada ao
## meio e a mais nova escondida). Em 1280x720 e no celular (375x812) as linhas
## mais novas aparecem inteiras e nenhuma linha visível fica cortada.
func test_log_mostra_as_linhas_mais_novas_inteiras() -> void:
	for tamanho: Vector2i in [Vector2i(1280, 720), Vector2i(375, 812)]:
		var tela := _tela_na_janela(tamanho)
		for i in range(8):
			tela._adicionar_log("Charmander perdeu %d de vida. É super efetivo!" % i)
		await wait_frames(3)
		var log := tela._log
		var barra := log.get_v_scroll_bar()
		var total := log.get_line_count()
		assert_gt(
			total, BattleScreen.LINHAS_VISIVEIS_LOG, "%s: há mais linhas que a caixa" % tamanho
		)
		for linha in range(total - BattleScreen.LINHAS_VISIVEIS_LOG, total):
			assert_true(_linha_inteira(log, linha), "%s: linha %d inteira" % [tamanho, linha])
		for linha in range(total):
			var topo := log.get_line_offset(linha)
			var fim := topo + log.get_line_height(linha)
			var aparece := fim > barra.value + 0.5 and topo < barra.value + barra.page - 0.5
			if aparece:
				assert_true(_linha_inteira(log, linha), "%s: linha %d cortada" % [tamanho, linha])

		## Mesmo depois de o jogador rolar para cima, a linha nova aparece.
		barra.value = 0
		tela._adicionar_log("Linha nova")
		await wait_frames(3)
		assert_true(_linha_inteira(log, log.get_line_count() - 1), "%s: linha nova" % tamanho)


## Pokémon com os golpes de nome mais comprido, para o texto mais largo nos botões.
func _pokemon_de_golpes_longos(especie: String, nivel: int) -> CreatureInstance:
	var inst := CreatureInstance.new(especie, nivel)
	inst.ataques_conhecidos.assign(
		["infernal_parade", "stomping_tantrum", "first_impression", "clanging_scales"]
	)
	inst.pp.clear()
	for golpe_id: String in inst.ataques_conhecidos:
		inst.pp[golpe_id] = AttackRegistry.get_ataque(golpe_id).pp
	return inst


func _botoes_visiveis(tela: BattleScreen) -> Array[Button]:
	var botoes: Array[Button] = []
	for no: Node in tela.find_children("*", "Button", true, false):
		if (no as Button).is_visible_in_tree():
			botoes.append(no as Button)
	return botoes


## Painel e botões dentro da tela, a 4 px das bordas dos lados, e botões do
## tamanho do dedo.
func _assert_cabe_na_tela(tela: BattleScreen, tamanho: Vector2i, caso: String) -> void:
	await wait_frames(3)
	var area := Rect2(Vector2.ZERO, tamanho).grow_individual(-4.0, 0.0, -4.0, 0.0)
	var painel: Control = tela.get_node("Control/Painel")
	var ret := painel.get_global_rect()
	assert_true(area.encloses(ret), "%s: painel %s cabe em %s" % [caso, ret, tamanho])
	for botao: Button in _botoes_visiveis(tela):
		assert_true(
			area.encloses(botao.get_global_rect()), "%s: botão '%s' cabe" % [caso, botao.text]
		)
		assert_gte(botao.size.y, 44.0, "%s: botão '%s' tocável" % [caso, botao.text])


## Auditoria QA-026: no celular em pé (375x812) o painel tinha 526 px de largura
## e passava da tela. Agora painel, golpes, ações, escolhas e o aviso de falha ao
## salvar cabem na largura, com os botões altos o bastante para o dedo.
func test_no_celular_em_pe_o_painel_cabe_na_largura() -> void:
	var tamanho := Vector2i(375, 812)
	GameState.inventario_hotbar.adicionar("pocao_cura", 1)
	GameState.inventario_hotbar.adicionar("poke_bola", 1)
	var tela := _tela_na_janela(tamanho)
	GameState.equipe_cubelins = [
		_pokemon_de_golpes_longos("geodude", 20), CreatureInstance.new("charmander", 12)
	]
	tela._abrir(_criatura_selvagem("budew"))
	await _assert_cabe_na_tela(tela, tamanho, "selvagem")

	tela._mostrar_troca(false)
	await _assert_cabe_na_tela(tela, tamanho, "escolha de troca")
	tela._esconder_escolhas()

	tela._abrir_arena("coracao_dourado")
	await _assert_cabe_na_tela(tela, tamanho, "guardião")

	tela._salvamento_pendente = true
	tela._batalha.resultado = BattleService.Resultado.VITORIA
	tela._atualizar()
	await _assert_cabe_na_tela(tela, tamanho, "falha ao salvar")


## QA-026: no desktop nada muda — painel com as medidas da cena, textos sem
## quebra de linha e as ações numa fileira só. Vale também para a tela que
## começa estreita e depois alarga.
func test_no_desktop_o_painel_fica_como_antes() -> void:
	for tamanho: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(375, 812)]:
		var tela := _tela_na_janela(tamanho)
		await wait_frames(3)
		if tamanho.x < 1280:
			(tela.get_viewport() as SubViewport).size = Vector2i(1280, 720)
			await wait_frames(3)
		var painel: Control = tela.get_node("Control/Painel")
		assert_eq(
			[painel.offset_left, painel.offset_top, painel.offset_right, painel.offset_bottom],
			[-220.0, -440.0, 220.0, -8.0],
			"%s: medidas da cena" % tamanho
		)
		assert_eq(tela._label_selvagem.autowrap_mode, TextServer.AUTOWRAP_OFF)
		assert_eq(tela._botoes_ataque[0].autowrap_mode, TextServer.AUTOWRAP_OFF)
		assert_eq(tela._botao_trocar.position.y, tela._botao_fugir.position.y, "uma fileira")


func test_ataque_super_efetivo_registra_no_log() -> void:
	## Planta vence Água: Absorb do Budew contra um Buizel.
	var tela := _tela("budew", 20, "buizel", ["absorb"])

	tela._ao_atacar(0)

	assert_eq(tela._batalha.ultimo_multiplicador, 2.0)
	assert_string_contains(tela._log.text, "É super efetivo!")


func test_captura_registra_linha_no_log() -> void:
	var tela := _tela("geodude", 20, "budew")
	GameState.inventario_hotbar.adicionar("poke_bola", 1)

	tela._usar_bola_com_sorteio("poke_bola", 0.0)

	assert_string_contains(tela._log.text, "Budew foi capturado!")


func test_arena_monta_as_duas_criaturas_frente_a_frente() -> void:
	var tela := _tela("geodude", 20, "budew")
	var jogador := tela._arena_3d.corpo_do_lado(Arena3D.Lado.JOGADOR)
	var oponente := tela._arena_3d.corpo_do_lado(Arena3D.Lado.OPONENTE)
	assert_not_null(jogador)
	assert_not_null(oponente)
	assert_lt(jogador.position.x, oponente.position.x)


func test_animacoes_headless_nao_travam_nem_deixam_residuo() -> void:
	var tela := _tela("geodude", 20, "budew")
	var arena := tela._arena_3d
	arena.investida(Arena3D.Lado.JOGADOR)
	arena.piscar_dano(Arena3D.Lado.OPONENTE)
	arena.animar_captura(true)
	assert_false(arena.corpo_do_lado(Arena3D.Lado.OPONENTE).visible)

	arena.animar_captura(false)
	assert_true(arena.corpo_do_lado(Arena3D.Lado.OPONENTE).visible)


func test_animacoes_ligadas_terminam_na_posicao_original() -> void:
	var tela := _tela("geodude", 20, "budew")
	var arena := tela._arena_3d
	arena.animacoes_ligadas = true
	var corpo := arena.corpo_do_lado(Arena3D.Lado.JOGADOR)
	var x_base := corpo.position.x

	arena.investida(Arena3D.Lado.JOGADOR)
	arena.piscar_dano(Arena3D.Lado.JOGADOR)
	await wait_seconds(0.9)

	assert_almost_eq(corpo.position.x, x_base, 0.001)


func test_evolucao_troca_a_forma_na_arena() -> void:
	## Bulbasaur nv15 sobe pro 16 e evolui pra Ivysaur.
	var tela := _tela("bulbasaur", 15, "rookidee")
	var antes := tela._arena_3d.corpo_do_lado(Arena3D.Lado.JOGADOR)
	var inst := tela._batalha.jogador_ativo()

	inst.ganhar_xp(inst.xp_para_proximo_nivel())
	assert_eq(inst.especie_id, "ivysaur", "pré-condição: evoluiu")
	tela._atualizar()

	assert_ne(tela._arena_3d.corpo_do_lado(Arena3D.Lado.JOGADOR), antes)
