# 有限域契约验证

- 实现提交 `5881e1fcb62dad6a76dcec26cdbbe90a110051ba`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为AsciiDoc 文档解析，支持 = 标题、:attr: value 属性定义、{attr} 属性引用校验与 ---- 代码块配对。
- [独立判据及枚举](model.k) 生成 17 个观察值，期望为真的有 10 个，为假的有 7 个。
- 输入边界为覆盖文档标题、属性定义、未定义属性引用与闭合/未闭合 ---- 块共 32 组样本。
- 契约文件 SHA-256 为 `c82d2985263f18dec9fb20258713f44d0bbf703173e077e8edf1f6a5a7ef4c84`。

## 结果

```text
states: 33 generated, 17 distinct, 0 left on queue, depth 2
actions (times enabled): Done=16 Evaluate=16
VERDICT: PASS
states: 35 generated, 18 distinct, 0 left on queue, depth 2
actions (times enabled): Done=17 Evaluate=17
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if !found {` 改为 `if !found && false {` 后，第 4 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
