class_name PastaUsuario
extends RefCounted
## Raiz de tudo que o jogo grava em user:// (saves, dificuldades, opções e
## controles de toque). No jogo é sempre "user://", então os caminhos são os
## mesmos de sempre. Só o GUT troca a raiz, antes do primeiro teste, por uma
## pasta da própria execução (tests/gancho_pre_execucao.gd, auditoria QA-031):
## todo checkout do projeto resolve user:// para a mesma pasta do sistema, e
## duas execuções ao mesmo tempo apagavam e restauravam os arquivos uma da outra.

const PADRAO: String = "user://"

static var raiz: String = PADRAO


static func caminho(relativo: String) -> String:
	return raiz + relativo
