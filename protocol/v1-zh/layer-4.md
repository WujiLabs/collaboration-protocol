# 第四层 L4：核心 Verbs (Core Verbs)

*本层定义 Actor (L3.3) 在 Channel (L3.1) 上能调用的核心 verbs——协作的"动作集"。每个 verb **严格用 L2 substrate (Naming Grammar / Immutable Value / Reference / Resolution) operations + L3 vocabulary 表达**, 不引用任何 L5 patterns。*

*本层所有条款都是**硬性要求**——任何合法 Protocol 实现必须为参与方提供这 6 个 verbs (各自的 mandatory baseline)。Verb 的具体 API 形态 (sync/async, return shape, 参数序列等) 不规定, 由各实现自由选择。*

---

## 总览

L4 提供 **6 个 verbs**, 按职责分组:

| 分组 | Verb | 作用 | L1 trace |
|---|---|---|---|
| **Deposit** | **Save** | 把 immutable value / reference creation event 落到 channel——无 resolver | L1.6 |
| **Binding (intent-side)** | **Submit** | 对 reference 提交 binding intent (经 L2.4 Resolution) | L1.9 + L1.8 |
| **Binding (resolve-side)** | **Resolve** | Resolver 给出 outcome (accept / reject / merge / 等是 outcome type 参数) | L1.8 + L1.10 + L1.6 |
| **Read** | **Subscribe** | 读 reference 的 binding history; 3 轴 (begin × end × delivery) | L1.6 + L1.9 |
| **Session** | **Mount** / **Exit** | Actor 在 channel 上建立 / 撤销 session | L1.7 + L1.3 / L1.10 |

每个 verb 严格用 L2 + L3 表达, 没有引入新机制——它们是**L2.4 Resolution 流程在 actor-facing API 层的命名 + 几个 substrate-direct 的辅助操作**。

---

## 4.1 Save (落地)

**根本作用**: 把 Immutable Value (L2.2) 的 byte content, 或者 Naming Grammar (L2.1) invocation 产生的 reference creation event, **作为 record 存入 channel**——**无 resolver, 无 ownership**。任何 actor 都可以 save 任何 value, saved value 不归属任何 actor。

### 4.1.1 Spec

`Save(content, channel, options?) → reference_id`

- `content` 可以是: 一段 byte (Immutable Value 的 content), 或者一次 Naming Grammar invocation 的描述 (例如 `apply(action, input)` / `create(type, nonce)` / `define_schema(schema_def)` / 等)
- 不经 L2.4 Resolution——纯 deposit
- 返回该 content 在 channel 上的 reference ID (compositional 或 fresh, 取决于 content 类型)
- ID 的产出是 **eager** (verb 调用立刻得到 ID); 实际 byte materialization 可 **lazy** (见下文 verb-level contracts)

### 4.1.2 不规定

- Saved value 是否被附加 actor attribution metadata (channel 实现自选)
- 是否 dedup 同 content 的多次 Save (取决于 channel naming algorithm; 见 idempotence contract)
- Materialization 的具体时机和策略

---

## 4.2 Submit (提交 binding intent)

**根本作用**: 对一个 Reference (L2.3) 提交 binding intent——经 L2.4 Resolution 走完整 mediation 流程。**resolver 是 self 还是 other 由 reference 的 ownership convention 决定, 不影响 verb 的选择**。

### 4.2.1 Spec

`Submit(target_reference, intent_value, channel, options?) → proposal_ref`

- `target_reference` 是要更新 binding 的 Reference (L2.3)
- `intent_value` 是要 bind 的 value——可以是 Immutable Value (已 saved 的 byte content reference) 或 pure compositional Reference
- 经 L2.4 Resolution——target_reference 的 resolver 决定 outcome (可能 sync / async 取决于 channel)
- 返回 `proposal_ref`——一个 handle 让 caller 跟踪后续 outcome
- 当 caller 自己是 resolver (self-resolved 场景) 时, channel 实现可以**立刻产出 outcome** (类似 trivial auto-accept), 但 verb 调用本身不规定 sync/async

### 4.2.2 不规定

- self-resolved vs other-resolved 的 verb 表达 (Submit 一律调用; ownership 是 reference 自己的属性)
- Sync / async 的具体 API 形态
- intent_value 的具体 byte format
- proposal_ref 的具体 representation

---

## 4.3 Resolve (产出 resolution outcome)

