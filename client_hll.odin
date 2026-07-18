package redonis

import "./resp3"

// ---------------------------------------------------------------------------
// HyperLogLog Commands
// ---------------------------------------------------------------------------

client_pfadd :: proc(c: ^Client, key: string, elements: ..string) -> (bool, Error) {
	cmd := command_build("PFADD", key)
	command_append_strings(&cmd, ..elements)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n == 1, nil
}

client_pfcount :: proc(c: ^Client, keys: ..string) -> (i64, Error) {
	cmd := command_build("PFCOUNT")
	command_append_strings(&cmd, ..keys)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_pfmerge :: proc(c: ^Client, dest: string, sources: ..string) -> (bool, Error) {
	cmd := command_build("PFMERGE", dest)
	command_append_strings(&cmd, ..sources)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}
