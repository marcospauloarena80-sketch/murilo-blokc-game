extends GutTest
## F-016: o jogo grava `save_v2_antes_da_migracao` ao lado do save ANTES de
## qualquer escrita v3; migração que aborta mantém o save antigo; os Doces
## (campo `doces`) atravessam a migração; a volta é testada em
## test_migracao_mundo_v3.gd.

const DOCES: Dictionary = {
	"saldo": {"charmander": 7, "pichu": 2}, "registro": ["ganhou 3 doces", "usou 2"]
}

var _guardados: Dictionary = {}


## Como o JSON devolve: números viram float, então compara pelo texto lido.
func _norm(valor: Variant) -> Variant:
	return JSON.parse_string(JSON.stringify(valor))


func _caminhos() -> Array[String]:
	return [
		SaveManager.SAVE_PATH,
		SaveManager.BACKUP_PATH,
		SaveManager.CRIATIVO_PATH,
		SaveManager.CRIATIVO_BACKUP_PATH,
		SaveManager.ANTES_MIGRACAO_PATH,
		SaveManager.CRIATIVO_ANTES_MIGRACAO_PATH,
	]


func before_each() -> void:
	_guardados.clear()
	for c in _caminhos():
		if FileAccess.file_exists(c):
			_guardados[c] = FileAccess.get_file_as_string(c)
			DirAccess.remove_absolute(c)
	SaveManager.modo_criativo = false
	SaveManager.erro_migracao = ""


func after_each() -> void:
	for c in _caminhos():
		if FileAccess.file_exists(c):
			DirAccess.remove_absolute(c)
	for c: String in _guardados:
		FileAccess.open(c, FileAccess.WRITE).store_string(_guardados[c])
	SaveManager.modo_criativo = false
	SaveManager.erro_migracao = ""


func _save_v2() -> Dictionary:
	var d: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://tests/fixtures/save_f015_mundo.json")
	)
	d["campanha"]["doces"] = DOCES
	d["moedas"] = 4495
	return d


func _gravar_texto(caminho: String, texto: String) -> void:
	DirAccess.make_dir_recursive_absolute(caminho.get_base_dir())
	var f := FileAccess.open(caminho, FileAccess.WRITE)
	f.store_string(texto)
	f.close()


func test_schema_atual_e_3() -> void:
	assert_eq(SaveManager.SCHEMA_VERSION, 3)


func test_carregar_v2_migra_e_guarda_o_v2_antes_de_tudo() -> void:
	var texto := JSON.stringify(_save_v2())
	_gravar_texto(SaveManager.SAVE_PATH, texto)
	var dados := SaveManager.carregar()
	assert_eq(int(dados["schema_version"]), 3)
	assert_true(FileAccess.file_exists(SaveManager.ANTES_MIGRACAO_PATH))
	assert_eq(
		FileAccess.get_file_as_string(SaveManager.ANTES_MIGRACAO_PATH), texto, "cópia byte a byte"
	)
	assert_eq(
		FileAccess.get_file_as_string(SaveManager.SAVE_PATH), texto, "o slot segue v2 até salvar"
	)
	assert_true(dados["baus"].has("69,31,%d" % (-190 - 208)))


func test_a_copia_do_v2_nunca_e_sobrescrita() -> void:
	var texto := JSON.stringify(_save_v2())
	_gravar_texto(SaveManager.SAVE_PATH, texto)
	SaveManager.carregar()
	var outro := _save_v2()
	outro["moedas"] = 1
	_gravar_texto(SaveManager.SAVE_PATH, JSON.stringify(outro))
	SaveManager.carregar()
	assert_eq(FileAccess.get_file_as_string(SaveManager.ANTES_MIGRACAO_PATH), texto)


func test_salvar_depois_de_migrar_grava_v3_e_o_v2_continua_la() -> void:
	_gravar_texto(SaveManager.SAVE_PATH, JSON.stringify(_save_v2()))
	var dados := SaveManager.carregar()
	assert_true(SaveManager.salvar(dados))
	var gravado: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string(SaveManager.SAVE_PATH)
	)
	assert_eq(int(gravado["schema_version"]), 3)
	assert_eq(
		int(
			(
				JSON
				. parse_string(FileAccess.get_file_as_string(SaveManager.ANTES_MIGRACAO_PATH))["schema_version"]
			)
		),
		2
	)
	## Carregar o v3 de novo não migra nada nem mexe nas posições.
	var de_novo := SaveManager.carregar()
	assert_eq(_norm(de_novo["delta_blocos"]), _norm(dados["delta_blocos"]))
	assert_eq(_norm(de_novo["baus"]), _norm(dados["baus"]))


