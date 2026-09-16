#!/usr/bin/env bash

set -euo pipefail

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$repo_root"

required_files=(
  .github/workflows/verify.yml
  README.md
  architecture.md
  SECURITY.md
  CONTRIBUTING.md
  SUPPORT.md
  LICENSE
  LICENSE-DOCS
  decisions/001-source-of-truth.md
  decisions/002-realtime-boundaries.md
  decisions/003-production-verification.md
  samples/workflow.json
  samples/schema.sql
  screenshots/README.md
)

for required_file in "${required_files[@]}"; do
  if [[ ! -s "$required_file" ]]; then
    printf 'FAIL: required file is missing or empty: %s\n' "$required_file" >&2
    exit 1
  fi
done

python3 - <<'PY'
import json
import re
import sqlite3
from pathlib import Path

root = Path.cwd()

readme = (root / "README.md").read_text(encoding="utf-8")
required_sections = [
    "Service-business scope",
    "Eric's role",
    "Problem",
    "Boundaries",
    "Selected workflow",
    "Measured outcomes and limitations",
    "Tradeoff",
    "Failure and lesson",
    "Verification",
    "Vendor boundaries",
    "Private-source disclosure",
]
headings = re.findall(r"^## (.+)$", readme, flags=re.MULTILINE)
positions = []
for section in required_sections:
    if section not in headings:
        raise SystemExit(f"FAIL: README section missing: {section}")
    positions.append(headings.index(section))
if positions != sorted(positions) or len(set(positions)) != len(positions):
    raise SystemExit("FAIL: README sections are not in the required order")

workflow = json.loads((root / "samples/workflow.json").read_text(encoding="utf-8"))
if workflow.get("fictional") is not True:
    raise SystemExit("FAIL: workflow fixture must declare fictional=true")
tenant_domain = workflow.get("tenant", {}).get("domain", "")
if not tenant_domain.endswith(".example"):
    raise SystemExit("FAIL: workflow tenant must use a reserved .example domain")
if not workflow.get("states") or not workflow.get("transitions"):
    raise SystemExit("FAIL: workflow fixture must define states and transitions")

schema = (root / "samples/schema.sql").read_text(encoding="utf-8")
database = sqlite3.connect(":memory:")
database.executescript(schema)
expected_tables = {"service_request", "service_job", "work_event", "external_reference"}
actual_tables = {
    row[0]
    for row in database.execute(
        "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'"
    )
}
if actual_tables != expected_tables:
    raise SystemExit(
        f"FAIL: schema tables differ: expected {sorted(expected_tables)}, got {sorted(actual_tables)}"
    )

link_pattern = re.compile(r"\[[^\]]+\]\(([^)]+)\)")
for markdown_file in root.rglob("*.md"):
    for target in link_pattern.findall(markdown_file.read_text(encoding="utf-8")):
        if target.startswith(("https://", "http://", "mailto:", "#")):
            continue
        target_path = target.split("#", 1)[0]
        if target_path and not (markdown_file.parent / target_path).resolve().exists():
            raise SystemExit(f"FAIL: broken local link in {markdown_file}: {target}")
PY

for adr in decisions/*.md; do
  for heading in Context Alternatives Decision Tradeoff "Failure mode" Verification "Current limitation"; do
    rg -q "^## ${heading}$" "$adr" || {
      printf 'FAIL: %s lacks required heading: %s\n' "$adr" "$heading" >&2
      exit 1
    }
  done
done

rg -q '^```mermaid$' architecture.md || {
  printf 'FAIL: architecture.md lacks a Mermaid diagram\n' >&2
  exit 1
}
rg -q '^## Text equivalent$' architecture.md || {
  printf 'FAIL: architecture.md lacks equivalent prose\n' >&2
  exit 1
}
rg -q 'CC BY 4\.0' README.md || {
  printf 'FAIL: README does not declare the documentation license\n' >&2
  exit 1
}
rg -q 'MIT' README.md || {
  printf 'FAIL: README does not declare the sample license\n' >&2
  exit 1
}
rg -q 'GitHub Actions' SUPPORT.md || {
  printf 'FAIL: SUPPORT.md does not document GitHub Actions verification\n' >&2
  exit 1
}

rg -q 'runs-on: ubuntu-latest' .github/workflows/verify.yml || {
  printf 'FAIL: verification workflow is not GitHub-hosted\n' >&2
  exit 1
}
if rg -n -i 'woodpecker|self-hosted|secrets\.' .github; then
  printf 'FAIL: CI contains a retired runner or secret reference\n' >&2
  exit 1
fi
if rg -n 'uses:' .github/workflows/verify.yml | rg -v 'uses: [^@]+@[0-9a-f]{40}([[:space:]]|$)'; then
  printf 'FAIL: CI action is not pinned to an immutable commit\n' >&2
  exit 1
fi

if rg -n -i \
  'macdaddy|quickbooks|stripe|zoom|railway|supabase|tailscale|cloudflared|10\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}|100\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}' \
  --glob '!tests/verify.sh' .; then
  printf 'FAIL: private-source or topology identifier found\n' >&2
  exit 1
fi

if rg -n \
  'sk_live_|ghp_[A-Za-z0-9]+|AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----' \
  --glob '!tests/verify.sh' .; then
  printf 'FAIL: credential-shaped content found\n' >&2
  exit 1
fi

if rg -n -i \
  '[0-9]+([.][0-9]+)?[[:space:]]*(seconds?|minutes?|hours?|days?|weeks?|months?|years?|%|percent)|\$[0-9]|time saved|reduced by|faster by' \
  --glob '*.md' --glob '!LICENSE*' .; then
  printf 'FAIL: quantitative outcome wording found\n' >&2
  exit 1
fi

email_matches=$(rg -o -N -i '[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}' \
  --glob '!LICENSE*' --glob '!tests/verify.sh' . || true)
if [[ -n "$email_matches" ]] && printf '%s\n' "$email_matches" | rg -v -i '@[A-Z0-9.-]+\.example$'; then
  printf 'FAIL: non-example email address found\n' >&2
  exit 1
fi

unexpected_files=$(find . -path ./.git -prune -o -type f -print | \
  rg -v '^\./(README\.md|architecture\.md|SECURITY\.md|CONTRIBUTING\.md|SUPPORT\.md|LICENSE|LICENSE-DOCS|decisions/[0-9]{3}-[a-z0-9-]+\.md|samples/(workflow\.json|schema\.sql)|screenshots/README\.md|tests/verify\.sh|\.github/workflows/verify\.yml|\.gitignore)$' || true)
if [[ -n "$unexpected_files" ]]; then
  printf 'FAIL: unexpected file(s):\n%s\n' "$unexpected_files" >&2
  exit 1
fi

printf 'PASS: structure, samples, links, licenses, and disclosure checks passed.\n'