**根本作用**: Resolver 对 pending Submit 的 binding intent **产出 outcome**——走 L2.4 Resolution 的最终一步。Outcome 类型是 **open-ended**: 至少包含 accept 和 reject; 应用可自定义其它 (merge / partial / defer / 等)。

### 4.3.1 Spec

`Resolve(proposal_ref, outcome, channel, options?) → outcome_ref`

- `proposal_ref` 来自先前的 Submit
- `outcome` 是 outcome 描述, 类型 open-ended; **mandatory baseline 至少支持 `accept` 和 `reject`**
- 产出 outcome 后, 该 outcome 必然进入 reference 的 binding history (L2.4 record invariant; rejected outcomes 进 alternative lineage 而非 silent drop, 满足 L1.10)
- 返回 `outcome_ref`——指向已 record 的 outcome 的 handle

### 4.3.2 Outcome 类型 (open-ended; 这里只列 baseline + 常见扩展示例)

- **`accept`** (mandatory): 采纳 binding intent 作为 reference 的 current binding
- **`reject`** (mandatory): 拒绝 binding intent; record 进 alternative lineage
- `merge(other_proposals[])` (扩展): 把若干 pending proposals 加 current binding 合成一个新 binding
- `partial(...)` (扩展): 部分采纳
- `defer(...)` (扩展): 暂不决定
- Channel / application 可定义任意自己的 outcome 类型 (建议附 schema 描述, 但不强制——validation 永远 optional, 见 L3.2)

### 4.3.3 Helper names: accept / reject / merge 不是独立 verb

beta 时代的 `Accept` / `Reject` / `Merge` 在 v1 是 **`Resolve` 的 outcome type 参数的 syntactic sugar**:
- `Accept(p)` = `Resolve(p, accept)`
- `Reject(p)` = `Resolve(p, reject)`
- `Merge(p, others)` = `Resolve(p, merge(others))`

各 channel 实现 / SDK 可以提供这些 helper functions, 但 Protocol 层只有一个 `Resolve` verb。

### 4.3.4 不规定

- Outcome 集合具体扩展到什么 (channel / application 自由)
- Outcome 的具体 byte format
- Resolver 的响应时限 (channel 可加 timeout 等约束, 但 Protocol 不规定)

---

## 4.4 Subscribe (读 binding history)

**根本作用**: 读一个 Reference (L2.3) 的 binding history——支持 3 个正交轴的组合, 让不同消费场景 (one-shot fetch / 持续 stream / replay 全历史 / 等) 都能用同一个 verb 表达。

### 4.4.1 Spec

`Subscribe(reference, begin: <begin>, end: <end>, delivery: <delivery>, options?) → stream<entity>`

返回一个 entity 流 (entity 数量 1—∞ 取决于 begin/end 组合)。

**Axis 1 — `begin` (从哪里开始读)**:
- **`current`** (mandatory): 从当下读 (subscriber 看不到历史)
- `earliest` (optional): 从 binding history 起点读 (intent; 若不可达, 例如 in-memory channel 不保留历史, 按 L1.11 合法返回 Exception)
- `at(offset)` (optional): 从某 offset 开始
- 其它 channel-defined begin 值 (例如 `at_outcome(outcome_ref)` / `since(timestamp)` / 等)

**Axis 2 — `end` (在哪里停止)**:
- **`never`** (mandatory): 不停, 持续接收新的 binding outcomes (这是真正的 subscribe 语义)
- `current` (optional): 停在当下 (从 begin 读到现在为止, 完成)
- `once` (optional): 拿到第一个 entity 就停
- `at(offset)` (optional): 停在某 offset
- 其它 channel-defined

**Axis 3 — `delivery` (每个 entity 怎么交付)**:
- **`whole`** (optional): 每个 entity 一次完整交付
- `assemble` (optional): entity 可能多 chunk 到达, subscriber 拼装
- 其它 channel-defined
- **至少需支持其中一种** (channel 自选)

### 4.4.2 Mandatory baseline

任何合法 Channel 必须支持:
- `begin: current` 和 `end: never` 的组合 (这是 subscribe 的核心语义——从现在开始, 持续接收变化)
- delivery 至少支持其中一种

**不支持 stream behavior (`end: never`) 的 channel 不是合法 Protocol channel**——它没有真正实现 "subscribe", 只是 one-shot fetch。这是 Protocol 给 verb 名"subscribe"留的实质内涵。

