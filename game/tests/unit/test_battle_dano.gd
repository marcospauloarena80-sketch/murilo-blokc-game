extends GutTest
## Ver docs/01-GDD.md §9/§11 e docs/07-DECISOES.md ADR-040.
## Multiplicador de tipo + calcular_dano (parte 1/3 dos testes de regras do
## BattleService, separados por causa do limite de métodos públicos do gdlint;
## a fórmula com STAB e o clima ficam em test_battle_service.gd).


func _golpe(id: String) -> AttackDef:
	return AttackRegistry.get_ataque(id)


func test_fogo_e_super_efetivo_contra_planta() -> void:
	var alvo := CreatureInstance.new("bulbasaur", 5)  ## Planta/Veneno
	assert_eq(BattleService.multiplicador_tipo(_golpe("ember"), alvo), 2.0)


func test_planta_resiste_a_fogo_pela_metade() -> void:
	var alvo := CreatureInstance.new("charmander", 5)
	assert_eq(BattleService.multiplicador_tipo(_golpe("vine_whip"), alvo), 0.5)


func test_tipo_duplo_multiplica_os_dois_fatores() -> void:
	var alvo := CreatureInstance.new("geodude", 5)  ## Pedra/Terra: Água 2x2 = 4x
	assert_eq(BattleService.multiplicador_tipo(_golpe("water_gun"), alvo), 4.0)


func test_imunidade_anula_o_golpe() -> void:
	var alvo := CreatureInstance.new("geodude", 5)  ## Terra é imune a Elétrico
	assert_eq(BattleService.multiplicador_tipo(_golpe("thunder_shock"), alvo), 0.0)


func test_tipos_sem_relacao_sao_neutros() -> void:
	var alvo := CreatureInstance.new("budew", 5)  ## Normal x Planta/Veneno
	assert_eq(BattleService.multiplicador_tipo(_golpe("tackle"), alvo), 1.0)


func test_calcular_dano_formula_basica_sem_variacao() -> void:
	## Geodude nv1 (Atq 6) usa Tackle (40, Normal, sem STAB) em Budew nv1 (Def 5):
	## floor(floor(2*1/5+2) * 40 * 6/5) = 96; floor(96/50) + 2 = 3; neutro = 3.
	var atacante := CreatureInstance.new("geodude", 1)
	var alvo := CreatureInstance.new("budew", 1)
	assert_eq(atacante.stat("atk"), 6)
	assert_eq(alvo.stat("def"), 5)
	assert_eq(BattleService.calcular_dano(atacante, alvo, _golpe("tackle")), 3)


func test_calcular_dano_aplica_stab_e_vantagem_de_tipo() -> void:
	## Geodude nv5 (Atq 13) usa Rock Throw (50, Pedra) em Charmander nv5 (Def 10):
	## floor(4 * 50 * 13/10) = 260; floor(260/50) + 2 = 7; x1,5 STAB x2 Pedra>Fogo = 21.
	var atacante := CreatureInstance.new("geodude", 5)
	var alvo := CreatureInstance.new("charmander", 5)
	assert_eq(atacante.stat("atk"), 13)
	assert_eq(alvo.stat("def"), 10)
	assert_eq(BattleService.calcular_dano(atacante, alvo, _golpe("rock_throw")), 21)


func test_calcular_dano_minimo_e_1() -> void:
	var atacante := CreatureInstance.new("magikarp", 1)
	var alvo := CreatureInstance.new("geodude", 100)  # defesa gigante e resiste a Normal
	var dano := BattleService.calcular_dano(
		atacante, alvo, _golpe("tackle"), 1.0, 1.0, "", false, 0.85
	)
	assert_eq(dano, 1)


func test_calcular_dano_variacao_influencia_o_resultado() -> void:
	var atacante := CreatureInstance.new("geodude", 30)
	var alvo := CreatureInstance.new("charmander", 30)
	var golpe := _golpe("rock_throw")
	var dano_baixo := BattleService.calcular_dano(atacante, alvo, golpe, 1.0, 1.0, "", false, 0.85)
	var dano_alto := BattleService.calcular_dano(atacante, alvo, golpe, 1.0, 1.0, "", false, 1.0)
	assert_lt(dano_baixo, dano_alto)


func test_critico_aumenta_o_dano() -> void:
	var atacante := CreatureInstance.new("geodude", 30)
	var alvo := CreatureInstance.new("charmander", 30)
	var golpe := _golpe("rock_throw")
	var normal := BattleService.calcular_dano(atacante, alvo, golpe)
	var critico := BattleService.calcular_dano(atacante, alvo, golpe, 1.0, 1.0, "", true)
	assert_gt(critico, normal)


func test_dano_cresce_com_o_nivel_do_atacante() -> void:
	var alvo := CreatureInstance.new("bulbasaur", 20)
	var fraco := BattleService.calcular_dano(
		CreatureInstance.new("charmander", 10), alvo, _golpe("ember")
	)
	var forte := BattleService.calcular_dano(
		CreatureInstance.new("charmander", 40), alvo, _golpe("ember")
	)
	assert_gt(forte, fraco)


func test_golpe_de_status_nao_causa_dano() -> void:
	var atacante := CreatureInstance.new("charmander", 30)
	var alvo := CreatureInstance.new("bulbasaur", 30)
	assert_eq(BattleService.calcular_dano(atacante, alvo, _golpe("growl")), 0)


func test_estagio_de_defesa_reduz_o_dano() -> void:
	var atacante := CreatureInstance.new("geodude", 30)
	var alvo := CreatureInstance.new("charmander", 30)
	var golpe := _golpe("rock_throw")
	var normal := BattleService.calcular_dano(atacante, alvo, golpe)
	var com_defesa := BattleService.calcular_dano(
		atacante, alvo, golpe, 1.0, BattleService.multiplicador_estagio(2)
	)
	assert_lt(com_defesa, normal)
