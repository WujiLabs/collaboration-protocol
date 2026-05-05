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