其它 begin / end / delivery 组合是 **optional**——channel 自报支持集; 不支持时返回 Exception (合规, L1.11)。

### 4.4.3 额外维度

可由 channel 暴露的 optional options:
- `outcomes`: `accepted_only` (默认) / `all` (含 rejected outcomes)——L2.4 Resolution 把 rejected 也 record, subscribe 是否包含它们由 subscriber 选择
- `filter`: 可按 schema / metadata / 等过滤——channel 实现选择性提供

### 4.4.4 不规定

- Stream 的具体 transport (push / poll / 等)
- Backpressure 机制
- Concurrent subscriber 之间的隔离
- Reconnect / resume 的语义

---

## 4.5 Mount (建立 actor session)

**根本作用**: Actor (L3.3) 在 Channel (L3.1) 上建立 session——后续操作 (Save / Submit / Subscribe / Resolve) 可以被 attribute 到这个 session。

### 4.5.1 Spec

`Mount(actor_identity_material, channel, options?) → session_handle`

- Actor 提交 identity material (L3.3 actor identity 内容; 形态由 channel 决定: 字符串 namespace / 公钥 / DID / 等)
- Channel 是 resolver——决定是否接纳此 actor (走 L2.4 Resolution 在 channel 维护的 actor session reference 上)
- 成功返回 session_handle; 失败返回 Exception (per L1.11——例如 channel 不接受此 actor)

### 4.5.2 与 Submit 的关系

**Mount 在 substrate 层是 Submit 的特化**——它是对 channel 维护的某个 actor session reference 提交 binding intent (intent 内容 = identity material), channel 是 resolver。

保留 Mount 为独立 verb 的理由是 **session bracket 语义清晰** (Mount → ... → Exit 形成自然 brackets), 而不是 substrate-level 必须独立。

### 4.5.3 不规定

- Identity material 的具体 byte format
- Channel resolver 的接纳逻辑 (open join / explicit invite / 公钥校验 / 等)
- Session 的并发性 (一个 actor 是否可同时 Mount 多个 channel——Protocol 允许, 但具体 channel 可加约束)

---

## 4.6 Exit (撤销 session)

**根本作用**: Actor 显式结束当前 Mount 形成的 session——后续操作不再被 attribute 到这个 session。

### 4.6.1 Spec

`Exit(session_handle, channel, options?)`

- 撤销 session_handle 对应的 session
- 之前由这个 session attribute 出去的所有 outcomes (Saves / Submits / Resolves / etc.) **保留** (L1.6——records 不能被回收)
- 后续在该 channel 的 verb 调用必须重新 Mount 才有 attribute

### 4.6.2 与 L2.4 Resolution 的关系

Exit 在 substrate 层也是 Submit 的特化——对同一个 actor session reference 提交 "session ended" 的 binding intent, channel 是 resolver (通常 trivially accept self-initiated exit)。

### 4.6.3 不规定

- 异常断连的处理 (channel 是否需要 timeout 自动 Exit; 如何探测)
- Exit 后未完成的 pending outcomes 的处理 (channel 实现选择)

---

## 4.7 Verb-level Contracts

以下 contracts 适用于 L4 verbs, 是从 beta L3 contracts 中提炼出 verb-level 的 (其它 contracts 已在 L2 / L3 各自层归位):

### 4.7.1 Idempotence

- **Save**: 同一 content 多次 Save, channel 应当 dedup (返回同一 reference ID)——前提是 channel 的 naming algorithm 支持 content-equivalence judgment (例如 content-addressed CAS 或 content-hash unique index)
- **Submit**: 同 (target_reference, intent_value) 的多次 Submit 是否 dedup, 由 resolver 决定 (resolver 收到第二次 intent 可以 accept、reject 为重复、或合并)
- **Resolve**: 同 proposal_ref 不能被 Resolve 多次 (一旦 resolved 就 final); channel 实现可拒绝重复 Resolve

### 4.7.2 Atomicity

每个 verb 调用是 atomic 的——要么完整 succeed (产出 reference ID / proposal_ref / outcome_ref / session handle), 要么完整 fail (返回 Exception)。**不会有 half-completed 状态**。

### 4.7.3 Eager ID, Lazy Value Materialization

