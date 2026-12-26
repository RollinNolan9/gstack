---
name: llm-council
description: Ask several AI models the same question, have them rank each other's answers anonymously, and get one combined answer. Runs karpathy/llm-council through OpenRouter, which costs money per question. Use for /llm-council.
disable-model-invocation: true
---

# LLM Council

Runs the three-stage council from https://github.com/karpathy/llm-council without
its web page: each model answers, the models rank the anonymized answers, and a
chairman model writes the final one.

## Before running

- **The question leaves this machine.** It goes to OpenRouter and to every model
  on the council. Never include secrets. If the question needs private code or
  data, show the user what you would send and get their OK first.
- **Each run is 9 paid calls** with the default four models.
- The council sees only the text you send, not this repo or chat. Make the
  question self-contained.

## Run

Write the question to a file in a temporary directory, then run this from the
folder that holds this SKILL.md:

```bash
./council.sh <question-file>
```

It can take a few minutes, so allow a 10-minute timeout. To change the models,
set `COUNCIL_MODELS` (comma-separated OpenRouter IDs) and `CHAIRMAN_MODEL`.

## Report

Lead with the chairman's final answer. Then give the average ranking and any
point where the models truly disagreed. Name any model that failed to answer.

If it fails with 401 or 403, or says the host is blocked, OpenRouter access is
not set up. In a cloud session, ask for a credential for `openrouter.ai` with the
`request_credential` tool if you have it. Otherwise tell the user to set
`OPENROUTER_API_KEY`. Never ask for the key in chat.
