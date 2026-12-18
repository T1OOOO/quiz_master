"""Audit the actual Russian explanations, excluding headings and related questions."""
import argparse
import hashlib
import json
import re
from collections import Counter
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "next/apps/quiz_app/assets/study/round-materials.json"


def paragraph(text):
    return " ".join(text.split())


def explanation(row):
    stem, separator, rest = row["explanation"].partition("\nОтвет: ")
    answer, _, detail = rest.partition("\n")
    if not separator or not stem.strip() or not answer.strip():
        raise ValueError(f"Invalid question or answer: {stem[:80]}")
    article = row.get("reading", {})
    # A nearby chapter is useful for navigation, but does not answer this question.
    parts = [detail]
    if article.get("kind") != "context":
        parts.extend([article.get("body", ""), article.get("fact", "")])
    seen = {paragraph(x).casefold() for x in (stem, answer, "")}
    result = []
    for part in parts:
        for block in re.split(r"\n+", part):
            text = paragraph(block)
            key = text.casefold()
            if key not in seen:
                seen.add(key)
                result.append(text)
    return " ".join(result)


def audit(data, minimum):
    totals = Counter()
    missing = Counter()
    queue = {}
    for group in data["rounds"]:
        quiz = group["quiz_id"]
        for row in group["materials"]:
            totals[quiz] += 1
            size = len(explanation(row))
            if size >= minimum:
                continue
            missing[quiz] += 1
            text = row["explanation"]
            key = hashlib.sha256(text.encode()).hexdigest()
            record = queue.setdefault(key, dict(sha256=key, chars=size, text=text, quizzes=[]))
            if quiz not in record["quizzes"]:
                record["quizzes"].append(quiz)
    return totals, missing, sorted(queue.values(), key=lambda item: item["chars"])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--minimum", type=int, default=350)
    parser.add_argument("--queue", type=Path)
    parser.add_argument("--check", action="store_true", help="Fail if any short text remains")
    args = parser.parse_args()
    if args.minimum <= 0:
        parser.error("minimum must be positive")
    totals, missing, queue = audit(json.loads(SOURCE.read_text("utf-8")), args.minimum)
    for quiz in sorted(totals):
        print(f"{quiz}\t{missing[quiz]}/{totals[quiz]}")
    print(f"Short: {sum(missing.values())}/{sum(totals.values())}, "
          f"unique: {len(queue)}, quizzes affected: {len(missing)}/{len(totals)}")
    if args.queue:
        args.queue.write_text(json.dumps(queue, ensure_ascii=False, indent=2) + "\n", "utf-8")
    if args.check and missing:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
