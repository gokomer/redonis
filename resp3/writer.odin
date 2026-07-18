package resp3

import "core:strings"
import "core:fmt"

encode_command_to_builder :: proc(args: []string, buf: ^strings.Builder) {
	fmt.sbprintf(buf, "*%d\r\n", len(args))
	for arg in args {
		fmt.sbprintf(buf, "$%d\r\n%s\r\n", len(arg), arg)
	}
}

encode_command :: proc(args: []string, allocator := context.allocator) -> []byte {
	buf := strings.builder_make_len_cap(0, 256, allocator)
	encode_command_to_builder(args, &buf)
	return transmute([]byte)strings.to_string(buf)
}

encode_value :: proc(v: Value, buf: ^strings.Builder) {
	switch v.type {
	case .Simple_String:
		fmt.sbprintf(buf, "+%s\r\n", v.variant.str_val)
	case .Simple_Error:
		fmt.sbprintf(buf, "-%s\r\n", v.variant.str_val)
	case .Integer:
		fmt.sbprintf(buf, ":%d\r\n", v.variant.int_val)
	case .Double:
		fmt.sbprintf(buf, ",%v\r\n", v.variant.float_val)
	case .Boolean:
		if v.variant.bool_val {
			strings.write_string(buf, "#t\r\n")
		} else {
			strings.write_string(buf, "#f\r\n")
		}
	case .Null:
		strings.write_string(buf, "_\r\n")
	case .Bulk_String:
		s := v.variant.str_val
		fmt.sbprintf(buf, "$%d\r\n%s\r\n", len(s), s)
	case .Bulk_Error:
		s := v.variant.str_val
		fmt.sbprintf(buf, "!%d\r\n%s\r\n", len(s), s)
	case .Big_Number:
		s := v.variant.big_num_val
		fmt.sbprintf(buf, "(%s\r\n", s)
	case .Verbatim_String:
		enc := v.variant.verbatim_val.encoding
		text := v.variant.verbatim_val.text
		fmt.sbprintf(buf, "=%d\r\n%s:%s\r\n", len(enc) + 1 + len(text), enc, text)
	case .Array:
		fmt.sbprintf(buf, "*%d\r\n", len(v.variant.array_val))
		for &elem in v.variant.array_val {
			encode_value(elem, buf)
		}
	case .Map:
		fmt.sbprintf(buf, "%%%d\r\n", len(v.variant.map_entries))
		for &entry in v.variant.map_entries {
			encode_value(entry.key, buf)
			encode_value(entry.val, buf)
		}
	case .Set:
		fmt.sbprintf(buf, "~%d\r\n", len(v.variant.set_val))
		for &elem in v.variant.set_val {
			encode_value(elem, buf)
		}
	case .Push:
		fmt.sbprintf(buf, ">%d\r\n", len(v.variant.push_val))
		for &elem in v.variant.push_val {
			encode_value(elem, buf)
		}
	}
}

encode_value_to_string :: proc(v: Value, allocator := context.allocator) -> string {
	buf := strings.builder_make_len_cap(0, 256, allocator)
	encode_value(v, &buf)
	return strings.to_string(buf)
}
