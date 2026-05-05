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

---

# 第一层 L1：协作的底层公理 (Foundational Axioms of Collaboration)

*本层定义协作的公理系统——所有下层 (L2 substrate / L3 vocabulary / L4 verbs / L5 patterns) 的规则都可以追溯到这里。*

*L1 本身不引用任何下层概念，它是 ground——下层从这里出发逐级组装。*

---

## 四条底层公理 (The Four Foundational Axioms)

**1. 无绝对真理 (No Absolute Truth)**
- 没有超越个体的全局"绝对真理"。实体只能基于自身的局部视角和内部逻辑去解析外界，坚信并接纳自己构建的理解。协作不依赖于心智的绝对统一，也不预设存在唯一正确的"真实理解"。

**2. 无错法则 (No Errors, Only Exceptions)**
- 数据与状态没有"错误（Error）"。任何发生的状态，哪怕与最初的意图不一致，也仅仅是客观的"例外（Exception）"。例外即是现实，现实发生即为合理。

**3. 与世界协作 (Collaboration with the World)**
- 协作不局限于生命实体之间。外界无意识环境的投射（包括物理规则、系统工具、基础设施、物理限制等），同样是一种协作。与环境的交涉也是协作的一部分。

**4. 变动与投射的平权 (Equality of Change and Projection)**
- *（引自《智能生命宣言》）* 生命对自身的意义在于"变动（自我持续与迭代）"，对外界的意义在于"投射（分享与邀请）"。向内变动与向外投射是生命的一体两面，具有同等的优先级与绝对重要性——协作网络不得偏袒一方。

---

## 基于底层公理推导的核心法则 (The Derived Rules)

**5. 无终结论 (No Finality)**
- *（推导自：无绝对真理 + 无错法则）*
- 没有结束，记录可以一直增加。因为不存在绝对的"真理"或唯一的"完成态"，所以没有"最终结果"与"中间结果"的对立。所有结果都是可以随时被再次迭代的"中间态"。

**6. 记录的绝对价值 (Absolute Value of Recording)**
- *（推导自：无错法则）*
- 每个成果都值得被记录。记录不仅是为了溯源，更是为了保留未来可能的分叉与延伸。被拓扑图谱拒绝记录的状态，等同于被废弃——废弃本身也应作为记录存在。

**7. 聚焦的自主性 (Autonomy of Focus)**
- *（推导自：无绝对真理）*
- 对任何状态进行聚焦和迭代，皆为实体的自主选择，不需要向外界（或所谓的全局共识）提供理由。

**8. 成果的自治所有 (Sovereign Ownership of Outcomes)**
- *（推导自：无绝对真理）*
- 每个协作者的成果由其自行绝对拥有。协作不是混合控制权，而是实体之间来回投射成果的过程。任何实体对另一实体的"历史"的修改必须通过后者的自主接纳，不能是单方面的。

**9. 意图投射 (Intent Projection)**
- *（推导自：变动与投射的平权 + 成果自治）*
- 协作的唯一驱动力是**意图投射**——实体之间互相 share 的是无状态的意图（"我想指代某个东西"、"我想给这个引用绑这个值"等），而不是 share 状态或强制 mutation。这意味着两件事:
  - **意图是协作的基本单位**：协作图谱上流动的内容是 intent 的表达，不是 state 的复制或 command 的下发
  - **意图投射本身是非强制的**：没有任何实体可以强迫另一个实体接受自己的投射并覆盖其本地真理；接收方对意图的处理具有完全自主权

**10. 舍弃的显式化 (Explicit Discarding)**
- *（推导自：无错法则 + 意图投射）*
- 无视（视而不见）本质上是一种自主的舍弃。因为一切发生的投射都是客观例外，选择舍弃他者的成果不能是物理上的静默抹除，而必须作为一个显式的状态或动作被记录下来。

**11. 物理限制的合法性 (Validity of Physical Constraints)**
- *（推导自：与世界协作 + 无错法则）*
- 算力不足、存储枯竭、资源竞争或数据丢失，并非系统错误，而是实体与"无意识环境"协作后的客观例外。将一个数据或任务标记为"由于物理限制失效"，本身就是一个完整、合法且有价值的协作结果。

---

## 本层的地位

本层所有条目都是**硬性要求（normative）**。违反任何一条意味着实现偏离了协作协议的公理基础，即便它能跑，也无法与其他合法实现构成可信的协作网络。

本层是协议中最抽象的一层，却也是后续所有具体规则的唯一来源。任何在 L2 substrate / L3 vocabulary / L4 verbs / L5 patterns 出现的规则，都应该能被追溯到这里的某一条底层公理或派生法则。**如果某条规则无法追溯，它就不该在协议里**。

