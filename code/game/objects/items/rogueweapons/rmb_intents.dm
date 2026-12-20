/datum/rmb_intent
	var/name = "intent"
	var/desc = ""
	var/icon_state = ""

///What right clicking someone does while in combat mode with this stance.
/datum/rmb_intent/proc/special_attack(mob/living/user, atom/target)
	return

/datum/rmb_intent/feint/special_attack(mob/living/user, atom/target)
	if(!isliving(target))
		return
	if(!user)
		return
	if(user.incapacitated())
		return
	if(user == target)
		to_chat(user, "<span class='danger'>I can't feint an attack on myself!</span>")
		return
	var/mob/living/L = target
	if(user.has_status_effect(/datum/status_effect/debuff/feintcd))
		to_chat(user, "<span class='warning'>It's too soon to feint again.</span>")
		return
	playsound(user, 'sound/combat/feint.ogg', 100, TRUE)
	user.visible_message("<span class='danger'>[user] feints an attack at [target]!</span>")
	user.apply_status_effect(/datum/status_effect/debuff/feintcd)
	if(!L.cmode)
		to_chat(user, "<span class='warning'>[L] has no guard to open.</span>")
		return
	if(L.d_intent == INTENT_DODGE)
		to_chat(user, "<span class='warning'>[L] is dodging, a feint does nothing.</span>")
		return
	L.riposte_until = 0
	L.apply_status_effect(/datum/status_effect/debuff/feinted)
	L.changeNext_move(4)
	L.Immobilize(5)
	to_chat(user, "<span class='notice'>[L] fell for my feint attack!</span>")
	to_chat(L, "<span class='danger'>I fall for [user]'s feint attack!</span>")

/datum/rmb_intent/riposte/special_attack(mob/living/user, atom/target)
	if(!user || user.incapacitated())
		return
	if(!user.ready_riposte())
		to_chat(user, "<span class='warning'>It's too soon to ready another riposte.</span>")

/datum/rmb_intent/aimed
	name = "aimed"
	desc = "Your attacks are more precise but have a longer recovery time. Higher critrate with precise attacks."
	icon_state = "rmbaimed"

/datum/rmb_intent/strong
	name = "strong"
	desc = "Your attacks have +2 strength but use more stamina, and longer recovery time. Parrying them is half again as tiring. Higher critrate with brutal attacks."
	icon_state = "rmbstrong"

/datum/rmb_intent/swift
	name = "swift"
	desc = "Your attacks have less recovery time but are less accurate."
	icon_state = "rmbswift"

/datum/rmb_intent/special
	name = "special"
	desc = "(RMB WHILE DEFENSE IS ACTIVE) A special attack that depends on the type of weapon you are using."
	icon_state = "rmbspecial"

/datum/rmb_intent/feint
	name = "feint"
	desc = "(RMB WHILE DEFENSE IS ACTIVE) A deceptive half-attack with no follow-through, meant to force your opponent to open their guard. Your next attack within three seconds can't be parried. Works once every ten seconds, and is useless against someone who is dodging."
	icon_state = "rmbfeint"

/datum/status_effect/debuff/feinted // You fell for a feint!
	id = "nofeint"
	duration = 30 //right clicking puts the feinter on a delay of over a second, so leave time to strike

/datum/status_effect/debuff/feintcd // Feint cooldown for the person that did the feint.
	id = "feintcd"
	duration = 100

/datum/status_effect/debuff/guardbroken // Ran out of stamina while parrying, can't defend.
	id = "guardbroken"
	duration = 20
	alert_type = /atom/movable/screen/alert/status_effect/guardbroken

/atom/movable/screen/alert/status_effect/guardbroken
	name = "Guard Broken"
	desc = "I was too tired to hold my guard! I can't defend myself!"
	icon_state = "off_balanced"

/datum/rmb_intent/riposte
	name = "defend"
	desc = "(RMB WHILE DEFENSE IS ACTIVE) Ready a riposte, which also happens when you switch to this. For one second, parrying an attack costs nothing and staggers the attacker. Can be readied once every four seconds. There is also no delay between dodge rolls."
	icon_state = "rmbdef"

/datum/rmb_intent/guard
	name = "guarde"
	desc = "(RMB WHILE DEFENSE IS ACTIVE) Raise your weapon, ready to attack any creature who moves onto the space you are guarding."
	icon_state = "rmbguard"

/datum/rmb_intent/weak
	name = "weak"
	desc = "Your attacks have -1 strength and will never critically-hit. Surgery steps can only be done with this intent. Useful for longer punishments, play-fighting, and bloodletting."
	icon_state = "rmbweak"
