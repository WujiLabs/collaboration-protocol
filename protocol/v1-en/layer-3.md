# L3: Collaboration Vocabulary

*This layer defines the concepts collaboration is actually "talking about" — 6 first-class entries (Channel, Schema, Actor, Action, Task, Revision). Each entry is **strictly assembled from L2 substrates (Naming Grammar / Immutable Value / Reference / Resolution)**, referencing no concept from any higher layer (L4 verbs / L5 patterns).*

*Every clause in this layer is a **normative requirement** — any legitimate Protocol implementation's vocabulary must include these 6 entries. Concrete shapes (e.g., what fields an entry must have) are not normative; they will be recommended by an accompanying informative RFC formed in **future discussion** (content has not yet been discussed and finalized — must not be treated as a recommendation baseline).*

---

## Overview

| Entry | L2 substrate assembly | L1 trace |
|---|---|---|
| **L3.1 Channel** | host runtime providing all 4 L2 substrates | L1.3 (Collaboration with the World), L1.6 (host provides recording) |
| **L3.2 Schema** | an Immutable Value describing an Asset's shape; referenced through schema-related signatures of the Naming Grammar | L1.6 (shape descriptions of records make records understandable) |
| **L3.3 Actor** | identity material carried on a Reference; takes the resolver role in Resolution | L1.7 (autonomy), L1.8 (sovereignty) |
| **L3.4 Action** | simple form: opaque name; full form: a special Task (recursive) | L1.9 (Action is intent-as-verb) |
| **L3.5 Task** | `apply(Action, Input)` — a product of the Naming Grammar's `apply` signature | L1.1 (consensus via convergence), L1.9 (Task is the concretization of intent) |
| **L3.6 Revision** | individual = Immutable Value + fresh `create` name; stream = `revisions_of(Task)` Reference | L1.2 (no errors), L1.6 (records), L1.11 (physical constraints) |

L3 entries can **reference each other** internally (e.g., the full form of Action is a Task; Task uses Action; Revision relates to Task). This is intra-layer mutual reference; it does not violate the "upper layers assembled from lower layers" principle — as long as no L4-L5 concept is referenced.

---

## 3.1 Channel (collaboration host)

**Root role**: a Channel is the host runtime of collaboration — a runtime entity within which multiple parties interact.

### 3.1.1 Spec

A Channel must provide participants with **all 4 L2 substrates** (L2.1 Naming Grammar / L2.2 Immutable Value / L2.3 Reference / L2.4 Resolution), each satisfying its own contract.

**This is the entirety of Channel's normative requirement** — any other capability (session management, actor identity assignment, Schema validation, cross-channel routing, etc.) is **not required**. A concrete Channel implementation may choose what additional services to provide based on its positioning (single-process in-memory / single-machine multi-process / cluster / cross-network); these are each implementation's RFC concerns and are out of Protocol scope.

### 3.1.2 Channel-as-Actor (pseudo-fractal nesting)

A Channel **may choose** (optional, not required) to expose an Actor-compatible interface externally. When it does, it can be received as an Actor (L3.3) by another Channel — forming **vocabulary-layer nesting**:

```
parent Channel
  └── an Actor instance (backed by another Channel)
        └── that Channel internally has its own Actors / Tasks / Revisions
```

This is a **vocabulary-layer pattern**, **not** L2 substrate-layer nesting (the substrate layer is flat — the parent Channel's substrate and the sub-channel's substrate are two independent instances, decoupled through the Actor reference at the vocabulary layer).

The layers need not be self-similar — a sub-channel may choose a different substrate implementation strategy and a different schema set; the parent is unaware. This is what "pseudo-fractal" means.

### 3.1.3 Not specified

- The concrete implementation technology of substrates
- Whether to provide additional services
- Concrete protocol for cross-channel interop
- Trust model among Channels

---

## 3.2 Schema (type / shape / contract)

**Root role**: Schema describes the shape requirements of some Asset. It unifies three common but scattered concepts:

- "Type" (what a value can be)
- "Topic" (event classification in event-sourcing)
- "Contract" (interface description)

In the v1 framing, these are all the same thing — **Schema**, an Immutable Value used to describe shape.

### 3.2.1 Spec

A Schema is itself an **L2.2 Immutable Value** whose content describes an Asset's shape requirements (fields, structure, constraints, etc.).

The L2.1 Naming Grammar must support the following three schema-related compositional signatures:

