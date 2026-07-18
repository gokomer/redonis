package redonis

import "core:strconv"

import "./resp3"

// ---------------------------------------------------------------------------
// Sorted Set Commands
// ---------------------------------------------------------------------------

ZAdd_Option :: enum {
	None,
	NX,
	XX,
	GT,
	LT,
	CH,
}

client_zadd :: proc(c: ^Client, key: string, option := ZAdd_Option.None, score_members: ..string) -> (i64, Error) {
	cmd := command_build("ZADD", key)

	switch option {
	case .NX:
		append(&cmd, "NX")
	case .XX:
		append(&cmd, "XX")
	case .GT:
		append(&cmd, "GT")
	case .LT:
		append(&cmd, "LT")
	case .CH:
		append(&cmd, "CH")
	case .None:
	}

	command_append_strings(&cmd, ..score_members)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_zrem :: proc(c: ^Client, key: string, members: ..string) -> (i64, Error) {
	cmd := command_build("ZREM", key)
	command_append_strings(&cmd, ..members)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_zscore :: proc(c: ^Client, key, member: string) -> (string, Error) {
	cmd := command_build("ZSCORE", key, member)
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

client_zrank :: proc(c: ^Client, key, member: string) -> (i64, Error) {
	cmd := command_build("ZRANK", key, member)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	if resp3.value_is_null(val) {
		return -1, nil
	}
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_zrevrank :: proc(c: ^Client, key, member: string) -> (i64, Error) {
	cmd := command_build("ZREVRANK", key, member)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	if resp3.value_is_null(val) {
		return -1, nil
	}
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_zcard :: proc(c: ^Client, key: string) -> (i64, Error) {
	cmd := command_build("ZCARD", key)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_zcount :: proc(c: ^Client, key, min, max: string) -> (i64, Error) {
	cmd := command_build("ZCOUNT", key, min, max)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_zrange :: proc(c: ^Client, key: string, start, stop: int, withscores := false) -> ([dynamic]string, Error) {
	cmd := command_build("ZRANGE", key)
	command_append_int(&cmd, start)
	command_append_int(&cmd, stop)
	if withscores {
		append(&cmd, "WITHSCORES")
	}
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	arr, ok := resp3.value_as_array(val)
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from ZRANGE"}
	}
	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return result, nil
}

client_zrevrange :: proc(c: ^Client, key: string, start, stop: int, withscores := false) -> ([dynamic]string, Error) {
	cmd := command_build("ZREVRANGE", key)
	command_append_int(&cmd, start)
	command_append_int(&cmd, stop)
	if withscores {
		append(&cmd, "WITHSCORES")
	}
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	arr, ok := resp3.value_as_array(val)
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from ZREVRANGE"}
	}
	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return result, nil
}

client_zrangebyscore :: proc(c: ^Client, key, min, max: string, withscores := false, offset := 0, count := 0) -> ([dynamic]string, Error) {
	cmd := command_build("ZRANGEBYSCORE", key, min, max)
	if withscores {
		append(&cmd, "WITHSCORES")
	}
	if count > 0 {
		append(&cmd, "LIMIT")
		command_append_int(&cmd, offset)
		command_append_int(&cmd, count)
	}
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	arr, ok := resp3.value_as_array(val)
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from ZRANGEBYSCORE"}
	}
	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return result, nil
}

client_zincrby :: proc(c: ^Client, key: string, increment: f64, member: string) -> (string, Error) {
	cmd := command_build("ZINCRBY", key)
	command_append_f64(&cmd, increment)
	append(&cmd, member)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return "", err
	}
	defer resp3.value_destroy(&val)
	s, _ := resp3.value_as_string(val)
	return s, nil
}

client_zremrangebyrank :: proc(c: ^Client, key: string, start, stop: int) -> (i64, Error) {
	cmd := command_build("ZREMRANGEBYRANK", key)
	command_append_int(&cmd, start)
	command_append_int(&cmd, stop)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_zremrangebyscore :: proc(c: ^Client, key, min, max: string) -> (i64, Error) {
	cmd := command_build("ZREMRANGEBYSCORE", key, min, max)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_zpopmin :: proc(c: ^Client, key: string, count := 0) -> ([dynamic]string, Error) {
	cmd := command_build("ZPOPMIN", key)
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
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from ZPOPMIN"}
	}
	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return result, nil
}

client_zpopmax :: proc(c: ^Client, key: string, count := 0) -> ([dynamic]string, Error) {
	cmd := command_build("ZPOPMAX", key)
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
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from ZPOPMAX"}
	}
	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return result, nil
}

client_zscan :: proc(c: ^Client, key: string, cursor: i64, match := "", count := 0) -> (next_cursor: i64, results: []string, err: Error) {
	cmd := command_build("ZSCAN", key)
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
		return 0, nil, Redis_Error{code = "ERR", message = "Expected array response from ZSCAN"}
	}

	next_str, _ := resp3.value_as_string(arr[0])
	next_cursor, _ = strconv.parse_i64(next_str)

	zarr, zarrok := resp3.value_as_array(arr[1])
	if !zarrok {
		return next_cursor, nil, nil
	}
	result := make([dynamic]string, len(zarr))
	for elem, i in zarr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return next_cursor, result[:], nil
}
