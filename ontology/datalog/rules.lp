% =====================================================================
% Rules: everything derived from the world and story facts.
% Negation ("not") is stratified: no predicate depends on its own negation.
% =====================================================================

% --- Class hierarchy -------------------------------------------------
element(X) :- primal(X).
element(X) :- composite(X).
element(X) :- spirit(X).
skill(X) :- element_mastery(X).

place(X) :- volcano(X).
place(X) :- ocean(X).
place(X) :- forest(X).
place(X) :- temple(X).
place(X) :- ruins(X).

condition(X) :- elemental_boost(X).
condition(X) :- magic_suppression(X).
condition(X) :- sanctity(X).

primal_spell(S)    :- requires_element(S, E), primal(E).
composite_spell(S) :- requires_element(S, E), composite(E).
forbidden_spell(S) :- requires_element(S, dark).
fire_spell(S)      :- requires_element(S, fire).
fire_spell(S)      :- requires_element(S, E), has_component(E, fire).

forbidden_ritual(R) :- ritual_requires_element(R, dark).

% --- Property hierarchy and inverses ---------------------------------
possesses(C, A) :- equips(C, A).
owned_by(A, C)  :- possesses(C, A).
has_skill(C, S) :- has_mastered(C, S).
required_by(E, S) :- requires_element(S, E).

% --- Transitive closures ---------------------------------------------
within(P, Q) :- located_in(P, Q).
within(P, R) :- located_in(P, Q), within(Q, R).

has_component(X, Y) :- direct_component(X, Y).
has_component(X, Z) :- direct_component(X, Y), has_component(Y, Z).

before(A, B) :- precedes(A, B).
before(A, C) :- precedes(A, B), before(B, C).

requires_before(S, K) :- prerequisite(S, K).
requires_before(S, K) :- prerequisite(S, J), requires_before(J, K).

% --- Conditions at places --------------------------------------------
% A place has its own conditions plus those of every place containing it.
condition_at(P, Cond) :- has_condition(P, Cond).
condition_at(P, Cond) :- within(P, Q), has_condition(Q, Cond).

suppressed_at(P)  :- condition_at(P, Cond), magic_suppression(Cond).
sanctified_at(P)  :- condition_at(P, Cond), sanctity(Cond).

anti_magic_zone(P) :- suppressed_at(P).
sacred_ground(P)   :- sanctified_at(P).
empowered_zone(P)  :- condition_at(P, Cond), elemental_boost(Cond).

affected_by(C, Cond) :- current_place(C, P), condition_at(P, Cond).
suppressed(C) :- current_place(C, P), suppressed_at(P).

% --- Where a character's elements and skills come from ----------------
innate(C, E)       :- has_race(C, R), race_grants(R, E).
learned(C, E)      :- has_mastered(C, S), mastery_of(S, E).
via_artifact(C, E) :- equips(C, A), grants_element(A, E).
has_skill(C, S)    :- equips(C, A), grants_skill(A, S).

ritual_complete(Att)  :- ritual_attempt(Att), not has_missing_step(Att).
via_ritual(C, E) :-
    performed_by(Att, C), attempt_of(Att, R),
    ritual_complete(Att), ritual_grants_element(R, E).

has_access(C, E) :- innate(C, E).
has_access(C, E) :- learned(C, E).
has_access(C, E) :- via_artifact(C, E).
has_access(C, E) :- via_ritual(C, E).
% Access to both components of a composite gives access to the composite.
has_access(C, X) :-
    composite(X),
    direct_component(X, A), has_access(C, A),
    direct_component(X, B), has_access(C, B),
    A != B.

access_via(C, E, race)        :- innate(C, E).
access_via(C, E, mastery)     :- learned(C, E).
access_via(C, E, artifact)    :- via_artifact(C, E).
access_via(C, E, ritual)      :- via_ritual(C, E).
access_via(C, X, combination) :-
    composite(X),
    direct_component(X, A), has_access(C, A),
    direct_component(X, B), has_access(C, B),
    A != B.

multiple_sources(C, E) :- access_via(C, E, S1), access_via(C, E, S2), S1 != S2.

has_any_access(C) :- has_access(C, _).

