class_name LojaScreen
extends CanvasLayer
## Loja do Comerciante (ADR-043): produtos por categoria com ícone, descrição,
## preço, requisito e estoque único. Cada compra pede confirmação, a regra é
## toda de Loja.comprar e o jogo é salvo logo depois. Abre pelo diálogo
## (EventBus.loja_requested). Pilha de telas: "loja".
## Abas Itens / Roupas / Acessórios (D16, W15): as duas últimas vendem as peças
## do Guarda-roupa da loja do ginásio atual (LojaRoupas explica a escolha),
## com seletor dos ginásios já liberados; regra toda em LojaRoupas.comprar.

const TODAS: String = "Todas"
## Título quando quem abre não dá nome à loja (o Comerciante do vilarejo).
const NOME_PADRAO: String = "Loja do Comerciante"
const LADO_ICONE: int = 32
## Abaixo desta largura de tela os botões de compra vão para baixo do texto.
const LARGURA_ESTREITA: float = 600.0
const ABAS: Array[String] = ["Itens", "Roupas", "Acessórios"]
const COR_SELO_NEUTRO := Color("6b7685")
const COR_SELO_INSIGNIA := Color("b0479f")
const COR_SELO_ESTOQUE := Color("d9822b")
const COR_SELO_TEM := Color("3a86ff")

## Troca o salvamento nos testes (sem cena de jogo); vazio = salva pela cena.
var salvador: Callable = Callable()

var _aberto: bool = false
var _nome: String = NOME_PADRAO
var _painel: PanelContainer
var _titulo: Label
var _categoria: OptionButton
var _lista: VBoxContainer
var _mensagem: Label
var _confirmacao: HBoxContainer
var _texto_confirmacao: Label
var _pedido: Dictionary = {}  ## {"item": id, "quantidade": n} ou {"peca": id, "tipo": t}
var _abas: TabBar
var _ginasio: OptionButton
var _tipo_roupas: String = CatalogoGinasios.PRIMEIRO
var _saldo: Label  ## texto do selo de moedas no cabeçalho
var _tema_compacto: Theme


func _ready() -> void:
	visible = false
	layer = 10
	_montar()
	EventBus.loja_requested.connect(abrir)
	get_viewport().size_changed.connect(_ao_mudar_tela)


func abrir(nome_da_loja: String = "") -> void:
	_nome = nome_da_loja if nome_da_loja != "" else NOME_PADRAO
	_aberto = true
	visible = true
	_confirmacao.visible = false
	_mensagem.text = ""
	GameState.abrir_tela("loja")
	_preencher_ginasios()
	_caber_na_tela()
	atualizar()
	EstiloMurilo.entrar(_painel)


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


func pedir_compra_peca(id: String) -> void:
	var motivo := LojaRoupas.motivo_recusa(_tipo_roupas, id)
	if motivo != "":
		_mensagem.text = motivo
		return
	var preco := int(GuardaRoupa.peca(id)["preco"])
	_pedido = {"peca": id, "tipo": _tipo_roupas}
	_texto_confirmacao.text = (
		"Comprar %s por %d moedas? (saldo depois: %d)"
		% [GuardaRoupa.peca(id)["nome"], preco, GameState.moedas - preco]
	)
	_confirmacao.visible = true


func confirmar_compra() -> void:
	_confirmacao.visible = false
	if _pedido.is_empty():
		return
	if _pedido.has("peca"):
		_confirmar_peca()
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


func _confirmar_peca() -> void:
	var id := String(_pedido["peca"])
	var motivo := LojaRoupas.comprar(String(_pedido["tipo"]), id)
	_pedido = {}
	if motivo == "":
		_mensagem.text = (
			"Comprou %s. Vista no Guarda-roupa do Laboratório." % GuardaRoupa.peca(id)["nome"]
		)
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
	_titulo.text = "%s — %d insígnia(s)" % [_nome, GameState.insignias_conquistadas.size()]
	_saldo.text = "%d moedas" % GameState.moedas
	var aba := _abas.current_tab
	_categoria.visible = aba == 0
	_ginasio.visible = aba != 0
	if aba != 0:
		_listar_pecas(LojaRoupas.SLOTS_ROUPAS if aba == 1 else LojaRoupas.SLOTS_ACESSORIOS)
		return
	var categoria := _categoria.get_item_text(maxi(0, _categoria.selected))
	for produto: Dictionary in Loja.produtos():
		var def := ItemRegistry.get_item(String(produto["item"]))
		if categoria != TODAS and def.categoria() != categoria:
			continue
		_lista.add_child(_linha(produto, def))


