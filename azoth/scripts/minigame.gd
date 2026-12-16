class_name Minigame
extends Control

signal finished(score: float)

var potion: Dictionary = {}


func setup(p: Dictionary) -> void:
	potion = p
	iniciar()


func iniciar() -> void:
	pass


func finish(score: float) -> void:
	finished.emit(clampf(score, 0.0, 1.0))
