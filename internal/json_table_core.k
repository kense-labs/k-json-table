namespace json_table_core;

import std;

fn skip_ws(s: const u8[:], p: i64&) {
    while p < s.len && (s[p] == 32 || s[p] == 9 || s[p] == 10 || s[p] == 13) {
        p += 1;
    }
}

fn read_str(s: const u8[:], p: i64&) -> i64, i64, bool {
    if p >= s.len || s[p] != 34 {
        return 0, 0, false;
    }
    p += 1;
    let st = p;
    while p < s.len && s[p] != 34 {
        p += 1;
    }
    if p >= s.len {
        return 0, 0, false;
    }
    let en = p;
    p += 1;
    return st, en, true;
}

fn read_scalar(s: const u8[:], p: i64&) -> i64, i64, bool {
    skip_ws(s, p);
    if p >= s.len {
        return 0, 0, false;
    }
    if s[p] == 34 {
        return read_str(s, p);
    }
    let st = p;
    while p < s.len && s[p] != 44 && s[p] != 125 && s[p] != 32 && s[p] != 10 {
        p += 1;
    }
    return st, p, p > st;
}
