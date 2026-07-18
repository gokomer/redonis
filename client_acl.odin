package redonis

import "./resp3"

// ---------------------------------------------------------------------------
// ACL Commands
// ---------------------------------------------------------------------------

client_acl_list :: proc(c: ^Client) -> ([dynamic]string, Error) {
	cmd := command_build("ACL", "LIST")
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	arr, ok := resp3.value_as_array(val)
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from ACL LIST"}
	}

	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return result, nil
}

client_acl_users :: proc(c: ^Client) -> ([dynamic]string, Error) {
	cmd := command_build("ACL", "USERS")
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	arr, ok := resp3.value_as_array(val)
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from ACL USERS"}
	}

	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return result, nil
}

client_acl_getuser :: proc(c: ^Client, username: string) -> (resp3.Value, Error) {
	cmd := command_build("ACL", "GETUSER", username)
	return client_execute_cmd(c, cmd)
}

client_acl_setuser :: proc(c: ^Client, username: string, rules: ..string) -> (bool, Error) {
	cmd := command_build("ACL", "SETUSER", username)
	command_append_strings(&cmd, ..rules)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_acl_deluser :: proc(c: ^Client, users: ..string) -> (i64, Error) {
	cmd := command_build("ACL", "DELUSER")
	command_append_strings(&cmd, ..users)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_acl_cat :: proc(c: ^Client, category := "") -> ([dynamic]string, Error) {
	cmd: [dynamic]string
	if category != "" {
		cmd = command_build("ACL", "CAT", category)
	} else {
		cmd = command_build("ACL", "CAT")
	}
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	arr, ok := resp3.value_as_array(val)
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from ACL CAT"}
	}

	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		s, _ := resp3.value_as_string(elem)
		result[i] = s
	}
	return result, nil
}

client_acl_genpass :: proc(c: ^Client, bits := 0) -> (string, Error) {
	cmd := command_build("ACL", "GENPASS")
	if bits > 0 {
		command_append_int(&cmd, bits)
	}
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return "", err
	}
	defer resp3.value_destroy(&val)
	s, _ := resp3.value_as_string(val)
	return s, nil
}

client_acl_whoami :: proc(c: ^Client) -> (string, Error) {
	cmd := command_build("ACL", "WHOAMI")
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return "", err
	}
	defer resp3.value_destroy(&val)
	s, _ := resp3.value_as_string(val)
	return s, nil
}

client_acl_log :: proc(c: ^Client, count := 0, reset := false) -> (resp3.Value, Error) {
	cmd := command_build("ACL", "LOG")
	if count > 0 {
		command_append_int(&cmd, count)
	}
	if reset {
		append(&cmd, "RESET")
	}
	return client_execute_cmd(c, cmd)
}

client_acl_save :: proc(c: ^Client) -> (bool, Error) {
	cmd := command_build("ACL", "SAVE")
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_acl_load :: proc(c: ^Client) -> (bool, Error) {
	cmd := command_build("ACL", "LOAD")
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_acl_dryrun :: proc(c: ^Client, username: string, command: ..string) -> (string, Error) {
	cmd := command_build("ACL", "DRYRUN", username)
	command_append_strings(&cmd, ..command)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return "", err
	}
	defer resp3.value_destroy(&val)
	s, _ := resp3.value_as_string(val)
	return s, nil
}
