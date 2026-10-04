# To-do list, kept by Claude Code

Sara decided on 4 October 2026 (UTC) that there is one current goal, and that everything else waits here until it is done. Each item says where the details are. Times are UTC.

## The one current goal

- Make one design bigger than 220 modules. Attempt all ways until that succeeds. Progress is logged in PROGRESS.md.
- **Done on 4 October 2026, 07.52 UTC.** A clean design of 440 modules is in designs_huge_440/ (14,335 lines, 536 inputs, 13 outputs, longest chain 254 blocks), built by compose_huge.py and verified by a second simulation. It has no fault yet. The list below is now open for Sara to choose from.

## Waiting, to revisit after the big design exists

1. **The pair on the huge design (in progress since 4 October, about 08.00 UTC, at Sara's instruction).** One fault, far upstream (Cowork R33.4, R34.2), with the copies made different so the faulty copy does not stand out (R33.1) and with the unknown-value check (R33.2). Then two label checks.
2. **The boundary test (next, at Sara's instruction, on GPT-6.1 Sol and Claude Sonnet 5.5).** Both cases of the huge pair, recording input tokens, completion tokens, finish reason and whether the explanation names the faulty block (R33.3).
3. **The ten big pairs** in cases_big/ (24 to 48 modules), built, label-checked and pre-registered, on hold. Either all 13 models (30 to 45 USD) or five models (3 to 4 USD). Cowork recommends running them before any huge design (R34.5).
4. **The simulation limit for all builds.** Sara mostly agreed to scale it. Cowork asks that a timeout stops a build and that the status of each recording is checked (R35.1). The double check found that time follows the copies of six slow modules, not the module count.
5. **Easier or harder.** The cheap test of the guess Sara made. One added sentence saying a fixed half of the blocks is verified, on the ten big pairs, about 1.5 to 2 USD (R34.3, and step 3 of the triage design pass).
6. **Triage tests, small steps** from the triage design pass (results/checks_20261004/triage_design_result.json), about 10 to 14 USD together. The judge prompt of MAGE at high reasoning. The editor instruction of MAGE on a wrong-file case. A probe agent against a single call (R34.4).
7. **The author test.** One model writes both the RTL and the testbench from VerilogEval specs. Measure by simulation how often a wrong RTL passes its own testbench and how many of those the testbench of another model catches, then compare triage by the author, by the same model fresh and by a different model (R35.2).
8. **Triage in a full flow, from RTL to tape-out.** When the main agent should call another judge, how, and what confirms the verdict of the judge (R35.3). Discussion so far in PROGRESS.md, 4 October, 07.07 UTC and after.
9. **A more realistic design.** One real open-source design of similar length as an anchor (candidates in the OpenROAD flow scripts, such as picorv32, ibex, uart, spi). Needs its own spec and label checks.
10. **Verilator.** Not installed. Useful for the unknown-value check (random start values) and for speed. Needs a go from Sara to install.
11. **Review 25, the four-version repair test.** On hold since 3 October. The triage design pass suggests a 2 USD form of it first.
12. **Open questions from the triage design pass.** Whether recording the expected values again counts as the testbench repair (R4.2, R25.6). Whether to test cases where both sides are wrong or the spec is silent. Reasoning setting and repeats for loop tests.
13. **Reports.** RECAP.md and REPORT_COMPOSED.md do not yet have the even-handed run, the side checks or anything after them. The accuracy on the cases where the best shortcut rule is wrong and the paired test between the two prompts are also still to do.
15. **Feeding a huge design in over several turns.** Sara, 4 October. For a design this big either a model with a window of about a million tokens is needed, or the design is given in parts over several turns. How to do that, and how it changes the result, is a question of its own.
14. **Gemini 3.1 Pro and Grok 4.7** were taken out of the even-handed run for cost. Their partial answers are kept in results/even_main_20261003_191538Z.
