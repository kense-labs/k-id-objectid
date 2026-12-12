import std;
import id_objectid from "..";
fn main() {
    let s = "507F1F77BCF86CD799439011"; var id = id_objectid::Id { .. }; assert(id_objectid::read_objectid(s, id) == 0 && id.seconds == 1350508407 && id.counter == 4427793);
    var raw = str(""); assert(id_objectid::encode(id, false, raw) == 0 && raw.len == 12);
    var other = id_objectid::Id { .. }; assert(id_objectid::read_objectid(raw, other) == 0 && other.process[..] == id.process[..]);
    var g = id_objectid::Generator { .. }; var a = str(""); assert(id_objectid::objectid_diagnostic(id_objectid::next_id(g, 1, a)) == "seed required" && a.len == 0);
    assert(id_objectid::initialize(g) == 0); g.counter = 16777215;
    assert(id_objectid::next_id(g, -1, a) == 2 && g.counter == 16777215 && a.len == 0);
    assert(id_objectid::next_id(g, 42, a) == 0 && g.counter == 0 && id_objectid::read_objectid(a, other) == 0 && other.counter == 16777215 && other.seconds == 42);
    assert(id_objectid::read_objectid("123", other) == 1 && other.seconds == 42);
    print("E2E OK");
}
