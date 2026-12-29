extends GutTest
## Auditoria QA-015: o botão Poção só usava a Poção de Cura; a Poção Maior
## (prêmio do Rafael) não dava para usar em batalha. Agora ele abre a escolha
## entre as poções da mochila, como o da Poké Bola, e cada uma cura o seu valor
## (ItemDef.cura_pontos). Mesmo padrão de test_battle_screen.gd.

const BattleScreenScene := preload("res://ui/battle_screen/battle_screen.tscn")
const CreatureScene := preload("res://entities/creatures/creature.tscn")


func before_each() -> void:
	var geodude := CreatureInstance.new("geodude", 20)
	geodude.ataques_conhecidos.assign(["tackle"])
	geodude.pp = {"tackle": AttackRegistry.get_ataque("tackle").pp}
	GameState.equipe_cubelins = [geodude]
	GameState.deposito_cubelins = []
	GameState.inventario_hotbar = InventoryModel.new(8)
	GameState.inventario_mochila = InventoryModel.new(24)


func after_each() -> void:
	GameState.equipe_cubelins = []
	GameState.mudar_estado(GameState.State.PLAYING)


func _tela() -> BattleScreen:
	var tela := BattleScreenScene.instantiate() as BattleScreen
	add_child_autofree(tela)
	var gerador := RandomNumberGenerator.new()
	gerador.seed = 7
	tela.gerador = gerador
	var criatura := CreatureScene.instantiate() as Creature
	add_child_autofree(criatura)
	criatura.configurar(CreatureRegistry.get_creature("rookidee"))  # passivo, revide fraco
	tela._abrir(criatura)
	return tela


func _textos_da_escolha(tela: BattleScreen) -> Array[String]:
	var textos: Array[String] = []
	for botao: Button in tela._painel_escolha.get_children():
		textos.append(botao.text)
	return textos


func test_pocao_lista_as_pocoes_da_mochila_e_usa_a_escolhida() -> void:
	GameState.inventario_hotbar.adicionar("pocao_cura", 2)
	GameState.inventario_mochila.adicionar("pocao_maior", 1)
	var tela := _tela()
	tela._batalha.jogador_ativo().vida_atual = 1

	tela._ao_usar_pocao()

	assert_eq(
		_textos_da_escolha(tela),
		["Poção de Cura (2)", "Poção Maior (1)", "Voltar"] as Array[String]
	)
	(tela._painel_escolha.get_child(1) as Button).pressed.emit()
	assert_eq(GameState.inventario_mochila.contar("pocao_maior"), 0)
	assert_eq(GameState.inventario_hotbar.contar("pocao_cura"), 2, "a outra não é tocada")
	assert_has(tela._linhas_log, "Geodude recuperou 40 de vida.")
	assert_false(tela._painel_escolha.visible)


func test_voltar_da_escolha_de_pocao_nao_gasta_nada() -> void:
	GameState.inventario_mochila.adicionar("pocao_maior", 1)
	var tela := _tela()
	var ativo := tela._batalha.jogador_ativo()
	ativo.vida_atual = 1

	tela._ao_usar_pocao()
	(tela._painel_escolha.get_node("BotaoVoltar") as Button).pressed.emit()

	assert_eq(GameState.inventario_mochila.contar("pocao_maior"), 1)
	assert_eq(ativo.vida_atual, 1, "o turno não passou")


func test_botao_pocao_vale_para_qualquer_pocao_e_desliga_sem_nenhuma() -> void:
	var tela := _tela()
	tela._atualizar()
	assert_true(tela._botao_pocao.disabled, "sem poção")

	GameState.inventario_mochila.adicionar("pocao_maior", 1)
	tela._atualizar()
	assert_false(tela._botao_pocao.disabled, "só com a Poção Maior")


## W5/ADR-060: remédios do Cobblemon (UsoItem) entram no mesmo menu de itens.
func test_antidoto_cura_veneno_na_batalha_e_sem_efeito_nao_gasta() -> void:
	GameState.inventario_mochila.adicionar("antidoto", 2)
	var tela := _tela()
	assert_true(tela._pocoes_disponiveis().has("antidoto"))
	tela._usar_pocao("antidoto")
	assert_eq(GameState.inventario_mochila.contar("antidoto"), 2, "sem veneno: não gasta")
	tela._batalha.jogador_ativo().status = "envenenado"
	tela._usar_pocao("antidoto")
	assert_eq(GameState.inventario_mochila.contar("antidoto"), 1)
	assert_ne(tela._batalha.jogador_ativo().status, "envenenado")
