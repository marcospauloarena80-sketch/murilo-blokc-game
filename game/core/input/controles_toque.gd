class_name ControlesToque
extends RefCounted
## Preferências dos controles de toque (ADR-051): modo do joystick, sensibilidade
## da câmera, tamanho e opacidade dos botões, inverter Y, mão esquerda, vibração
## e ajudas na tela. Estático como Opcoes, mas em arquivo próprio
## (user://controles_toque.cfg): Opcoes.salvar regrava o arquivo dela inteiro e
## o save do jogo não guarda preferência de aparelho. `versao` sobe a cada
## mudança para os TouchControls e o Hud se rearrumarem sem sinal estático.

const SECAO: String = "toque"
const MODOS: PackedStringArray = ["flutuante", "fixo", "dpad"]
const MODO_PADRAO: String = "flutuante"
const SENSIBILIDADE_PADRAO: float = 0.006
const SENSIBILIDADE_MIN: float = 0.002
const SENSIBILIDADE_MAX: float = 0.014
const TAMANHO_PADRAO: float = 1.0
const TAMANHO_MIN: float = 0.8
const TAMANHO_MAX: float = 1.3
const OPACIDADE_PADRAO: float = 0.85
const OPACIDADE_MIN: float = 0.35
const OPACIDADE_MAX: float = 1.0

## Era constante; é montado sobre PastaUsuario.raiz (QA-031). No jogo dá
## "user://controles_toque.cfg".
# gdlint:ignore = class-variable-name
static var CAMINHO_PADRAO: String:
	get:
		return PastaUsuario.caminho("controles_toque.cfg")
static var modo: String = MODO_PADRAO
static var sensibilidade: float = SENSIBILIDADE_PADRAO
static var tamanho: float = TAMANHO_PADRAO
static var opacidade: float = OPACIDADE_PADRAO
static var inverter_y: bool = false
static var mao_esquerda: bool = false
static var vibracao: bool = true
## Nome do alvo, indicador Voando/Correndo e textos de ajuda do toque.
static var ajudas: bool = true
static var versao: int = 0


static func restaurar_padrao() -> void:
	modo = MODO_PADRAO
	sensibilidade = SENSIBILIDADE_PADRAO
	tamanho = TAMANHO_PADRAO
	opacidade = OPACIDADE_PADRAO
	inverter_y = false
	mao_esquerda = false
	vibracao = true
	ajudas = true
	versao += 1


## Grava um valor já limitado à faixa válida; chave desconhecida é ignorada.
static func definir(chave: String, valor: Variant) -> void:
	match chave:
		"modo":
			modo = String(valor) if MODOS.has(String(valor)) else MODO_PADRAO
		"sensibilidade":
			sensibilidade = clampf(float(valor), SENSIBILIDADE_MIN, SENSIBILIDADE_MAX)
		"tamanho":
			tamanho = clampf(float(valor), TAMANHO_MIN, TAMANHO_MAX)
		"opacidade":
			opacidade = clampf(float(valor), OPACIDADE_MIN, OPACIDADE_MAX)
		"inverter_y":
			inverter_y = bool(valor)
		"mao_esquerda":
			mao_esquerda = bool(valor)
		"vibracao":
			vibracao = bool(valor)
		"ajudas":
			ajudas = bool(valor)
		_:
			return
	versao += 1


static func valor(chave: String) -> Variant:
	match chave:
		"modo":
			return modo
		"sensibilidade":
			return sensibilidade
		"tamanho":
			return tamanho
		"opacidade":
			return opacidade
		"inverter_y":
			return inverter_y
		"mao_esquerda":
			return mao_esquerda
		"vibracao":
			return vibracao
		"ajudas":
			return ajudas
	return null


static func carregar(caminho: String = CAMINHO_PADRAO) -> void:
	var cfg := ConfigFile.new()
	if cfg.load(caminho) != OK:
		cfg = ConfigFile.new()  ## sem arquivo ou quebrado: tudo no padrão
	definir("modo", cfg.get_value(SECAO, "modo", MODO_PADRAO))
	definir("sensibilidade", cfg.get_value(SECAO, "sensibilidade", SENSIBILIDADE_PADRAO))
	definir("tamanho", cfg.get_value(SECAO, "tamanho", TAMANHO_PADRAO))
	definir("opacidade", cfg.get_value(SECAO, "opacidade", OPACIDADE_PADRAO))
	definir("inverter_y", cfg.get_value(SECAO, "inverter_y", false))
	definir("mao_esquerda", cfg.get_value(SECAO, "mao_esquerda", false))
	definir("vibracao", cfg.get_value(SECAO, "vibracao", true))
	definir("ajudas", cfg.get_value(SECAO, "ajudas", true))


static func salvar(caminho: String = CAMINHO_PADRAO) -> void:
	var cfg := ConfigFile.new()
	cfg.set_value(SECAO, "modo", modo)
	cfg.set_value(SECAO, "sensibilidade", sensibilidade)
	cfg.set_value(SECAO, "tamanho", tamanho)
	cfg.set_value(SECAO, "opacidade", opacidade)
	cfg.set_value(SECAO, "inverter_y", inverter_y)
	cfg.set_value(SECAO, "mao_esquerda", mao_esquerda)
	cfg.set_value(SECAO, "vibracao", vibracao)
	cfg.set_value(SECAO, "ajudas", ajudas)
	cfg.save(caminho)
