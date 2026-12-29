extends GutTest
## Consolidação 2, B-001/B-002: a barra de vida da tela de batalha acompanha a
## vida do lado certo depois do rápido e do super (sem animação, na hora; com
## animação, depois do impacto). BattleScreen de verdade.

const BattleScreenScene := preload("res://ui/battle_screen/battle_screen.tscn")
const CreatureScene := preload("res://entities/creatures/creature.tscn")

var _tela: BattleScreen


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo(Campanha.FACIL)
	GameState.mudar_estado(GameState.State.PLAYING)
	var pikachu := CreatureInstance.new("pikachu", 30)
	pikachu.golpe_rapido = "thunder_shock"
	pikachu.golpe_super = "thunderbolt"
	GameState.equipe_cubelins = [pikachu]
	_tela = BattleScreenScene.instantiate() as BattleScreen
	add_child_autofree(_tela)
	var gerador := RandomNumberGenerator.new()
	gerador.seed = 9
	_tela.gerador = gerador


func after_each() -> void:
	GameState.telas_abertas.clear()
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)


func _abrir(especie: String) -> void:
	var criatura := CreatureScene.instantiate() as Creature
	add_child_autofree(criatura)
	criatura.configurar(CreatureRegistry.get_creature(especie))
	criatura.nivel = 30
	_tela._abrir(criatura)


func _conferir_barras(rotulo: String) -> void:
	var b := _tela._batalha
	assert_eq(int(_tela._barra_selvagem.value), b.oponente_ativo().vida_atual, rotulo + " oponente")
	assert_eq(int(_tela._barra_jogador.value), b.jogador_ativo().vida_atual, rotulo + " jogador")
	assert_eq(
		_tela._label_vida_jogador.text,
		"PS %d/%d" % [b.jogador_ativo().vida_atual, b.jogador_ativo().vida_maxima_efetiva()]
	)


func test_rapido_e_super_atualizam_a_barra_do_lado_certo() -> void:
	_abrir("snorlax")
	var oponente := _tela._batalha.oponente_ativo()
	var vida := oponente.vida_atual
	_tela._ao_atacar(0)
	assert_lt(oponente.vida_atual, vida, "rápido tirou vida do oponente")
	_conferir_barras("rápido")
	_tela._batalha.somar_energia(_tela._batalha.jogador_ativo(), BattleService.ENERGIA_MAXIMA)
	vida = oponente.vida_atual
	_tela._ao_atacar(1)
	assert_true(_tela._linhas_log.has("Pikachu usou Thunderbolt!"))
	assert_lt(oponente.vida_atual, vida, "super tirou vida do oponente")
	_conferir_barras("super")


func test_com_animacao_a_barra_chega_na_vida_depois_do_impacto() -> void:
	_tela._arena_3d.animacoes_ligadas = true
	_abrir("snorlax")
	_tela._ao_atacar(0)
	await wait_seconds(_tela._arena_3d.tempo_ate_livre() + 1.0)
	_conferir_barras("com animação")