- **Reference ID assignment 是 eager**: Save (以及任何隐式 Save 的 verb) 必须立刻返回 reference ID——即使是 compositional (`apply(...)`) 或 fresh (`create(...)`) reference, ID 在 verb 调用时就确定
- **Value bytes materialization 可以 lazy**: reference 指向的 value 的实际 compute / 物理存储不必在 Save / Submit 时完成——channel 可以延迟到 subscriber 真正读取时再触发 materialization
- 这两件事的 **解耦** 让 channel 可以低成本"声明"一个 reference, 高成本的 compute 按需触发——支撑了 lazy evaluation 风格的实现策略

### 4.7.4 No Forced Synchronization

L2.4 Resolution 已经在 substrate 层保证 "intent ≠ direct mutation"; L4 verbs 在此基础上**不允许跨 actor 强制 propagation**——例如:
- 一个 Submit 不能强制其它 actor 立刻看到 outcome (subscribers 自主 Subscribe 才看到)
- 一个 actor 不能"推"消息给另一个 actor 强制其反应 (废除 beta 时代讨论过的 "Stale/Fresh 强制传播" 这类机制)

要影响其它 actor, 唯一途径是 Submit 到那个 actor own 的 reference, 走它的 Resolve——它的自主决定。

### 4.7.5 Exposure Sovereignty

Resolver 可以拒绝外部 visibility 请求——具体地, Subscribe 也可被 resolver 限制:
- Subscribe 一个 reference 的请求, 在某些 channel 下可被该 reference 的 resolver 拒绝
- 拒绝本身是合法 Exception outcome (L1.11)
- Channel / resolver 自行决定 access policy——Protocol 不规定 "默认全开" 或 "默认全闭"

这是 L2.4 Resolution 在 read-side 的一种应用——Subscribe 可看作"read intent"; resolver 拒绝就是 read 被拒。

### 4.7.6 Exception Handling

任何 verb 调用都可能返回 **Exception outcome** (L1.2 + L1.11)——例如:
- `Subscribe(ref, begin: earliest, ...)` 在 in-memory channel 上合法 Exception (历史不可达)
- `Submit(ref, value, ...)` 当 ref 的 resolver 不存在或不响应时合法 Exception
- `Mount(...)` 当 channel 拒绝接纳此 actor 时合法 Exception

**Exception 是 first-class outcome**, 不是 error。返回 Exception 的 verb 调用本身仍然是 atomic + 完整的——只是 outcome 类型是 Exception 而不是 success。

---

## Cross-channel 操作

L4 normative **不规定** cross-channel verb——Subscribe 默认接受 channel-local reference; cross-channel 互操作 (例如读另一 channel 的 `schema_of_channel()`) 是 L5 pattern 或 application-level concern, 不进 L4。

---

## 与 substrate (L2) 和 vocabulary (L3) 的关系

L4 verbs 不引入新机制——它们都是 L2 substrate operations + L3 vocabulary 的 actor-facing 命名:

- **Save** ≈ 触发 L2.1 Naming Grammar 产生 reference ID + 让 L2.2 Immutable Value 落到 channel
- **Submit** ≈ 在 L2.3 Reference 上启动一次 L2.4 Resolution (intent 提交)
- **Resolve** ≈ 完成 L2.4 Resolution (产出 outcome)
- **Subscribe** ≈ 读 L2.3 Reference 的 binding history (走 channel 提供的 substrate read 能力)
- **Mount / Exit** ≈ Submit 的特化, 操作 channel 维护的 actor session reference

每个 verb 都在 L2 / L3 中有 mechanism / vocabulary 对应; L4 是给这些组合命名 + 加 verb-level contracts。

---

## 本层与上层 / 下层的边界

**与下层 (L1, L2, L3)**: 每个 verb 必须能用 L2 substrate operations + L3 vocabulary 严格表达, 进一步 trace 到 L1 axioms。L4 不引入新 substrate mechanism, 只为 substrate operations 命名 + 加 contracts。

**与上层 (L5)**: L4 **不引用** L5 patterns (例如 Materialized View / Event Log Task / Checkpoint/Restore / Reactive 等)。L4 verbs 描述"actor 能做什么 atomic 操作", 不描述"多个操作组合成什么 pattern"——后者是 L5 的事。

**与各实现**: L4 不规定 verb 的具体 API 形态 (sync / async / promise / stream / 等)、proposal_ref / session_handle 的具体 representation、cross-channel translation 等。这些是各实现 RFC 的事。
