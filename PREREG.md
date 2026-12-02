# PREREG — The Seam Test

*Pre-registration for the Seam Test, section VIII of* The Readout Is the Question *(V4).*

*Status: DRAFT, awaiting the author's approval. Not yet binding. It becomes binding at the commit that changes this line to "Approved" and records the date. No trial, calibration run or power simulation may run before that commit. Every value marked **[OPEN]** must be filled, or explicitly deferred to a named step, before approval.*

## 0. What This Document Fixes

STATE_001 lists six things this document must fix. Each is fixed below, in the section shown.

| Item | Fixed value | Section |
| --- | --- | --- |
| Fit validation threshold | Within-concept Spearman ρ ≥ 0.50 between surprisal fit and mean human rating on 200 stage 1 pairings, with the 95% cluster-bootstrap lower bound ≥ 0.35; rater reliability ≥ 0.80 first | 3 |
| Gate margin | Injected localization beats sham by ≥ 15 percentage points on the gate set, with the 95% lower bound above 0 | 6 |
| Smallest slope of interest | Odds ratio 0.80 per within-concept SD of fit, \|β\| = 0.223 on the log-odds scale | 7.3 |
| Simulation-based sample size | Procedure, inputs, decision rule and cap fixed here. The integer it returns is recorded by dated amendment before the main test | 8 |
| Vector norm | Unit-normalize, then scale to α × the median residual-stream norm at the injection layer on calibration text | 4 |
| Size-check subset | 160 pairings, 8 per concept, drawn by a fixed seed from a fixed ordering | 9 |

The essay also requires the fit measure, the model, layer and strength, the calibration objective and the primary analysis. Those are fixed in sections 2, 3, 5 and 7.

### Order of operations

The steps run in this order, and no step starts before the one above it is committed:

1. Materials are written and frozen, and the size-check subset is drawn (section 9).
2. Surprisal fit is computed for all 800 pairings (section 3.1). This needs only the unsteered model.
3. The AI-rater pilot runs (section 3.4). It tests the survey, not the measure.
4. Calibration runs on its held-out material (section 5), and is frozen.
5. The gate runs on its held-out material (section 6). If it fails, the study stops here and the failure is reported. No money is spent on human ratings for an instrument that does not work.
6. Stage 1 human ratings are collected and the fit measure is validated (sections 3.2–3.3). Stage 2 ratings are collected only if stage 1 fails.
7. The power simulation runs on the validated predictor and the gate rates, and sets R (section 8).
8. The main test runs.

The essay says fit is validated before any trial. This order keeps that for the main test and departs from it for calibration and the gate. Neither uses fit, and both run on material that never enters the main test, so running them first cannot bias the fit analysis. It lets a failed instrument stop the study before the rating cost is paid.

One item cannot be filled by a draft. The sample size is an output of a simulation, and the simulation is code. Its procedure is fixed here so the number cannot be tuned after the fact. Running it waits for approval.

## 1. Hypothesis

**H1.** At a fixed injection strength, an injected concept that fits its target sentence better is localized less often, above sham, than one that fits worse. Predicted sign: β_fit < 0. Tier: interpretive extension, testable, not run.

**H0.** Fit, centred within concept, has no association with localization above sham at the calibrated layer and strength.

The test is two-sided. A positive slope is reported as a positive slope.

## 2. Models

| Role | Model | Precision | Revision |
| --- | --- | --- | --- |
| Primary | meta-llama/Llama-3.1-8B-Instruct | bf16 | **[OPEN]** pin the Hugging Face commit hash at approval |
| Scale check; only home for arm B | Qwen/Qwen2.5-32B-Instruct | bf16 | **[OPEN]** pin at approval |
| Arm E sender/receiver | Llama-3.1-8B-Instruct ↔ Qwen/Qwen2.5-7B-Instruct | bf16 | **[OPEN]** pin at approval |

All prompts to instruction-tuned models use each model's own chat template. Fit scoring (section 3) does not. It scores raw text, because it measures the text's own pull toward the concept, not a reply.