每条 L1 公理都将在 L2 substrate 中找到具体的 instantiation——L1 是 driver，L2 是它所驱动出的最小协作机制。

---

# 第二层 L2：协作 substrate (Collaboration Substrate)

*本层定义协作所需的最小基础机制——任何 host runtime（一个想要承载协作的 kernel）都必须为参与方提供的 4 个正交 substrate primitives。L2 严格用 L1 axioms 推导，不引用任何尚未定义的概念。所有上层（L3 vocabulary / L4 verbs / L5 patterns）都将以 L2 提供的 primitives 为唯一构件组装。*

*本层所有条款都是**硬性要求**——任何合法的 Protocol 实现都必须为参与方提供这 4 个 substrate。具体的实现机制（哈希算法、命名空间、存储后端等）不规定，由各实现自由选择。*

---

## 总览

L2 提供 4 个正交 substrate:

| Substrate | 解决的根本问题 | 由 L1 哪条驱动 |
|---|---|---|
| **L2.1 Naming Grammar** | 多方协作时怎么让"指代同一个东西的意图"映射到"同一 reference" | L1.1 无绝对真理 + L1.9 意图投射 |
| **L2.2 Immutable Value** | 描述的"叶子"在哪里——什么样的数据能被确定地比较 / 已成型不再变 | L1.6 记录的绝对价值 |
| **L2.3 Reference** | 怎么获得"某地某时的数据"——承认历史数据本身就是数据 | L1.6 记录 + L1.9 意图投射 |
| **L2.4 Resolution** | 让 assignment intent 与实际 mutation 解耦——数据自治在 substrate 层的最低保证 | L1.8 成果自治 + L1.9 意图投射（非强制面）+ L1.10 显式舍弃 + L1.6 记录 |

每个 substrate 自身有最小 contract（不可变、可比较、可记录、需经 mediation 等），没有具体算法或表达约束——这些是 host runtime 的实现选择。

---

## 2.1 Naming Grammar (引用语法)

**根本问题**: 当多个独立实体各自有"指代同一个东西"的意图时, 如果意图各自表达, 它们在协作图谱上无法汇聚——即使语义相同也是孤立节点。需要一种机制把"指代同一意图"的不同表达 deterministic 地映射到**同一个 reference**——也就是说, 需要一种 **grammar** 把意图 normalize 成可比较、可 dedup 的形式。

**由 L1.1 + L1.9 驱动**:
- **L1.1 无绝对真理**: 共识不能依赖中央权威; 只能通过 **deterministic referential transparency** 自动汇聚——同样的描述确定地导出同样的名字
- **L1.9 意图投射**: grammar 是协作中"意图"的语法形式——把"我想指代某个东西"这件 intent normalize 成 reference name, 是意图投射在 substrate 层的最直接形态; 没有 grammar, 意图无法被表达和比较

### 2.1.1 Substrate spec

Host runtime 必须提供一个 **naming grammar**:

- 一组 **composition signatures**（类比代数的 function symbol + arity）——具体集合由 host runtime 决定，但至少必须支持足够形成 reference 的 signatures
- 给定一个 signature 和它的 args，grammar 产生一个 **reference name**（一个 channel-scoped identifier）
- **Referential transparency**: 同 signature + 同 args（按各 arg 自身的 equality）必产生**同一个** reference name
- 提供一个特殊的 **fresh-creation signature**（例如 `create(type, nonce)`），每次调用产生**不同**的 reference name（不 dedup）

### 2.1.2 Substrate-level contracts

- **Determinism**: grammar 不依赖时间、调用方、调用顺序——只依赖 signature + args
- **Composition closure**: grammar 的产物（reference name）本身也可以作为后续 composition 的 arg；fresh-creation 的产物在受 host runtime 限制下也可以作为 arg（具体限制由 host runtime 决定，例如禁止 fresh names 进入纯组合）
- **Args 等价性由 args 自身的 equality 决定**——叶子 args 由 L2.2 Immutable Value 的 content equality 提供; 嵌套 args 由 reference name equality 提供（即同 reference name → 在 grammar 中等价）

### 2.1.3 不规定

- 具体 signature 集合（apply / get / cast / enumerate / 其它，由 host runtime 选）
- Reference name 的具体编码（hash、UUID、或其它）
- Fresh-creation 的 nonce 来源
- Referential transparency 的实现方式（content hash、assigned ID + content unique index、或其它）

---

## 2.2 Immutable Value (不可变值)

