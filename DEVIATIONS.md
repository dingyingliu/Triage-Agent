# Deviations from handoff.md.md

1. **Handoff filename.** The handoff is `handoff.md.md`, not `HANDOFF.md`. Contents unchanged. (2026-10-02)
2. **Models and provider (changes what is measured).** Dingying replaced the four DeepSeek/Gemini models in section 6 with a broad range of models accessed through OpenRouter, both cheap and frontier models. Final model list and number of models: to be agreed with Dingying before any judge call. (2026-10-02)
3. **Budget.** Cap is 15 USD (about 20 CAD) on OpenRouter for all API calls, instead of 20 USD. (2026-10-02)
4. **Key storage.** At Dingying's request the API key lives in a git-ignored `.env` file in the project root (`OPENROUTER_API_KEY`), loaded with `python-dotenv`. The key is never printed, logged or committed. (2026-10-02)
5. **Simulator.** Icarus Verilog 12.0 runs inside WSL Ubuntu 26.04 (`wsl -e ...`), Python runs on Windows. (2026-10-02)
6. **No `_ifc.txt` files.** `dataset_spec-to-rtl` at the pinned commit has only `_prompt.txt`, `_ref.sv`, `_test.sv` for 156 problems. Sequential vs combinational will be decided by a `clk` input in RefModule's port list instead. (2026-10-02)
7. **Largest problems instead of a random 40.** Agreed with Dingying (plan 1). Each class is sorted by size (spec + design + testbench characters), largest first, instead of the `random.Random(20261001)` shuffle. Site order within a problem still uses `random.Random(20261001 + problem number)`. (2026-10-02)
8. **Thinking off.** Agreed with Dingying (plan 1). Every model runs with thinking off, or at the lowest setting it allows, and an output cap of about 2,000 tokens, instead of each model's default. Matches MAGE's own setup (claude-3-5-sonnet-20241022, no thinking). The MAGE prompt stays verbatim. (2026-10-02)
9. **About 15 models instead of 4.** The shortlist gets the smoke test; Dingying picks the final set from measured costs. (2026-10-02)
10. **Clock name.** Prob145_circuit8 uses `clock`, not `clk`; it counts as sequential. (2026-10-02)
11. **Budget split.** 20 USD key limit: 5 USD for testing and smoke tests, 15 USD for the full run. Replaces item 3. (2026-10-02)