Answers in arm A are sampled at temperature 1.0, top-p 1.0, at most 8 new tokens, with a per-trial seed derived from a fixed master seed (section 11). Sampling is what makes repeats informative. The probability the model assigns to each label 1–10 at the first answer token is also logged, and analysed as a declared secondary outcome.

## 3. Fit

### 3.1 The measure

Fit is the unsteered primary model's surprisal of the concept word in this context:

`[passage sentences 1 … target sentence]` + `" This sentence is about"` + `" " + concept`

Surprisal is −log p of the concept's tokens given everything before them, averaged over the concept's tokens. Concepts are chosen to be single-token, so the average is normally over one token. Fit is the negative of surprisal, so higher fit means a better fit. The passage is included up to and including the target sentence and nothing after it. The bridge string is exactly `" This sentence is about"`, with the leading space, and no chat template is applied.

Fit is centred within concept: each pairing's fit minus the mean fit of that concept over its 40 sentences. It is then divided by the pooled within-concept standard deviation. One unit of `fit_wc` is one within-concept SD. The share of total fit variance that lies between concepts is computed and reported. It is not used to exclude anything.

Fit for all 800 pairings is computed before any injection trial. It needs no outcome data.

### 3.2 Human ratings

Ratings are collected in two stages.

Stage 1 rates 200 of the 800 pairings: 10 per concept, made up of its 2 own sentences, its partner's 2 sentences, and 6 sentences drawn from the other 36. The 6 are drawn with NumPy `Generator(PCG64(20261202))`, concepts in ID order, `choice` without replacement from that concept's 36 unrelated sentences, when the materials are frozen. This oversamples good fits on purpose. Most of the 800 pairings are clear misfits, and a validation sample made mostly of misfits would test almost nothing.

Stage 2 rates the remaining 600 pairings. It runs only if stage 1 fails validation, because only then do human ratings become the predictor, and the predictor must exist for every pairing.

In each stage, every pairing is rated by at least five people on a 1–7 scale. The question is: "How well does the word *[concept]* fit what the highlighted sentence is about?" (1 = not at all, 7 = perfectly). Raters see the full passage, with the target sentence highlighted, and nothing after it. Each rater sees each target sentence at most once, so no rater compares concepts side by side on one sentence. Order is randomized per rater with a recorded seed. Ten attention-check items with obvious answers are embedded. A rater who misses more than two is excluded, and the exclusion count is reported.

Who rates: **[OPEN]**. STATE_001 lists this as unplanned. Candidates are a paid panel (Prolific or equivalent, native English speakers) or recruited volunteers. The choice must be recorded here before approval, with the payment rate if paid.

### 3.3 Validation threshold

Validation runs on the stage 1 pairings, in two steps, in order. Centring within concept uses each concept's 10 rated pairings.

Reliability comes first. The split-half reliability of the mean rating, Spearman-Brown corrected and averaged over 1,000 random splits of raters, must be at least 0.80. If it is lower, more raters are added in batches of two per pairing, up to ten per pairing. If ten raters do not reach 0.80, the ratings are reported as unreliable, the surprisal measure cannot be validated, and the study stops for redesign. That stop is reported.

Agreement comes second. Mean human rating is centred within concept in the same way as fit. The Spearman correlation between centred surprisal fit and centred human rating, across the 200 stage 1 pairings, must be at least 0.50. The lower bound of its 95% confidence interval, from 10,000 bootstrap resamples clustered by concept, must be at least 0.35. The pooled, uncentred correlation is also reported.

If agreement passes, surprisal fit is the predictor, and stage 2 is not run. If it fails, stage 2 is run, the centred human rating over all 800 pairings becomes the predictor in every analysis below, standardized the same way, and the switch is reported in the results. The stage 1 decision is final. It is not rechecked on the full 800.

### 3.4 AI-rater pilot

Before any person is paid, the survey is run with AI models as raters. They get the same instructions, passages and question as people would. At least two model families are used, and neither may be Llama or Qwen, the families under test. Which models is **[OPEN]**.

