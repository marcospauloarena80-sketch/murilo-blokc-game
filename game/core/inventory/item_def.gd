class_name ItemDef
extends Resource
## Definição data-driven de um item (ADR-008). Ver docs/02-ARQUITETURA.md §4.4.
## Cor é placeholder de ícone até a fase de assets (ADR-009).

const CATEGORIAS: Array[String] = [
	"Poké Bolas", "Cura", "Evolução", "Ferramentas", "Comida", "Blocos", "Materiais"
]

@export var id: String = ""
@export var nome: String = ""
@export var stack_maximo: int = 64
@export var cor: Color = Color.WHITE
@export var bloco_id: int = 0
@export var eh_ferramenta: bool = false
@export var multiplicador_velocidade: float = 1.0
@export var eh_comida: bool = false
@export var restaura_fome: int = 0
@export var eh_arma: bool = false
@export var dano_ataque: int = 0
@export var eh_pocao: bool = false
@export var cura_pontos: int = 0
@export var pode_arar: bool = false  ## enxada: interagir em grama/terra vira terra arada (Ciclo 8)

## Ciclo 8 (8E): ferramenta certa, tier mínimo e desgaste.
@export var tipo_ferramenta: String = ""  ## "picareta" | "machado" | "enxada" | ""
@export var tier: int = 0  ## 0 a 4: madeira 1, pedra 2, ferrite 3, cristal 4
@export var durabilidade: int = 0  ## usos até quebrar; 0 = infinita

## Missão 2 (ADR-043): texto para inventário e loja, raridade e item evolutivo.
@export_multiline var descricao: String = ""
@export var raridade: String = "comum"  ## comum | incomum | raro | lendario
@export var eh_evolutivo: bool = false  ## pedra ou item usado em evolução/troca
@export var eh_bola: bool = false  ## Poké Bola (bônus de captura em CaptureService.BOLAS)


## Categoria do inventário e da loja, derivada dos dados do item: a primeira
## regra verdadeira, na ordem de CATEGORIAS.
func categoria() -> String:
	var regras: Array[bool] = [
		eh_bola,
		eh_pocao,
		eh_evolutivo,
		eh_ferramenta or eh_arma or pode_arar,
		eh_comida,
		bloco_id != 0,
	]
	var i := regras.find(true)
	return CATEGORIAS[i] if i >= 0 else CATEGORIAS[CATEGORIAS.size() - 1]


## Descrição para o jogador: a escrita no item ou uma gerada pelos dados.
func descricao_completa() -> String:
	if descricao != "":
		return descricao
	var texto := "Material para receitas."
	match categoria():
		"Cura":
			texto = "Recupera %d de vida de um Pokémon." % cura_pontos
		"Comida":
			texto = "Comida: recupera %d de fome." % restaura_fome
		"Ferramentas":
			texto = (
				"Arma: causa %d de dano." % dano_ataque
				if eh_arma
				else "Ferramenta (%s, nível %d)." % [tipo_ferramenta, tier]
			)
		"Blocos":
			texto = "Bloco de construção."
	return texto
