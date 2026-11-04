extends GutTest
## ADR-047: Fácil sempre liberado; Médio depois de concluir a jornada no Fácil;
## Difícil depois de concluir no Médio. O registro fica num arquivo à parte do
## slot da Aventura (sobrevive ao Novo Jogo).

var _caminho_teste: String = PastaUsuario.caminho("dificuldades_teste.json")


func before_each() -> void:
	DesbloqueioDificuldade.caminho = _caminho_teste
	_apagar()


func after_each() -> void:
	_apagar()
	DesbloqueioDificuldade.caminho = DesbloqueioDificuldade.CAMINHO_PADRAO


func _apagar() -> void:
	if FileAccess.file_exists(_caminho_teste):
		DirAccess.remove_absolute(_caminho_teste)


func _campanha(dificuldade: String, concluida: bool) -> Dictionary:
	var campanha := Campanha.new()
	campanha.iniciar(dificuldade, 7)
	if concluida:
		campanha.ginasios_vencidos = campanha.sequencia.duplicate()
	return {"campanha": campanha.serializar()}


func test_no_inicio_so_o_facil_esta_liberado() -> void:
	var nenhuma: Array[String] = []
	assert_eq(DesbloqueioDificuldade.concluidas(), nenhuma)
	assert_true(DesbloqueioDificuldade.liberada(Campanha.FACIL, nenhuma))
	assert_false(DesbloqueioDificuldade.liberada(Campanha.MEDIA, nenhuma))
	assert_false(DesbloqueioDificuldade.liberada(Campanha.DIFICIL, nenhuma))


func test_cada_nivel_exige_o_anterior_concluido() -> void:
	var so_facil: Array[String] = [Campanha.FACIL]
	assert_true(DesbloqueioDificuldade.liberada(Campanha.MEDIA, so_facil))
	assert_false(DesbloqueioDificuldade.liberada(Campanha.DIFICIL, so_facil))
	var so_media: Array[String] = [Campanha.MEDIA]
	assert_true(DesbloqueioDificuldade.liberada(Campanha.DIFICIL, so_media))
	assert_false(DesbloqueioDificuldade.liberada("xyz", so_media))


func test_registro_persiste_no_arquivo_sem_repetir() -> void:
	assert_true(DesbloqueioDificuldade.registrar(Campanha.FACIL))
	assert_false(DesbloqueioDificuldade.registrar(Campanha.FACIL), "já registrada")
	assert_false(DesbloqueioDificuldade.registrar("xyz"), "dificuldade desconhecida")
	var esperado: Array[String] = [Campanha.FACIL]
	assert_eq(DesbloqueioDificuldade.concluidas(), esperado)


func test_save_com_jornada_concluida_registra_a_dificuldade() -> void:
	DesbloqueioDificuldade.registrar_do_save(_campanha(Campanha.FACIL, false))
	assert_eq(DesbloqueioDificuldade.concluidas().size(), 0, "jornada pela metade")
	DesbloqueioDificuldade.registrar_do_save({})
	assert_eq(DesbloqueioDificuldade.concluidas().size(), 0, "sem save")
	DesbloqueioDificuldade.registrar_do_save(_campanha(Campanha.FACIL, true))
	var esperado: Array[String] = [Campanha.FACIL]
	assert_eq(DesbloqueioDificuldade.concluidas(), esperado)


func test_arquivo_corrompido_nao_libera_nada() -> void:
	FileAccess.open(_caminho_teste, FileAccess.WRITE).store_string("{lixo")
	assert_eq(DesbloqueioDificuldade.concluidas().size(), 0)
