// ttl —— moonttl 引擎的 moonx 消费命令面(薄模块)。
// 三子命令:parse(解析+诊断) / canonical(规范 N-Quads) / convert(格式
// 转换)。格式按扩展名自动选径(.trig/.ttl/.n3 → TrigDialect;.nq/.nt/
// 其它 → N-Quads 引擎)。exit:0 成功 / 2 用法 / 3 读不到 / 4 parse 拒。

///|
const VERSION : String = "0.1.0"

///|
async fn main {
  let args = @env.args()
  let argv = if args.length() > 1 { args[1:] } else { [] }
  run(argv)
}

///|
fn usage() -> Unit {
  println("ttl \{VERSION} — moonttl 词表引擎消费命令面")
  println("用法: ttl <parse|canonical|convert> <file> [--to nq|trig]")
  println("  parse <file>           解析 + 诊断(quad 计数 + 错误)")
  println("  canonical <file>       规范 N-Quads 输出(c14n)")
  println("  convert <file> --to nq|trig")
  println("  --version / -V / --help / -h")
}

///|
async fn run(argv : ArrayView[String]) -> Unit {
  if argv.length() == 0 {
    usage()
    return
  }
  let head = argv[0]
  if head == "--version" || head == "-V" {
    println("ttl \{VERSION}")
    return
  }
  if head == "--help" || head == "-h" {
    usage()
    return
  }
  match head {
    "parse" => run_parse(argv[1:])
    "canonical" => run_canonical(argv[1:])
    "convert" => run_convert(argv[1:])
    _ => {
      println("ttl: 未知子命令 \{head}")
      usage()
      @sys.exit(2)
    }
  }
}

///|
/// 读文件 + 按扩展名选径解析:返 (spans, dialect 名)。
/// .trig → TriG / .ttl → Turtle / .n3 → N3(TrigDialect 三方言);
/// .nq / .nt / 其它 → N-Quads 引擎。
fn parse_file(
  file : String,
  bytes : Array[Byte],
) -> (Array[@nquads.QuadSpan], Array[@nquads.ParseError], String) {
  let lower = drop_extension_prefix(file)
  if lower.has_suffix(".trig") {
    let (spans, errors) = @trig.trig_parser(
      bytes,
      dialect=Trig,
    )
    (spans, errors, "TriG")
  } else if lower.has_suffix(".ttl") {
    let (spans, errors) = @trig.trig_parser(
      bytes,
      dialect=Turtle,
    )
    (spans, errors, "Turtle")
  } else if lower.has_suffix(".n3") {
    let (spans, errors) = @trig.trig_parser(bytes, dialect=N3)
    (spans, errors, "N3")
  } else {
    let engine = @nquads.NQuadsEngine::from_bytes(bytes)
    let parser = @nquads.SliceParser::new(engine, bytes[:])
    let (spans, errors) = parser.parse_all()
    (spans, errors, "N-Quads")
  }
}

///|
/// 小写化扩展名前缀(路径全串小写拷贝——win 大小写宽容容忍)。
fn drop_extension_prefix(file : String) -> String {
  let lowered = file.to_lower()
  lowered
}

///|
async fn run_parse(argv : ArrayView[String]) -> Unit {
  let file = match argv.get(0) {
    Some(f) => f
    None => {
      usage()
      @sys.exit(2)
    }
  }
  let bytes = read_bytes(file)
  let (spans, errors, dialect) = parse_file(file, bytes)
  println("dialect = \{dialect}, quads = \{spans.length()}, errors = \{errors.length()}")
  for err in errors {
    println("Parse Error: \{err}")
  }
  if errors.length() > 0 {
    @sys.exit(4)
  }
}

///|
async fn run_canonical(argv : ArrayView[String]) -> Unit {
  let file = match argv.get(0) {
    Some(f) => f
    None => {
      usage()
      @sys.exit(2)
    }
  }
  let bytes = read_bytes(file)
  let (spans, errors, dialect) = parse_file(file, bytes)
  if errors.length() > 0 {
    for err in errors {
      println("Parse Error: \{err}")
    }
    @sys.exit(4)
  }
  let canonical = @nquads.canonical_document(spans) catch {
    e => {
      println("Canonical Error: \{e}")
      @sys.exit(4)
    }
  }
  println(canonical)
}

///|
async fn run_convert(argv : ArrayView[String]) -> Unit {
  // convert <file> --to nq|trig
  let mut file = ""
  let mut to = "nq"
  let mut i = 0
  while i < argv.length() {
    let a = argv[i]
    if a == "--to" {
      if i + 1 < argv.length() {
        to = argv[i + 1]
      }
    } else if !a.has_prefix("--") {
      file = a
    }
    i += 1
  }
  if file == "" {
    usage()
    @sys.exit(2)
  }
  let bytes = read_bytes(file)
  let (spans, errors, dialect) = parse_file(file, bytes)
  if errors.length() > 0 {
    for err in errors {
      println("Parse Error: \{err}")
    }
    @sys.exit(4)
  }
  let (emits, _mat_errors) = @nquads.materialize_all(spans)
  let output = match to {
    "trig" => @trig.TrigSerializer::new().serialize_all(emits) catch {
      e => {
        println("Serialize Error: \{e}")
        @sys.exit(4)
      }
    }
    _ => {
      let serializer = @nquads.Serializer::new(
        format=Quad,
        graph_policy=Drop,
      )
      serializer.serialize_all(emits) catch {
        e => {
          println("Serialize Error: \{e}")
          @sys.exit(4)
        }
      }
    }
  }
  println(output)
}

///|
async fn read_bytes(file : String) -> Array[Byte] {
  @fs.read_file(file).binary()
}

///|
fn usage() -> Unit {
  println("ttl \{VERSION} — moonttl 词表引擎消费命令面")
  println("用法: ttl <parse|canonical|convert> <file> [--to nq|trig]")
  println("  parse <file>           解析 + 诊断(quad 计数 + 错误)")
  println("  canonical <file>       规范 N-Quads 输出(c14n)")
  println("  convert <file> --to nq|trig")
  println("  --version / -V / --help / -h")
  println("格式按扩展名选径:.trig / .ttl / .n3 / .nq / .nt(缺省 N-Quads)")
}
