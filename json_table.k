namespace json_table;

import std;
import .internal.json_table_core;

struct Cell {
    text:    u8[..31] = "",
    present: bool     = false,
}

struct Table {
    headers:   u8[..31][8] = [""; 8],
    col_count: i64         = 0,
    row_count: i64         = 0,
    cells:     Cell[64]    = [Cell { .. }; 64],
}

inline fn table_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 {
        return "ok";
    }
    if rc == 1 {
        return "expected_array";
    }
    if rc == 2 {
        return "invalid_record";
    }
    return "capacity_exceeded";
}

fn find_col(t: Table&, name: const u8[:]) -> i64 {
    for i in t.col_count {
        if t.headers[i & 7][..] == name {
            return i;
        }
    }
    return -1;
}

inline fn header(t: Table&, col: i64) -> const u8[:] {
    if col < 0 || col >= t.col_count {
        return "";
    }
    return t.headers[col & 7][..];
}

inline fn has_cell(t: Table&, row: i64, col: i64) -> bool {
    if row < 0 || row >= t.row_count || col < 0 || col >= t.col_count {
        return false;
    }
    return t.cells[(row * 8 + col) & 63].present;
}

inline fn get_cell(t: Table&, row: i64, col: i64) -> const u8[:] {
    if row < 0 || row >= t.row_count || col < 0 || col >= t.col_count {
        return "";
    }
    return t.cells[(row * 8 + col) & 63].text[..];
}

inline fn get_cell_by_name(t: Table&, row: i64, col_name: const u8[:]) -> const u8[:] {
    let col = find_col(t, col_name);
    if col < 0 {
        return "";
    }
    return get_cell(t, row, col);
}

fn to_csv(t: Table&, out: u8[>..]&) -> i64 {
    if t.col_count == 0 {
        return 0;
    }
    for c in t.col_count {
        if c > 0 { out.push(44); }
        out.append(t.headers[c & 7][..]);
    }
    out.push(10);
    for r in t.row_count {
        for c in t.col_count {
            if c > 0 { out.push(44); }
            let cell = t.cells[(r * 8 + c) & 63];
            if cell.present {
                out.append(cell.text[..]);
            }
        }
        out.push(10);
    }
    return t.row_count;
}

fn parse_into(src: const u8[:], next: Table&) -> i64 {
    var p: i64 = 0;
    let n = src.len;
    json_table_core::skip_ws(src, p);
    if p >= n || src[p] != 91 {
        return 1;
    }
    p += 1;
    json_table_core::skip_ws(src, p);
    if p < n && src[p] == 93 {
        p += 1;
        json_table_core::skip_ws(src, p);
        if p != n {
            return 1;
        }
        return 0;
    }
    while p < n {
        json_table_core::skip_ws(src, p);
        if p >= n || src[p] != 123 {
            return 2;
        }
        if next.row_count >= 8 {
            return 3;
        }
        let r = next.row_count;
        p += 1;
        json_table_core::skip_ws(src, p);
        if p < n && src[p] == 125 {
            p += 1;
        } else {
            while p < n {
                json_table_core::skip_ws(src, p);
                let ks, ke, ok_k = json_table_core::read_str(src, p);
                if !ok_k || ke - ks > 31 {
                    return 2;
                }
                json_table_core::skip_ws(src, p);
                if p >= n || src[p] != 58 {
                    return 2;
                }
                p += 1;
                let vs, ve, ok_v = json_table_core::read_scalar(src, p);
                if !ok_v || ve - vs > 31 {
                    return 2;
                }
                let k = src[ks..ke];
                var col_idx = find_col(next, k);
                if col_idx < 0 {
                    if next.col_count >= 8 {
                        return 3;
                    }
                    col_idx = next.col_count;
                    next.headers[col_idx & 7] = k;
                    next.col_count += 1;
                }
                next.cells[(r * 8 + col_idx) & 63] = Cell { text: src[vs..ve], present: true };
                json_table_core::skip_ws(src, p);
                if p < n && src[p] == 44 {
                    p += 1;
                } else if p < n && src[p] == 125 {
                    p += 1;
                    break;
                } else {
                    return 2;
                }
            }
        }
        next.row_count += 1;
        json_table_core::skip_ws(src, p);
        if p < n && src[p] == 44 {
            p += 1;
        } else if p < n && src[p] == 93 {
            p += 1;
            break;
        } else {
            return 1;
        }
    }
    json_table_core::skip_ws(src, p);
    if p != n {
        return 1;
    }
    return 0;
}

fn records_to_rows(src: const u8[:], out: Table&) -> i64 {
    if out.row_count == 0 && out.col_count == 0 {
        let rc = parse_into(src, out);
        if rc != 0 {
            out.row_count = 0;
            out.col_count = 0;
        }
        return rc;
    }
    var next = Table { .. };
    let rc = parse_into(src, next);
    if rc != 0 {
        return rc;
    }
    out = next;
    return 0;
}
