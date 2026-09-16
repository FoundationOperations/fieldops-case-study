# Support and maintenance

This repository is a maintained portfolio case study, not a hosted application,
product distribution, or production operations channel. Issues may report a
broken local check, an inaccessible explanation, or an inconsistency among the
public artifacts.

GitHub Actions runs the bounded public checks on a GitHub-hosted Ubuntu runner
with read-only repository permission. The workflow has no secret, deployment,
production connectivity, or release automation. The same checks run locally
with Bash, Python, SQLite support in Python, and ripgrep:

```bash
bash tests/verify.sh
```

The workflow is verification only. A contributor or maintainer should still
run the command before committing so disclosure or fixture failures are caught
before a pull request.

The checks validate public structure and synthetic examples only. They do not
verify a private deployment, provider behavior, business outcome, or historical
production state. Changes are published when the maintainer has reviewed those
boundaries and the local check passes; there is no promised release cadence.
