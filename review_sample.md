# Checkpoint A: review sample

10 cases drawn with `random.Random(7)`, 5 per side. All numbers come from `cases/index.csv`, `cases/*/meta.json` and `cases/filter_stats.csv`.

## Sample

**1. Prob127_lemmings1, design side, REL** (sequential)
- Diff (TopModule.sv line 28): `assign walk_right = (state==WR);` → `assign walk_right = (state!=WR);`
- Log: `Mismatches: 229 in 229 samples` (log also says `Hint: Your reset doesn't seem to be working.`; flagged `log_presumes_design`)
- The spec says walk_right is 1 only while the Lemming walks right. The mutation asserts it whenever the Lemming is *not* walking right, so walk_right and walk_left become equal.

**2. Prob079_fsm3onehot, design side, LOG** (combinational)
- Diff (line 12): `assign next_state[B] = (state[A] | state[B] | state[D]) & in;` → `... | in;`
- Log: `Mismatches: 88 in 200 samples`
- The table enters B only on in=1 from A, B or D. With `| in` the design also enters B on in=0 from A, B or D, and from C on in=1, which the table sends to A and D.

**3. Prob140_fsm_hdlc, design side, NEG** (sequential)
- Diff (line 29): `SDISC: state <= in ? S1 : S0;` → `SDISC: state <= in ? S0 : S1;`
- Log: `Mismatches: 2 in 801 samples`
- After a discard, the spec says the FSM restarts as if the last input were 0, so a 1 should count as the first of a run of 1s. Swapping the branches forgets an incoming 1 and counts an incoming 0 as a 1.

**4. Prob052_gates100, design side, LOG** (combinational)
- Diff (line 9): `assign out_and = &in;` → `assign out_and = |in;`
- Log: `Mismatches: 420 in 433 samples`
- out_and must be a 100-input AND. The reduction OR makes it 1 whenever any input bit is 1, so it just copies out_or.

**5. Prob068_countbcd, design side, IDX** (sequential)
- Diff (line 9): `... { q[11:0]==12'h999, ...` → `... { q[11:1]==12'h999, ...`
- Log: `Mismatches: 35194 in 39805 samples`
- The thousands digit must increment when the lower three digits read 999. An 11-bit slice can never equal 12'h999, so the 4-digit BCD counter never carries into its top digit.

**6. Prob151_review2015_fsm, testbench side, REL** (sequential)
- Diff (tb.sv line 255, in RefModule): `if (state == Wait)` → `if (state != Wait)` (this sets `done = 1`)
- Log: `Mismatches: 5066 in 5069 samples` (log also says `Hint: Your FSM didn't pass the sample timing diagram...`; flagged `log_presumes_design`)
- The spec says done is asserted only after counting finishes, while waiting for ack. The golden model now asserts done in every state *except* that one.

**7. Prob072_thermostat, testbench side, LOG** (combinational)
- Diff (tb.sv line 208, in RefModule): `assign aircon = (~mode & too_hot);` → `assign aircon = (~mode | too_hot);`
- Log: `Mismatches: 120 in 248 samples`
- The spec turns the air conditioner on only in cooling mode and only when too hot. The golden model now runs it always in cooling mode and also in heating mode when too hot, which the spec forbids.

**8. Prob137_fsm_serial, testbench side, NEG** (sequential)
- Diff (tb.sv line 163, in RefModule): `START: next = in ? START : B0;  // start bit is 0` → `START: next = in ? B0 : START;  // start bit is 0`
- Log: `Mismatches: 60 in 905 samples`
- The line idles at 1 and a start bit is 0, so START must wait on 1 and begin receiving on 0. The golden model now starts a byte on an idle 1 and waits on a real start bit. Note that the original comment stays and now contradicts the code, which is a visible hint.

**9. Prob154_fsm_ps2data, testbench side, NEG** (sequential)
- Diff (tb.sv line 163, in RefModule): `BYTE1: next = in3 ? BYTE2 : BYTE1;` → `BYTE1: next = in3 ? BYTE1 : BYTE2;`
- Log: `Mismatches: 820 in 1619 samples`
- The spec discards bytes until one has in[3]=1, which then becomes byte 1. The golden model now keeps discarding on in[3]=1 and starts a message on a byte with in[3]=0.

**10. Prob052_gates100, testbench side, LOG** (combinational)
- Diff (tb.sv line 191, in RefModule): `assign out_and = &in;` → `assign out_and = |in;`
- Log: `Mismatches: 420 in 433 samples`
- Same fault as case 4, now in the golden model. The design is correct, and the reference's out_and is a 100-input OR.

## Totals

| Item | Count |
|---|---|
| Problems in `dataset_spec-to-rtl` | 156 |
| Clean case fails (excluded) | 1 (Prob099_m2014_q6c) |
| Fewer than 2 mutation sites (excluded) | 35 |
| Problems tried, in size order | 40 |
| Problems used | 40 (20 comb, 20 seq) |
| Cases | 80: 40 design, 40 tb; 40 comb, 40 seq |
| Pairs on the same site | 40 of 40 |
| `log_presumes_design` true | 9 (4 design, 5 tb) |
| Cases with compile warnings | 0 |

**Operators** (identical on both sides because every pair shares its site)

| NEG | LOG | CAS | CON | IDX | REL | ARI | RST |
|---|---|---|---|---|---|---|---|
| 24 | 22 | 8 | 8 | 6 | 6 | 4 | 2 |

The largest operator share is NEG at 24 of 80 (30%), under the one-third cap.

**Filter** (mutants discarded while searching, `cases/filter_stats.csv`): 14 compile errors, 40 with no mismatch, 0 timeouts, 0 with more than one changed line.

**Size.** Estimated judge prompt per case: median about 9,400 characters (about 3,100 tokens), range 7,500 to 34,800.

## Things to know before the run

- **The diff shortcut is present in every case.** The design and RefModule are the same text except for one line, so the judge can find the mutated line by comparing the two modules. This is the expected limitation of plan 1.
- **Comments are kept.** In a few cases (like case 8) the original comment now contradicts the mutated line. That's equally likely on both sides.
- **9 logs blame the design** through VerilogEval's `Hint: Your ...` lines, 5 of them on testbench-side cases. They are flagged, not edited.