## Cartão do produto: ícone num slot, nome, descrição, selos (preço,
## categoria, requisito, estoque, quanto tem) e os botões de compra.
func _linha(produto: Dictionary, def: ItemDef) -> PanelContainer:
	var resta := Loja.restante(def.id)
	var selos: Array[Control] = [
		_preco(int(produto["preco"])), _chip(def.categoria(), COR_SELO_NEUTRO)
	]
	if int(produto["insignias"]) > 0:
		selos.append(_chip("requer %d insígnia(s)" % int(produto["insignias"]), COR_SELO_INSIGNIA))
	if resta >= 0:
		selos.append(_chip("restam %d" % resta, COR_SELO_ESTOQUE))
	selos.append(_chip("você tem %d" % Bolsa.contar(def.id), COR_SELO_TEM))
	var botoes: Array[Button] = []
	for quantidade: int in [1, 5]:
		if quantidade > 1 and resta >= 0:
			continue
		var botao := Button.new()
		botao.name = "Comprar%d" % quantidade
		botao.text = "Comprar %d" % quantidade
		botao.theme_type_variation = &"BotaoPrimario"
		var motivo := Loja.motivo_recusa(def.id, quantidade)
		botao.disabled = motivo != ""
		botao.tooltip_text = motivo
		botao.pressed.connect(pedir_compra.bind(def.id, quantidade))
		botoes.append(botao)
	var icone := SlotItem.icone_solto(def.id, LADO_ICONE)
	return _cartao("Produto_" + def.id, icone, def.nome, def.descricao_completa(), selos, botoes)


## Montagem comum dos cartões de item e de peça. Auditoria GN-01: no celular
## em pé, com os botões ao lado, o texto ficava espremido em ~70 px; em tela
## estreita os botões vão para baixo dele.
func _cartao(
	nome: String,
	icone: Control,
	titulo: String,
	descricao: String,
	selos: Array[Control],
	botoes: Array[Button]
) -> PanelContainer:
	var cartao := PanelContainer.new()
	cartao.name = nome
	cartao.theme_type_variation = &"Cartao"
	var linha := BoxContainer.new()
	linha.add_theme_constant_override("separation", 10)
	cartao.add_child(linha)
	var topo: BoxContainer = linha
	var caixa_botoes: BoxContainer = linha
	if get_viewport().get_visible_rect().size.x < LARGURA_ESTREITA:
		linha.vertical = true
		topo = HBoxContainer.new()
		topo.add_theme_constant_override("separation", 10)
		caixa_botoes = HBoxContainer.new()
		caixa_botoes.alignment = BoxContainer.ALIGNMENT_END
		linha.add_child(topo)
		linha.add_child(caixa_botoes)
	var moldura := PanelContainer.new()
	moldura.name = "MolduraIcone"
	moldura.add_theme_stylebox_override(
		"panel", ThemeDB.get_project_theme().get_stylebox("normal", "Slot")
	)
	moldura.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	moldura.add_child(icone)
	topo.add_child(moldura)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 2)
	topo.add_child(info)
	var texto := Label.new()
	texto.name = "Nome"
	texto.text = titulo
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.add_theme_color_override("font_color", EstiloMurilo.CREME)
	texto.add_theme_font_size_override("font_size", 17)
	info.add_child(texto)
	var desc := Label.new()
	desc.name = "Descricao"
	desc.text = descricao
	desc.theme_type_variation = &"Legenda"
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(desc)
	var chips := HFlowContainer.new()
	chips.name = "Selos"
	chips.add_theme_constant_override("h_separation", 6)
	chips.add_theme_constant_override("v_separation", 4)
	for selo: Control in selos:
		chips.add_child(selo)
	info.add_child(chips)
	for botao: Button in botoes:
		botao.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		caixa_botoes.add_child(botao)
	return cartao


