extends GutTest
## Frente 6A (Ciclo 6): tema do Vale Dourado gerado por código em
## tools/gerar_tema.gd e registrado em project.godot (gui/theme/custom).
## Nenhum .tscn precisa mudar: o tema vale pra todo Control do projeto.
## UI-DETALHE (08/nov): molduras em pixel art (StyleBoxTexture 9-patch),
## botões em bloco com 4 estados distintos e variações de tipo nomeadas.

const CAMINHO_TEMA := "res://ui/theme/tema_vale.tres"


func test_project_settings_aponta_pro_tema() -> void:
	assert_eq(String(ProjectSettings.get_setting("gui/theme/custom", "")), CAMINHO_TEMA)


func test_tema_carrega_com_estilos_e_fonte_padrao() -> void:
	var tema := load(CAMINHO_TEMA) as Theme
	assert_not_null(tema, "o .tres gerado deveria carregar como Theme")
	if tema == null:
		return
	assert_true(tema.has_stylebox("panel", "PanelContainer"))
	assert_true(tema.has_stylebox("normal", "Button"))
	assert_eq(tema.default_font_size, 18)


func test_botao_tem_quatro_estados_em_pixel_art_distintos() -> void:
	var botao := Button.new()
	add_child_autofree(botao)
	var vistos: Array[Texture2D] = []
	for estado: String in ["normal", "hover", "pressed", "disabled"]:
		var estilo := botao.get_theme_stylebox(estado) as StyleBoxTexture
		assert_not_null(estilo, "Button/%s deveria ser StyleBoxTexture (pixel art)" % estado)
		if estilo == null:
			return
		assert_false(vistos.has(estilo.texture), "%s com textura própria" % estado)
		vistos.append(estilo.texture)


func test_variacoes_de_tipo_do_tema() -> void:
	var tema := load(CAMINHO_TEMA) as Theme
	for par: Array in [
		["Titulo", "Label"],
		["Subtitulo", "Label"],
		["Legenda", "Label"],
		["Cabecalho", "PanelContainer"],
		["Cartao", "PanelContainer"],
		["Selo", "PanelContainer"],
		["BotaoPrimario", "Button"],
		["BotaoPerigo", "Button"],
		["Slot", "Button"],
	]:
		assert_eq(tema.get_type_variation_base(par[0]), StringName(par[1]), par[0])
	assert_gt(
		tema.get_font_size("font_size", "Titulo"), tema.get_font_size("font_size", "Subtitulo")
	)
	assert_gt(tema.get_font_size("font_size", "Subtitulo"), 18)
	assert_lt(tema.get_font_size("font_size", "Legenda"), 18)
