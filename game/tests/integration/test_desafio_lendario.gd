extends GutTest
## Desafio Lendário de ponta a ponta (docs/15-LENDARIOS.md): conquista ao
## vencer (sinal treinador_vencido, como a BattleScreen emite), contagem quando
## entra em campo (inclusive por troca), esgotado fica fora da batalha com aviso,
## a equipe do jogador não muda e o Criativo não conquista nem conta. As
## batalhas usam o BattleService e o ArenaRegistry de verdade; o último teste
## passa pela BattleScreen inteira.

const BattleScreenScene := preload("res://ui/battle_screen/battle_screen.tscn")
const ARENA_COMUM: String = "treinador_tico"

var _batalha: BattleService
var _log: Array[String] = []


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo(Campanha.FACIL)
	GameState.mudar_estado(GameState.State.PLAYING)
	_log.clear()


func after_each() -> void:
	GameState.telas_abertas.clear()
	GameState.reiniciar_para_novo_jogo()


func _lendario_facil() -> Dictionary:
	return Lendarios.do_mundo("normal", Campanha.FACIL)[0]


func _conquistar(especie: String) -> CreatureInstance:
	var campanha := GameState.campanha
	campanha.ginasios_vencidos.append(String(Lendarios.entrada(especie)["mundo"]))
	return DesafioLendario.conquistar_pela_vitoria(Lendarios.id_da_arena(especie))


## O que a BattleScreen faz ao abrir um desafio e a cada atualização.
func _batalhar(arena_id: String) -> void:
	var arena := ArenaRegistry.get_arena(arena_id)
	_batalha = BattleService.new(GameState.equipe_cubelins, arena.construir_equipe())
	_batalha.de_treinador = true
	_atualizar()


func _atualizar() -> void:
	_log.append_array(DesafioLendario.vigiar_batalha(_batalha))


func _usos(especie: String) -> int:
	return int(GameState.campanha.lendarios[especie]["utilizacoes"])


func test_vencer_o_desafio_conquista_o_lendario() -> void:
	var item := _lendario_facil()
	var especie := String(item["especie"])
	GameState.equipe_cubelins = [CreatureInstance.new("eevee", 50)]
	GameState.campanha.ginasios_vencidos.append("normal")
	_batalhar(Lendarios.id_da_arena(especie))
	assert_eq(_batalha.equipe_oponente.size(), 1, "só o lendário")
	var oponente := _batalha.oponente_ativo()
	assert_eq(oponente.especie_id, especie)
	assert_eq(oponente.nivel, Lendarios.nivel_do_desafio(GameState.campanha, especie))
	EventBus.treinador_vencido.emit(Lendarios.id_da_arena(especie))
	assert_eq(GameState.equipe_cubelins.size(), 2, "lendário foi para a equipe")
	assert_eq(GameState.equipe_cubelins[1].especie_id, especie)
	assert_true(GameState.especies_capturadas.has(especie), "registrado na Pokédex")
	assert_true(GameState.campanha.lendarios.has(especie))
	assert_eq(int(GameState.campanha.lendarios[especie]["restantes"]), 3)
	assert_string_contains(DetalhePokedex.texto_estado(especie), "conquistável no mundo Normal")
	assert_string_contains(DetalhePokedex.texto_estado(especie), "3/3 batalhas restantes")
	EventBus.treinador_vencido.emit(Lendarios.id_da_arena(especie))
	assert_eq(GameState.equipe_cubelins.size(), 2, "não conquista duas vezes")


func test_desafio_bloqueado_nao_conquista() -> void:
	var especie := String(_lendario_facil()["especie"])
	assert_null(DesafioLendario.conquistar_pela_vitoria(Lendarios.id_da_arena(especie)))
	assert_false(GameState.campanha.lendarios.has(especie), "líder ainda não vencido")


