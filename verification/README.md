# 有限域契约验证

- 实现提交 `0df2d4191cc0177e05b8db364195f270c646667a`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为有界字符串驻留池，将唯一字符串紧凑存入连续字节区并返回稳定符号编号；重复驻留返回原编号，超容时不破坏已有符号。
- [独立判据及枚举](model.k) 生成 54 个观察值，期望为真的有 30 个，为假的有 24 个。
- 输入边界为槽位上限 1..3 与字节池上限 4..8 下连续驻留相同与不同字符串，核对去重幂等性、编号稳定与还原一致。
- 契约文件 SHA-256 为 `0ea5086af22f700d9f1f98fc3a631be6457a9ab5cbf1cbdd84efab0982b73e05`。

## 结果

```text
states: 107 generated, 54 distinct, 0 left on queue, depth 2
actions (times enabled): Done=53 Evaluate=53
VERDICT: PASS
states: 109 generated, 55 distinct, 0 left on queue, depth 2
actions (times enabled): Done=54 Evaluate=54
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if text_interner_core::span_eq(it.arena[..], it.offs[i], it.lens[i], s)` 改为 `if it.lens[i] == s.len` 后，第 1 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
