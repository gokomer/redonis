package redonis

import "./resp3"

// ---------------------------------------------------------------------------
// Stream Commands
// ---------------------------------------------------------------------------

Stream_Entry :: struct {
	id:     string,
	fields: []string,
}

client_xadd :: proc(c: ^Client, key: string, id: string, fields: ..string) -> (string, Error) {
	cmd := command_build("XADD", key, id)
	command_append_strings(&cmd, ..fields)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return "", err
	}
	defer resp3.value_destroy(&val)
	s, _ := resp3.value_as_string(val)
	return s, nil
}

client_xread :: proc(c: ^Client, count := 0, block := 0, streams: ..[]string) -> ([dynamic]Stream_Entry, Error) {
	cmd := command_build("XREAD")
	if count > 0 {
		append(&cmd, "COUNT")
		command_append_int(&cmd, count)
	}
	if block > 0 {
		append(&cmd, "BLOCK")
		command_append_int(&cmd, block)
	}
	append(&cmd, "STREAMS")
	for stream in streams {
		append(&cmd, stream[0])
	}
	for stream in streams {
		append(&cmd, stream[1])
	}

	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	if resp3.value_is_null(val) {
		return nil, nil
	}

	result := make([dynamic]Stream_Entry)
	arr, ok := resp3.value_as_array(val)
	if !ok {
		return result, nil
	}

	for stream_resp in arr {
		stream_arr, _ := resp3.value_as_array(stream_resp)
		if len(stream_arr) < 2 {
			continue
		}
		entries_arr, _ := resp3.value_as_array(stream_arr[1])
		for entry_resp in entries_arr {
			entry_arr, _ := resp3.value_as_array(entry_resp)
			if len(entry_arr) < 2 {
				continue
			}
			eid, _ := resp3.value_as_string(entry_arr[0])
			fields_arr, _ := resp3.value_as_array(entry_arr[1])
			fields_list := make([dynamic]string, len(fields_arr))
			for f, j in fields_arr {
				fields_list[j], _ = resp3.value_as_string(f)
			}
			append(&result, Stream_Entry{id = eid, fields = fields_list[:]})
		}
	}

	return result, nil
}

client_xrange :: proc(c: ^Client, key, start, end: string, count := 0) -> ([dynamic]Stream_Entry, Error) {
	cmd := command_build("XRANGE", key, start, end)
	if count > 0 {
		append(&cmd, "COUNT")
		command_append_int(&cmd, count)
	}
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	return parse_stream_entries(val)
}

client_xrevrange :: proc(c: ^Client, key, end, start: string, count := 0) -> ([dynamic]Stream_Entry, Error) {
	cmd := command_build("XREVRANGE", key, end, start)
	if count > 0 {
		append(&cmd, "COUNT")
		command_append_int(&cmd, count)
	}
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	return parse_stream_entries(val)
}

client_xlen :: proc(c: ^Client, key: string) -> (i64, Error) {
	cmd := command_build("XLEN", key)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_xdel :: proc(c: ^Client, key: string, ids: ..string) -> (i64, Error) {
	cmd := command_build("XDEL", key)
	command_append_strings(&cmd, ..ids)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_xtrim :: proc(c: ^Client, key: string, maxlen := i64(0)) -> (i64, Error) {
	cmd := command_build("XTRIM", key, "MAXLEN", "~")
	command_append_i64(&cmd, maxlen)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_xreadgroup :: proc(c: ^Client, group, consumer: string, count := 0, block := 0, noack := false, streams: ..[]string) -> ([dynamic]Stream_Entry, Error) {
	cmd := command_build("XREADGROUP", "GROUP", group, consumer)
	if count > 0 {
		append(&cmd, "COUNT")
		command_append_int(&cmd, count)
	}
	if block > 0 {
		append(&cmd, "BLOCK")
		command_append_int(&cmd, block)
	}
	if noack {
		append(&cmd, "NOACK")
	}
	append(&cmd, "STREAMS")
	for stream in streams {
		append(&cmd, stream[0])
	}
	for stream in streams {
		append(&cmd, stream[1])
	}

	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	if resp3.value_is_null(val) {
		return nil, nil
	}

	result := make([dynamic]Stream_Entry)
	arr, ok := resp3.value_as_array(val)
	if !ok {
		return result, nil
	}

	for stream_resp in arr {
		stream_arr, _ := resp3.value_as_array(stream_resp)
		if len(stream_arr) < 2 {
			continue
		}
		entries_arr, _ := resp3.value_as_array(stream_arr[1])
		for entry_resp in entries_arr {
			entry_arr, _ := resp3.value_as_array(entry_resp)
			if len(entry_arr) < 2 {
				continue
			}
			eid, _ := resp3.value_as_string(entry_arr[0])
			fields_arr, _ := resp3.value_as_array(entry_arr[1])
			fields_list := make([dynamic]string, len(fields_arr))
			for f, j in fields_arr {
				fields_list[j], _ = resp3.value_as_string(f)
			}
			append(&result, Stream_Entry{id = eid, fields = fields_list[:]})
		}
	}

	return result, nil
}

client_xgroup_create :: proc(c: ^Client, key, group, id: string, mkstream := false) -> (bool, Error) {
	cmd := command_build("XGROUP", "CREATE", key, group, id)
	if mkstream {
		append(&cmd, "MKSTREAM")
	}
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_xgroup_destroy :: proc(c: ^Client, key, group: string) -> (bool, Error) {
	cmd := command_build("XGROUP", "DESTROY", key, group)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n == 1, nil
}

client_xgroup_createconsumer :: proc(c: ^Client, key, group, consumer: string) -> (bool, Error) {
	cmd := command_build("XGROUP", "CREATECONSUMER", key, group, consumer)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n == 1, nil
}

client_xgroup_delconsumer :: proc(c: ^Client, key, group, consumer: string) -> (i64, Error) {
	cmd := command_build("XGROUP", "DELCONSUMER", key, group, consumer)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_xack :: proc(c: ^Client, key, group: string, ids: ..string) -> (i64, Error) {
	cmd := command_build("XACK", key, group)
	command_append_strings(&cmd, ..ids)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_xclaim :: proc(c: ^Client, key, group, consumer: string, min_idle: i64, ids: ..string) -> ([dynamic]Stream_Entry, Error) {
	cmd := command_build("XCLAIM", key, group, consumer)
	command_append_i64(&cmd, min_idle)
	command_append_strings(&cmd, ..ids)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)
	return parse_stream_entries(val)
}

client_xpending :: proc(c: ^Client, key, group: string) -> (resp3.Value, Error) {
	cmd := command_build("XPENDING", key, group)
	return client_execute_cmd(c, cmd)
}

@(private)
parse_stream_entries :: proc(val: resp3.Value) -> ([dynamic]Stream_Entry, Error) {
	result := make([dynamic]Stream_Entry)
	arr, ok := resp3.value_as_array(val)
	if !ok {
		return result, nil
	}

	for entry_resp in arr {
		entry_arr, _ := resp3.value_as_array(entry_resp)
		if len(entry_arr) < 2 {
			continue
		}
		eid, _ := resp3.value_as_string(entry_arr[0])
		fields_arr, _ := resp3.value_as_array(entry_arr[1])
		fields_list := make([dynamic]string, len(fields_arr))
		for f, j in fields_arr {
			fields_list[j], _ = resp3.value_as_string(f)
		}
		append(&result, Stream_Entry{id = eid, fields = fields_list[:]})
	}
	return result, nil
}
