% =====================================================================
% Story facts: one example scenario (characters, places, conditions,
% ritual attempts). Swap this file out to model a different story.
% =====================================================================

% --- Conditions ------------------------------------------------------
elemental_boost(fireBoost).  boosts_element(fireBoost, fire).
elemental_boost(waterBoost). boosts_element(waterBoost, water).
elemental_boost(airBoost).   boosts_element(airBoost, air).
sanctity(holyAura).
magic_suppression(nullField).

% --- Places ----------------------------------------------------------
volcano(emberPeak).    has_condition(emberPeak, fireBoost).
ocean(deepBlue).       has_condition(deepBlue, waterBoost).
forest(whisperwood).   has_condition(whisperwood, airBoost).
ruins(fallenKeep).     located_in(fallenKeep, whisperwood).   % inherits the forest's air boost
temple(oldTemple).     has_condition(oldTemple, holyAura).
ruins(silentVault).    has_condition(silentVault, nullField).

% --- Characters ------------------------------------------------------
% Aria: elf with learned fire and an amulet of water -> steam, ice, lightning.
character(aria).
has_race(aria, elf).
has_mastered(aria, basicSpellcasting).
has_mastered(aria, fireMastery).
equips(aria, waterAmulet).
current_place(aria, emberPeak).

% Borin: dwarf elementalist stuck in an anti-magic zone; only innate earth survives.
character(borin).
has_race(borin, dwarf).
has_mastered(borin, basicSpellcasting).
has_mastered(borin, earthMastery).
has_mastered(borin, waterMastery).
equips(borin, fireStaff).
current_place(borin, silentVault).

% Morwen: human necromancer on sacred ground, so her dark magic is blocked.
character(morwen).
has_race(morwen, human).
has_mastered(morwen, basicSpellcasting).
has_mastered(morwen, darkMastery).
equips(morwen, ancientGrimoire).
possesses(morwen, bloodChalice).
current_place(morwen, oldTemple).

% Tom: human with no magic at all.
character(tom).
has_race(tom, human).
current_place(tom, fallenKeep).

% Ignis: dragon with fire from both race and mastery, wearing the lightning ring.
character(ignis).
has_race(ignis, dragon).
has_mastered(ignis, basicSpellcasting).
has_mastered(ignis, fireMastery).
equips(ignis, magicRing).
current_place(ignis, deepBlue).

% Seraphina: angel healer who knows rituals.
character(seraphina).
has_race(seraphina, angel).
has_mastered(seraphina, basicSpellcasting).
has_mastered(seraphina, lightMastery).
has_mastered(seraphina, ritualKnowledge).
current_place(seraphina, oldTemple).

% Eldrin: human archmage with an earth gauntlet.
character(eldrin).
has_race(eldrin, human).
has_mastered(eldrin, basicSpellcasting).
has_mastered(eldrin, fireMastery).
has_mastered(eldrin, waterMastery).
has_mastered(eldrin, airMastery).
has_mastered(eldrin, ritualKnowledge).
equips(eldrin, earthGauntlet).
current_place(eldrin, fallenKeep).

% --- Ritual attempts -------------------------------------------------
% Morwen skipped reciteIncantation: incomplete and out of order.
ritual_attempt(attempt1).
attempt_of(attempt1, summoningRitual).
performed_by(attempt1, morwen).
performed_at(attempt1, fallenKeep).
has_completed_step(attempt1, drawMagicCircle).
has_completed_step(attempt1, offerSacrifice).

% Seraphina completed a resurrection.
ritual_attempt(attempt2).
attempt_of(attempt2, resurrectionRitual).
performed_by(attempt2, seraphina).
performed_at(attempt2, oldTemple).
has_completed_step(attempt2, drawMagicCircle).
has_completed_step(attempt2, channelElement).
has_completed_step(attempt2, reciteIncantation).

% Eldrin completed an elemental fusion and gained lava from it.
ritual_attempt(attempt3).
attempt_of(attempt3, elementalFusionRitual).
performed_by(attempt3, eldrin).
performed_at(attempt3, fallenKeep).
has_completed_step(attempt3, drawMagicCircle).
has_completed_step(attempt3, placeArtifact).
has_completed_step(attempt3, channelElement).
has_completed_step(attempt3, reciteIncantation).
