extends GutTest
## Mecânicas de percurso dos ginásios monumentais (Consolidação 2, F-006):
## M1 piso de retorno, M2 plataforma móvel vertical e M4 baú-chave
## ("bau:<id>" no "abre" do portão). Sem as chaves novas nada muda.

const MAGMA: int = 72
const RETORNO := {"perigo": [MAGMA, 103], "largada": [8, 144], "altura": 0}


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo(Campanha.FACIL)


func after_each() -> void:
	GameState.reiniciar_para_novo_jogo()


func _config_com_retorno() -> Dictionary:
	var c := PlantaGinasio.config("normal").duplicate(true)
	for a: Dictionary in c["ambientes"]:
		if a["tipo"] == "percurso":
			a[GinasioFisico.CHAVE_RETORNO] = RETORNO
	return c


# --- M1 -------------------------------------------------------------------------


func test_m1_pisar_no_perigo_dentro_do_percurso_volta_a_largada() -> void:
	var c := _config_com_retorno()
	var r := GinasioFisico.retorno_do_percurso(c, Vector2i(20, 120), MAGMA, 0)
	assert_eq(r.get("largada"), [8, 144])
	var r2 := GinasioFisico.retorno_do_percurso(c, Vector2i(20, 120), 0, 103)
	assert_false(r2.is_empty(), "entrar na cascata de lava também conta")


func test_m1_piso_seguro_ou_fora_do_percurso_nao_volta() -> void:
	var c := _config_com_retorno()
	assert_true(GinasioFisico.retorno_do_percurso(c, Vector2i(20, 120), 33, 0).is_empty())
	assert_true(
		GinasioFisico.retorno_do_percurso(c, Vector2i(60, 30), MAGMA, 0).is_empty(),
		"no hall o magma não devolve"
	)


func test_m1_sem_a_chave_nada_acontece() -> void:
	var c := PlantaGinasio.config("normal")
	assert_true(GinasioFisico.retorno_do_percurso(c, Vector2i(20, 120), MAGMA, MAGMA).is_empty())


func test_m1_largada_no_mundo_sobre_o_piso_do_predio() -> void:
	var g := GinasioFisico.new()
	var pos := g.largada_no_mundo("normal", RETORNO)
	var esperado := (
		PlantaGinasio.no_mundo(
			"normal", [8, 144], int(PlantaGinasio.config("normal")["elevacao"]), 0
		)
		+ Vector3(0, 0.95, 0)
	)
	assert_eq(pos, esperado)
	g.free()


# --- M2 -------------------------------------------------------------------------


func test_m2_plataforma_vertical_sobe_de_altura_ate_altura_ate() -> void:
	var g := GinasioFisico.new()
	var movel := {"de": [17, 110], "ate": [17, 110], "altura": 1, "altura_ate": 7, "periodo": 10.0}
	var p := g.criar_plataforma_movel("normal", movel, 2)
	assert_eq(p.de.x, p.ate.x)
	assert_eq(p.de.z, p.ate.z)
	assert_eq(p.ate.y - p.de.y, 6.0, "sobe 6")
	var meio := PlataformaMovel.posicao_em(p.de, p.ate, p.periodo, p.periodo / 2.0)
	assert_almost_eq(meio.y, p.ate.y, 0.001, "no meio do ciclo está no alto")
	p.free()
	g.free()


func test_m2_sem_altura_ate_a_plataforma_continua_horizontal() -> void:
	var g := GinasioFisico.new()
	for movel: Dictionary in _percurso_normal()["moveis"]:
		var p := g.criar_plataforma_movel("normal", movel, 2)
		assert_eq(p.de.y, p.ate.y, "plataforma do Normal sem mudança")
		p.free()
	g.free()


func _percurso_normal() -> Dictionary:
	for a: Dictionary in PlantaGinasio.config("normal")["ambientes"]:
		if a["tipo"] == "percurso":
			return a
	return {}


# --- M4 -------------------------------------------------------------------------


func test_m4_portao_do_bau_chave_abre_depois_de_abrir_o_bau() -> void:
	var cond := GinasioFisico.PREFIXO_CHAVE + "normal_plataforma"
	assert_false(GinasioFisico.portao_aberto("normal", cond), "baú fechado: portão fechado")
	var bau: Dictionary = {}
	for b: Dictionary in PlantaGinasio.config("normal")["baus"]:
		if b["id"] == "normal_plataforma":
			bau = b
	GinasioFisico.preencher_bau(bau, GameState.obter_bau("teste_m4"), GameState.campanha)
	assert_true(GinasioFisico.portao_aberto("normal", cond), "baú aberto: portão aberto")


func test_m4_outro_bau_nao_abre() -> void:
	GameState.campanha.recompensas_recebidas.append(GinasioFisico.PREFIXO_BAU + "normal_arena")
	assert_false(
		GinasioFisico.portao_aberto("normal", GinasioFisico.PREFIXO_CHAVE + "normal_plataforma")
	)


func test_m4_condicoes_antigas_continuam() -> void:
	assert_true(GinasioFisico.portao_aberto("normal", GinasioFisico.ABRE_GINASIO))
	assert_false(GinasioFisico.portao_aberto("normal", "intermediario_theo"))
