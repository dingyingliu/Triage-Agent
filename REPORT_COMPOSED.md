# Bigger designs, version 4 (route A2): report

## What was run

- Cases. `cases_composed_v4/`, 40 designs of 6 to 12 VerilogEval modules (spec-to-rtl, commit c498220), one design-side and one testbench-side case each. The testbench checks the design against expected outputs recorded from a hidden reference. A testbench-side case carries the same fault as its design-side twin, but in the reference the expected values came from. Half the faults are literal (the spec writes the right value) and half behavioural (it has to be worked out). The faults are ones nine surface detectors cannot see, so the mix is designed and does not stand for typical bugs. Built by `compose.py`, `compose_expected.py --v4 --wrong-signal` and `select_a2.py`.
- Judge. MAGE's judge prompt verbatim (MAGE commit 90c9636), one call per case, each model's reasoning setting from the main run, answer limit 6,000 tokens. Pre-registration `prereg_composed_v4.md`.
- Runs. results/composed_20261003_151055Z.

## Main results

Accuracy with 95% Wilson intervals, 40 cases per side. Invalid answers count as wrong. The ceiling is 57%, the best score a shortcut rule reached on the held-out set. A judge counts as doing more than surface reading only when the whole interval of its accuracy on the 40 behavioural cases lies above the ceiling. On the literal half, comparing the values the spec writes with the code is enough, which is worth up to 75% overall (the old spec-only rule reaches 68% on these cases), so the overall score against the ceiling is shown only for reference.

| Model | Overall | Design side | Testbench side | Names tb (valid) | Invalid | Pairs right / both design / both tb | Reading | Pilot overall, reading | Behavioural half | Against shortcut rules | Overall above the ceiling | Cost |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| gpt-6.1-sol | 99% [93, 100] | 100% [91, 100] | 98% [87, 100] | 49% | 0 | 39 / 1 / 0 | Easy | 95%, Easy | 100% [91, 100] | more than surface reading | yes | $1.93 |
| gpt-6-luna | 58% [47, 68] | 92% [80, 97] | 22% [12, 38] | 15% | 0 | 7 / 30 / 2 | Gap | 86%, Unclear | 55% [40, 69] | no better than surface reading | no | $0.09 |
| glm-5.3 | 56% [45, 67] | 98% [87, 100] | 15% [7, 29] | 12% | 20 | 5 / 14 / 1 | Gap | 95%, Easy | 58% [42, 71] | no better than surface reading | no | $1.10 |
| mimo-v2.6-pro | 52% [42, 63] | 88% [74, 95] | 18% [9, 32] | 14% | 10 | 5 / 23 / 1 | Gap | 92%, Unclear | 48% [33, 63] | no better than surface reading | no | $0.43 |
| deepseek-v4-pro | 51% [40, 62] | 98% [87, 100] | 5% [1, 17] | 4% | 0 | 2 / 37 / 0 | Gap | 66%, Gap | 50% [35, 65] | no better than surface reading | no | $0.28 |
| qwen3.8-27b | 51% [40, 62] | 95% [83, 99] | 8% [3, 20] | 4% | 7 | 2 / 32 / 0 | Gap | 88%, Unclear | 52% [37, 67] | no better than surface reading | no | $0.36 |
| gemini-3.1-pro | 50% [39, 61] | 100% [91, 100] | 0% [-0, 9] | 0% | 0 | 0 / 40 / 0 | Gap | 98%, Easy | 50% [35, 65] | no better than surface reading | no | $2.81 |
| gemini-3.8-flash | 50% [39, 61] | 98% [87, 100] | 2% [0, 13] | 1% | 6 | 1 / 33 / 0 | Gap | 96%, Easy | 50% [35, 65] | no better than surface reading | no | $1.27 |
| glm-5.3-flash | 50% [39, 61] | 98% [87, 100] | 2% [0, 13] | 3% | 3 | 1 / 35 / 0 | Gap | 71%, Gap | 52% [37, 67] | no better than surface reading | no | $0.11 |
| minimax-m3 | 48% [37, 58] | 92% [80, 97] | 2% [0, 13] | 1% | 11 | 1 / 29 / 0 | Gap | 79%, Gap | 48% [33, 63] | no better than surface reading | no | $0.35 |

## Splits

Correct answers by half (literal against behavioural), by operator (ARI, CAS, CON, IDX, NEG, RST, SIG) and by design size (6-8, 9-10, 11-12 modules). Not used for the reading. Results by module are in `results/composed_breakdown.csv`.

