class_name CorpoTheo
extends CorpoMurilo
## Corpo voxel do Theo, primeiro treinador do corredor do Ginásio Normal
## (ADR-057): a mesma montagem, materiais, pivôs e nós do CorpoMurilo, com a
## arte de TheoPecas (cabelo espetado, óculos de aventura, jaqueta com capuz,
## alça de couro, mochila amarela, bermuda cargo e tênis azuis) e um material
## a mais para as lentes. Usado pelo Npc quando o NpcDef pede este modelo.
## A faixa do elemento (definir_faixa) só é guardada: a prancha não tem faixa
## e a alça de couro ocupa o peito.

var cor_faixa: Color = Color.TRANSPARENT


func _init() -> void:
	_materiais["lente"] = _material_lente()


func definir_faixa(cor: Color) -> void:
	cor_faixa = cor


func _montar(caminho: String) -> void:
	var no := get_node(caminho) as MeshInstance3D
	var peca: String = CAMINHOS[caminho]
	var montador: MontadorVoxel
	match peca:
		"cabeca":
			montador = TheoPecas.cabeca(expressao)
		"tronco":
			montador = TheoPecas.tronco()
		"braco":
			montador = TheoPecas.braco(caminho.begins_with("OmbroEsquerdo"))
		_:
			montador = TheoPecas.perna(caminho.begins_with("QuadrilEsquerdo"))
	no.mesh = montador.construir(_materiais, MuriloPecas.DESLOCAMENTO[peca])


static func _material_lente() -> StandardMaterial3D:
	## Vidro azul dos óculos: liso e um pouco metálico pra pegar o céu.
	var material := _material_fixo(0.15, 0.3)
	return material
