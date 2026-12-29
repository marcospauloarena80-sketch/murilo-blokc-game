extends GutTest
## C-004/C-005 (Consolidação 2, K-15): o cache de user://pacotes/ só vale se tamanho e sha256
## baterem com o pacotes.json do build; pacote velho (mesmo tamanho, conteúdo diferente) é
## rejeitado; download com hash errado não é gravado; falha tem novas tentativas com espera;
## pré-carga pede as gerações das espécies da zona, na frente da fila.

const DIR: String = "user://_teste_c004/"
const RES_TESTE: String = "res://_teste_c004/ola.txt"

var _nos: PacotesModelos


func before_each() -> void:
	_limpar()
	DirAccess.make_dir_recursive_absolute(DIR)
	_nos = PacotesModelos.new()
	_nos.dir_cache = DIR
	_nos.espera_base = 0.02
	add_child_autofree(_nos)


func after_all() -> void:
	_limpar()


func test_le_manifesto_do_build() -> void:
	var m := PacotesModelos.ler_manifesto(
		'{"versao": 1, "pacotes": {"pokemon_g1.pck": {"sha256": "ab", "tamanho": 3}}}'
	)
	assert_eq(int(m["pokemon_g1.pck"]["tamanho"]), 3)
	assert_eq(PacotesModelos.ler_manifesto("[1, 2]"), {})
	assert_eq(PacotesModelos.ler_manifesto(""), {})


func test_cache_so_vale_com_tamanho_e_hash_iguais() -> void:
	var novo := "conteudo novo".to_utf8_buffer()
	var velho := "conteudo velh".to_utf8_buffer()  ## mesmo tamanho (o caso do Chrome do dono)
	assert_eq(novo.size(), velho.size())
	var esperado := _esperado(novo)
	var arq := DIR + "pokemon_g3.pck"
	_gravar(arq, novo)
	assert_true(PacotesModelos.arquivo_confere(arq, esperado), "cache atual vale")
	_gravar(arq, velho)
	assert_false(PacotesModelos.arquivo_confere(arq, esperado), "pacote velho rejeitado")
	assert_false(PacotesModelos.arquivo_confere(arq, {}), "sem manifesto não reaproveita")
	assert_false(PacotesModelos.arquivo_confere(DIR + "nao_existe.pck", esperado))
	assert_true(PacotesModelos.bytes_conferem(novo, esperado))
	assert_false(PacotesModelos.bytes_conferem(velho, esperado))


func test_cache_que_confere_monta_sem_baixar() -> void:
	var pck := _pck_de_teste()
	_gravar(DIR + "pokemon_g6.pck", pck)
	_nos.definir_manifesto({"pokemon_g6.pck": _esperado(pck)})
	_nos._fila.append(6)
	_nos._proximo()
	assert_true(_nos.carregado(6), "montou do cache")
	assert_eq(_nos._baixando, 0, "não baixou")
	assert_true(FileAccess.file_exists(RES_TESTE), "conteúdo do pacote em res://")


func test_cache_velho_nao_monta_e_vai_baixar() -> void:
	var pck := _pck_de_teste()
	var velho := pck.duplicate()
	velho[velho.size() - 1] = velho[velho.size() - 1] ^ 0xFF
	_gravar(DIR + "pokemon_g5.pck", velho)
	_nos.definir_manifesto({"pokemon_g5.pck": _esperado(pck)})
	_nos._fila.append(5)
	_nos._proximo()
	assert_false(_nos.carregado(5), "pacote velho não é montado")
	## Fora do Web a URL é relativa e o request falha na hora: conta como tentativa.
	assert_eq(_nos.tentativas(5), 1)


