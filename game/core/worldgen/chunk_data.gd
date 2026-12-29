class_name ChunkData
extends RefCounted
## Armazenamento puro de um chunk: 1 byte = 1 id de bloco (ADR-005, docs/02-ARQUITETURA.md §4.2).
## Coordenadas locais: x,z em [0, SIZE_H), y em [0, SIZE_V).

const SIZE_H: int = 16
## 80 desde o ADR-054: o piso do vilarejo vai de 22 a 38, e com 64 o Ginásio
## Normal só tinha 25 blocos acima da praça (o telhado do hall já usava todos);
## as torres com cúpula das referências precisam passar do corpo central. As
## edições do jogador são salvas por posição de mundo, então saves antigos
## (todas com y < 64) continuam valendo.
const SIZE_V: int = 80

var _blocos: PackedByteArray


func _init() -> void:
	_blocos = PackedByteArray()
	_blocos.resize(SIZE_H * SIZE_H * SIZE_V)


static func _dentro_dos_limites(x: int, y: int, z: int) -> bool:
	return x >= 0 and x < SIZE_H and z >= 0 and z < SIZE_H and y >= 0 and y < SIZE_V


static func _indice(x: int, y: int, z: int) -> int:
	return x + z * SIZE_H + y * SIZE_H * SIZE_H


func dados() -> PackedByteArray:
	## Leitura em lote pro mesher (caminho quente). Índice = x + z*SIZE_H + y*SIZE_H².
	return _blocos


func get_block(x: int, y: int, z: int) -> int:
	if not _dentro_dos_limites(x, y, z):
		return BlockRegistry.AR_ID
	return _blocos[_indice(x, y, z)]


func set_block(x: int, y: int, z: int, id: int) -> void:
	if not _dentro_dos_limites(x, y, z):
		return
	_blocos[_indice(x, y, z)] = id
