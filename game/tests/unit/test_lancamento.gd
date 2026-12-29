extends GutTest
## Lançamento estilo Pokémon GO (ADR-060) e escudos de proteção da batalha.


func test_classificacao_do_anel() -> void:
	assert_eq(Lancamento.classificar(0.1), "Excellent")
	assert_eq(Lancamento.classificar(0.4), "Great")
	assert_eq(Lancamento.classificar(0.7), "Nice")
	assert_eq(Lancamento.classificar(0.95), "")


func test_multiplicador_com_curva_e_fruta() -> void:
	assert_almost_eq(Lancamento.multiplicador(0.1, false), 1.85, 0.001)
	assert_almost_eq(Lancamento.multiplicador(0.95, true), 1.7, 0.001)
	assert_almost_eq(Lancamento.multiplicador(0.4, true, "fruta_frambo"), 1.5 * 1.7 * 1.5, 0.001)
	assert_almost_eq(Lancamento.multiplicador(0.95, false, "fruta_frambo_dourada"), 2.5, 0.001)


func test_anel_vai_e_volta() -> void:
	assert_almost_eq(Lancamento.anel_em(0.0, false), 1.0, 0.001)
	assert_almost_eq(Lancamento.anel_em(Lancamento.CICLO_S / 2.0, false), 0.0, 0.001)


func _batalha() -> BattleService:
	var equipe: Array[CreatureInstance] = [CreatureInstance.new("charmander", 30)]
	var b := BattleService.new(equipe, CreatureInstance.new("sentret", 30))
	return b


func test_dois_escudos_zeram_o_dano_dos_dois_lados() -> void:
	var b := _batalha()
	var jogador := b.jogador_ativo()
	var oponente := b.oponente_ativo()
	for i in range(2):
		var vj := jogador.vida_atual
		var vo := oponente.vida_atual
		b.executar_turno(
			{"tipo": "escudo"}, {"tipo": "golpe", "golpe": oponente.ataques_conhecidos[0]}
		)
		assert_eq(jogador.vida_atual, vj, "escudo %d" % (i + 1))
		assert_eq(oponente.vida_atual, vo)
	assert_eq(b.escudos_restantes(), 2)
	assert_eq(b.fator_do_proximo_escudo(), 0.5)


func test_escudos_acabam_depois_do_quarto() -> void:
	var b := _batalha()
	for i in range(4):
		b.executar_turno({"tipo": "escudo"}, {"tipo": "nada"})
	assert_eq(b.escudos_restantes(), 0)
	b.executar_turno({"tipo": "escudo"}, {"tipo": "nada"})
	assert_true(b.mensagens.has("Os escudos acabaram!"))


## Consolidação 2 (H-002): o rótulo do arremesso aparece em português; a chave interna fica.
func test_texto_do_acerto_em_portugues() -> void:
	assert_eq(Lancamento.texto("Excellent"), "Excelente")
	assert_eq(Lancamento.texto("Great"), "Ótimo")
	assert_eq(Lancamento.texto("Nice"), "Bom")
	assert_eq(Lancamento.texto(""), "")
