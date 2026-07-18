package redonis

import "./resp3"

// ---------------------------------------------------------------------------
// List Commands
// ---------------------------------------------------------------------------

client_lpush :: proc(c: ^Client, key: string, values: ..string) -> (i64, Error) {
	cmd := command_build("LPUSH", key)
	command_append_strings(&cmd, ..values)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_rpush :: proc(c: ^Client, key: string, values: ..string) -> (i64, Error) {
	cmd := command_build("RPUSH", key)
	command_append_strings(&cmd, ..values)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_lpop :: proc(c: ^Client, key: string, count := 0) -> ([dynamic]string, Error) {
	cmd := command_build("LPOP", key)
	if count > 0 {
		command_append_int(&cmd, count)
	}
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	if resp3.value_is_null(val) {
		return nil, nil
	}

	arr, ok := resp3.value_as_array(val)
	if ok && count > 0 {
		result := make([dynamic]string, len(arr))
		for elem, i in arr {
			s, _ := resp3.value_as_string(elem)
			result[i] = s
		}
		return result, nil
	}

	s, _ := resp3.value_as_string(val)
	result := make([dynamic]string, 1)
	result[0] = s
	return result, nil
}

client_rpop :: proc(c: ^Client, key: string, count := 0) -> ([dynamic]string, Error) {
	cmd := command_build("RPOP", key)
	if count > 0 {
		command_append_int(&cmd, count)
	}
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	if resp3.value_is_null(val) {
		return nil, nil
	}

	arr, ok := resp3.value_as_array(val)
	if ok && count > 0 {
		result := make([dynamic]string, len(arr))
		for elem, i in arr {
			s, _ := resp3.value_as_string(elem)
			result[i] = s
		}
		return result, nil
	}

	s, _ := resp3.value_as_string(val)
	result := make([dynamic]string, 1)
	result[0] = s
	return result, nil
}

client_llen :: proc(c: ^Client, key: string) -> (i64, Error) {
	cmd := command_build("LLEN", key)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_lrange :: proc(c: ^Client, key: string, start, stop: int) -> ([dynamic]string, Error) {
	cmd := command_build("LRANGE", key)
	command_append_int(&cmd, start)
	command_append_int(&cmd, stop)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	arr, ok := resp3.value_as_array(val)
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from LRANGE"}
	}

	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return result, nil
}

client_lindex :: proc(c: ^Client, key: string, index: int) -> (string, Error) {
	cmd := command_build("LINDEX", key)
	command_append_int(&cmd, index)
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

client_lset :: proc(c: ^Client, key: string, index: int, value: string) -> (bool, Error) {
	cmd := command_build("LSET", key)
	command_append_int(&cmd, index)
	append(&cmd, value)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_lrem :: proc(c: ^Client, key: string, count: int, value: string) -> (i64, Error) {
	cmd := command_build("LREM", key)
	command_append_int(&cmd, count)
	append(&cmd, value)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_ltrim :: proc(c: ^Client, key: string, start, stop: int) -> (bool, Error) {
	cmd := command_build("LTRIM", key)
	command_append_int(&cmd, start)
	command_append_int(&cmd, stop)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_blpop :: proc(c: ^Client, timeout: int, keys: ..string) -> ([dynamic]string, Error) {
	cmd := command_build("BLPOP")
	command_append_strings(&cmd, ..keys)
	command_append_int(&cmd, timeout)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	if resp3.value_is_null(val) {
		return nil, nil
	}
	arr, ok := resp3.value_as_array(val)
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from BLPOP"}
	}
	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return result, nil
}

client_brpop :: proc(c: ^Client, timeout: int, keys: ..string) -> ([dynamic]string, Error) {
	cmd := command_build("BRPOP")
	command_append_strings(&cmd, ..keys)
	command_append_int(&cmd, timeout)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	if resp3.value_is_null(val) {
		return nil, nil
	}
	arr, ok := resp3.value_as_array(val)
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from BRPOP"}
	}
	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return result, nil
}

client_linsert :: proc(c: ^Client, key: string, before: bool, pivot, value: string) -> (i64, Error) {
	cmd := command_build("LINSERT", key)
	if before {
		append(&cmd, "BEFORE")
	} else {
		append(&cmd, "AFTER")
	}
	append(&cmd, pivot, value)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_lpos :: proc(c: ^Client, key, element: string, rank := 0, count := 0, maxlen := 0) -> ([]int, Error) {
	cmd := command_build("LPOS", key, element)
	if rank > 0 {
		append(&cmd, "RANK")
		command_append_int(&cmd, rank)
	}
	if count > 0 {
		append(&cmd, "COUNT")
		command_append_int(&cmd, count)
	}
	if maxlen > 0 {
		append(&cmd, "MAXLEN")
		command_append_int(&cmd, maxlen)
	}
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	if resp3.value_is_null(val) {
		return nil, nil
	}

	arr, ok := resp3.value_as_array(val)
	if ok {
		result := make([dynamic]int, len(arr))
		for elem, i in arr {
			n, _ := resp3.value_as_int(elem)
			result[i] = int(n)
		}
		return result[:], nil
	}

	n, _ := resp3.value_as_int(val)
	result := make([dynamic]int, 1)
	result[0] = int(n)
	return result[:], nil
}
