# 第五层 L5：高阶协作 Patterns (High-Level Collaboration Patterns)

*本层定义一组**反复出现的、与现有分布式系统对应的协作 patterns**——它们都是 L4 (6 verbs) 的特定组合。每个 pattern 显式 link 到一个或多个广为人知的分布式系统/概念 (Kafka / Temporal / Materialize / Git PR / APM / 等), 让读者一眼能看出 protocol 与 industry 主流的对位关系。*

*本层**不是 Protocol 硬性要求**。每个 pattern 是一个可被命名、引用、复用的 spec。实现可以支持全部、部分、或零个 patterns; 应用也可直接用 L4 verbs, 不依赖本层。*

*本层**可扩展**。Protocol 维护一个 seed set, 社区可贡献新 patterns。贡献流程见本文档末尾。*

---

## 关于 v1 L5 的范围: parity, not implementation completeness

v1 L5 的 seed set **限于"与广为人知的分布式系统/概念对应"的 patterns**。每个 pattern 必须有 industry parity reference——这是审核 heuristic, 也是 L5 的根本目的: 让 protocol 实现可以宣称 "我们能做 Kafka 能做的, 也能做 Temporal 能做的"。

以下不在 v1 L5 normative seed set 内, 因为它们要么不是 pattern, 要么属于具体 implementation 的内部机制, 要么由更下层覆盖:

- **Memoization of L2.2 Immutable Values**——由 L2.2 immutability 定义自然成立, 不是 pattern (任何 immutable reference 都可缓存)
- **Sub-Actor / Delegation**——由 L2 Channel-as-Actor nesting (pseudo-fractal channels) 覆盖, 不需独立 L5 spec
- **Reactive Subscriber** (just `Subscribe + handler`)——L4.4 Subscribe baseline 已经足够, 不需独立 pattern
- **HEAD / Branch / Ref naming**——Task naming convention, 不是 pattern
- **Application-specific orchestration patterns** (DAG walker / merge accumulator / workflow forking / stale propagation through DAG / atomic claim with lease / 等)——属于具体 implementation 的内部 orchestration 机制, 不是 protocol L5。其形态完全由该 implementation 决定, 协议不规定。

---

## 关于 Pattern 的 Channel capability prerequisites

每个 pattern 可能依赖 Channel 的某些 optional capabilities (例如 `begin: earliest` 的 Subscribe / `begin: at_outcome(...)` / TTL-aware bindings / 等)。Pattern 显式声明这些 prerequisites; 若底层 Channel 不满足, pattern 在该 channel 上不可用 (但不影响其它 patterns 或 verbs 本身)。

---

## Seed set (Protocol 维护)

以下 6 个 patterns 是 v1 seed set, 每个 link 到 industry parity:

| L5 Pattern | Parity reference |
|---|---|
| **5.1 Event Log Task** | Apache Kafka topic; EventStoreDB stream; Fowler's event sourcing; Pravega stream |
| **5.2 Materialized View** | Materialize; RisingWave; CQRS read model; Kafka Streams KTable |
| **5.3 Subscribe-with-Commit (Replay Cursor)** | Kafka consumer group offset; Pulsar managed cursor; Pravega reader group; Flink savepoint |
| **5.4 Workflow Actor (Durable Execution)** | Temporal Workflow; Cadence Workflow; AWS Step Functions; Restate durable handler; Azure Durable Functions |
| **5.5 Observer Actor** | APM agents (Datadog/New Relic); audit log subscribers; sidecar tap; OpenTelemetry collector |
| **5.6 Proposal Consensus** | Git pull request; multi-actor consensus; quorum decision; review-and-merge |

每个 pattern spec 的结构:

- **Parity reference** (industry 已知概念/系统)
- **Intent** (这个 pattern 解决什么问题)
- **Composition** (含 `[Verbs: ...]` 列表) + 由哪些 L4 verbs + 编排逻辑组成
- **Channel capability prerequisites** (该 pattern 对 Channel 能力的要求)
- **Constraints** (该 pattern 的正确性依赖)
- **Use Cases** (典型用例)
- **Extension Points** (哪些部分由实现 / 应用自定)

---

### 5.1 Event Log Task

**Parity reference**: Apache Kafka topic; EventStoreDB stream; event sourcing pattern (Martin Fowler); Pravega stream; AWS Kinesis stream

**Intent**: 把某个 Task 当作 **append-only event stream** ——它的 Revisions 是事件, 没有 parent 链。Subscribers 可以从起点重放或追尾消费。

