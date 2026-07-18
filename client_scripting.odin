package redonis

import "./resp3"

// ---------------------------------------------------------------------------
// Scripting Commands
// ---------------------------------------------------------------------------

client_eval :: proc(c: ^Client, script: string, numkeys: int, keys: []string, args: []string) -> (resp3.Value, Error) {
	cmd := command_build("EVAL", script)
	command_append_int(&cmd, numkeys)
	command_append_strings(&cmd, ..keys)
	command_append_strings(&cmd, ..args)
	return client_execute_cmd(c, cmd)
}

client_evalsha :: proc(c: ^Client, sha: string, numkeys: int, keys: []string, args: []string) -> (resp3.Value, Error) {
	cmd := command_build("EVALSHA", sha)
	command_append_int(&cmd, numkeys)
	command_append_strings(&cmd, ..keys)
	command_append_strings(&cmd, ..args)
	return client_execute_cmd(c, cmd)
}

client_script_load :: proc(c: ^Client, script: string) -> (string, Error) {
	cmd := command_build("SCRIPT", "LOAD", script)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return "", err
	}
	defer resp3.value_destroy(&val)
	s, _ := resp3.value_as_string(val)
	return s, nil
}

client_script_exists :: proc(c: ^Client, shas: ..string) -> ([dynamic]bool, Error) {
	cmd := command_build("SCRIPT", "EXISTS")
	command_append_strings(&cmd, ..shas)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	arr, ok := resp3.value_as_array(val)
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from SCRIPT EXISTS"}
	}

	result := make([dynamic]bool, len(arr))
	for elem, i in arr {
		n, _ := resp3.value_as_int(elem)
		result[i] = n == 1
	}
	return result, nil
}

client_script_flush :: proc(c: ^Client, async := false) -> (bool, Error) {
	cmd: [dynamic]string
	if async {
		cmd = command_build("SCRIPT", "FLUSH", "ASYNC")
	} else {
		cmd = command_build("SCRIPT", "FLUSH")
	}
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_script_kill :: proc(c: ^Client) -> (bool, Error) {
	cmd := command_build("SCRIPT", "KILL")
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}
