# Glossary

*Working definitions for the terms this experiment uses. Plain language first. Precise enough to follow the work, not complete.*

## The Model and What We Do to It

**Language model.** A program that reads text and gives a probability for every possible next word. Everything else here is a way of looking inside that process.

**Token.** The unit a model reads. Usually a word or a piece of one. "Dog" is one token; a rare word may be several. The concepts in this experiment are chosen to be one token each, so each is one clean unit.

**Layer.** A model is a stack of identical processing blocks. Llama-3.1-8B has 32. Early layers handle surface features; later layers carry more abstract meaning. Where in the stack you intervene matters.

**Residual stream.** The running internal state the model carries from layer to layer, one long list of numbers (a vector) for each token. Each layer reads it and adds its own contribution. It is the main place where interventions are made, because anything added there is read by every layer above.

**Vector, direction.** A list of numbers, which can be pictured as an arrow in a space with thousands of dimensions. A direction is where the arrow points; its length is how far. Adding a direction to the residual stream pushes the model's internal state that way.

**Steering vector.** A direction that, when added to the residual stream, moves the model's behaviour in a predictable way, toward a topic, a word or a trait.

**Concept injection.** Adding a steering vector for a concept (say, *puppy*) while the model reads some text, then asking the model about its own state. It tests whether a model can notice something placed inside it.

**Mean-difference vector.** One way to build a concept's direction. Record the model's internal state when it is prompted with the concept, subtract the average state over many other words, and what remains points toward that concept. This experiment's primary vector.

**J-lens, J-space.** Another way to build a concept's direction. For each word, the J-lens finds the internal direction that most raises the chance of the model saying that word. The collection of those directions over thousands of words is the model's J-space. The paper behind the essay found that different models' J-spaces match up to a rotation.

**Normalization (of a vector).** Scaling a vector to a set length while keeping its direction. Every injected vector here gets the same length, so a difference in results cannot come from one vector simply being bigger.

**Strength, α.** How hard the vector pushes: its length relative to the typical size of the residual stream. Too weak, nothing happens. Too strong, the output breaks.

**bf16, quantization.** bf16 stores each model number in 16 bits, the model's normal precision here. Quantization squeezes numbers into fewer bits, often 4, to fit a big model on a small card. It changes the model's internals slightly, which matters when the internals are what you measure.

## The Experiment

**Fit.** How well a concept belongs in a sentence. *Puppy* fits a sentence about a dog; *carburetor* does not. The question is whether fit changes how often the model notices the injection.

**Surprisal.** How surprised the model is by a word in a given context: the negative log of the probability it gave that word. Low surprisal means expected. Fit is measured as negative surprisal, so higher fit means more expected.

**Within-concept centring.** Subtracting each concept's average fit from its fit scores, so only the variation inside one concept is used. This stops the analysis from simply learning that some concepts are odd in general.

**Localization.** The main task. The model reads ten sentences, one with the injection, and is asked which sentence was affected. Chance is one in ten.

**Sham.** The same passage and question with nothing injected. It measures how often the model picks the target sentence anyway. The real effect is injected accuracy minus sham accuracy.

**Calibration.** Choosing the layer and strength on material set aside for that purpose, then freezing the choice. Calibrating on the test material would let the test material shape its own result.

**Gate.** A check that the instrument works at all before using it. If the model cannot localize injections well above sham on the gate set, no fit result can mean anything.

**Size check.** Rescaling the injected activations back to their original size, to test whether a result comes from fit itself or from fitting vectors happening to grow the internal state more.

**Text-edit control.** Writing the concept into the sentence as words instead of injecting it. It separates noticing an injection from noticing odd content.

**KL divergence.** A measure of how far one probability distribution has moved from another. Here, how much the injection changed the model's predictions.

## Statistics

**Pre-registration.** Writing down the analysis, the thresholds and what counts as success before collecting data, and committing it publicly. It stops anyone, including the author, from adjusting the analysis to fit the results.

**Mixed logistic regression.** The model used to analyse yes-or-no outcomes (did it find the sentence?) when trials come in groups (sentences, pairings) that resemble each other. "Logistic" means it works on the log-odds of success. "Mixed" means it has both fixed and random effects.

**Odds, log-odds, odds ratio.** If something succeeds 25% of the time, the odds are 25 to 75, or 1 to 3. Log-odds is the logarithm of that. An odds ratio of 0.80 means the odds are multiplied by 0.8, a 20% reduction.

**Fixed effect.** A quantity the analysis estimates directly, such as the slope of fit, or each concept's own offset.

**Random effect.** Variation the analysis allows for without caring about each value, such as some sentences being easier to pick than others. It keeps the uncertainty honest when trials are not independent.

**Slope, β_fit.** How much the log-odds of localization change for one standard deviation more fit. The number the whole experiment is built to estimate.

**Smallest slope of interest.** The smallest effect worth detecting, fixed in advance. Here an odds ratio of 0.80. Smaller effects are treated as practically zero.

**Confidence interval.** A range that, under the model's assumptions, would contain the true value in 95% of repeated experiments. If it excludes zero, the effect is called significant. If it sits inside the smallest-slope-of-interest bounds, the effect is called negligible.

**Wald interval.** A quick way to compute a confidence interval: the estimate plus or minus about two standard errors. Used in the simulation for speed.

**Power.** The chance the experiment detects an effect that is really there, at the smallest size of interest. The target is 80%.

**Precision.** Here, the chance that, if there is no effect, the experiment says so with an interval tight enough to rule out any effect of interest. The target is also 80%. Power protects against missing a real effect; precision protects against an empty null.

**False positive.** Detecting an effect that is not there. With a 95% interval, it should happen about 5% of the time. The simulation checks this.

**Power simulation.** Inventing many fake datasets where the true answer is known, running the planned analysis on each, and counting how often it gets the right answer. It tells you how much data you need before you collect any.

**Singular fit.** A mixed model reporting that one source of variation is exactly zero. Usually it means there is too little data to see that variation, not that something broke.

**Seed.** The starting number for a random number generator. The same seed gives the same random numbers, which is what makes a simulation reproducible.

*A word you cannot define is a step you cannot check.*
