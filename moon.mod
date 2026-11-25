// MoonBit module manifest — ttl
// 定位:moonttl(RDF 引擎,thy1016/moonttl)的 moonx 消费命令面——薄模块,
// 根包即可执行;Turtle / TriG / N3 / N-Quads 解析 + 规范 N-Quads 输出 +
// 格式转换。preferred_target = wasm:moonx 只跑注册表预编译 wasm(经
// moonrun 宿主,async 栈同一 API)。依赖面:thy1016/moonttl@0.3.0
// (registry 引擎钉)。

name = "thy1016/ttl"

version = "0.1.0"

import {
  "thy1016/moonttl@0.3.0",
  "moonbitlang/async@0.22.4",
  "moonbitlang/x@0.5.5",
}

repository = "https://www.gitlink.org.cn/thy7/mbt.cmd"

license = "Apache-2.0"

keywords = [ "ttl", "trig", "nquads", "n3", "rdf" ]

description = "Thin wasm CLI for MoonTTL: Turtle / TriG / N3 / N-Quads parsing, canonical N-Quads output and format conversion."
