extends Node
## Prancha da Pokédex (W17, plano §10.4): abre a CadernoScreen de verdade com um progresso de
## exemplo e salva grade, zona e detalhe em retrato 375×812, celular deitado 812×375 e
## paisagem 1280×720, para avaliar legibilidade, contraste e hierarquia antes de integrar.
## Roda como cena (autoloads) e precisa de renderizador:
##   godot --path . --rendering-driver opengl3 res://tools/prancha_pokedex.tscn -- <pasta>

const TAMANHOS: Array = [
	["retrato", Vector2i(375, 812)],
	["deitado", Vector2i(812, 375)],
	["paisagem", Vector2i(1280, 720)]
]
const QUADROS: int = 12


func _ready() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var args := OS.get_cmdline_user_args()
	var saida: String = (
		args[0] if not args.is_empty() else OS.get_user_data_dir().path_join("prancha_pokedex")
	)
	DirAccess.make_dir_recursive_absolute(saida)
	_progresso_de_exemplo()
	for par: Array in TAMANHOS:
		var visor := SubViewport.new()
		visor.size = par[1]
		visor.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(visor)
		var fundo := ColorRect.new()  ## o mundo atrás da tela
		fundo.color = Color(0.45, 0.62, 0.42)
		fundo.size = Vector2(par[1])
		visor.add_child(fundo)
		var tela := (
			(load("res://ui/caderno_screen/caderno_screen.tscn") as PackedScene).instantiate()
			as CadernoScreen
		)
		visor.add_child(tela)
		tela._abrir()
		tela.mostrar_aba("g1")
		await _salvar(visor, saida.path_join("pokedex_%s_grade.png" % par[0]))
		tela.mostrar_aba("z:water")
		await _salvar(visor, saida.path_join("pokedex_%s_zona.png" % par[0]))
		tela.mostrar_aba("g1")
		tela.abrir_detalhe(6)
		await _salvar(visor, saida.path_join("pokedex_%s_detalhe.png" % par[0]))
		tela.abrir_detalhe(1)
		await _salvar(visor, saida.path_join("pokedex_%s_detalhe2.png" % par[0]))
		(tela.detalhe().get_child(0) as ScrollContainer).scroll_vertical = 100000
		await _salvar(visor, saida.path_join("pokedex_%s_detalhe2_fim.png" % par[0]))
		tela._fechar()
		visor.queue_free()
	get_tree().quit()


func _salvar(visor: SubViewport, caminho: String) -> void:
	for i in QUADROS:
		await get_tree().process_frame
	visor.get_texture().get_image().save_png(caminho)
	print("PRANCHA ", caminho)


## Geração I meio vista, alguns capturados, Charizard Mega vista e dois exemplares na equipe.
func _progresso_de_exemplo() -> void:
	GameState.reiniciar_para_novo_jogo()
	for num in range(1, 152):
		if num % 3 != 0 or num <= 9:
			CadernoRegistro.registrar_vista(IndicePokedex.id_base(num))
		if num % 4 == 1 or num == 6:
			CadernoRegistro.registrar_capturada(IndicePokedex.id_base(num))
	CadernoRegistro.registrar_vista("charizard_mega_x")
	for id: String in ["vaporeon", "lapras", "staryu"]:
		CadernoRegistro.registrar_vista(id)
	var bulba := CreatureInstance.new("bulbasaur", 14)
	bulba.batalhas_selvagens = 7
	var ivy := CreatureInstance.new("bulbasaur", 16)
	ivy.batalhas_selvagens = 10
	GameState.equipe_cubelins = [bulba, ivy] as Array[CreatureInstance]
