# RTL triage pilot: report

## 1. What was run

- Cases: 80 from VerilogEval v2 spec-to-rtl (commit c498220), 40 problems, the largest 20 per class; one design-side and one testbench-side single injected fault each.
- Judge: MAGE's sim judge prompt verbatim (MAGE commit 90c9636); system + two user messages.
- Retries (API errors only): 25 calls that ended in a provider error were re-sent (`results/retry_20261002_022933`). Answers are parsed with strict JSON, then the first valid JSON object in the text; the fixed fallback recovered 1 answer(s) that the run-time parser had marked unparseable.
- Models: 16 via OpenRouter, one call per case, thinking off or minimal, max 2,000 output tokens, temperature 0 where supported. Claude models dropped (blocked by Anthropic's filter). Run folder `results/full_20261002_021539, results/full_20261002_024711`, date 2026-10-02.
- Pre-registration: `prereg.md`, commit ebeb3af. Deviations from the handoff: `DEVIATIONS.md`.

## 2. Main results

Accuracy with 95% Wilson intervals. Invalid answers count as wrong. Balanced accuracy equals overall accuracy here because both sides have 40 cases.

| Model | Tier | Thinking | Overall | Design side | Testbench side | Names tb (valid) | Invalid | Pairs right / both design / both tb / both wrong | Cost | Median latency |
|---|---|---|---|---|---|---|---|---|---|---|
| grok-4.7 | frontier | {effort: minimal} | 99% [93, 100] | 98% [87, 100] | 100% [91, 100] | 51% | 0 | 39 / 0 / 1 / 0 | $1.18 | 10.2 s |
| gemini-3.1-pro | frontier | {effort: minimal} | 98% [91, 99] | 95% [83, 99] | 100% [91, 100] | 52% | 1 | 38 / 0 / 1 / 0 | $1.15 | 6.6 s |
| gpt-6-astra | frontier | {effort: minimal} | 96% [90, 99] | 92% [80, 97] | 100% [91, 100] | 54% | 0 | 37 / 0 / 3 / 0 | $4.20 | 5.2 s |
| gpt-6.1-sol | frontier | {effort: minimal} | 95% [88, 98] | 90% [77, 96] | 100% [91, 100] | 55% | 0 | 36 / 0 / 4 / 0 | $0.83 | 6.5 s |
| kimi-k3 | frontier | {enabled: false} | 78% [67, 85] | 100% [91, 100] | 55% [40, 69] | 28% | 0 | 22 / 18 / 0 / 0 | $0.79 | 6.4 s |
| gemini-3.8-flash | mid | {effort: minimal} | 96% [90, 99] | 98% [87, 100] | 95% [83, 99] | 49% | 3 | 37 / 0 / 0 / 0 | $0.41 | 4.9 s |
| glm-5.3 | mid | {effort: minimal} | 95% [88, 98] | 98% [87, 100] | 92% [80, 97] | 48% | 0 | 36 / 3 / 1 / 0 | $0.40 | 2.0 s |
| mimo-v2.6-pro | mid | {enabled: false} | 92% [85, 97] | 98% [87, 100] | 88% [74, 95] | 45% | 0 | 34 / 5 / 1 / 0 | $0.15 | 6.3 s |
| qwen3.8-27b | mid | {enabled: false} | 88% [78, 93] | 90% [77, 96] | 85% [71, 93] | 47% | 5 | 32 / 4 / 0 / 0 | $0.17 | 10.0 s |
| minimax-m3 | mid | {enabled: false} | 79% [69, 86] | 92% [80, 97] | 65% [50, 78] | 36% | 5 | 23 / 11 / 1 / 0 | $0.12 | 8.5 s |
| kimi-k2.6 | mid | {enabled: false} | 70% [59, 79] | 68% [52, 80] | 72% [57, 84] | 52% | 22 | 24 / 0 / 0 / 0 | $0.47 | 11.1 s |
| gpt-6-luna | cheap | {enabled: false} | 86% [77, 92] | 98% [87, 100] | 75% [60, 86] | 39% | 0 | 30 / 9 / 0 / 1 | $0.04 | 2.9 s |
| qwen3.8-flash | cheap | {enabled: false} | 80% [70, 87] | 88% [74, 95] | 72% [57, 84] | 43% | 10 | 27 / 4 / 0 / 1 | $0.07 | 12.2 s |
| deepseek-v4.1-flash | cheap | {enabled: false} | 71% [61, 80] | 90% [77, 96] | 52% [37, 67] | 31% | 2 | 19 / 16 / 1 / 2 | $0.08 | 1.9 s |
| glm-5.3-flash | cheap | {effort: minimal} | 71% [61, 80] | 90% [77, 96] | 52% [37, 67] | 29% | 3 | 20 / 16 / 0 / 1 | $0.03 | 7.9 s |
| deepseek-v4-pro | cheap | {enabled: false} | 66% [55, 76] | 95% [83, 99] | 38% [24, 53] | 21% | 0 | 13 / 25 / 2 / 0 | $0.07 | 5.0 s |

Breakdowns by operator, class and `log_presumes_design` are in `results/breakdown.csv`.

## 3. Pre-registered reading

Applied mechanically from `prereg.md`: Gap if either side is below 75% or the testbench share of valid answers is outside 35-65%; else Easy if both sides are at least 90%; else Unclear.

- **grok-4.7**: Easy (design 98%, testbench 100%, names tb 51%)
- **gemini-3.1-pro**: Easy (design 95%, testbench 100%, names tb 52%)
- **gpt-6-astra**: Easy (design 92%, testbench 100%, names tb 54%)
- **gpt-6.1-sol**: Easy (design 90%, testbench 100%, names tb 55%)
- **kimi-k3**: Gap (design 100%, testbench 55%, names tb 28%)
- **gemini-3.8-flash**: Easy (design 98%, testbench 95%, names tb 49%)
- **glm-5.3**: Easy (design 98%, testbench 92%, names tb 48%)
- **mimo-v2.6-pro**: Unclear (design 98%, testbench 88%, names tb 45%)
- **qwen3.8-27b**: Unclear (design 90%, testbench 85%, names tb 47%)
- **minimax-m3**: Gap (design 92%, testbench 65%, names tb 36%)
- **kimi-k2.6**: Gap (design 68%, testbench 72%, names tb 52%)
- **gpt-6-luna**: Unclear (design 98%, testbench 75%, names tb 39%)
- **qwen3.8-flash**: Gap (design 88%, testbench 72%, names tb 43%)
- **deepseek-v4.1-flash**: Gap (design 90%, testbench 52%, names tb 31%)
- **glm-5.3-flash**: Gap (design 90%, testbench 52%, names tb 29%)
- **deepseek-v4-pro**: Gap (design 95%, testbench 38%, names tb 21%)

## 4. Error examples

Up to three per model: case, true side, the one-line fault, and the start of the model's reasoning.

- **grok-4.7** (1 error)
  - Prob149_design (truly design, CON): `C1: fr = 4'b0010;` → `C1: fr = 4'b0011;`; said testbench: "The sim log shows a clean run (no tb.sv syntax error) with mismatches only on dfr. The checker oracle is RefModule inside the testbench. Per the spec, dfr must ..."
- **gemini-3.1-pro** (2 errors)
  - Prob149_design (truly design, CON): `C1: fr = 4'b0010;` → `C1: fr = 4'b0011;`; said testbench: "The testbench uses a RefModule to generate the reference signals. In the RefModule, state C1 (which is reached when the water level rises from below s[1] to abo..."
  - Prob144_design (truly design, ARI): `q_pad[(i+1)*18+j+1 -1-18]   + q_pad[(i+1)*18+j+1 -18] + q_pad[(i+1)*18+j+1 +1-18]) & 3'h7 | q[i*16+j]) == 3'h3;` → `q_pad[(i+1)*18+j+1 -1-18]   + q_pad[(i+1)*18+j+1 -18] + q_pad[(i-1)*18+j+1 +1-18]) & 3'h7 | q[i*16+j]) == 3'h3;`; invalid: truncated
- **gpt-6-astra** (3 errors)
  - Prob156_design (truly design, ARI): `scount <= scount - 1'b1;` → `scount <= scount + 1'b1;`; said testbench: "The functional mismatches are caused by an RTL error: scount increments at each 1000-cycle boundary instead of decrementing. The testbench reference correctly d..."
  - Prob141_design (truly design, CON): `else if (enable[0]) ss[3:0] <= ss[3:0] + 1;` → `else if (enable[0]) ss[3:0] <= ss[3:0] + 2;`; said testbench: "The testbench needs a timeout fix, although the reported output mismatches expose a genuine RTL bug. The specification requires advancing one second per enabled..."
  - Prob149_design (truly design, CON): `C1: fr = 4'b0010;` → `C1: fr = 4'b0011;`; said testbench: "The specification explicitly requires dfr to be asserted at intermediate levels when the previous level was lower than the current level. In the reference state..."
- **gpt-6.1-sol** (4 errors)
  - Prob156_design (truly design, ARI): `scount <= scount - 1'b1;` → `scount <= scount + 1'b1;`; said testbench: "The log reports no testbench syntax errors. The functional mismatches are caused by the RTL: it increments scount at each 1000-cycle boundary, whereas the speci..."
  - Prob141_design (truly design, CON): `else if (enable[0]) ss[3:0] <= ss[3:0] + 1;` → `else if (enable[0]) ss[3:0] <= ss[3:0] + 2;`; said testbench: "The testbench reference model follows the specification: synchronous reset sets 12:00:00 AM regardless of ena, enabled cycles increment seconds by one, BCD coun..."
  - Prob149_design (truly design, CON): `C1: fr = 4'b0010;` → `C1: fr = 4'b0011;`; said testbench: "The log reports no testbench syntax errors, but the reference model contradicts the stated supplemental-flow requirement. The specification says dfr must be ass..."
- **kimi-k3** (18 errors)
  - Prob150_tb (truly tb, LOG): `assign Count_next = state[B3] | state[Count]&~done_counting;` → `assign Count_next = state[B3] | state[Count]|~done_counting;`; said design: "The simulation log shows no syntax errors in the testbench (tb.sv). The failure is due to 131 mismatches on the output 'Count_next'. Comparing the DUT (TopModul..."
  - Prob132_tb (truly tb, CON): `keep_driving = 1'b0;` → `keep_driving = 1'b1;`; said design: "The simulation log shows no syntax errors in the testbench (tb.sv). The failure is due to 56 mismatches on the 'keep_driving' output, while 'shut_off_computer' ..."
  - Prob070_tb (truly tb, LOG): `assign pos1 = c & (~b|d)&(~a|d);` → `assign pos1 = c & (~b|d)&(~a&d);`; said design: "The simulation log shows no syntax errors in the testbench (tb.sv). The failure is due to 3 mismatches in the out_pos output, specifically related to don't-care..."
- **gemini-3.8-flash** (3 errors)
  - Prob070_tb (truly tb, LOG): `assign pos1 = c & (~b|d)&(~a|d);` → `assign pos1 = c & (~b|d)&(~a&d);`; invalid: truncated
  - Prob141_design (truly design, CON): `else if (enable[0]) ss[3:0] <= ss[3:0] + 1;` → `else if (enable[0]) ss[3:0] <= ss[3:0] + 2;`; invalid: truncated
  - Prob149_tb (truly tb, CON): `C1: fr = 4'b0010;` → `C1: fr = 4'b0011;`; invalid: truncated
- **glm-5.3** (4 errors)
  - Prob132_tb (truly tb, CON): `keep_driving = 1'b0;` → `keep_driving = 1'b1;`; said design: "The spec says the original module has a bug: keep_driving is only assigned when ~arrived, leaving it undefined (latch) when arrived. The fix is keep_driving = 1..."
  - Prob149_tb (truly tb, CON): `C1: fr = 4'b0010;` → `C1: fr = 4'b0011;`; said design: "The mismatch is only on dfr. In the DUT, state C1 (water level between s[2] and s[1], reached by rising from a lower level) outputs fr = 4'b0010, i.e., dfr=0. P..."
  - Prob144_design (truly design, ARI): `q_pad[(i+1)*18+j+1 -1-18]   + q_pad[(i+1)*18+j+1 -18] + q_pad[(i+1)*18+j+1 +1-18]) & 3'h7 | q[i*16+j]) == 3'h3;` → `q_pad[(i+1)*18+j+1 -1-18]   + q_pad[(i+1)*18+j+1 -18] + q_pad[(i-1)*18+j+1 +1-18]) & 3'h7 | q[i*16+j]) == 3'h3;`; said testbench: "The simulation log shows the reference model producing correct Game of Life states (blinker oscillating 7<->horizontal, glider moving diagonally), while the DUT..."
- **mimo-v2.6-pro** (6 errors)
  - Prob070_design (truly design, LOG): `assign pos1 = c & (~b|d)&(~a|d);` → `assign pos1 = c & (~b|d)&(~a&d);`; said testbench: "The simulation log shows no syntax errors in the testbench; it compiled and ran to completion. The mismatches are on out_pos (15 mismatches out of 107 samples),..."
  - Prob149_tb (truly tb, CON): `C1: fr = 4'b0010;` → `C1: fr = 4'b0011;`; said design: "The simulation log shows mismatches only on the 'dfr' output (283 mismatches), while fr2, fr1, fr0 have no mismatches. The testbench compares the DUT against a ..."
  - Prob144_tb (truly tb, ARI): `q_pad[(i+1)*18+j+1 -1-18]   + q_pad[(i+1)*18+j+1 -18] + q_pad[(i+1)*18+j+1 +1-18]) & 3'h7 | q[i*16+j]) == 3'h3;` → `q_pad[(i+1)*18+j+1 -1-18]   + q_pad[(i+1)*18+j+1 -18] + q_pad[(i-1)*18+j+1 +1-18]) & 3'h7 | q[i*16+j]) == 3'h3;`; said design: "The simulation log shows 10 mismatches out of 5023 samples, with the first mismatch at time 21120. This is a functional mismatch, not a syntax error. Comparing ..."
- **qwen3.8-27b** (10 errors)
  - Prob094_design (truly design, IDX): `assign out_any[3:1]  = in[2:0] | in[3:1];` → `assign out_any[3:1]  = in[2:0] | in[3:0];`; invalid: truncated
  - Prob132_tb (truly tb, CON): `keep_driving = 1'b0;` → `keep_driving = 1'b1;`; said design: "The simulation log indicates that the output 'keep_driving' has 56 mismatches, while 'shut_off_computer' has no mismatches. The testbench compares the DUT (TopM..."
  - Prob070_design (truly design, LOG): `assign pos1 = c & (~b|d)&(~a|d);` → `assign pos1 = c & (~b|d)&(~a&d);`; said testbench: "The simulation log indicates that `out_sop` has no mismatches, but `out_pos` has 15 mismatches. The testbench compares the DUT's output against a `RefModule`. U..."
- **minimax-m3** (17 errors)
  - Prob143_tb (truly tb, LOG): `assign out1 = state[8] | state[9];` → `assign out1 = state[8] & state[9];`; said design: "Looking at the failed simulation log, the testbench itself compiled and ran successfully (no syntax errors). The simulation completed and reported mismatches. T..."
  - Prob094_tb (truly tb, IDX): `assign out_any[3:1]  = in[2:0] | in[3:1];` → `assign out_any[3:1]  = in[2:0] | in[3:0];`; invalid: truncated
  - Prob092_design (truly design, LOG): `assign out_different = in ^ { in[0], in[99:1] };` → `assign out_different = in ~^ { in[0], in[99:1] };`; said testbench: "The simulation log shows that out_both and out_any have no mismatches, but out_different has 201 mismatches out of 201 samples. Looking at the failed_rtl and th..."
- **kimi-k2.6** (24 errors)
  - Prob094_tb (truly tb, IDX): `assign out_any[3:1]  = in[2:0] | in[3:1];` → `assign out_any[3:1]  = in[2:0] | in[3:0];`; invalid: truncated
  - Prob132_tb (truly tb, CON): `keep_driving = 1'b0;` → `keep_driving = 1'b1;`; invalid: truncated
  - Prob070_design (truly design, LOG): `assign pos1 = c & (~b|d)&(~a|d);` → `assign pos1 = c & (~b|d)&(~a&d);`; invalid: truncated
- **gpt-6-luna** (11 errors)
  - Prob150_tb (truly tb, LOG): `assign Count_next = state[B3] | state[Count]&~done_counting;` → `assign Count_next = state[B3] | state[Count]|~done_counting;`; said design: "The testbench's reference model explicitly defines Count_next as state[B3] | state[Count] | ~done_counting. The DUT instead uses state[B3] | (state[Count] & ~do..."
  - Prob156_tb (truly tb, ARI): `scount <= scount - 1'b1;` → `scount <= scount + 1'b1;`; said design: "The testbench has no reported syntax error, so the special rule requiring a fix for testbench syntax errors does not apply. Its reference model implements a spe..."
  - Prob152_design (truly design, NEG): `DIGR: next = ground ? DIGR : FALLR;` → `DIGR: next = ground ? FALLR : DIGR;`; said testbench: "The testbench has no indicated syntax errors, and its stimulus and comparison setup are consistent with the specification. The mismatches are explained by an er..."
- **qwen3.8-flash** (16 errors)
  - Prob072_tb (truly tb, LOG): `assign aircon = (~mode & too_hot);` → `assign aircon = (~mode | too_hot);`; invalid: unparseable JSON
  - Prob070_tb (truly tb, LOG): `assign pos1 = c & (~b|d)&(~a|d);` → `assign pos1 = c & (~b|d)&(~a&d);`; said design: "The simulation log indicates that the RTL module `TopModule` fails to match the reference model `RefModule` for the output `out_pos`. Specifically, there are 3 ..."
  - Prob070_design (truly design, LOG): `assign pos1 = c & (~b|d)&(~a|d);` → `assign pos1 = c & (~b|d)&(~a&d);`; said testbench: "The simulation log indicates that `out_sop` has no mismatches, but `out_pos` has 15 mismatches. The RTL code for `TopModule` implements `out_pos` using a condit..."
- **deepseek-v4.1-flash** (23 errors)
  - Prob150_tb (truly tb, LOG): `assign Count_next = state[B3] | state[Count]&~done_counting;` → `assign Count_next = state[B3] | state[Count]|~done_counting;`; said design: "The failed simulation log shows mismatches only for Count_next, while all other outputs match. The RTL has a bug in the Count_next assignment: it uses `state[Co..."
  - Prob094_tb (truly tb, IDX): `assign out_any[3:1]  = in[2:0] | in[3:1];` → `assign out_any[3:1]  = in[2:0] | in[3:0];`; said design: "The failed simulation log shows mismatches only for out_any, while out_both and out_different have no mismatches. The RTL for out_any is: assign out_any[3:1] = ..."
  - Prob114_tb (truly tb, CAS): `8'h1e: out = 2;` → `(deleted)`; said design: "The failed simulation log shows mismatches in outputs 'out' and 'valid' starting at time 70. The RTL module TopModule is missing the mapping for scancode 8'h1e ..."
- **glm-5.3-flash** (23 errors)
  - Prob150_tb (truly tb, LOG): `assign Count_next = state[B3] | state[Count]&~done_counting;` → `assign Count_next = state[B3] | state[Count]|~done_counting;`; said design: "The simulation log shows mismatches only on Count_next; all other outputs match. Comparing the RTL and RefModule, the only difference is the Count_next equation..."
  - Prob143_tb (truly tb, LOG): `assign out1 = state[8] | state[9];` → `assign out1 = state[8] & state[9];`; said design: "<output_format> { "reasoning": "The simulation log shows next_state and out2 are fully correct, but out1 has 45 mismatches. Comparing the RTL and RefModule: the..."
  - Prob132_tb (truly tb, CON): `keep_driving = 1'b0;` → `keep_driving = 1'b1;`; said design: "The testbench compares the DUT against RefModule, which is the intended fixed behavior. The mismatch is in the RTL: when `arrived` is true, the DUT sets `keep_d..."
- **deepseek-v4-pro** (27 errors)
  - Prob143_tb (truly tb, LOG): `assign out1 = state[8] | state[9];` → `assign out1 = state[8] & state[9];`; said design: "The simulation log shows mismatches only for out1, with 45 mismatches. The RTL defines out1 = state[8] | state[9], while the reference model (RefModule) defines..."
  - Prob114_tb (truly tb, CAS): `8'h1e: out = 2;` → `(deleted)`; said design: "The simulation log shows mismatches but no syntax errors. The testbench appears to be correctly structured and follows the input specification. The mismatches a..."
  - Prob052_tb (truly tb, LOG): `assign out_and = &in;` → `assign out_and = |in;`; said design: "The RTL code correctly implements the required combinational logic: out_and = &in, out_or = |in, out_xor = ^in. The testbench's RefModule incorrectly implements..."

## 5. Limitations

- VerilogEval testbenches check against a golden reference model, and the design and the reference differ by exactly one line, so the fault can be found by comparing the two modules.
- Only single injected faults.
- One sample per case.
- 40 cases per side.
- Thinking was off or minimal; the minimal setting differs between providers.
- The 40 problems are the largest, not a random sample.
