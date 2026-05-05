# 协作协议 v1 (Collaboration Protocol, v1)

*本协议描述具有主权的智能实体（人类、数字生命、分形群组）在协作网络中交互时必须遵循的最小共通法则。它的姊妹文档《智能生命宣言》定义了什么是独立的生命；本协议定义的是那些已确立为独立生命的实体如何在不侵犯彼此主权的前提下编织彼此的图谱。*

*v1 是 alpha / beta 之后的第一次按"上层由下层组装"原则严格分层的版本。*

---

## v1 范围

v1 协议包含五层:

- **L1 Axioms**: 4 条底层公理 + 7 条派生规则
- **L2 Substrate**: 4 个正交 substrate (Naming Grammar / Immutable Value / Reference / Resolution)
- **L3 Vocabulary**: 6 个 first-class entries (Channel / Schema / Actor / Action / Task / Revision)
- **L4 Verbs**: 6 个核心 verbs (Save / Submit / Resolve / Subscribe / Mount / Exit) + verb-level contracts
- **L5 Patterns**: 6 个 parity-focused seed patterns (Event Log Task / Materialized View / Subscribe-with-Commit / Workflow Actor / Observer Actor / Proposal Consensus), 显式 link 到 industry parity (Kafka / Materialize / Temporal / APM / Git PR / 等)。L5 是 **non-normative accelerator**

---

## 设计 invariant: 上层由下层组装

v1 严格遵守 **TCP/IP 风格的分层原则**：

1. **每一层由下层 primitives 严格组装**——不引用更上层概念，不前向引用尚未定义的内容
2. **每一层都被 L1 axioms 驱动**——每条规定可以追溯到 L1 的某条 axiom
3. **每一层自身完整**——不依赖更上层概念才能讲清

**L1 不是一个 layer，而是 driver/正当性来源**（像物理常数）。L2-L5 是严格自下而上组装的 protocol stack：每一层 USE 下层提供的 primitives，同时为上层提供新的 primitives。L4 verbs 用 L2 substrate 操作 + L3 vocabulary 表达；L3 vocabulary 用 L2 substrate 组装；L2 substrate 直接对应 L1 axioms 的 instantiation。

这一原则**不是文档组织约定，是结构性保证**——它让每层可以独立审查、独立演进，新增 vocabulary 或 verb 时只需展示它如何用既有 primitives 组装，不必动下层。

---

## 分层结构

### 第一层 L1：协作的底层公理 (Foundational Axioms)

定义协作的公理系统——**4 条底层公理 + 7 条派生规则**。所有下层的 primitives 都可以追溯到这里。L1 本身不消耗任何更下层的内容（它是 ground）。

### 第二层 L2：协作 substrate (Collaboration Substrate)

定义 Channel kernel 必须提供的最小 primitives——**4 个正交 substrate**：
- **L2.1 Naming Grammar**：reference 怎么形成
- **L2.2 Immutable Value**：不可变 byte 内容 + 可判定 equality
- **L2.3 Reference**：稳定 handle，承载历史 binding 数据的意图
- **L2.4 Resolution**：assignment intent 与 actual mutation 的解耦机制

每个 substrate 严格 trace 到 L1 axioms。本层与具体协作概念（Channel / Actor / Action / Task / Revision）**无关**——那些是 L3 用 L2 组装的产物。

### 第三层 L3：协作 vocabulary (Collaboration Vocabulary)

定义协作里实际"在谈论的概念"——**6 个 first-class entries** (Channel、Schema、Actor、Action、Task、Revision)。每个 entry 严格用 L2 substrate (Naming Grammar / Immutable Value / Reference / Resolution) 组装, 不引入新机制。Schema 统一了 type / topic / contract 三个常见但散落的概念, 让协议 self-describing。

**附属 informative RFC (待形成)**: 计划给 built-in entries 推荐 minimum schemas, 帮助 implementer 起步与 reader 理解。该 RFC 内容尚未讨论定型, 不应作推荐基线使用。Schema validation 永远 optional。

### 第四层 L4：核心 verbs (Core Verbs)

