class_name PlayerSignals

var charge_fraction_updated: Signal = Signal()
var player_dashing: Signal = Signal()
var player_done_dashing: Signal = Signal()
var center_pull_applied: Signal = Signal()
var toggled_charging_dash: Signal = Signal()

var player_took_damage: Signal = Signal()
var player_healed: Signal = Signal()
var toggled_damage_taker_active: Signal = Signal()
var player_killed: Signal = Signal()
var player_grace_period_toggled: Signal = Signal()

var blast_used: Signal = Signal()
var cant_blast: Signal = Signal()