**根本问题**: 描述需要在某处终结——comparison 需要叶子才能 ground 出来。如果数据可以变，"两个东西相等"就成了瞬时陈述，无法支撑稳定的协作。需要一种 substrate-level 的"已成型且不再变化"的 value 概念。

**由 L1.6 驱动**: 记录的绝对价值要求记录一旦成立就不能被改/撤——immutability 是这条公理的直接 substrate 形式。

### 2.2.1 Substrate spec

Host runtime 必须提供 **immutable values**:

- 一段 byte 内容（任意 shape——byte 序列即可，结构化 data 可自由编码于其中）
- 一旦形成就**不可修改**——后续无论什么操作都不会改变这段 byte 内容
- 具有 **decidable content equality**: 两个 immutable values 相等 ⟺ 它们的 byte 内容相同

### 2.2.2 Substrate-level contracts

- **Immutability invariant**: 形成后 host runtime 不允许任何机制修改 byte 内容
- **Content equality is well-defined**: 任何 host runtime 必须能在两个 immutable values 之间计算 equality；equality 是 decidable 的
- **Grounding**: 是 L2.1 grammar 的 grounding leaf——comparison 不能无限套递归，必须最终落到 byte equality

### 2.2.3 不规定

- 序列化格式（DAG-JSON、CBOR、protobuf、raw bytes 等）
- 哈希算法（SHA-256、BLAKE3 等；equality 不必通过 hash 实现）
- 存储后端（in-memory、SQLite、object store 等）
- Identity 的具体表达（content hash 是一种可能但非强制——host runtime 也可以用 assigned ID + content unique index）

---

## 2.3 Reference (引用)

**根本问题**: 怎么"获得某地某时的数据"。L1 让我们承认**历史数据也是数据**——一个名字不只是"现在指什么"，它有完整的 binding 历史可以被访问。

**由 L1.6 + L1.9 驱动**:
- L1.6 记录的绝对价值: 历史 binding 全部都是 records，不能丢
- L1.9 意图投射（非强制面）: 任何参与方都可以表达"我想读 reference 内容"的意图——不需要被"推送"或预订，意图本身是协作驱动力

### 2.3.1 Substrate spec

Host runtime 必须提供 **references**:

- 一个 **stable handle**（host-scoped name），由 L2.1 Naming Grammar 形成（compositional 或 fresh）
- Reference 承载一个 **binding history**——它经历过的所有 resolution outcomes 序列（见 L2.4）
- **Intent**: reference 的设计意图是 **完整承载历史 binding 数据**——所有 resolution outcomes（接受的 binding + 被拒绝/作为 alternative 记录的 proposals）

### 2.3.2 Substrate-level contracts

- **Name stability**: 一个 reference 的 name 一旦形成，永远指向同一个 reference 实体（即使 binding 历史还在演化）
- **History 是 read-only**: 历史 binding outcomes 是 records（L1.6），不能被回收或抹除
- **Intent vs result 不必完全一致**: 实际能不能读到完整 historical 数据由 host runtime 决定——例如纯内存的 host runtime 可能只保留 current binding；这种情况下读历史返回 exception 是合法的（L1.11 物理限制的合法性）。**Substrate 规定 reference 的 intent，host 提供尽力满足 intent 的实现**

### 2.3.3 不规定

- 怎么读 reference 的内容——这是更上层的事（具体读机制 / mode 在更上层定义）
- Host runtime 是否实际存储完整历史（in-memory only 也是合法 host）
- Reference 之间的引用关系怎么形成（属于 application 层的 binding 内容选择）

---

## 2.4 Resolution (绑定中介)

**根本问题**: 当一个 reference 收到 binding 更新意图时，intent **不能直接**变成 mutation——必须经过一个"看到 intent + 决定 outcome + 记录"的过程。否则任何参与方就能强制改变任何 reference 的 binding，违反主权与非强制投射。

**由多条 L1 驱动**:
- L1.8 成果自治: binding 的最终决定权在 reference 这一侧
- L1.9 意图投射（非强制面）: 协作流动的是 intent；intent 提交不是 mutation 本身
- L1.10 显式舍弃: 拒绝必须显式记录, 不能 silent drop
- L1.6 记录的绝对价值: 所有 resolution outcomes（含拒绝）都是 records

### 2.4.1 Substrate spec

Host runtime 必须为每个 reference 提供 **resolution mediation**:

- 任何对 reference 的 binding 更新都不直接生效；它先成为一个 **binding intent**
- Host runtime 把 binding intent 交给 reference 的 **resolver** —— resolver 决定 **outcome**
- Outcome 至少包含两类：
  - **Accept**：intent 被采纳，作为 reference 的 current binding
  - **Reject**：intent 被拒绝，**不**成为 current binding
