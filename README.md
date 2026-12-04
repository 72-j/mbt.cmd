# ttl (thy1016/ttl)

MoonTTL 引擎的 **moonx 消费命令面**——薄模块（wasm preferred,moonx =
取注册表预编译 wasm → moonrun 执行,消费者零工具链安装）。

引擎 = [thy1016/moonttl](https://www.gitlink.org.cn/thy7/mbt.ttl)
（Turtle / TriG / N3 / N-Quads 解析与序列化,registry 钉
`thy1016/moonttl@0.4.0`——engine 仓 + 薄命令面分离）。

## 用法

```sh
# 解析 + 诊断(四元组计数;错误前 5 条 + 总数)
moonx thy1016/ttl@latest parse <file>
# 规范线形输出(N-Quads Quad 线)
moonx thy1016/ttl@latest canonical <file>
# 格式换装
moonx thy1016/ttl@latest convert <file> --to nq       # N-Quads 线
moonx thy1016/ttl@latest convert <file> --to triples  # N-Triples 线(图名 Drop)
moonx thy1016/ttl@latest convert <file> --to trig     # TriG 图块形
```

- 源格式按扩展名缺省选径:`.nq` / `.nt` → N-Quads · `.ttl` → Turtle ·
  `.n3` → **专职 N3 引擎**(`gen_n3v2`,公式项 / 量词 / `is-of` 文法全域;
  选面律 ADR-TRIG-020)· 其它 → TriG 超集;`--from nq|trig|turtle|n3` 显式覆盖。
- exit 码:0 成功 / 2 用法错 / 3 解析错 / 4 物化·序列化错 / 5 读文件失败。
- `canonical` 本版 = Quad 线形规范输出(前缀展开 + IRI 绝对形);逐字
  c14n 的 `canonical_document` 面 moonttl@0.4.0 已含,ttl 子命令接入另役。

## 引擎对照

| 面 | 引擎 |
|---|---|
| Turtle / TriG 解析 | `gen_trig` `TrigEngine` + `TrigSliceParser`(前缀/基面) + `TrigMaterializer` |
| N3 解析 | `gen_n3v2` `N3Engine` + `N3SliceParser` + `N3Materializer`(专职面,`base_fallback=file://` 缺省基) |
| N-Quads 解析 | `gen_nquads` `NQuadsEngine` + `SliceParser` + `materialize_all` |
| 线形序列化 | `gen_nquads` `Serializer`(Quad/Triple + GraphPolicy) |
| TriG 图块序列化 | `gen_trig` `TrigSerializer` |

## 仓形

本模块 = mooncmd 仓 `ttl` 孤儿分支(独立模块谱系,与 cmd 分支同款
双径——引擎仓 + 命令面分支分离);发版 tag 前缀 `ttl-`。

### 冻结件本地补丁(已退役——升钉 0.4.0 收账,2026-12-04)

`moonttl@0.3.0` 冻结件 `gen_nquads/iri.mbt` 的 `IriSpan` 触发 moonc ICE
(`derive(Default)` × 元组别名字段 `Span=(Int,Int)`——native 链接期
`lookup_scalar unbound scalar`,wasm 链接期 `Key_not_found Tuple2 Default`;
根因 = 私有 struct 的 derive 实例函数不随 `.core` 导出,跨包(冻件)链接
unbound)。本地补丁 = 手写 `impl Default for IriSpan with default()` 绕开;
`moon install` 即还原,升钉 moonttl(上游 iri.mbt 定形后)补丁自然退役。
**2026-12-04 升钉 moonttl@0.4.0 补丁退役**:上游 iri.mbt 定形手写
impl(11-06 [0027])随版在册,pristine 依赖零补丁双腿冷编绿。随版到位面:
BOM 文档头容忍(ADR-NQ-014)+字面量合法化通道(ADR-NQ-013)+序列化器签名
`Result`→`String raise` 适配(ttl = emit_serialized 闭包收敛)。

License: Apache-2.0。
