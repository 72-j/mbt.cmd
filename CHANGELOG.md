# Changelog

## 未发布

## 0.1.2 (2026-12-04)

- Trig 族路径补 `base_fallback=file://` 缺省基(与 n3 路径同律,rdflib publicID
  同律):相对 IRI 且无 `@base` 的 `.ttl`/`.trig` 此前死于产品面,现落文件绝对
  径缺省基;N-Quads 路径保持严拒=N-Quads 规范禁相对 IRI(对向,边界测试钉)。
- 依赖升钉 moonttl@0.4.0 → **0.4.1**:rdf12 三元组词项两连修随版到位——
  `<<( )>>` 内嵌字面量合法化域外收口(`'` 单壳/`'` 转义对活向量)+ reifier
  括号壳 `<<( s p o ~ r )>>` 解析拒(官方 WD 文法 [32] tripleTerm 无 reifier
  位;此前宾位形无声丢 reifier,现 exit 3 拒形不丢单词)。

## 0.1.1 (2026-12-04)

n3 选面修役(ADR-TRIG-020):`.n3` / `--from n3` 路由专职 N3 引擎
`gen_n3v2`(公式项/量词/is-of 文法全域;此前 gen_trig::N3 子集档——真 N3
文件产品面死,timbl-card.n3 CODE 3 → 87 quads)+ `base_fallback=file://`
缺省基(rdflib publicID 同律)。依赖升钉 moonttl@0.3.0 → **0.4.0**(发版
前置序=ICE 链:0.3.0 pristine 冻件 registry 构建必红):BOM 文档头容忍+
字面量合法化随版到位;序列化器签名 `Result`→`String raise` 适配
(emit_serialized);IriSpan 本地补丁退役(上游定形随版)。

## 0.1.0 (2026-11-25)

首发:薄命令面三子命令(parse / canonical / convert)+ 格式按扩展名
自动选径(Turtle / TriG / N3 / N-Quads)+ exit 码 0/2/3/4(cmd 同款
口径)+ moonx wasm 消费形。
