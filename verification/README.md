# 有限域契约验证

- 实现提交 `d472730cb3994bf259b765faf39baf7fa2edeabd`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为纯 K BMP/DIB 位图头解析器，校验 BM 签名、40 字节 DIB 头、支持自顶向下负高度与 1/4/8/24/32 bpp，并计算 4 字节对齐行步长。
- [独立判据及枚举](model.k) 生成 32 个观察值，期望为真的有 6 个，为假的有 26 个。
- 输入边界为宽度、正负高度、位深 bpp 与像素区长度共 32 组 BMP 边界验证。
- 契约文件 SHA-256 为 `9700c9c969871f4dc2b473057f5a3e12191f78760f5cacb36c721b6fd94d1e01`。

## 结果

```text
states: 63 generated, 32 distinct, 0 left on queue, depth 2
actions (times enabled): Done=31 Evaluate=31
VERDICT: PASS
states: 65 generated, 33 distinct, 0 left on queue, depth 2
actions (times enabled): Done=32 Evaluate=32
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if pixel_offset < 54 || pixel_offset + needed > data.len {` 改为 `    if pixel_offset < 54 || pixel_offset + needed > data.len + 64 {` 后，第 17 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
