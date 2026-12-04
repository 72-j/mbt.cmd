///| ttl——moonttl@0.4.0(registry 冻结件)的 moonx 消费命令面。
/// 子命令:
///   ttl parse <file> [--from nq|trig|turtle|n3]  解析 → 四元组计数
///   ttl canonical <file> [--from ...]            解析+物化 → N-Quads 线形输出
///   ttl convert <file> [--from ...] --to nq|triples|trig  线形/块形换装
/// 退出码:0 成功 / 2 用法错 / 3 解析错 / 4 物化·序列化错 / 5 读文件失败。
/// 注:canonical 本版 = 线形规范输出(逐字 c14n 的 canonical_document 面
/// 在 moonttl 主干,registry 0.4.0 冻结件未含)。
/// n3 选面(ADR-TRIG-020):.n3 / --from n3 → 专职 N3 引擎 gen_n3v2
/// (公式项/量词/is-of 文法全域);gen_trig::N3 子集档退居引擎内部面。

///|
/// 源格式:N-Quads 独引擎,Trig 引擎按方言(TriG/Turtle),或专职 N3 引擎
/// (选面律 ADR-TRIG-020:N3 文法全域走 gen_n3v2,非 gen_trig 子集档)。
priv enum SrcFormat {
  NQuads
  TtlFamily(@trig.TrigDialect)
  N3V2
}

///|
/// 解析选项归集。
priv struct Options {
  file : String
  src : SrcFormat
  dst : String
}

///|
/// 用法文本。
fn usage() -> String {
  (
    #|ttl — thy1016/moonttl@0.4.0 消费命令面
    #|
    #|用法:
    #|  ttl parse <file> [--from nq|trig|turtle|n3]       解析并报告四元组计数
    #|  ttl canonical <file> [--from ...]                 解析+物化 → N-Quads 线形
    #|  ttl convert <file> [--from ...] --to nq|triples|trig
    #|                                                      线形/块形换装
    #|
    #|退出码: 0 成功 / 2 用法错 / 3 解析错 / 4 物化·序列化错 / 5 读文件失败
  )
}

///|
/// 读文件字节(async fs;Error 域在调用点收敛)。
async fn read_bytes(file : String) -> Array[Byte] {
  @fs.read_file(file).binary().to_array()
}

///|
/// N-Quads 路径:引擎 → 逐四元组解析 → 物化(错误统一返臂)。
fn parse_nq_bytes(
  bytes : Array[Byte],
) -> Result[Array[@nquads.QuadEmit], Array[@nquads.ParseError]] {
  let engine = @nquads.NQuadsEngine::from_bytes(bytes)
  let parser = @nquads.SliceParser::new(engine, bytes[:])
  let (spans, errors) = parser.parse_all()
  if errors.length() > 0 {
    Err(errors)
  } else {
    let (quads, materialize_errors) = @nquads.materialize_all(spans)
    if materialize_errors.length() > 0 {
      Err(materialize_errors)
    } else {
      Ok(quads)
    }
  }
}

///|
/// Trig 族路径(TriG/Turtle/N3 方言):引擎 → 解析(带前缀/基面) → 物化。
/// base_fallback=file://绝对径(文档无 @base 时的缺省基,与 n3 路径同律,
/// rdflib publicID 同律;N-Quads 路径不设=规范禁相对 IRI,严拒为对向)。
fn parse_trig_bytes(
  bytes : Array[Byte],
  dialect : @trig.TrigDialect,
  file : String,
) -> Result[Array[@nquads.QuadEmit], Array[@nquads.ParseError]] {
  let engine = @trig.TrigEngine::from_bytes(bytes, dialect~)
  let parser = @trig.TrigSliceParser::new(engine, bytes[:])
  let (spans, errors) = parser.parse_all()
  if errors.length() > 0 {
    Err(errors)
  } else {
    let materializer = @trig.TrigMaterializer::new(
      bytes[:],
      parser.prefixes(),
      bases=parser.bases(),
      base_fallback=Some("file://\{abspath(file)}"),
    )
    let (quads, materialize_errors) = materializer.materialize_all(spans)
    if materialize_errors.length() > 0 {
      Err(materialize_errors)
    } else {
      Ok(quads)
    }
  }
}

