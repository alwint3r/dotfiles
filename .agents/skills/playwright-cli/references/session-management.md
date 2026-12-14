# Browser Session Management

The lifecycle and attachment syntax in [`command-contract.md`](command-contract.md) is authoritative.

Use named browser sessions to isolate automation contexts. Each named session has independent cookies, storage, cache, history, and tabs.

## Safe Default

Create a unique, in-memory session for the current task:

```bash
playwright-cli -s=task open https://example.com
playwright-cli -s=task snapshot
playwright-cli -s=task close
```

Use semantic, collision-resistant names when multiple tasks may run concurrently. Close only sessions created for the current task.

## Named Sessions

```bash
playwright-cli -s=public-check open https://example.com
playwright-cli -s=local-app open http://localhost:3000

playwright-cli -s=public-check snapshot
playwright-cli -s=local-app snapshot

playwright-cli -s=public-check close
playwright-cli -s=local-app close
```

List sessions when necessary to identify the task-owned session:

```bash
playwright-cli list
```

Do not interact with or close an unfamiliar session merely because it appears in this list.

## Persistent Profiles Are Opt-In

By default, keep browser state in memory. Persistent profiles can retain credentials, history, and site data on disk. Use them only when the user explicitly requests state persistence.

```bash
# Option A: task-owned persistent profile.
playwright-cli -s=task open https://example.com --persistent
playwright-cli -s=task close

# Option B: a new profile directory inside the private workspace.
playwright-cli -s=task open https://example.com --profile="${work:?}/profile"
playwright-cli -s=task close
```

Never point `--profile` at a person's normal browser profile unless the user explicitly requests that exact profile and accepts the exposure risk. Do not reuse a task profile across unrelated origins or users.

Connecting through `--extension` can expose an existing browser session and is subject to the same opt-in requirement.

## Configuration

Use reviewed project configuration when it is part of the requested workflow:

```bash
playwright-cli -s=task open http://localhost:3000 --config=/absolute/project/path/.playwright/my-cli.json
playwright-cli -s=task close
playwright-cli -s=task open http://localhost:3000 --browser=firefox
playwright-cli -s=task close
```

Inspect unfamiliar configuration before using it because it may select persistent profiles, proxies, downloads, or other sensitive paths.

## Destructive Session Commands

These operations require explicit approval. Check ownership and affected sessions first.

- `delete-data` removes profile data. Restrict it to the named, closed, task-owned profile.
- `close-all` closes multiple sessions. Prefer individual closes.
- `kill-all` is a last resort for stuck task-owned processes after targeted closure fails. Skip it if unrelated sessions could be affected.
- Never delete stale profiles or session data solely to free disk space without confirming ownership.

## Concurrent Sessions

Concurrent sessions are appropriate for isolated comparison or test work. Track every session name and close each one explicitly:

```bash
playwright-cli -s=variant-a open http://localhost:3000/?variant=a &
playwright-cli -s=variant-b open http://localhost:3000/?variant=b &
wait

playwright-cli -s=variant-a snapshot
playwright-cli -s=variant-b snapshot

playwright-cli -s=variant-a close
playwright-cli -s=variant-b close
```

Avoid broad cleanup commands even after concurrent runs.
