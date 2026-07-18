package redonis

import "core:strconv"

import "./resp3"

// ---------------------------------------------------------------------------
// Set Commands
// ---------------------------------------------------------------------------

client_sadd :: proc(c: ^Client, key: string, members: ..string) -> (i64, Error) {
	cmd := command_build("SADD", key)
	command_append_strings(&cmd, ..members)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_srem :: proc(c: ^Client, key: string, members: ..string) -> (i64, Error) {
	cmd := command_build("SREM", key)
	command_append_strings(&cmd, ..members)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_smembers :: proc(c: ^Client, key: string) -> ([dynamic]string, Error) {
	cmd := command_build("SMEMBERS", key)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	arr, ok := resp3.value_as_array(val)
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from SMEMBERS"}
	}
	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return result, nil
}

client_sismember :: proc(c: ^Client, key, member: string) -> (bool, Error) {
	cmd := command_build("SISMEMBER", key, member)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n == 1, nil
}

client_scard :: proc(c: ^Client, key: string) -> (i64, Error) {
	cmd := command_build("SCARD", key)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_spop :: proc(c: ^Client, key: string, count := 0) -> ([dynamic]string, Error) {
	cmd := command_build("SPOP", key)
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
	s, ok := resp3.value_as_string(val)
	if ok && count == 0 {
		result := make([dynamic]string, 1)
		result[0] = s
		return result, nil
	}
	arr, _ := resp3.value_as_array(val)
	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		member, _ := resp3.value_as_string(elem)
		result[i] = member
	}
	return result, nil
}

client_srandmember :: proc(c: ^Client, key: string, count := 0) -> ([dynamic]string, Error) {
	cmd := command_build("SRANDMEMBER", key)
	if count != 0 {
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
	s, ok := resp3.value_as_string(val)
	if ok && count == 0 {
		result := make([dynamic]string, 1)
		result[0] = s
		return result, nil
	}
	arr, _ := resp3.value_as_array(val)
	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		member, _ := resp3.value_as_string(elem)
		result[i] = member
	}
	return result, nil
}

client_smove :: proc(c: ^Client, source, dest, member: string) -> (bool, Error) {
	cmd := command_build("SMOVE", source, dest, member)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n == 1, nil
}

client_sunion :: proc(c: ^Client, keys: ..string) -> ([dynamic]string, Error) {
	cmd := command_build("SUNION")
	command_append_strings(&cmd, ..keys)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	arr, ok := resp3.value_as_array(val)
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from SUNION"}
	}
	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return result, nil
}

client_sunionstore :: proc(c: ^Client, dest: string, keys: ..string) -> (i64, Error) {
	cmd := command_build("SUNIONSTORE", dest)
	command_append_strings(&cmd, ..keys)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_sinter :: proc(c: ^Client, keys: ..string) -> ([dynamic]string, Error) {
	cmd := command_build("SINTER")
	command_append_strings(&cmd, ..keys)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	arr, ok := resp3.value_as_array(val)
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from SINTER"}
	}
	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return result, nil
}

client_sinterstore :: proc(c: ^Client, dest: string, keys: ..string) -> (i64, Error) {
	cmd := command_build("SINTERSTORE", dest)
	command_append_strings(&cmd, ..keys)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_sdiff :: proc(c: ^Client, keys: ..string) -> ([dynamic]string, Error) {
	cmd := command_build("SDIFF")
	command_append_strings(&cmd, ..keys)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	arr, ok := resp3.value_as_array(val)
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from SDIFF"}
	}
	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return result, nil
}

client_sdiffstore :: proc(c: ^Client, dest: string, keys: ..string) -> (i64, Error) {
	cmd := command_build("SDIFFSTORE", dest)
	command_append_strings(&cmd, ..keys)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_sscan :: proc(c: ^Client, key: string, cursor: i64, match := "", count := 0) -> (next_cursor: i64, members: []string, err: Error) {
	cmd := command_build("SSCAN", key)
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
		return 0, nil, Redis_Error{code = "ERR", message = "Expected array response from SSCAN"}
	}

	next_str, _ := resp3.value_as_string(arr[0])
	next_cursor, _ = strconv.parse_i64(next_str)

	members_arr, members_ok := resp3.value_as_array(arr[1])
	if !members_ok {
		return next_cursor, nil, nil
	}
	result := make([dynamic]string, len(members_arr))
	for elem, i in members_arr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return next_cursor, result[:], nil
}

client_smismember :: proc(c: ^Client, key: string, members: ..string) -> ([dynamic]bool, Error) {
	cmd := command_build("SMISMEMBER", key)
	command_append_strings(&cmd, ..members)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	arr, ok := resp3.value_as_array(val)
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from SMISMEMBER"}
	}
	result := make([dynamic]bool, len(arr))
	for elem, i in arr {
		n, _ := resp3.value_as_int(elem)
		result[i] = n == 1
	}
	return result, nil
}
