class_name EscolhaInicial
extends RefCounted
## Escolha do Pokémon inicial (consolidação 08/nov): no começo da Aventura o
## jogador escolhe Bulbasaur, Charmander ou Squirtle (TelaInicial). A escolha
## entra na equipe (vira o companheiro, que é o [0]), registra na Pokédex e
## fica gravada em GameState.inicial_escolhido: a tela nunca mais abre, nem
## reabrindo. Substitui o presente da missão "Primeira Mineração" (era sempre
## um Charmander): com o inicial escolhido, o presente de inicial não vem.
## Saves antigos que já têm Pokémon não veem a tela (marcados como LEGADO).

const OPCOES: Array[String] = ["bulbasaur", "charmander", "squirtle"]
## Mesmo nível do antigo presente da missão: o equilíbrio da 1ª captura e da
## missão de combate foi medido com ele (ADR-027).
const NIVEL: int = 4
## Save de antes da escolha que já tinha Pokémon: nunca vê a tela.
const LEGADO: String = "legado"


## A tela deve aparecer: Aventura, sem inicial gravado e sem nenhum Pokémon.
static func precisa_escolher() -> bool:
	return (
		GameState.modo == GameState.MODO_AVENTURA
		and GameState.inicial_escolhido == ""
		and GameState.equipe_cubelins.is_empty()
		and GameState.deposito_cubelins.is_empty()
	)


## Entrega o inicial. false (e nada muda) se não é uma das opções ou se o
## jogador já escolheu.
static func escolher(especie_id: String) -> bool:
	if not OPCOES.has(especie_id) or not precisa_escolher():
		return false
	GameState.inicial_escolhido = especie_id
	CadernoRegistro.registrar_vista(especie_id)
	GameState.adicionar_cubelin(CreatureInstance.new(especie_id, NIVEL))
	return true


## Valor do campo ao carregar um save: o gravado, ou LEGADO para save antigo
## (sem o campo) que já tem Pokémon.
static func ao_carregar(gravado: String, tem_pokemon: bool) -> String:
	if gravado != "":
		return gravado
	return LEGADO if tem_pokemon else ""


## Espécie que a missão dá de presente agora: o presente de inicial (as três
## opções) deixa de vir depois que o jogador escolheu o dele.
static func presente_da_missao(quest: QuestDef) -> String:
	if quest == null:
		return ""
	if OPCOES.has(quest.recompensa_cubelin) and GameState.inicial_escolhido != "":
		return ""
	return quest.recompensa_cubelin