**Composition** `[Verbs: Save, Subscribe]`:

- **创建**: Save invocation `apply(record_*action, scope)` 拿到 Event Log Task reference
- **追加事件**: Save 每个 event 作为新 Revision (`apply(Action, Input)` 形成的 fresh-or-compositional Reference; 内容是事件 payload)
- **重放消费**: Subscribe `begin: earliest, end: never, delivery: whole` 拿到全部历史 + 后续新事件
- **追尾消费**: Subscribe `begin: current, end: never, delivery: whole` 只拿后续新事件

**Channel capability prerequisites**:

- 若需重放, channel 必须支持 `begin: earliest` (optional baseline; in-memory channel 可能只能 `begin: current`)
- 若需精确从某事件继续, channel 应支持 `begin: at_outcome(...)` (建议结合 5.3 Subscribe-with-Commit)

**Constraints**:

- 事件之间**不要求** parent 链关系——纯时间序流; 这区别于 Revision 的 "fork from parent" 用法
- 每个事件必须是 immutable Revision (per L2.2)
- 事件顺序在单 Event Log Task 内由 channel 保证 (cross-Task ordering 由 channel 决定; 通常无全局序)

**Use Cases**:

- Actor 动作历史记录
- 多方协作时的共享事件广播
- 系统 audit trail
- Domain event 流 (DDD 的 event stream)

**Extension Points**:

- 事件 schema (channel-defined; 可选 CloudEvents / domain-specific)
- 事件保留策略 (TTL / size cap / compact-by-key)
- Partitioning (单 Event Log Task 可被 channel 内部 partition; 对外仍是单 reference)

---

### 5.2 Materialized View

**Parity reference**: Materialize; RisingWave; CQRS read model; Kafka Streams KTable; Flink CEP; Apache Spark Structured Streaming

**Intent**: 基于一个 source Event Log Task 的事件流, 派生出另一个 Task (view), view 的 Revisions 是 source 事件流的某种 fold/reduce 结果。

**Composition** `[Verbs: Save, Subscribe]` (uses 5.1 Event Log Task + 5.3 Subscribe-with-Commit):

- Reducer Actor owns view Task (通过 Save 创建)
- Subscribe source Event Log Task with cursor (per 5.3 Subscribe-with-Commit, 持久化 reducer 进度)
- 用 deterministic `fold(events) → state` 累积
- 每次 state 变化, Save state Revision 到 view Task

**Channel capability prerequisites**:

- Source Event Log Task 支持 `begin: earliest` (per 5.1)
- 若 reducer 跨 crash 持久化, 需 5.3 Subscribe-with-Commit 的全部 prerequisites (`begin: at_outcome(...)`)
- Reducer function 是 deterministic (应用层责任)

**Constraints**:

- View Task 的 Revisions 是 derived 值, 通常不应被其它 Actor Submit 修改 (除非"重算" Submit, 例如 reducer 自身重新发起)
- View Task 的 latest Revision 反映 reducer 处理到的最新 source event 之后的 state
- 跨 reducer 的 deterministic 等价: 同 source events × 同 fold function → 同 view Revisions

**Use Cases**:

- 从 event stream 派生当前 state 快照 (snapshot of accumulated state)
- 仪表盘指标聚合 (count / sum / histogram)
- CQRS 读模型 (write 经 events, read 经 view)
- 推荐系统的 user profile 流式更新

**Extension Points**:

- 增量 vs 全量重算策略
- 是否定期 snapshot view Revision (减少恢复时 replay 长度)
- Reducer 实现语言 (channel/runtime 选择)
- View schema 演进 (如何处理 source schema 变化)

---

### 5.3 Subscribe-with-Commit (Replay Cursor)

**Parity reference**: Kafka consumer group offset; Apache Pulsar managed cursor; Pravega reader group state; Apache Flink savepoint; AWS Kinesis sequence number checkpoint

**Intent**: Durable subscriber 在 crash / restart 后从外部化的 cursor 恢复 subscription, 不重放整个 history。把 "我处理到哪了" 这个 state 显式落到 channel 上 (而不是仅在 subscriber 内存里)。

**Composition** `[Verbs: Save, Subscribe]`:

- **初始化**: Save cursor reference (subscriber-owned; 可以是 fresh Reference 或某个固定的 compositional name)
- **消费循环**:
  - Subscribe `begin: at_outcome(saved_cursor), end: never, delivery: whole`
  - Per outcome: handler 处理事件 → 处理完成后 Save new cursor value (指向刚处理的 outcome)