///|
/// 相对径 → 绝对径(base_fallback 要 file:// 绝对形)。
fn abspath(path : String) -> String {
  if path.length() > 0 && path[0] == 47 {
    return path
  }
  match @env.current_dir() {
    Some(dir) => "\{dir}/\{path}"
    None => path
  }
}

///|
/// 专职 N3 路径(gen_n3v2,套件同形链):引擎 → 解析(带前缀/基面) → 物化。
/// base_fallback=file://绝对径(文档无 @base 时的缺省基,rdflib publicID 同律)。
/// 错误型 = @nquads.ParseError(gen_n3v2 经 using 复用同型)。
fn parse_n3v2_bytes(
  bytes : Array[Byte],
  file : String,
) -> Result[Array[@nquads.QuadEmit], Array[@nquads.ParseError]] {
  let engine = @n3v2.N3Engine::from_bytes(bytes)
  let parser = @n3v2.N3SliceParser::new(engine, bytes[:])
  let (spans, errors) = parser.parse_all()
  if errors.length() > 0 {
    Err(errors)
  } else {
    let materializer = @n3v2.N3Materializer::new(
      bytes[:],
      parser.prefixes(),
      bases=parser.bases(),
      base_fallback=Some("file://\{abspath(file)}"),
    )
    let (quads, materialize_errors) = materializer.materialize_all(spans)
    if materialize_errors.length() > 0 {
      Err(materialize_errors)
    } else {
      Ok(quads)
    }
  }
}

///|
/// 格式词 → 源格式(n3 → 专职引擎,选面律 ADR-TRIG-020)。
fn src_format_of(word : String) -> SrcFormat? {
  match word {
    "nq" | "nquads" => Some(NQuads)
    "trig" => Some(TtlFamily(@trig.TrigDialect::TriG))
    "turtle" | "ttl" => Some(TtlFamily(@trig.TrigDialect::Turtle))
    "n3" => Some(N3V2)
    _ => None
  }
}

///|
/// 解析错误报告(前 5 条 + 总数)。
fn print_errors(errors : Array[@nquads.ParseError]) -> Unit {
  let total = errors.length()
  let shown = if total > 5 { 5 } else { total }
  for i in 0..<shown {
    println("error: \{errors[i].to_string()}")
  }
  if total > shown {
    println("... 共 \{total} 个错误(只显示前 5)")
  }
}

///|
/// 读文件+解析+物化 → 四元组(失败臂印错并带退出码)。
async fn load_quads(
  file : String,
  src : SrcFormat,
) -> Result[Array[@nquads.QuadEmit], Int32] {
  let bytes = read_bytes(file) catch {
    _ => {
      println("读文件失败: \{file}")
      return Err(5)
    }
  }
  let parsed = match src {
    NQuads => parse_nq_bytes(bytes)
    TtlFamily(dialect) => parse_trig_bytes(bytes, dialect, file)
    N3V2 => parse_n3v2_bytes(bytes, file)
  }
  match parsed {
    Err(errors) => {
      print_errors(errors)
      Err(3)
    }
    Ok(quads) => Ok(quads)
  }
}

///|
/// 序列化结果落 stdout(成功 0 / 失败 4)。moonttl 0.4.0 序列化器签名 =
/// String raise ParseError(0.3.0 冻件为 Result 形,升钉随版适配)——raise
/// 面经闭包入本 helper 统一收敛出口。
fn emit_serialized(f : () -> String raise @nquads.ParseError) -> Int32 {
  let text = f() catch {
    e => {
      println("serialize error: \{e.to_string()}")
      return 4
    }
  }
  println(text)
  0
}

///|
/// 扩展名 → 源格式(缺省径;.nq/.nt=N-Quads;.n3=专职 N3 引擎;.ttl;
/// 其它 = TriG 超集)。
fn src_format_of_path(file : String) -> SrcFormat {
  let total = file.length()
  if total >= 3 {
    let tail3 = file[total - 3:].to_owned()
    if tail3 == ".nq" || tail3 == ".nt" {
      return NQuads
    }
    if tail3 == ".n3" {
      return N3V2
    }
  }
  if total >= 4 && file[total - 4:].to_owned() == ".ttl" {
    return TtlFamily(@trig.TrigDialect::Turtle)
  }
  TtlFamily(@trig.TrigDialect::TriG)
}

