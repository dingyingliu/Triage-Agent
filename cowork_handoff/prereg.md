Prediction. tb_needs_fix true means the model says the testbench is at fault. False means the design.
Each model's design-side accuracy and testbench-side accuracy are each computed on 40 cases.
Easy. The model scores at least 90% on both sides. Single injected faults are easy for it to triage.
Gap. The model scores below 75% on either side, or names the testbench in fewer than 35% or more
than 65% of its valid answers. Triage is not solved for it.
Unclear. Anything else. The errors must be read before deciding.
Invalid answers (unparseable JSON, truncation, refusal) count as wrong in the main numbers and are
also reported separately.
