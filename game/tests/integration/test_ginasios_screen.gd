extends GutTest
## Tela de Ginásios (ADR-041): lista a sequência, bloqueia o que não foi
## liberado e só abre batalha com Pokémon de pé; o aviso aparece na própria tela.

var _arena_pedida: String = ""


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo(Campanha.FACIL)
	GameState.mudar_estado(GameState.State.PLAYING)
	_arena_pedida = ""
	EventBus.arena_challenge_started.connect(_ao_desafiar)


func after_each() -> void:
	EventBus.arena_challenge_started.disconnect(_ao_desafiar)
	GameState.telas_abertas.clear()
	GameState.reiniciar_para_novo_jogo()


func _ao_desafiar(arena_id: String) -> void:
	_arena_pedida = arena_id


func _tela() -> GinasiosScreen:
	var tela := GinasiosScreen.new()
	add_child_autofree(tela)
	tela.abrir()
	return tela


func test_lista_os_18_ginasios_e_os_treinadores_do_normal() -> void:
	var tela := _tela()
	var linhas := tela._lista.get_child_count()
	assert_eq(linhas, 18 + CatalogoGinasios.intermediarios("normal").size())
	assert_string_contains(tela._titulo.text, "0/18")


func test_sem_pokemon_avisa_na_tela_e_nao_abre_batalha() -> void:
	var tela := _tela()
	tela.desafiar_arena("intermediario_theo")
	assert_eq(_arena_pedida, "")
	assert_true(tela.esta_aberta())
	assert_string_contains(tela._detalhe.text, "Lina")


func test_com_pokemon_desmaiado_pede_descanso() -> void:
	var membro := CreatureInstance.new("charmander", 5)
	membro.vida_atual = 0
	GameState.equipe_cubelins = [membro]
	var tela := _tela()
	tela.desafiar_arena("intermediario_theo")
	assert_eq(_arena_pedida, "")
	assert_string_contains(tela._detalhe.text, "descansar")


func test_com_pokemon_de_pe_abre_a_batalha_e_fecha_a_tela() -> void:
	GameState.equipe_cubelins = [CreatureInstance.new("charmander", 5)]
	var tela := _tela()
	tela.desafiar_arena("intermediario_theo")
	assert_eq(_arena_pedida, "intermediario_theo")
	assert_false(tela.esta_aberta())
