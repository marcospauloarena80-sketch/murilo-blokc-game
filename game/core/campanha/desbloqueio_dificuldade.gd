class_name DesbloqueioDificuldade
extends RefCounted
## Dificuldades da Aventura liberadas (ADR-047): Fácil sempre; Média depois de
## concluir a jornada inteira no Fácil; Difícil depois de concluir na Média.
## "Concluir" é `Campanha.concluida()` (os 18 ginásios). Fica num arquivo à
## parte do slot porque Novo Jogo arquiva a Aventura anterior e o desbloqueio
## tem que sobreviver a isso.

## Dificuldade que precisa estar concluída para liberar cada uma.
const REQUISITO: Dictionary = {
	Campanha.FACIL: "",
	Campanha.MEDIA: Campanha.FACIL,
	Campanha.DIFICIL: Campanha.MEDIA,
}

## Era constante; é montado sobre PastaUsuario.raiz (QA-031). No jogo dá
## "user://saves/dificuldades.json".
# gdlint:ignore = class-variable-name
static var CAMINHO_PADRAO: String:
	get:
		return PastaUsuario.caminho("saves/dificuldades.json")
## Os testes apontam para um arquivo próprio. Calculado quando a classe carrega:
## o gancho do GUT o reaponta depois de trocar a raiz.
static var caminho: String = CAMINHO_PADRAO


static func concluidas() -> Array[String]:
	var lista: Array[String] = []
	if not FileAccess.file_exists(caminho):
		return lista
	var dados: Variant = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	if dados is Dictionary and dados.get("concluidas") is Array:
		for dificuldade: Variant in dados["concluidas"]:
			if Campanha.DIFICULDADES.has(String(dificuldade)):
				lista.append(String(dificuldade))
	return lista


static func liberada(dificuldade: String, lista_concluidas: Array[String]) -> bool:
	if not REQUISITO.has(dificuldade):
		return false
	var requisito := String(REQUISITO[dificuldade])
	return requisito == "" or lista_concluidas.has(requisito)


static func registrar(dificuldade: String) -> bool:
	var lista := concluidas()
	if lista.has(dificuldade) or not Campanha.DIFICULDADES.has(dificuldade):
		return false
	lista.append(dificuldade)
	DirAccess.make_dir_recursive_absolute(caminho.get_base_dir())
	var arquivo := FileAccess.open(caminho, FileAccess.WRITE)
	if arquivo == null:
		return false
	arquivo.store_string(JSON.stringify({"concluidas": lista}))
	return true


## Lê a campanha de um save da Aventura e registra a dificuldade se a jornada
## foi concluída. O menu chama isto ao abrir: toda Aventura passa pelo menu
## antes de ser arquivada por um Novo Jogo.
static func registrar_do_save(dados: Dictionary) -> void:
	if dados.get("campanha") is Dictionary:
		var campanha := Campanha.carregar_serializado(dados["campanha"])
		if campanha.concluida():
			registrar(campanha.dificuldade)
