Literal or behavioural tags for the 20 faults of the version 4 real set (built by compose_expected.py --v4 --src
work/designs_v4_60 --out work/cases_v4_cap1 --allow-skip --n-pairs 20 --max-per-module 1). Made before any hunt or
judge call.

- literal_tags.csv. Claude Code's tags, with the spec words and a reason for each.
- literal_tags_second.jsonl. A second agent's tags (Cowork R12.2). It saw only the definitions and tagger_items.md.
- tagger_items.md. What the second agent saw, for each fault its spec section, the code around the line and the
  original and changed lines.
- literal_tags_agreement.txt. 17 of 20 agree (Cohen's kappa 0.67). The 3 disagreements leave both halves.

Route A2 (3 October 2026). Tags for the 112 candidate faults of work/a2_cands, used by select_a2.py.

- a2_tags_claude_code.csv. Claude Code's tags, committed before the second tagger was started. Model claude-opus-5-5.
- a2_tags_second.jsonl. The second tagger's tags. It ran as three separate agents, one per batch, each on model
  claude-opus-5-5, the same model as Claude Code.
- a2_second_tagger_prompt_batch_a.txt, _b.txt and _c.txt. The prompt of each agent exactly as sent, taken from the
  session record. It holds the definition from prereg_composed_v4.md and nothing else. The three readings Claude Code
  wrote in PROGRESS.md at 09.57 UTC were not part of it.
- a2_items_batch_a.md, _b.md and _c.md. What each agent read (designs D02 to D45, D46 to D92, D93 to D149).
- round1_second_tagger_prompt.txt. The prompt of the second tagger of the first round (the 20 faults above), also on
  claude-opus-5-5.
