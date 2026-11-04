extends GutTest
## Auditoria QA-002 e QA-010 (04/nov/2026): o diálogo só andava com clique.
## Sem foco num botão o Enter não avançava nem fechava, a última página ficava
## vazia (só o nome e Fechar) e o Esc não fechava.

const DialogueScreenScene := preload("res://ui/dialogue_screen/dialogue_screen.tscn")
const NpcScene := preload("res://entities/npcs/npc.tscn")


func before_each() -> void:
	GameState.equipe_cubelins = [CreatureInstance.new("graveler", 20)]
	GameState.quest_atual_id = ""
	GameState.progresso_quest_atual = 0
	GameState.quests_concluidas = []


func after_each() -> void:
	GameState.equipe_cubelins = []
	GameState.quest_atual_id = ""
	GameState.progresso_quest_atual = 0
	GameState.quests_concluidas = []
	GameState.mudar_estado(GameState.State.PLAYING)


func _abrir(def: NpcDef) -> DialogueScreen:
	var npc := NpcScene.instantiate() as Npc
	add_child_autofree(npc)
	npc.configurar(def)
	var tela := DialogueScreenScene.instantiate() as DialogueScreen
	add_child_autofree(tela)
	tela._abrir(npc)
	return tela


func _def(linhas: Array[String]) -> NpcDef:
	var def := NpcDef.new()
	def.nome = "Lia"
	def.linhas_dialogo = linhas
	return def


func test_enter_avanca_e_a_ultima_fala_fica_com_o_fechar_focado() -> void:
	var tela := _abrir(_def(["Olá!", "Boa sorte."]))
	assert_true(tela._botao_avancar.has_focus(), "Enter avança a 1ª fala")

	tela._ao_avancar()
	tela._ao_avancar()

	assert_eq(tela._label_texto.text, "Boa sorte.", "fim sem página vazia")
	assert_true(tela._botao_fechar.visible)
	assert_true(tela._botao_fechar.has_focus(), "Enter fecha")


func test_na_confirmacao_de_substituir_o_foco_vai_para_cancelar() -> void:
	var def := _def(["Preciso de ajuda"])
	def.oferece_quest_id = "quest_r4_capturador"
	GameState.iniciar_quest("quest_01_boas_vindas")
	GameState.progresso_quest_atual = 1
	var tela := _abrir(def)
	tela._ao_avancar()
	assert_true(tela._botao_aceitar.has_focus(), "oferta: Enter aceita")

	tela._ao_aceitar_quest()

	assert_eq(tela._botao_recusar.text, "Cancelar", "pré-condição: confirmando")
	assert_true(tela._botao_recusar.has_focus(), "Enter repetido não descarta a missão atual")


func test_esc_fecha_o_dialogo() -> void:
	var tela := _abrir(_def(["Olá!", "Boa sorte."]))
	var esc := InputEventAction.new()
	esc.action = "pausar"
	esc.pressed = true

	tela._unhandled_input(esc)

	assert_false(tela.visible)
	assert_false(GameState.telas_abertas.has("dialogo"))
