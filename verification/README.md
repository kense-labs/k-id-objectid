# 有限域契约验证

- 实现提交 `44b23f38fb751a75678607d1727eaf2ef34ea75a`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按 [BSON ObjectId](https://www.mongodb.com/docs/manual/reference/bson-types/#objectid) 解析 12 原始字节或 24 位十六进制，写出秒、进程随机段及 24 位计数器。每进程调用 initialize 初始化一个生成器，PID 变化后要求重新初始化。未保证多实例、计数回绕或任意线程交错下的唯一性。
- [独立判据及枚举](model.k) 生成 145 个观察值，期望为真的有 37 个，为假的有 108 个。
- 输入边界为六个秒值、六个计数器和三类非法字符位置及正常输入，对照手写分段表检查字段、规范文本及失败保留。端到端另测大写、二进制、未初始化、系统熵、非法时间和计数回绕。
- 契约文件 SHA-256 为 `c1d8e29a8faf04e4a742810e050fbba1551aec1526c6e130e0f93a7e7246837d`。

## 结果

```text
states: 289 generated, 145 distinct, 0 left on queue, depth 2
actions (times enabled): Done=144 Evaluate=144
VERDICT: PASS
states: 291 generated, 146 distinct, 0 left on queue, depth 2
actions (times enabled): Done=145 Evaluate=145
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `return if c < 128 { HEX_VAL` 改为 `return if c < 128 && c != 102 { HEX_VAL` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
