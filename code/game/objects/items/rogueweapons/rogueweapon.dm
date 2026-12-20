

/obj/item/rogueweapon
	name = ""
	desc = ""
	icon_state = "sabre"
	item_state = "sabre"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	force = 15
	throwforce = 10
	w_class = WEIGHT_CLASS_NORMAL
	block_chance = 0
	armor_penetration = 5
	sharpness = IS_SHARP
	custom_materials = null
	possible_item_intents = list(SWORD_CUT, SWORD_THRUST)
	can_parry = TRUE
	wlength = 45
	sellprice = 1
	has_inspect_verb = TRUE
	parrysound = list('sound/combat/parry/parrygen.ogg')
	anvilrepair = /datum/skill/craft/weaponsmithing
	obj_flags = CAN_BE_HIT
	blade_dulling = DULLING_BASH
	max_integrity = 200
	wdefense = 3
	experimental_onhip = TRUE
	experimental_onback = TRUE
	embedding = list(
		"embed_chance" = 20,
		"embedded_pain_multiplier" = 1,
		"embedded_fall_chance" = 0,
	)
	var/initial_sl
	var/list/possible_enhancements
	var/renamed_name
	var/axe_cut = 0
	var/throw_spin = TRUE // whether it tumbles through the air when thrown

/obj/item/rogueweapon/Initialize()
	. = ..()
	if(!destroy_message)
		var/yea = pick("[src] is broken!", "[src] is useless!", "[src] is destroyed!")
		destroy_message = "<span class='warning'>[yea]</span>"
	if(!mob_throw_hit_sound)
		mob_throw_hit_sound = get_thrown_hit_sound()

// THROWING

/obj/item/rogueweapon/proc/get_thrown_hit_sound()
	switch(thrown_bclass)
		if(BCLASS_CHOP)
			return pick('sound/combat/hits/bladed/genchop (1).ogg', 'sound/combat/hits/bladed/genchop (2).ogg', 'sound/combat/hits/bladed/genchop (3).ogg')
		if(BCLASS_CUT)
			return pick('sound/combat/hits/bladed/genslash (1).ogg', 'sound/combat/hits/bladed/genslash (2).ogg', 'sound/combat/hits/bladed/genslash (3).ogg')
		if(BCLASS_STAB, BCLASS_PICK)
			return pick('sound/combat/hits/bladed/genstab (1).ogg', 'sound/combat/hits/bladed/genstab (2).ogg', 'sound/combat/hits/bladed/genstab (3).ogg')
	return pick('sound/combat/hits/blunt/genblunt (1).ogg', 'sound/combat/hits/blunt/genblunt (2).ogg', 'sound/combat/hits/blunt/genblunt (3).ogg')

/obj/item/rogueweapon/throw_at(atom/target, range, speed, mob/thrower, spin, diagonals_first, datum/callback/callback, force)
	. = ..()
	if(. && throw_spin && isturf(loc))
		SpinAnimation(4, max(1, round(get_dist(src, target) / 4)))

// Strength and weapon skill matter, and so does throwing while running at the target
/obj/item/rogueweapon/get_thrown_damage(datum/thrownthing/throwingdatum)
	. = ..()
	var/mob/living/thrower = throwingdatum?.thrower
	if(!istype(thrower))
		return
	var/multiplier = 1 + clamp((thrower.STASTR - 10) * 0.05, -0.25, 0.5)
	if(associated_skill && thrower.mind)
		multiplier += thrower.mind.get_skill_level(associated_skill) * 0.05
	if(throwingdatum.speed > throw_speed)
		multiplier += 0.15
	return round(. * multiplier)

// Goes where the thrower aimed, depending on their skill, perception and the distance
/obj/item/rogueweapon/get_thrown_zone(datum/thrownthing/throwingdatum)
	var/mob/living/thrower = throwingdatum?.thrower
	if(!istype(thrower))
		return ..()
	var/accuracy = 60 + (thrower.STAPER - 10) * 3 - throwingdatum.dist_travelled * 4
	if(associated_skill && thrower.mind)
		accuracy += thrower.mind.get_skill_level(associated_skill) * 6
	return ran_zone(throwingdatum.target_zone, clamp(accuracy, 20, 95))

/obj/item/rogueweapon/on_thrown_hit(mob/living/target, damage, datum/thrownthing/throwingdatum)
	shake_camera(target, 3, 0.5)
	if(thrown_bclass != BCLASS_BLUNT || damage < 20)
		return
	// Heavy blunt things stagger people
	target.OffBalance(2 SECONDS)
	if(!target.buckled && !target.anchored && throwingdatum?.init_dir)
		step(target, throwingdatum.init_dir)

/obj/item/rogueweapon/get_dismemberment_chance(obj/item/bodypart/affecting, mob/user)
	if(!get_sharpness() || !affecting.can_dismember(src))
		return 0

	if(affecting.owner.stat == DEAD)
		return 200

	var/total_dam = affecting.get_damage()
	var/nuforce = get_complex_damage(src, user)
	var/pristine_blade = TRUE
	if(max_blade_int && dismember_blade_int)
		var/blade_int_modifier = (blade_int / dismember_blade_int)
		//blade is about as sharp as a brick it won't dismember shit
		if(blade_int_modifier <= 0.15)
			return 0
		nuforce *= blade_int_modifier
		pristine_blade = (blade_int >= (dismember_blade_int * 0.95))

	if(user)
		if(istype(user.rmb_intent, /datum/rmb_intent/weak))
			nuforce = 0
		else if(istype(user.rmb_intent, /datum/rmb_intent/strong))
			nuforce *= 2

		if(user.used_intent.blade_class == BCLASS_CHOP) //chopping attacks always attempt dismembering
			nuforce *= 2.1
		else if(user.used_intent.blade_class == BCLASS_CUT)
			if(!pristine_blade && (total_dam < affecting.max_damage * 0.9))
				return 0
		else if(user.used_intent.blade_class == BCLASS_STAB)
			return 0
		else
			return 0

	if(nuforce < 10)
		return 0

	var/probability = nuforce * (total_dam / affecting.max_damage)
	var/hard_dismember = HAS_TRAIT(affecting, TRAIT_HARDDISMEMBER)
	var/easy_dismember = affecting.rotted || affecting.skeletonized || HAS_TRAIT(affecting, TRAIT_EASYDISMEMBER)
	if(affecting.owner)
		if(!hard_dismember)
			hard_dismember = HAS_TRAIT(affecting.owner, TRAIT_HARDDISMEMBER)
		if(!easy_dismember)
			easy_dismember = HAS_TRAIT(affecting.owner, TRAIT_EASYDISMEMBER)
	if(hard_dismember)
		return min(probability, 5)
	else if(easy_dismember)
		return probability * 3
	return probability
