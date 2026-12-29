extends GutTest
## H-004: a fonte padrão do jogo (a única que vai no build web) não tem →, ●, ○, ▶, ▼,
## ◀, ★ nem ✕: o texto saía com um quadradinho de "glifo faltando". Este teste
## varre os textos do código e recusa caracteres que a fonte não desenha.
## Comentários ficam de fora; os nomes do catálogo (♀/♂ de Nidoran) são outra conversa.

const PASTAS: Array[String] = ["res://ui", "res://core", "res://systems", "res://autoload"]


func _arquivos(pasta: String) -> Array[String]:
	var lista: Array[String] = []
	for nome: String in DirAccess.get_files_at(pasta):
		if nome.ends_with(".gd"):
			lista.append(pasta.path_join(nome))
	for sub: String in DirAccess.get_directories_at(pasta):
		lista.append_array(_arquivos(pasta.path_join(sub)))
	return lista


func _sem_comentario(linha: String) -> String:
	if linha.strip_edges().begins_with("#"):
		return ""
	var corte := linha.find("  ##")
	return linha if corte < 0 else linha.substr(0, corte)


func test_textos_do_codigo_so_usam_glifos_da_fonte() -> void:
	var fonte := ThemeDB.fallback_font
	var faltando: Array[String] = []
	for pasta: String in PASTAS:
		for caminho: String in _arquivos(pasta):
			var arquivo := FileAccess.open(caminho, FileAccess.READ)
			var numero := 0
			while not arquivo.eof_reached():
				numero += 1
				var linha := _sem_comentario(arquivo.get_line())
				for i in range(linha.length()):
					var codigo := linha.unicode_at(i)
					if codigo > 0x7F and not fonte.has_char(codigo):
						faltando.append("%s:%d U+%04X" % [caminho, numero, codigo])
	assert_eq(faltando, [] as Array[String], "glifos fora da fonte: %s" % [faltando])