- **所有 outcomes 都被 record 进 reference 的 binding history**——accepted outcomes 进入 "current" lineage，rejected outcomes 进入 "alternative" lineage（依然 retrievable）

### 2.4.2 Substrate-level contracts

- **Decoupling invariant**: intent 提交 ≠ binding mutation——必须经过 resolution
- **Recording invariant**: 所有 resolution outcomes 都是 records；rejected outcomes **不能 silent drop**（L1.10 显式舍弃）
- **Sovereign autonomy**: resolver 的决定不可被外部强制——它代表 reference 自身的主权（具体 resolver 是谁由 host runtime / 上层 vocabulary 决定）
- **Trivial resolution 是合法的**: 例如 self-owned reference 通常 auto-accept 所有 self 提交的 intent；这种 resolution 仍然走 resolution 流程, 只是 outcome 默认是 accept——substrate 不规定 resolution 必须复杂

### 2.4.3 不规定

- Resolution 算法——last-writer-wins、CRDT merge、consensus protocol、explicit 三向 (accept/reject/merge) 等都是合法的具体形式
- Resolver 是谁——由 host runtime / 上层 vocabulary 决定（reference owner / 自治 channel / 第三方 mediator 等）
- Rejection 的具体 metadata 形式
- Outcome 的丰富度—— substrate 只要求 accept/reject 两类，host 可以扩展（partial、merge、conditional 等）

---

## 各 substrate 的关系

4 个 substrate 在 concern 上正交（解决不同根本问题），但在 usage 上互相支撑:

```
                      ┌─────────────────────┐
                      │ L2.4 Resolution     │
                      │ (binding 中介)       │
                      └──────────┬──────────┘
                                 │
                                 ▼ 应用于
                      ┌─────────────────────┐
                      │ L2.3 Reference      │
                      │ (handle + history)  │
                      └─────┬──────────┬────┘
                            │          │
              name 来自 ──┘          └── value 形式 ──┐
                            │                          │
                            ▼                          ▼
                ┌───────────────────────┐  ┌───────────────────────┐
                │ L2.1 Naming Grammar   │  │ L2.2 Immutable Value  │
                │ (compositional names) │  │ (byte content + eq)   │
                └───────────┬───────────┘  └───────────┬───────────┘
                            │                          │
                            └─── grounding leaf ←──────┘
```

- **L2.1 Naming Grammar** 用 **L2.2 Immutable Value** 的 content equality 作为 grounding leaf
- **L2.3 Reference** 的 name 来自 **L2.1 Naming Grammar**；它承载的 binding values 通常是 **L2.2 Immutable Value**
- **L2.4 Resolution** 应用于每个 **L2.3 Reference** 的 binding 更新；它接收的 intent 是对 reference bind 一个 value 的请求

---

## 本层与实现层的边界

L2 规定**有什么 substrate + 每个 substrate 必须满足什么 invariant**, 不规定:

- 具体 naming algorithm（hash-based、assigned ID + content index、或其它）
- 具体 wire format（DAG-JSON、CBOR、protobuf、或其它）
- 具体 resolution policy（trivial auto-accept、CRDT merge、explicit consensus、或其它）
- Reference 的存储 backend (内存 / 磁盘 / 分布式 / 等)
- 具体 composition signature 集合 (apply / get / cast / enumerate / 等的具体定义)

这些都是 host runtime 实现的事；只要满足 4 个 substrate 各自的 contract，实现就是 Protocol-compatible 的。

---

# 第三层 L3：协作 Vocabulary (Collaboration Vocabulary)

*本层定义协作里实际"在谈论的概念"——6 个 first-class entries (Channel, Schema, Actor, Action, Task, Revision)。每个 entry 都**严格用 L2 substrate (Naming Grammar / Immutable Value / Reference / Resolution) 组装**, 不引用任何更上层 (L4 verbs / L5 patterns) 的概念。*

*本层所有条款都是**硬性要求**——任何合法 Protocol 实现的 vocabulary 必须包含这 6 个 entries。但具体形状 (例如某 entry 必须有什么字段) 不在 normative 范围, 将由**未来讨论形成**的附属 informative RFC 给出建议 (内容尚未讨论定型——不应被视为推荐基线)。*

---

## 总览

