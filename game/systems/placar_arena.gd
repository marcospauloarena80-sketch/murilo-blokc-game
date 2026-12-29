class_name PlacarArena
extends Node3D
## Placar dos telões da arena monumental (ADR-055): texto nas linhas de baixo
## de cada telão, só com dados reais do jogo. Fora de batalha mostra o líder,
## o tamanho da equipe dele e o progresso no ginásio (treinadores vencidos,
## desafio liberado ou insígnia conquistada); com a batalha do líder aberta no
## campo, os Pokémon em campo e quantos ainda lutam de cada lado.

const GRUPO: String = "placar_arena"
## Linhas de 1 bloco no telão (o painel tem 13 de largura).
const PIXEL: float = 0.025
const FONTE: int = 36
const LARGURA_PX: int = 500

var tipo: String = ""
var arena_id: String = ""
var em_batalha: bool = false
var _labels: Array[Label3D] = []


func _ready() -> void:
	add_to_group(GRUPO)


## Um Label3D por telão, na frente da tela, virado para dentro da arena.
func configurar(tipo_ginasio: String, arena: String, telas: Array[Transform3D]) -> void:
	tipo = tipo_ginasio
	arena_id = arena
	for tela: Transform3D in telas:
		var label := Label3D.new()
		label.transform = tela
		label.pixel_size = PIXEL
		label.font_size = FONTE
		label.outline_size = 10
		label.modulate = Color(0.93, 0.98, 1.0)
		label.outline_modulate = Color(0.04, 0.12, 0.32)
		label.width = LARGURA_PX
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.double_sided = false
		add_child(label)
		_labels.append(label)
	mostrar_progresso()


func texto() -> String:
	return _labels[0].text if not _labels.is_empty() else ""


func mostrar_progresso() -> void:
	if em_batalha:
		return
	_escrever(texto_do_progresso(tipo, arena_id))


func mostrar_batalha(
	jogador: CreatureInstance, oponente: CreatureInstance, restam: Vector2i
) -> void:
	em_batalha = true
	var nomes := "%s  ×  %s" % [jogador.nome_exibido(), oponente.nome_exibido()]
	_escrever("%s\nEM CAMPO  %d  ×  %d" % [nomes.to_upper(), restam.x, restam.y])


func encerrar_batalha() -> void:
	em_batalha = false
	mostrar_progresso()


## Progresso real no ginásio do líder de "arena".
static func texto_do_progresso(tipo_ginasio: String, arena: String) -> String:
	var def := ArenaRegistry.get_arena(arena)
	if def == null:
		return ""
	var titulo := "%s · %d POKÉMON" % [def.guardiao_nome.to_upper(), def.equipe.size()]
	var campanha := GameState.campanha
	if campanha.ginasios_vencidos.has(tipo_ginasio):
		return titulo + "\nINSÍGNIA CONQUISTADA"
	var total := CatalogoGinasios.intermediarios(tipo_ginasio).size()
	var faltam := campanha.intermediarios_pendentes(tipo_ginasio).size()
	if faltam == 0:
		return titulo + "\nDESAFIO LIBERADO"
	return titulo + "\nTREINADORES %d/%d" % [total - faltam, total]


func _escrever(t: String) -> void:
	for label: Label3D in _labels:
		label.text = t