% --- Active elements at a place --------------------------------------
% Innate magic always works; everything else is switched off by suppression.
active_at(C, E, P) :- innate(C, E), place(P).
active_at(C, E, P) :- learned(C, E),      place(P), not suppressed_at(P).
active_at(C, E, P) :- via_artifact(C, E), place(P), not suppressed_at(P).
active_at(C, E, P) :- via_ritual(C, E),   place(P), not suppressed_at(P).
active_at(C, X, P) :-
    composite(X),
    direct_component(X, A), active_at(C, A, P),
    direct_component(X, B), active_at(C, B, P),
    A != B.

active(C, E) :- current_place(C, P), active_at(C, E, P).

% --- Spellcasting at a place -----------------------------------------
lacks_at(C, S, P) :- character(C), place(P), spell(S), requires_element(S, E), not active_at(C, E, P).
lacks_at(C, S, P) :- character(C), place(P), spell(S), requires_skill(S, K), not has_skill(C, K).

% Sanctity forbids dark magic.
blocked_at(S, P) :- forbidden_spell(S), sanctified_at(P).

can_cast_at(C, S, P) :- character(C), spell(S), place(P), not lacks_at(C, S, P), not blocked_at(S, P).
can_cast(C, S) :- current_place(C, P), can_cast_at(C, S, P).

boosted_at(C, S, P) :-
    can_cast_at(C, S, P), requires_element(S, E),
    condition_at(P, Cond), boosts_element(Cond, E).
boosted_spell(C, S) :- current_place(C, P), boosted_at(C, S, P).

% --- What if the character moved to place P? -------------------------
spell_lost_at(C, S, P)    :- can_cast(C, S), place(P), not can_cast_at(C, S, P).
spell_gained_at(C, S, P)  :- can_cast_at(C, S, P), not can_cast(C, S).
spell_boosted_at(C, S, P) :- boosted_at(C, S, P), not boosted_spell(C, S).
spell_unboosted_at(C, S, P) :- boosted_spell(C, S), place(P), not boosted_at(C, S, P).

% --- What if the character equipped artifact A (at their current place)?
active_with(C, E, A) :- active(C, E), artifact(A).
active_with(C, E, A) :- character(C), grants_element(A, E), not suppressed(C).
active_with(C, X, A) :-
    composite(X),
    direct_component(X, E1), active_with(C, E1, A),
    direct_component(X, E2), active_with(C, E2, A),
    E1 != E2.

has_skill_with(C, K, A) :- has_skill(C, K), artifact(A).
has_skill_with(C, K, A) :- character(C), grants_skill(A, K).

blocked(C, S) :- current_place(C, P), blocked_at(S, P).

lacks_with(C, S, A) :- character(C), artifact(A), spell(S), requires_element(S, E), not active_with(C, E, A).
lacks_with(C, S, A) :- character(C), artifact(A), spell(S), requires_skill(S, K), not has_skill_with(C, K, A).

can_cast_with(C, S, A) :- character(C), spell(S), artifact(A), not lacks_with(C, S, A), not blocked(C, S).

% --- What if the character mastered one more element? -----------------
missing_prerequisite(C, M) :- character(C), requires_before(M, K), not has_skill(C, K).
can_learn(C, M) :-
    character(C), element_mastery(M),
    not has_mastered(C, M), not missing_prerequisite(C, M).

active_if_mastered(C, E, M) :- active(C, E), can_learn(C, M).
active_if_mastered(C, E, M) :- can_learn(C, M), mastery_of(M, E), not suppressed(C).
active_if_mastered(C, X, M) :-
    composite(X),
    direct_component(X, E1), active_if_mastered(C, E1, M),
    direct_component(X, E2), active_if_mastered(C, E2, M),
    E1 != E2.

lacks_if_mastered(C, S, M) :- can_learn(C, M), spell(S), requires_element(S, E), not active_if_mastered(C, E, M).
lacks_if_mastered(C, S, M) :- can_learn(C, M), spell(S), requires_skill(S, K), not has_skill(C, K).

can_cast_if_mastered(C, S, M) :-
    can_learn(C, M), spell(S),
    not lacks_if_mastered(C, S, M), not blocked(C, S).

