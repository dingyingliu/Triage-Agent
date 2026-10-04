You are joining a research project as a second, outside reviewer. Please read before you write anything.

The project folder is
C:\Users\dingy\VScode Projects\Triage Agent

Your own folder is
C:\Users\dingy\VScode Projects\Triage Agent\codex_handoff

Start with HANDOFF.md in your own folder. It gives the reading order, the rules and how to write the review. The full history is in PROGRESS.md in the project folder, newest at the bottom.

What the project is. A pilot on fault triage for hardware designs written at register-transfer level (RTL). A simulation fails, and a language model has to say which side is wrong, the design or the testbench with its expected values. I direct the project. Claude Code does the work and logs it in PROGRESS.md. Claude Cowork reviews it in cowork_handoff\claude cowork's review.md.

What has been done, in short.
1. Cases are twin pairs. In one the design has a one-line fault. In the other the design is correct and the expected values come from a reference with the same fault.
2. With the judge prompt of MAGE, most models blame the design almost every time.
3. With a neutral prompt and high reasoning, 13 models get 22 to 35 of 35 pairs right on designs of 6 to 12 modules.
4. On ten designs of 24 to 48 modules, GPT-6.1 Sol and Claude Sonnet 5.5 get 10 of 10 pairs right and four weaker models get 4 to 6.
5. On one design of 265 modules and 9,703 lines, four of five models find the faulty block. On the testbench side two of five models are right on the first call.
6. The models read blocks against their spec paragraphs. None traces the wrong value back to its source.

The question I want your help with. Our biggest design is the size of a small microcontroller core. A real processor for a personal device is far bigger and does not fit in a context window. The next step is a test on one real open-source design. I want to know
1. other ways to do this test,
2. how to engineer it for size, for example splitting the design into blocks, or a database or app that stores a memory the agent writes into and that is then compacted, given that a design cannot simply be summarised,
3. papers that have actually tried triage on huge designs,
4. articles from industry that say or give away how it is done there.
Also tell me anything in the work so far that you think is wrong, weak or over-read.

Rules. Write only inside your own folder, in codex_review.md. Do not change any other file. Do not open the file .env. Do not run any script that calls a model, because that costs money. Do not commit or push to git and do not install anything.