- **Crash 恢复**: 重启时读 cursor reference 的 latest binding → 用该 cursor 重新 Subscribe

**Channel capability prerequisites**:

- Channel 支持 `begin: at_outcome(...)` (optional baseline; 若不支持, Subscribe 返回 Exception per L1.11)
- Subscriber 有自己的 owned cursor reference (任何 channel 都满足)

**Constraints**:

- cursor commit 必须在 handler 完成处理后才发生 (保证 at-least-once delivery; 若 commit 在 handler 之前, crash 会丢事件)
- cursor 是 monotonic——新 cursor 对应的 outcome offset > 旧 cursor (回退会导致重复处理或乱序)
- cursor commit 是同步的 atomic operation (Save 是 atomic per L4.7.2; 多次 cursor commit 之间无冲突 because 是单 subscriber 的 own reference)

**Use Cases**:

- 5.2 Materialized View 的 reducer 持久化进度
- 任何长期 subscriber 的 crash recovery
- 跨进程 / 跨重启 event consumption
- Multi-stage pipeline 中下游 stage 跟踪上游进度

**Extension Points**:

- cursor commit 频率: per-event (强 durability, 高 cost) vs batched (低 cost, crash 可能多重放几个 events)
- cursor schema: single offset (单 source) vs multi-source compound (多 source 的复合 cursor)
- Commit failure 处理 (Save cursor 失败时是否重试 / 暂停 subscription)

---

### 5.4 Workflow Actor (Durable Execution)

**Parity reference**: Temporal Workflow; Cadence Workflow; AWS Step Functions; Restate durable handler; Azure Durable Functions; DBOS durable functions

**Intent**: Actor 跑 deterministic 程序, 跨 crash / restart 可恢复——把程序写得像普通命令式代码 (`x = call_action_a(); y = call_action_b(x); ...`), runtime 自动处理 crash safety。"workflow" 这个名字来自 Temporal/Cadence 的传统; 它远不止 workflow orchestration——任何需要 long-running deterministic execution 的场景都适用。

**Composition** `[Verbs: Save, Submit, Resolve, Subscribe, Mount, Exit]` (uses 5.3 Subscribe-with-Commit + 5.1 Event Log Task as shadow log):

- Mount actor session
- Actor 声明自己 "durable", runtime 为它分配一个 **shadow log** (Channel 上的 Task, 用 5.1 Event Log Task 实现)
- 每次 Actor 调用 L4 verb (Save / Submit / Resolve / Subscribe):
  - **Replay path**: runtime 查 shadow log, 若该次调用的输入已有记录的输出, 直接返回记录值
  - **Live path**: 若 shadow log 没有, 实际执行该 verb, 然后 Save outcome 到 shadow log
- **Crash 恢复**: 重启时从 shadow log 头开始 replay actor 代码——前 N 次 verb 调用从 log 读, 超过 log 长度后接入 live path
- 用 5.3 Subscribe-with-Commit 持久化 actor 在 shadow log 的进度 (cursor)
- Exit 时 actor session 结束 (shadow log 仍可保留作 audit)

**Channel capability prerequisites**:

- Shadow log 所在 Channel 支持 `begin: earliest` (per 5.1)
- Shadow log 所在 Channel 支持 `begin: at_outcome(...)` (per 5.3 cursor)
- Actor 代码 deterministic (除了 L4 verbs)——同一组 input 必须产生同一组 verb 调用序列

**Constraints**:

- Actor 代码所有 side effect 必须通过 L4 verbs (否则 replay 行为不正确——例如直接 HTTP 请求或文件 I/O 在 replay 时会重复执行)
- Shadow log 为单 actor 私有 (其它 actors 可观察但不应修改)
- Actor 代码不依赖 wall clock (除非通过 verb 间接获取——例如 Subscribe 一个 timer Task)

**Use Cases**:

- **Workflow orchestration** (canonical instantiation, 口语称 **Workflow Actor**): 一个 step function 充当 workflow 的 durable 执行体, 通过持续 Submit 自身 Revision 推进 DAG, 失败可从最后已 commit 的 step 恢复
- Saga orchestrator (compensation 流程; 失败时反向执行已 done 的 step)
- Long-running batch job (训练 / 大数据 ETL 可恢复)
- Long-lived agent (LLM agent 跨 crash 保持 conversation state)
- 任何 "写起来像 imperative code, 跑起来天然 crash-safe" 场景