| Signature | Form | Use |
|---|---|---|
| `define_schema` | `define_schema(schema_def: Immutable Value) → Reference` | give a concrete schema a stable referenceable handle |
| `schema_of` | `schema_of(entry_name: Immutable Value) → Reference` | track the schema **evolution** (binding history) of a particular entry kind |
| `schema_of_channel` | `schema_of_channel() → Reference` | description of the current Channel's own format (entry point for cross-channel interop) |

Each `schema_of(*)` Reference's binding history is the schema-evolution history of that entry kind — every schema upgrade is one binding-intent submission to this Reference (going through L2.4 Resolution).

### 3.2.2 Self-description

Built-in entries (Channel / Schema itself / Actor / Action / Task / Revision) all have a corresponding `schema_of("EntryName")` Reference; the Channel must support creating and accessing these references.

The whole vocabulary forms a **self-referential schema web** — for example, the current binding of `schema_of("Action")` references `schema_of("Schema")`, `schema_of("Actor")`, etc.; `schema_of("Task")` references `schema_of("Action")`, etc. This is the basis of protocol reflection / introspection.

### 3.2.3 Validation is always optional

Schema is **descriptive, not prescriptive** — a Channel **is not required** to enforce schema validation. Schema exists to:

- aid understanding (a reader who sees the schema knows the entry's expected shape)
- aid Channel implementers (start from the RFC-recommended minimum schema, extend as needed)
- aid cross-channel negotiation (compare schemas, build a translation layer)

**Not** to reject collaboration — an Asset whose byte content does not conform to the schema may still exist and be referenced. A concrete Channel may choose to enforce / partially enforce / not enforce; this is an implementation-layer trade-off.

### 3.2.4 Not specified

- The concrete syntax of schema content (JSON Schema / IPLD Schema / TypeScript / protobuf / etc. are all legitimate)
- The compatibility rules of schema evolution (backward / forward / breaking, etc., are Channel implementation choices)
- The minimum schema content of built-in entries (to be formed via future discussion as an informative RFC — not yet finalized; must not be used as a recommendation baseline)
- The concrete implementation of validation

### 3.2.5 Relation to cross-channel

`schema_of_channel()` Reference lets channels read each other's format descriptions, on top of which schema-aware translation / interop layers can be built. The Protocol provides the mechanism, not the translation engine — the latter is an application-layer concern.

---

## 3.3 Actor (sovereign identity)

**Root role**: an Actor is the originator and receiver of intents in collaboration — a sovereign collaboration participant.

### 3.3.1 Spec

An Actor on a Channel is carried by an **L2.3 Reference** — the Reference's binding is the actor's identity material (the concrete form is decided by the Channel: a string namespace / a public key / a DID / etc.).

In L2.4 Resolution, the Actor takes the **resolver role** — for the References it owns, the Actor is the final decider of binding intents. Which References "belong to" which Actor is a vocabulary-layer ownership convention; it is not enforced at the substrate layer.

### 3.3.2 Backing polymorphism

An Actor's backing (i.e., "who actually makes this actor's decisions") is **unrestricted in kind**:

- a human (through some client tool)
- a process (e.g., a worker actor)
- another Channel (via §3.1.2 Channel-as-Actor pseudo-fractal — a sub-channel is an actor to the parent channel)
- any entity capable of fulfilling the responsibility of "receive binding intent / decide outcome"

A Channel **does not distinguish** the backing kind of an Actor — as long as it can fulfill the resolver responsibility.

### 3.3.3 Sovereignty properties

- An Actor owns its inner domain (private References / unexposed binding intents / etc.)
- A binding intent emitted outward must be attributable to some Actor (the Channel can identify the source of a projection)
- Another Actor's binding proposal on a Reference owned by this Actor must go through this Actor's resolution — this is the direct vocabulary-level realization of L1.8 sovereignty + L1.9 non-coercive intent

### 3.3.4 Not specified

- The concrete form of identity material (string / key / DID / etc.)
- Trust relationships among Actors
- Cross-channel actor-identity equivalence (whether the same actor on different channels is "the same" is decided by the application)

---

## 3.4 Action (operation intent)

**Root role**: an Action is the imperative-mood description of "what to do" in collaboration — the concretization of intent as a verb (the vocabulary-level realization of L1.9 Intent Projection).

### 3.4.1 Spec: two forms

**Simple form**: an opaque name (e.g., the strings `"call_llm"`, `"render_view"`, `"fs.read"`). Suitable when the Action itself has no metadata that needs to evolve.

**Full form**: a **special Task** (L3.5) — its Action field points to some "define-action" meta-action; its Input field carries this Action's definition content (implementation reference, input/output schema references, etc.). This Task's Revisions stream carries the evolution history of this Action.

The full form is L3 vocabulary's **internal self-reference / fractal**: Action's full form is expressed via Task; Task in turn is formed using Action. This is intra-layer mutual reference, not cross-layer forward reference.

The two forms are **interchangeable** at the Action field of a Task definition — a Task does not distinguish whether its own Action field is an opaque name or a full-form Task.

### 3.4.2 Action must be an imperative verb

An Action is an **imperative-mood** verb or verb phrase, describing "what to do" (e.g., `call_llm`, `compute_graph`, `render_html`).

**Do not** use past-tense descriptive labels as Actions (e.g., `llm_called`, `request_received`) — those are statements about events that have already happened, belonging to event description rather than intent.

### 3.4.3 Action is not Schema, Schema is not Action

The two are **orthogonal and not interchangeable**:

- **Action** is a Task's verb ("what operation to perform"), the naming dimension of a Task
- **Schema** is an Asset's type/shape ("what its content looks like"), the naming dimension of a Reference

Previously (e.g., in event-sourcing systems), "topic" was often used as Action — confusing these two dimensions. In the v1 framing, "topic" is an alias of Schema (Schema describes "what events on this stream should look like"); Action is still used only as a Task's verb.

### 3.4.4 Not specified

- Naming-namespace conventions for Action names (e.g., the semantics of the `core:` prefix)
- The concrete shape of the full-form "define-action" meta-action (recommendations in the RFC)
- Whether an Action must carry input/output Schemas (recommended by the RFC, not required)

---

## 3.5 Task (intent binding)

**Root role**: a Task is a **node** on the collaboration graph — an intent binding jointly established by "what to do (Action)" and "what to do it on (Input)".

### 3.5.1 Spec

A Task's Reference is formed: **`apply(Action, Input)`** — directly a product of the L2.1 Naming Grammar's `apply` signature.

By L2.1 referential transparency, **same (Action, Input) → same Task Reference**. This is the core identity convergence at the v1 vocabulary layer — independent of any central authority; when different Actors independently produce the same (Action, Input), they necessarily converge on the same Task node.

### 3.5.2 Allowed forms of Input

A Task's Input may be:

- **L2.2 Immutable Value** (content directly hashed, statically determined): the Task is "static" — the input is fully fixed at execution
- **L2.3 pure compositional Reference** (the Reference's name comes from an L2.1 compositional signature, not fresh): Task identity is stable, but at execution the input is the Reference's current binding — this is the fully reactive Task pattern

**Fresh References as Input are forbidden** — a fresh name is non-deterministic; it would make the Task identity depend on a nonce and break dedup.

Which Input form a concrete Channel chooses, and whether to restrict to only one, is a Channel implementation choice (e.g., a Channel may choose only Immutable Value Input to avoid fan-out).

### 3.5.3 Task ownership is a convention

A Task is **not inherently owned by any particular Actor**. An Actor may declare "ownership" over a Task (e.g., "I am the resolver for this Task's Revisions"), but ownership is a vocabulary-layer convention, not enforced at the substrate layer — other Actors may still submit binding intents to this Task's Revision Reference (going through the owner's resolution).

### 3.5.4 A Task itself is invariant

A Task's (Action, Input) content description **does not change** — it is part of the Task's identity. A Task's "evolution" is reflected through Revisions (L3.6), not by modifying the Task itself.

### 3.5.5 Not specified

- Namespace conventions for the Action field
- Byte format of the Input
- Concrete negotiation of ownership
- Whether multiple ownership claims for the same Task may coexist concurrently

---

## 3.6 Revision (state / result snapshot)

**Root role**: a Revision is the **output snapshot** produced by a Task at a specific moment.

### 3.6.1 Two related concepts

Revision involves two **related but distinct** concepts:

**Individual Revision** (a single Revision instance):
- an **L2.2 Immutable Value** — its content is the output (the output payload or an exception description, plus metadata such as parent reference and actor reference)
- its identity is a **fresh Reference name** (from L2.1 `create` signature; each new production → new name)

**Revision stream pointer** (the collection of all Revisions for a Task):
- an **L2.3 compositional Reference** formed via `revisions_of(Task)` (L2.1) — its name is determined by the Task and is stably predictable
- its binding history is the resolution outcomes accumulated by this Task (i.e., all Revisions ever proposed to join this stream, including accepted and rejected)

Reading a Task's Revisions means reading the binding history of the `revisions_of(Task)` Reference.

### 3.6.2 A Revision joining a stream goes through Resolution

A new Revision **joining a Task's stream** is a binding intent on the `revisions_of(Task)` Reference (L2.4 Resolution):

- the proposer submits the intent (a new Individual Revision wishing to join the stream)
- the resolver (typically the Task owner; not enforced by the substrate, a vocabulary convention) decides the outcome (accept / reject)
- the outcome enters the binding history — accepted Revisions enter the "current" lineage; rejected Revisions are also recorded as alternatives, never silently dropped (L1.10)

### 3.6.3 Output / Exception sub-states are absolutely equal

A Revision's content sub-state has two kinds:

- **Output**: the intended state — an evolution result consistent with intent
- **Exception**: the exceptional state — an objective deviation arising from physical constraints, environmental obstruction, or intentional abandonment (L1.11 Validity of Physical Constraints)

**The two are absolutely equal in the graph** — an Exception is not a "failed version" of an Output. An Exception may be referenced as a parent, may trigger subsequent Revisions, may participate in cross-channel collaboration; it is the concrete realization of L1.2 (No Errors) at the Revision sub-state layer.

### 3.6.4 Two views: causal DAG vs. stream order

A Task's Revisions simultaneously have two ordering structures:

- **Causal DAG**: formed through the parent reference inside each Individual Revision's content. This is the causal structure — which prior Revisions a given Revision is based on
- **Resolution acceptance order**: formed through the binding-history order of `revisions_of(Task)`. This is the temporal structure — the order in which Revisions were accepted into the stream

The two **need not coincide** — for example, a proposer submits Revision r2 (parent=r1) and Revision r3 (parent=r1) in succession, both accepted by the resolver; in stream order they are r2 → r3, but in the DAG r2 and r3 are siblings (both forking from r1).

A subscriber chooses the view as needed: for causality, read the parent chain; for time, read in stream order.

### 3.6.5 Parent reference is optional

Whether an Individual Revision's content includes a parent reference is **optional** — simple scenarios (e.g., a sequence of fully independent outputs) may have no parent; complex scenarios (workflow / fork / branch / merge) usually do.

The presence or absence of a parent field is not specified — it is a Channel implementation / application choice. The RFC recommends supporting the parent reference because it enables many useful patterns.

### 3.6.6 Not specified

- The concrete byte format of Revision content
- The internal structure of Output / Exception sub-states (the RFC has minimum recommendations)
- The concrete representation of parent reference
- Whether the stream allows optimizations like "snapshot" / "compaction" (Channel implementation choice)

---

## L1 traceability summary

Each L3 entry traces to at least one L1 axiom:

| L3 Entry | L1 axioms |
|---|---|
| 3.1 Channel | L1.3 (Collaboration with the World), L1.6 (recording) |
| 3.2 Schema | L1.6 (shape description of records) |
| 3.3 Actor | L1.7 (autonomy), L1.8 (sovereignty) |
| 3.4 Action | L1.9 (Action is intent-as-verb) |
| 3.5 Task | L1.1 (consensus via convergence), L1.9 (Task is the concretization of intent) |
| 3.6 Revision | L1.2 (No Errors), L1.6 (records), L1.11 (physical constraints) |

Every L1 axiom (including those not listed above — L1.4 Equality of Change and Projection, L1.5 No Finality, L1.10 Explicit Discarding) already has an instantiation at the L2 substrate — for example, L1.4 in L2.3 Reference's ability to both evolve and be read; L1.5 in L2.3's binding history's perpetual append-ability; L1.10 in L2.4 Resolution's requirement to record rejected outcomes. L3 vocabulary is built atop L2 and naturally inherits these traces; L3 entries do not need to retrace those axioms themselves.

---

## Boundary with lower / upper layers

**With lower layers (L1, L2)**: each entry must be definable by strict assembly from L2 substrates (Naming Grammar / Immutable Value / Reference / Resolution), and further traceable to L1. L3 introduces no new mechanism; it only uses L2-provided mechanisms to define vocabulary.

**With upper layers (L4, L5)**: L3 **does not reference** L4 verbs (Project / Subscribe / Mount / Propose, etc.) or L5 patterns (Materialized View / Event Log Task / Reactive, etc.). L3 entries describe "what things are", not "how to operate on them" — the latter is L4's concern.

**With implementations**: L3 does not specify concrete byte format / wire protocol / minimum field set / validation policy / etc.; these are each implementation's RFC concerns. The Protocol's accompanying informative recommendation **will be formed in subsequent discussion** (content has not yet been discussed and finalized).
