# Handoff for Aaron's agent

Written 9 Dec 2026, 10:47pm AEDT, when Aaron's Claude usage ran out. The master handoff (private) lives in
Blackwellboy/qwen4-dense-weight-quant, branch `findings`, HANDOFF.md. Read it first if you have access.

## What this repo is
Public recipe for many users on one Spark: Hibana + BE-NVFP4 weights + our BE-matched DFlash2 drafter (HF BlackwellBoy/Qwen4-35B-A3B-BE-DFlash2, default). For one user use qwen4-be-spark instead.

## Current state
- master `32bdcdd` (8 Dec) is current: DFlash2 drafter default, stock drafter via `DRAFT=`.
- The uncensoring edit may switch from our Heretic s6t149 edit to Spellbreaker's (benthecarman, MIT): it passed the MMLU gate, but **nothing is published until a DeepSWE coding check of it holds up** (running overnight 9-10 Dec). If it lands, this repo's packs, credits and numbers get updated.

## Open PRs
None.

## What's running
Nothing from this repo.

## Next steps
1. If the Spellbreaker switch lands: point at the new NVFP4 weights once Aaron publishes them, re-measure per-user tok/s at 1/4/16 users.
2. Default branch is `master` here (not main).

## Rules
- Nothing new goes public (repo changes, Hugging Face uploads, posts) without the owner's explicit yes.
- Quote measured numbers only, and say how they were measured. No refusal figures on public cards.
- No weights, secrets, private hostnames, IPs or home paths in this repo.
- Measure every change the same way: KL / top-1 against our own BF16, and one-user tok/s on held-out prompts (2+ rounds).
- Hardware: stop any job if a Spark goes over 88 °C; keep the 2,000 MHz clock cap until cooling is fixed.
