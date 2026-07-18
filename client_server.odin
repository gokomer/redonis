package redonis

import "./resp3"

// ---------------------------------------------------------------------------
// Server Commands
// ---------------------------------------------------------------------------

client_info :: proc(c: ^Client, section := "") -> (string, Error) {
	cmd: [dynamic]string
	if section != "" {
		cmd = command_build("INFO", section)
	} else {
		cmd = command_build("INFO")
	}
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return "", err
	}
	defer resp3.value_destroy(&val)
	s, _ := resp3.value_as_string(val)
	return s, nil
}

client_time :: proc(c: ^Client) -> ([dynamic]string, Error) {
	cmd := command_build("TIME")
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	arr, ok := resp3.value_as_array(val)
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from TIME"}
	}

	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return result, nil
}

client_client_list :: proc(c: ^Client) -> (string, Error) {
	cmd := command_build("CLIENT", "LIST")
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return "", err
	}
	defer resp3.value_destroy(&val)
	s, _ := resp3.value_as_string(val)
	return s, nil
}

client_client_getname :: proc(c: ^Client) -> (string, Error) {
	cmd := command_build("CLIENT", "GETNAME")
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

client_client_setname :: proc(c: ^Client, name: string) -> (bool, Error) {
	cmd := command_build("CLIENT", "SETNAME", name)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_config_get :: proc(c: ^Client, parameter: string) -> (resp3.Value, Error) {
	cmd := command_build("CONFIG", "GET", parameter)
	return client_execute_cmd(c, cmd)
}

client_config_set :: proc(c: ^Client, parameter, value: string) -> (bool, Error) {
	cmd := command_build("CONFIG", "SET", parameter, value)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_command :: proc(c: ^Client) -> (resp3.Value, Error) {
	cmd := command_build("COMMAND")
	return client_execute_cmd(c, cmd)
}

// ---------------------------------------------------------------------------
// Generic Commands
// ---------------------------------------------------------------------------

client_touch :: proc(c: ^Client, keys: ..string) -> (i64, Error) {
	cmd := command_build("TOUCH")
	command_append_strings(&cmd, ..keys)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_unlink :: proc(c: ^Client, keys: ..string) -> (i64, Error) {
	cmd := command_build("UNLINK")
	command_append_strings(&cmd, ..keys)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_sort :: proc(c: ^Client, key: string, by := "", limit_offset := 0, limit_count := 0, desc := false, alpha := false, get_patterns: ..string) -> (resp3.Value, Error) {
	cmd := command_build("SORT", key)
	if by != "" {
		append(&cmd, "BY", by)
	}
	if limit_count > 0 {
		append(&cmd, "LIMIT")
		command_append_int(&cmd, limit_offset)
		command_append_int(&cmd, limit_count)
	}
	for pattern in get_patterns {
		append(&cmd, "GET", pattern)
	}
	if desc {
		append(&cmd, "DESC")
	}
	if alpha {
		append(&cmd, "ALPHA")
	}
	return client_execute_cmd(c, cmd)
}

// ---------------------------------------------------------------------------
// Raw Execute (advanced usage)
// ---------------------------------------------------------------------------

client_raw :: proc(c: ^Client, args: ..string) -> (resp3.Value, Error) {
	return client_execute_args(c, ..args)
}
