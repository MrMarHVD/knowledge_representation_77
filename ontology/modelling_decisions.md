# Modelling decisions

Decisions made while implementing the Datalog knowledge base (`datalog/`) that go beyond the current terms table. The OWL ontology should follow them so both formalisations model the same domain.

## Elements

- Access to both components of a composite element gives access to the composite (e.g. fire + water → steam). Not expressible as an OWL property chain.
- Elements gained through a completed ritual or through a composite combination count as sources of `hasAccessToElement`.

## Skills

- Every spell except `raiseDead` requires `basicSpellcasting`.
- `raiseDead` requires `dark` and `ritualKnowledge` only.
- Prerequisites (`prerequisite`, transitive):
  - `fireMastery`, `waterMastery`, `earthMastery`, `airMastery`, `lightMastery` → `basicSpellcasting`
  - `ritualKnowledge` → `basicSpellcasting`
  - `darkMastery` → `ritualKnowledge`
- Skills granted by an artifact (`ancientGrimoire` → `ritualKnowledge`) bypass prerequisites.
- Mastering a skill without its prerequisites is a consistency violation.

## Artifacts

- `magicRing` grants `lightning`.

## Rituals

| Ritual | Steps | Requires | Grants |
|---|---|---|---|
| `summoningRitual` | drawMagicCircle, reciteIncantation, offerSacrifice | `dark`, `ritualKnowledge`, `bloodChalice` | `fire` |
| `resurrectionRitual` | drawMagicCircle, channelElement, reciteIncantation | `light`, `ritualKnowledge` | — |
| `elementalFusionRitual` | drawMagicCircle, placeArtifact, channelElement, reciteIncantation | `earth`, `ritualKnowledge`, `earthGauntlet` | `lava` |

- `resurrectionRitual` requires `light` (previously `dark`).
- One global step order shared by all rituals: drawMagicCircle → placeArtifact → channelElement → reciteIncantation → offerSacrifice. `precedes` relates RitualSteps directly.
- Remove `OrderedStep`, `hasOrderedStep`, `ofStep` from the terms table.
- Rituals have no place requirement. Remove `ritualRequiresPlace`. Places restrict rituals only through their conditions.
- `ForbiddenRitual` = Ritual requiring `dark`.
- Elements gained from a ritual are deactivated by `MagicSuppression`, like learned and artifact elements.

## Places and conditions

- A place is affected by its own conditions and those of every place it is located in.
- `Sanctity` blocks forbidden spells and forbidden rituals. It does not boost `light`.
- `ElementalBoost` only marks a spell as boosted; it never affects whether it can be cast. It applies only to the element the spell directly requires.
- "Typical" conditions of `Volcano`, `Ocean` and `Temple` are asserted per place, not inferred from the place type.
- `AntiMagicZone`, `SacredGround` and `EmpoweredZone` are derived from the place's conditions.

## Character classes

- `Archmage`: at least three distinct elemental mastery skills and the skill `ritualKnowledge` (from any source, not necessarily mastered).
- `AdvancedClass` = `Elementalist` ⊔ `Archmage` ⊔ `Necromancer`.

## Spellcasting and rituals

- `canCast` and `canPerform` are evaluated at the character's current place.

## Competency question interpretation

- CQ1, CQ12: one additional artifact, equipped at the character's current place.
- CQ5, CQ14: evaluated for every place, not only the current one.
- CQ7: altered = spell lost, gained, newly boosted, or no longer boosted at the new place.
- CQ8: one additional mastery whose prerequisites the character already meets.
- CQ15: rituals the character can perform somewhere that grant an element they lack.
