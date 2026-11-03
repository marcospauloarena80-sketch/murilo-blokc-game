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
