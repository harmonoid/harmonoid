## Actions lockfile

`actions.lock` records the commit of every action these workflows use. After adding, removing or changing a `uses:` line, regenerate it from the repository root with the [actions-lock](https://docs.github.com/en/actions/how-tos/secure-your-work/lock-workflow-dependencies) extension of the GitHub CLI:

```bash
gh extension install github/gh-actions-lock
gh actions-lock
```
