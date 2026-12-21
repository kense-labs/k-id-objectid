namespace id_objectid;
import std;
import os;

struct Id { seconds: i64 = 0, process: u8[5] = [0; 5], counter: i64 = 0 }
struct Generator { pid: i64 = 0, process: u8[5] = [0; 5], counter: i64 = 0 }

const HEX: u8[16] = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'a', 'b', 'c', 'd', 'e', 'f'];
const HEX_VAL: i64[128] = [
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    0, 1, 2, 3, 4, 5, 6, 7, 8, 9, -1, -1, -1, -1, -1, -1,
    -1, 10, 11, 12, 13, 14, 15, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, 10, 11, 12, 13, 14, 15, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
];

inline fn objectid_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid encoding"; }
    if rc == 2 { return "field out of range"; }
    return "seed required";
}

inline fn digit(c: u8) -> i64 {
    return if c < 128 { HEX_VAL[(c as i64) & 127] } else { -1 };
}

inline fn read_objectid(src: const u8[:], out: Id&) -> i64 {
    if src.len == 12 {
        var tmp = Id { .. };
        tmp.seconds = ((src[0] as i64) << 24) | ((src[1] as i64) << 16) | ((src[2] as i64) << 8) | src[3];
        for i in 5 { tmp.process[i] = src[4 + i]; }
        tmp.counter = ((src[9] as i64) << 16) | ((src[10] as i64) << 8) | src[11];
        out = tmp;
        return 0;
    }
    if src.len != 24 { return 1; }
    var raw: u8[12] = [0; 12];
    for i in 12 {
        let hi = digit(src[i << 1]);
        let lo = digit(src[(i << 1) + 1]);
        if (hi | lo) < 0 { return 1; }
        raw[i] = ((hi << 4) | lo) as! u8;
    }
    var tmp = Id { .. };
    tmp.seconds = ((raw[0] as i64) << 24) | ((raw[1] as i64) << 16) | ((raw[2] as i64) << 8) | raw[3];
    for i in 5 { tmp.process[i] = raw[4 + i]; }
    tmp.counter = ((raw[9] as i64) << 16) | ((raw[10] as i64) << 8) | raw[11];
    out = tmp;
    return 0;
}

inline fn is_valid(src: const u8[:]) -> bool {
    if src.len != 24 { return false; }
    for i in 24 {
        if digit(src[i]) < 0 { return false; }
    }
    return true;
}

inline fn to_bytes(id: Id, out: u8[:]) -> bool {
    if out.len != 12 || id.seconds < 0 || id.seconds > 4294967295 || id.counter < 0 || id.counter > 16777215 { return false; }
    out[0] = ((id.seconds >> 24) & 255) as! u8;
    out[1] = ((id.seconds >> 16) & 255) as! u8;
    out[2] = ((id.seconds >> 8) & 255) as! u8;
    out[3] = (id.seconds & 255) as! u8;
    for j in 5 { out[j + 4] = id.process[j]; }
    out[9] = ((id.counter >> 16) & 255) as! u8;
    out[10] = ((id.counter >> 8) & 255) as! u8;
    out[11] = (id.counter & 255) as! u8;
    return true;
}

inline fn encode(id: Id, hex: bool, out: u8[>..]&) -> i64 {
    var buf: u8[12] = [0; 12];
    if !to_bytes(id, buf[..]) { return 2; }
    if hex {
        var hbuf: u8[24] = [0; 24];
        for i in 12 {
            let b = buf[i] as i64;
            hbuf[i << 1] = HEX[(b >> 4) & 15];
            hbuf[(i << 1) + 1] = HEX[b & 15];
        }
        out.append(hbuf[..]);
    } else {
        out.append(buf[..]);
    }
    return 0;
}

inline fn from_timestamp(seconds: i64, out: Id&) -> i64 {
    if seconds < 0 || seconds > 4294967295 { return 2; }
    out = Id { seconds: seconds, process: [0; 5], counter: 0 };
    return 0;
}

inline fn compare(a: Id, b: Id) -> i64 {
    if a.seconds < b.seconds { return -1; }
    if a.seconds > b.seconds { return 1; }
    for i in 5 {
        if a.process[i] < b.process[i] { return -1; }
        if a.process[i] > b.process[i] { return 1; }
    }
    if a.counter < b.counter { return -1; }
    if a.counter > b.counter { return 1; }
    return 0;
}

inline fn is_zero(id: Id) -> bool {
    if id.seconds != 0 || id.counter != 0 { return false; }
    var acc: u8 = 0;
    for i in 5 { acc = acc | id.process[i]; }
    return acc == 0;
}

inline fn initialize(g: Generator&) -> i64 {
    var bytes: u8[8] = [0; 8];
    if !random_bytes(bytes[..]) { return 3; }
    g.pid = getpid();
    for i in 5 { g.process[i] = bytes[i]; }
    g.counter = ((bytes[5] as i64) << 16) | ((bytes[6] as i64) << 8) | bytes[7];
    return 0;
}

inline fn next_id(g: Generator&, seconds: i64, out: u8[>..]&) -> i64 {
    if g.pid != getpid() { return 3; }
    let rc = encode(Id { seconds: seconds, process: g.process, counter: g.counter }, true, out);
    if rc == 0 { g.counter = (g.counter + 1) & 16777215; }
    return rc;
}
