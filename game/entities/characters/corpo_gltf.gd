class_name CorpoGltf
extends Node3D
## Corpo de NPC vindo de um GLB gerado pelo pipeline Blockbench (ADR-058:
## Marina, Rafael, Helena e André). Instancia a cena importada do GLB com os
## pés em y 0 do NPC (o Npc põe o Corpo em 0,95), toca "idle" em laço e expõe
## o mesmo contrato dos outros corpos: aplicar_aparencia (sem efeito: as cores
## estão na textura), definir_faixa (só guarda, como no Theo) e
## definir_expressao (troca a linha da textura do rosto por uv1_offset).
## tocar(nome) toca qualquer animação do GLB (idle, walk, greet, confident,
## surprised); as que não estão em ANIMACOES_EM_LACO tocam uma vez e voltam ao idle.
## reagir(humor) junta animação e expressão para as situações do jogo (HUMORES).

## Pés do GLB em 0; o Npc coloca este nó em ALTURA_PIVO.
const ALTURA_PIVO: float = 0.95
const ANIMACOES_EM_LACO: PackedStringArray = ["idle", "walk"]
const ANIMACAO_REPOUSO: String = "idle"
## O gerador exporta o atlas como material_0 e o rosto como material_1.
const MATERIAL_ROSTO: String = "material_1"
## Linhas de 32 px numa textura de 256: uma expressão a cada 1/8 da altura.
const PASSO_EXPRESSAO: float = 1.0 / 8.0
## Reações do NPC às situações do jogo (NPCS-ACABAMENTO): humor -> [animação do
## GLB, expressões candidatas]. Cada personagem tem nomes próprios de expressão;
## vale a primeira candidata que ele tiver. "saudacao" usa a 2ª da lista (ADR-059).
## Não há animação "happy" no esqueleto: "feliz" acena (greet) com cara feliz.
const HUMORES: Dictionary = {
	"saudacao": ["greet", []],
	"confiante":
	[
		"confident",
		[
			"confiante",
			"determinado",
			"determinada",
			"firme",
			"focado",
			"concentrado",
			"motivador",
			"serio",
			"seria",
		]
	],
	"surpreso": ["surprised", ["surpreso", "surpresa"]],
	"feliz":
	[
		"greet",
		[
			"feliz",
			"alegre",
			"sorriso",
			"animado",
			"animada",
			"satisfeito",
			"orgulhoso",
			"orgulhosa",
			"carinhosa",
			"aliviada",
		]
	],
}

@export_file("*.glb") var modelo: String = ""
## Nomes das expressões na ordem das linhas da textura do rosto.
@export var expressoes: PackedStringArray = ["normal"]

var cor_faixa: Color = Color.TRANSPARENT
var expressao: String = "normal"

var _instancia: Node3D
var _animador: AnimationPlayer
var _rosto: StandardMaterial3D
var _reacao_atual: int = 0  ## invalida o retorno ao "normal" de reações antigas


func _ready() -> void:
	if modelo == "" or _instancia != null:
		return
	_instancia = (load(modelo) as PackedScene).instantiate() as Node3D
	_instancia.name = "Modelo"
	_instancia.position = Vector3(0.0, -ALTURA_PIVO, 0.0)
	add_child(_instancia)
	_animador = (
		_instancia.find_children("*", "AnimationPlayer", true, false).pop_front() as AnimationPlayer
	)
	if _animador != null:
		for nome in ANIMACOES_EM_LACO:
			if _animador.has_animation(nome):
				_animador.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
		_animador.animation_finished.connect(_ao_terminar_animacao)
		tocar(ANIMACAO_REPOUSO)
	_rosto = _material_do_rosto()
	definir_expressao(expressao)


func aplicar_aparencia(_aparencia: CharacterAppearance) -> void:
	## As cores da prancha estão na textura; o NpcDef só registra a paleta.
	pass


func definir_faixa(cor: Color) -> void:
	cor_faixa = cor


func definir_expressao(nova: String) -> void:
	var indice := expressoes.find(nova)
	if indice < 0:
		return
	expressao = nova
	if _rosto != null:
		_rosto.uv1_offset = Vector3(0.0, PASSO_EXPRESSAO * indice, 0.0)


func tocar(nome: String) -> void:
	if _animador == null or not _animador.has_animation(nome):
		return
	_animador.play(nome)
	## As de uma vez só voltam ao repouso sozinhas (fila do AnimationPlayer).
	if not ANIMACOES_EM_LACO.has(nome) and nome != ANIMACAO_REPOUSO:
		_animador.queue(ANIMACAO_REPOUSO)


## Toca a reação do humor (animação + expressão). segundos > 0: a expressão
## volta a "normal" depois desse tempo, se nenhuma outra reação veio no meio.
func reagir(humor: String, segundos: float = 0.0) -> void:
	if not HUMORES.has(humor):
		return
	tocar(String(HUMORES[humor][0]))
	var nova := expressao_do_humor(humor)
	if nova != "":
		definir_expressao(nova)
	_reacao_atual += 1
	if segundos > 0.0 and is_inside_tree():
		var esta := _reacao_atual
		get_tree().create_timer(segundos).timeout.connect(
			func() -> void:
				if esta == _reacao_atual:
					definir_expressao("normal")
		)


## Expressão que este personagem usa para o humor ("" se não tiver nenhuma).
func expressao_do_humor(humor: String) -> String:
	if humor == "saudacao":
		return expressoes[1] if expressoes.size() > 1 else ""
	for candidata: String in HUMORES.get(humor, ["", []])[1]:
		if expressoes.has(candidata):
			return candidata
	return ""


func animacoes() -> PackedStringArray:
	if _animador == null:
		return PackedStringArray()
	return _animador.get_animation_list()


func animacao_atual() -> String:
	return _animador.current_animation if _animador != null else ""


func material_do_rosto() -> StandardMaterial3D:
	return _rosto


func _ao_terminar_animacao(_nome: StringName) -> void:
	tocar(ANIMACAO_REPOUSO)


## Cópia própria do material do rosto (o recurso importado é compartilhado
## entre instâncias): fica como override da superfície que o usa.
func _material_do_rosto() -> StandardMaterial3D:
	for no: Node in _instancia.find_children("*", "MeshInstance3D", true, false):
		var malha := no as MeshInstance3D
		if malha.mesh == null:
			continue
		for s in malha.mesh.get_surface_count():
			var material := malha.mesh.surface_get_material(s)
			if material != null and material.resource_name == MATERIAL_ROSTO:
				var copia := material.duplicate() as StandardMaterial3D
				malha.set_surface_override_material(s, copia)
				return copia
	return null
