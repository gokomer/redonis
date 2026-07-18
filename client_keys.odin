package redonis

import "core:strconv"

import "./resp3"

// ---------------------------------------------------------------------------
// Key Commands
// ---------------------------------------------------------------------------

client_del :: proc(c: ^Client, keys: ..string) -> (i64, Error) {
	cmd := command_build("DEL")
	command_append_strings(&cmd, ..keys)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_exists :: proc(c: ^Client, keys: ..string) -> (i64, Error) {
	cmd := command_build("EXISTS")
	command_append_strings(&cmd, ..keys)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_expire :: proc(c: ^Client, key: string, seconds: i64) -> (bool, Error) {
	cmd := command_build("EXPIRE", key)
	command_append_i64(&cmd, seconds)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n == 1, nil
}

client_expireat :: proc(c: ^Client, key: string, timestamp: i64) -> (bool, Error) {
	cmd := command_build("EXPIREAT", key)
	command_append_i64(&cmd, timestamp)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n == 1, nil
}

client_ttl :: proc(c: ^Client, key: string) -> (i64, Error) {
	cmd := command_build("TTL", key)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_pttl :: proc(c: ^Client, key: string) -> (i64, Error) {
	cmd := command_build("PTTL", key)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_persist :: proc(c: ^Client, key: string) -> (bool, Error) {
	cmd := command_build("PERSIST", key)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n == 1, nil
}

client_keys :: proc(c: ^Client, pattern: string) -> ([dynamic]string, Error) {
	cmd := command_build("KEYS", pattern)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	arr, ok := resp3.value_as_array(val)
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from KEYS"}
	}

	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return result, nil
}

client_type :: proc(c: ^Client, key: string) -> (string, Error) {
	cmd := command_build("TYPE", key)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return "", err
	}
	defer resp3.value_destroy(&val)
	s, _ := resp3.value_as_string(val)
	return s, nil
}

client_rename :: proc(c: ^Client, key, newkey: string) -> (bool, Error) {
	cmd := command_build("RENAME", key, newkey)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_renamenx :: proc(c: ^Client, key, newkey: string) -> (bool, Error) {
	cmd := command_build("RENAMENX", key, newkey)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n == 1, nil
}

client_dbsize :: proc(c: ^Client) -> (i64, Error) {
	cmd := command_build("DBSIZE")
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_flushdb :: proc(c: ^Client, async := false) -> (bool, Error) {
	cmd: [dynamic]string
	if async {
		cmd = command_build("FLUSHDB", "ASYNC")
	} else {
		cmd = command_build("FLUSHDB")
	}
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_flushall :: proc(c: ^Client, async := false) -> (bool, Error) {
	cmd: [dynamic]string
	if async {
		cmd = command_build("FLUSHALL", "ASYNC")
	} else {
		cmd = command_build("FLUSHALL")
	}
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_randomkey :: proc(c: ^Client) -> (string, Error) {
	cmd := command_build("RANDOMKEY")
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return "", err
	}
	defer resp3.value_destroy(&val)
	if resp3.value_is_null(val) {
		return "", nil
	}
	s, _ := resp3.value_as_string(val)
	return s, nil
}

client_move :: proc(c: ^Client, key: string, db: int) -> (bool, Error) {
	cmd := command_build("MOVE", key)
	command_append_int(&cmd, db)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n == 1, nil
}

client_copy :: proc(c: ^Client, source, dest: string, replace := false) -> (bool, Error) {
	cmd := command_build("COPY", source, dest)
	if replace {
		append(&cmd, "REPLACE")
	}
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n == 1, nil
}

client_scan :: proc(c: ^Client, cursor: i64, match := "", count := 0) -> (next_cursor: i64, keys: []string, err: Error) {
	cmd := command_build("SCAN")
	command_append_i64(&cmd, cursor)
	if match != "" {
		append(&cmd, "MATCH", match)
	}
	if count > 0 {
		append(&cmd, "COUNT")
		command_append_int(&cmd, count)
	}
	val, verr := client_execute_cmd(c, cmd)
	if verr != nil {
		return 0, nil, verr
	}
	defer resp3.value_destroy(&val)

	arr, ok := resp3.value_as_array(val)
	if !ok || len(arr) < 2 {
		return 0, nil, Redis_Error{code = "ERR", message = "Expected array response from SCAN"}
	}

	next_str, _ := resp3.value_as_string(arr[0])
	next_cursor, _ = strconv.parse_i64(next_str)

	keys_arr, keys_ok := resp3.value_as_array(arr[1])
	if !keys_ok {
		return next_cursor, nil, nil
	}
	result := make([dynamic]string, len(keys_arr))
	for elem, i in keys_arr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return next_cursor, result[:], nil
}
