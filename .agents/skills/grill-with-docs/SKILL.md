---
name: grill-with-docs
description: Interview the user about a design and prepare confirmed glossary entries and architectural decision records for approval.
disable-model-invocation: true
---

# Design interview with documentation

Read the [grilling instructions](../grilling/SKILL.md) and [domain modeling instructions](../domain-modeling/SKILL.md) before starting. Use the interview rules for questions and confirmation, and the domain rules for terminology, context boundaries, and document formats.

1. Inspect existing project terminology, decisions, and relevant code. Establish the design question and identify the first unresolved dependency.
2. Ask one question at a time using the grilling workflow. Check facts yourself. After each answer, keep confirmed terms, decisions and reasons, and open questions separate in the conversation. A proposed answer stays tentative until the user accepts it.
3. For each confirmed decision, apply the domain skill's criteria for offering an architectural decision record (ADR). Respect explicit requests to record a particular decision.
4. Summarize the agreed design, remaining uncertainty, and proposed document changes with paths. Ask for confirmation of shared understanding. If the user corrects the summary, resolve the correction before proceeding.
5. Ask separately for permission to write the proposed documents unless the user has already authorized those specific writes. Until both confirmation and permission are present, keep drafts in chat. For a discussion-only request, finish with the summary.
6. Write only approved glossary entries and ADRs. Check paths, numbering, and consistency with existing terms. Report changed files and unresolved decisions.

On cancellation, stop immediately. This workflow ends with documentation. Implementation requires a separate request.
