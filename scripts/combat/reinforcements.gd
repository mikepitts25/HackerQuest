extends RefCounted
## Once per street fight, the friend actually walking beside you can
## cover one turn. Preview and resolution consume the very same values.
const LINE := {
	"bea":["Hold the second hand. Now!","Let’s put a minute back on the clock."],
	"rook":["Hear that squeal? Cover your ears.","I saved a little bass for the walk home."],
	"paz":["Grab my jacket. We can make that light.","I know a shortcut through the laundry."],
	"sena":["Walk into the wind. I’ll do the rest.","I can get another two turns on this spool."],
	"min":["I knew you’d forget to eat.","Hold this. Both hands. It’s hot."],
	"rafi":["Give me your hand. I’ve got you.","Keep your eyes on me. One big breath."],
	"vera":["Time to strike out a clause.","I think we can negotiate that down."],
	"kiko":["I’ve got that on film. Shall we play it back?","One more take. With feeling."],
	"alma":["Stay under my wing.","This cloth’s made for worse weather."],
	"moss":["Take a cutting. It’ll grow back.","See the crack in the wall? Plant it there."],
}


static func introduction(who: String, enemy: String) -> String:
	return who.capitalize()+"    “"+LINE[who][int(enemy=="street_hacker")]+"”"


static func offer(s: RefCounted) -> Dictionary:
	if s.outcome!=s.ONGOING or s.helper not in LINE or s.help_used: return {}
	if s.enemy_id not in ["street_hacker","script_kid"]: return {}
	var act := {"id":s.helper,"title":"","ready":true}
	var space: int = s.FULL-s.charge
	match s.helper:
		"bea":
			act.damage = 4
			act.charge = mini(1,space)
			act.title = "4 damage"+(" and 1 charge" if act.charge else "")
		"rook":
			act.damage = 8
			act.title = "8 damage"
		"paz":
			act.flee = true
			act.ready = s.escape_chance()>.0
			act.title = "Escape safely"
		"sena":
			act.charge = mini(2,space)
			act.ready = space>0
			act.title = ("+%d charge"%act.charge) if act.ready else "Already charged"
		"min":
			act.heal = mini(6,s.player_max-s.player_hp)
			act.charge = mini(1,space)
			act.ready = act.heal+act.charge>0
			act.title = "+%d HP"%act.heal if act.heal else ""
			if act.charge: act.title += (" and 1 charge" if act.heal else "+1 charge")
			if not act.ready: act.title = "Full HP and charge"
		"rafi":
			act.heal = mini(12,s.player_max-s.player_hp)
			act.ready = act.heal>0
			act.title = "+%d HP"%act.heal if act.ready else "At full HP"
		"vera":
			act.reduce = 2
			act.title = "Rival loses 2 attack"
		"kiko":
			act.damage = s.strike
			act.title = "Copy strike for %d"%act.damage
		"alma":
			act.defense = 4
			act.title = "+4 defense"
		"moss":
			act.attack = 2
			act.title = "+2 attack"
	return act
