# 01 — Setting Up the Repository

*Before any code: a public home, a written plan, and protections that keep the record honest.*

## What We Did

We created this GitHub repository and wrote two documents before writing any experiment code: the README, which says what the experiment asks, and PREREG.md, the pre-registration, which fixes how the answer will be judged. We added licenses so others can reuse the work, made `main` the default branch, and protected it so its history cannot be rewritten.

## Why This Comes First

An experiment can go wrong in a quiet way. You collect data, look at it, and then choose the analysis that makes it look best. Nobody needs to intend this for it to happen. Small choices, such as which threshold, which subset or which test, drift toward the result you hoped for.

Pre-registration is the guard. You write down every choice before there is data to tempt you, and you commit it publicly, so the date is on record. Afterwards, anyone can compare what was planned with what was done. A change is still allowed, but it has to be written down as a dated amendment with a reason.

That only works if the record cannot be quietly edited. Git keeps the history of every change. Branch protection stops anyone from deleting `main` or overwriting its history, so the commit that shows the plan came before the data stays where it is.

## Run It Yourself

You do not need to run anything to set up a repository like this. To get your own copy of this one:

```
git clone https://github.com/mpe-framework/seam-test
cd seam-test
```

To protect a branch in your own repository on GitHub: open **Settings → Rules → Rulesets → New ruleset → New branch ruleset**. Name it, set enforcement to **Active**, add the default branch as the target, and tick **Restrict deletions** and **Block force pushes**. Leave **Require a pull request** off if you want to keep pushing directly.

## What Each File Is For

**README.md** is the front door: the question, the setup, the possible answers, the file layout and what the work does not claim.

**PREREG.md** is the plan, with every threshold fixed. Values not yet decided are marked **[OPEN]** and listed in its section 12. It is a draft until its status line says Approved and gives a date. From that point it is never edited. Changes go in a separate amendments file.

**COMPUTE_PLAN.md** says which machine runs which step, and fixes the rule that cheap steps run before expensive ones.

**LICENSE** (MIT) covers code. **LICENSE-docs** (Creative Commons Attribution 4.0) covers writing, materials and results. Without a license, people can read public work but cannot legally reuse it.

**results/** will hold every output in a dated folder. Nothing there is ever overwritten. A failed run is kept like a successful one.

## What It Means

The plan exists, it is public, and its date is protected. Everything after this can be checked against it.

## What It Does Not Mean

It does not mean the plan is right. Pre-registration makes the plan visible and fixed. It does not make it good. That is what review is for, and why the draft stays a draft until it has been read.

*Write the rule before the game. Then play by it.*
