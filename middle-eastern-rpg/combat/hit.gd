class_name Hit
extends RefCounted
## One resolved attack, handed to Character.take_hit().

var source: Character
var blunt := 0
var cut := 0                 ## Only applied if the hit is critical.
var crit_chance := 0.0       ## 0.0 - 1.0, before the target's crit armor.
