@tool
extends EditorScenePostImport
## Pós-importação dos GLB de Pokémon: o glTF não guarda "loop", então lê <nome>_registro.json
## (gerado por tools/pokemon/converter_modelos.js, ao lado do .glb) e marca as animações em loop.
## Usar _subresources no .import com loop_mode por animação faz o Godot expandir 256 "slices" por
## animação no .import (MB por modelo) — por isso este script.


func _post_import(scene: Node) -> Object:
	var fonte := get_source_file()
	var caminho := fonte.get_basename() + "_registro.json"
	if not FileAccess.file_exists(caminho):
		push_warning("pos_import: sem registro " + caminho)
		return scene
	var registro: Variant = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	if typeof(registro) != TYPE_DICTIONARY:
		return scene
	var loops: Dictionary = {}
	for a: Dictionary in registro.get("animacoes", []):
		loops[a["nome"]] = bool(a.get("loop", false))
	for animador: AnimationPlayer in scene.find_children("*", "AnimationPlayer", true, false):
		for nome: StringName in animador.get_animation_list():
			if loops.get(String(nome), false):
				animador.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
	return scene