func test_conta_tres_batalhas_e_depois_fica_fora_de_campo() -> void:
	var especie := String(_lendario_facil()["especie"])
	var lendario := _conquistar(especie)
	var eevee := CreatureInstance.new("eevee", 30)
	GameState.equipe_cubelins = [lendario, eevee]
	for i in range(3):
		_batalhar(ARENA_COMUM)
		_atualizar()  ## a tela atualiza todo quadro: conta uma vez só
		assert_eq(_usos(especie), i + 1)
		assert_string_contains(_log.back(), "batalha de lendário %d/3" % (i + 1))
	_batalhar(ARENA_COMUM)
	assert_eq(_usos(especie), 3, "não passa de 3")
	assert_eq(_batalha.jogador_ativo(), eevee, "esgotado não entra em campo")
	assert_false(_batalha.equipe.has(lendario), "nem pela troca")
	assert_false(_batalha.trocar_ativo(1), "não há outro para trocar")
	assert_string_contains(_log.back(), "não entra mais em campo")
	assert_eq(GameState.equipe_cubelins, [lendario, eevee], "a equipe do jogador não muda")


func test_troca_conta_quando_entra_em_campo() -> void:
	var especie := String(_lendario_facil()["especie"])
	var lendario := _conquistar(especie)
	GameState.equipe_cubelins = [CreatureInstance.new("eevee", 60), lendario]
	_batalhar(ARENA_COMUM)
	assert_eq(_usos(especie), 0, "no banco não gasta")
	assert_true(_batalha.trocar_ativo(1))
	_atualizar()
	assert_eq(_usos(especie), 1, "entrou em campo pela troca")


func test_tirar_e_colocar_na_equipe_nao_zera() -> void:
	var especie := String(_lendario_facil()["especie"])
	var lendario := _conquistar(especie)
	GameState.equipe_cubelins = [lendario]
	_batalhar(ARENA_COMUM)
	GameState.equipe_cubelins.erase(lendario)
	GameState.deposito_cubelins.append(lendario)
	GameState.deposito_cubelins.erase(lendario)
	GameState.equipe_cubelins.append(lendario)
	assert_eq(_usos(especie), 1)


func test_equipe_so_com_esgotado_nao_pode_batalhar() -> void:
	var especie := String(_lendario_facil()["especie"])
	var lendario := _conquistar(especie)
	GameState.equipe_cubelins = [lendario]
	assert_true(GameState.tem_cubelin_disponivel())
	for i in range(3):
		Lendarios.registrar_uso(GameState.campanha.lendarios, especie)
	assert_false(GameState.tem_cubelin_disponivel(), "esgotado não conta como apto")


func test_criativo_nao_conquista_nem_conta() -> void:
	var especie := String(_lendario_facil()["especie"])
	var lendario := _conquistar(especie)
	GameState.modo = GameState.MODO_CRIATIVO
	assert_null(_conquistar(String(Lendarios.do_mundo("rock", Campanha.FACIL)[0]["especie"])))
	GameState.equipe_cubelins = [lendario]
	_batalhar(ARENA_COMUM)
	assert_eq(_usos(especie), 0, "no Criativo o limite não se aplica")
	GameState.modo = GameState.MODO_AVENTURA


func test_battle_screen_conta_e_conquista() -> void:
	var tela := BattleScreenScene.instantiate() as BattleScreen
	add_child_autofree(tela)
	var item := _lendario_facil()
	var especie := String(item["especie"])
	GameState.equipe_cubelins = [CreatureInstance.new("eevee", 50)]
	GameState.campanha.ginasios_vencidos.append("normal")
	EventBus.arena_challenge_started.emit(Lendarios.id_da_arena(especie))
	assert_eq(tela._batalha.oponente_ativo().especie_id, especie)
	tela._batalha.resultado = BattleService.Resultado.VITORIA
	tela._tratar_vitoria_de_arena()
	assert_true(GameState.campanha.lendarios.has(especie), "conquistado pela tela")
	tela._encerrar()
	EventBus.arena_challenge_started.emit(ARENA_COMUM)
	tela._atualizar()
	assert_eq(_usos(especie), 0, "lendário no banco")
	GameState.equipe_cubelins.reverse()
	tela._encerrar()
	EventBus.arena_challenge_started.emit(ARENA_COMUM)
	tela._atualizar()
	assert_eq(_usos(especie), 1, "entrou em campo na tela")
	assert_string_contains("\n".join(tela._linhas_log), "batalha de lendário 1/3")
	tela._encerrar()
