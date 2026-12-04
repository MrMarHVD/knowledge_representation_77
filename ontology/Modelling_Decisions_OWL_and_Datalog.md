# Modelling decisions — OWL and Datalog

Decisions made while implementing and comparing the two knowledge bases. This document supplements `ontology/modelling_decisions.md` on the `datalog` branch. Both implementations should describe the same magic system; differences in representation and reasoning are the main subject of the comparison in the final report.

## Files

- Datalog-style logic program implemented in ASP using Clingo: [repository, datalog branch](https://github.com/MrMarHVD/knowledge_representation_77/tree/datalog/ontology). `world.lp` contains fixed facts, `story.lp` contains the example world, `rules.lp` contains inference rules, and `queries.lp` contains the 16 competency questions.
- `ontology/cq_report.py` exports Datalog answer tuples and answer counts. It does not measure reasoning time or verify equivalence with OWL.
- `owl_scenario.py` is an optional helper for separate OWL snapshots. It changes input facts and closure axioms, not inferred answers.

## Shared domain decisions

- Both knowledge bases use the same seven characters, seven races, twelve elements, eight skills, thirteen spells, seven artifacts, six places, five conditions, three rituals, five ritual steps and three ritual attempts (76 concrete individuals in OWL).
- Access to an element can come from race, mastery, an equipped artifact, a completed ritual or a combination. Access to both components of a composite grants access to that composite. Direct access to a composite does not imply access to its components.
- Distinguish access to an element from active use of that element. `MagicSuppression` disables learned, artifact-derived and ritual-derived elements, but not innate elements or skills. A combination is active if both components are active; a direct active source also suffices.
- Every spell except `raiseDead` requires `basicSpellcasting`. `raiseDead` requires dark and `ritualKnowledge` only.
- Prerequisites are transitive. All elemental masteries except dark require `basicSpellcasting`; dark mastery requires `ritualKnowledge`, which requires `basicSpellcasting`. Artifact-granted skills bypass acquisition prerequisites and can satisfy prerequisite requirements without being mastered.
- `equips` implies `possesses`, but possession does not grant an artifact's abilities. Ritual artifact requirements concern possession, not necessarily equipment.
- `magicRing` grants lightning; `ancientGrimoire` grants ritual knowledge; `bloodChalice` is a ritual requirement but grants no element.
- Places inherit conditions from containing places. `Sanctity` blocks dark spells and rituals, but does not boost light or remove access to dark. An elemental boost applies only to a spell's directly required element, not its components, and does not change casting eligibility.
- Place types do not automatically determine conditions: these are asserted per place. AntiMagicZone, SacredGround and EmpoweredZone are derived.
- `canCast` and `canPerform` concern the current location. Historical ritual attempts can have a different location.

## Rituals

| Ritual | Requirements | Required steps | Grants |
|---|---|---|---|
| `summoningRitual` | dark, ritualKnowledge, bloodChalice | drawMagicCircle, reciteIncantation, offerSacrifice | fire |
| `resurrectionRitual` | light, ritualKnowledge | drawMagicCircle, channelElement, reciteIncantation | — |
| `elementalFusionRitual` | earth, ritualKnowledge, earthGauntlet | drawMagicCircle, placeArtifact, channelElement, reciteIncantation | lava |

- Global order: drawMagicCircle → placeArtifact → channelElement → reciteIncantation → offerSacrifice. `precedes` relates steps directly; no OrderedStep individuals are needed.
- No fixed ritual location requirements. Environmental conditions may restrict performance. Forbidden rituals require dark.
- Ritual attempts are separate entities connecting a character, a ritual, a location and completed steps. Both implementations use attempt identifiers.
- Completion checks whether all required steps are present. Out-of-order diagnostics detect a completed step with an earlier required step missing. Neither mechanism alone proves that all steps were actually performed in chronological order or that the character was eligible at the historical time of the attempt. This is a useful limitation for the discussion.

## OWL-specific decisions

- Elements, spells, skills, races and artifacts are individuals of their respective classes. Magical character categories are classes, since their membership should be inferred.
- Final ontology: 174 named classes, 47 object properties, 76 named individuals, 152 equivalent-class axioms. Many classes support intermediate inferences (e.g. `AccessFire`, `ActiveFire`, `CanCastFireball`). The 50–100 relevant terms target concerns domain requirements, not a limit on auxiliary entities.
- Partial definition: `Character ⊑ (=1 hasRace.Race)` and `Character ⊑ (=1 currentLocation.Place)`. These axioms alone are necessary, not sufficient, conditions.
- Full definitions:
  - `Elementalist ≡ Character ⊓ (≥2 hasMastered.ElementMastery)`.
  - `Archmage ≡ Character ⊓ (≥3 hasMastered.ElementMastery) ⊓ HasSkillRitualKnowledge`.
  - `Necromancer ≡ Character ⊓ AccessDark ⊓ HasSkillRitualKnowledge`.
  - `AdvancedClass` is the union of Elementalist, Archmage and Necromancer. Membership is not exclusive; Archmage implies Elementalist.
- Explicit distinctness of skill individuals is needed for the intended cardinality reasoning: OWL does not assume different names refer to different individuals.
- Nominals and value restrictions refer to concrete elements, skills and spells. Role hierarchy keeps individual sources of elemental access separate while connecting them to `hasAccessToElement`.
- Local closure axioms specify the possible values of selected properties. For example, `tom : ∀hasMastered.⊥` states that Tom has no mastered skills. Missing assertions alone would not justify that conclusion under the open-world assumption.
- Property chains and transitivity derive indirect relationships. The actual chains in the final OWL file are:

```text
hasRace ∘ raceGrantsElement       ⊑ hasInnateElement
hasMastered ∘ masteryOf          ⊑ hasLearnedElement
equips ∘ grantsElement           ⊑ channelsViaArtifact
equips ∘ grantsSkill             ⊑ hasSkill
locatedIn ∘ hasCondition         ⊑ conditionAt
currentLocation ∘ conditionAt    ⊑ affectedBy
conditionAt ∘ boostsElement      ⊑ boostedElementAt
boostedElementAt ∘ requiredBy    ⊑ improvesSpell
```

- Chain superproperties and transitive properties are non-simple in OWL 2 DL. Cardinality and functionality restrictions require simple properties; universal and existential restrictions can use non-simple properties.
- The final ontology has explicit intersections, unions, complements, existential and universal restrictions and bottom. Top (`owl:Thing`) is implicit rather than explicitly used in an axiom; verify whether the course requires explicit use. At least five beyond-ALC constructs are present (qualified cardinality, nominals, role inclusions, inverses, functionality, transitivity and chains). Disjointness itself is expressible in ALC and need not be counted separately.

## Main differences between OWL and Datalog

| Aspect | OWL | Datalog / ASP |
|---|---|---|
| Missing information | Open world; explicit local closure where necessary | Negation as failure over the finite story facts |
| Element combinations | Specific definitions for each composite | General rule using variables for components |
| Spell requirements | Named casting classes and links to spell individuals | General rules checking required elements and skills |
| Character classes | Equivalent-class axioms, qualified cardinality and inferred subsumption | Rule-derived predicates and distinct variable bindings |
| Hypothetical changes | Separate snapshots in the final implementation | Additional predicate arguments for location, artifact or mastery |
| Integrity | Consistency, class satisfiability and diagnostic classes | Explicit `violation/2` diagnostic atoms |

- **Generic rules versus specific definitions:** Datalog derives all two-component combinations with one rule. OWL requires specific conjunctions, e.g. `ActiveFire ⊓ ActiveWater ⊑ ActiveSteam`, alongside other direct sources. A property chain follows a path; it cannot express the general join over both components of an arbitrary composite. Adding new spells/composites generally requires fewer changes in the Datalog implementation. Its current combination rule assumes two-component elements; adding three-component elements requires revising the rule.
- **Open world versus negation as failure:** Datalog can classify Tom as mundane when no magical access is derived. OWL needs explicit closure on the relevant sources to establish that he is not a Mage. This also matters for missing ritual steps, prerequisites and suppression. An absent OWL answer may be unknown rather than false. OWL remains monotonic; adding facts can invalidate Datalog conclusions based on `not`.
- **Classification:** OWL infers class relationships such as `Archmage ⊑ Elementalist` independently of the current character population. Datalog derives the corresponding memberships through rules. It uses distinct mastery variables and inequalities instead of qualified cardinalities.
- **Context:** Datalog can evaluate `can_cast_at(C,S,P)`, `can_cast_with(C,S,A)` and `can_cast_if_mastered(C,S,M)` for alternatives without changing the current story. The final OWL ontology represents a single current situation. Changing location requires replacing the old location, and adding artifacts or masteries requires updating the local closure. Simply adding incompatible assertions can make the ontology inconsistent. This is a limitation of our chosen model, not proof that OWL cannot represent contexts.
- **Integrity:** OWL functional properties can identify two fillers unless they are known to be different; exact cardinality can allow anonymous fillers. A class with no instances is not automatically unsatisfiable. Datalog's `violation/2` rules produce diagnostics, not hard ASP constraints. Likewise, an OWL `PrerequisiteViolation` instance does not by itself establish logical inconsistency.

## Reasoning performance and optimization

- Initial OWL implementation represented many hypothetical changes as extra individuals and context-specific class definitions. HermiT's class hierarchy computation took impractically long and was cancelled.
- Final design removes the precomputed scenarios and reorganizes closure/distinctness axioms, retaining the core world facts and central rules.

| Component | Initial | Final |
|---|---:|---:|
| Named classes | 282 | 174 |
| Object properties | 55 | 47 |
| Named individuals | 209 | 76 |
| Equivalent-class axioms | 256 | 152 |

- The reduced core classified successfully according to the OWL contributor. Exact timing is still missing; no numerical speed-up factor can be reported. Several modelling changes were made together, so no single cause of the improvement has been experimentally isolated.
- Main discussion point: practical trade-off between answering every hypothetical CQ directly and maintaining reasonable reasoning time. The assignment explicitly permits unanswered CQs.

## Competency question decisions

| CQ | OWL evaluation | Status |
|---|---|---|
| 1 — artifact needed | Add one artifact in a snapshot, compare spells | Deliberately not fully evaluated |
| 2 — boosted spells | `BoostedFireball` | Example confirmed |
| 3 — improving locations | `Place and improvesSpell value fireball` | Example confirmed |
| 4 — ritual steps | `MissingReciteIncantationForSummoningRitual` | Example confirmed |
| 5 — human casters at place | Separate location snapshot | Pending |
| 6 — fire not from race | `FireNotByRace` | Example confirmed |
| 7 — effects of moving | Compare gained/lost spells and changed boosts | Deliberately not fully evaluated |
| 8 — additional mastery | Check prerequisites, add mastery in snapshot | Deliberately not fully evaluated |
| 9 — artifact elements | `Character and channelsViaArtifact value water` | Example confirmed |
| 10 — advanced classes | `AdvancedClass`; individual class queries for exact labels | Example confirmed |
| 11 — multiple sources | `MultipleSourcesFire` | Example confirmed |
| 12 — spells from extra artifact | Same scenario mechanism as CQ1 | Deliberately not fully evaluated |
| 13 — spell eligibility | `CanCastSteamBlast`, per-character casting queries | Examples and counts confirmed |
| 14 — ritual eligibility at place | Separate location snapshot | Pending |
| 15 — rituals unlocking new elements | Find eligible ritual somewhere and test missing access | Pending |
| 16 — combined ritual requirements | `CombinedRequirementRitual` | Example confirmed |

- Datalog defines answer predicates for all 16 CQs. Actual output must still be compared with OWL.
- Nine representative OWL CQ tests have been confirmed by the contributor for the core version. The planned coverage is twelve if CQ5, CQ14 and CQ15 are successfully tested; do not report twelve as completed yet.
- CQ1 and CQ12 are two views of the same additional-artifact relation. CQ7 also includes newly boosted/unboosted spells. CQ5, CQ14 and CQ15 concern all possible locations, not just current ones. A single example is not exhaustive CQ coverage.
- Optional example: move Morwen from oldTemple to fallenKeep. Expected: shadowBolt and raiseDead become available; she can perform summoningRitual and lacks fire, which the ritual could grant. This can illustrate CQ5, CQ14 and CQ15 but still needs testing.

## Reasoning example for both formalisms

- Aria is an elf, masters fireMastery and basicSpellcasting, equips waterAmulet and is at emberPeak. Race grants air, mastery grants fire, artifact grants water.
- Fire and water remain active because emberPeak is not suppressed. Their combination yields active steam. BasicSpellcasting satisfies the additional spell requirement.
- OWL: `CanCastSteamBlast ≡ Character ⊓ ActiveSteam ⊓ HasSkillBasicSpellcasting`; `CanCastSteamBlast ⊑ ∃canCast.{steamBlast}`. HermiT returned aria and eldrin in the reported test.
- Datalog: `active_at` derives active elemental sources and combinations; `lacks_at` and `blocked_at` test missing requirements and restrictions; `can_cast_at` and `can_cast` derive eligibility. Check `cq13_can_cast(aria,steamBlast)` in the solver output.
- The conclusion is not an explicitly asserted ability. Use the same example for both formalisms to show a meaningful multi-step inference.

## Evaluation and report decisions

- Reported OWL spell counts: aria 6, borin 1, morwen 0, tom 0, ignis 2, seraphina 1, eldrin 10 (20 character–spell pairs). Compare exact answer tuples against Clingo, not just totals.
- Useful contrasting examples: Borin retains innate earth under suppression; Morwen's dark spells are blocked by Sanctity; Ignis has fire through race and mastery; Eldrin qualifies for multiple advanced classes; Tom has no magical access.
- Check final-file consistency and coherence in HermiT (no named unsatisfiable classes); check Datalog `violation/2` output separately. A successful classification or an empty diagnostic result alone is not proof of every requirement.
- Measure actual reasoning times on the same machine. Separate OWL classification/query time from Datalog grounding/solving and output generation. Repeat runs and describe settings. Compare the same workload or explain why it differs.
- Keep the OWL section compact: ontology structure with the interesting expressivity/design patterns integrated, full and partial definitions, and the Aria reasoning example. No exhaustive constructor table is needed. Discuss local closure and reification and verify their names against the lecture material.
- Screenshots uploaded to Overleaf: `Pictures/ontology_structure.png`, `Pictures/property_chain.png`, `Pictures/archmage_definition.png`, `Pictures/steamblast_query.png`. Place near relevant paragraphs; move redundant screenshots to the appendix if needed.
- Maximum 10 LNCS pages excluding references and appendices. Include both knowledge bases, report/code version histories and a teamwork contribution statement. Document actual AI assistance according to course rules.
- Conclusion/outlook: a hybrid system could use OWL for structural knowledge and class reasoning, and logic programming for dynamic what-if questions. This is a possible extension, not an already implemented application.

## Verification status

- Final OWL RDF/XML is available locally and parses; its declaration counts and equivalent-class axiom count agree with the reported metrics. Earlier core-version tests were reported by the contributor, not independently reproduced here. Re-run the final file before submission.
- Datalog source rules were reviewed, but Clingo results, full cross-formalism answer agreement, exact timings, final coherence and the three pending location CQs still require evidence. Do not invent these results in the report.
