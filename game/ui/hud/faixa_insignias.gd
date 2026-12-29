class_name FaixaInsignias
extends PanelContainer
## Faixa das 18 insígnias no HUD (pedido 4): "Insígnias N/18", uma ranhura por
## ginásio na ordem da campanha (conquistada = ícone colorido; desbloqueada e
## não vencida = contorno dourado com o ícone apagado; bloqueada = silhueta
## cinza) e o "Próximo desafio". Compacta (telas pequenas) mostra só
## "Insígnias N/18" e "Próximo: Ginásio X". Atualiza no
## EventBus.insignia_conquistada e, a cada meio segundo, se o progresso mudou
## (save carregado, novo jogo).
## UI-DETALHE (08/nov): moldura de pixel do HUD (Hud.caixa_hud), ícone de
## insígnia ao lado da contagem e ranhuras quadradas de pixel.

const LADO_RANHURA: float = 14.0
const SEPARACAO: int = 2
const INTERVALO_SEG: float = 0.5
const COR_PAINEL := Color(0.08, 0.1, 0.16, 0.8)
const COR_BORDA := Color(0.95, 0.78, 0.35)
const COR_DESBLOQUEADA := Color(1.0, 1.0, 1.0, 0.45)
const COR_BLOQUEADA := Color(0.32, 0.32, 0.36, 0.85)

var compacta: bool = false
var _contagem: Label
var _proximo: Label
var _linha: HBoxContainer
var _ranhuras: Array[Panel] = []
var _icones: Array[TextureRect] = []
var _estilos: Dictionary = {}  ## estado -> StyleBoxFlat
var _estados: Array[String] = []
var _tipos: Array[String] = []
var _assinatura: String = ""
var _espera: float = 0.0


func _ready() -> void:
	name = "FaixaInsignias"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", PlacaHotbar.caixa(COR_PAINEL, COR_BORDA, [10, 6, 10, 7]))
	_criar_estilos()
	var coluna := VBoxContainer.new()
	coluna.name = "Coluna"
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_theme_constant_override("separation", 3)
	add_child(coluna)
	var topo := HBoxContainer.new()
	topo.name = "Topo"
	topo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	topo.add_theme_constant_override("separation", 5)
	coluna.add_child(topo)
	topo.add_child(EstiloMurilo.imagem(EstiloMurilo.icone("insignia"), 16.0, "IconeInsignia"))
	_contagem = _novo_label(14, topo)
	_contagem.name = "Contagem"
	_contagem.add_theme_color_override("font_color", COR_BORDA)
	_linha = HBoxContainer.new()
	_linha.name = "Ranhuras"
	_linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_linha.add_theme_constant_override("separation", SEPARACAO)
	coluna.add_child(_linha)
	for i in range(Insignias.tipos().size()):
		_linha.add_child(_nova_ranhura(i))
	_proximo = _novo_label(13, coluna)
	_proximo.name = "Proximo"
	_proximo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	EventBus.insignia_conquistada.connect(_ao_conquistar)
	atualizar()


func _novo_label(tamanho: int, pai: Node) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", tamanho)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	label.add_theme_constant_override("outline_size", 4)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(label)
	return label


func _criar_estilos() -> void:
	var fundos := {
		ProgressoCampanha.CONQUISTADA: [Color(0.2, 0.22, 0.3, 0.9), 0],
		ProgressoCampanha.DESBLOQUEADA: [Color(0.25, 0.2, 0.08, 0.9), 2],
		ProgressoCampanha.BLOQUEADA: [Color(0.06, 0.06, 0.08, 0.9), 0],
	}
	for estado: String in fundos:
		var estilo := StyleBoxFlat.new()  ## quadrada, sem suavizar: ranhura de pixel
		estilo.bg_color = fundos[estado][0]
		estilo.anti_aliasing = false
		estilo.set_border_width_all(maxi(1, int(fundos[estado][1])))
		estilo.border_color = COR_BORDA if int(fundos[estado][1]) > 0 else Color("0b0d12")
		_estilos[estado] = estilo


func _nova_ranhura(indice: int) -> Panel:
	var ranhura := Panel.new()
	ranhura.name = "Ranhura%d" % indice
	ranhura.custom_minimum_size = Vector2(LADO_RANHURA, LADO_RANHURA)
	ranhura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icone := TextureRect.new()
	icone.name = "Icone"
	icone.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ranhura.add_child(icone)
	icone.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ranhuras.append(ranhura)
	_icones.append(icone)
	return ranhura


func definir_compacta(valor: bool) -> void:
	compacta = valor
	_linha.visible = not compacta
	atualizar()


func _process(delta: float) -> void:
	_espera -= delta
	if _espera > 0.0:
		return
	_espera = INTERVALO_SEG
	if _assinatura_atual() != _assinatura:
		atualizar()


func _assinatura_atual() -> String:
	var campanha := GameState.campanha
	var insignias := GameState.insignias_conquistadas
	return "%s|%s|%s" % [campanha.sequencia, campanha.ginasios_vencidos, insignias]


func _ao_conquistar(_arena_id: String) -> void:
	atualizar()


func atualizar() -> void:
	_assinatura = _assinatura_atual()
	var lista := ProgressoCampanha.ranhuras_do_jogo()
	_estados.clear()
	_tipos.clear()
	for i in range(_ranhuras.size()):
		var r: Dictionary = lista[i] if i < lista.size() else {}
		var tipo := String(r.get("tipo", ""))
		var estado := String(r.get("estado", ProgressoCampanha.BLOQUEADA))
		_tipos.append(tipo)
		_estados.append(estado)
		_ranhuras[i].add_theme_stylebox_override("panel", _estilos[estado])
		_ranhuras[i].tooltip_text = (
			"%s (%s)" % [Insignias.nome(tipo), estado] if tipo != "" else ""
		)
		_icones[i].texture = Insignias.textura(tipo) if tipo != "" else null
		_icones[i].modulate = _cor_do_estado(estado)
	var feitas := ProgressoCampanha.conquistadas(lista)
	_contagem.text = "Insígnias %d/%d" % [feitas, lista.size()]
	_proximo.text = ProgressoCampanha.texto_proximo(
		ProgressoCampanha.proximo_desafio(lista), compacta
	)
	var largura := 0.0 if compacta else _ranhuras.size() * (LADO_RANHURA + SEPARACAO) - SEPARACAO
	_proximo.custom_minimum_size.x = largura
	_proximo.autowrap_mode = (
		TextServer.AUTOWRAP_OFF if compacta else TextServer.AUTOWRAP_WORD_SMART
	)
	reset_size()


static func _cor_do_estado(estado: String) -> Color:
	match estado:
		ProgressoCampanha.CONQUISTADA:
			return Color.WHITE
		ProgressoCampanha.DESBLOQUEADA:
			return COR_DESBLOQUEADA
	return COR_BLOQUEADA


func estado_da_ranhura(indice: int) -> String:
	return _estados[indice]


func tipo_da_ranhura(indice: int) -> String:
	return _tipos[indice]


func texto_contagem() -> String:
	return _contagem.text


func texto_proximo() -> String:
	return _proximo.text