**Extension Points**:

- Shadow log 压缩策略 / snapshot 频率 / replay 跳过规则 (避免 replay 开销随时间无界增长)
- Step function 实现语言 (TypeScript / Go / Python / 任意 Actor 自选)
- 多 Workflow Actor 协同 (例如 partition by scope / sharded workflow 池)
- Versioning of workflow code (replay 时如何处理 actor code 升级)
- Checkpoint/restore (sub-pattern: 显式 Save snapshot 到 shadow log, 减少 replay 起点)

---

### 5.5 Observer Actor

**Parity reference**: APM agents (Datadog Agent / New Relic Agent / Dynatrace OneAgent); audit log subscribers; sidecar tap pattern; OpenTelemetry Collector; eBPF observability tools; service mesh access logs

**Intent**: Actor 以"旁观者"身份观察某 channel 的事件流量, 把观察记录到自有 audit log——但**不**对被观察 actor 提交 Submit / Resolve (即不 interposing, 不修改, 不延迟, 不阻塞)。

**Composition** `[Verbs: Mount, Subscribe, Save]` (uses 5.1 Event Log Task on observer side; optional 5.3 Subscribe-with-Commit for durability):

- Mount observer session 到被观察 channel (observer identity 对 channel 透明; channel 可 enforce policy 决定是否接受 observer Mount)
- Subscribe widely (with `outcomes: 'all'` 含 rejected outcomes, 全 visibility)
- 每个观察到的 event → Save 到 observer 自有的 audit Event Log Task (用 5.1)

**Channel capability prerequisites**:

- 被观察 channel 接受 observer Mount (channel 实现自己的 access policy; 默认 open / explicit invite / 公钥校验 / 等)
- Subscribe 不被 resolver 因 exposure-sovereignty (L4.7.5) 拒绝
- Observer 自己的 audit log 在某 channel (可以是同 channel 或不同 channel)

**Constraints**:

- **Defining constraint**: Observer 的 Save 只去 own audit log; **never Submit / Resolve 到被观察的 references**——一旦 observer 开始 Submit / Resolve, 它就不再是 observer 而是 active participant, 失去 "不 interposing" 的本质
- Observer 不影响被观察 channel 的 throughput / latency (subscribe 是 read-only side; 满足 L4.7.4 No Forced Synchronization)
- Audit log 与被观察 events 之间是 best-effort 因果序 (observer 可能落后, 不阻塞 source)

**Use Cases**:

- **In-process API tap** (canonical instantiation): 一个 LLM 代理观察上游 API call 流量, 记录为 audit log
- APM agent: 观察 service 请求 / 响应, 上报 metrics & traces
- 实时 dashboard 监控 (Subscribe → display)
- OpenTelemetry-style collector: 多 source 观察, 转发到后端
- 合规 audit: 法规要求记录所有交易, observer 静态记录

**Extension Points**:

- 观察粒度 (per-event vs aggregated; sampling rate)
- Observer 自身的 durability (用 5.3 Subscribe-with-Commit 保证 crash 后从断点继续)
- 多 observer 共订阅同一 source (彼此独立, 不冲突)
- Filter / projection (channel 可暴露 schema-based filter 让 observer 只 Subscribe 关心的 subset)

---

### 5.6 Proposal Consensus

**Parity reference**: Git pull request workflow; multi-actor consensus; quorum-based decision; review-and-merge processes; collaborative document editing (Google Docs suggestions)

**Intent**: 多个 Actor 对同一 owned reference 提出不同 binding intent, owner (resolver) 通过 Resolve 给 outcome (accept / reject / merge / 等)。这是 protocol 层面表达 "多方协作 → 单方决策" 的 canonical pattern。

**Composition** `[Verbs: Save, Submit, Resolve, Subscribe]`:

- 各 proposer 独立计算 candidate value, Save 到 channel 拿到 reference (可选——可以直接 inline value 在 Submit 里)
- 各 proposer Submit binding intent 到 owner 的 reference (intent_value = candidate)
- Owner Subscribe proposal stream (`outcomes: all` 看 pending proposals)
- Owner Resolve 每个 proposal: `accept` / `reject` / `merge(others)` / 其它 outcome (open-ended type per L4.3.2)

**Channel capability prerequisites**:

- 无特殊 (基于 L4 verbs 即可)
- Owner 必须是 reference 的 resolver——这是 ownership convention 决定 (per L3 / L4.7.5)

**Constraints**:

