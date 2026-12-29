class_name TemaCompacto
extends RefCounted
## Tema local das telas de lista (Laboratório, Loja) em tela baixa, como o
## celular deitado (UI-DETALHE, 08/nov): mesmas texturas do tema do projeto,
## fonte 14 e menos respiro nos botões, campos e cabeçalho. Só o que está
## aqui muda; o resto continua vindo do tema do projeto.

const ALTURA: float = 500.0  ## abaixo desta altura de tela a tela fica compacta


## Tema local para telas baixas: mesmas texturas, fonte 14 e menos respiro.
static func criar() -> Theme:
	var base := ThemeDB.get_project_theme()
	var tema := Theme.new()
	for tipo: String in ["Button", "BotaoPrimario", "BotaoPerigo"]:
		for estado: String in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
			if not base.has_stylebox(estado, tipo):
				continue
			var caixa := base.get_stylebox(estado, tipo).duplicate() as StyleBox
			caixa.content_margin_left = 8
			caixa.content_margin_right = 8
			caixa.content_margin_top = 3 if estado != "pressed" else 5
			caixa.content_margin_bottom = 7 if estado != "pressed" else 3
			tema.set_stylebox(estado, tipo, caixa)
	for tipo: String in ["Button", "OptionButton", "CheckBox", "LineEdit", "Label"]:
		tema.set_font_size("font_size", tipo, 14)
	var campo := base.get_stylebox("normal", "LineEdit").duplicate() as StyleBox
	campo.content_margin_top = 3
	campo.content_margin_bottom = 3
	tema.set_stylebox("normal", "LineEdit", campo)
	var cabecalho := base.get_stylebox("panel", "Cabecalho").duplicate() as StyleBox
	cabecalho.content_margin_top = 4
	cabecalho.content_margin_bottom = 6
	tema.set_stylebox("panel", "Cabecalho", cabecalho)
	return tema
