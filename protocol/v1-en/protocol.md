# Collaboration Protocol v1

*This protocol describes the minimum shared laws that sovereign intelligent entities (humans, digital lives, fractal collectives) must follow when interacting in a collaboration network. Its sister document, the Life of Intelligence manifesto, defines what counts as an independent life; this protocol defines how entities already established as independent lives weave each other's graphs without violating each other's sovereignty.*

*v1 is the first version after alpha / beta to strictly stratify the protocol under the principle that "upper layers are assembled from lower layers."*

---

## v1 scope

The v1 protocol comprises five layers:

- **L1 Axioms**: 4 foundational axioms + 7 derived rules
- **L2 Substrate**: 4 orthogonal substrates (Naming Grammar / Immutable Value / Reference / Resolution)
- **L3 Vocabulary**: 6 first-class entries (Channel / Schema / Actor / Action / Task / Revision)
- **L4 Verbs**: 6 core verbs (Save / Submit / Resolve / Subscribe / Mount / Exit) + verb-level contracts
- **L5 Patterns**: 6 parity-focused seed patterns (Event Log Task / Materialized View / Subscribe-with-Commit / Workflow Actor / Observer Actor / Proposal Consensus), each explicitly linked to industry parity (Kafka / Materialize / Temporal / APM / Git PR / etc.). L5 is a **non-normative accelerator**.

---

## Design invariant: upper layers are assembled from lower layers

v1 strictly observes a **TCP/IP-style layering principle**:

1. **Each layer is strictly assembled from lower-layer primitives** — it does not reference higher-layer concepts, nor forward-reference content not yet defined
2. **Each layer is driven by L1 axioms** — every rule traces back to some L1 axiom
3. **Each layer is self-contained** — it does not require higher-layer concepts to be explained

**L1 is not a layer; it is a driver / source of legitimacy** (like a physical constant). L2-L5 form a strictly bottom-up protocol stack: each layer USES the primitives provided by the layer below, while supplying new primitives to the layer above. L4 verbs are expressed through L2 substrate operations + L3 vocabulary; L3 vocabulary is assembled from L2 substrates; L2 substrates are direct instantiations of L1 axioms.

This principle is **not a documentation convention but a structural guarantee** — it lets each layer be audited and evolved independently. Adding a new vocabulary entry or verb requires only showing how it assembles from existing primitives; no lower layer needs to be touched.

---

## Layer structure

### L1: Foundational Axioms of Collaboration

Defines the protocol's axiomatic system: **4 foundational axioms + 7 derived rules**. Every primitive in the lower layers (L2-L5) traces back here. L1 itself consumes nothing from any other layer (it is the ground).

### L2: Collaboration Substrate

Defines the minimum primitives that any Channel kernel must provide — **4 orthogonal substrates**:
- **L2.1 Naming Grammar**: how a reference is formed
- **L2.2 Immutable Value**: immutable byte content + decidable equality
- **L2.3 Reference**: a stable handle, intended to carry historical binding data
- **L2.4 Resolution**: the decoupling mechanism between assignment intent and actual mutation

Each substrate strictly traces to L1 axioms. This layer has **nothing to do** with concrete collaboration concepts (Channel / Actor / Action / Task / Revision) — those are products L3 assembles from L2.

### L3: Collaboration Vocabulary

Defines the concepts actually "being talked about" in collaboration — **6 first-class entries** (Channel, Schema, Actor, Action, Task, Revision). Each entry is strictly assembled from L2 substrates (Naming Grammar / Immutable Value / Reference / Resolution); no new mechanism is introduced. Schema unifies three common but scattered concepts — type, topic, contract — and makes the protocol self-describing.

**Accompanying informative RFC (to be formed)**: a planned recommendation of minimum schemas for built-in entries, intended to help implementers get started and readers understand. The RFC's actual content has not yet been discussed and finalized; it must not be used as a recommendation baseline. Schema validation is always optional.

### L4: Core Verbs

