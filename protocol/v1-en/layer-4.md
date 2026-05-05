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
