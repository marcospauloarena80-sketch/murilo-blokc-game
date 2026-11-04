extends GutTest
## Auditoria QA-016 (04/nov/2026): a oferta do Comerciante mostrava os ids
## ("Troco 5 pedra por 1 ferrite"). Agora usa o nome do item no formato da
## mochila.

const DialogueScreenScene := preload("res://ui/dialogue_screen/dialogue_screen.tscn")
const NpcScene := preload("res://entities/npcs/npc.tscn")


func after_each() -> void:
	GameState.mudar_estado(GameState.State.PLAYING)


func test_oferta_de_troca_mostra_o_nome_dos_itens() -> void:
	var def := NpcDef.new()
	def.linhas_dialogo = []
	def.troca_pede_item = "pedra"
	def.troca_pede_quantidade = 5
	def.troca_oferece_item = "ferrite"
	def.troca_oferece_quantidade = 1
	var npc := NpcScene.instantiate() as Npc
	add_child_autofree(npc)
	npc.configurar(def)
	var tela := DialogueScreenScene.instantiate() as DialogueScreen
	add_child_autofree(tela)

	tela._abrir(npc)

	assert_eq(tela._label_texto.text, "Troco Pedra ×5 por Ferrite ×1.")
