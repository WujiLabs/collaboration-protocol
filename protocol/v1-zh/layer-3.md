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
