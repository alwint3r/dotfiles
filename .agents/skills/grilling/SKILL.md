---
name: grilling
description: Interview the user one question at a time to stress-test a plan, decision, or idea. Use for explicit requests to be grilled or challenged on reasoning.
---

Identify the decision the user wants to examine. Resolve dependencies first and probe assumptions, trade-offs, and failure cases. Recommend an answer with a short reason for each question.

Ask one question at a time and wait for the answer before choosing the next question.

When Pi's `question` tool is available, use it for every interview question instead of asking in normal chat:

- Ask exactly one question per tool call. Do not send several question calls together or prepare later questions before receiving the answer.
- Include your recommended answer and a short reason in `recommendation`.
- When there are concrete alternatives, provide concise `options` with descriptions of their trade-offs. Mark your recommended option's label with `(Recommended)`. The tool always lets the user write a custom answer.
- For an open-ended question, omit `options`; still include `recommendation`.
- Wait for the tool result, then use the user's answer to choose the next question. A recommendation is not the user's decision.
- If the user cancels, stop the interview and wait for them. Do not treat cancellation as an answer or approval, and do not immediately reopen the question.

If the tool is unavailable or reports that there is no interactive UI, ask one question in normal chat, include your recommendation, and wait for a reply.

Resolve factual questions by inspecting available evidence. Leave decisions to the user.

When the important branches are resolved, summarize agreed decisions, reasons, and open issues. Ask the user to confirm shared understanding. If they disagree, explore the first unresolved point. Keep the interview read-only. Confirmation establishes agreement; any subsequent file changes or implementation require authorization for that work.