% --- Rituals ---------------------------------------------------------
lacks_ritual_at(C, R, P) :- character(C), place(P), ritual_requires_element(R, E), not active_at(C, E, P).
lacks_ritual_at(C, R, P) :- character(C), place(P), ritual(R), requires_skill(R, K), not has_skill(C, K).
lacks_ritual_at(C, R, P) :- character(C), place(P), requires_artifact(R, A), not possesses(C, A).

ritual_blocked_at(R, P) :- forbidden_ritual(R), sanctified_at(P).

can_perform_at(C, R, P) :-
    character(C), ritual(R), place(P),
    not lacks_ritual_at(C, R, P), not ritual_blocked_at(R, P).
can_perform(C, R) :- current_place(C, P), can_perform_at(C, R, P).

missing_step(Att, St) :- attempt_of(Att, R), has_step(R, St), not has_completed_step(Att, St).
has_missing_step(Att) :- missing_step(Att, _).

% A completed step whose earlier step (in the global order) was not completed.
out_of_order(Att, St) :-
    has_completed_step(Att, St), attempt_of(Att, R),
    has_step(R, Earlier), before(Earlier, St),
    not has_completed_step(Att, Earlier).

% --- Defined character classes ---------------------------------------
mage(C)        :- character(C), has_any_access(C).
sorcerer(C)    :- innate(C, _).
wizard(C)      :- has_mastered(C, S), element_mastery(S).
artificer(C)   :- via_artifact(C, _).
pyromancer(C)  :- has_access(C, fire).
hydromancer(C) :- has_access(C, water).
geomancer(C)   :- has_access(C, earth).
aeromancer(C)  :- has_access(C, air).
healer(C)      :- has_mastered(C, lightMastery).
necromancer(C) :- has_access(C, dark), has_skill(C, ritualKnowledge).
elementalist(C) :-
    has_mastered(C, S1), element_mastery(S1),
    has_mastered(C, S2), element_mastery(S2),
    S1 != S2.
archmage(C) :-
    has_mastered(C, S1), element_mastery(S1),
    has_mastered(C, S2), element_mastery(S2),
    has_mastered(C, S3), element_mastery(S3),
    S1 != S2, S1 != S3, S2 != S3,
    has_skill(C, ritualKnowledge).
suppressed_character(C) :- suppressed(C).
mundane(C)     :- character(C), not has_any_access(C).

advanced(C) :- elementalist(C).
advanced(C) :- archmage(C).
advanced(C) :- necromancer(C).

% Reified class membership, so one query can list every class of a character.
qualifies_for(C, mage)         :- mage(C).
qualifies_for(C, sorcerer)     :- sorcerer(C).
qualifies_for(C, wizard)       :- wizard(C).
qualifies_for(C, artificer)    :- artificer(C).
qualifies_for(C, pyromancer)   :- pyromancer(C).
qualifies_for(C, hydromancer)  :- hydromancer(C).
qualifies_for(C, geomancer)    :- geomancer(C).
qualifies_for(C, aeromancer)   :- aeromancer(C).
qualifies_for(C, healer)       :- healer(C).
qualifies_for(C, necromancer)  :- necromancer(C).
qualifies_for(C, elementalist) :- elementalist(C).
qualifies_for(C, archmage)     :- archmage(C).

advanced_class(elementalist).
advanced_class(archmage).
advanced_class(necromancer).

% --- Integrity constraints (OWL: functional properties, disjointness) --
% A consistent knowledge base derives no violation/2 atoms.
violation(multiple_races, C)  :- has_race(C, R1), has_race(C, R2), R1 != R2.
violation(multiple_places, C) :- current_place(C, P1), current_place(C, P2), P1 != P2.
violation(primal_and_composite, X) :- primal(X), composite(X).
violation(mastered_without_prerequisite, C) :- has_mastered(C, M), missing_prerequisite(C, M).

has_two_primal_parts(X) :-
    direct_component(X, A), primal(A),
    direct_component(X, B), primal(B),
    A != B.
violation(composite_without_two_primals, X) :- composite(X), not has_two_primal_parts(X).
