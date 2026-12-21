import std;
import id_objectid from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let stamps = [0, 1, 255, 256, 2147483648, 4294967295]; let heads = ["00000000", "00000001", "000000ff", "00000100", "80000000", "ffffffff"];
    let counts = [0, 1, 255, 256, 65535, 16777215]; let tails = ["000000", "000001", "0000ff", "000100", "00ffff", "ffffff"];
    var k = 0; for i in 6 { for j in 6 { for mode in 4 {
        var text = str(heads[i], "0001fe7fab", tails[j]); if mode > 0 { text[(mode - 1) * 9] = 103; }
        var id = id_objectid::Id { seconds: 88, counter: 9, .. }; let rc = id_objectid::read_objectid(text, id); var ok = rc == 1 && id.seconds == 88 && id.counter == 9;
        if mode == 0 { var out = str(""); ok = id.seconds == stamps[i] && id.counter == counts[j] && id.process[..] == "\x00\x01\xfe\x7f\xab" && id_objectid::encode(id, true, out) == 0 && out[..] == text[..]; }
        law(k, mode == 0, rc == 0, ok); k += 1;
    } } }
    var ts_id = id_objectid::Id { .. };
    let ok_ft = id_objectid::from_timestamp(1350508407, ts_id) == 0;
    var raw: u8[12] = [0; 12];
    let ok_tb = id_objectid::to_bytes(ts_id, raw);
    var id2 = id_objectid::Id { .. };
    let ok_rd = id_objectid::read_objectid(raw, id2) == 0;
    let z = id_objectid::Id { .. };
    law(144, true, ok_ft && ok_tb && ok_rd, id_objectid::compare(ts_id, id2) == 0 && id_objectid::is_zero(z) && !id_objectid::is_zero(ts_id) && id_objectid::is_valid("507F1F77BCF86CD799439011"));
}
