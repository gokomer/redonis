package redonis

import "core:strconv"

import "./resp3"

// ---------------------------------------------------------------------------
// Hash Commands
// ---------------------------------------------------------------------------

client_hset :: proc(c: ^Client, key: string, kvs: ..string) -> (i64, Error) {
	cmd := command_build("HSET", key)
	command_append_strings(&cmd, ..kvs)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_hsetnx :: proc(c: ^Client, key, field, value: string) -> (bool, Error) {
	cmd := command_build("HSETNX", key, field, value)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n == 1, nil
}

client_hget :: proc(c: ^Client, key, field: string) -> (string, Error) {
	cmd := command_build("HGET", key, field)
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

client_hgetall :: proc(c: ^Client, key: string) -> (map[string]string, Error) {
	cmd := command_build("HGETALL", key)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	result := make(map[string]string)

	if val.type == .Map {
		for entry in val.variant.map_entries {
			k, _ := resp3.value_as_string(entry.key)
			v, _ := resp3.value_as_string(entry.val)
			result[k] = v
		}
	} else if val.type == .Array {
		arr := val.variant.array_val
		for i := 0; i < len(arr); i += 2 {
			k, _ := resp3.value_as_string(arr[i])
			v := ""
			if i + 1 < len(arr) {
				v, _ = resp3.value_as_string(arr[i + 1])
			}
			result[k] = v
		}
	}

	return result, nil
}

client_hdel :: proc(c: ^Client, key: string, fields: ..string) -> (i64, Error) {
	cmd := command_build("HDEL", key)
	command_append_strings(&cmd, ..fields)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_hexists :: proc(c: ^Client, key, field: string) -> (bool, Error) {
	cmd := command_build("HEXISTS", key, field)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n == 1, nil
}

client_hkeys :: proc(c: ^Client, key: string) -> ([dynamic]string, Error) {
	cmd := command_build("HKEYS", key)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	arr, ok := resp3.value_as_array(val)
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from HKEYS"}
	}

	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return result, nil
}

client_hvals :: proc(c: ^Client, key: string) -> ([dynamic]string, Error) {
	cmd := command_build("HVALS", key)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	arr, ok := resp3.value_as_array(val)
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from HVALS"}
	}

	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return result, nil
}

client_hlen :: proc(c: ^Client, key: string) -> (i64, Error) {
	cmd := command_build("HLEN", key)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_hincrby :: proc(c: ^Client, key, field: string, increment: i64) -> (i64, Error) {
	cmd := command_build("HINCRBY", key, field)
	command_append_i64(&cmd, increment)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_hincrbyfloat :: proc(c: ^Client, key, field: string, increment: f64) -> (string, Error) {
	cmd := command_build("HINCRBYFLOAT", key, field)
	command_append_f64(&cmd, increment)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return "", err
	}
	defer resp3.value_destroy(&val)
	s, _ := resp3.value_as_string(val)
	return s, nil
}

client_hmget :: proc(c: ^Client, key: string, fields: ..string) -> ([dynamic]string, Error) {
	cmd := command_build("HMGET", key)
	command_append_strings(&cmd, ..fields)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	arr, ok := resp3.value_as_array(val)
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from HMGET"}
	}

	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		if !resp3.value_is_null(elem) {
			s, _ := resp3.value_as_string(elem)
			result[i] = s
		}
	}
	return result, nil
}

client_hmset :: proc(c: ^Client, key: string, kvs: ..string) -> (bool, Error) {
	cmd := command_build("HMSET", key)
	command_append_strings(&cmd, ..kvs)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_hscan :: proc(c: ^Client, key: string, cursor: i64, match := "", count := 0) -> (next_cursor: i64, fields: []string, err: Error) {
	cmd := command_build("HSCAN", key)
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
		return 0, nil, Redis_Error{code = "ERR", message = "Expected array response from HSCAN"}
	}

	next_str, _ := resp3.value_as_string(arr[0])
	next_cursor, _ = strconv.parse_i64(next_str)

	fields_arr, fields_ok := resp3.value_as_array(arr[1])
	if !fields_ok {
		return next_cursor, nil, nil
	}
	result := make([dynamic]string, len(fields_arr))
	for elem, i in fields_arr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return next_cursor, result[:], nil
}
