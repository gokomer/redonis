package redonis

import "core:fmt"

command_build :: proc(args: ..string, allocator := context.allocator) -> [dynamic]string {
	result := make([dynamic]string, len(args), allocator)
	for arg, i in args {
		result[i] = arg
	}
	return result
}

command_append_int :: proc(cmd: ^[dynamic]string, i: int) {
	append(cmd, fmt.tprintf("%d", i))
}

command_append_i64 :: proc(cmd: ^[dynamic]string, i: i64) {
	append(cmd, fmt.tprintf("%d", i))
}

command_append_f64 :: proc(cmd: ^[dynamic]string, f: f64) {
	append(cmd, fmt.tprintf("%v", f))
}

command_append_bool :: proc(cmd: ^[dynamic]string, b: bool) {
	if b {
		append(cmd, "1")
	} else {
		append(cmd, "0")
	}
}

command_append_strings :: proc(cmd: ^[dynamic]string, strs: ..string) {
	for s in strs {
		append(cmd, s)
	}
}

command_append_slice :: proc(cmd: ^[dynamic]string, strs: []string) {
	for s in strs {
		append(cmd, s)
	}
}

command_destroy :: proc(cmd: [dynamic]string) {
	delete(cmd)
}
