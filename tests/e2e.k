import std;
import json_table from "..";

fn main() {
    var tbl = json_table::Table { .. };
    let rc = json_table::records_to_rows("[{\"id\":1,\"name\":\"a\"},{\"id\":2,\"role\":\"ops\"}]", tbl);
    assert(rc == 0 && tbl.row_count == 2 && tbl.col_count == 3);
    assert(json_table::get_cell(tbl, 0, 0) == "1" && json_table::get_cell(tbl, 0, 1) == "a");
    assert(json_table::get_cell(tbl, 1, 1) == "" && json_table::get_cell(tbl, 1, 2) == "ops");

    let rc_bad = json_table::records_to_rows("{\"id\":1}", tbl);
    assert(rc_bad == 1 && json_table::table_diagnostic(rc_bad) == "expected_array");
    assert(tbl.row_count == 2);
    print("E2E OK");
}
