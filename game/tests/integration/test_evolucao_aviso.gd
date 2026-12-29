extends GutTest
## Evolução nunca é automática: o aviso pergunta "Evoluir" / "Ainda não".

var _aviso: EvolucaoAviso


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)
	_aviso = EvolucaoAviso.new()
	add_child_autofree(_aviso)


func after_each() -> void:
	GameState.telas_abertas.clear()
	GameState.mudar_estado(GameState.State.PLAYING)


func _pronto(nivel: int = 20) -> CreatureInstance:
	var charmander := CreatureInstance.new("charmander", nivel)
	charmander.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS
	GameState.equipe_cubelins = [charmander]
	return charmander


func test_oferta_abre_o_aviso_sem_evoluir() -> void:
	var charmander := _pronto()
	ContadorEvolucao.oferecer(charmander)
	assert_true(_aviso.aberto())
	assert_true(_aviso.visible)
	assert_string_contains(_aviso.texto_atual(), "pode evoluir")
	assert_eq(charmander.especie_id, "charmander")
	assert_true(GameState.telas_abertas.has(EvolucaoAviso.ID_TELA), "libera o mouse")


func test_evoluir_aceita_e_fecha() -> void:
	var charmander := _pronto()
	ContadorEvolucao.oferecer(charmander)
	(_aviso.find_child("BotaoEvoluir", true, false) as Button).pressed.emit()
	assert_eq(charmander.especie_id, "charmeleon")
	assert_false(_aviso.aberto())
	assert_false(GameState.telas_abertas.has(EvolucaoAviso.ID_TELA))


func test_ainda_nao_adia_sem_mudar_nada_e_pergunta_de_novo_depois() -> void:
	var charmander := _pronto()
	ContadorEvolucao.oferecer(charmander)
	(_aviso.find_child("BotaoDepois", true, false) as Button).pressed.emit()
	assert_eq(charmander.especie_id, "charmander")
	assert_false(_aviso.aberto())
	assert_eq(charmander.evolucao_pendente(), "charmeleon", "continua podendo evoluir")
	ContadorEvolucao.oferecer(charmander)  ## próximo gatilho (fim de batalha, doce...)
	assert_true(_aviso.aberto(), "o aviso volta")


func test_durante_a_batalha_espera_o_fim() -> void:
	var charmander := _pronto()
	GameState.abrir_tela("batalha")
	ContadorEvolucao.oferecer(charmander)
	assert_false(_aviso.aberto(), "não atravessa a batalha")
	assert_eq(_aviso.pendentes(), 1)
	GameState.fechar_tela("batalha")
	EventBus.battle_ended.emit()
	assert_true(_aviso.aberto())


func test_varios_entram_em_fila_e_sem_duplicar() -> void:
	var a := _pronto()
	var b := CreatureInstance.new("torchic", 20)
	b.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS
	ContadorEvolucao.oferecer(a)
	ContadorEvolucao.oferecer(a)  ## repetido não duplica
	ContadorEvolucao.oferecer(b)
	assert_eq(_aviso.pendentes(), 2)
	_aviso.aceitar_atual()
	assert_true(_aviso.aberto(), "mostra o próximo da fila")
	assert_string_contains(_aviso.texto_atual(), "Torchic")
	_aviso.adiar_atual()
	assert_false(_aviso.aberto())
	assert_eq(a.especie_id, "charmeleon")
	assert_eq(b.especie_id, "torchic")


func test_oferta_que_deixou_de_valer_e_descartada() -> void:
	var charmander := _pronto()
	GameState.abrir_tela("batalha")
	ContadorEvolucao.oferecer(charmander)
	charmander.bloquear_evolucao = true  ## jogador marcou "Impedir evolução"
	GameState.fechar_tela("batalha")
	EventBus.battle_ended.emit()
	assert_false(_aviso.aberto())
	assert_eq(_aviso.pendentes(), 0)
