---
name: draft-user-manual
description: Draft or revise product user manuals, operator guides, installation guides, and deployment manuals from repository evidence or user notes. Use when the primary deliverable tells end users, operators, or administrators how to install, configure, operate, maintain, or recover a product. Do not use for general project documentation or learning-oriented tutorials.
---

# Draft User Manual

Draft clear, factual manuals for operators or end users. Base the document on repository facts, user instructions, and any existing manual content; do not invent behavior that is not supported by the available source material.

## Default behavior

- Infer the target language from the user request. If the user does not specify a language, write in English.
- Preserve product names, executable names, config keys, API paths, file paths, environment variables, and code identifiers exactly unless the user explicitly asks to localize them.
- Write for the stated audience. If no audience is given, assume operators or administrators for deployment-style manuals and end users for product-usage manuals.

## Workflow

1. Read the existing manual or source materials first.
   - Prefer repository documentation, config files, scripts, CLI help text, migrations, and deployment assets over assumptions.
   - If facts are missing, call out the gap instead of filling it with guesses.
2. Determine scope.
   - Identify whether the user wants a full manual, a section rewrite, a translation, or a bare-minimum first draft.
   - Keep the outline proportional to the requested scope.
3. Build a practical outline.
   - Typical sections: purpose, scope, prerequisites, installation or deployment, configuration, operation, maintenance, troubleshooting, and rollback or recovery.
   - Omit irrelevant sections. Flag unresolved safety or recovery requirements before the affected procedure.
4. Draft in the requested language.
   - Use short declarative sentences.
   - Keep steps ordered and explicit.
   - Use tables only when they materially improve scanning.
5. Check that each consequential step has a precondition, expected result, stop condition, and safe next action. Verify technical claims against the source. Mark unknowns and keep blocked procedures visibly incomplete.

## Operational safety

- Document procedures within the requested scope. Writing a manual grants no permission to execute the procedures. Check commands against source or help text without changing the deployment.
- Before actions that change services, data, or permissions, identify the target, required authority, service impact, and approval needed. Distinguish fresh installation, upgrade, and recovery.
- Use placeholders for sensitive values. Prefer verified secret prompts or protected configuration. Keep secrets out of command arguments, history, logs, examples, screenshots, and diagnostic output. If secure input is undocumented, state the gap and stop before that step.
- Before a risky change, specify which data and configuration to preserve, how to verify a usable recovery point, and who can authorize recovery. Distinguish service rollback from restoring data. Include compatibility and data-loss checks before restoring.
- On partial failure, require a state check before retrying. End with observable service health and data checks. Never invent a rollback command or assume a migration is reversible.

## Style rules

- Prefer direct instructional language.
- Explain why a step matters only when it prevents mistakes or reduces operator confusion.
- Keep examples concrete: real filenames, service names, ports, commands, and directories when available.
- For translated manuals, keep technical terminology stable and natural in the target language instead of translating identifiers mechanically.
- When updating an existing manual, preserve confirmed structure where possible and improve clarity with minimal churn.

## Output shape

- Start with a title that matches the actual deliverable.
- Add a short introduction that states the manual's audience and scope.
- Use numbered steps for procedures and flat bullets for inventories or checks.
- Separate prerequisites from execution steps.
- End with operational checks, troubleshooting notes, or known limitations when the source supports them.

## References

- Read [the English example](references/example-en.md) for structure, tone, or section ordering when helpful. Use project evidence for commands, credentials handling, and deployment details.
- If the current repository already contains a user manual draft, treat that file as the primary style and fact source for revisions.