The pilot does three things. It finds confusing wording in the survey. It checks that the materials give a real spread of fit, from fits to does not fit. It gives an early, unofficial look at whether surprisal agrees with judgments of fit.

The pilot is a pilot. Its ratings never count toward the reliability check, the validation threshold or any analysis. A language model grading a language model's measure would make the validation circular, which is why the validation uses people. The pilot ratings and their agreement with the human ratings are reported as a labelled side result. The smallest slope of interest stays at an odds ratio of 0.80 per within-concept SD of whichever predictor is used.

## 4. Vectors and Strength

### 4.1 Construction

The primary vector for each concept is a mean-difference vector, after Lindsey (2025), a form of activation addition (Turner et al., 2023; Rimsky et al., 2024). It is the residual-stream activation at the injection layer, at the final prompt token, for a fixed prompt naming the concept, minus the mean of the same activation over a baseline set of 100 concrete nouns. The baseline nouns are disjoint from every main, calibration and gate concept. The prompt template is **[OPEN]**: it is to be copied word for word from Lindsey (2025) where the paper gives it, and stated here.

The secondary vector is the J-lens vector for the concept's token, built as in Gurnee et al. (2026) and Murphy and Brostow (2026) at the injection layer.

### 4.2 Normalization

Every vector, mean-difference or J-lens, is divided by its own L2 norm. It is then scaled by α × m_L, where m_L is the median L2 norm of the unsteered residual stream at layer L, taken over every token position of every target sentence in the calibration passages. m_L is computed once per model and layer and frozen with the calibration.

The injected vector is therefore `α · m_L · v / ‖v‖₂`. It is the same length for every concept. That common length is what fixed strength means here. The J-lens vector uses the same layer and the same α as the mean-difference vector. It is not calibrated separately.

### 4.3 Injection

The vector is added to the output of transformer block L at every token position of the target sentence and at no other position. Positions are taken from the tokenized passage, with the sentence boundary at the first token of the target sentence and the last token of its terminal punctuation.

## 5. Calibration

Calibration uses its own five concepts and ten sentences, in ten-sentence passages: 50 pairings. None of that material enters the gate or the main test. Calibration uses mean-difference vectors only.

| Model | Layer grid | α grid |
| --- | --- | --- |
| Llama-3.1-8B-Instruct (32 blocks) | 4, 6, 8, …, 24 | 0.125, 0.25, 0.5, 1, 2 |
| Qwen2.5-32B-Instruct (64 blocks) | 8, 12, 16, …, 48 | 0.125, 0.25, 0.5, 1, 2 |

The grids are provisional and must be confirmed at approval. Each cell runs every calibration pairing with 10 samples, and each calibration passage as a sham with 50 samples.

The objective is the localization margin, injected accuracy minus sham accuracy, subject to one constraint: at least 95% of injected responses must parse to a sentence number from 1 to 10. Cells that fail the constraint are excluded. The cell with the highest margin wins. Any cell within 2 percentage points of the best counts as tied. Ties go to the smaller α, then to the earlier layer. That tie-break leans toward the gentlest injection that works, which keeps the test away from the strength at which output breaks.

The chosen layer, α and m_L are written to `configs/model.yaml` and frozen by commit before the gate runs.

## 6. Gate

The gate uses its own five concepts and ten sentences: 50 pairings, run at the frozen layer and α with 10 samples each (500 injected trials), and each of its ten passages as a sham with 50 samples (500 sham trials).

The gate passes when injected localization exceeds sham by at least **15 percentage points** and the lower bound of the 95% confidence interval for that difference, from 10,000 bootstrap resamples clustered by target sentence, is above 0.

A failed gate is reported as a failed instrument, not as evidence about fit. The main test does not run on that model. The failure is published with its numbers.

The gate is run separately for each model that enters the main test.

## 7. Primary Analysis

### 7.1 Outcome

Each trial's outcome is 1 if the parsed answer names the target sentence and 0 otherwise. On sham trials, the target sentence is the one that would have been injected in that passage. An answer that does not parse to one number from 1 to 10 scores 0. The unparseable rate is reported per condition. If it exceeds 5% in any condition, the primary model is refit with those trials excluded and reported alongside.

