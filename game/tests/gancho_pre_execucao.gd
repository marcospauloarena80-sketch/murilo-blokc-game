extends GutHookScript
## Roda antes do primeiro teste (pre_run_script em .gutconfig.json; o CI e a
## linha de comando leem esse arquivo). Auditoria QA-031: todo checkout do
## projeto resolve user:// para a mesma pasta do sistema, e duas execuções do
## GUT ao mesmo tempo apagavam e restauravam os arquivos uma da outra (e o save
## real de playtest). Aqui a raiz de PastaUsuario vira user://testes/<pid>/,
## só desta execução; gancho_pos_execucao.gd apaga a pasta no fim.

const PASTA_TESTES: String = "user://testes"


func run() -> void:
	var pasta := pasta_da_execucao()
	apagar_recursivo(pasta)  ## sobra de uma execução interrompida com o mesmo pid
	DirAccess.make_dir_recursive_absolute(pasta)
	PastaUsuario.raiz = pasta + "/"
	## `caminho` foi calculado quando a classe carregou, antes deste gancho.
	DesbloqueioDificuldade.caminho = DesbloqueioDificuldade.CAMINHO_PADRAO


static func pasta_da_execucao() -> String:
	return "%s/%d" % [PASTA_TESTES, OS.get_process_id()]


## Só apaga dentro de user://testes/: nunca encosta nos saves do jogo.
static func apagar_recursivo(pasta: String) -> void:
	if not pasta.begins_with(PASTA_TESTES + "/"):
		return
	var dir := DirAccess.open(pasta)
	if dir == null:
		return
	dir.include_hidden = true
	for sub in dir.get_directories():
		apagar_recursivo(pasta.path_join(sub))
	for arquivo in dir.get_files():
		dir.remove(arquivo)
	DirAccess.remove_absolute(pasta)
