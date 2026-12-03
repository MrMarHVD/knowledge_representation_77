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
place(X) :- anti_magic_zone(X).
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

% --- Property chains: where a character's elements and skills come from
innate(C, E)       :- has_race(C, R), race_grants(R, E).
learned(C, E)      :- has_mastered(C, S), mastery_of(S, E).
via_artifact(C, E) :- equips(C, A), grants_element(A, E).
has_skill(C, S)    :- equips(C, A), grants_skill(A, S).

has_access(C, E) :- innate(C, E).
has_access(C, E) :- learned(C, E).
has_access(C, E) :- via_artifact(C, E).

affected_by(C, Cond) :- current_place(C, P), has_condition(P, Cond).
affected_by(C, Cond) :- current_place(C, P), within(P, Q), has_condition(Q, Cond).

% --- Negation as failure: what is usable right now --------------------
suppressed(C) :- affected_by(C, Cond), magic_suppression(Cond).

% Innate magic survives suppression; learned and artifact magic do not.
active(C, E) :- innate(C, E).
active(C, E) :- learned(C, E), not suppressed(C).
active(C, E) :- via_artifact(C, E), not suppressed(C).

has_any_access(C) :- has_access(C, _).

% --- Defined character classes ---------------------------------------
mage(C)       :- character(C), has_any_access(C).
sorcerer(C)   :- innate(C, _).
wizard(C)     :- has_mastered(C, S), element_mastery(S).
artificer(C)  :- via_artifact(C, _).
pyromancer(C) :- has_access(C, fire).
hydromancer(C):- has_access(C, water).
geomancer(C)  :- has_access(C, earth).
necromancer(C):- has_access(C, dark), has_skill(C, ritualKnowledge).
elementalist(C) :-
    has_mastered(C, S1), element_mastery(S1),
    has_mastered(C, S2), element_mastery(S2),
    S1 != S2.
suppressed_character(C) :- suppressed(C).
mundane(C)    :- character(C), not has_any_access(C).

% --- Spellcasting ----------------------------------------------------
% "C meets every requirement of S" = "no requirement of S is missing for C".
lacks_element(C, S, E) :- character(C), requires_element(S, E), spell(S), not active(C, E).
lacks_skill(C, S)      :- character(C), spell(S), requires_skill(S, K), not has_skill(C, K).
lacks_spell_req(C, S)  :- lacks_element(C, S, _).
lacks_spell_req(C, S)  :- lacks_skill(C, S).

% Sanctity forbids dark magic.
blocked(C, S) :- forbidden_spell(S), affected_by(C, Cond), sanctity(Cond).

can_cast(C, S) :- character(C), spell(S), not lacks_spell_req(C, S), not blocked(C, S).

boosted_spell(C, S) :-
    can_cast(C, S), requires_element(S, E),
    affected_by(C, Cond), boosts_element(Cond, E).

% --- Rituals ---------------------------------------------------------
lacks_ritual_req(C, R) :- character(C), ritual(R), ritual_requires_element(R, E), not active(C, E).
lacks_ritual_req(C, R) :- character(C), ritual(R), requires_skill(R, K), not has_skill(C, K).
lacks_ritual_req(C, R) :- character(C), ritual(R), requires_artifact(R, A), not possesses(C, A).

can_perform(C, R) :- character(C), ritual(R), not lacks_ritual_req(C, R).

missing_step(Att, St) :- attempt_of(Att, R), has_step(R, St), not has_completed_step(Att, St).
has_missing_step(Att) :- missing_step(Att, _).
ritual_complete(Att)  :- ritual_attempt(Att), not has_missing_step(Att).

% A completed step whose earlier step was not completed.
out_of_order(Att, St) :-
    has_completed_step(Att, St), attempt_of(Att, R),
    has_step(R, Earlier), before(Earlier, St),
    not has_completed_step(Att, Earlier).

% --- Integrity constraints (OWL: functional properties, disjointness) --
% A consistent knowledge base derives no violation/2 atoms.
violation(multiple_races, C)  :- has_race(C, R1), has_race(C, R2), R1 != R2.
violation(multiple_places, C) :- current_place(C, P1), current_place(C, P2), P1 != P2.
violation(primal_and_composite, X) :- primal(X), composite(X).

has_two_primal_parts(X) :-
    direct_component(X, A), primal(A),
    direct_component(X, B), primal(B),
    A != B.
violation(composite_without_two_primals, X) :- composite(X), not has_two_primal_parts(X).
