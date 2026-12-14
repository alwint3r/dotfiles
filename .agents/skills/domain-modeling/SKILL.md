---
name: domain-modeling
description: Build and sharpen a project's domain model. Use when the user wants to pin down domain terminology or a ubiquitous language, record an architectural decision, or when another skill needs to maintain the domain model.
---

# Domain Modeling

Read the relevant glossary, existing decisions, and code first. Establish how the user wants to work:

- **Discussion or review:** Challenge terminology, explore concrete cases, and propose changes in chat. Keep files unchanged. Use this mode when write intent is unclear.
- **Documentation maintenance:** When the user requests file changes, record only confirmed terms and decisions within the requested scope. A request to write an ADR authorizes that record alone.

When another skill coordinates the work, follow its confirmation and write timing rules. In particular, keep interview notes in chat until the interview workflow permits writing.

## File structure

Most repos have a single context:

```
/
├── CONTEXT.md
├── docs/
│   └── adr/
│       ├── 0001-event-sourced-orders.md
│       └── 0002-postgres-for-write-model.md
└── src/
```

If a `CONTEXT-MAP.md` exists at the root, the repo has multiple contexts. The map points to where each one lives:

```
/
├── CONTEXT-MAP.md
├── docs/
│   └── adr/                          ← system-wide decisions
├── src/
│   ├── ordering/
│   │   ├── CONTEXT.md
│   │   └── docs/adr/                 ← context-specific decisions
│   └── billing/
│       ├── CONTEXT.md
│       └── docs/adr/
```

Respect existing file conventions. Create a missing glossary or ADR directory only when writing an approved entry. For multiple contexts, follow the map and ask if the target is ambiguous.

## During the session

### Challenge against the glossary

When the user uses a term that conflicts with the existing language in `CONTEXT.md`, call it out immediately. "Your glossary defines 'cancellation' as X, but you seem to mean Y — which is it?"

### Sharpen fuzzy language

When the user uses vague or overloaded terms, propose a precise canonical term. "You're saying 'account' — do you mean the Customer or the User? Those are different things."

### Discuss concrete scenarios

When domain relationships are being discussed, stress-test them with specific scenarios. Invent scenarios that probe edge cases and force the user to be precise about the boundaries between concepts.

### Cross-reference with code

When the user states how something works, check whether the code agrees. If you find a contradiction, surface it: "Your code cancels entire Orders, but you just said partial cancellation is possible — which is right?"

### Record confirmed terms

Use [CONTEXT-FORMAT.md](./CONTEXT-FORMAT.md). Keep the glossary focused on domain definitions and preferred language. Exclude implementation details, working notes, and unresolved proposals. Check for an existing definition before adding a term.

### Offer ADRs sparingly

Honor explicit requests to document decisions. When suggesting an additional ADR, require all three conditions:

1. **Hard to reverse** — the cost of changing your mind later is meaningful
2. **Surprising without context** — a future reader will wonder "why did they do it this way?"
3. **The result of a real trade-off** — there were genuine alternatives and you picked one for specific reasons

Use [ADR-FORMAT.md](./ADR-FORMAT.md) for approved records. Check the target directory for existing decisions and the next free number. Report the files changed or the proposals awaiting approval.