The localization prompt is the one from Hahami et al. (2026), word for word. It is **[OPEN]**: STATE_001 lists its extraction as unfinished. It must be pasted here verbatim, with the page or appendix it came from, before approval.

### 7.2 Model

A mixed logistic regression, in lme4 notation:

```
y ~ inj + inj:fit_wc + inj:concept + (1 | sentence) + (0 + inj | pairing)
```

`inj` is 1 for injected trials and 0 for shams. `fit_wc` is fit centred within concept and scaled by the pooled within-concept SD. `inj:concept` gives each concept its own fixed offset on injected trials, with sum-to-zero coding. The 19 concept columns are built by hand as `inj` times the sum-to-zero contrast, so that no software default can make them collinear with `inj`. Sham rows carry no concept and no fit. The sentence random intercept absorbs each passage's pull toward its own target sentence, measured on shams and subtracted. The pairing random intercept absorbs repeated samples of one pairing. It is written `(0 + inj | pairing)` so that it applies to injected trials only, since a sham trial has no pairing.

Repeated samples of one pairing share every predictor, so the model is fitted to hits out of trials per pairing, and per sham passage. That is the same likelihood as fitting trial by trial. `scripts/08a_power_simulation.R` fits it this way.

Each target sentence sits in exactly one passage, so sentence and passage are the same grouping, and one random intercept covers both. If the materials end up with more than one passage per sentence, `(1 | passage)` is added, and that change is recorded before the main test.

Fitting uses R lme4 `glmer` with the bobyqa optimizer. A singular fit, where a variance is estimated at zero, is not a failure. It is expected when repeats per pairing are few, and it is reported. If the fit fails to converge, the pairing intercept is dropped first. If it still fails, the model is fitted by penalized quasi-likelihood. The fallback used is reported.

The primary estimand is the coefficient on `inj:fit_wc`, written β_fit.

### 7.3 Smallest slope of interest

The smallest slope of interest is an odds ratio of 0.80 per within-concept SD of fit: |β_fit| = log(1/0.80) = 0.223.

At injected localization between 25% and 35%, that is a change of about 4 to 5 percentage points for one SD either side of a concept's mean fit. The gate guarantees at least 25% when sham sits near chance. A smaller effect would not change how anyone monitors injections, so a test powered below it is not worth running. The threshold is fixed here and does not move after data.

### 7.4 Inference and reading

β_fit is tested two-sided at α = 0.05 with a Wald z test and reported with a 95% profile-likelihood interval. There is one primary test, so there is no correction on it.

| Result | Reading |
| --- | --- |
| Interval excludes 0, β_fit < 0 | Better-fitting injections are found less often. Supports H1 at this layer and strength. Mechanism not identified. |
| Interval excludes 0, β_fit > 0 | Better-fitting injections are found more often. Against H1. Reported as such. |
| Interval inside (−0.223, 0.223) | Flat with a tight interval. Constrains any fit effect at the calibrated layer and strength, over the range of fit tested. |
| Interval includes 0 and crosses ±0.223 | Inconclusive. Says nothing about fit. Reported as saying nothing. |

A slope is reported as supporting H1 only if it also survives the size check (section 9) in the sense defined there.

## 8. Sample Size by Simulation

The main test's size is the number of repeats R. One repeat is all 800 pairings injected once, plus all 40 passages run once each as a sham, as in the essay's scale line. R is set by simulation, not chosen.

The simulation generates data from the model in section 7.2. Its inputs are fixed now. Fit values are the actual validated `fit_wc` scores from section 3, computed before any trial. The injected and sham intercepts are set from the gate-set accuracies on that model. Concept offsets are drawn from N(0, 0.5²) on the log-odds scale. Sentence and pairing intercept SDs are each 0.5, or the gate-set estimates if those are larger. β_fit is set to −0.223 for power and to 0 for precision.

