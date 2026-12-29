class_name ItemDef
extends Resource
## Definição data-driven de um item (ADR-008). Ver docs/02-ARQUITETURA.md §4.4.
## Cor é placeholder de ícone até a fase de assets (ADR-009).

const CATEGORIAS: Array[String] = [
	"Poké Bolas",
	"Cura",
	"Remédios",
	"Berries",
	"Doces e Vitaminas",
	"Evolução",
	"Itens Segurados",
	"Ferramentas",
	"Comida",
	"Blocos",
	"Coleção",
	"Materiais Cobblemon",
	"Materiais"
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
@export var eh_bola: bool = false  ## Poké Bola (regras em data/pokemon/bolas.json, Bolas)

## Universo Pokémon (ADR-060): poções que somam ao contador de 10 batalhas
## selvagens (Evolucao.usar_pocao). batalhas_concedidas >= 10 completa o contador.
@export var eh_pocao_evolucao: bool = false
@export var batalhas_concedidas: int = 0

## Itens do Cobblemon (W5, D10; tools/pokemon/gerar_itens.py). Efeitos de uso
## num Pokémon aplicados por UsoItem (core/pokemon/uso_item.gd).
@export var categoria_fixa: String = ""  ## uma de CATEGORIAS; "" = derivada dos dados
@export var eh_remedio: bool = false  ## pode ser usado num Pokémon (UsoItem)
@export var cura_fracao: float = 0.0  ## fração da vida máxima curada (1.0 = toda)
@export var cura_status: String = ""  ## status curado (CreatureInstance.STATUS_VALIDOS) ou "todos"
@export var revive: bool = false  ## reanima desmaiado (vida por cura_pontos/cura_fracao)
@export var restaura_pp: int = 0  ## PP devolvidos; >= 999 = todos
@export var restaura_pp_todos_golpes: bool = false
@export var xp_concedido: int = 0
@export var niveis_concedidos: int = 0
@export var amizade_delta: int = 0
@export var nivel_liberacao: int = 0  ## insígnias para aparecer em loja/baú/recompensa (0 a 18)
@export var valor_venda: int = 0
@export var origem_cobblemon: String = ""  ## "cobblemon:<id>" do item original
@export var efeito_implementado: bool = true  ## false: a descrição avisa que ainda não tem efeito

## Consolidação 08/nov/2026 (frente MOTOR). Ver docs/qa/consolidacao/MOTOR.md.
## Item segurado: chave do efeito em batalha/fora dela (ItensSegurados); "" = não se segura.
@export var efeito_segurado: String = ""
## Treino (papel do EV): vitaminas +10 (teto 100), penas +1, mochis +10 (teto 252),
## frutas de treino -10. treino_teto 0 = CreatureInstance.TREINO_TETO_STAT.
@export var treino_stat: String = ""
@export var treino_pontos: int = 0
@export var treino_teto: int = 0
@export var treino_zerar: bool = false
## Menta: natureza aplicada (Naturezas.TABELA).
@export var natureza: String = ""
## Item de batalha (X Ataque e afins): "estagio:<stat>:<n>" | "critico" | "guarda".
@export var efeito_batalha: String = ""
## Disco de troca de golpe: "rapido" | "super" (UsoItem.golpes_para_troca/trocar_golpe).
@export var troca_golpe: String = ""


## Pode ser dado a um Pokémon para segurar (efeito implementado).
func pode_segurar() -> bool:
	return efeito_implementado and efeito_segurado != ""


## Usado no turno de batalha sobre o Pokémon ativo (X Ataque e afins).
func eh_item_de_batalha() -> bool:
	return efeito_implementado and efeito_batalha != ""


## Categoria do inventário e da loja: a fixa (itens Cobblemon) ou a derivada dos
## dados do item, pela primeira regra verdadeira.
func categoria() -> String:
	if categoria_fixa != "":
		return categoria_fixa
	var regras: Array[bool] = [
		eh_bola,
		eh_pocao,
		eh_evolutivo,
		eh_ferramenta or eh_arma or pode_arar,
		eh_comida,
		bloco_id != 0,
	]
	var nomes: Array[String] = ["Poké Bolas", "Cura", "Evolução", "Ferramentas", "Comida", "Blocos"]
	var i := regras.find(true)
	return nomes[i] if i >= 0 else CATEGORIAS[CATEGORIAS.size() - 1]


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
