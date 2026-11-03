class_name ItemRegistry
extends RefCounted
## Registro estático dos ItemDef por id (String). Ver docs/02-ARQUITETURA.md §4.4.
## Não é autoload (ADR: máximo 5) — acesso via métodos estáticos.

static var _itens: Dictionary = {
	"terra": preload("res://data/items/terra.tres"),
	"pedra": preload("res://data/items/pedra.tres"),
	"tronco": preload("res://data/items/tronco.tres"),
	"areia": preload("res://data/items/areia.tres"),
	"tabua": preload("res://data/items/tabua.tres"),
	"graveto": preload("res://data/items/graveto.tres"),
	"bancada": preload("res://data/items/bancada.tres"),
	"picareta_madeira": preload("res://data/items/picareta_madeira.tres"),
	"machado_madeira": preload("res://data/items/machado_madeira.tres"),
	"picareta_pedra": preload("res://data/items/picareta_pedra.tres"),
	"cama": preload("res://data/items/cama.tres"),
	"bau": preload("res://data/items/bau.tres"),
	"tocha": preload("res://data/items/tocha.tres"),
	"carvao": preload("res://data/items/carvao.tres"),
	"ferrite": preload("res://data/items/ferrite.tres"),
	"picareta_ferrite": preload("res://data/items/picareta_ferrite.tres"),
	"machado_ferrite": preload("res://data/items/machado_ferrite.tres"),
	"maca": preload("res://data/items/maca.tres"),
	"maca_assada": preload("res://data/items/maca_assada.tres"),
	"fornalha": preload("res://data/items/fornalha.tres"),
	"espada_pedra": preload("res://data/items/espada_pedra.tres"),
	"poke_bola": preload("res://data/items/poke_bola.tres"),
	"pocao_cura": preload("res://data/items/pocao_cura.tres"),
	"cristal_dourado": preload("res://data/items/cristal_dourado.tres"),
	"madeira_rara": preload("res://data/items/madeira_rara.tres"),
	"gelo": preload("res://data/items/gelo.tres"),
	"ambar": preload("res://data/items/ambar.tres"),
	"picareta_cristal_dourado": preload("res://data/items/picareta_cristal_dourado.tres"),
	"espada_cristal_dourado": preload("res://data/items/espada_cristal_dourado.tres"),
	"pocao_maior": preload("res://data/items/pocao_maior.tres"),
	"grande_bola": preload("res://data/items/grande_bola.tres"),
	"semente": preload("res://data/items/semente.tres"),
	"trigo": preload("res://data/items/trigo.tres"),
	"pao": preload("res://data/items/pao.tres"),
	"enxada_madeira": preload("res://data/items/enxada_madeira.tres"),
	"muda": preload("res://data/items/muda.tres"),
	"cogumelo": preload("res://data/items/cogumelo.tres"),
	"carne_crua": preload("res://data/items/carne_crua.tres"),
	"carne_assada": preload("res://data/items/carne_assada.tres"),
	"la": preload("res://data/items/la.tres"),
	"vidro": preload("res://data/items/vidro.tres"),
	"laje": preload("res://data/items/laje.tres"),
	"escada": preload("res://data/items/escada.tres"),
	"porta": preload("res://data/items/porta.tres"),
	"cerca": preload("res://data/items/cerca.tres"),
	"ultra_bola": preload("res://data/items/ultra_bola.tres"),
	"bola_mestra": preload("res://data/items/bola_mestra.tres"),
	## Itens evolutivos (Missão 2, ADR-043)
	"pedra_brilho": preload("res://data/items/pedra_brilho.tres"),
	"pedra_gelo": preload("res://data/items/pedra_gelo.tres"),
	"pedra_trovao": preload("res://data/items/pedra_trovao.tres"),
	"pedra_fogo": preload("res://data/items/pedra_fogo.tres"),
	"pedra_alvorecer": preload("res://data/items/pedra_alvorecer.tres"),
	"pedra_crepusculo": preload("res://data/items/pedra_crepusculo.tres"),
	"pedra_lunar": preload("res://data/items/pedra_lunar.tres"),
	"armadura_maldita": preload("res://data/items/armadura_maldita.tres"),
	"garra_afiada": preload("res://data/items/garra_afiada.tres"),
	"melhoria": preload("res://data/items/melhoria.tres"),
	"escama_prisma": preload("res://data/items/escama_prisma.tres"),
	"eletrizador": preload("res://data/items/eletrizador.tres"),
	"casaco_metal": preload("res://data/items/casaco_metal.tres"),
	"protetor": preload("res://data/items/protetor.tres"),
	"escama_dragao": preload("res://data/items/escama_dragao.tres"),
}


static func get_item(id: String) -> ItemDef:
	return _itens.get(id, null)


static func todos_os_ids() -> Array:
	return _itens.keys()
