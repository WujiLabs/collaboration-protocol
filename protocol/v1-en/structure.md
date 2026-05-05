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
