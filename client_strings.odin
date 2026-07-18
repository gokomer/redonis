package redonis

import "./resp3"

// ---------------------------------------------------------------------------
// String Commands
// ---------------------------------------------------------------------------

client_set :: proc(c: ^Client, key, value: string) -> (bool, Error) {
	cmd := command_build("SET", key, value)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_set_ex :: proc(c: ^Client, key, value: string, seconds: i64) -> (bool, Error) {
	cmd := command_build("SET", key, value, "EX")
	command_append_i64(&cmd, seconds)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_set_px :: proc(c: ^Client, key, value: string, milliseconds: i64) -> (bool, Error) {
	cmd := command_build("SET", key, value, "PX")
	command_append_i64(&cmd, milliseconds)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_set_nx :: proc(c: ^Client, key, value: string) -> (bool, Error) {
	cmd := command_build("SET", key, value, "NX")
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)

	if resp3.value_is_null(val) {
		return false, nil
	}
	return val.type == .Simple_String, nil
}

client_set_xx :: proc(c: ^Client, key, value: string) -> (bool, Error) {
	cmd := command_build("SET", key, value, "XX")
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)

	if resp3.value_is_null(val) {
		return false, nil
	}
	return val.type == .Simple_String, nil
}

client_get :: proc(c: ^Client, key: string) -> (string, Error) {
	cmd := command_build("GET", key)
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

client_getset :: proc(c: ^Client, key, value: string) -> (string, Error) {
	cmd := command_build("GETSET", key, value)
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

client_mget :: proc(c: ^Client, keys: ..string) -> ([dynamic]string, Error) {
	cmd := command_build("MGET")
	command_append_strings(&cmd, ..keys)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	arr, ok := resp3.value_as_array(val)
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from MGET"}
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

client_mset :: proc(c: ^Client, kvs: ..string) -> (bool, Error) {
	cmd := command_build("MSET")
	command_append_strings(&cmd, ..kvs)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_setnx :: proc(c: ^Client, key, value: string) -> (bool, Error) {
	cmd := command_build("SETNX", key, value)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n == 1, nil
}

client_setex :: proc(c: ^Client, key: string, seconds: i64, value: string) -> (bool, Error) {
	cmd := command_build("SETEX", key)
	command_append_i64(&cmd, seconds)
	append(&cmd, value)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_psetex :: proc(c: ^Client, key: string, milliseconds: i64, value: string) -> (bool, Error) {
	cmd := command_build("PSETEX", key)
	command_append_i64(&cmd, milliseconds)
	append(&cmd, value)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_append :: proc(c: ^Client, key, value: string) -> (i64, Error) {
	cmd := command_build("APPEND", key, value)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_strlen :: proc(c: ^Client, key: string) -> (i64, Error) {
	cmd := command_build("STRLEN", key)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_incr :: proc(c: ^Client, key: string) -> (i64, Error) {
	cmd := command_build("INCR", key)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_incrby :: proc(c: ^Client, key: string, increment: i64) -> (i64, Error) {
	cmd := command_build("INCRBY", key)
	command_append_i64(&cmd, increment)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_decr :: proc(c: ^Client, key: string) -> (i64, Error) {
	cmd := command_build("DECR", key)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_decrby :: proc(c: ^Client, key: string, decrement: i64) -> (i64, Error) {
	cmd := command_build("DECRBY", key)
	command_append_i64(&cmd, decrement)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_incrbyfloat :: proc(c: ^Client, key: string, increment: f64) -> (string, Error) {
	cmd := command_build("INCRBYFLOAT", key)
	command_append_f64(&cmd, increment)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return "", err
	}
	defer resp3.value_destroy(&val)
	s, _ := resp3.value_as_string(val)
	return s, nil
}

client_getrange :: proc(c: ^Client, key: string, start, end: int) -> (string, Error) {
	cmd := command_build("GETRANGE", key)
	command_append_int(&cmd, start)
	command_append_int(&cmd, end)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return "", err
	}
	defer resp3.value_destroy(&val)
	s, _ := resp3.value_as_string(val)
	return s, nil
}

client_setrange :: proc(c: ^Client, key: string, offset: int, value: string) -> (i64, Error) {
	cmd := command_build("SETRANGE", key)
	command_append_int(&cmd, offset)
	append(&cmd, value)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_getdel :: proc(c: ^Client, key: string) -> (string, Error) {
	cmd := command_build("GETDEL", key)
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

client_getex :: proc(c: ^Client, key: string, ex := i64(0), px := i64(0)) -> (string, Error) {
	cmd := command_build("GETEX", key)
	if ex > 0 {
		append(&cmd, "EX")
		command_append_i64(&cmd, ex)
	}
	if px > 0 {
		append(&cmd, "PX")
		command_append_i64(&cmd, px)
	}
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
