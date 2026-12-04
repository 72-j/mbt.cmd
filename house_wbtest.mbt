// ===== ttl 面测试（升钉 moonttl@0.4.0 笔,2026-12-04）=====
// 双职:① 发版 clone-test 门牙(release_publish tests_green 拒零测试包——
// 薄命令面也要有测试在册);② 升钉到位面钉——BOM 容忍(ADR-NQ-014)经 ttl
// 三路径全链 + 选面分派律(ADR-TRIG-020:.n3→专职 N3 引擎)。

///|
/// String → UTF-8 字节(与 moonttl r19_bytes 同法;BOM=\u{FEFF} 编码即 EF BB BF)。
fn utf8_bytes(input : String) -> Array[Byte] {
  @utf8.encode(input).to_array()
}

///|
/// 选面分派:扩展名 → 源格式四臂 + 缺省 TriG 超集。
test "src_format_of_path 选面分派" {
  match src_format_of_path("a.nq") {
    NQuads => ()
    _ => assert_eq("a.nq", "应为 NQuads")
  }
  match src_format_of_path("a.nt") {
    NQuads => ()
    _ => assert_eq("a.nt", "应为 NQuads")
  }
  match src_format_of_path("a.n3") {
    N3V2 => ()
    _ => assert_eq("a.n3", "应为 N3V2")
  }
  match src_format_of_path("a.ttl") {
    TtlFamily(@trig.TrigDialect::Turtle) => ()
    _ => assert_eq("a.ttl", "应为 Turtle")
  }
  match src_format_of_path("a.other") {
    TtlFamily(@trig.TrigDialect::TriG) => ()
    _ => assert_eq("a.other", "缺省应为 TriG 超集")
  }
}

///|
/// BOM 文档头(EF BB BF)三路径全链:每路径恰 1 quad(容忍到位;升钉 0.4.0 前
/// 此面 CODE 3 拒)。
test "BOM 头三路径全链" {
  let bom_ttl = utf8_bytes(
    "\u{FEFF}@prefix ex: <http://example.org/> .\nex:s ex:p ex:o .\n",
  )
  match parse_trig_bytes(bom_ttl, @trig.TrigDialect::Turtle, "/tmp/bom.ttl") {
    Ok(quads) => assert_eq(quads.length(), 1)
    Err(errors) => assert_eq("ttl BOM 应容忍", errors[0].to_string())
  }
  // 同文:N3 语法域包含 Turtle 子集
  match parse_n3v2_bytes(bom_ttl, "bom.n3") {
    Ok(quads) => assert_eq(quads.length(), 1)
    Err(errors) => assert_eq("n3 BOM 应容忍", errors[0].to_string())
  }
  let bom_nq = utf8_bytes(
    "\u{FEFF}<http://example.org/s> <http://example.org/p> <http://example.org/o> .\n",
  )
  match parse_nq_bytes(bom_nq) {
    Ok(quads) => assert_eq(quads.length(), 1)
    Err(errors) => assert_eq("nq BOM 应容忍", errors[0].to_string())
  }
}

///|
/// Trig 族 base_fallback(2026-12-04 修役):相对 IRI 无 @base 的 .ttl 落
/// file:// 缺省基(rdflib publicID 同律);.nq 保持严拒=N-Quads 规范禁相对
/// IRI(moon 对向,边界钉)。
test "trig 族缺省基与 nq 严拒边界" {
  let rel_ttl = utf8_bytes("<#s> <#p> <#o> .\n")
  match parse_trig_bytes(rel_ttl, @trig.TrigDialect::Turtle, "/tmp/rel.ttl") {
    Ok(quads) => {
      let text = @nquads.Serializer::new(format=@nquads.SerializeFormat::Quad).serialize_all(
        quads,
      ) catch {
        e => {
          assert_eq("serialize", e.to_string())
          ""
        }
      }
      assert_eq(
        "<file:///tmp/rel.ttl#s> <file:///tmp/rel.ttl#p> <file:///tmp/rel.ttl#o> .\n",
        text,
      )
    }
    Err(errors) =>
      assert_eq("ttl 相对 IRI 应落缺省基", errors[0].to_string())
  }
  let rel_nq = utf8_bytes(
    "<http://example.org/s> <http://example.org/p> <rel> .\n",
  )
  match parse_nq_bytes(rel_nq) {
    Ok(_) =>
      assert_eq("nq 相对 IRI", "应严拒(N-Quads 规范禁相对 IRI)")
    Err(_) => ()
  }
}
