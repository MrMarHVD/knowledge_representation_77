% =====================================================================
% Competency questions (report section 1.3), one predicate each.
% Run from this directory:
%   uv run python -m clingo world.lp story.lp rules.lp queries.lp
% =====================================================================

% CQ1: What artifact(s) would character C need to be able to cast spell S?
cq1_needed_artifact(C, S, A) :- can_cast_with(C, S, A), not can_cast(C, S).

% CQ2: What spells that a character can cast benefit from their current place?
cq2_boosted_here(C, S) :- boosted_spell(C, S).

% CQ3: Where should a character go to improve spell S?
cq3_improve_at(S, P) :- requires_element(S, E), condition_at(P, Cond), boosts_element(Cond, E).

% CQ4: Which ritual steps are required for ritual R, and which are completed in attempt Att?
cq4_required_step(R, St)    :- has_step(R, St).
cq4_completed_step(Att, St) :- has_completed_step(Att, St).
cq4_missing_step(Att, St)   :- missing_step(Att, St).

% CQ5: Which characters are humans that can cast spell S in place P?
cq5_human_caster(C, S, P) :- has_race(C, human), can_cast_at(C, S, P).

% CQ6: Which characters are proficient in fire magic, but not because of their race?
cq6_fire_not_by_race(C) :- has_access(C, fire), not innate(C, fire).

% CQ7: If character C goes to place P, which of their spells will be altered?
cq7_altered(C, P, S, lost)      :- spell_lost_at(C, S, P).
cq7_altered(C, P, S, gained)    :- spell_gained_at(C, S, P).
cq7_altered(C, P, S, boosted)   :- spell_boosted_at(C, S, P).
cq7_altered(C, P, S, unboosted) :- spell_unboosted_at(C, S, P).

% CQ8: Which new spells can character C unlock by mastering an additional element (mastery M)?
cq8_unlock_by_mastery(C, M, S) :- can_cast_if_mastered(C, S, M), not can_cast(C, S).

% CQ9: What elements does a character gain access to through their artifacts?
cq9_artifact_element(C, E) :- via_artifact(C, E).

% CQ10: Which advanced magical classes does a character qualify for?
cq10_advanced_class(C, Class) :- qualifies_for(C, Class), advanced_class(Class).

% CQ11: Which characters have access to an element through multiple sources?
cq11_multiple_sources(C, E) :- multiple_sources(C, E).

% CQ12: Which spells become available when character C equips artifact A?
cq12_spell_with_artifact(C, A, S) :- can_cast_with(C, S, A), not can_cast(C, S).

% CQ13: Which characters have the required skills and artifacts to cast spell S?
cq13_can_cast(C, S) :- can_cast(C, S).

% CQ14: Which characters meet the requirements to perform ritual R at place P?
cq14_can_perform_at(C, R, P) :- can_perform_at(C, R, P).

% CQ15: Which rituals can unlock new elemental abilities for a character?
cq15_ritual_unlocks(C, R, E) :-
    can_perform_at(C, R, _), ritual_grants_element(R, E), not has_access(C, E).

% CQ16: Which rituals require a combination of specific elements, artifacts, and skills?
cq16_combined_ritual(R) :-
    ritual_requires_element(R, _), requires_artifact(R, _), requires_skill(R, _).

#show violation/2.
#show cq1_needed_artifact/3.
#show cq2_boosted_here/2.
#show cq3_improve_at/2.
#show cq4_required_step/2.
#show cq4_completed_step/2.
#show cq4_missing_step/2.
#show cq5_human_caster/3.
#show cq6_fire_not_by_race/1.
#show cq7_altered/4.
#show cq8_unlock_by_mastery/3.
#show cq9_artifact_element/2.
#show cq10_advanced_class/2.
#show cq11_multiple_sources/2.
#show cq12_spell_with_artifact/3.
#show cq13_can_cast/2.
#show cq14_can_perform_at/3.
#show cq15_ritual_unlocks/3.
#show cq16_combined_ritual/1.