func test_gravar_sobre_v2_sem_copia_cria_a_copia_antes() -> void:
	_gravar_texto(SaveManager.SAVE_PATH, JSON.stringify(_save_v2()))
	var novo := _save_v2()
	assert_true(SaveManager.salvar(novo))
	assert_true(
		FileAccess.file_exists(SaveManager.ANTES_MIGRACAO_PATH), "rede de segurança no _gravar"
	)


func test_migracao_que_aborta_mantem_o_save_antigo() -> void:
	var d := _save_v2()
	d["delta_blocos"]["lixo"] = 1
	var texto := JSON.stringify(d)
	_gravar_texto(SaveManager.SAVE_PATH, texto)
	var dados := SaveManager.carregar()
	assert_true(dados.is_empty(), "não carrega coordenadas erradas")
	assert_ne(SaveManager.erro_migracao, "")
	assert_eq(FileAccess.get_file_as_string(SaveManager.SAVE_PATH), texto, "save antigo intacto")
	assert_true(FileAccess.file_exists(SaveManager.ANTES_MIGRACAO_PATH))


func test_doces_atravessam_a_migracao() -> void:
	_gravar_texto(SaveManager.SAVE_PATH, JSON.stringify(_save_v2()))
	var dados := SaveManager.carregar()
	assert_eq(_norm(dados["campanha"]["doces"]), _norm(DOCES))
	var camp := Campanha.carregar_serializado(dados["campanha"])
	assert_eq(_norm(camp.serializar()["doces"]), _norm(DOCES), "o Campanha lê e regrava igual")


func test_save_antigo_sem_doces_tambem_migra() -> void:
	var d := _save_v2()
	(d["campanha"] as Dictionary).erase("doces")
	_gravar_texto(SaveManager.SAVE_PATH, JSON.stringify(d))
	var dados := SaveManager.carregar()
	assert_false(dados.is_empty())
	assert_false((dados["campanha"] as Dictionary).has("doces"), "não inventa o campo")


func test_criativo_tem_a_propria_copia() -> void:
	SaveManager.modo_criativo = true
	var texto := JSON.stringify(_save_v2())
	_gravar_texto(SaveManager.CRIATIVO_PATH, texto)
	var dados := SaveManager.carregar()
	assert_eq(int(dados["schema_version"]), 3)
	assert_eq(FileAccess.get_file_as_string(SaveManager.CRIATIVO_ANTES_MIGRACAO_PATH), texto)
	assert_false(FileAccess.file_exists(SaveManager.ANTES_MIGRACAO_PATH))


func test_v1_passa_pelas_duas_migracoes() -> void:
	var d := {
		"seed": 5,
		"equipe_cubelins": [{"especie_id": "brasita", "nivel": 3}],
		"delta_blocos": {"1,2,%d" % -100: 3}
	}
	var novo := SaveManager.migrar(d)
	assert_eq(int(novo["schema_version"]), 3)
	assert_true(novo["delta_blocos"].has("1,2,%d" % -308))


func test_salvar_devolve_o_registro_da_migracao_para_a_volta_ficar_exata() -> void:
	var v2 := _save_v2()
	_gravar_texto(SaveManager.SAVE_PATH, JSON.stringify(v2))
	var carregado := SaveManager.carregar()
	## A cena monta o save do zero (sem o campo migracao_v3), como o main.gd.
	var da_cena := carregado.duplicate(true)
	da_cena.erase("migracao_v3")
	assert_true(SaveManager.salvar(da_cena))
	var gravado: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string(SaveManager.SAVE_PATH)
	)
	assert_true(gravado.has("migracao_v3"), "o registro voltou ao arquivo")
	var volta := MigracaoSave.v3_para_v2(gravado)
	assert_true(volta["ok"])
	assert_eq(
		_norm(volta["dados"]["delta_blocos"]),
		_norm(v2["delta_blocos"]),
		"v2 exato: o baú reposto e o apoio saem"
	)
