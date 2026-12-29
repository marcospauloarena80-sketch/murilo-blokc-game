extends GutTest
## Bug do integrador (Consolidação 2, Bloco H): para o mesmo save o HUD dizia
## "Insígnias 3/18" e a pausa "6/18". A pausa contava o tamanho bruto de
## GameState.insignias_conquistadas (que guarda também ids das arenas antigas,
## como "pedra" e "brasa"); o HUD e o Estojo contam as 18 ranhuras da campanha
## (ProgressoCampanha). A pausa passa a usar a mesma conta. Só exibição: o
## estado do save não muda.

const PauseScreenScene := preload("res://ui/pause_screen/pause_screen.tscn")

var _insignias_antes: Array[String] = []
var _campanha_antes: Campanha


func before_each() -> void:
	_insignias_antes = GameState.insignias_conquistadas.duplicate()
	_campanha_antes = GameState.campanha
	var campanha := Campanha.new()
	campanha.sequencia = Campanha.gerar_sequencia(7)
	GameState.campanha = campanha


func after_each() -> void:
	GameState.insignias_conquistadas = _insignias_antes
	GameState.campanha = _campanha_antes
	GameState.mudar_estado(GameState.State.PLAYING)


## Save montado: 3 ginásios vencidos na campanha, 2 deles com a insígnia
## "ginasio_<tipo>" e mais 4 ids de arenas antigas.
func _montar_save() -> void:
	var seq := GameState.campanha.sequencia
	GameState.campanha.ginasios_vencidos.assign([seq[0], seq[1], seq[2]])
	var ids: Array[String] = ["pedra", "brasa", "gota", "faisca"]
	ids.append(Insignias.PREFIXO_GINASIO + seq[0])
	ids.append(Insignias.PREFIXO_GINASIO + seq[1])
	GameState.insignias_conquistadas.assign(ids)


func _resumo(tela: PauseScreen) -> String:
	return (tela.find_child("Resumo", true, false) as Label).text


func test_pausa_conta_as_insignias_como_o_hud() -> void:
	_montar_save()
	var faixa := FaixaInsignias.new()
	add_child_autofree(faixa)
	var tela: PauseScreen = PauseScreenScene.instantiate()
	add_child_autofree(tela)
	tela._abrir()
	assert_eq(faixa.texto_contagem(), "Insígnias 3/18")
	assert_string_contains(_resumo(tela), "Insígnias 3/18")


func test_pausa_nao_muda_o_save() -> void:
	_montar_save()
	var antes := GameState.insignias_conquistadas.duplicate()
	var vencidos := GameState.campanha.ginasios_vencidos.duplicate()
	var tela: PauseScreen = PauseScreenScene.instantiate()
	add_child_autofree(tela)
	tela._abrir()
	assert_eq(GameState.insignias_conquistadas, antes)
	assert_eq(GameState.campanha.ginasios_vencidos, vencidos)


## H-002 (textos PT-BR): "Sair pro Menu" -> "Sair para o Menu".
func test_botao_sair_em_portugues_cuidado() -> void:
	var tela: PauseScreen = PauseScreenScene.instantiate()
	add_child_autofree(tela)
	var botao := tela.find_child("BotaoSair", true, false) as Button
	assert_eq(botao.text, "Sair para o Menu")


func test_pausa_sem_insignias() -> void:
	GameState.insignias_conquistadas.assign([])
	var tela: PauseScreen = PauseScreenScene.instantiate()
	add_child_autofree(tela)
	tela._abrir()
	assert_string_contains(_resumo(tela), "Insígnias 0/18")
