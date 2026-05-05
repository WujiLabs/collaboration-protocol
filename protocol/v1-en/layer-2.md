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
