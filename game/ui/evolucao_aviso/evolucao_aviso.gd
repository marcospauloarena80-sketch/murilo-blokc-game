class_name EvolucaoAviso
extends CanvasLayer
## Aviso de evolução: quando um Pokémon pode evoluir por nível ou amizade (com
## as 10 batalhas selvagens completas) a evolução NÃO acontece sozinha. Este
## cartão pergunta "Evoluir" ou "Ainda não". "Ainda não" só adia: o aviso volta
## no próximo gatilho (fim de batalha, Doce Raro, Poção) e o botão "Evoluir"
## fica na ficha do Laboratório. Vários avisos seguidos entram em fila; durante
## uma batalha o aviso espera ela acabar. Entra na pilha como "evolucao".

const ID_TELA: String = "evolucao"
const LARGURA: float = 340.0

var _fila: Array = []  ## [{"instancia": CreatureInstance, "destino": String}]
var _aberto: bool = false
var _raiz: Control
var _texto: Label
var _detalhe: Label
var _retrato: TextureRect
var _botao_evoluir: Button
var _botao_depois: Button


func _ready() -> void:
	layer = 30
	visible = false
	_montar()
	EventBus.evolucao_oferecida.connect(_ao_oferecer)
	EventBus.battle_ended.connect(_tentar_mostrar)


func _montar() -> void:
	_raiz = Control.new()
	_raiz.name = "Raiz"
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_raiz)
	var painel := PanelContainer.new()
	painel.name = "Cartao"
	painel.custom_minimum_size.x = LARGURA
	painel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	painel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	painel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	painel.offset_bottom = -96.0
	_raiz.add_child(painel)
	var margem := MarginContainer.new()
	for lado: String in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 12)
	painel.add_child(margem)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 8)
	margem.add_child(coluna)
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 10)
	coluna.add_child(topo)
	_retrato = EstiloMurilo.imagem(null, 56.0, "Retrato")
	topo.add_child(_retrato)
	var textos := VBoxContainer.new()
	textos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(textos)
	_texto = Label.new()
	_texto.name = "Texto"
	_texto.theme_type_variation = &"Subtitulo"
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	textos.add_child(_texto)
	_detalhe = Label.new()
	_detalhe.name = "Detalhe"
	_detalhe.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	textos.add_child(_detalhe)
	var botoes := HBoxContainer.new()
	botoes.add_theme_constant_override("separation", 8)
	coluna.add_child(botoes)
	_botao_evoluir = Button.new()
	_botao_evoluir.name = "BotaoEvoluir"
	_botao_evoluir.text = "Evoluir"
	_botao_evoluir.theme_type_variation = &"BotaoPrimario"
	_botao_evoluir.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_botao_evoluir.pressed.connect(aceitar_atual)
	botoes.add_child(_botao_evoluir)
	_botao_depois = Button.new()
	_botao_depois.name = "BotaoDepois"
	_botao_depois.text = "Ainda não"
	_botao_depois.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_botao_depois.pressed.connect(adiar_atual)
	botoes.add_child(_botao_depois)


func _ao_oferecer(instancia: RefCounted, destino: String) -> void:
	for pedido: Dictionary in _fila:
		if pedido["instancia"] == instancia:
			return  ## já está esperando resposta
	_fila.append({"instancia": instancia, "destino": destino})
	_tentar_mostrar()


func _tentar_mostrar() -> void:
	if _aberto or _fila.is_empty() or GameState.telas_abertas.has("batalha"):
		return
	var pedido: Dictionary = _fila[0]
	var instancia := pedido["instancia"] as CreatureInstance
	var destino := String(pedido["destino"])
	var def_destino := CreatureRegistry.get_creature(destino)
	if instancia == null or def_destino == null or instancia.evolucao_pendente() != destino:
		_fila.pop_front()  ## deixou de valer (soltou, trocou item, impediu)
		_tentar_mostrar()
		return
	_aberto = true
	_texto.text = "%s pode evoluir!" % instancia.nome_exibido()
	_detalhe.text = (
		"%s vai virar %s. Deseja evoluir agora?" % [instancia.especie_def().nome, def_destino.nome]
	)
	_retrato.texture = EstiloMurilo.miniatura_pokemon(instancia.especie_id)
	visible = true
	GameState.abrir_tela(ID_TELA)


## Há um cartão na tela esperando resposta.
func aberto() -> bool:
	return _aberto


## Quantos pedidos esperam (o da tela e os da fila).
func pendentes() -> int:
	return _fila.size()


func texto_atual() -> String:
	return _texto.text


func aceitar_atual() -> void:
	if not _aberto:
		return
	var pedido: Dictionary = _fila.pop_front()
	ContadorEvolucao.aceitar(pedido["instancia"] as CreatureInstance, String(pedido["destino"]))
	_fechar()


func adiar_atual() -> void:
	if not _aberto:
		return
	var pedido: Dictionary = _fila.pop_front()
	var nome := (pedido["instancia"] as CreatureInstance).nome_exibido()
	EventBus.aviso.emit("%s continua como está. Dá para evoluir depois, no Laboratório." % nome)
	_fechar()


func _fechar() -> void:
	_aberto = false
	visible = false
	GameState.fechar_tela(ID_TELA)
	_tentar_mostrar()
