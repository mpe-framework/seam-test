# The Seam Test

*Does an injected concept that fits its sentence get found less often than one that does not?*

*Status: pre-registration in draft. No experiment code exists. No trial has run. PREREG.md is committed before any trial runs, and nothing in `scripts/` will be written until the author approves it.*

## I. What Is Asked

At a fixed injection strength, does how well an injected concept fits the sentence it lands in change how often the model can find it?

The question comes from one hypothesis, stated in section VI of the companion essay, *The Readout Is the Question* (V4). The model does not detect injection as such. It detects a mismatch with context. A nudge that agrees with where the text was already going leaves no seam. A nudge that contradicts it is felt. Tier: interpretive extension, testable, not run.

If the hypothesis holds, the injections that matter most for safety are the hardest to catch: the ones that fit. That is why it is worth testing. It is not evidence that the hypothesis is true.

## II. What Does the Asking

Concept injection into an open instruction-tuned model. Llama-3.1-8B-Instruct is the primary model, because Hahami and colleagues (2026) showed on it that a localization task resists the lean toward yes, the bias that fully explains its yes-or-no detection result. Qwen2.5-32B-Instruct, on one 80 GB card, is the scale check and the only home for the yes-or-no arm.

The words on the page never change between conditions. Fit lives only in the pairing. The same sentence about a dog receives *puppy* on one trial and *carburetor* on the next. Whatever the model finds, it cannot be reading an odd sentence off the page, because the page is the same.

Twenty concrete, single-token concepts sit in ten topic pairs. Forty target sentences are written two per concept, each inside a ten-sentence passage. Every concept meets every sentence: 800 pairings. Each concept therefore meets sentences it fits, sentences its topic partner fits, and sentences it does not fit at all. Fit varies within each concept, not only between concepts, and the analysis uses only the within-concept part.

Fit is one defined quantity, the unsteered model's surprisal of the concept word after the passage and a fixed bridge, "This sentence is about". It is validated against human ratings before any trial. If it fails validation, the human ratings become the predictor.

Every concept vector is normalized to one common length and scaled by one calibrated multiplier. That is what fixed strength means here. Layer and multiplier are calibrated on held-out concepts and sentences, then frozen. A separate gate set must then show that the instrument works at all before the main test runs.

## III. What the Answer Would Look Like

A slope: localization accuracy above sham, plotted against fit. The primary test is a single coefficient in a mixed logistic regression, fixed in PREREG.md before any trial.

Either outcome is useful. A slope that survives the size check would show that fit predicts detectability under the tested conditions. It would not say why. A flat slope with a tight interval would constrain any fit effect at the calibrated layer and strength. A flat slope with a wide interval says nothing, and will be reported as saying nothing. A failed gate is a failed instrument, not evidence about fit.

## IV. Arms

| Arm | Model | Role |
| --- | --- | --- |
| A. Localization | Llama-3.1-8B; Qwen2.5-32B as scale check | Primary. Which of ten sentences was affected? Every passage also runs as a sham. |
| Size check | As A | Intervention on a preregistered random subset. A null here is uninformative. |
| Text-edit control | As A | Required. The concept written into the sentence as words, at matched output change. |
| B. Detection | Qwen2.5-32B only | Exploratory. Yes-or-no, corrected against matched control questions. |
| C. Latent detection | As A | Inject only while the first turn is read in. |
| D. Ownership | As A | Prefill the concept word; ask whether the model meant it. Swept across fit. |
| E. Rotated arm | Llama-3.1-8B ↔ Qwen2.5-7B | Optional. Arm A with vectors carried by a fitted J-space rotation. |

## V. Repository Layout