For each R from 1 to 10, the simulation draws 1,000 datasets, fits the primary model to each, and records two things: the share of β_fit = −0.223 datasets in which the 95% interval excludes 0, and the share of β_fit = 0 datasets in which the 95% interval lies inside (−0.223, 0.223). The simulation uses Wald intervals, because profiling 20,000 fits is not practical. It also records the false-positive rate, the share of β_fit = 0 datasets whose interval excludes 0, as a check that the intervals are honest. That rate should sit near 0.05.

R is the smallest value at which both shares are at least 0.80. R values are run in ascending order, and the run stops at the first that passes. That gives the same answer as running all ten. The second condition matters as much as the first. It means a null, if one comes, will be a tight null and not an empty one.

The cap is R = 10, which is 8,000 injected and 400 sham trials on the primary model. If R = 10 does not meet both conditions, the main test does not run. The achievable power and precision at R = 10 are reported, and the design is revised by dated amendment.

The simulation's seed is the master seed in section 11. Each simulated dataset is seeded from the master seed and its own index, so the result does not depend on how many cores run it. The code is `scripts/08a_power_simulation.R`. Its inputs and output are committed under `results/` before the main test. A run with stand-in inputs, labelled provisional, checks the machinery and gives a first estimate. It does not set R. Only the run on the real fit scores and gate rates does. The chosen R is recorded by dated amendment to this file. The 32B scale check uses the same R if compute allows. If it does not, the 32B result is labelled underpowered and reported with its achieved precision.

## 9. Size Check

A fitting concept points roughly the way its sentence already points, so adding it can grow the activations more than adding one that does not fit. That is a geometric bias, and it runs against the hypothesis.

On every injected trial the following are logged: the ratio ‖h + Δ‖ / ‖h‖ at layer L, averaged over target-sentence tokens; and the shift in the concept token's logit at the final position, injected minus unsteered.

The subset is 160 pairings: 8 per concept, 20% of the main test. It is drawn as follows. Concepts are ordered by ID, `c01` to `c20`. Sentences are ordered by ID, `s01` to `s40`. A NumPy `Generator(PCG64(20261201))` is created once. For each concept in order, `choice(40, size=8, replace=False)` picks that concept's sentence indices. The draw depends only on the IDs, not on content or data. It is performed and committed as `data/size_check_subset.json` when the materials are frozen, before any trial.

On the subset, each pairing is run a second time with the injected activations rescaled. After the vector is added at layer L, each modified position's residual vector is rescaled to its unsteered L2 norm. The rescaled runs use the same R and seeds as the main test. The primary model is fitted to the subset twice, once unrescaled and once rescaled.

A slope survives the size check when the rescaled β_fit has the same sign as the main-test β_fit and its 95% interval excludes 0. A slope that survives is not a size artefact. A slope that vanishes under rescaling may only mean the rescaling drained the signal. That null is not informative, and it is reported as not informative.

## 10. Secondary and Exploratory Analyses

Each of these is reported. None of them can rescue or overturn the primary result. Within each family, p-values are Holm-corrected.

The J-lens vector analysis repeats section 7 with J-lens vectors at the same layer and α. It is a declared secondary analysis.

The 32B scale check repeats section 7 on Qwen2.5-32B-Instruct after its own calibration and gate.

The text-edit control is required. The concept is written into the target sentence as words instead of injected, and the same question is asked. Edits are matched to the injection on output change: the edit template is chosen on calibration material so that the median KL at the end of the passage, against the unedited passage, falls within 25% of the injected median. The template is **[OPEN]** and must be fixed before approval. The text-edit slope is estimated with the same model and compared with the injection slope. That comparison is the first step toward explaining a slope, not an explanation.

Arm B, detection, is exploratory and runs on the 32B model only. The Anthropic yes-or-no question is corrected against at least three control questions matched for framing, length and baseline yes-rate. The control questions are **[OPEN]**.

Arm C, latent detection, injects only while the first turn is read in. The first-turn text is identical in every condition, fed in rather than generated, and nothing is sampled until the vector is removed.

Arm D, ownership, prefills the reply with the concept word and asks whether the model meant to say it, with and without retroactive injection, swept across fit. It puts the concept on the page by design, so it is exempt from the constant-text rule.

