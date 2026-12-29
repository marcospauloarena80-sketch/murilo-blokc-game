extends GutTest
## F-017: ensaio a seco da migração v2 -> v3 (Proposta A) sobre a CÓPIA de um
## save. Não grava nada no save: lê o JSON de ENSAIO_SAVE, roda MigracaoSave
## .v2_para_v3 e a volta v3 -> v2, imprime o relatório (edições, baús, itens e
## pontos por zona, antes e depois; perdas; prédios antigos; ida e volta
## idêntica) e, se ENSAIO_SAIDA existir, grava o v3 migrado nesse arquivo,
## FORA do save. Fora da suíte (res://tools/bench):
##   ENSAIO_SAVE=<copia.json> ENSAIO_SAIDA=<v3.json> godot --headless --path game \
##     -s addons/gut/gut_cmdln.gd -gconfig= -gtest=res://tools/bench/test_ensaio_migracao.gd -gexit
## Nunca aponte para o armazenamento real do navegador: use sempre uma cópia.


func test_ensaio() -> void:
	var entrada := OS.get_environment("ENSAIO_SAVE")
	if entrada == "":
		pending("sem ENSAIO_SAVE")
		return
	var texto := FileAccess.get_file_as_string(entrada)
	var lido: Variant = JSON.parse_string(texto)
	assert_true(lido is Dictionary, "não é um save")
	var dados: Dictionary = lido
	print(
		(
			"ENTRADA %s sha256=%s schema=%s"
			% [entrada.get_file(), texto.sha256_text().left(16), str(dados.get("schema_version"))]
		)
	)
	var r := MigracaoSave.v2_para_v3(dados)
	_imprimir(r)
	assert_true(r["ok"], "migração abortada")
	if not bool(r["ok"]):
		print("RESULTADO: ABORTADA (save antigo mantido)")
		return
	var volta := MigracaoSave.v3_para_v2(r["dados"])
	var igual := _sem_meta(volta["dados"]) == _sem_meta(dados)
	print("VOLTA v3->v2 ok=%s idêntica_ao_original=%s" % [str(volta["ok"]), str(igual)])
	var saida := OS.get_environment("ENSAIO_SAIDA")
	if saida != "":
		var f := FileAccess.open(saida, FileAccess.WRITE)
		f.store_string(JSON.stringify(r["dados"]))
		f.close()
		print("SAIDA v3 gravada em %s" % saida.get_file())
	assert_eq(r["perdas"], 0)
	assert_true(igual)
	print("RESULTADO: %s" % ("OK, zero perdas" if r["perdas"] == 0 and igual else "VERIFICAR"))


func _sem_meta(d: Dictionary) -> Dictionary:
	var c := d.duplicate(true)
	c.erase("migracao_v3")
	c.erase("schema_version")
	return c


func _imprimir(r: Dictionary) -> void:
	var antes: Dictionary = r["antes"]
	var depois: Dictionary = r["depois"]
	print("ZONA | edições antes/depois | quebradas | postas | baús | baús c/ itens | itens")
	for n in range(1, Zonas.ULTIMA_ZONA + 1):
		var a: Dictionary = antes["zonas"][n]
		var d: Dictionary = depois["zonas"][n]
		if a["edicoes"] == 0 and a["baus"] == 0 and d["edicoes"] == 0 and d["baus"] == 0:
			continue
		print(
			(
				"%4d | %d / %d | %d / %d | %d / %d | %d / %d | %d / %d | %d / %d"
				% [
					n,
					a["edicoes"],
					d["edicoes"],
					a["quebradas"],
					d["quebradas"],
					a["postas"],
					d["postas"],
					a["baus"],
					d["baus"],
					a["baus_com_itens"],
					d["baus_com_itens"],
					a["itens"],
					d["itens"],
				]
			)
		)
	print(
		(
			"TOTAIS edições %d/%d  baús %d/%d  itens %d/%d  acrescentado pela migração %d"
			% [
				antes["total_edicoes"],
				depois["total_edicoes"],
				antes["total_baus"],
				depois["total_baus"],
				antes["total_itens"],
				depois["total_itens"],
				depois["adicionadas_pela_migracao"],
			]
		)
	)
	print(
		(
			"PONTOS jogador zona %s -> %s; respawn zona %s -> %s"
			% [
				antes["pontos"]["jogador"],
				depois["pontos"]["jogador"],
				antes["pontos"]["respawn"],
				depois["pontos"]["respawn"],
			]
		)
	)
	print("PERDAS %d" % int(r["perdas"]))
	var predios: Dictionary = r["relatorio_predios"]
	print(
		(
			"NA PEGADA DE PRÉDIO ANTIGO: %d edições, %d baús (mantidos, listados)"
			% [(predios["edicoes"] as Array).size(), (predios["baus"] as Array).size()]
		)
	)
	for k: String in predios["edicoes"]:
		print("  edição %s" % k)
	for k: String in predios["baus"]:
		print("  baú %s" % k)
	var meta: Dictionary = (r["dados"] as Dictionary).get("migracao_v3", {})
	for k: String in meta.get("adicionados", []):
		print("  acrescentado pela migração: %s = %s" % [k, str(meta["valores_adicionados"][k])])
	for e: String in r["erros"]:
		print("ERRO: %s" % e)
