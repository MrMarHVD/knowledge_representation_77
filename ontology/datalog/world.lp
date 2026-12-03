% =====================================================================
% World facts: the fixed rules of the magic system.
% These hold in every story (OWL: named individuals + their assertions).
% =====================================================================

% --- Elements --------------------------------------------------------
primal(fire). primal(water). primal(earth). primal(air).
spirit(light). spirit(dark).

composite(steam).     direct_component(steam, fire).     direct_component(steam, water).
composite(ice).       direct_component(ice, water).      direct_component(ice, air).
composite(lightning). direct_component(lightning, fire). direct_component(lightning, air).
composite(lava).      direct_component(lava, fire).      direct_component(lava, earth).
composite(mud).       direct_component(mud, water).      direct_component(mud, earth).
composite(sand).      direct_component(sand, earth).     direct_component(sand, air).

% --- Races -----------------------------------------------------------
race(human).                              % grants no element
race(elf).     race_grants(elf, air).
race(dwarf).   race_grants(dwarf, earth).
race(phoenix). race_grants(phoenix, fire).
race(dragon).  race_grants(dragon, fire).
race(demon).   race_grants(demon, dark).
race(angel).   race_grants(angel, light).

% --- Skills ----------------------------------------------------------
skill(basicSpellcasting).
skill(ritualKnowledge).
element_mastery(fireMastery).  mastery_of(fireMastery, fire).
element_mastery(waterMastery). mastery_of(waterMastery, water).
element_mastery(earthMastery). mastery_of(earthMastery, earth).
element_mastery(airMastery).   mastery_of(airMastery, air).
element_mastery(lightMastery). mastery_of(lightMastery, light).
element_mastery(darkMastery).  mastery_of(darkMastery, dark).

% A skill that must be acquired before another one (closed transitively in rules.lp).
prerequisite(fireMastery, basicSpellcasting).
prerequisite(waterMastery, basicSpellcasting).
prerequisite(earthMastery, basicSpellcasting).
prerequisite(airMastery, basicSpellcasting).
prerequisite(lightMastery, basicSpellcasting).
prerequisite(ritualKnowledge, basicSpellcasting).
prerequisite(darkMastery, ritualKnowledge).

% --- Spells ----------------------------------------------------------
% Every spell except raiseDead requires basicSpellcasting.
spell(fireball).        requires_element(fireball, fire).             requires_skill(fireball, basicSpellcasting).
spell(waterJet).        requires_element(waterJet, water).            requires_skill(waterJet, basicSpellcasting).
spell(stoneWall).       requires_element(stoneWall, earth).           requires_skill(stoneWall, basicSpellcasting).
spell(gust).            requires_element(gust, air).                  requires_skill(gust, basicSpellcasting).
spell(steamBlast).      requires_element(steamBlast, steam).          requires_skill(steamBlast, basicSpellcasting).
spell(iceBlast).        requires_element(iceBlast, ice).              requires_skill(iceBlast, basicSpellcasting).
spell(lightningStrike). requires_element(lightningStrike, lightning). requires_skill(lightningStrike, basicSpellcasting).
spell(lavaBurst).       requires_element(lavaBurst, lava).            requires_skill(lavaBurst, basicSpellcasting).
spell(mudTrap).         requires_element(mudTrap, mud).               requires_skill(mudTrap, basicSpellcasting).
spell(sandstorm).       requires_element(sandstorm, sand).            requires_skill(sandstorm, basicSpellcasting).
spell(healingLight).    requires_element(healingLight, light).        requires_skill(healingLight, basicSpellcasting).
spell(shadowBolt).      requires_element(shadowBolt, dark).           requires_skill(shadowBolt, basicSpellcasting).
spell(raiseDead).       requires_element(raiseDead, dark).            requires_skill(raiseDead, ritualKnowledge).

% --- Artifacts -------------------------------------------------------
artifact(fireStaff).       grants_element(fireStaff, fire).
artifact(waterAmulet).     grants_element(waterAmulet, water).
artifact(earthGauntlet).   grants_element(earthGauntlet, earth).
artifact(windCloak).       grants_element(windCloak, air).
artifact(ancientGrimoire). grants_skill(ancientGrimoire, ritualKnowledge).
artifact(magicRing).       grants_element(magicRing, lightning).
artifact(bloodChalice).

% --- Ritual steps (one global order shared by all rituals) -----------
ritual_step(drawMagicCircle).
ritual_step(placeArtifact).
ritual_step(channelElement).
ritual_step(reciteIncantation).
ritual_step(offerSacrifice).
precedes(drawMagicCircle, placeArtifact).
precedes(placeArtifact, channelElement).
precedes(channelElement, reciteIncantation).
precedes(reciteIncantation, offerSacrifice).

% --- Rituals ---------------------------------------------------------
ritual(summoningRitual).
has_step(summoningRitual, drawMagicCircle).
has_step(summoningRitual, reciteIncantation).
has_step(summoningRitual, offerSacrifice).
ritual_requires_element(summoningRitual, dark).
requires_skill(summoningRitual, ritualKnowledge).
requires_artifact(summoningRitual, bloodChalice).
ritual_grants_element(summoningRitual, fire).   % an infernal servant lends its fire

ritual(resurrectionRitual).
has_step(resurrectionRitual, drawMagicCircle).
has_step(resurrectionRitual, channelElement).
has_step(resurrectionRitual, reciteIncantation).
ritual_requires_element(resurrectionRitual, light).
requires_skill(resurrectionRitual, ritualKnowledge).

ritual(elementalFusionRitual).
has_step(elementalFusionRitual, drawMagicCircle).
has_step(elementalFusionRitual, placeArtifact).
has_step(elementalFusionRitual, channelElement).
has_step(elementalFusionRitual, reciteIncantation).
ritual_requires_element(elementalFusionRitual, earth).
requires_skill(elementalFusionRitual, ritualKnowledge).
requires_artifact(elementalFusionRitual, earthGauntlet).
ritual_grants_element(elementalFusionRitual, lava).