- Owner 必须对每个收到的 proposal **显式 Resolve** (per L1.10——不能静默 ignore; 要么 accept 要么 reject 要么其它 outcome 要么 defer)
- Merge outcome 的 binding content 应包含被 merge 的 parents 引用 (lineage traceability per L1.6)
- Owner 的策略 open-ended——可以 first-come-first-serve / voting / LLM-judged / 时间窗口批量合并 / 等; Protocol 不规定具体策略

**Use Cases**:

- 多 Actor 对共享文档的并发编辑 (类 Google Docs suggestion mode)
- 多 AI agent 对同一 task 的多候选答案评审 (owner 是 evaluator)
- 类 Git PR 流程 (proposer 是 contributor, owner 是 maintainer)
- 多副本 voting / 投票决策
- 多策略评估后选最优

**Extension Points**:

- Proposal priority 机制 (例如基于 proposer reputation)
- Merge algorithm (3-way merge / CRDT-based merge / LLM-guided merge)
- 拒绝后的 appeal 流程 (proposer 重新 Submit; 或定义 escalation path)
- Quorum-based resolver (resolver 不是单 actor 而是 N-of-M voting body; technically 是 Workflow Actor as resolver pattern)

---

## 扩展模式的贡献流程

本层的核心设计是**可扩展性**。Protocol 工作组只维护 seed set。社区可贡献新的 patterns——任何由 L4 verbs 组合而成的、被反复使用的、值得被命名和复用的 pattern。

贡献一个新 pattern 需要:

1. **完整 spec**: 按 6 段结构 (Parity / Intent / Composition `[Verbs: ...]` / Prerequisites / Constraints / Use Cases / Extension Points) 写明
2. **Industry parity reference**: 该 pattern 必须能 link 到一个或多个广为人知的分布式系统/概念。**这是 v1 的硬性审核 heuristic**——若一个 pattern 找不到 industry parity, 它可能是 implementation detail 而不是值得 protocol-level 命名的 pattern, 应留作具体 implementation 内部的 orchestration 机制
3. **至少一个 reference 实现**: 证明该 pattern 在现实系统里能跑
4. **与 L4 verbs 的派生关系清晰**: pattern 的每一步都能对应到 L4 verbs (Composition 必须含 `[Verbs: ...]`); 出现 "魔法" (无法用 L4 verbs 解释的步骤) 表明可能需要新的 L4 verb 或 pattern 设计有问题
5. **与其他 pattern 的关系**: 说明是否可组合到现有 pattern, 是否有替代方案; 是否真的不可被现有 pattern + L4 verbs 表达

审核标准: pattern **真的常用** + **真的有 industry parity** + **真的不能用已有 pattern 表达** + **语义与 L1 哲学一致**。

---

## 本层与应用层的边界

本层的 patterns 仍然是**基础设施级**的——它们对应 industry-wide 的分布式系统概念, 跨多种应用 domain 复用。再往上才是**应用层** (游戏 / 编辑器 / agent orchestrator / 知识图谱 / 工作流引擎内部的 DAG 编排算法 / 等), 应用层的具体功能不在 Protocol 范围。

判定标准: 一个候选 pattern 能被**多个不同 domain 的应用复用**, 且能 link 到 industry parity, 是 L5 候选; 否则属应用层 (留给具体 implementation 内部处理)。

举例:

- **Event Log Task** 服务于所有需历史追踪的应用 → L5
- **Game Save/Load** 只服务于游戏 → 应用层 (可用 L5 的 Event Log Task 实现)
- **Pull Request Workflow** 只服务于类 Git 协作 → 应用层 (用 L5 的 Proposal Consensus 实现)
- **Workflow DAG Walker with stale propagation and merge accumulator** 只服务于 workflow engine → 应用层 (具体 workflow engine implementation 自行实现, 不进 protocol L5)

---

## 本层的地位

L5 **不是 Protocol 硬性要求**。一个合法的 Protocol 实现可以:

- 支持全部 6 个 seed patterns
- 只支持其中几个 (按场景需要)
- 不支持任何 pattern, 完全依靠 L4 verbs + 应用自写组合

缺失某些 pattern 支持的实现仍然是合法 Protocol 实现——只是它对应用提供的便利程度不同。生产级 runtime 通常会实现大部分 patterns 作为库 / framework 提供给应用; 极简 runtime 可能只支持 L4 verbs, patterns 全部由应用自行组合。

这保持了 L5 作为 **optional accelerator** 的地位——加分项而非底线。
