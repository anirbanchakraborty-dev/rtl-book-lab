# Language Models as Assistants

A language model was asked twice for twelve rules about the FIFO. The first question describes the ports in words. The second shows the source of a FIFO with a planted fault instead. A program judges all the rules. It reads them word by word, asks a solver whether any run breaks them, and counts the small faults that each true rule sees.

| File | What it holds |
| --- | --- |
| `formal/language-models-for-verification/question-spec.txt` | The question with the description |
| `formal/language-models-for-verification/answer-spec.txt` | The twelve rules that came back |
| `formal/language-models-for-verification/question-source.txt` | The question with the faulty source |
| `formal/language-models-for-verification/answer-source.txt` | The twelve rules that came back |
| `hdl/bugs/queues-and-arrays/full_ignored.sv` | The faulty FIFO, which writes a word although it is full |
| `hdl/bugs/language-models-for-verification/fifo.sv` | A FIFO that damages a word arriving behind two others |
| `tools/judge.py` | The judge |

The answers came from Claude Haiku 5.5 on January 1, 2027, each to a question asked once, and are kept as they came. The lab never asks a model, so every run judges the same lines. The second answer is judged on the good FIFO and on the faulty one. The first one is also judged on the FIFO that damages words, and all twelve rules hold there, although the simple test of the FIFO catches the fault.