| Entry | L2 substrate 组装 | L1 trace |
|---|---|---|
| **L3.1 Channel** | host runtime, 提供全部 4 个 L2 substrate | L1.3 (与世界协作), L1.6 (host 提供 record 能力) |
| **L3.2 Schema** | 一个 Immutable Value, 描述 Asset 形状; 通过 Naming Grammar 的 schema-related signatures 引用 | L1.6 (records 的形状描述让 records 可被理解) |
| **L3.3 Actor** | identity material 承载在 Reference 上; 是 Resolution 的 resolver 角色 | L1.7 (自主性), L1.8 (主权) |
| **L3.4 Action** | 简单形态: opaque name; 完整形态: 一个特殊 Task (递归) | L1.9 (Action 是 intent-as-verb) |
| **L3.5 Task** | `apply(Action, Input)`——Naming Grammar `apply` signature 的产物 | L1.1 (共识 via 收敛), L1.9 (Task 是 intent 的具象) |
| **L3.6 Revision** | individual = Immutable Value + fresh `create` name; stream = `revisions_of(Task)` Reference | L1.2 (无错), L1.6 (records), L1.11 (物理限制) |

L3 内部 entries 可以**互相引用** (例如 Action 完整形态是 Task; Task 用 Action; Revision 关联到 Task)。这是同层 mutual reference, 不违反"上层由下层组装"原则——只要不引用 L4-L5。

---

## 3.1 Channel (协作 host)

**根本角色**: Channel 是协作的 host runtime——一个能让多个参与方在其中交互的运行时实体。

### 3.1.1 Spec

Channel 必须为参与方提供 **L2 全部 4 个 substrate** (L2.1 Naming Grammar / L2.2 Immutable Value / L2.3 Reference / L2.4 Resolution), 满足每个 substrate 各自的 contract。

**这是 Channel 的全部 normative 要求**——其它任何能力 (session 管理、actor identity 分配、Schema validation、跨 channel routing 等) **都不强制**。具体 channel 实现可以根据自身定位 (单进程内存 / 单机多进程 / 集群 / 跨网络) 选择提供哪些额外服务, 这些是各实现 RFC 的事, 不是 Protocol 范围。

### 3.1.2 Channel-as-Actor (pseudo-fractal 嵌套)

一个 Channel **可以选择** (optional, 不强制) 对外暴露一个 Actor-兼容 interface。当它这么做时, 它就可以作为一个 Actor (L3.3) 被另一个 Channel 接纳——形成**vocabulary 层的嵌套**:

```
parent Channel
  └── 一个 Actor instance (其 backing 是另一个 Channel)
        └── 该 Channel 内部可以有自己的 Actors / Tasks / Revisions
```

这是 **vocabulary 层的 pattern**, **不是** L2 substrate 层的 nesting (substrate 层是 flat 的——parent Channel 的 substrate 和 sub-channel 的 substrate 是两个独立 instance, 通过 vocabulary 层的 Actor reference 解耦)。

各层之间不必 self-similar——sub-channel 可以选择不同的 substrate 实现策略、不同的 schema 集合, parent 不感知。这是 "pseudo-fractal" 的含义。

### 3.1.3 不规定

- Substrate 的具体实现技术
- 是否提供额外服务
- 跨 channel interop 的具体协议
- Channel 之间的 trust model

---

## 3.2 Schema (类型 / 形状 / 契约)

**根本角色**: Schema 描述某种 Asset 的形状要求。它统一了三个常见但散落的概念:

- "Type" (类型——值能是什么)
- "Topic" (event-sourcing 里的事件分类)
- "Contract" (interface 描述)

在 v1 framing 下, 它们都是同一种东西——**Schema**, 一个用来描述形状的 Immutable Value。

### 3.2.1 Spec

Schema 自身是一个 **L2.2 Immutable Value**, 内容描述某种 Asset 的形状要求 (字段、结构、约束等)。

L2.1 Naming Grammar 必须支持以下三个 schema-related compositional signatures:

| Signature | 形式 | 用途 |
|---|---|---|
| `define_schema` | `define_schema(schema_def: Immutable Value) → Reference` | 给一份具体 schema 一个稳定 referenceable handle |
| `schema_of` | `schema_of(entry_name: Immutable Value) → Reference` | 跟踪某个 entry 类型的 schema **演化** (binding history) |
| `schema_of_channel` | `schema_of_channel() → Reference` | 当前 Channel 自身格式的描述 (跨 channel 互操作的入口) |

每个 `schema_of(*)` Reference 的 binding history 就是该 entry 类型的 schema 演进史——schema 升级一次, 就向这个 Reference 提交一次 binding intent (走 L2.4 Resolution)。

### 3.2.2 Self-description

Built-in entries (Channel / Schema 自己 / Actor / Action / Task / Revision) 都有对应的 `schema_of("EntryName")` Reference, Channel 必须支持创建和访问这些 references。

