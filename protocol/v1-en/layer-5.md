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
