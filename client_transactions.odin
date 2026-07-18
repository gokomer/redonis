package redonis

import "./resp3"

// ---------------------------------------------------------------------------
// Transaction Commands
// ---------------------------------------------------------------------------

client_multi :: proc(c: ^Client) -> (bool, Error) {
	cmd := command_build("MULTI")
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_exec :: proc(c: ^Client) -> (resp3.Value, Error) {
	cmd := command_build("EXEC")
	return client_execute_cmd(c, cmd)
}

client_discard :: proc(c: ^Client) -> (bool, Error) {
	cmd := command_build("DISCARD")
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_watch :: proc(c: ^Client, keys: ..string) -> (bool, Error) {
	cmd := command_build("WATCH")
	command_append_strings(&cmd, ..keys)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_unwatch :: proc(c: ^Client) -> (bool, Error) {
	cmd := command_build("UNWATCH")
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}
