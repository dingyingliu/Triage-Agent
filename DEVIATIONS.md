# Deviations from handoff.md.md

1. **Handoff filename.** The handoff is `handoff.md.md`, not `HANDOFF.md`. Contents unchanged. (2026-10-02)
2. **Models and provider (changes what is measured).** Dingying replaced the four DeepSeek/Gemini models in section 6 with a broad range of models accessed through OpenRouter, both cheap and frontier models. Final model list and number of models: to be agreed with Dingying before any judge call. (2026-10-02)
3. **Budget.** Cap is 15 USD (about 20 CAD) on OpenRouter for all API calls, instead of 20 USD. (2026-10-02)
4. **Key storage.** At Dingying's request the API key lives in a git-ignored `.env` file in the project root (`OPENROUTER_API_KEY`), loaded with `python-dotenv`. The key is never printed, logged or committed. (2026-10-02)
5. **Simulator.** Icarus Verilog 12.0 runs inside WSL Ubuntu 26.04 (`wsl -e ...`), Python runs on Windows. (2026-10-02)
6. **No `_ifc.txt` files.** `dataset_spec-to-rtl` at the pinned commit has only `_prompt.txt`, `_ref.sv`, `_test.sv` for 156 problems. Sequential vs combinational will be decided by a `clk` input in RefModule's port list instead. (2026-10-02)
