extends GutTest
## Auditoria QA-017 (04/nov/2026): a missão 6 pede um Budew, 4 de 61 no
## sorteio da floresta de dia, e o limite de 8 enchia com espécies das colinas
## (15 min de jogo sem nenhum). Sem um alvo vivo da missão de capturar ou
## derrotar, ele nasce na próxima posição do habitat dele, mesmo com o limite
## cheio.

const CreatureScene := preload("res://entities/creatures/creature.tscn")
const MISSAO_BUDEW := "quest_06_primeira_captura"


func before_each() -> void:
	GameState.quest_atual_id = MISSAO_BUDEW
	GameState.progresso_quest_atual = 0


func after_each() -> void:
	GameState.quest_atual_id = ""
	GameState.progresso_quest_atual = 0


func _spawner() -> CreatureSpawner:
	var spawner := CreatureSpawner.new()
	add_child_autofree(spawner)
	return spawner


func _especie_nascida(spawner: CreatureSpawner) -> String:
	if spawner.get_child_count() == 0:
		return ""
	return (spawner.get_child(0) as Creature).especie.especie_id


func test_alvo_da_missao_nasce_no_habitat_dele() -> void:
	var spawner := _spawner()

	spawner._spawnar_cubelin(88, 32, 88, "dia", "floresta_cubica", false)

	assert_eq(_especie_nascida(spawner), "budew")


func test_alvo_nasce_mesmo_com_o_limite_cheio() -> void:
	var spawner := _spawner()

	spawner._spawnar_cubelin(88, 32, 88, "dia", "floresta_cubica", true)

	assert_eq(_especie_nascida(spawner), "budew")


func test_com_um_alvo_vivo_o_limite_volta_a_valer() -> void:
	var vivo := CreatureScene.instantiate() as Creature
	vivo.configurar(CreatureRegistry.get_creature("budew"))
	add_child_autofree(vivo)
	var spawner := _spawner()

	spawner._spawnar_cubelin(88, 32, 88, "dia", "floresta_cubica", true)

	assert_eq(spawner.get_child_count(), 0, "não passa do limite com Budew no mundo")


func test_fora_do_habitat_o_alvo_nao_aparece_nem_fura_o_limite() -> void:
	var spawner := _spawner()
	spawner._spawnar_cubelin(110, 28, 76, "dia", "colinas_de_pedra", true)
	assert_eq(spawner.get_child_count(), 0, "limite cheio e Budew não mora nas colinas")

	spawner._spawnar_cubelin(110, 28, 76, "dia", "colinas_de_pedra", false)
	assert_ne(_especie_nascida(spawner), "budew")


## A missão 5 (derrotar um Geodude, só à noite) tinha a mesma raridade.
func test_alvo_de_missao_de_derrotar_tambem_nasce() -> void:
	GameState.quest_atual_id = "quest_05_tutorial_de_combate"
	var spawner := _spawner()

	spawner._spawnar_cubelin(88, 32, 88, "noite", "floresta_cubica", true)

	assert_eq(_especie_nascida(spawner), "geodude")


func test_sem_missao_de_captura_o_sorteio_e_o_de_sempre() -> void:
	GameState.quest_atual_id = ""
	var spawner := _spawner()

	spawner._spawnar_cubelin(88, 32, 88, "dia", "floresta_cubica", true)

	assert_eq(spawner.get_child_count(), 0, "limite cheio")
