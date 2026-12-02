# Compute Plan

*Which machine runs what, and what has to happen before the expensive parts run.*

*Status: planning note, not sealed policy. Adapted 1 December 2026 from the author's working note. Prices and cloud tiers change. Check them before relying on any figure here.*

## I. The Principle

Cheap work runs first. Expensive work runs only if the cheap work shows it is worth running.

This is a sequencing rule, not an analysis rule. It decides which arms get run and in what order. It never changes how an arm is analysed once it runs, because that is fixed in PREREG.md before any trial. A cheap result that looks unpromising is still reported. The expensive arm that does not run because of it is reported as not run, with the reason.

## II. Machines

A laptop with no discrete GPU handles everything that does not touch a model: materials, human-rating logistics, the power simulation and the analysis.

Colab Pro, about $10–15 a month, gives compute units for L4 or A100 GPUs. That is enough for Llama-3.1-8B-Instruct in bf16, which is about 16 GB of weights. A100 time uses units quickly.

A rented 80 GB card, such as an H100 from an hourly provider, is needed only for the Qwen2.5-32B-Instruct check. That costs roughly a few dollars an hour. Confirm the current price before renting.

Qwen2.5-32B does not fit a 40 GB A100 at full precision. A 4-bit quantized model would fit, but quantization changes the model's internals, and those internals are what this experiment steers and measures. A quantized run is a different experiment, not a substitute, and would be labelled as one.

## III. Which Step Runs Where

| Step | Laptop | Colab Pro | Rented 80 GB |
| --- | --- | --- | --- |
| Materials, human ratings, power simulation, analysis | Yes | — | — |
| Concept vectors and fit scores, 8B | No | Yes | — |
| Calibration and gate, 8B | No | Yes | — |
| Arm A with size check and text-edit control, 8B | No | Yes | — |
| Arms C and D, 8B | No | Yes | — |
| Arm E, rotated, 8B ↔ 7B | No | Yes (A100; J-lens needs gradients through the whole model) | — |
| Calibration, gate, arm A and arm B, 32B | No | No at full precision | Yes |

## IV. Order of Spending

The first stage is free or close to it: materials, ratings design, fit validation design and the power simulation on stand-in inputs.

The second stage is the 8B core on Colab Pro: calibration, the gate, then arm A with its size check and text-edit control. This puts one result on the board before the full design runs. If the gate fails, the instrument failed, and that is reported before anything else is spent.

The third stage is the remaining 8B arms, C, D and optionally E, still on Colab Pro.

The fourth stage is the 32B check on a rented card. It runs only if the 8B core passes its gate and gives a result worth checking at scale. A positive slope, a tight null and an inconclusive result each count. The point of the 32B arm is to ask whether the 8B answer holds at scale, not to rescue it.

The human fit ratings are the one real cost before the main test. They are paid for only after the gate passes, and in two stages: 200 pairings first, and the other 600 only if surprisal fails validation on those 200. Who rates is still open in PREREG.md. A survey-panel estimate for stage 1 is tens of dollars, not hundreds. Check current pricing.

## V. Funding

The work runs whether or not anyone funds it. The cost is human fit ratings and rented GPU hours, not salaries. If you want the 32B arm run and the results published here, support would pay for exactly that. A funding link will be added to this section when one exists. Every result funded that way goes into `results/` under the same rules as the rest: dated, sealed, and published whatever it shows.

## What This Is Not

It is not a budget. The figures are rough and dated.

It is not a stopping rule for analysis. The analysis is fixed in PREREG.md. This plan decides only what gets run, and when.

*Run the cheap arm first. Spend on scale only when there is something to scale.*

*Troy Teno | December 2026*
*Planning Note — Not Sealed*
