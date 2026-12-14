extends Node

@warning_ignore("unused_signal")
signal an_enemy_died(enemy: Enemy)
@warning_ignore("unused_signal")
signal an_enemy_finished_dying(enemy: Enemy)
@warning_ignore("unused_signal")
signal bullet_hit(bullet: Bullet, hit: Node3D)
@warning_ignore("unused_signal")
signal a_damage_taker_took_damage(hurt: DamageTaker, by: DamageCauser)


@warning_ignore("unused_signal")
signal game_reset_request