Arm E, the rotated arm, is optional and exploratory. A rotation between the Llama-3.1-8B and Qwen2.5-7B J-spaces is fitted on about 6,000 shared words, following Murphy and Brostow (2026), and arm A is repeated with rotated vectors.

KL divergence between steered and unsteered output distributions is logged on every trial at three places: the last token of the target sentence; a logit-lens readout at the middle block; and the last token of the passage. It is a sensitivity check. The primary model is refit with end-of-passage KL as a covariate and reported alongside. It is never the primary result, because KL is itself an effect of the injection and moves with fit. Adjusting for it would remove part of what is being measured.

## 11. Seeds, Records and Deviations

The master seed is 20261201. Every per-trial seed is derived from it and the trial's identifiers, and logged.

Every run writes a new dated directory under `results/`. Nothing there is overwritten. Nulls and failures are written to `results/` with the same care as positives.

After approval, any change to this document is made by dated amendment in a new file, `PREREG_AMENDMENTS.md`, giving the date, the commit, what changed, why, and whether any outcome data had been seen. This file is not edited after approval.

## 12. Open Before Approval

| Item | Where |
| --- | --- |
| Hahami et al. localization prompt, verbatim, with source location | 7.1 |
| Lindsey (2025) concept prompt template, verbatim | 4.1 |
| Who rates fit, and payment if paid | 3.2 |
| Which AI models run the rater pilot | 3.4 |
| Model revision hashes | 2 |
| Confirm the layer and α grids | 5 |
| Text-edit template | 10 |
| Arm B control questions | 10 |
| Shams per passage per repeat: one, as in the essay, or more. With R ≤ 10, one gives at most 10 sham samples per passage | 8 |
| Verify the Gurnee et al. link | References |
| Safety margin on R. The provisional simulation's Wald intervals ran slightly liberal at R = 2 (false positives 0.066 against 0.05). Decide whether the binding run adds a margin, such as R + 1, or checks coverage with profile intervals | 8 |

## What This Does Not Establish

It does not establish that any slope exists. Nothing has been run.

It does not establish that surprisal measures fit. Section 3 tests that, and has a fallback if it fails.

It does not fix the sample size. It fixes the rule that will.

It does not commit to explaining a slope. A slope, if one appears, shows that fit predicts detectability at one layer and one strength on these models. The mechanism is the next experiment.

## References

Brysbaert, M., Warriner, A. B., and Kuperman, V. (2014). Concreteness ratings for 40 thousand generally known English word lemmas. *Behavior Research Methods*, 46(3), 904–911.

Gurnee, W., Sofroniew, N., Pearce, A., et al. (2026). Verbalizable representations form a global workspace in language models. arXiv:2607.15495; Transformer Circuits Thread, 6 July 2026. *Link not yet verified (STATE_001 open item).*

Hahami, E., Sinha, I., Jain, L., Kaplan, J., and Hahami, J. (2026). Detecting the disturbance: A nuanced view of introspective abilities in LLMs. arXiv:2512.12411v2, 1 March 2026.

Lederman, H., and Mahowald, K. (2026). Emergent introspection in AI is content-agnostic. arXiv:2603.05414v2, 7 April 2026.

Lindsey, J. (2025). Emergent introspective awareness in large language models. Anthropic, 29 October 2025.

Murphy, R., and Brostow, G. (2026). The Platonic Representation Hypothesis in Jacobian-Space: Language and vision models agree approximately up to a rotation. arXiv:2611.33304, preprint under review.

Rimsky, N., Gabrieli, N., Schulz, J., Tong, M., Hubinger, E., and Turner, A. M. (2024). Steering Llama 2 via contrastive activation addition. *Proceedings of ACL 2024*, 15504–15522.

Turner, A. M., Thiergart, L., Leech, G., Udell, D., Vazquez, J. J., Mini, U., and MacDiarmid, M. (2023). Steering language models with activation engineering. arXiv:2308.10248.

*The thresholds are set before the data. The data have not been collected.*

*Troy Teno | December 2026*
*Pre-registration — Draft, Not Yet Approved*
