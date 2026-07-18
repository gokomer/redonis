package redonis

import "./resp3"

// ---------------------------------------------------------------------------
// Bitmap Commands
// ---------------------------------------------------------------------------

client_setbit :: proc(c: ^Client, key: string, offset: int, value: int) -> (int, Error) {
	cmd := command_build("SETBIT", key)
	command_append_int(&cmd, offset)
	command_append_int(&cmd, value)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return int(n), nil
}

client_getbit :: proc(c: ^Client, key: string, offset: int) -> (int, Error) {
	cmd := command_build("GETBIT", key)
	command_append_int(&cmd, offset)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return int(n), nil
}

client_bitcount :: proc(c: ^Client, key: string, start := -1, end := -1) -> (i64, Error) {
	cmd := command_build("BITCOUNT", key)
	if start >= 0 && end >= 0 {
		command_append_int(&cmd, start)
		command_append_int(&cmd, end)
	}
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_bitpos :: proc(c: ^Client, key: string, bit: int, start := -1, end := -1) -> (i64, Error) {
	cmd := command_build("BITPOS", key)
	command_append_int(&cmd, bit)
	if start >= 0 {
		command_append_int(&cmd, start)
	}
	if end >= 0 {
		command_append_int(&cmd, end)
	}
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_bitop :: proc(c: ^Client, operation, dest: string, keys: ..string) -> (i64, Error) {
	cmd := command_build("BITOP", operation, dest)
	command_append_strings(&cmd, ..keys)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_bitfield :: proc(c: ^Client, key: string, args: ..string) -> (resp3.Value, Error) {
	cmd := command_build("BITFIELD", key)
	command_append_strings(&cmd, ..args)
	return client_execute_cmd(c, cmd)
}
