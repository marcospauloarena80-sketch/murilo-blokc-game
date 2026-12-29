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
		inst.golpe_rapido = golpes[0]  ## botão 0 = ataque rápido (estilo GO)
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
func _assert_cabe_na_tela(
	tela: BattleScreen, tamanho: Vector2i, caso: String, altura_botao: float = 44.0
) -> void:
	await wait_frames(3)
	var area := Rect2(Vector2.ZERO, tamanho).grow_individual(-4.0, 0.0, -4.0, 0.0)
	var painel: Control = tela.get_node("Control/Painel")
	var ret := painel.get_global_rect()
	assert_true(area.encloses(ret), "%s: painel %s cabe em %s" % [caso, ret, tamanho])
	for botao: Button in _botoes_visiveis(tela):
		assert_true(
			area.encloses(botao.get_global_rect()), "%s: botão '%s' cabe" % [caso, botao.text]
		)
		assert_gte(botao.size.y, altura_botao, "%s: botão '%s' tocável" % [caso, botao.text])


## Todos os estados do painel numa tela do tamanho dado: batalha selvagem,
## escolha de troca (equipe de 6), submenu de poções, Fechar depois da fuga,
## Guardião e falha ao salvar — com os golpes de nome mais comprido.
func _assert_estados_cabem(tamanho: Vector2i, altura_botao: float) -> BattleScreen:
	GameState.inventario_hotbar = InventoryModel.new(8)
	GameState.inventario_mochila = InventoryModel.new(24)
	GameState.inventario_hotbar.adicionar("pocao_cura", 1)
	GameState.inventario_mochila.adicionar("pocao_maior", 1)
	GameState.inventario_hotbar.adicionar("poke_bola", 1)
	var tela := _tela_na_janela(tamanho)
	GameState.equipe_cubelins = [_pokemon_de_golpes_longos("geodude", 20)]
	for especie: String in ["charmander", "bulbasaur", "buizel", "rookidee", "budew"]:
		GameState.equipe_cubelins.append(CreatureInstance.new(especie, 12))
	tela._abrir(_criatura_selvagem("budew"))
	await _assert_cabe_na_tela(tela, tamanho, "%s selvagem" % tamanho, altura_botao)

	tela._mostrar_troca(false)
	await _assert_cabe_na_tela(tela, tamanho, "%s escolha de troca" % tamanho, altura_botao)
	tela._esconder_escolhas()

	tela._ao_usar_pocao()
	await _assert_cabe_na_tela(tela, tamanho, "%s poções" % tamanho, altura_botao)
	tela._esconder_escolhas()

	tela._fugir_com_sorteio(0.0)
	assert_true(tela._botao_fechar.is_visible_in_tree(), "%s: Fechar no fim" % tamanho)
	await _assert_cabe_na_tela(tela, tamanho, "%s Fechar" % tamanho, altura_botao)

	tela._abrir_arena("coracao_dourado")
	await _assert_cabe_na_tela(tela, tamanho, "%s guardião" % tamanho, altura_botao)

	tela._salvamento_pendente = true
	tela._batalha.resultado = BattleService.Resultado.VITORIA
	tela._atualizar()
	await _assert_cabe_na_tela(tela, tamanho, "%s falha ao salvar" % tamanho, altura_botao)
	return tela


## Auditoria QA-026: no celular em pé (375x812) o painel tinha 526 px de largura
## e passava da tela. Agora painel, golpes, ações, escolhas e o aviso de falha ao
## salvar cabem na largura, com os botões altos o bastante para o dedo.
func test_no_celular_em_pe_o_painel_cabe_na_largura() -> void:
	await _assert_estados_cabem(Vector2i(375, 812), 44.0)


## Auditoria QA-032: no celular deitado (812x375) o painel tinha 468 px de altura
## e passava da tela. Agora o painel inteiro cabe nos celulares deitados, em
## todos os estados, com botões de 44 px (40 px na tela de 320 px de altura).
## Tela cheia (BATALHA-UI): a arena 3D ocupa a tela toda, atrás da HUD.
func test_no_celular_deitado_o_painel_cabe_na_tela() -> void:
	for tamanho: Vector2i in [
		Vector2i(812, 375), Vector2i(844, 390), Vector2i(667, 375), Vector2i(568, 320)
	]:
		var tela := await _assert_estados_cabem(tamanho, 44.0 if tamanho.y >= 375 else 40.0)
		var arena: Control = tela.get_node("Control/ArenaContainer")
		assert_eq(arena.get_global_rect(), Rect2(Vector2.ZERO, tamanho), "%s: tela cheia" % tamanho)

	## Celular que gira de em pé para deitado no meio da batalha.
	var tela := _tela_na_janela(Vector2i(375, 812))
	await wait_frames(3)
	(tela.get_viewport() as SubViewport).size = Vector2i(812, 375)
	await _assert_cabe_na_tela(tela, Vector2i(812, 375), "girou para deitado")


## Tela larga (desktop e tablet): painel centrado embaixo, no máximo
## 2 x MEIA_LARGURA_MAX_PAINEL, textos sem quebra de linha e as ações numa
## fileira só. Vale também para a tela que começa estreita e depois alarga.
func test_na_tela_larga_o_painel_fica_embaixo_numa_fileira() -> void:
	for tamanho: Vector2i in [
		Vector2i(1280, 720),
		Vector2i(1920, 1080),
		Vector2i(1024, 768),
		Vector2i(768, 1024),
		Vector2i(375, 812),
	]:
		var tela := _tela_na_janela(tamanho)
		await wait_frames(3)
		var final := tamanho
		if tamanho == Vector2i(375, 812):  ## celular em pé que alarga
			final = Vector2i(1280, 720)
			(tela.get_viewport() as SubViewport).size = final
			await wait_frames(3)
		var painel: Control = tela.get_node("Control/Painel")
		var ret := painel.get_global_rect()
		assert_almost_eq(ret.get_center().x, final.x / 2.0, 1.0, "%s: centrado" % tamanho)
		assert_lte(ret.size.x, BattleScreen.MEIA_LARGURA_MAX_PAINEL * 2.0 + 0.5)
		assert_almost_eq(ret.end.y, final.y - BattleScreen.MARGEM_TELA_LARGA, 1.0, "embaixo")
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
	## Bulbasaur nv15 sobe pro 16; o jogador aceita e vira Ivysaur.
	var tela := _tela("bulbasaur", 15, "rookidee")
	var antes := tela._arena_3d.corpo_do_lado(Arena3D.Lado.JOGADOR)
	var inst := tela._batalha.jogador_ativo()
	inst.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060

	inst.ganhar_xp(inst.xp_para_proximo_nivel())
	assert_eq(inst.especie_id, "bulbasaur", "pré-condição: só fica pendente")
	assert_true(ContadorEvolucao.aceitar(inst, "ivysaur"), "jogador aceitou")
	tela._atualizar()

	assert_ne(tela._arena_3d.corpo_do_lado(Arena3D.Lado.JOGADOR), antes)


## Playtest 08/nov: a fileira "Lançar!/Curva/Fruta" ficava por cima dos botões
## da batalha. Enquanto mira, o painel de comandos some; ao fechar, volta.
func test_mira_de_captura_esconde_o_painel_de_comandos() -> void:
	var tela := _tela("charmander", 10, "pidgey")
	tela._arena_3d.animacoes_ligadas = true
	GameState.inventario_hotbar.adicionar("poke_bola", 1)
	tela._lancar_bola("poke_bola")
	assert_false(tela._painel.visible, "painel escondido durante a mira")
	tela._fechar_mira()
	assert_true(tela._painel.visible, "painel volta")
