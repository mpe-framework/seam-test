# 02 — How Many Trials? The Power Simulation

*Before running an experiment, find out how much data it needs to give a clear answer either way.*

## What We Did

We wrote `scripts/08a_power_simulation.R`. It invents thousands of fake versions of the Seam Test where we already know the true answer, runs the planned analysis on each, and counts how often the analysis gets it right. We ran it with stand-in inputs. It says two repeats of the 800 pairings, 1,600 injected trials, would be enough. That number is provisional. The real one comes later, from real inputs.

## Why

Every experiment can fail in two opposite ways. It can miss an effect that is really there, because there was too little data to see it. Or it can find nothing and leave you unable to say whether that means "no effect" or "not enough data." The second failure is the quieter one, and it wastes the whole run.

A power simulation guards against both before any money or GPU time is spent. You choose the smallest effect worth caring about. Here that is an odds ratio of 0.80 per standard deviation of fit, about four to five percentage points of localization. Then you ask two questions. If the effect is exactly that size, how often does the analysis detect it? That is **power**. If there is no effect at all, how often does the analysis say so clearly, with an interval too tight to hide an effect of interest? That is **precision**. The PREREG requires both to be at least 80%.

## Run It Yourself

You need R and one package, lme4.

**Windows or Mac.** Download R from [cran.r-project.org](https://cran.r-project.org) and install it with the default options. Open R and type:

```r
install.packages("lme4")
```

**Linux (Debian or Ubuntu).**

```
sudo apt-get install r-base-core r-cran-lme4
```

Then, from the top folder of the repository:

```
Rscript scripts/08a_power_simulation.R --inputs standin
```

On Windows, if `Rscript` is not found, give its full path, for example `"C:\Program Files\R\R-4.4.2\bin\Rscript.exe"`, using the version number you installed.

The full run took 35 minutes on four cores. For a quick look, use fewer fake datasets. The numbers will be noisier, but it finishes in a few minutes:

```
Rscript scripts/08a_power_simulation.R --inputs standin --reps 100
```

The script writes a new folder under `results/` named with the date. It refuses to overwrite a folder that already exists. Rename or move the earlier one if you want to run again on the same day.

**Reproducibility.** The master seed is 20261201, and each fake dataset gets its own seed from it. The same command gives the same numbers on any machine, with any number of cores, on Windows, Mac or Linux. We checked that the Windows method of running in parallel and the Linux method give identical output, digit for digit. The versions we used were R 4.3.3 and lme4 1.1-35.1. A different lme4 version could change the last decimal places.

## What the Code Does

The script has five parts.

**Stand-in inputs.** The real fit scores do not exist yet, because the materials are not written. So the script invents fit scores that have the shape the real design will have. Each concept has 2 sentences written around it (it fits well), 2 written around its topic partner (it fits somewhat), and 36 it does not fit at all. The invented hit rates are 25% with injection and 10% without, the weakest result that would still pass the gate. Choosing the weakest passing instrument makes the estimate cautious.

**Centring.** Each concept's fit scores have that concept's average subtracted, then are divided by the typical spread. One unit of fit now means one standard deviation within a concept. That is the scale the smallest slope of interest is written on.

**One fake experiment.** For a given number of repeats R, the function `simulate_fit` builds a complete fake dataset. Each concept gets a random offset, because some concepts are easier to spot than others. Each sentence gets one, because some sentences get picked more often whatever happens. Each pairing gets one too. Then the true slope is applied: −0.223 for the power check, 0 for the precision check. A virtual coin is flipped with the resulting probability for every trial, and the result is recorded as a hit or a miss.

**The analysis.** The script fits exactly the model the PREREG specifies, a mixed logistic regression, using lme4's `glmer`. It keeps the estimated slope and its standard error, and builds a 95% interval from them.

**Counting.** This is done 1,000 times with the true slope and 1,000 times with zero, for R = 1, then R = 2, and so on. The run stops at the first R where power and precision both reach 80%.

## What Came Out

| Repeats R | Injected trials | Power | Precision | False positives |
| --- | --- | --- | --- | --- |
| 1 | 800 | 0.709 | 0.490 | 0.045 |
| 2 | 1,600 | 0.936 | 0.884 | 0.066 |

R = 2 passes both. The average estimated slope was −0.222 against a true −0.223, so the analysis is not biased. Every one of the 4,000 fits finished. Full output is in `results/2026-12-02_power_simulation_provisional/`.

## Three Things That Went Wrong, and What They Taught

**Every fit warned.** The first test run flagged every fit with a warning. The cause was a **singular fit**: with one or two repeats per pairing, there is not enough data to see how much pairings differ from each other, so the model estimates that variation as zero. It happened in 1,993 of 2,000 fits at R = 1 and 615 at R = 2. That is a limit of the data, not a broken fit. The slope estimates were still correct. We changed the script to record singular fits separately instead of calling them failures, and wrote that rule into the PREREG.

**One model term was wrong.** The essay's model gave a "pairing" effect to every trial, including shams. But a sham has no concept injected, so it has no pairing. The fix restricts the pairing effect to injected trials. It is written `(0 + inj | pairing)`. A small change in notation, but it is the difference between a model that matches the experiment and one that does not.

**It would not have run in parallel on Windows.** The first version used R's `mclapply`, which splits work across cores by copying the running process. Windows cannot do that. Run on Windows, it would have used one core and taken about four times as long. The fix uses a different method there, a socket cluster, and we confirmed it gives identical numbers.

Each of these was caught by running a tiny version first, 8 fake datasets instead of 1,000. Always run small before running big.

## What It Means

If the real instrument is at least as good as the weakest one the gate allows, and the real fit scores are shaped like the stand-ins, two repeats of the 800 pairings will be enough. That is 1,600 injected trials and 80 shams, a few hours on one GPU.

## What It Does Not Mean

It does not set the sample size. The PREREG says the binding number comes from a second run with the real fit scores and the real gate results. This run checks the machinery and gives a first estimate.

It is not exact. At R = 2, false positives came out at 6.6% when they should be 5%. With 1,000 fake datasets, chance alone moves that figure by about 0.7 points, so 6.6% is a little high to be luck. The quick intervals used in the simulation run slightly too narrow at this sample size. That makes the reported power and precision slightly optimistic. The main analysis uses a more careful interval, the profile interval, which is less prone to this. Whether to add a safety margin to R is an open question for the binding run.

It does not say anything about whether fit matters. Every number here comes from invented data.

*Count the trials before you run them. Then run the count again when the real numbers arrive.*
