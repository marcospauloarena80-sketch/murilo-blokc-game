class_name ControlesTexto
extends RefCounted
## Consolidação 2, D-006: textos dos controles do teclado num lugar só (dicas
## do HUD, painel "Controles" das Opções e aviso do F fora do Criativo). Só
## explicam: nenhuma tecla nem comportamento muda (R2.8: Ctrl corre, Shift
## agacha, B monta, F voa só no Criativo). Insígnias vêm de montarias.json.

## Dicas de um jogo novo no HUD: cada linha some ao usar uma das ações.
const DICAS_HUD: Dictionary = {
	"WASD anda": ["mover_frente", "mover_tras", "mover_esquerda", "mover_direita"],
	"Espaço pula": ["pular"],
	"E conversa/usa": ["interagir"],
	"Clique esq./Q quebra": ["quebrar"],
	"Clique dir./C coloca": ["colocar"],
	"1-8 ou rodinha: item": ["hotbar_1", "hotbar_2", "hotbar_3", "hotbar_4"],
	"R ou clique dir.: comer": ["comer"],
	"I mochila": ["inventario"],
	"Ctrl corre": ["correr"],
	"Shift agacha": ["agachar"],
	"B monta no Pokémon": ["montar"],
	"M mapa · J caderno · G ginásios · K insígnias": ["mapa", "caderno", "ginasios", "insignias"],
	"F voa (só no Modo Criativo)": ["voar"],
	"Esc pausa": ["pausar"],
}


static func insignias_para(modo: String, padrao: int) -> int:
	return int((Montaria.config().get(modo, {}) as Dictionary).get("insignias", padrao))


## Lista completa do painel "Controles" (Opções), na ordem em que se aprende.
static func lista() -> String:
	var linhas: PackedStringArray = [
		"WASD: andar",
		"Ctrl (segurando, com WASD): correr",
		"Shift: agachar",
		"Espaço: pular",
		"Mouse: olhar em volta",
		"Clique esquerdo ou Q: quebrar",
		"Clique direito ou C: colocar",
		"E: conversar, usar, batalhar",
		"R: comer",
		"1 a 8 ou rodinha: escolher item",
		"I: mochila · M: mapa · J: caderno",
		"G: ginásios · K: insígnias",
		"B: montar e desmontar do Pokémon",
		(
			"Montado: Espaço pula; com quem voa e %d insígnias, Espaço decola e Shift desce"
			% insignias_para(Montaria.AR, 3)
		),
		"Montado na água: nada com quem nada e %d insígnias" % insignias_para(Montaria.AGUA, 2),
		"F: voar (só no Modo Criativo)",
		"Esc: pausar e voltar",
	]
	return "\n".join(linhas)


## Aviso do F fora do Criativo: o que falta para voar na aventura. Em linhas
## curtas: o aviso do HUD não quebra linha sozinho e cortava em 1280 px.
static func aviso_voo(insignias: int) -> String:
	var precisa := insignias_para(Montaria.AR, 3)
	var texto := "F voa só no Modo Criativo.\n"
	if insignias >= precisa:
		texto += "Você já tem as %d insígnias:\n" % precisa
		return texto + "monte (B) num Pokémon que voa e aperte Espaço para decolar."
	texto += "Para voar aqui: monte (B) num Pokémon que voa\n"
	return texto + "e conquiste %d insígnias (você tem %d de %d)." % [precisa, insignias, precisa]