func _chip(texto: String, cor: Color) -> PanelContainer:
	return EstiloMurilo.selo(texto, cor)


## Preço: moedinha de pixel + valor dourado.
func _preco(valor: int) -> HBoxContainer:
	var caixa := HBoxContainer.new()
	caixa.name = "Preco"
	caixa.add_theme_constant_override("separation", 4)
	caixa.add_child(EstiloMurilo.imagem(EstiloMurilo.icone("moeda"), 18.0))
	var rotulo := Label.new()
	rotulo.text = "%d" % valor
	rotulo.add_theme_color_override("font_color", EstiloMurilo.COR_MOEDA)
	rotulo.add_theme_font_size_override("font_size", 16)
	caixa.add_child(rotulo)
	return caixa


func _listar_pecas(slots: Array[String]) -> void:
	if not LojaRoupas.jogavel(_tipo_roupas):
		var aviso := Label.new()
		aviso.name = "EmProducao"
		aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		aviso.text = (
			"%s: peças em produção. Volte em uma próxima versão!"
			% LojaRoupas.catalogo(_tipo_roupas).get("nome", "Loja do ginásio")
		)
		_lista.add_child(aviso)
		return
	for produto: Dictionary in LojaRoupas.produtos(_tipo_roupas, slots):
		_lista.add_child(_linha_peca(produto))


func _linha_peca(produto: Dictionary) -> PanelContainer:
	var id := String(produto["peca"])
	var peca := GuardaRoupa.peca(id)
	var selos: Array[Control] = [
		_preco(int(produto["preco"])),
		_chip(String(GuardaRoupa.NOMES_SLOT[peca["slot"]]), COR_SELO_NEUTRO)
	]
	if int(produto["insignias"]) > 0:
		selos.append(_chip("requer %d insígnia(s)" % int(produto["insignias"]), COR_SELO_INSIGNIA))
	if bool(produto["requer_insignia_do_ginasio"]):
		selos.append(
			_chip(
				"requer a %s" % CatalogoGinasios.nome_da_insignia(_tipo_roupas), COR_SELO_INSIGNIA
			)
		)
	if GameState.aparencia_atual.guarda_roupa.possui(id):
		selos.append(_chip("já é sua", EstiloMurilo.COR_VIDA_ALTA))
	var botao := Button.new()
	botao.name = "Comprar"
	botao.text = "Comprar"
	botao.theme_type_variation = &"BotaoPrimario"
	botao.size_flags_horizontal = Control.SIZE_SHRINK_END
	var motivo := LojaRoupas.motivo_recusa(_tipo_roupas, id)
	botao.disabled = motivo != ""
	botao.tooltip_text = motivo
	botao.pressed.connect(pedir_compra_peca.bind(id))
	var icone := EstiloMurilo.imagem(EstiloMurilo.icone("camisa"), LADO_ICONE)
	return _cartao(
		"Peca_" + id, icone, String(peca["nome"]), String(peca["descricao"]), selos, [botao]
	)


## Ginásios liberados no seletor das abas de roupas; começa no atual.
func _preencher_ginasios() -> void:
	_ginasio.clear()
	var liberados := LojaRoupas.ginasios_liberados()
	_tipo_roupas = LojaRoupas.ginasio_atual()
	for tipo: String in liberados:
		_ginasio.add_item(String(LojaRoupas.catalogo(tipo).get("nome", TabelaTipos.nome(tipo))))
		_ginasio.set_item_metadata(_ginasio.item_count - 1, tipo)
	_ginasio.select(liberados.find(_tipo_roupas))


func _ao_escolher_ginasio(indice: int) -> void:
	_tipo_roupas = String(_ginasio.get_item_metadata(indice))
	atualizar()


