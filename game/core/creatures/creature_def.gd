class_name CreatureDef
extends Resource
## Definição data-driven de uma espécie: Pokémon (dados oficiais em
## data/pokemon/*.json, ADR-040) ou animal do mundo (Ciclo 8, 8B).

@export var especie_id: String = ""
@export var nome: String = ""
@export var descricao: String = ""  ## uma frase curta, mostrada no Caderno (Ciclo 9, 9D)
@export var cor: Color = Color.WHITE
## Visual (Ciclo 5, Frente 5B): só muda a caixa desenhada, a colisão fica 0,7³.
## cubo = 0,7³ | achatado = 0,9 x 0,45 x 0,9 | alto = 0,5 x 0,9 x 0,5
@export var formato: String = "cubo"
@export var cor_secundaria: Color = Color.WHITE  ## faixa na base, na cor do 1º tipo
@export var vida_maxima: int = 10  ## vida no mundo (contato/animais), não na batalha
@export var velocidade: float = 2.0
@export var raio_deteccao: float = 6.0
@export var eh_agressivo: bool = false
@export var dano_contato: int = 1
@export var periodo_spawn: String = "dia"  ## "dia" | "noite"
@export var pode_ser_selvagem: bool = true  ## false pras formas evoluídas (F8)

## --- Pokémon (ADR-040): dados oficiais vindos de data/pokemon/especies.json ---
@export var numero_dex: int = 0  ## 0 = não é Pokémon (animal)
@export var tipos: Array[String] = []  ## um ou dois dos 18 tipos de TabelaTipos
## Atributos-base oficiais: hp, atk, def, spa, spd, spe.
@export var base: Dictionary = {}
@export var taxa_captura: int = 45  ## 3..255, como nos jogos
@export var xp_base: int = 64
@export var crescimento: String = "medio_rapido"  ## rapido | medio_rapido | medio_lento | lento
@export var raridade: String = "comum"  ## comum | incomum | rara | lendaria | mitica
## [{"para": id, "metodo": nivel|pedra|amizade|troca|especial, "valor": ...}]
@export var evolucoes: Array[Dictionary] = []
@export var golpes_por_nivel: Array = []  ## [[nivel, golpe_id], ...] em ordem de nível
@export var habitat: Array[String] = []  ## biomas onde nasce selvagem
@export var forma: String = ""  ## "" (base) | "mega" | região/forma ("alola", "gmax", "wash"…)
@export var tamanho: float = 1.0
## --- Universo Pokémon (plano §4.1, gerado por tools/pokemon/gerar_catalogo.py) ---
@export var geracao: int = 0  ## 1..9
@export var especie_base: String = ""  ## slug da espécie-base (= especie_id na forma base)
@export var forma_nome: String = ""  ## "Forma de Alola", "Mega X", "Gigantamax"…; "" na base
@export var categoria: String = ""  ## categoria da Pokédex em PT-BR ("Semente")
@export var habilidades: Array[String] = []
@export var altura: float = 0.0  ## metros
@export var peso: float = 0.0  ## quilos
@export var cobblemon_id: String = ""  ## "cobblemon:<id>[ aspectos]"
@export var cobblemon_implementado: bool = false
@export var modelo: String = ""  ## res:// do .glb; "" = caixa
@export var modelo_origem: String = "caixa"  ## cobblemon | proprio | cobblemon_base | caixa
@export var estagio: int = 1  ## 1/2/3 na linha evolutiva
@export var pre_evolucao: String = ""
@export var ginasios: Array[String] = []  ## tipos de ginásio (data/campanha/ginasios.json)
## selvagem | evolucao | recompensa | lider | indisponivel
@export var disponibilidade: String = "indisponivel"
## {tipo: terra|ar|agua, tipos, assentos, velocidade}; {} = não monta
@export var montaria: Dictionary = {}
@export var selvagem_candidato: bool = false  ## 1º estágio, não lendário, com spawn no Cobblemon
@export var status_implementacao: String = "A"  ## A oficial | B Cobblemon | C no jogo
@export var variantes_visuais: Array[Dictionary] = []
## --- Animais (Ciclo 8, Frente 8B): bichos passivos que dão comida ---
@export var eh_animal: bool = false  ## animal não luta nem é capturado: bater dá dano e dropa
@export var drops: Dictionary = {}  ## item_id -> quantidade máxima (sorteia de 1 até ela)
@export var bioma_animal: String = ""  ## bioma onde nasce de dia ("" = qualquer)


func eh_pokemon() -> bool:
	return numero_dex > 0


func eh_lendario() -> bool:
	return raridade == "lendaria" or raridade == "mitica"


func stat_base(nome_stat: String) -> int:
	return int(base.get(nome_stat, 1))


func soma_base() -> int:
	var total := 0
	for valor: Variant in base.values():
		total += int(valor)
	return total