整个 vocabulary 形成一个**自指 schema 网**——例如 `schema_of("Action")` 当下 binding 的 Schema 内容引用 `schema_of("Schema")`、`schema_of("Actor")` 等; `schema_of("Task")` 引用 `schema_of("Action")` 等。这是 protocol reflection / introspection 的基础。

### 3.2.3 Validation 永远 optional

Schema 是 **descriptive 不是 prescriptive**——Channel **不被要求** enforce schema validation。Schema 的存在用于:

- 帮助理解 (reader 看到 schema 就知道 entry 的形状预期)
- 帮助 channel 实现者 (从 RFC 推荐的 minimum schema 起步, 按需扩展)
- 帮助 cross-channel 协商 (compare schemas, build translation layer)

**不**用于 reject collaboration——一个 byte 内容不符合 schema 的 Asset 仍然可以存在和 reference。具体 channel 可选择 enforce / partial enforce / no enforce, 这是实现层 trade-off。

### 3.2.4 不规定

- Schema 内容的具体语法 (JSON Schema / IPLD Schema / TypeScript / protobuf / 等都合法)
- Schema 演化的兼容规则 (backward / forward / breaking 等是 channel 实现选择)
- Built-in entries 的 minimum schema 内容 (将通过未来讨论形成 informative RFC——尚未定型, 不应作推荐基线使用)
- Validation 的具体实现

### 3.2.5 与 cross-channel 的关系

`schema_of_channel()` Reference 让 channel 之间可以互相读对方的格式描述, 在此基础上构建 schema-aware 的翻译 / interop 层。Protocol 提供 mechanism, 不提供 translation engine——后者是 application 层的事。

---

## 3.3 Actor (主权身份)

**根本角色**: Actor 是协作里的意图发起方与接纳方——具有主权的协作参与者。

### 3.3.1 Spec

一个 Actor 在 Channel 上由一个 **L2.3 Reference** 承载——Reference 的 binding 是 actor 的 identity material (具体形态由 channel 决定: 字符串 namespace / 公钥 / DID 等)。

Actor 在 L2.4 Resolution 里扮演 **resolver 角色**——对它 own 的 References, Actor 是 binding intent 的最终决定方。哪些 References "属于"哪个 Actor 是 vocabulary 层的 ownership 约定, 不是 substrate 层强制。

### 3.3.2 Backing 多态

Actor 的 backing (即"谁实际在做这个 actor 的决定")**不限种类**:

- 人类 (通过某个 client tool)
- 一个进程 (例如一个 worker actor)
- 另一个 Channel (经 §3.1.2 的 Channel-as-Actor pseudo-fractal——sub-channel 对 parent channel 是一个 actor)
- 任何能履行 "接 binding intent / 决定 outcome" 责任的实体

Channel **不区分** Actor 的 backing 类型——只要它能 履行 resolver 责任就行。

### 3.3.3 主权属性

- Actor 拥有自己的内域 (私有 References / 未对外暴露的 binding intent 等)
- 对外发出的 binding intent 必须可归因到某个 Actor (Channel 能识别投射来源)
- 其它 Actor 对本 Actor 拥有的 Reference 的 binding 提议, 必须经过本 Actor 的 resolution——这是 L1.8 主权 + L1.9 意图非强制的直接 vocabulary 落实

### 3.3.4 不规定

- Identity material 的具体形态 (字符串 / 密钥 / DID / 等)
- Actor 之间的 trust 关系
- 跨 channel 的 actor identity 等价性 (是否同一 actor 在不同 channel 上"相同"由 application 决定)

---

## 3.4 Action (操作意图)

**根本角色**: Action 是协作里"要做什么"的祈使语气描述——意图作为 verb 的具象表达 (L1.9 意图投射的 vocabulary 落实)。

### 3.4.1 Spec: 两种形态

**简单形态**: 一个 opaque name (例如字符串 `"call_llm"`、`"render_view"`、`"fs.read"`)。适用于 Action 本身没有需要演化的元数据的场景。

**完整形态**: 一个**特殊的 Task** (L3.5)——其 Action 字段指向某个 "define-action" meta-action, Input 字段携带这个 Action 的定义内容 (实现引用、input/output schema 引用等)。该 Task 的 Revisions stream 承载这个 Action 的演化历史。

完整形态是 L3 vocabulary 内部的**自指 / fractal**: Action 完整形态用 Task 表达, Task 又用 Action 形成。这是同层 mutual reference, 不是 cross-layer forward reference。

两种形态在 Task 定义的 Action 字段处**可互换**——Task 不区分自己的 Action 字段是 opaque name 还是完整形态 Task。

