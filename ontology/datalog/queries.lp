% =====================================================================
% Competency questions, one named predicate each, plus #show directives.
% Run:  clingo world.lp story.lp rules.lp queries.lp
% =====================================================================

% Which spells that a character can cast benefit from their current place?
cq_boosted_here(C, S) :- boosted_spell(C, S).

% Which characters are humans that can cast spell S in their current place P?
cq_human_caster(C, S, P) :- has_race(C, human), current_place(C, P), can_cast(C, S).

% Which characters have access to fire, but not because of their race?
cq_fire_not_by_race(C) :- has_access(C, fire), not innate(C, fire).

% Where should a character go to improve spell S?
cq_improve_at(S, P) :- requires_element(S, E), has_condition(P, Cond), boosts_element(Cond, E).

% What elements does a character gain access to through their artifacts?
cq_artifact_elements(C, E) :- via_artifact(C, E).

% Which new spells could a character unlock by gaining exactly one more element?
lacks_other_element(C, S, E) :- lacks_element(C, S, E), lacks_element(C, S, E2), E != E2.
cq_unlockable(C, S, E) :-
    lacks_element(C, S, E),
    not lacks_other_element(C, S, E),
    not lacks_skill(C, S).

% Which ritual steps are required, and which are still missing, for an attempt?
cq_missing_step(Att, St) :- missing_step(Att, St).

#show can_cast/2.
#show active/2.
#show mage/1. #show sorcerer/1. #show wizard/1. #show artificer/1.
#show elementalist/1. #show necromancer/1. #show mundane/1. #show suppressed_character/1.
#show can_perform/2.
#show ritual_complete/1.
#show out_of_order/2.
#show violation/2.
#show cq_boosted_here/2.
#show cq_human_caster/3.
#show cq_fire_not_by_race/1.
#show cq_improve_at/2.
#show cq_artifact_elements/2.
#show cq_unlockable/3.
#show cq_missing_step/2.