func test_download_com_hash_errado_e_rejeitado_e_tenta_de_novo() -> void:
	var pck := _pck_de_teste()
	_nos.definir_manifesto({"pokemon_g7.pck": _esperado(pck)})
	var errado := pck.duplicate()
	errado[0] = errado[0] ^ 0xFF
	_nos.receber(7, HTTPRequest.RESULT_SUCCESS, 200, errado)
	assert_false(_nos.carregado(7))
	assert_false(FileAccess.file_exists(DIR + "pokemon_g7.pck"), "não grava o pacote ruim")
	assert_eq(_nos.tentativas(7), 1, "1ª falha agenda nova tentativa")
	assert_eq(_nos.falha(7), "", "ainda não é falha da rodada")
	## As novas tentativas (fora do Web o request falha) esgotam a rodada.
	await wait_seconds(0.5)
	assert_ne(_nos.falha(7), "", "rodada de %d tentativas esgotada" % PacotesModelos.TENTATIVAS)
	assert_eq(_nos.tentativas(7), 0)
	## Antes da espera da nova rodada, carregar() não recomeça; depois, recomeça.
	_nos.carregar(7)
	assert_ne(_nos.falha(7), "")
	_nos._nova_rodada_em[7] = 0
	_nos.carregar(7)
	assert_eq(_nos.falha(7), "pacote não encontrado ao lado do executável", "nova rodada")


func test_download_certo_grava_e_monta() -> void:
	var pck := _pck_de_teste()
	_nos.definir_manifesto({"pokemon_g8.pck": _esperado(pck)})
	_nos.receber(8, HTTPRequest.RESULT_SUCCESS, 200, pck)
	assert_true(_nos.carregado(8))
	assert_true(PacotesModelos.arquivo_confere(DIR + "pokemon_g8.pck", _esperado(pck)))


func test_falha_http_tenta_de_novo() -> void:
	_nos.definir_manifesto({})
	_nos.receber(2, HTTPRequest.RESULT_CANT_CONNECT, 0, PackedByteArray())
	assert_eq(_nos.tentativas(2), 1)
	assert_eq(_nos.falha(2), "")


func test_geracoes_da_zona() -> void:
	var especies: Dictionary = CreatureRegistry.distribuicao()["especies"]
	var todas: Dictionary = {}
	for tipo: String in CreatureRegistry.distribuicao()["ordem_padrao"]:
		var geracoes := PacotesModelos.geracoes_da_zona(tipo)
		var ordenadas := geracoes.duplicate()
		ordenadas.sort()
		assert_eq(geracoes, ordenadas, tipo)
		for id: String in especies:
			if String((especies[id] as Dictionary).get("ginasio", "")) != tipo:
				continue
			var g := ModelosPokemon.geracao_do_pacote(ModelosPokemon.pacote(id))
			if g > 0:
				assert_has(geracoes, g, "%s (%s) g%d" % [tipo, id, g])
		for g: int in geracoes:
			assert_between(g, 1, 9)
			todas[g] = true
	assert_gt(todas.size(), 5, "as zonas juntas pedem várias gerações")
	assert_eq(PacotesModelos.geracoes_da_zona("tipo_inexistente").size() <= 9, true)


## No editor/testes tudo já está em res://: a pré-carga não cria nó nem fila.
func test_pre_carga_nao_faz_nada_no_editor() -> void:
	assert_true(OS.has_feature("editor"))
	assert_eq(PacotesModelos.pre_carregar_zona(get_tree(), "fire"), [] as Array[int])
	assert_eq(PacotesModelos.pre_carregar_zona(null, "fire"), [] as Array[int])


func test_prioritario_passa_para_a_frente_da_fila() -> void:
	_nos._fila.assign([1, 2, 3])
	_nos.carregar(3, true)
	assert_eq(_nos._fila, [3, 1, 2] as Array[int])
	_nos.carregar(1)
	assert_eq(_nos._fila, [3, 1, 2] as Array[int], "sem prioridade não reordena")


func _esperado(dados: PackedByteArray) -> Dictionary:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(dados)
	return {"sha256": ctx.finish().hex_encode(), "tamanho": dados.size()}


func _pck_de_teste() -> PackedByteArray:
	_gravar(DIR + "ola.txt", "ola".to_utf8_buffer())
	var p := PCKPacker.new()
	assert_eq(p.pck_start(DIR + "fonte.pck"), OK)
	assert_eq(p.add_file(RES_TESTE, DIR + "ola.txt"), OK)
	assert_eq(p.flush(), OK)
	return FileAccess.get_file_as_bytes(DIR + "fonte.pck")


func _gravar(caminho: String, dados: PackedByteArray) -> void:
	var f := FileAccess.open(caminho, FileAccess.WRITE)
	f.store_buffer(dados)
	f.close()


func _limpar() -> void:
	var d := DirAccess.open(DIR)
	if d == null:
		return
	for arq: String in d.get_files():
		d.remove(arq)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(DIR))
