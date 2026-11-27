# ttl (thy1016/ttl)

MoonTTL 引擎的 **moonx 消费命令面**——薄模块（wasm preferred,moonx =
取注册表预编译 wasm → moonrun 执行,消费者零工具链安装）。

引擎 = [thy1016/moonttl](https://www.gitlink.org.cn/thy7/mbt.ttl)
（Turtle / TriG / N3 / N-Quads 解析与序列化,registry 钉
`thy1016/moonttl@0.3.0`——engine 仓 + 薄命令面分离）。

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
  `.n3` → N3 · 其它 → TriG 超集;`--from nq|trig|turtle|n3` 显式覆盖。
- exit 码:0 成功 / 2 用法错 / 3 解析错 / 4 物化·序列化错 / 5 读文件失败。
- `canonical` 本版 = Quad 线形规范输出(前缀展开 + IRI 绝对形);逐字
  c14n 的 `canonical_document` 面在 moonttl 主干,registry 0.3.0 冻结件
  未含——升钉随版。

## 引擎对照

| 面 | 引擎 |
|---|---|
| Turtle / TriG / N3 解析 | `gen_trig` `TrigEngine` + `TrigSliceParser`(前缀/基面) + `TrigMaterializer` |
| N-Quads 解析 | `gen_nquads` `NQuadsEngine` + `SliceParser` + `materialize_all` |
| 线形序列化 | `gen_nquads` `Serializer`(Quad/Triple + GraphPolicy) |
| TriG 图块序列化 | `gen_trig` `TrigSerializer` |

## 仓形

本模块 = mooncmd 仓 `ttl` 孤儿分支(独立模块谱系,与 cmd 分支同款
双径——引擎仓 + 命令面分支分离);发版 tag 前缀 `ttl-`。

### 冻结件本地补丁(已退役)

`moonttl@0.3.0` 冻结件 `gen_nquads/iri.mbt` 的 `IriSpan` 曾触发 moonc ICE
(`derive(Default)` × 元组别名字段 `Span=(Int,Int)`——native 链接期
`lookup_scalar unbound scalar`),当年以手写
`impl Default for IriSpan with default()` 绕开。**2026-11-27 退役定谳**:
moonc v1.0.0-rc1 已修此 ICE——原形 `derive(Eq, Default)` 双腿(native+wasm)
冷编全绿,盘面冻结件已还原 pristine 形(与 `moon install` 产物同形=幂等,
本节留作史账)。

License: Apache-2.0。
