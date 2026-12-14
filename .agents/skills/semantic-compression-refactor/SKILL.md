---
name: semantic-compression-refactor
description: Refactor existing code using Casey Muratori-style semantic compression. Use when repeated or substantially similar concrete code should be compressed bottom-up into smaller reusable operations without introducing speculative abstractions. Require at least two real instances before extracting reusable code. Do not use for general planning, requirements summarization, greenfield architecture, or non-code prose.
---

# Semantic Compression Refactor

Find repeated behavior in working code and express it once when this reduces the effort to understand, debug, and maintain the program. Use this workflow for reviews, proposals, or implementation of an existing-code refactor.

Require at least two real uses of the same operation before extracting reusable code. With only one use, keep the implementation concrete. A private helper can still clarify a coherent step. Stop if the evidence only supports superficial similarity, or if sharing would hide important behavior.

Consult the [method reference](references/casey-semantic-compression.md) for the original rationale and examples of shared working state or incremental extraction.

## Workflow

### 1. Establish the behavioral baseline

Inspect the relevant implementation, callers, tests, build configuration, and repository conventions. Identify:

- what each concrete case does;
- inputs, outputs, side effects, and state changes;
- ordering and lifetime requirements;
- edge cases and error behavior;
- required performance and quality characteristics;
- available tests or observable behavior that can detect regressions.

Run focused baseline checks when safe and practical. Do not begin by designing a hierarchy, framework, generic interface, or reusable API.

### 2. Find real repetition

Locate at least two real instances that appear compressible. Compare them directly and distinguish:

- repeated semantics from merely similar syntax;
- shared behavior from case-specific decisions;
- recurring state from incidental local variables;
- essential ordering from accidental statement order.

Do not extract code solely because two blocks look alike.

### 3. State the semantic payload

Before editing, describe the common operation in plain language. For each instance, account for:

- common inputs and outputs;
- common state;
- common sequencing;
- differences that must remain visible at the call site;
- invariants that the refactor must preserve.

If the common operation cannot be described without a collection of unrelated options, the cases may not represent one reusable semantic unit.

### 4. Introduce the smallest useful representation

Choose the least structure that expresses the proven common operation. Typical transformations include:

- replacing repeated statements with a narrowly named function;
- gathering recurring, interacting variables into a small structure that acts as shared working state;
- adding focused operations around that shared state;
- centralizing repeated setup, transition, or completion work;
- replacing synchronized manual bookkeeping with state derived from the operations actually performed.

Do not add hypothetical extension points, speculative parameters, or inheritance layers.

### 5. Replace instances incrementally

Convert one concrete instance at a time. After each conversion:

- compile or run the narrow relevant checks;
- confirm observable behavior remains unchanged;
- confirm unique behavior remains straightforward and near its use;
- compare the new call site with the semantic operation it represents.

Prefer small, reversible edits over a simultaneous rewrite of every candidate.

### 6. Evaluate later uses

When another potential consumer appears:

- reuse the compressed operation unchanged if it fits;
- modify it if the change improves all real consumers;
- add a layer above or below it when consumers need different levels of control;
- keep the new case separate when sharing would distort either use.

Do not force every similar-looking operation through the same abstraction.

## Output Modes

### Refactoring review

Identify candidates without editing. For every candidate, provide:

```text
Semantic Compression Candidate
- Shared semantic operation:
- Concrete instance 1:
- Concrete instance 2:
- Behavior genuinely shared:
- Behavior that must remain local:
- Smallest proposed extraction:
- Validation:
```

Do not recommend an extraction unless at least two concrete instances can be cited.

### Refactoring proposal

Describe the smallest bottom-up transformation, affected files, incremental sequence, and validation. Leave the code unchanged.

### Refactoring implementation

Apply the transformation incrementally. Run the available checks and report results, including unverified behavior or performance. Follow project rules for any proposed changes to tests.

## Final review

Compare the original and revised call sites. Verify that the shared operation has a clear domain name, that ownership and sequencing remain visible, and that the unique behavior of each case is easy to inspect. If the result needs unrelated flags, callbacks, or layers to handle differences, narrow the extraction or leave the cases separate.
