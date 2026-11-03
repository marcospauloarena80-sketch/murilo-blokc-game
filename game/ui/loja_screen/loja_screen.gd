class_name LojaScreen
extends CanvasLayer
## Loja do Comerciante (ADR-043): produtos por categoria com ícone, descrição,
## preço, requisito e estoque único. Cada compra pede confirmação, a regra é
## toda de Loja.comprar e o jogo é salvo logo depois. Abre pelo diálogo
## (EventBus.loja_requested). Pilha de telas: "loja".

const TODAS: String = "Todas"
const LADO_ICONE: int = 32

## Troca o salvamento nos testes (sem cena de jogo); vazio = salva pela cena.
var salvador: Callable = Callable()

var _aberto: bool = false
var _titulo: Label
var _categoria: OptionButton
var _lista: VBoxContainer
var _mensagem: Label
var _confirmacao: HBoxContainer
var _texto_confirmacao: Label
var _pedido: Dictionary = {}  ## {"item": id, "quantidade": n}


func _ready() -> void:
	visible = false
	layer = 10
	_montar()
	EventBus.loja_requested.connect(abrir)


func abrir() -> void:
	_aberto = true
	visible = true
	_confirmacao.visible = false
	_mensagem.text = ""
	GameState.abrir_tela("loja")
	atualizar()


func fechar_tela() -> void:
	if not _aberto:
		return
	_aberto = false
	visible = false
	GameState.fechar_tela("loja")


func esta_aberta() -> bool:
	return _aberto


func pedir_compra(item_id: String, quantidade: int) -> void:
	var motivo := Loja.motivo_recusa(item_id, quantidade)
	if motivo != "":
		_mensagem.text = motivo
		return
	var def := ItemRegistry.get_item(item_id)
	var preco := int(Loja.produto(item_id)["preco"]) * quantidade
	_pedido = {"item": item_id, "quantidade": quantidade}
	_texto_confirmacao.text = (
		"Comprar %d× %s por %d moedas? (saldo depois: %d)"
		% [quantidade, def.nome, preco, GameState.moedas - preco]
	)
	_confirmacao.visible = true


func confirmar_compra() -> void:
	_confirmacao.visible = false
	if _pedido.is_empty():
		return
	var item_id := String(_pedido["item"])
	var quantidade := int(_pedido["quantidade"])
	_pedido = {}  ## um clique a mais não compra de novo
	var motivo := Loja.comprar(item_id, quantidade)
	if motivo == "":
		_mensagem.text = "Comprou %d× %s." % [quantidade, ItemRegistry.get_item(item_id).nome]
		_salvar()
	else:
		_mensagem.text = motivo
	atualizar()


func cancelar_compra() -> void:
	_pedido = {}
	_confirmacao.visible = false
	_mensagem.text = "Compra cancelada."


func _salvar() -> void:
	if salvador.is_valid():
		salvador.call()
	elif get_tree() != null and get_tree().current_scene != null:
		SaveManager.salvar_pela_cena(get_tree().current_scene)


func atualizar() -> void:
	for filho in _lista.get_children():
		_lista.remove_child(filho)
		filho.queue_free()
	_titulo.text = (
		"Loja do Comerciante — %d moedas — %d insígnia(s)"
		% [GameState.moedas, GameState.insignias_conquistadas.size()]
	)
	var categoria := _categoria.get_item_text(maxi(0, _categoria.selected))
	for produto: Dictionary in Loja.produtos():
		var def := ItemRegistry.get_item(String(produto["item"]))
		if categoria != TODAS and def.categoria() != categoria:
			continue
		_lista.add_child(_linha(produto, def))


func _linha(produto: Dictionary, def: ItemDef) -> HBoxContainer:
	var linha := HBoxContainer.new()
	linha.name = "Produto_" + def.id
	linha.add_child(SlotItem.icone_solto(def.id, LADO_ICONE))
	var texto := Label.new()
	texto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var detalhes: Array[String] = ["%d moedas" % int(produto["preco"]), def.categoria()]
	if int(produto["insignias"]) > 0:
		detalhes.append("requer %d insígnia(s)" % int(produto["insignias"]))
	var resta := Loja.restante(def.id)
	if resta >= 0:
		detalhes.append("restam %d" % resta)
	detalhes.append("você tem %d" % Bolsa.contar(def.id))
	texto.text = (
		"%s — %s\n%s"
		% [def.nome, def.descricao_completa(), " · ".join(PackedStringArray(detalhes))]
	)
	linha.add_child(texto)
	for quantidade: int in [1, 5]:
		if quantidade > 1 and resta >= 0:
			continue
		var botao := Button.new()
		botao.name = "Comprar%d" % quantidade
		botao.text = "Comprar %d" % quantidade
		var motivo := Loja.motivo_recusa(def.id, quantidade)
		botao.disabled = motivo != ""
		botao.tooltip_text = motivo
		botao.pressed.connect(pedir_compra.bind(def.id, quantidade))
		linha.add_child(botao)
	return linha


func _montar() -> void:
	var fundo := ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.6)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var painel := PanelContainer.new()
	painel.set_anchors_preset(Control.PRESET_FULL_RECT)
	painel.offset_left = 60
	painel.offset_top = 30
	painel.offset_right = -60
	painel.offset_bottom = -30
	fundo.add_child(painel)
	var vbox := VBoxContainer.new()
	painel.add_child(vbox)
	_titulo = Label.new()
	_titulo.add_theme_font_size_override("font_size", 22)
	vbox.add_child(_titulo)
	_categoria = OptionButton.new()
	_categoria.name = "Categoria"
	_categoria.add_item(TODAS)
	for categoria: String in ItemDef.CATEGORIAS:
		_categoria.add_item(categoria)
	_categoria.item_selected.connect(func(_i: int) -> void: atualizar())
	vbox.add_child(_categoria)
	var rolagem := ScrollContainer.new()
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(rolagem)
	_lista = VBoxContainer.new()
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolagem.add_child(_lista)
	_mensagem = Label.new()
	_mensagem.name = "Mensagem"
	_mensagem.modulate = Color(1.0, 0.9, 0.5)
	vbox.add_child(_mensagem)
	_confirmacao = HBoxContainer.new()
	_confirmacao.name = "Confirmacao"
	_confirmacao.visible = false
	_texto_confirmacao = Label.new()
	_texto_confirmacao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_confirmacao.add_child(_texto_confirmacao)
	var sim := Button.new()
	sim.name = "BotaoConfirmar"
	sim.text = "Confirmar"
	sim.pressed.connect(confirmar_compra)
	_confirmacao.add_child(sim)
	var nao := Button.new()
	nao.text = "Cancelar"
	nao.pressed.connect(cancelar_compra)
	_confirmacao.add_child(nao)
	vbox.add_child(_confirmacao)
	var fechar := Button.new()
	fechar.name = "BotaoFechar"
	fechar.text = "Fechar"
	fechar.pressed.connect(fechar_tela)
	vbox.add_child(fechar)
