import std;
import json_table from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for rows in 0..4 {
        for extra_col in 2 {
            for valid_arr in 2 {
                for valid_obj in 2 {
                    var s = str(if valid_arr == 1 { "[" } else { "{" });
                    for r in rows {
                        if r > 0 { s.append(","); }
                        if valid_obj == 1 {
                            s.append("{\"a\":1");
                            if extra_col == 1 && r == rows - 1 {
                                s.append(",\"b\":2");
                            }
                            s.append("}");
                        } else {
                            s.append("123");
                        }
                    }
                    s.append(if valid_arr == 1 { "]" } else { "}" });
                    let expected = valid_arr == 1 && (rows == 0 || valid_obj == 1);
                    let want_cols = if rows == 0 { 0 } else if extra_col == 1 { 2 } else { 1 };
                    var tbl = json_table::Table { .. };
                    let rc = json_table::records_to_rows(s[..], tbl);
                    let actual = rc == 0;
                    let post = if expected {
                        tbl.row_count == rows && tbl.col_count == want_cols
                            && (rows == 0 || (json_table::header(tbl, 0) == "a" && json_table::has_cell(tbl, 0, 0) && json_table::get_cell_by_name(tbl, 0, "a") == "1"))
                    } else {
                        tbl.row_count == 0 && rc != 0
                    };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
}
