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

    // Out-of-bounds cell, empty array, malformed records, capacity limits & diagnostics
    assert(json_table::get_cell(tbl, -1, 0) == "");
    var t2 = json_table::Table { .. };
    assert(json_table::records_to_rows(" [ ] ", t2) == 0 && t2.row_count == 0);
    assert(json_table::records_to_rows("[]x", t2) == 1);
    assert(json_table::records_to_rows("[1]", t2) == 2);
    assert(json_table::records_to_rows("[{},{},{},{},{},{},{},{},{}]", t2) == 3);
    assert(json_table::records_to_rows("[{1:2}]", t2) == 2);
    assert(json_table::records_to_rows("[{\"unterm", t2) == 2);
    assert(json_table::records_to_rows("[{\"a\" 1}]", t2) == 2);
    assert(json_table::records_to_rows("[{\"a\":", t2) == 2);
    assert(json_table::records_to_rows("[{\"c1\":1,\"c2\":2,\"c3\":3,\"c4\":4,\"c5\":5,\"c6\":6,\"c7\":7,\"c8\":8,\"c9\":9}]", t2) == 3);
    assert(json_table::records_to_rows("[{\"a\":1 x}]", t2) == 2);
    assert(json_table::records_to_rows("[{\"a\":1}x]", t2) == 1);
    assert(json_table::records_to_rows("[{\"a\":1}]x", t2) == 1);
    assert(json_table::table_diagnostic(0) == "ok");
    assert(json_table::table_diagnostic(2) == "invalid_record");
    assert(json_table::table_diagnostic(3) == "capacity_exceeded");
    assert(json_table::header(tbl, 0) == "id" && json_table::header(tbl, 2) == "role" && json_table::header(tbl, 9) == "");
    assert(json_table::has_cell(tbl, 0, 1) && !json_table::has_cell(tbl, 1, 1) && !json_table::has_cell(tbl, 9, 0));
    assert(json_table::get_cell_by_name(tbl, 1, "role") == "ops" && json_table::get_cell_by_name(tbl, 0, "missing") == "");
    var csv = str("");
    assert(json_table::to_csv(tbl, csv) == 2 && csv[..] == "id,name,role\n1,a,\n2,,ops\n");
    print("E2E OK");
}