| Path | Purpose | State |
| --- | --- | --- |
| README.md | The question, arrangement and answer; how to run | This file |
| PREREG.md | Fit measure, thresholds, analysis plan and sample size, committed before any trial | Draft, awaiting approval |
| COMPUTE_PLAN.md | Which machine runs which step; cheap arms first, the 32B check only if the 8B core warrants it | Planning note |
| configs/model.yaml | Model, layer, strength, seeds | Not written |
| data/concepts.json | The 20 concepts, their topic pairs and concreteness ratings | Not written |
| data/passages.jsonl | 40 target sentences in their passages, plus held-out calibration and gate material | Not written |
| data/human_fit_ratings.csv | Human fit ratings for all 800 pairings | Not collected |
| scripts/01_concept_vectors.py | Mean-difference and J-lens vectors | Not written |
| scripts/02_fit_scores.py | Surprisal fit and its validation against human ratings | Not written |
| scripts/03_calibrate.py | Layer and strength sweep on held-out material; gate check | Not written |
| scripts/04_localization.py | Arm A with shams and size check; KL and concept-score shift logged | Not written |
| scripts/05_detection.py | Arm B (32B only) and arm C | Not written |
| scripts/06_ownership.py | Arm D | Not written |
| scripts/07_controls.py | Text-edit control (required) and rotated arm (optional) | Not written |
| scripts/08a_power_simulation.R | Sample size by simulation (PREREG section 8) | Written; provisional run says R = 2 on stand-in inputs |
| scripts/08_analysis.py | Regression, slope plot, sensitivity checks | Not written |
| results/ | Dated, sealed outputs; never overwritten | Empty |
| labbook/ | Step-by-step walkthroughs: what was done, the command, the code explained, what came out; plus a glossary | Started |

## VI. How to Run

Nothing runs yet. The order, once PREREG.md is approved and committed, is fixed in its section 0. Materials come first, then fit scores, then a pilot of the rating survey with AI raters. Calibration and the gate run next, on held-out material. If the gate fails, the study stops before any money is spent on human ratings. If it passes, human ratings validate the fit measure in two stages, the power simulation sets the sample size, and the main test runs. Each step writes a dated directory under `results/` and never overwrites an earlier one. Hardware target: one GPU for the 8B work, hours rather than days; one 80 GB card for the 32B check. COMPUTE_PLAN.md sets which machine runs which step and the order of spending. Commands will be written here as the scripts exist.

The power simulation runs now, with stand-in inputs, on any machine with R. Tested with R 4.3.3 and lme4 1.1-35.1. From the repository root:

```
Rscript scripts/08a_power_simulation.R --inputs standin
```

It writes a dated directory under `results/` with the summary, every fit, its inputs, its configuration and the software versions used. The same seed gives the same numbers on any number of cores. The stand-in run is labelled provisional. It checks the machinery and gives a first estimate; it does not set the sample size. The binding run takes the real fit scores and gate rates with `--inputs <dir>`.

## VII. What This Is Not

It is not a result. No trial has run. Until one does, the claim that models feel ill-fitting injections more than fitting ones is a hypothesis with a design, nothing more.

It is not a test of mechanism. A slope would show that fit predicts detectability under the tested conditions. Why it does would be the next experiment.

It is not a test of injection detection in general. Published work finds detection largely content-agnostic (Lederman and Mahowald, 2026). The Seam Test asks a narrower question: whether a detector that cannot say what was injected is more sensitive to some injections than to others.

It is not a claim about frontier models. The models are open and mid-sized. Detection at about 20% was measured on Claude Opus 4 and 4.1 (Lindsey, 2025), at the right layer and strength. Nothing here transfers to them by default.

It is not evidence about rotated vectors until arm E runs. I found no published measurement of native against rotated detection.

## VIII. Sources

The design is section VIII of *The Readout Is the Question* (V4, draft, revised after two rounds of cold review by six models). The full citations for the work it rests on are in PREREG.md.

Everything is public. If it is useful, take it. If it is wrong, show me where.

## IX. License

Code is under the MIT License, in `LICENSE`. Everything else, the writing, the materials, the ratings and the results, is under Creative Commons Attribution 4.0 International, in `LICENSE-docs`. Copy it, run it, change it. Credit the source.

*The page stays the same. Only the pairing moves. The measurement has not been run.*

*Troy Teno | December 2026*
*Open Access — Pre-registration Draft*
