% =====================================================================
% Story facts: one example scenario (characters, places, conditions,
% ritual attempts). Swap this file out to model a different story.
% =====================================================================

% --- Places and conditions -------------------------------------------
volcano(emberPeak).
has_condition(emberPeak, fireBoost1).
elemental_boost(fireBoost1). boosts_element(fireBoost1, fire).

anti_magic_zone(silentVault).
has_condition(silentVault, suppression1).
magic_suppression(suppression1).

forest(whisperwood).
has_condition(whisperwood, sanctity1).
sanctity(sanctity1).
temple(oldTemple).
located_in(oldTemple, whisperwood).   % the temple inherits the forest's sanctity

ruins(fallenKeep).

% --- Characters ------------------------------------------------------
% Aria: elf at the volcano; learned fire, water through an amulet.
character(aria).
has_race(aria, elf).
has_mastered(aria, basicSpellcasting).
has_mastered(aria, fireMastery).
equips(aria, waterAmulet).
current_place(aria, emberPeak).

% Borin: dwarf in an anti-magic zone; only his innate earth survives.
character(borin).
has_race(borin, dwarf).
has_mastered(borin, basicSpellcasting).
has_mastered(borin, earthMastery).
has_mastered(borin, waterMastery).
equips(borin, fireStaff).
current_place(borin, silentVault).

% Morwen: human dark mage, currently on sacred ground.
character(morwen).
has_race(morwen, human).
has_mastered(morwen, darkMastery).
equips(morwen, ancientGrimoire).
possesses(morwen, bloodChalice).
current_place(morwen, oldTemple).

% Tom: human with no magic at all.
character(tom).
has_race(tom, human).
current_place(tom, fallenKeep).

% --- Ritual attempts -------------------------------------------------
ritual_attempt(attempt1).
attempt_of(attempt1, resurrectionRitual).
performed_by(attempt1, morwen).
performed_at(attempt1, fallenKeep).
has_completed_step(attempt1, drawMagicCircle).
has_completed_step(attempt1, reciteIncantation).   % placeArtifact was skipped
