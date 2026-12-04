extends Node
func get_items(rarity=-1)->Array:
	var l = []
	if rarity == -1:
		return items
	for i in items:
		if i["rarity"]==rarity:
			l.append(i)
	return l
#key -> 
#stats: health,health_mult damage, damage_mult, speed_mult, bounces, cooldown_mult, 
#draw_mult, gravity_mult, restitution_mult, extra_dash, combo_mult, charge_power_mult, style_mult
#one offs: shureikens,shield 
#effects, glass_cannon,chain_bolt,explode_bounce,shureikens,auto_bounce,trail_damage,overcharge,fire_debuff,ice_debuff
#heal_on_hit



var items: Array = [{
		"id": "estrogen",
		"name": "Estrogen",
		"desc": "Massively increase damage and health, and combo bonus, and gain 2 extra air dashes",
		"rarity": 2,
		"health_mult":2,
		"damage_mult":1.5,
		"extra_dash":2,
		"combo_mult":1.5,
		"icon": "res://ui/items/estrogen.png",
	},{
		"id": "energiser",
		"name": "Energiser",
		"desc": "Press Q to drastically increase damage for a short duration",
		"rarity": 2,
		"effect":"energiser",
		"effect_value": 5,
		"icon": "res://ui/items/energizer.png",
	},{
		"id": "wrath",
		"name": "Wrath",
		"desc": "increased damage +10 x1.2",
		"rarity": 0,
		"damage":10,
		"damage_mult":1.2,
		"icon": "res://ui/items/wrath.png"
	},{
		"id": "ambrosia",
		"name": "Ambrosia",
		"desc": "Increase all stats",
		"rarity": 1,
		"health":50,
		"damage":15,
		"bounces": 1,
		"cooldown_mult": 0.8,
		"draw_mult":0.8,
		"combo_mult":1.2,
		"charge_power_mult":1.2,
		"style_mult":1.2,
		"icon": "res://ui/items/ambrosia.png",
	},{
		"id": "spree",
		"name": "Spree",
		"desc": "Gain more damage for each enemy killed without touching the ground",
		"rarity": 1,
		"effect":"spree",
		"effect_value":1,
		"icon": "res://ui/items/spree.png"
	},{
		"id": "cursed",
		"name": "Cursed",
		"desc": "Gain double points and style, but receive double damage",
		"rarity": 0,
		"effect":"cursed",
		"effect_value":1,
		"icon": "res://ui/items/cursed.png"
	},{
		"id": "greed",
		"name": "Greed",
		"desc": "Gain more points on enemy kill",
		"rarity": 0,
		"effect":"greed",
		"effect_value":2,
		"icon": "res://ui/items/greedy.png"
	},{
		"id": "stalwart_shield",
		"name": "Stalwart Shield",
		"desc": "Block 3 damage on every hit",
		"rarity": 0,
		"effect":"stalwart_shield",
		"effect_value":3,
		"icon": "res://ui/items/stalwart_shield.png"
	},{
		"id": "crit",
		"name": "D20",
		"desc": "1/20 chance to critically hit",
		"rarity": 1,
		"effect":"crit",
		"effect_value":1,
		"icon": "res://ui/items/d20.png"
	},{
		"id": "keybrand",
		"name": "Keybrand",
		"desc": "Deal more damage to unharmed foes",
		"rarity": 1,
		"effect":"keybrand",
		"effect_value":2,
		"icon": "res://ui/items/keybrand.png"
	},{
		"id": "slow_and_steady",
		"name": "Slow and Steady",
		"desc": "Staying still heals you slowly, but become extremely slow",
		"rarity": 1,
		"speed_mult": 0.1, 
		"gravity_mult": 2,
		"charge_power_mult": 0.5,
		"effect":"slow_and_steady",
		"effect_value":1,
		"icon": "res://ui/items/slow_and_steady.png"
	},{
		"id": "armour_pierce",
		"name": "Armour Piercing",
		"desc": "Deal more damage to bosses",
		"rarity": 1,
		"effect":"armour_pierce",
		"effect_value":1,
		"icon": "res://ui/items/armor_piercing.png",
	}, {
		"id": "healthy",
		"name": "Healthy",
		"desc": "x1.5 Health (multiplicative!)",
		"rarity": 0,
		"health_mult":1.5,
		"icon":"res://ui/items/healthy.png"
	},   {
		"id": "sluggish",
		"name": "Sluggish",
		"desc": "Become slower, but gain 200 health",
		"speed_mult": 0.25,
		"restitution_mult": 0.5,
		"rarity": 0,
		"health": 200,
		"icon": "res://ui/items/sluggish.png"
	},{
		"id": "stylish",
		"name": "Stylish Glasses",
		"desc": "Sick glasses, thats pretty stylish. 1.5x style",
		"rarity": 0,
		"style_mult": 1.5,
		"icon": "res://ui/items/stylish.png"
	},
		{
		"id": "faster",
		"name": "In a rush",
		"desc": "Move twice as fast",
		"rarity": 0,
		"speed_mult": 2,
		"cooldown_mult": 0.75,
		"draw_mult":0.75,
		"icon": "res://ui/items/in_a_rush.png"
	},	{
		"id": "revive",
		"name": "Deux ex machina",
		"desc": "Revive once to 100 health on death",
		"rarity": 1,
		"effect": "revive",
		"effect_value":1,
		"icon": "res://ui/items/deus_ex_machina.png",
	},	{
		"id": "nuke",
		"name": "Nuclear Strike",
		"desc": "Press Q to rain hell",
		"rarity": 2,
		"effect": "q_nuke",
		"effect_value":5,
		"icon": "res://ui/items/nuclear_strike.png"
	},	{
		"id": "sporebound",
		"name": "Sporebound",
		"desc": "Vanquished foes leave behind toxic spores",
		"effect": "sporebound",
		"effect_value": 1,
		"rarity": 1,
		"icon": "res://ui/items/sporebound.png",
	},	{
		"id": "close_call",
		"name": "Close Call",
		"desc": "Deal more damage the closer to death you are",
		"effect": "close_call",
		"effect_value" : 1,
		"rarity": 0,
		"icon": "res://ui/items/close_call.png",
	},
	{
		"id": "parry_kb",
		"name": "Slap Hand",
		"desc": "Fling enemies away on parry",
		"rarity": 0,
		"parry_kb": 50,
		"icon": "res://ui/items/slap_hand.png",
	},
	{
		"id": "pierce",
		"name": "Pure Spirit",
		"desc": "Pierce straight through enemies",
		"rarity": 2,
		"icon": "res://ui/items/pure_spirit.png",
		"effect": "pierce",
		"effect_value": 1, #pierces
	},
	{
		"id": "time_stop_q",
		"name": "Stopwatch",
		"desc": "Press (Q) to slow down time for 10 seconds",
		"rarity": 2,
		"icon": "res://ui/items/stopwatch.png",
		"effect": "time_stop",
		"effect_value": 10, #secods
	},
	{
		"id": "heal_q",
		"name": "Restoration Prayer",
		"desc": "Press (Q) to regain half your max HP, only 3 uses",
		"rarity": 2,
		"icon":"res://ui/items/restoration.png",
		"effect": "heal",
		"effect_value": 3 #uses left
	},
	{
		"id": "ground_pound",
		"name": "Ground Pound",
		"desc": "Lose all air dashes, but landing creates an AOE earthquake",
		"rarity": 2,
		"icon": "res://ui/items/groundpound.png",
		"effect": "earthquake_on_land",
		"effect_value": 10, #no of rocks
	},
	{
		"id": "overcharge",
		"name": "ULTRAKILL",
		"desc": "Charging beyond limits multiplies damage",
		"rarity": 1,
		"icon": "res://ui/items/ultrakill.png",
		"effect": "overcharge",
		"effect_value": 2, #max mult
	},
	{
		"id": "spam",
		"name": "Spam",
		"desc": "No cooldowns, half damage",
		"rarity": 1,
		"cooldown_mult": 0.0,
		
		"draw_mult": 0.01,
		"damage_mult": 0.5,
		"icon": "res://ui/items/spam.png",
	},
	{
		"id": "damage_trail",
		"name": "Effervescence",
		"desc": "Your spririt leaves damaging sparks",
		"rarity": 1,
		"icon": "res://ui/items/effervescence.png",
		"effect": "damage_trail",
		"effect_value": 10, #damage +current damage and mult
	},
	{
		"id": "auto_bounce",
		"name": "Nano Bounce",
		"desc": "Automatically bounce to a nearby enemy on kill",
		"rarity": 1,
		"icon": "res://ui/items/nano_bounce.png",
		"effect": "auto_bounce",
		#"effect_value": 3, #distrance?
	},
	{
		"id": "shureiken",
		"name": "Shuriken",
		"desc": "A shureiken orbits you and damages foes",
		"rarity": 1,
		"icon": "res://ui/items/shurikens.png",
		"effect": "shureiken",
		"effect_value": 1, #amount
	},
	{
		"id": "lightning_hit",
		"name": "Chain Bolt",
		"desc": "A bespoke arc of electricity strikes 3 foes upon bouncing",
		"rarity": 1,
		"icon": "res://ui/items/chain_bolt.png",
		"effect": "chain_bolt",
		"effect_value": 3, #arcs
	},
	{
		"id": "more_air_dashes",
		"name": "Aeronautics",
		"desc": "Gain extra dashes when bouncing that can be used in mid air",
		"rarity": 1,
		"extra_dash": 1,
		"icon": "res://ui/items/aeronautics.png",
	},
	{
		"id": "more_combo_mult",
		"name": "Adrenaline",
		"desc": "Double combo multiplier",
		"rarity": 0,
		"combo_mult": 2,
		"icon": "res://ui/items/adrenaline.png",
	},
	{
		"id": "more_restitution",
		"name": "Rubber ball",
		"desc": "Bounce higher and faster",
		"rarity": 0,
		"restitution_mult": 1.5,
		"charge_power_mult": 1.5,
		"icon": "res://ui/items/bouncy.png",
	},
	{
		"id": "shield",
		"name": "Grimoire of Protection",
		"desc": "Summons a magical barrier that will deflect damage every so often",
		"rarity": 0,
		"icon": "res://ui/items/forcefield.png",
		"effect": "shield",
		"effect_value": 1 #no of shields
	},
	{
		"id": "ice_debuff",
		"name": "Frostbite",
		"desc": "Slow enemies on hit",
		"rarity": 0,
		"icon": "res://ui/items/frostbite.png",
		"effect": "ice_debuff",
		"effect_value": 0.5, #speed mult
	},
	{
		"id": "fire_debuff",
		"name": "Into the Fire",
		"desc": "Light enemies ablaze on hit",
		"rarity": 0,
		"icon": "res://ui/items/into_the_fire.png",
		"effect": "fire_debuff",
		"effect_value": 1.0, #dps for 10 seconds
	},
	{
		"id": "glass_cannon",
		"name": "Glass cannon",
		"desc": "50 max HP, but ludicrous damage",
		"rarity": 2,
		"damage":10,
		"damage_mult": 5,
		"icon": "res://ui/items/glass_cannon.png",
		"effect": "glass",
	},
		{
		"id": "more_bounces",
		"name": "Ricochet",
		"desc": "Bounce more times before landing",
		"rarity": 0,
		"icon": "res://ui/items/ricochet.png",
		"bounces": 3
	},		{
		"id": "cooldown_down",
		"name": "Thyme Brew",
		"desc": "Halves dash cooldown",
		"cooldown_mult": 0.5,
		"rarity":0,
		"icon": "res://ui/items/thyme.png"
	},		{
		"id": "fast_charge",
		"name": "Quick Charge",
		"desc": "Doubles wind-up speed",
		"rarity": 1,
		"icon": "res://ui/items/quick_draw.png",
		"draw_mult": 0.5,
	},{
		"id": "heal_on_kill",
		"name": "Vampirism",
		"desc": "Steal the lifeforce of vanquished foes",
		"rarity": 2,
		"icon": "res://ui/items/vampirism.png",
		"effect": "heal_on_hit",
		"effect_value": 3.0,
	},		
	{	"id": "confusion_q",
		"name": "Confusion",
		"desc": "Press Q to confuse enemies",
		"rarity": 2,
		"icon": "res://ui/items/confusion.png",
		"effect": "confuse",
		"effect_value": 5.0,
		
	},	{	"id": "explosion_on_hit",
		"name": "Thermite",
		"desc": "Your bounces have an explosive kick..",
		"rarity": 1,
		"icon": "res://ui/items/thermite.png",
		"effect": "explode_bounce",
		"effect_value": 10,
		
	},	{	"id": "light_damage",
		"name": "Light as a-",
		"desc": "Deal less damage but decrease all cooldowns and become faster",
		"rarity": 1,
		"icon": "res://ui/items/light_as_a.png",
		"speed_mult": 2,
		"charge_power_mult": 2,
		"gravity_mult": 0.5,
		"damage_mult": 0.5,
		"cooldown_mult": 0.5,
		"draw_mult": 0.5
		
		
	},	{	"id": "heavy_damage",
		"name": "Heavy Core",
		"desc": "Become heavier and deal more damage based on speed",
		"rarity": 1,
		"icon": "res://ui/items/heavy_core.png",
		"charge_power_mult": 0.9,
		"damage": 20,
		"damage_mult": 1.2,
		"gravity_mult": 2,
		"cooldown_mult": 2,
		"draw_mult": 2,
		"effect": "speed_hit",
		"effect_value": 10.0,
		
	},{	"id": "thorns",
		"name": "Thorns",
		"desc": "Enemies take damage when hurting you",
		"rarity": 0,
		"icon": "res://ui/items/thorns.png",
		"effect": "thorns",
		"effect_value": 1.0,
	},
]