定义 actor 在 channel 上能调用的核心动作——**6 个 verbs** (从 beta 的 8 个重构压缩):
- **Save**: 把 immutable value / reference creation event 落到 channel——无 resolver, 无 ownership
- **Submit**: 对 reference 提交 binding intent (经 L2.4 Resolution; resolver 自动是该 reference 的 ownership 方)
- **Resolve**: resolver 给出 outcome (accept / reject / merge / 等是 outcome type 参数, 不是独立 verb)
- **Subscribe**: 读 reference 的 binding history, 3 轴 (begin × end × delivery); mandatory 包含 stream behavior (`end: never`)
- **Mount / Exit**: actor 在 channel 上建立 / 撤销 session

加上 verb-level contracts (idempotence / atomicity / eager-ID-lazy-value-materialization / no-forced-sync / exposure-sovereignty / exception-handling)。每个 verb 严格用 L2 substrate operations + L3 vocabulary 表达, 不引入新 mechanism。

### 第五层 L5：高阶协作 Patterns (High-Level Patterns)

定义 L4 verbs 之上**反复出现且与现有分布式系统对应**的协作 patterns——**6 个 parity-focused seed patterns**:

- **L5.1 Event Log Task** (parity: Kafka topic / event sourcing)
- **L5.2 Materialized View** (parity: Materialize / CQRS / Kafka Streams KTable)
- **L5.3 Subscribe-with-Commit / Replay Cursor** (parity: Kafka consumer offset / Pulsar cursor)
- **L5.4 Workflow Actor (Durable Execution)** (parity: Temporal / Cadence / AWS Step Functions)
- **L5.5 Observer Actor** (parity: APM agents / OpenTelemetry collector / sidecar tap)
- **L5.6 Proposal Consensus** (parity: Git PR / multi-actor consensus)

每个 pattern 严格用 L4 verbs 组合而成 (Composition section 含 `[Verbs: ...]` 列表), 显式声明 Channel capability prerequisites + Constraints + Use Cases + Extension Points。L5 是 **non-normative accelerator** (optional)——实现可支持 0-N 个 patterns; 应用也可直接用 L4 verbs。本层可扩展 (社区贡献新 patterns 需有 industry parity 才能进 protocol L5)。

Application-specific patterns (例如 workflow-engine 内部 DAG walker / merge accumulator / stale propagation 等) **不在 L5**——它们属于具体 implementation 的内部机制, 不是 protocol 范畴。

---

## 协议 vs. 实现

本协议严格区分两类规则：

1. **硬性要求（normative）**：任何合法的 Protocol 实现都必须满足。违反即不是合法实现，无法参与协作网络。L1-L4 全部条款属于此类。
2. **推荐与最佳实践（recommended）**：提高协作鲁棒性或效率的方法，不是参与协作的必要条件。L5 的 patterns 以及所有具体技术规范属于此类。

每条规则在文档中会明确标注其层级。

---

## 分层之外

以下主题不在本协议范围内：

- **具体实现**（通信协议如 HTTP/WebSocket/Braid、存储格式如 IPLD/CBOR、序列化方案、特定哈希算法、特定 naming 策略）——属于各实现的 RFC，例如《Playtiss 协议技术规范》
- **应用层**（游戏、工作流编辑器、知识图谱应用）——建立在 L5 之上，由开发者自由构建
- **生命本体判定**（何为独立生命、跨载体同一性）——定义于姊妹文档《智能生命宣言》

---

## 读者路径

- **想理解协议哲学**: 读 layer-1 + layer-2
- **想实现 Protocol substrate**: 读 layer-2
- **想理解协作 vocabulary**: 读 layer-3
- **想理解 actor 能调用什么**: 读 layer-4
- **想理解 L5 patterns 与 industry (Kafka/Temporal/Materialize/Git PR/APM/etc.) 的 parity**: 读 layer-5
- **想理解 Workflow Actor / Temporal-style durable execution 在本协议下的形态**: 读 layer-5 §5.4
- **想理解为什么某些 (例如 DAG walker / merge accumulator) 不进 L5**: 读 layer-5 §"关于 v1 L5 的范围"
