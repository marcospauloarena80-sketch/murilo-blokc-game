class_name GestoMundo
extends RefCounted
## Um dedo na área da câmera (ADR-051), como no Bedrock: arrastar gira a câmera;
## toque curto e parado = ação do alvo (usar ou colocar); segurar parado =
## quebrar, que continua enquanto o dedo fica na tela, mesmo mirando com ele.
## Arrastar antes do tempo de segurar vira só câmera e nunca quebra.

const TEMPO_SEGURAR_SEG: float = 0.3
const TEMPO_TOQUE_SEG: float = 0.25
const LIMIAR_PX: float = 12.0

var segurando: bool = false

var _ativo: bool = false
var _arrastou: bool = false
var _inicio_seg: float = 0.0
var _origem: Vector2 = Vector2.ZERO


func comecar(posicao: Vector2, agora_seg: float) -> void:
	_ativo = true
	_arrastou = false
	segurando = false
	_inicio_seg = agora_seg
	_origem = posicao


func mover(posicao: Vector2) -> void:
	if _ativo and not segurando and posicao.distance_to(_origem) > LIMIAR_PX:
		_arrastou = true


## Devolve true só no quadro em que o dedo parado vira "segurar". `ate_seg` é
## até quando os movimentos do dedo já chegaram por mover(), não a hora de
## agora: com o jogo lento o arrasto ainda pode estar na fila (QA-018).
func atualizar(ate_seg: float) -> bool:
	if _ativo and not segurando and not _arrastou and ate_seg - _inicio_seg >= TEMPO_SEGURAR_SEG:
		segurando = true
		return true
	return false


## Devolve true se foi um toque curto (sem arrastar nem segurar).
func terminar(agora_seg: float) -> bool:
	var toque := (
		_ativo and not segurando and not _arrastou and agora_seg - _inicio_seg <= TEMPO_TOQUE_SEG
	)
	_ativo = false
	segurando = false
	return toque


func ativo() -> bool:
	return _ativo
