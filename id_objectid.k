namespace id_objectid;
import std;
import os;
struct Id { seconds: i64 = 0, process: u8[5] = [0; 5], counter: i64 = 0 }
struct Generator { pid: i64 = 0, process: u8[5] = [0; 5], counter: i64 = 0 }
fn objectid_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid encoding"; } if rc == 2 { return "field out of range"; } return "seed required"; }
fn digit(c: u8) -> i64 {
    let n: i64 = c; if n >= 48 && n <= 57 { return n - 48; } if n >= 65 && n <= 70 { return n - 55; } if n >= 97 && n <= 102 { return n - 87; } return -1;
}
fn read_objectid(src: const u8[:], out: Id&) -> i64 {
    if src.len != 12 && src.len != 24 { return 1; } var tmp = Id { .. };
    for i in 12 {
        var byte: i64 = src[i]; if src.len == 24 {
            let hi = digit(src[2 * i]); let lo = digit(src[2 * i + 1]); if hi < 0 || lo < 0 { return 1; } byte = hi * 16 + lo;
        }
        if i < 4 { tmp.seconds = 256 * tmp.seconds + byte; } else if i < 9 { tmp.process[i - 4] = byte as u8; } else { tmp.counter = 256 * tmp.counter + byte; }
    }
    out = tmp; return 0;
}
fn encode(id: Id, hex: bool, out: u8[>..]&) -> i64 {
    if id.seconds < 0 || id.seconds > 4294967295 || id.counter < 0 || id.counter > 16777215 { return 2; }
    let alphabet = "0123456789abcdef"; var buf: u8[12] = [0; 12];
    for j in 4 { buf[3 - j] = ((id.seconds >> (j * 8)) & 255) as u8; }
    for j in 5 { buf[j + 4] = id.process[j]; }
    for j in 3 { buf[11 - j] = ((id.counter >> (j * 8)) & 255) as u8; }
    if hex { for b in buf { out.push(alphabet[b / 16]); out.push(alphabet[b % 16]); } } else { out.append(buf[..]); } return 0;
}
fn initialize(g: Generator&) -> i64 {
    var bytes: u8[8] = [0; 8]; if !random_bytes(bytes[..]) { return 3; }
    g.pid = getpid(); for i in 5 { g.process[i] = bytes[i]; }
    g.counter = 0; for i in 5..8 { g.counter = 256 * g.counter + bytes[i]; } return 0;
}
fn next_id(g: Generator&, seconds: i64, out: u8[>..]&) -> i64 {
    if g.pid != getpid() { return 3; }
    let rc = encode(Id { seconds: seconds, process: g.process, counter: g.counter }, true, out);
    if rc == 0 { g.counter = (g.counter + 1) % 16777216; } return rc;
}