func _montar() -> void:
	var fundo := ColorRect.new()
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	EstiloMurilo.desfocar_fundo(fundo)
	add_child(fundo)
	_painel = PanelContainer.new()
	_painel.name = "Painel"
	_painel.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.add_child(_painel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	_painel.add_child(vbox)
	var placa := EstiloMurilo.cabecalho("", "loja")
	vbox.add_child(placa)
	_titulo = placa.get_node("Linha/Texto") as Label
	_titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var saldo := HBoxContainer.new()
	saldo.name = "Saldo"
	saldo.add_theme_constant_override("separation", 4)
	saldo.add_child(EstiloMurilo.imagem(EstiloMurilo.icone("moeda"), 24.0))
	var selo_saldo := EstiloMurilo.selo("", EstiloMurilo.COR_MOEDA, "SeloMoedas")
	_saldo = selo_saldo.get_node("Texto") as Label
	_saldo.add_theme_color_override("font_color", Color("2a1a00"))
	_saldo.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.5))
	_saldo.add_theme_constant_override("outline_size", 2)
	_saldo.add_theme_font_size_override("font_size", 15)
	saldo.add_child(selo_saldo)
	placa.get_node("Linha").add_child(saldo)
	_abas = TabBar.new()
	_abas.name = "Abas"
	for nome_aba: String in ABAS:
		_abas.add_tab(nome_aba)
	_abas.tab_changed.connect(func(_i: int) -> void: atualizar())
	vbox.add_child(_abas)
	_ginasio = OptionButton.new()
	_ginasio.name = "Ginasio"
	_ginasio.visible = false
	_ginasio.item_selected.connect(_ao_escolher_ginasio)
	vbox.add_child(_ginasio)
	_categoria = OptionButton.new()
	_categoria.name = "Categoria"
	_categoria.add_item(TODAS)
	for categoria: String in ItemDef.CATEGORIAS:
		_categoria.add_item(categoria)
	_categoria.item_selected.connect(func(_i: int) -> void: atualizar())
	vbox.add_child(_categoria)
	var rolagem := ScrollContainer.new()
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(rolagem)
	_lista = VBoxContainer.new()
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("separation", 6)
	rolagem.add_child(_lista)
	_mensagem = Label.new()
	_mensagem.name = "Mensagem"
	_mensagem.modulate = Color(1.0, 0.9, 0.5)
	_mensagem.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_mensagem)
	_confirmacao = HBoxContainer.new()
	_confirmacao.name = "Confirmacao"
	_confirmacao.visible = false
	_texto_confirmacao = Label.new()
	_texto_confirmacao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_texto_confirmacao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_confirmacao.add_child(_texto_confirmacao)
	var sim := Button.new()
	sim.name = "BotaoConfirmar"
	sim.text = "Confirmar"
	sim.theme_type_variation = &"BotaoPrimario"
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


## Girar o aparelho com a loja aberta refaz margens e linhas.
func _ao_mudar_tela() -> void:
	_caber_na_tela()
	if _aberto:
		atualizar()


## Auditoria do Ginásio Normal GN-01 (05/nov/2026): no celular em pé as
## margens fixas de 60 e 30 e os textos sem quebra de linha empurravam o painel
## para fora da tela e o Confirmar sumia. Margem proporcional à tela; no
## desktop (1920x1080) continua 60 e 30.
func _caber_na_tela() -> void:
	var tela := get_viewport().get_visible_rect().size
	var margem := Vector2(clampf(tela.x * 0.05, 8.0, 60.0), clampf(tela.y * 0.03, 8.0, 30.0))
	_painel.offset_left = margem.x
	_painel.offset_top = margem.y
	_painel.offset_right = -margem.x
	_painel.offset_bottom = -margem.y
	var compacta := tela.y < TemaCompacto.ALTURA
	if compacta and _tema_compacto == null:
		_tema_compacto = TemaCompacto.criar()
	_painel.theme = _tema_compacto if compacta else null
	_titulo.add_theme_font_size_override("font_size", 16 if compacta else 22)
