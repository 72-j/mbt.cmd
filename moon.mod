// MoonBit module manifest — ttl
// 定位:moonttl(RDF 引擎,thy1016/moonttl)的 moonx 消费命令面——薄模块,
// 根包即可执行;Turtle / TriG / N3 / N-Quads 解析 + 规范 N-Quads 输出 +
// 格式转换。preferred_target = wasm:moonx 只跑注册表预编译 wasm(经
// moonrun 宿主,async 栈同一 API)。依赖面:thy1016/moonttl@0.4.1
// (registry 引擎钉)。

name = "thy1016/ttl"

version = "0.1.2"

import {
  "thy1016/moonttl@0.4.1",
  "moonbitlang/async@0.22.4",
  "moonbitlang/x@0.5.5",
  // root 直钉压分辨率(qcs@0.0.1 钉死 quickcheck@0.14.0 旧 JSON 破版——
  // moonkcp 家法「统一升级即绕」;0.15.1 与 moonttl@0.4.0 自钉同版)
  "moonbit-community/quickcheck_statemachine@0.0.1",
  "moonbitlang/quickcheck@0.15.1",
}

repository = "https://www.gitlink.org.cn/thy7/mbt.cmd"

license = "Apache-2.0"

readme = "README.md"

keywords = [ "ttl", "trig", "nquads", "n3", "rdf" ]

description = "Thin wasm CLI for MoonTTL: Turtle / TriG / N3 / N-Quads parsing, canonical N-Quads output and format conversion."
