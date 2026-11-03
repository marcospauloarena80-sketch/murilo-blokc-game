extends GutTest
## Custo de uma passada do minimapa (Missão 3): sem cache (cada coluna varrida
## de cima para baixo) e com a cor guardada. Fora da suíte; rodar com
## -gdir=res://tools/bench -gselect=test_bench_minimapa.


func test_passada_com_e_sem_cache() -> void:
	var cm := ChunkManager.new()
	cm.world_seed = 12345
	add_child_autofree(cm)
	var espera := 0
	while not cm.area_pronta and espera < 3000:
		await get_tree().process_frame
		espera += 1
	var mapa := Minimapa.new()
	add_child_autofree(mapa)
	mapa.centro_forcado = Vector2i(64, 64)
	var t0 := Time.get_ticks_usec()
	mapa.atualizar_completo()
	var sem_cache := (Time.get_ticks_usec() - t0) / 1000.0
	t0 = Time.get_ticks_usec()
	mapa.iniciar_passada()
	mapa._calcular_linhas(Minimapa.LADO_TEXTURA)
	var com_cache := (Time.get_ticks_usec() - t0) / 1000.0
	print(
		(
			(
				"BENCH minimapa passada_inteira sem_cache_ms=%.2f com_cache_ms=%.2f"
				+ " por_quadro_sem=%.2f por_quadro_com=%.2f"
			)
			% [sem_cache, com_cache, sem_cache / 4.0, com_cache / 4.0]
		)
	)
	assert_lt(com_cache, sem_cache)
