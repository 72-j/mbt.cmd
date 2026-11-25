# ttl (thy1016/ttl)

MoonTTL 引擎的 **moonx 消费命令面**——薄模块（wasm preferred,moonx =
取注册表预编译 wasm → moonrun 执行,消费者零工具链安装）。

引擎 = [thy1016/moonttl](https://www.gitlink.org.cn/thy7/mbt.ttl)
（Turtle / TriG / N3 / N-Quads 解析与序列化,本模块经 registry 钉
`mooncmd` 家族同款消费形——engine 仓 + 薄命令面分离）。

## 用法

```sh
moonx thy1016/ttl@latest parse <file>       # 解析 + 诊断(quad 计数 + 错误)
moonx thy1016/ttl@latest canonical <file>   # 规范 N-Quads 输出(c14n)
moonx thy1016/ttl@latest convert <file> --to nq   # 转 N-Quads
moonx thy1016/ttl@latest convert <file> --to trig # 转 TriG
```

格式按扩展名自动选径:`.trig` → TriG · `.ttl` → Turtle · `.n3` → N3 ·
`.nq` / `.nt` / 其它 → N-Quads。

exit 码:0 成功 / 2 用法 / 3 表读不到 / 4 parse 拒。

## 引擎对照

| 面 | 引擎 |
|---|---|
| Turtle / TriG / N3 解析 | `gen_trig` `trig_parser`（`TrigDialect` 三方言） |
| N-Quads 解析 | `gen_nquads` `NQuadsEngine` + `SliceParser` |
| 规范 N-Quads | `gen_nquads` `canonical_document`（c14n） |
| 序列化 | `Serializer`（Quad）/ `TrigSerializer` |

## 仓形

本模块 = mooncmd 仓 `ttl` 孤儿分支（独立模块谱系,与 cmd 分支同款
双径——引擎仓 + 命令面分支分离）;发版 tag 前缀 `ttl-`。

License: Apache-2.0。
