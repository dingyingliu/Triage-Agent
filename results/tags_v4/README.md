Literal or behavioural tags for the 20 faults of the version 4 real set (built by compose_expected.py --v4 --src
work/designs_v4_60 --out work/cases_v4_cap1 --allow-skip --n-pairs 20 --max-per-module 1). Made before any hunt or
judge call.

- literal_tags.csv. Claude Code's tags, with the spec words and a reason for each.
- literal_tags_second.jsonl. A second agent's tags (Cowork R12.2). It saw only the definitions and tagger_items.md.
- tagger_items.md. What the second agent saw, for each fault its spec section, the code around the line and the
  original and changed lines.
- literal_tags_agreement.txt. 17 of 20 agree (Cohen's kappa 0.67). The 3 disagreements leave both halves.