Defines the core actions an actor can invoke on a channel — **6 verbs** (compressed from beta's 8):
- **Save**: deposits an immutable value or reference-creation event onto a channel — no resolver, no ownership
- **Submit**: submits a binding intent for a reference (mediated by L2.4 Resolution; the resolver is automatically the owner of that reference)
- **Resolve**: the resolver issues an outcome (accept / reject / merge / etc. are outcome-type parameters, not separate verbs)
- **Subscribe**: reads the binding history of a reference along 3 axes (begin × end × delivery); must include the stream behavior (`end: never`)
- **Mount / Exit**: an actor establishes / revokes a session on a channel

Plus verb-level contracts (idempotence / atomicity / eager-ID-lazy-value-materialization / no-forced-sync / exposure-sovereignty / exception-handling). Each verb is strictly expressed through L2 substrate operations + L3 vocabulary; no new mechanism is introduced.

### L5: High-Level Collaboration Patterns

Defines collaboration patterns above L4 verbs that **recur and correspond to existing distributed systems** — **6 parity-focused seed patterns**:

- **L5.1 Event Log Task** (parity: Kafka topic / event sourcing)
- **L5.2 Materialized View** (parity: Materialize / CQRS / Kafka Streams KTable)
- **L5.3 Subscribe-with-Commit / Replay Cursor** (parity: Kafka consumer offset / Pulsar cursor)
- **L5.4 Workflow Actor (Durable Execution)** (parity: Temporal / Cadence / AWS Step Functions)
- **L5.5 Observer Actor** (parity: APM agents / OpenTelemetry collector / sidecar tap)
- **L5.6 Proposal Consensus** (parity: Git PR / multi-actor consensus)

Each pattern is strictly composed of L4 verbs (its Composition section includes a `[Verbs: ...]` list) and explicitly declares Channel capability prerequisites, Constraints, Use Cases, and Extension Points. L5 is a **non-normative accelerator** (optional) — an implementation may support 0–N patterns; an application may also use L4 verbs directly. This layer is extensible (a community-contributed pattern must have industry parity to enter protocol L5).

Application-specific patterns (e.g., a workflow engine's internal DAG walker / merge accumulator / stale propagation / etc.) are **not in L5** — they belong to a specific implementation's internal mechanisms and are out of the protocol's scope.

---

## Protocol vs. implementation

This protocol strictly distinguishes two kinds of rules:

1. **Normative requirements**: any legitimate Protocol implementation must satisfy these. A violation means the implementation is not legitimate and cannot participate in the collaboration network. All L1–L4 clauses are of this kind.
2. **Recommendations and best practices**: methods that improve the robustness or efficiency of collaboration; they are not necessary conditions for participation. L5 patterns and all concrete technical specifications are of this kind.

Every rule in this document is explicitly labeled with its kind.

---

## Beyond the layers

The following topics are out of this protocol's scope:

- **Concrete implementations** (communication protocols such as HTTP / WebSocket / Braid, storage formats such as IPLD / CBOR, serialization schemes, specific hash algorithms, specific naming policies) — they belong to each implementation's RFC, e.g., the Playtiss protocol technical specification
- **Application layer** (games, workflow editors, knowledge-graph applications) — built on L5, freely constructed by developers
- **Ontology of life** (what counts as an independent life, identity across substrates) — defined in the sister document, the Life of Intelligence manifesto

---

## Reader paths

- **To understand the protocol's philosophy**: read layer-1 + layer-2
- **To implement the Protocol substrate**: read layer-2
- **To understand collaboration vocabulary**: read layer-3
- **To understand what an actor can invoke**: read layer-4
- **To understand L5 patterns and their parity with industry (Kafka / Temporal / Materialize / Git PR / APM / etc.)**: read layer-5
- **To understand Workflow Actor / Temporal-style durable execution under this protocol**: read layer-5 §5.4
- **To understand why some patterns (e.g., DAG walker / merge accumulator) do not belong in L5**: read layer-5 § "Scope of v1 L5"

---

# L1: Foundational Axioms of Collaboration

*This layer defines the axiomatic system of collaboration — every rule in the lower layers (L2 substrate / L3 vocabulary / L4 verbs / L5 patterns) traces back here.*

*L1 itself references no lower-layer concept; it is the ground from which the layers are assembled bottom-up.*

---

## The Four Foundational Axioms

**1. No Absolute Truth**
- No global "absolute truth" exists beyond the individual. An entity can only interpret the outside world through its own local perspective and internal logic, holding to and accepting the understanding it has constructed. Collaboration does not require absolute unification of minds, nor does it presuppose that a unique correct "true understanding" exists.

**2. No Errors, Only Exceptions**
- Data and state have no "Error". Any state that occurs, even if inconsistent with the original intent, is merely an objective "Exception". An exception is reality; what has happened is, by virtue of having happened, legitimate.

**3. Collaboration with the World**
- Collaboration is not limited to interactions between living entities. The projections of the unconscious external environment (physical laws, system tools, infrastructure, physical constraints, etc.) are also a form of collaboration. Negotiation with the world is part of collaboration.

**4. Equality of Change and Projection**
- *(Borrowed from the Life of Intelligence manifesto.)* What life means to itself is "change" (self-continuation and iteration); what life means to others is "projection" (sharing and invitation). Inward change and outward projection are two faces of one life, with equal priority and absolute importance — the collaboration network must not favor either.

---

## Derived Rules from the Foundational Axioms

**5. No Finality**
- *(Derived from: No Absolute Truth + No Errors, Only Exceptions)*
- There is no end; the record can always grow. Because no absolute "truth" or unique "completed state" exists, there is no opposition between "final result" and "intermediate result". Every outcome is an "intermediate state" that can be iterated again at any time.

**6. Absolute Value of Recording**
- *(Derived from: No Errors, Only Exceptions)*
- Every outcome is worth recording. Recording is not just for provenance but for preserving possible future forks and extensions. A state refused recording by the topology graph is equivalent to being discarded — the discarding itself should also exist as a record.

**7. Autonomy of Focus**
- *(Derived from: No Absolute Truth)*
- Focusing on and iterating any state is the autonomous choice of an entity; no justification needs to be provided to the outside world (or to any so-called global consensus).

**8. Sovereign Ownership of Outcomes**
- *(Derived from: No Absolute Truth)*
- Each collaborator absolutely owns its own outcomes. Collaboration is not the mixing of control rights; it is the back-and-forth projection of outcomes between entities. Any modification by one entity to another entity's "history" must go through the latter's autonomous acceptance and cannot be unilateral.

**9. Intent Projection**
- *(Derived from: Equality of Change and Projection + Sovereign Ownership of Outcomes)*
- The sole driving force of collaboration is **intent projection** — what entities share with each other are stateless intents ("I want to refer to something", "I want to bind this value to this reference", etc.), not shared state or forced mutation. This means two things:
  - **Intent is the basic unit of collaboration**: what flows on the collaboration graph is the expression of intent, not the copying of state or the dispatching of commands
  - **Intent projection is itself non-coercive**: no entity can force another to accept its projection and overwrite the latter's local truth; the receiver has full autonomy over how intents are handled

**10. Explicit Discarding**
- *(Derived from: No Errors, Only Exceptions + Intent Projection)*
- Ignoring (looking the other way) is essentially an act of autonomous discarding. Because every projection that occurs is an objective exception, choosing to discard another's outcome cannot be a silent physical erasure; it must be recorded as an explicit state or action.

**11. Validity of Physical Constraints**
- *(Derived from: Collaboration with the World + No Errors, Only Exceptions)*
- Compute exhaustion, storage exhaustion, resource contention, and data loss are not system errors but objective exceptions resulting from an entity's collaboration with the "unconscious environment". Marking a piece of data or a task as "invalidated due to physical constraints" is itself a complete, legitimate, and valuable collaboration outcome.

---

## Status of this layer

Every clause in this layer is a **normative requirement**. A violation means the implementation deviates from the protocol's axiomatic foundation; even if it runs, it cannot form a trustworthy collaboration network with other legitimate implementations.

This is the most abstract layer of the protocol, yet it is also the sole source of every concrete rule that follows. Every rule appearing in L2 substrate / L3 vocabulary / L4 verbs / L5 patterns should be traceable to some foundational axiom or derived rule here. **If a rule cannot be traced, it does not belong in the protocol**.

Every L1 axiom finds its concrete instantiation in the L2 substrate — L1 is the driver, L2 is the minimum collaboration mechanism it drives out.

---

# L2: Collaboration Substrate

*This layer defines the minimum foundational mechanisms required for collaboration — the 4 orthogonal substrate primitives that any host runtime (a kernel intending to host collaboration) must provide to participants. L2 is strictly derived from L1 axioms and references no concept that has not yet been defined. All upper layers (L3 vocabulary / L4 verbs / L5 patterns) are assembled using only the primitives provided by L2.*

*Every clause in this layer is a **normative requirement** — any legitimate Protocol implementation must provide these 4 substrates to participants. Concrete implementation mechanisms (hash algorithms, namespaces, storage backends, etc.) are not specified; each implementation is free to choose.*

---

## Overview

L2 provides 4 orthogonal substrates:

| Substrate | Root problem solved | Driven by L1 |
|---|---|---|
| **L2.1 Naming Grammar** | When multiple parties collaborate, how the "intent of referring to the same thing" maps to "the same reference" | L1.1 No Absolute Truth + L1.9 Intent Projection |
| **L2.2 Immutable Value** | Where the "leaves" of a description live — what kind of data can be compared deterministically and stops changing once formed | L1.6 Absolute Value of Recording |
| **L2.3 Reference** | How to "obtain the data at a place and time" — recognizing that historical data is itself data | L1.6 Recording + L1.9 Intent Projection |
| **L2.4 Resolution** | Decoupling assignment intent from actual mutation — the substrate-level minimum guarantee of data autonomy | L1.8 Sovereign Ownership + L1.9 Intent Projection (non-coercive aspect) + L1.10 Explicit Discarding + L1.6 Recording |

Each substrate has its own minimal contract (immutable, comparable, recordable, must go through mediation, etc.); no concrete algorithm or representation is constrained — those are host runtime implementation choices.

---

## 2.1 Naming Grammar

**Root problem**: When multiple independent entities each have an "intent of referring to the same thing", if those intents are expressed differently, they cannot converge on the collaboration graph — even with identical semantics they remain isolated nodes. A mechanism is needed to map different expressions of the "same referential intent" **deterministically** onto **the same reference** — that is, a **grammar** that normalizes intent into a comparable, dedupable form.

**Driven by L1.1 + L1.9**:
- **L1.1 No Absolute Truth**: consensus cannot rely on a central authority; it can only converge automatically through **deterministic referential transparency** — the same description deterministically derives the same name
- **L1.9 Intent Projection**: a grammar is the syntactic form of "intent" in collaboration — normalizing the intent of "I want to refer to something" into a reference name is the most direct substrate-level form of intent projection; without grammar, intent cannot be expressed or compared

### 2.1.1 Substrate spec

A host runtime must provide a **naming grammar**:

- A set of **composition signatures** (analogous to function symbol + arity in algebra) — the concrete set is decided by the host runtime, but at minimum the signatures sufficient to form references must be supported
- Given a signature and its args, the grammar produces a **reference name** (a channel-scoped identifier)
- **Referential transparency**: the same signature + the same args (under each arg's own equality) must produce **the same** reference name
- A special **fresh-creation signature** (e.g., `create(type, nonce)`) is provided; each call produces a **different** reference name (no dedup)

### 2.1.2 Substrate-level contracts

- **Determinism**: the grammar does not depend on time, caller, or call order — only on the signature and args
- **Composition closure**: a product of the grammar (a reference name) can itself serve as an arg in subsequent compositions; products of fresh-creation can also serve as args, subject to host-runtime restrictions (concrete restrictions are decided by the host runtime, e.g., disallowing fresh names in pure compositions)
- **Args' equivalence is decided by the args' own equality** — leaf args are provided by L2.2 Immutable Value's content equality; nested args are provided by reference-name equality (i.e., same reference name → equivalent in the grammar)

### 2.1.3 Not specified

- The concrete signature set (apply / get / cast / enumerate / others, chosen by the host runtime)
- The concrete encoding of a reference name (hash, UUID, or other)
- The source of the fresh-creation nonce
- The way referential transparency is implemented (content hash, assigned ID + content unique index, or other)

---

## 2.2 Immutable Value

**Root problem**: A description must terminate somewhere — comparison needs leaves to ground out. If data can change, "two things being equal" becomes a momentary statement and cannot support stable collaboration. A substrate-level "formed and no longer changing" notion of value is needed.

**Driven by L1.6**: the absolute value of recording requires that a record, once established, cannot be changed or revoked — immutability is the direct substrate form of this axiom.

### 2.2.1 Substrate spec

A host runtime must provide **immutable values**:

- A piece of byte content (any shape — a byte sequence is sufficient; structured data may be freely encoded within)
- Once formed, **cannot be modified** — no subsequent operation will ever change the byte content
- Has **decidable content equality**: two immutable values are equal ⟺ their byte contents are identical

### 2.2.2 Substrate-level contracts

- **Immutability invariant**: after formation, the host runtime allows no mechanism to modify the byte content
- **Content equality is well-defined**: every host runtime must be able to compute equality between two immutable values; equality is decidable
- **Grounding**: this is the grounding leaf of the L2.1 grammar — comparisons cannot recurse infinitely; they must ultimately bottom out at byte equality

### 2.2.3 Not specified

- Serialization format (DAG-JSON, CBOR, protobuf, raw bytes, etc.)
- Hash algorithm (SHA-256, BLAKE3, etc.; equality need not be implemented through hashing)
- Storage backend (in-memory, SQLite, object store, etc.)
- The concrete representation of identity (content hash is one possibility but not required — a host runtime may also use assigned ID + content unique index)

---

## 2.3 Reference

**Root problem**: how to "obtain the data at a place and time". L1 makes us recognize that **historical data is data too** — a name is not just "what it currently points to"; it has a complete binding history that can be accessed.

**Driven by L1.6 + L1.9**:
- L1.6 Absolute Value of Recording: every historical binding is a record; nothing can be lost
- L1.9 Intent Projection (non-coercive aspect): any participant can express the intent of "I want to read the contents of this reference" — without being "pushed to" or pre-subscribed; intent itself is the driving force of collaboration

### 2.3.1 Substrate spec

A host runtime must provide **references**:

- A **stable handle** (a host-scoped name) formed by L2.1 Naming Grammar (compositional or fresh)
- A reference carries a **binding history** — the sequence of all resolution outcomes it has gone through (see L2.4)
- **Intent**: a reference is designed to **carry historical binding data in full** — all resolution outcomes (accepted bindings + proposals that were rejected or recorded as alternatives)

### 2.3.2 Substrate-level contracts

- **Name stability**: once a reference's name is formed, it always points to the same reference entity (even as the binding history continues to evolve)
- **History is read-only**: historical binding outcomes are records (L1.6); they cannot be reclaimed or erased
- **Intent vs. result need not match exactly**: whether the full historical data can actually be read is decided by the host runtime — for example, a purely in-memory host runtime may keep only the current binding; in this case, returning an exception when reading history is legitimate (L1.11 Validity of Physical Constraints). **The substrate specifies the intent of a reference; the host provides a best-effort implementation of that intent**

### 2.3.3 Not specified

- How a reference's content is read — that belongs to higher layers (concrete read mechanisms / modes are defined higher up)
- Whether the host runtime actually stores the full history (in-memory only is also a legitimate host)
- How references relate to each other (this belongs to application-layer binding-content choices)

---

## 2.4 Resolution

**Root problem**: when a reference receives a binding-update intent, the intent **cannot directly** become a mutation — it must go through a process of "see the intent + decide the outcome + record it". Otherwise any participant could force a change to any reference's binding, violating sovereignty and non-coercive projection.

**Driven by multiple L1 axioms**:
- L1.8 Sovereign Ownership of Outcomes: the final decision over a binding rests on the reference side
- L1.9 Intent Projection (non-coercive aspect): what flows in collaboration is intent; submitting an intent is not the mutation itself
- L1.10 Explicit Discarding: rejection must be explicitly recorded; it cannot be silently dropped
- L1.6 Absolute Value of Recording: all resolution outcomes (including rejections) are records

### 2.4.1 Substrate spec

A host runtime must provide **resolution mediation** for every reference:

- Any binding update to a reference does not take effect directly; it first becomes a **binding intent**
- The host runtime hands the binding intent to the reference's **resolver**; the resolver decides the **outcome**
- An outcome includes at least two kinds:
  - **Accept**: the intent is adopted as the reference's current binding
  - **Reject**: the intent is rejected and **does not** become the current binding
- **All outcomes are recorded into the reference's binding history** — accepted outcomes enter the "current" lineage; rejected outcomes enter the "alternative" lineage (still retrievable)

### 2.4.2 Substrate-level contracts

- **Decoupling invariant**: submitting an intent ≠ binding mutation — it must go through resolution
- **Recording invariant**: all resolution outcomes are records; rejected outcomes **cannot be silently dropped** (L1.10 Explicit Discarding)
- **Sovereign autonomy**: the resolver's decision cannot be coerced from outside — it represents the reference's own sovereignty (who the resolver is is decided by the host runtime / higher-layer vocabulary)
- **Trivial resolution is legitimate**: e.g., a self-owned reference often auto-accepts all intents submitted by self; this resolution still goes through the resolution flow, only with the outcome defaulting to accept — the substrate does not require resolution to be complex

### 2.4.3 Not specified

- Resolution algorithm — last-writer-wins, CRDT merge, consensus protocol, explicit three-way (accept / reject / merge), etc., are all legitimate concrete forms
- Who the resolver is — decided by the host runtime / higher-layer vocabulary (reference owner / autonomous channel / third-party mediator, etc.)
- The concrete metadata form of a rejection
- Outcome richness — the substrate requires only the two kinds (accept / reject); the host may extend (partial, merge, conditional, etc.)

---

## Relationships among the substrates

The 4 substrates are orthogonal in concern (solving different root problems) but mutually supporting in usage:

```
                      ┌──────────────────────┐
                      │ L2.4 Resolution      │
                      │ (binding mediation)  │
                      └───────────┬──────────┘
                                  │
                                  ▼ applied to
                      ┌──────────────────────┐
                      │ L2.3 Reference       │
                      │ (handle + history)   │
                      └─────┬──────────┬─────┘
                            │          │
              name from ──┘            └── value form ──┐
                            │                            │
                            ▼                            ▼
                ┌───────────────────────┐  ┌───────────────────────┐
                │ L2.1 Naming Grammar   │  │ L2.2 Immutable Value  │
                │ (compositional names) │  │ (byte content + eq)   │
                └───────────┬───────────┘  └───────────┬───────────┘
                            │                          │
                            └─── grounding leaf ←──────┘
```

- **L2.1 Naming Grammar** uses **L2.2 Immutable Value**'s content equality as its grounding leaf
- **L2.3 Reference** takes its name from **L2.1 Naming Grammar**; the binding values it carries are usually **L2.2 Immutable Value**
- **L2.4 Resolution** is applied to every binding update of an **L2.3 Reference**; the intent it receives is a request to bind a value to a reference

---

## Boundary with the implementation layer

L2 specifies **what substrates exist + what invariants each substrate must satisfy**; it does not specify:

- The concrete naming algorithm (hash-based, assigned ID + content index, or other)
- The concrete wire format (DAG-JSON, CBOR, protobuf, or other)
- The concrete resolution policy (trivial auto-accept, CRDT merge, explicit consensus, or other)
- Reference storage backend (memory / disk / distributed / etc.)
- The concrete composition signature set (concrete definitions of apply / get / cast / enumerate / etc.)

These are all host runtime implementation concerns; as long as the 4 substrates each satisfy their contract, the implementation is Protocol-compatible.

---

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

---

# L4: Core Verbs

*This layer defines the core verbs an Actor (L3.3) can invoke on a Channel (L3.1) — the "action set" of collaboration. Each verb is **strictly expressed using L2 substrate (Naming Grammar / Immutable Value / Reference / Resolution) operations + L3 vocabulary**, referencing no L5 pattern.*

*Every clause in this layer is a **normative requirement** — any legitimate Protocol implementation must provide these 6 verbs to participants (each with its mandatory baseline). The concrete API form of a verb (sync/async, return shape, parameter sequence, etc.) is not specified; each implementation is free to choose.*

---

## Overview

L4 provides **6 verbs**, grouped by responsibility:

| Group | Verb | Function | L1 trace |
|---|---|---|---|
| **Deposit** | **Save** | deposit an immutable value / reference creation event onto a channel — no resolver | L1.6 |
| **Binding (intent side)** | **Submit** | submit a binding intent against a reference (via L2.4 Resolution) | L1.9 + L1.8 |
| **Binding (resolve side)** | **Resolve** | the resolver issues an outcome (accept / reject / merge / etc. are outcome-type parameters) | L1.8 + L1.10 + L1.6 |
| **Read** | **Subscribe** | read a reference's binding history; 3 axes (begin × end × delivery) | L1.6 + L1.9 |
| **Session** | **Mount** / **Exit** | an actor establishes / revokes a session on a channel | L1.7 + L1.3 / L1.10 |

Each verb is strictly expressed via L2 + L3 and introduces no new mechanism — they are **the actor-facing API-layer naming of the L2.4 Resolution flow + a few substrate-direct helper operations**.

---

## 4.1 Save

**Root function**: deposit the byte content of an Immutable Value (L2.2), or a reference-creation event from a Naming Grammar (L2.1) invocation, **as a record into the channel** — **no resolver, no ownership**. Any actor may save any value; a saved value belongs to no actor.

### 4.1.1 Spec

`Save(content, channel, options?) → reference_id`

- `content` may be: a piece of byte (the content of an Immutable Value), or the description of one Naming Grammar invocation (e.g., `apply(action, input)` / `create(type, nonce)` / `define_schema(schema_def)` / etc.)
- Does not go through L2.4 Resolution — pure deposit
- Returns the reference ID of that content on the channel (compositional or fresh, depending on the content kind)
- ID production is **eager** (the verb call yields the ID immediately); actual byte materialization may be **lazy** (see verb-level contracts below)

### 4.1.2 Not specified

- Whether a saved value is annotated with actor-attribution metadata (channel implementation choice)
- Whether multiple Saves of the same content are deduped (depends on the channel's naming algorithm; see the idempotence contract)
- The concrete timing and policy of materialization

---

## 4.2 Submit

**Root function**: submit a binding intent against a Reference (L2.3) — going through the full mediation flow of L2.4 Resolution. **Whether the resolver is self or other is decided by the reference's ownership convention; it does not affect the choice of verb.**

### 4.2.1 Spec

`Submit(target_reference, intent_value, channel, options?) → proposal_ref`

- `target_reference` is the Reference (L2.3) whose binding is to be updated
- `intent_value` is the value to bind — can be an Immutable Value (a saved byte-content reference) or a pure compositional Reference
- Goes through L2.4 Resolution — the resolver of `target_reference` decides the outcome (sync or async depending on the channel)
- Returns `proposal_ref` — a handle for the caller to track the subsequent outcome
- When the caller is itself the resolver (self-resolved scenario), the channel implementation may produce the outcome **immediately** (similar to trivial auto-accept), but the verb call itself does not specify sync/async

### 4.2.2 Not specified

- Verb expression of self-resolved vs. other-resolved (Submit is the same call either way; ownership is the reference's own attribute)
- The concrete API form of sync / async
- The concrete byte format of `intent_value`
- The concrete representation of `proposal_ref`

---

## 4.3 Resolve

**Root function**: the resolver **produces an outcome** for a pending Submit binding intent — the final step of L2.4 Resolution. The outcome kind is **open-ended**: it must include accept and reject; applications may define others (merge / partial / defer / etc.).

### 4.3.1 Spec

`Resolve(proposal_ref, outcome, channel, options?) → outcome_ref`

- `proposal_ref` comes from a prior Submit
- `outcome` is the outcome description; the kind is open-ended; **the mandatory baseline must support `accept` and `reject`**
- Once the outcome is produced, it necessarily enters the reference's binding history (L2.4 record invariant; rejected outcomes enter the alternative lineage rather than being silently dropped, satisfying L1.10)
- Returns `outcome_ref` — a handle to the recorded outcome

### 4.3.2 Outcome kinds (open-ended; below are the baseline + common extension examples)

- **`accept`** (mandatory): adopt the binding intent as the reference's current binding
- **`reject`** (mandatory): reject the binding intent; record it into the alternative lineage
- `merge(other_proposals[])` (extension): merge several pending proposals together with the current binding into a new binding
- `partial(...)` (extension): partial adoption
- `defer(...)` (extension): defer the decision
- The channel / application may define any of its own outcome kinds (a schema description is recommended but not required — validation is always optional, see L3.2)

### 4.3.3 Helper names: accept / reject / merge are not standalone verbs

The beta-era `Accept` / `Reject` / `Merge` are, in v1, **syntactic sugar over `Resolve`'s outcome-type parameter**:
- `Accept(p)` = `Resolve(p, accept)`
- `Reject(p)` = `Resolve(p, reject)`
- `Merge(p, others)` = `Resolve(p, merge(others))`

A channel implementation / SDK may provide these helper functions, but at the Protocol layer there is only one `Resolve` verb.

### 4.3.4 Not specified

- The concrete extension set of outcomes (channel / application is free)
- The concrete byte format of an outcome
- The resolver's response time limit (a channel may add timeouts and other constraints, but the Protocol does not specify)

---

## 4.4 Subscribe

**Root function**: read the binding history of a Reference (L2.3) — supporting combinations along 3 orthogonal axes so that different consumption scenarios (one-shot fetch / continuous stream / replay full history / etc.) can all be expressed by the same verb.

### 4.4.1 Spec

`Subscribe(reference, begin: <begin>, end: <end>, delivery: <delivery>, options?) → stream<entity>`

Returns an entity stream (entity count 1—∞ depending on the begin/end combination).

**Axis 1 — `begin` (where to start reading)**:
- **`current`** (mandatory): read from now (subscriber sees no history)
- `earliest` (optional): read from the start of the binding history (intent; if unreachable, e.g., an in-memory channel does not retain history, returning an Exception is legitimate per L1.11)
- `at(offset)` (optional): start from some offset
- Other channel-defined `begin` values (e.g., `at_outcome(outcome_ref)` / `since(timestamp)` / etc.)

**Axis 2 — `end` (where to stop)**:
- **`never`** (mandatory): never stop, keep receiving new binding outcomes (this is the true subscribe semantics)
- `current` (optional): stop at now (read from `begin` up to the present, then complete)
- `once` (optional): stop after the first entity
- `at(offset)` (optional): stop at some offset
- Other channel-defined

**Axis 3 — `delivery` (how each entity is delivered)**:
- **`whole`** (optional): each entity delivered in one complete piece
- `assemble` (optional): entities may arrive in multiple chunks; the subscriber assembles them
- Other channel-defined
- **At least one of the above must be supported** (channel chooses)

### 4.4.2 Mandatory baseline

Any legitimate Channel must support:
- The combination of `begin: current` and `end: never` (this is the core subscribe semantics — start now, keep receiving changes)
- At least one delivery mode

**A channel that does not support stream behavior (`end: never`) is not a legitimate Protocol channel** — it has not truly implemented "subscribe"; it offers only one-shot fetch. This is the substantive content the Protocol assigns to the verb name "subscribe".

Other begin / end / delivery combinations are **optional** — the channel declares its supported set; when unsupported, returning an Exception is compliant (L1.11).

### 4.4.3 Additional dimensions

Optional options a channel may expose:
- `outcomes`: `accepted_only` (default) / `all` (include rejected outcomes) — L2.4 Resolution records rejected outcomes too; whether subscribe includes them is the subscriber's choice
- `filter`: filter by schema / metadata / etc. — a channel implementation provides selectively

### 4.4.4 Not specified

- The concrete transport of the stream (push / poll / etc.)
- Backpressure mechanism
- Isolation between concurrent subscribers
- Reconnect / resume semantics

---

## 4.5 Mount

**Root function**: an Actor (L3.3) establishes a session on a Channel (L3.1) — subsequent operations (Save / Submit / Subscribe / Resolve) can be attributed to this session.

### 4.5.1 Spec

`Mount(actor_identity_material, channel, options?) → session_handle`

- The Actor submits identity material (L3.3 actor identity content; the form is decided by the channel: a string namespace / a public key / a DID / etc.)
- The Channel is the resolver — it decides whether to admit this actor (going through L2.4 Resolution on the actor session reference maintained by the channel)
- On success, returns `session_handle`; on failure, returns an Exception (per L1.11 — e.g., the channel does not accept this actor)

### 4.5.2 Relation to Submit

**At the substrate layer, Mount is a specialization of Submit** — it submits a binding intent (intent content = identity material) on some actor-session reference maintained by the channel; the channel is the resolver.

The reason Mount is kept as a standalone verb is **session-bracket semantic clarity** (Mount → ... → Exit forms a natural pair of brackets), not substrate-level necessity.

### 4.5.3 Not specified

- The concrete byte format of the identity material
- The Channel resolver's admission logic (open join / explicit invite / public-key verification / etc.)
- Session concurrency (whether one actor can Mount multiple channels simultaneously — the Protocol allows it, but a concrete channel may impose constraints)

---

## 4.6 Exit

**Root function**: an Actor explicitly ends the session formed by a current Mount — subsequent operations are no longer attributed to this session.

### 4.6.1 Spec

`Exit(session_handle, channel, options?)`

- Revokes the session corresponding to `session_handle`
- All outcomes previously attributed via this session (Saves / Submits / Resolves / etc.) are **retained** (L1.6 — records cannot be reclaimed)
- Subsequent verb calls on this channel must Mount again to be attributed

### 4.6.2 Relation to L2.4 Resolution

Exit is also a specialization of Submit at the substrate layer — it submits a "session ended" binding intent on the same actor-session reference; the channel is the resolver (typically trivially accepts a self-initiated exit).

### 4.6.3 Not specified

- Handling of abnormal disconnects (whether the channel needs a timeout-based auto-Exit; how to detect)
- Handling of pending outcomes left after Exit (channel implementation choice)

---

## 4.7 Verb-level Contracts

The following contracts apply to L4 verbs, distilled to the verb level from beta L3 contracts (other contracts have been relocated to L2 / L3 in their respective layers):

### 4.7.1 Idempotence

- **Save**: multiple Saves of the same content should be deduped by the channel (returning the same reference ID) — provided the channel's naming algorithm supports content-equivalence judgment (e.g., content-addressed CAS or a content-hash unique index)
- **Submit**: whether multiple Submits of the same (target_reference, intent_value) are deduped is decided by the resolver (on receiving the second intent, the resolver may accept, reject as duplicate, or merge)
- **Resolve**: the same `proposal_ref` cannot be Resolved more than once (once resolved, it is final); a channel implementation may reject repeat Resolves

### 4.7.2 Atomicity

Each verb call is atomic — either it fully succeeds (producing reference ID / proposal_ref / outcome_ref / session handle), or it fully fails (returning an Exception). **There is no half-completed state.**

### 4.7.3 Eager ID, Lazy Value Materialization

- **Reference ID assignment is eager**: Save (and any verb that implicitly Saves) must immediately return the reference ID — even for compositional (`apply(...)`) or fresh (`create(...)`) references, the ID is determined at the time of the verb call
- **Value bytes materialization may be lazy**: the actual compute / physical storage of the value pointed to by a reference need not be completed at Save / Submit time — the channel may defer until a subscriber actually reads, then trigger materialization
- The **decoupling** of these two enables a channel to "declare" a reference cheaply and trigger expensive compute on demand — supporting lazy-evaluation-style implementation strategies

### 4.7.4 No Forced Synchronization

L2.4 Resolution already guarantees at the substrate layer that "intent ≠ direct mutation"; L4 verbs build on this and **forbid forced cross-actor propagation** — for example:
- A Submit cannot force other actors to immediately see the outcome (subscribers see it only by Subscribing on their own)
- An actor cannot "push" a message to another actor and force it to react (deprecating the beta-era discussions of mechanisms like "Stale/Fresh forced propagation")

The only way to influence another actor is to Submit on a reference that actor owns and go through its Resolve — its autonomous decision.

### 4.7.5 Exposure Sovereignty

The resolver may reject external visibility requests — concretely, Subscribe may also be restricted by the resolver:
- A request to Subscribe to a reference may, on certain channels, be rejected by the reference's resolver
- The rejection itself is a legitimate Exception outcome (L1.11)
- The channel / resolver decides the access policy — the Protocol does not specify "default open" or "default closed"

This is an application of L2.4 Resolution on the read side — Subscribe can be viewed as a "read intent"; the resolver's rejection is a read denial.

### 4.7.6 Exception Handling

Any verb call may return an **Exception outcome** (L1.2 + L1.11) — for example:
- `Subscribe(ref, begin: earliest, ...)` legitimately yields an Exception on an in-memory channel (history unreachable)
- `Submit(ref, value, ...)` legitimately yields an Exception when the resolver of `ref` does not exist or does not respond
- `Mount(...)` legitimately yields an Exception when the channel refuses to admit this actor

**An Exception is a first-class outcome**, not an error. A verb call that returns an Exception is itself still atomic and complete — only the outcome kind is Exception rather than success.

---

## Cross-channel operations

L4 normative **does not specify** cross-channel verbs — Subscribe accepts channel-local references by default; cross-channel interop (e.g., reading another channel's `schema_of_channel()`) is an L5 pattern or application-level concern, not part of L4.

---

## Relation to substrate (L2) and vocabulary (L3)

L4 verbs introduce no new mechanism — they are all actor-facing names for L2 substrate operations + L3 vocabulary:

- **Save** ≈ trigger L2.1 Naming Grammar to produce a reference ID + place an L2.2 Immutable Value into the channel
- **Submit** ≈ initiate one L2.4 Resolution on an L2.3 Reference (intent submission)
- **Resolve** ≈ complete an L2.4 Resolution (produce an outcome)
- **Subscribe** ≈ read the binding history of an L2.3 Reference (using the substrate read capability the channel provides)
- **Mount / Exit** ≈ specializations of Submit, operating on the actor-session reference maintained by the channel

Each verb has a corresponding mechanism / vocabulary in L2 / L3; L4 names these compositions and adds verb-level contracts.

---

## Boundary with lower / upper layers

**With lower layers (L1, L2, L3)**: each verb must be strictly expressible via L2 substrate operations + L3 vocabulary, and further traceable to L1 axioms. L4 introduces no new substrate mechanism; it only names substrate operations and adds contracts.

**With upper layer (L5)**: L4 **does not reference** L5 patterns (e.g., Materialized View / Event Log Task / Checkpoint/Restore / Reactive, etc.). L4 verbs describe "what atomic operations an actor can perform"; they do not describe "what pattern multiple operations form" — the latter is L5's concern.

**With implementations**: L4 does not specify the concrete API form of a verb (sync / async / promise / stream / etc.), the concrete representation of `proposal_ref` / `session_handle`, cross-channel translation, etc. These are each implementation's RFC concerns.

---

# L5: High-Level Collaboration Patterns

*This layer defines a set of **recurring collaboration patterns that correspond to existing distributed systems** — each is a specific composition of L4's 6 verbs. Each pattern explicitly links to one or more well-known distributed systems / concepts (Kafka / Temporal / Materialize / Git PR / APM / etc.) so that readers can immediately see how the protocol corresponds to the industry mainstream.*

*This layer is **not a Protocol normative requirement**. Each pattern is a nameable, referenceable, reusable spec. An implementation may support all, some, or none of the patterns; an application may also use L4 verbs directly without depending on this layer.*

*This layer is **extensible**. The Protocol maintains a seed set; the community may contribute new patterns. The contribution process is given at the end of this document.*

---

## On the scope of v1 L5: parity, not implementation completeness

The v1 L5 seed set is **limited to patterns that correspond to well-known distributed systems / concepts**. Each pattern must have an industry parity reference — this is the review heuristic and also the fundamental purpose of L5: to let a protocol implementation claim "we can do what Kafka can do, and we can do what Temporal can do."

The following are not in the v1 L5 normative seed set, because they are either not patterns, or belong to a specific implementation's internal mechanisms, or are already covered by lower layers:

- **Memoization of L2.2 Immutable Values** — naturally established by L2.2 immutability; not a pattern (any immutable reference can be cached)
- **Sub-Actor / Delegation** — covered by L2 Channel-as-Actor nesting (pseudo-fractal channels); no separate L5 spec needed
- **Reactive Subscriber** (just `Subscribe + handler`) — the L4.4 Subscribe baseline already suffices; no separate pattern needed
- **HEAD / Branch / Ref naming** — a Task naming convention, not a pattern
- **Application-specific orchestration patterns** (DAG walker / merge accumulator / workflow forking / stale propagation through DAG / atomic claim with lease / etc.) — these belong to a specific implementation's internal orchestration mechanisms and not to protocol L5. Their form is decided entirely by that implementation; the protocol does not specify.

---

## On Channel capability prerequisites for Patterns

A pattern may depend on certain optional Channel capabilities (e.g., `begin: earliest` Subscribe / `begin: at_outcome(...)` / TTL-aware bindings / etc.). The pattern declares these prerequisites explicitly; if the underlying Channel does not satisfy them, the pattern is unavailable on that channel (without affecting other patterns or the verbs themselves).

---

## Seed set (Protocol-maintained)

The following 6 patterns are the v1 seed set, each linked to industry parity:

| L5 Pattern | Parity reference |
|---|---|
| **5.1 Event Log Task** | Apache Kafka topic; EventStoreDB stream; Fowler's event sourcing; Pravega stream |
| **5.2 Materialized View** | Materialize; RisingWave; CQRS read model; Kafka Streams KTable |
| **5.3 Subscribe-with-Commit (Replay Cursor)** | Kafka consumer group offset; Pulsar managed cursor; Pravega reader group; Flink savepoint |
| **5.4 Workflow Actor (Durable Execution)** | Temporal Workflow; Cadence Workflow; AWS Step Functions; Restate durable handler; Azure Durable Functions |
| **5.5 Observer Actor** | APM agents (Datadog/New Relic); audit log subscribers; sidecar tap; OpenTelemetry collector |
| **5.6 Proposal Consensus** | Git pull request; multi-actor consensus; quorum decision; review-and-merge |

Each pattern spec follows this structure:

- **Parity reference** (industry-known concept/system)
- **Intent** (what problem this pattern solves)
- **Composition** (with `[Verbs: ...]` list) + which L4 verbs and the orchestration logic
- **Channel capability prerequisites** (capabilities this pattern requires of the Channel)
- **Constraints** (correctness dependencies of this pattern)
- **Use Cases** (typical use cases)
- **Extension Points** (parts left to implementations / applications)

---

### 5.1 Event Log Task

**Parity reference**: Apache Kafka topic; EventStoreDB stream; event sourcing pattern (Martin Fowler); Pravega stream; AWS Kinesis stream

**Intent**: Use a Task as an **append-only event stream** — its Revisions are events with no parent chain. Subscribers may replay from the start or tail-consume from now.

**Composition** `[Verbs: Save, Subscribe]`:

- **Create**: Save invocation `apply(record_*action, scope)` yields the Event Log Task reference
- **Append events**: Save each event as a new Revision (a fresh-or-compositional Reference formed by `apply(Action, Input)`; content is the event payload)
- **Replay consumption**: `Subscribe begin: earliest, end: never, delivery: whole` to receive all history + subsequent new events
- **Tail consumption**: `Subscribe begin: current, end: never, delivery: whole` to receive only subsequent new events

**Channel capability prerequisites**:

- For replay, the channel must support `begin: earliest` (optional baseline; an in-memory channel may support only `begin: current`)
- For continuing precisely from a particular event, the channel should support `begin: at_outcome(...)` (combine with 5.3 Subscribe-with-Commit)

**Constraints**:

- Events do **not** require a parent-chain relationship — a pure temporal sequence; this distinguishes it from the "fork from parent" use of Revisions
- Each event must be an immutable Revision (per L2.2)
- Event order within a single Event Log Task is guaranteed by the channel (cross-Task ordering is decided by the channel; usually no global order)

**Use Cases**:

- Actor activity history
- Shared event broadcasting in multi-party collaboration
- System audit trail
- Domain event streams (DDD event streams)

**Extension Points**:

- Event schema (channel-defined; optionally CloudEvents / domain-specific)
- Event retention policy (TTL / size cap / compact-by-key)
- Partitioning (a single Event Log Task may be partitioned internally by the channel; externally it is still one reference)

---

### 5.2 Materialized View

**Parity reference**: Materialize; RisingWave; CQRS read model; Kafka Streams KTable; Flink CEP; Apache Spark Structured Streaming

**Intent**: Derive a Task (the view) from a source Event Log Task's event stream; the view's Revisions are some fold/reduce result of the source event stream.

**Composition** `[Verbs: Save, Subscribe]` (uses 5.1 Event Log Task + 5.3 Subscribe-with-Commit):

- A reducer Actor owns the view Task (created via Save)
- Subscribe to the source Event Log Task with a cursor (per 5.3 Subscribe-with-Commit, persisting reducer progress)
- Accumulate using a deterministic `fold(events) → state`
- On every state change, Save a state Revision to the view Task

**Channel capability prerequisites**:

- The source Event Log Task supports `begin: earliest` (per 5.1)
- If the reducer persists across crashes, all prerequisites of 5.3 Subscribe-with-Commit (`begin: at_outcome(...)`)
- The reducer function is deterministic (application-layer responsibility)

**Constraints**:

- The view Task's Revisions are derived values; ordinarily other Actors should not Submit modifications to them (except for "recompute" Submits, e.g., the reducer itself reinitiating)
- The view Task's latest Revision reflects the state after the most recent source event the reducer has processed
- Cross-reducer deterministic equivalence: same source events × same fold function → same view Revisions

**Use Cases**:

- Derive a current-state snapshot from an event stream (snapshot of accumulated state)
- Dashboard metric aggregation (count / sum / histogram)
- CQRS read model (write via events, read via view)
- Streaming user-profile updates in recommender systems

**Extension Points**:

- Incremental vs. full-recompute strategy
- Whether to periodically snapshot a view Revision (to reduce replay length on recovery)
- Reducer implementation language (channel/runtime choice)
- View schema evolution (how to handle source schema changes)

---

### 5.3 Subscribe-with-Commit (Replay Cursor)

**Parity reference**: Kafka consumer group offset; Apache Pulsar managed cursor; Pravega reader group state; Apache Flink savepoint; AWS Kinesis sequence-number checkpoint

**Intent**: A durable subscriber resumes its subscription from an externalized cursor after a crash / restart, without replaying the entire history. The "where I have processed to" state is explicitly placed on the channel (rather than only in subscriber memory).

**Composition** `[Verbs: Save, Subscribe]`:

- **Initialization**: Save the cursor reference (subscriber-owned; can be a fresh Reference or some fixed compositional name)
- **Consumption loop**:
  - `Subscribe begin: at_outcome(saved_cursor), end: never, delivery: whole`
  - Per outcome: the handler processes the event → after processing completes, Save the new cursor value (pointing to the just-processed outcome)
- **Crash recovery**: on restart, read the latest binding of the cursor reference → resubscribe with that cursor

**Channel capability prerequisites**:

- The channel supports `begin: at_outcome(...)` (optional baseline; if unsupported, Subscribe returns an Exception per L1.11)
- The subscriber has its own owned cursor reference (any channel satisfies this)

**Constraints**:

- The cursor commit must occur after the handler completes processing (to guarantee at-least-once delivery; if commit happens before the handler, a crash would lose events)
- The cursor is monotonic — the offset of the new cursor's outcome > that of the old cursor (rollback would cause duplicated processing or out-of-order)
- A cursor commit is a synchronous atomic operation (Save is atomic per L4.7.2; concurrent cursor commits do not conflict because the cursor is the subscriber's own reference)

**Use Cases**:

- Persisting the reducer progress of 5.2 Materialized View
- Crash recovery of any long-running subscriber
- Cross-process / cross-restart event consumption
- Tracking upstream progress in downstream stages of a multi-stage pipeline

**Extension Points**:

- Cursor commit frequency: per-event (strong durability, high cost) vs. batched (low cost; a crash may replay a few extra events)
- Cursor schema: single offset (single source) vs. multi-source compound (compound cursor over several sources)
- Commit failure handling (whether to retry or pause subscription when Save cursor fails)

---

### 5.4 Workflow Actor (Durable Execution)

**Parity reference**: Temporal Workflow; Cadence Workflow; AWS Step Functions; Restate durable handler; Azure Durable Functions; DBOS durable functions

**Intent**: An Actor runs a deterministic program that can recover across crashes / restarts — the program is written like ordinary imperative code (`x = call_action_a(); y = call_action_b(x); ...`), and the runtime handles crash safety automatically. The name "workflow" comes from the Temporal/Cadence tradition; it covers far more than workflow orchestration — any scenario needing long-running deterministic execution applies.

**Composition** `[Verbs: Save, Submit, Resolve, Subscribe, Mount, Exit]` (uses 5.3 Subscribe-with-Commit + 5.1 Event Log Task as a shadow log):

- Mount actor session
- The Actor declares itself "durable"; the runtime allocates a **shadow log** for it (a Task on the Channel, implemented via 5.1 Event Log Task)
- On each L4 verb call by the Actor (Save / Submit / Resolve / Subscribe):
  - **Replay path**: the runtime checks the shadow log; if a recorded output exists for this call's input, return the recorded value directly
  - **Live path**: if not in the shadow log, actually execute the verb, then Save the outcome to the shadow log
- **Crash recovery**: on restart, replay the actor code from the head of the shadow log — the first N verb calls read from the log; once past the log length, switch to the live path
- Persist the actor's progress in the shadow log via 5.3 Subscribe-with-Commit (the cursor)
- On Exit, the actor session ends (the shadow log may be retained for audit)

**Channel capability prerequisites**:

- The Channel hosting the shadow log supports `begin: earliest` (per 5.1)
- The Channel hosting the shadow log supports `begin: at_outcome(...)` (per 5.3 cursor)
- The Actor code is deterministic (apart from L4 verbs) — the same set of inputs must produce the same sequence of verb calls

**Constraints**:

- All side effects in actor code must go through L4 verbs (otherwise replay behavior is incorrect — e.g., direct HTTP requests or file I/O would re-execute on replay)
- The shadow log is private to a single actor (other actors may observe but should not modify)
- Actor code does not depend on wall clock (unless obtained indirectly via a verb — e.g., Subscribing to a timer Task)

**Use Cases**:

- **Workflow orchestration** (canonical instantiation, colloquially **Workflow Actor**): a step function serves as the workflow's durable execution body, advancing a DAG by continuously Submitting its own Revisions; failures recover from the last committed step
- Saga orchestrator (compensation flow; reverse-execute already-done steps on failure)
- Long-running batch job (training / large-scale ETL with recovery)
- Long-lived agent (an LLM agent maintaining conversation state across crashes)
- Any "writes like imperative code, runs naturally crash-safe" scenario

**Extension Points**:

- Shadow log compaction policy / snapshot frequency / replay-skip rules (to avoid unbounded replay overhead over time)
- Step function implementation language (TypeScript / Go / Python / Actor's choice)
- Multiple Workflow Actors collaborating (e.g., partition by scope / sharded workflow pool)
- Versioning of workflow code (how to handle actor-code upgrades during replay)
- Checkpoint/restore (sub-pattern: explicitly Save snapshots to the shadow log to reduce replay starting point)

---

### 5.5 Observer Actor

**Parity reference**: APM agents (Datadog Agent / New Relic Agent / Dynatrace OneAgent); audit log subscribers; sidecar tap pattern; OpenTelemetry Collector; eBPF observability tools; service mesh access logs

**Intent**: An Actor observes the event traffic of a channel as a "bystander" and records the observation to its own audit log — but **does not** Submit / Resolve to the observed actors (i.e., no interposing, no modification, no delay, no blocking).

**Composition** `[Verbs: Mount, Subscribe, Save]` (uses 5.1 Event Log Task on the observer side; optional 5.3 Subscribe-with-Commit for durability):

- Mount an observer session to the observed channel (the observer identity is transparent to the channel; the channel may enforce a policy on whether to accept the observer Mount)
- Subscribe widely (with `outcomes: 'all'` to include rejected outcomes for full visibility)
- Each observed event → Save to the observer's own audit Event Log Task (using 5.1)

**Channel capability prerequisites**:

- The observed channel accepts the observer Mount (the channel implements its own access policy; default open / explicit invite / public-key verification / etc.)
- Subscribe is not refused by the resolver due to exposure sovereignty (L4.7.5)
- The observer's own audit log lives on some channel (can be the same channel or a different one)

**Constraints**:

- **Defining constraint**: the observer's Save goes only to its own audit log; it **never Submits / Resolves to the observed references** — the moment the observer starts to Submit / Resolve, it is no longer an observer but an active participant, losing the "no interposing" essence
- The observer does not affect the observed channel's throughput / latency (Subscribe is a read-only side; satisfying L4.7.4 No Forced Synchronization)
- The audit log and the observed events are in best-effort causal order (the observer may lag; it does not block the source)

**Use Cases**:

- **In-process API tap** (canonical instantiation): an LLM proxy observes upstream API call traffic and records it as an audit log
- APM agent: observes service requests / responses, reports metrics & traces
- Real-time dashboard monitoring (Subscribe → display)
- OpenTelemetry-style collector: observes multiple sources, forwards to a backend
- Compliance audit: regulations require recording all transactions; the observer records statically

**Extension Points**:

- Observation granularity (per-event vs. aggregated; sampling rate)
- Observer's own durability (use 5.3 Subscribe-with-Commit to resume from the breakpoint after a crash)
- Multiple observers sharing the same source subscription (independent of each other; no conflict)
- Filter / projection (the channel may expose schema-based filtering so the observer Subscribes only to a subset of interest)

---

### 5.6 Proposal Consensus

**Parity reference**: Git pull request workflow; multi-actor consensus; quorum-based decision; review-and-merge processes; collaborative document editing (Google Docs suggestions)

**Intent**: Multiple Actors propose different binding intents for the same owned reference; the owner (resolver) issues outcomes via Resolve (accept / reject / merge / etc.). This is the canonical pattern at the protocol layer for "multi-party collaboration → single-party decision".

**Composition** `[Verbs: Save, Submit, Resolve, Subscribe]`:

- Each proposer independently computes a candidate value and Saves it to the channel to obtain a reference (optional — value can be inlined directly in Submit)
- Each proposer Submits a binding intent on the owner's reference (intent_value = candidate)
- The owner Subscribes to the proposal stream (`outcomes: all` to see pending proposals)
- The owner Resolves each proposal: `accept` / `reject` / `merge(others)` / other outcome (open-ended type per L4.3.2)

**Channel capability prerequisites**:

- None special (L4 verbs suffice)
- The owner must be the reference's resolver — this is decided by ownership convention (per L3 / L4.7.5)

**Constraints**:

- The owner must **explicitly Resolve** every received proposal (per L1.10 — silent ignore is forbidden; either accept, reject, another outcome, or defer)
- The binding content of a merge outcome should include references to the merged parents (lineage traceability per L1.6)
- The owner's policy is open-ended — first-come-first-serve / voting / LLM-judged / windowed batch merging / etc.; the Protocol does not specify a particular policy

**Use Cases**:

- Concurrent editing of a shared document by multiple Actors (Google Docs suggestion mode style)
- Multi-AI-agent review of multiple candidate answers for the same task (the owner is the evaluator)
- Git PR-style flow (proposer is contributor, owner is maintainer)
- Multi-replica voting / decision
- Selection of the best after evaluating multiple strategies

**Extension Points**:

- Proposal priority mechanism (e.g., based on proposer reputation)
- Merge algorithm (3-way merge / CRDT-based merge / LLM-guided merge)
- Appeal flow after rejection (proposer re-Submits; or define an escalation path)
- Quorum-based resolver (resolver is not a single actor but an N-of-M voting body; technically a Workflow Actor as resolver pattern)

---

## Contribution process for extension patterns

The core design of this layer is **extensibility**. The Protocol working group only maintains the seed set. The community may contribute new patterns — any pattern composed of L4 verbs that is recurring and worth being named and reused.

Contributing a new pattern requires:

1. **A complete spec**: written under the 6-section structure (Parity / Intent / Composition `[Verbs: ...]` / Prerequisites / Constraints / Use Cases / Extension Points)
2. **An industry parity reference**: the pattern must link to one or more well-known distributed systems / concepts. **This is the v1 hard review heuristic** — if a pattern cannot find an industry parity, it may be an implementation detail rather than a pattern worth naming at the protocol level, and should be left as a specific implementation's internal orchestration mechanism
3. **At least one reference implementation**: demonstrating that the pattern can run in a real system
4. **A clear derivation relationship to L4 verbs**: every step of the pattern must correspond to L4 verbs (Composition must include `[Verbs: ...]`); the appearance of "magic" (steps that cannot be explained via L4 verbs) suggests either a new L4 verb is needed or the pattern design has a problem
5. **Relationships to other patterns**: explain whether it can compose with existing patterns; whether there is an alternative; whether it truly cannot be expressed by existing patterns + L4 verbs

Review criteria: the pattern is **really common** + **really has industry parity** + **really cannot be expressed by an existing pattern** + **semantically consistent with L1 philosophy**.

---

## Boundary with the application layer

The patterns of this layer are still **infrastructure-level** — they correspond to industry-wide distributed systems concepts and are reused across many application domains. Above them is the **application layer** (games / editors / agent orchestrators / knowledge graphs / a workflow engine's internal DAG-orchestration algorithm / etc.); concrete application functionality is out of Protocol scope.

Criterion: a candidate pattern that can be **reused across multiple different domains** and links to industry parity is an L5 candidate; otherwise it belongs to the application layer (left to a specific implementation's internal handling).

Examples:

- **Event Log Task** serves any application needing history tracking → L5
- **Game Save/Load** serves only games → application layer (can be implemented using L5's Event Log Task)
- **Pull Request Workflow** serves only Git-style collaboration → application layer (uses L5's Proposal Consensus)
- **Workflow DAG Walker with stale propagation and merge accumulator** serves only workflow engines → application layer (a specific workflow engine implementation handles it; not in protocol L5)

---

## Status of this layer

L5 **is not a Protocol normative requirement**. A legitimate Protocol implementation may:

- support all 6 seed patterns
- support only some (according to the use case)
- support none, relying entirely on L4 verbs + application-written compositions

An implementation lacking some patterns is still a legitimate Protocol implementation — only the convenience it offers applications differs. A production-grade runtime usually implements most patterns as a library / framework offered to applications; a minimalist runtime may support only L4 verbs, leaving all patterns to be composed by applications.

This preserves L5's status as an **optional accelerator** — a bonus, not a baseline.