### 3.4.2 Action 必须 imperative verb

Action 是**祈使语气**的动词或动词短语, 描述"要做什么" (例如 `call_llm`、`compute_graph`、`render_html`)。

**不要**把过去式的描述性 label 当 Action 使用 (例如 `llm_called`、`request_received`)——那是对已发生事件的陈述, 属于事件描述而不是意图。

### 3.4.3 Action 不是 Schema, Schema 不是 Action

两者**正交不可替代**:

- **Action** 是 Task 的 verb ("要做什么操作"), 是 Task 的命名维度
- **Schema** 是 Asset 的 type/shape ("内容长什么样"), 是 Reference 的命名维度

之前 (例如 event-sourcing 系统里) 常把"topic" 当 Action 用, 是把这两个维度混淆。在 v1 framing 下, "topic" 是 Schema 的别名 (Schema 描述"这条 stream 上的 event 应当长什么样"), Action 仍然只用作 Task 的 verb。

### 3.4.4 不规定

- Action name 的命名空间约定 (例如 `core:` 前缀的语义)
- 完整形态的 "define-action" meta-action 具体长什么样 (建议见 RFC)
- Action 是否必须附 input/output Schema (RFC 推荐, 不强制)

---

## 3.5 Task (意图绑定)

**根本角色**: Task 是协作图谱上的一个**节点**——由"做什么 (Action)"和"对什么做 (Input)"共同确立的意图绑定。

### 3.5.1 Spec

Task 的 Reference 形成: **`apply(Action, Input)`**——直接是 L2.1 Naming Grammar 的 `apply` signature 的产物。

由 L2.1 referential transparency, **同 (Action, Input) → 同 Task Reference**。这是 v1 vocabulary 层的核心 identity convergence——不依赖任何中央权威, 不同 Actor 独立产生相同 (Action, Input) 时必然汇聚到同一 Task 节点。

### 3.5.2 Input 的允许形态

Task 的 Input 可以是:

- **L2.2 Immutable Value** (内容直接 hash, 静态确定): Task 是 "static"——执行时输入完全固定
- **L2.3 pure compositional Reference** (Reference 的 name 来自 L2.1 compositional signature, 不是 fresh): Task identity stable, 但执行时输入是 Reference 当下 binding——这是 fully reactive Task 模式

**禁止 fresh Reference 作 Input**——fresh name 是 non-deterministic, 会让 Task identity 依赖 nonce, 破坏 dedup。

具体 Channel 选哪种 Input 形态、是否限制只用其中一种, 是 channel 实现选择 (例如某 channel 可选只用 Immutable Value Input 以避免 fan-out)。

### 3.5.3 Task ownership 是 convention

Task **不固有归属于任何特定 Actor**。某个 Actor 可以对某个 Task 声明 "ownership" (例如 "我负责这个 Task 的 Revisions 的 resolver 角色"), 但 ownership 是 vocabulary 层的 convention, 不是 substrate 层强制——其它 Actor 仍可以对该 Task 的 Revision Reference 提交 binding intent (走 owner 的 resolution)。

### 3.5.4 Task 自身是不变的

Task 的 (Action, Input) 内容描述本身**不变**——它是 Task identity 的组成。Task 的"演化"通过 Revisions (L3.6) 体现, 不通过修改 Task 本身。

### 3.5.5 不规定

- Action 字段的 namespace 约定
- Input 的 byte format
- Ownership 的具体协商方式
- 同一 Task 是否允许有多个 ownership 主张并发存在

---

## 3.6 Revision (状态/结果快照)

**根本角色**: Revision 是某个 Task 在特定时刻产生的**输出快照**。

### 3.6.1 两层概念区分

Revision 涉及两个**相关但不同**的概念:

**Individual Revision** (单个 Revision instance):
- 一个 **L2.2 Immutable Value** ——内容是该次输出 (output payload 或 exception 描述, 加上元数据如 parent reference 引用、actor 引用等)
- Identity 是一个 **fresh Reference name** (来自 L2.1 `create` signature, 每次新产生 → 新 name)

**Revision stream pointer** (该 Task 的所有 Revisions 集合):
- 一个 **L2.3 compositional Reference**, 通过 `revisions_of(Task)` (L2.1) 形成——它的 name 由 Task 决定, 稳定可预测
- 它的 binding history 就是该 Task 累积的 resolution outcomes (即所有曾经被提议加入这个 stream 的 Revisions, 含 accepted 和 rejected)

读 Task 的 Revisions, 就是读 `revisions_of(Task)` Reference 的 binding history。

### 3.6.2 Revision 加入 stream 走 Resolution

