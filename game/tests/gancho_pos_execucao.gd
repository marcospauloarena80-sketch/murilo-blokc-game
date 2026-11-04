extends GutHookScript
## Roda depois do último teste (post_run_script em .gutconfig.json): apaga a
## pasta user://testes/<pid>/ que gancho_pre_execucao.gd criou (QA-031). A raiz
## de PastaUsuario continua apontando para ela: nada mais grava no user:// real.

const GanchoPre := preload("res://tests/gancho_pre_execucao.gd")


func run() -> void:
	GanchoPre.apagar_recursivo(GanchoPre.pasta_da_execucao())
