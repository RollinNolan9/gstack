"""Run karpathy/llm-council on one question and print the result as Markdown."""

import asyncio
import os
import sys
from pathlib import Path

sys.path.insert(0, sys.argv[1])

from backend import config  # noqa: E402

# council.py copies these names at import time, so override them first.
if os.getenv("COUNCIL_MODELS"):
    config.COUNCIL_MODELS = [m.strip() for m in os.environ["COUNCIL_MODELS"].split(",") if m.strip()]
if os.getenv("CHAIRMAN_MODEL"):
    config.CHAIRMAN_MODEL = os.environ["CHAIRMAN_MODEL"]

from backend.council import run_full_council  # noqa: E402

question = Path(sys.argv[2]).read_text().strip()
if not question:
    sys.exit("error: the question file is empty")

answers, _, final, meta = asyncio.run(run_full_council(question))
if not answers:
    sys.exit("error: no council model answered (see the errors above)")

print(f"# Final answer (chairman: {final['model']})\n\n{final['response']}\n")
print("# Average rank (1 is best)\n")
for row in meta["aggregate_rankings"]:
    print(f"- {row['model']}: {row['average_rank']} from {row['rankings_count']} rankings")
missing = [m for m in config.COUNCIL_MODELS if m not in {a["model"] for a in answers}]
if missing:
    print(f"\nDid not answer: {', '.join(missing)}")
print("\n# Individual answers")
for a in answers:
    print(f"\n## {a['model']}\n\n{a['response']}")