///|
/// 选项归集(--from 覆盖缺省径;--to 目标格式;缺省源按扩展名选)。
fn read_options(opts : ArrayView[String]) -> Options? {
  if opts.length() < 1 {
    println("缺文件参数")
    return None
  }
  let file = opts[0]
  let mut src : SrcFormat = src_format_of_path(file)
  let mut dst = ""
  let total = opts.length()
  let mut index = 1
  while index < total {
    let flag = opts[index]
    if flag == "--from" {
      if index + 1 >= total {
        println("--from 需要格式词(nq|trig|turtle|n3)")
        return None
      }
      match src_format_of(opts[index + 1]) {
        Some(format) => src = format
        None => {
          println(
            "未知源格式: \{opts[index + 1]}(可选 nq|trig|turtle|n3)",
          )
          return None
        }
      }
      index = index + 2
    } else if flag == "--to" {
      if index + 1 >= total {
        println("--to 需要格式词(nq|triples|trig)")
        return None
      }
      dst = opts[index + 1]
      index = index + 2
    } else {
      println("未知选项: \{flag}")
      return None
    }
  }
  Some({ file, src, dst, })
}

///|
/// parse 子命令:解析报告。
async fn op_parse(opts : ArrayView[String]) -> Int32 {
  match read_options(opts) {
    None => 2
    Some(options) =>
      match load_quads(options.file, options.src) {
        Err(code) => code
        Ok(quads) => {
          println("\{quads.length()} quads")
          0
        }
      }
  }
}

///|
/// canonical 子命令:N-Quads 线形输出。
async fn op_canonical(opts : ArrayView[String]) -> Int32 {
  match read_options(opts) {
    None => 2
    Some(options) =>
      match load_quads(options.file, options.src) {
        Err(code) => code
        Ok(quads) =>
          emit_serialized(() => {
            @nquads.Serializer::new(format=@nquads.SerializeFormat::Quad).serialize_all(
              quads,
            )
          })
      }
  }
}

///|
/// convert 子命令:目标线形/块形换装。
async fn op_convert(opts : ArrayView[String]) -> Int32 {
  match read_options(opts) {
    None => 2
    Some(options) => {
      if options.dst == "" {
        println("convert 需要 --to nq|triples|trig")
        return 2
      }
      match load_quads(options.file, options.src) {
        Err(code) => code
        Ok(quads) => serialize_to(options.dst, quads)
      }
    }
  }
}

///|
/// 目标格式分派序列化器。
fn serialize_to(target : String, quads : Array[@nquads.QuadEmit]) -> Int32 {
  match target {
    "nq" | "nquads" =>
      emit_serialized(() => {
        @nquads.Serializer::new(format=@nquads.SerializeFormat::Quad).serialize_all(
          quads,
        )
      })
    "triples" =>
      // N-Triples 无图位——图名带 Drop 策略(strict 缺省 = 带图四元组拒序列化)
      emit_serialized(() => {
        @nquads.Serializer::new(
          format=@nquads.SerializeFormat::Triple,
          graph_policy=Drop,
        ).serialize_all(quads)
      })
    "trig" =>
      emit_serialized(() => @trig.TrigSerializer::new().serialize(quads))
    _ => {
      println("未知目标格式: \{target}(可选 nq|triples|trig)")
      2
    }
  }
}

///|
/// 子命令分派。
async fn run(argv : ArrayView[String]) -> Int32 {
  match argv[0] {
    "parse" => op_parse(argv[1:])
    "canonical" => op_canonical(argv[1:])
    "convert" => op_convert(argv[1:])
    "help" | "--help" | "-h" => {
      println(usage())
      0
    }
    _ => {
      println("未知子命令: \{argv[0]}")
      println(usage())
      2
    }
  }
}

///|
/// 入口:argv 切子命令,出口走可移植 exit。
async fn main {
  let argv = @env.args()
  if argv.length() < 2 {
    println(usage())
    @sys.exit(2)
  } else {
    @sys.exit(run(argv[1:]))
  }
}
