class_name CorridaToque
extends RefCounted
## Correr no toque (ADR-051): dois empurrões rápidos para a frente no joystick.
## O primeiro precisa ser curto (empurra e solta dentro da janela) e o segundo
## começar logo depois; corre enquanto continuar para a frente e para ao soltar
## ou voltar. Empurrão lento, diagonal fraca ou longo não ativa (anti-acidente).

const JANELA_SEG: float = 0.35
const FRENTE_ALTA: float = 0.8
const FRENTE_BAIXA: float = 0.3

var correndo: bool = false

var _empurrando: bool = false
var _inicio_seg: float = -100.0
var _soltura_seg: float = -100.0


func atualizar(frente: float, agora_seg: float) -> bool:
	if not _empurrando and frente >= FRENTE_ALTA:
		_empurrando = true
		if agora_seg - _soltura_seg <= JANELA_SEG:
			correndo = true
		_inicio_seg = agora_seg
	elif _empurrando and frente < FRENTE_BAIXA:
		_empurrando = false
		correndo = false
		_soltura_seg = agora_seg if agora_seg - _inicio_seg <= JANELA_SEG else -100.0
	return correndo


func zerar() -> void:
	correndo = false
	_empurrando = false
	_inicio_seg = -100.0
	_soltura_seg = -100.0
