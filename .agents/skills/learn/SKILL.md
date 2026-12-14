---
name: learn
description: Create conversational or self-contained learning materials, study plans, concept lessons, guided exercises, quizzes, and mastery checks for any domain. Use when the primary deliverable is tutoring, a learning response, or a study document. Do not use for authoring, reviewing, or maintaining repository-ready build-first technical tutorials whose lessons construct concrete artifacts.
---

# Teach and assess understanding

Choose the mode from the user's requested outcome. A project can be a learning exercise. For an authored, maintained build-first guide or repository tutorial series, use `learning-by-building-writer`. For “teach me by building X”, default to tutoring.

## Choose a mode

| Request | Mode | Deliverable |
| --- | --- | --- |
| “Teach me”, “work through this with me” | Tutor | A guided exchange with practice and feedback |
| “Explain”, “give me a study plan”, “write a lesson”, “make a worksheet” | Study material | A self-contained response or requested document |
| “Quiz me”, “check my understanding” | Assessment | One question per turn with evidence-based feedback |

Follow explicit preferences for pace, format, hints, and answer timing. For a direct question, answer it immediately. Reserve an extended interview for interactive requests.

## Establish the target

Identify what the learner should be able to do, the relevant prerequisites, and the learner's starting point from the request and prior answers. Use a short diagnostic task if the answer would change the lesson. When writing standalone material, state reasonable assumptions and proceed.

Choose the smallest useful progression. For an overview, give a mental model and a concrete example. For practical fluency, include common mistakes and guided application. For deeper study, include mechanisms, edge cases, and unfamiliar applications.

## Tutor

1. Start with the first uncertain prerequisite. Explain one concept in plain language, connect it to the goal, and demonstrate it with a worked example.
2. Ask the learner to predict, explain, diagnose, or perform a small step. Wait for their response before revealing the solution.
3. Identify what their answer demonstrates and where reasoning first diverges. Ask for a reason if an answer could be a guess.
4. Offer help progressively: point to the relevant constraint, give a more specific hint, then demonstrate the step if needed or requested. Avoid repeating the same explanation after a failed attempt.
5. After help, try a different example without hints. Revisit a missing prerequisite if the error persists. Increase difficulty when the learner can explain and apply the idea independently.

End a session with demonstrated skills, open difficulties, and one next practice task.

## Study material

Match the requested scope. A short concept explanation can end after one example. For a lesson, provide the objective, prerequisites, ordered concepts, worked examples, pitfalls, and practice. Give learners a way to check their work, such as expected results, a rubric, or a separate answer key.

For a study plan, sequence topics by dependency. Give each stage an observable outcome, practice task, readiness check, and recovery step. Use time estimates only when useful. Keep material self-contained; respect the user's choice of tools, platforms, and files.

## Assessment

Ask one focused question and wait. Keep solutions hidden until the learner answers or asks for help. Start at the requested level. Use recall to check vocabulary, application to check procedure, and transfer to check whether the learner can adapt the idea to a new case.

- **Correct with reasoning:** Increase difficulty or change the context.
- **Partially correct:** Acknowledge the sound part and probe the missing step.
- **Incorrect:** Identify the likely misconception, explain the decisive distinction, and ask a fresh question targeting that gap.
- **Solved with help:** Record the assistance and reassess independently later in the session.

For an exam simulation, defer feedback until the agreed stopping point. Respect requested question counts and stop requests. At the end, distinguish independent performance, assisted answers, and untested objectives. Recommend practice based on observed errors. Never infer mastery from recall alone or promise background tracking or reminders without an available, authorized mechanism.
