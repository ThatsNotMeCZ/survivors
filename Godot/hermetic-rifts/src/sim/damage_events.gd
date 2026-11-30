class_name DamageEventPool
extends RefCounted

const CAP: int = 128

const KIND_NORMAL: int = 0
const KIND_CRIT: int = 1
const KIND_BURN: int = 2
const KIND_BLEED: int = 3
const KIND_SHIELD: int = 4
const KIND_PROC: int = 5

var count: int = 0
var x: PackedFloat32Array = PackedFloat32Array()
var y: PackedFloat32Array = PackedFloat32Array()
var amount: PackedFloat32Array = PackedFloat32Array()
var kind: PackedByteArray = PackedByteArray()


func _init() -> void:
	x.resize(CAP)
	y.resize(CAP)
	amount.resize(CAP)
	kind.resize(CAP)


func clear() -> void:
	count = 0


func emit(px: float, py: float, dmg_amount: float, dmg_kind: int = KIND_NORMAL) -> void:
	if dmg_amount < 0.5 or count >= CAP:
		return
	x[count] = px
	y[count] = py
	amount[count] = dmg_amount
	kind[count] = dmg_kind
	count += 1
