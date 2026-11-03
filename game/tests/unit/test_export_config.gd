extends GutTest
## No Godot 4.7.1 a conversão de .tres pra binário na exportação esvazia
## PackedStringArray (elementos_cubelin dos biomas, linhas_dialogo dos NPCs):
## no build publicado nenhuma criatura nascia de dia e os NPCs ficavam sem
## fala, enquanto no editor e nos testes tudo aparecia certo (ADR-027).


func test_exportacao_mantem_recursos_de_texto() -> void:
	assert_false(
		ProjectSettings.get_setting("editor/export/convert_text_resources_to_binary", true),
		"converter .tres pra binário apaga PackedStringArray no build exportado"
	)


## Os catálogos Pokémon são JSON (ADR-040): sem o filtro, o build exportado
## sairia sem espécies nem golpes, e o editor e os testes não notariam.
func test_exportacao_inclui_catalogos_json() -> void:
	var presets := ConfigFile.new()
	assert_eq(presets.load("res://export_presets.cfg"), OK)
	var secao := ""
	for candidata: String in presets.get_sections():
		if presets.get_value(candidata, "name", "") == "Web":
			secao = candidata
	assert_ne(secao, "", "preset Web existe")
	var filtro := String(presets.get_value(secao, "include_filter", ""))
	assert_true(filtro.contains("*.json"), "preset Web precisa exportar data/pokemon/*.json")