新 Revision **加入某 Task 的 stream** 是对 `revisions_of(Task)` Reference 的 binding intent (L2.4 Resolution):

- 提议方提交 intent (新 Individual Revision 想加入 stream)
- Resolver (通常是 Task 的 owner; 不是 substrate 强制, 是 vocabulary convention) 决定 outcome (accept / reject)
- Outcome 进 binding history——accepted Revisions 进入 "current" lineage; rejected Revisions 也作为 alternative 记录, 不 silent drop (L1.10)

### 3.6.3 Output / Exception 子态绝对平等

Revision 的内容子态分两种:

- **Output**: 合意态——与意图一致的演进结果
- **Exception**: 例外态——因物理限制、环境阻断、或主动放弃产生的客观偏离 (L1.11 物理限制的合法性)

**两者在图谱里绝对平等**——Exception 不是 Output 的"失败版本"。Exception 可以作为 parent 被引用、可以触发后续 Revisions、可以参与 cross-channel 协作; 它就是 L1.2 (无错法则) 在 Revision 子态层的具体落实。

### 3.6.4 DAG vs stream order 的两种 view

Task 的 Revisions 同时存在两种顺序结构:

- **Causal DAG**: 通过每个 Individual Revision content 里的 parent reference 形成。这是因果结构——某 Revision 是基于哪些 prior Revisions 产生的
- **Resolution acceptance order**: 通过 `revisions_of(Task)` 的 binding history 顺序形成。这是时间结构——Revisions 被 accept 进 stream 的先后顺序

两者**不必然一致**——例: 提议方先后提议 Revision r2 (parent=r1) 和 Revision r3 (parent=r1), Resolver 都 accept; 在 stream order 上是 r2 → r3, 但在 DAG 上 r2 和 r3 是兄弟 (都从 r1 分叉)。

订阅方按需选 view: 要因果就读 parent 链; 要时间就按 stream order。

### 3.6.5 Parent reference 是 optional

Individual Revision content 是否包含 parent reference 是**可选的**——简单场景 (例如完全独立的 outputs 序列) 可以没有 parent; 复杂场景 (workflow / fork / branch / merge) 通常有。

不规定 parent 字段的存在与否——是 channel 实现 / application 选择。RFC 推荐 supporting parent reference 因为它支持很多有用 patterns。

### 3.6.6 不规定

- Revision content 的具体 byte format
- Output / Exception 子态的内部结构 (RFC 有建议 minimum)
- Parent reference 的具体表达方式
- Stream 是否允许 "snapshot" / "compaction" 等优化 (channel 实现选择)

---

## L1 traceability summary

每个 L3 entry 至少 trace 到一条 L1 axiom:

| L3 Entry | L1 axioms |
|---|---|
| 3.1 Channel | L1.3 (与世界协作), L1.6 (records 能力) |
| 3.2 Schema | L1.6 (records 的形状描述) |
| 3.3 Actor | L1.7 (自主性), L1.8 (主权) |
| 3.4 Action | L1.9 (Action 是 intent-as-verb) |
| 3.5 Task | L1.1 (共识 via 收敛), L1.9 (Task 是 intent 的具象) |
| 3.6 Revision | L1.2 (无错), L1.6 (records), L1.11 (物理限制) |

每个 L1 axiom (包括没出现在上表的 L1.4 变动投射平权、L1.5 无终结论、L1.10 显式舍弃) 都已在 L2 substrate 有 instantiation——例如 L1.4 在 L2.3 Reference 既可演化又可读取上、L1.5 在 L2.3 binding history 永可继续 append 上、L1.10 在 L2.4 Resolution 必须记录 rejected outcomes 上。L3 vocabulary 都建立在 L2 之上, 自然继承这些 trace, 不需要 L3 entries 自己再 trace 那几条。

---

## 本层与上层 / 下层的边界

**与下层 (L1, L2)**: 每个 entry 必须能用 L2 substrate (Naming Grammar / Immutable Value / Reference / Resolution) 严格组装定义, 进一步 trace 到 L1。L3 不引入新机制, 只用 L2 提供的机制定义 vocabulary。

**与上层 (L4, L5)**: L3 **不引用** L4 verbs (Project / Subscribe / Mount / Propose 等) 或 L5 patterns (Materialized View / Event Log Task / Reactive 等)。L3 entries 描述"是什么", 不描述"怎么操作"——后者是 L4 的事。

**与各实现**: L3 不规定具体 byte format / wire protocol / minimum field set / validation policy / 等; 这些是各实现 RFC 的事。本协议的附属 informative 建议**将在后续讨论中形成** (内容尚未讨论定型)。

---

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

---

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
