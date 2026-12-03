% =====================================================================
% World facts: the fixed rules of the magic system.
% These hold in every story (OWL: named individuals + their assertions).
% =====================================================================

% --- Elements --------------------------------------------------------
primal(fire). primal(water). primal(earth). primal(air).
spirit(light). spirit(dark).
composite(steam). composite(lava).

direct_component(steam, fire). direct_component(steam, water).
direct_component(lava, fire).  direct_component(lava, earth).

% --- Races -----------------------------------------------------------
race(human). race(elf). race(dwarf). race(demon).
race_grants(elf, air).
race_grants(dwarf, earth).
race_grants(demon, dark).

% --- Skills ----------------------------------------------------------
skill(basicSpellcasting). skill(ritualKnowledge).
element_mastery(fireMastery).  mastery_of(fireMastery, fire).
element_mastery(waterMastery). mastery_of(waterMastery, water).
element_mastery(earthMastery). mastery_of(earthMastery, earth).
element_mastery(darkMastery).  mastery_of(darkMastery, dark).

% --- Spells ----------------------------------------------------------
spell(fireball).   requires_element(fireball, fire).   requires_skill(fireball, basicSpellcasting).
spell(waterJet).   requires_element(waterJet, water).  requires_skill(waterJet, basicSpellcasting).
spell(steamBlast). requires_element(steamBlast, steam).
spell(shadowBolt). requires_element(shadowBolt, dark).
spell(raiseDead).  requires_element(raiseDead, dark).  requires_skill(raiseDead, ritualKnowledge).

% --- Artifacts -------------------------------------------------------
artifact(fireStaff).       grants_element(fireStaff, fire).
artifact(waterAmulet).     grants_element(waterAmulet, water).
artifact(ancientGrimoire). grants_skill(ancientGrimoire, ritualKnowledge).
artifact(bloodChalice).

% --- Rituals ---------------------------------------------------------
ritual(resurrectionRitual).
has_step(resurrectionRitual, drawMagicCircle).
has_step(resurrectionRitual, placeArtifact).
has_step(resurrectionRitual, reciteIncantation).
precedes(drawMagicCircle, placeArtifact).
precedes(placeArtifact, reciteIncantation).
requires_artifact(resurrectionRitual, bloodChalice).
ritual_requires_element(resurrectionRitual, dark).
requires_skill(resurrectionRitual, ritualKnowledge).
