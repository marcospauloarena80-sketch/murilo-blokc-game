extends GutTest
## ADR-051: em celular (em pé e deitado), tablet e telas grandes, com qualquer
## tamanho de botão e as duas mãos, as peças cabem na tela, não se cobrem, têm
## área de toque de 44 px ou mais e deixam o centro livre para o personagem.

const TAMANHOS: Array[Vector2] = [
	Vector2(375, 812),
	Vector2(390, 844),
	Vector2(430, 932),
	Vector2(412, 839),
	Vector2(375, 667),
	Vector2(667, 375),
	Vector2(844, 390),
	Vector2(863, 360),
	Vector2(932, 430),
	Vector2(768, 1024),
	Vector2(1024, 768),
	Vector2(1280, 720),
	Vector2(1920, 1080),
]
const PECAS: PackedStringArray = [
	"hotbar",
	"faixa",
	"barras",
	"joystick",
	"pular",
	"acao",
	"descer",
	"mochila",
	"montar",
	"minimapa",
	"pausa",
	"menu",
	"moedas",
]
const BOTOES: PackedStringArray = ["pular", "acao", "descer", "mochila", "pausa", "menu", "montar"]


func test_pecas_cabem_e_nao_se_cobrem() -> void:
	for tela: Vector2 in TAMANHOS:
		for tamanho: float in [0.8, 1.0, 1.3]:
			for mao: bool in [false, true]:
				var r := LayoutToque.calcular(tela, tamanho, mao)
				var caso := "%s tam %.1f mão esq %s" % [tela, tamanho, mao]
				var area := Rect2(Vector2.ZERO, tela)
				for i in range(PECAS.size()):
					var a: Rect2 = r[PECAS[i]]
					assert_true(area.encloses(a), "%s fora da tela em %s" % [PECAS[i], caso])
					for j in range(i + 1, PECAS.size()):
						var b: Rect2 = r[PECAS[j]]
						assert_false(
							a.intersects(b), "%s cobre %s em %s" % [PECAS[i], PECAS[j], caso]
						)
				for botao: String in BOTOES:
					var ret: Rect2 = r[botao]
					assert_gte(ret.size.x, 44.0, "%s pequeno em %s" % [botao, caso])
					assert_gte(ret.size.y, 44.0, "%s pequeno em %s" % [botao, caso])
				assert_gte(float(r["slot"]), 36.0, "slot da hotbar tocável em %s" % caso)
				var objetivo: Rect2 = r["objetivo"]
				assert_gte(objetivo.size.x, 180.0, "objetivo legível em %s" % caso)


func test_centro_da_tela_fica_livre_para_o_personagem() -> void:
	for tela: Vector2 in TAMANHOS:
		var r := LayoutToque.calcular(tela)
		var centro := Rect2(tela / 2.0 - Vector2(40, 60), Vector2(80, 120))
		for peca: String in PECAS:
			assert_false((r[peca] as Rect2).intersects(centro), "%s no centro em %s" % [peca, tela])


func test_mao_esquerda_espelha_joystick_e_botoes() -> void:
	var tela := Vector2(390, 844)
	var direita := LayoutToque.calcular(tela)
	var esquerda := LayoutToque.calcular(tela, 1.0, true)
	assert_lt((direita["joystick"] as Rect2).position.x, tela.x / 2.0)
	assert_gt((esquerda["joystick"] as Rect2).position.x, tela.x / 2.0)
	assert_lt((esquerda["pular"] as Rect2).position.x, tela.x / 2.0)
	assert_eq(direita["minimapa"], esquerda["minimapa"], "minimapa não troca de lado")


func test_tablet_tem_botoes_proporcionalmente_menores_que_o_celular() -> void:
	var celular := LayoutToque.calcular(Vector2(390, 844))
	var tablet := LayoutToque.calcular(Vector2(768, 1024))
	assert_lt(float(tablet["lado"]) / 768.0, float(celular["lado"]) / 390.0)


func test_tablet_tem_botoes_maiores_que_o_lado_menor_pedia_antes() -> void:
	## Auditoria QA-019: em 768x1024 e 1024x768 os botões tinham 73 px (9,5% do
	## lado menor) e pareciam pequenos; agora crescem com o lado menor da tela.
	for tela: Vector2 in [Vector2(768, 1024), Vector2(1024, 768)]:
		var r := LayoutToque.calcular(tela)
		var curto := minf(tela.x, tela.y)
		assert_gte(float(r["lado"]) / curto, 0.115, "botão do tablet em %s" % tela)
		assert_gt(float(r["raio"]), 77.0, "joystick do tablet em %s" % tela)


func test_celular_continua_com_o_mesmo_tamanho_de_botao() -> void:
	## Os celulares já estavam bons: 15% do lado menor (56 px em 375x812).
	for tela: Vector2 in TAMANHOS:
		var curto := minf(tela.x, tela.y)
		if curto < LayoutToque.LADO_MIN_TABLET:
			var r := LayoutToque.calcular(tela)
			assert_eq(float(r["lado"]), roundf(curto * 0.15), "celular %s" % tela)


func test_em_pe_hotbar_fica_embaixo_e_joystick_acima_dela() -> void:
	var r := LayoutToque.calcular(Vector2(375, 812))
	var hotbar: Rect2 = r["hotbar"]
	var joystick: Rect2 = r["joystick"]
	assert_gt(hotbar.position.y, joystick.end.y)
	assert_gt(hotbar.position.y, 812.0 - 80.0, "hotbar no rodapé")