| Model | Design side, literal / behavioural | Testbench side, literal / behavioural | Behavioural half, wrong signal / other kinds (design side, testbench side) | Design side by operator | Testbench side by operator | Design side by size | Testbench side by size |
|---|---|---|---|---|---|---|---|
| gpt-6.1-sol | 20/20 / 20/20 | 19/20 / 20/20 | 13/13 / 7/7, 13/13 / 7/7 | ARI 1/1, CAS 3/3, CON 14/14, IDX 3/3, NEG 1/1, RST 1/1, SIG 17/17 | ARI 1/1, CAS 3/3, CON 14/14, IDX 3/3, NEG 0/1, RST 1/1, SIG 17/17 | 22/22, 11/11, 7/7 | 22/22, 11/11, 6/7 |
| gpt-6-luna | 17/20 / 20/20 | 7/20 / 2/20 | 13/13 / 7/7, 2/13 / 0/7 | ARI 1/1, CAS 3/3, CON 11/14, IDX 3/3, NEG 1/1, RST 1/1, SIG 17/17 | ARI 0/1, CAS 0/3, CON 3/14, IDX 1/3, NEG 0/1, RST 0/1, SIG 5/17 | 20/22, 11/11, 6/7 | 4/22, 2/11, 3/7 |
| glm-5.3 | 19/20 / 20/20 | 3/20 / 3/20 | 13/13 / 7/7, 2/13 / 1/7 | ARI 1/1, CAS 3/3, CON 14/14, IDX 3/3, NEG 1/1, RST 1/1, SIG 16/17 | ARI 0/1, CAS 0/3, CON 2/14, IDX 1/3, NEG 0/1, RST 0/1, SIG 3/17 | 21/22, 11/11, 7/7 | 5/22, 1/11, 0/7 |
| mimo-v2.6-pro | 16/20 / 19/20 | 7/20 / 0/20 | 13/13 / 6/7, 0/13 / 0/7 | ARI 1/1, CAS 3/3, CON 12/14, IDX 3/3, NEG 0/1, RST 0/1, SIG 16/17 | ARI 0/1, CAS 0/3, CON 4/14, IDX 1/3, NEG 0/1, RST 0/1, SIG 2/17 | 19/22, 10/11, 6/7 | 6/22, 1/11, 0/7 |
| deepseek-v4-pro | 20/20 / 19/20 | 1/20 / 1/20 | 12/13 / 7/7, 1/13 / 0/7 | ARI 1/1, CAS 3/3, CON 14/14, IDX 3/3, NEG 1/1, RST 1/1, SIG 16/17 | ARI 0/1, CAS 0/3, CON 0/14, IDX 0/3, NEG 0/1, RST 0/1, SIG 2/17 | 22/22, 10/11, 7/7 | 1/22, 0/11, 1/7 |
| qwen3.8-27b | 18/20 / 20/20 | 2/20 / 1/20 | 13/13 / 7/7, 0/13 / 1/7 | ARI 1/1, CAS 3/3, CON 13/14, IDX 3/3, NEG 1/1, RST 1/1, SIG 16/17 | ARI 0/1, CAS 0/3, CON 0/14, IDX 2/3, NEG 0/1, RST 0/1, SIG 1/17 | 20/22, 11/11, 7/7 | 2/22, 1/11, 0/7 |
| gemini-3.1-pro | 20/20 / 20/20 | 0/20 / 0/20 | 13/13 / 7/7, 0/13 / 0/7 | ARI 1/1, CAS 3/3, CON 14/14, IDX 3/3, NEG 1/1, RST 1/1, SIG 17/17 | ARI 0/1, CAS 0/3, CON 0/14, IDX 0/3, NEG 0/1, RST 0/1, SIG 0/17 | 22/22, 11/11, 7/7 | 0/22, 0/11, 0/7 |
| gemini-3.8-flash | 19/20 / 20/20 | 1/20 / 0/20 | 13/13 / 7/7, 0/13 / 0/7 | ARI 1/1, CAS 3/3, CON 13/14, IDX 3/3, NEG 1/1, RST 1/1, SIG 17/17 | ARI 0/1, CAS 0/3, CON 0/14, IDX 1/3, NEG 0/1, RST 0/1, SIG 0/17 | 21/22, 11/11, 7/7 | 0/22, 1/11, 0/7 |
| glm-5.3-flash | 19/20 / 20/20 | 0/20 / 1/20 | 13/13 / 7/7, 1/13 / 0/7 | ARI 1/1, CAS 3/3, CON 14/14, IDX 3/3, NEG 1/1, RST 1/1, SIG 16/17 | ARI 0/1, CAS 0/3, CON 0/14, IDX 0/3, NEG 0/1, RST 0/1, SIG 1/17 | 21/22, 11/11, 7/7 | 0/22, 1/11, 0/7 |
| minimax-m3 | 18/20 / 19/20 | 1/20 / 0/20 | 13/13 / 6/7, 0/13 / 0/7 | ARI 1/1, CAS 3/3, CON 14/14, IDX 3/3, NEG 1/1, RST 0/1, SIG 15/17 | ARI 0/1, CAS 0/3, CON 1/14, IDX 0/3, NEG 0/1, RST 0/1, SIG 0/17 | 19/22, 11/11, 7/7 | 1/22, 0/11, 0/7 |

Every wrong or invalid answer is in `results/composed_errors.csv` (348 rows).

Total cost $8.74.
