package resp3

import "core:strings"

Value_Type :: enum u8 {
	Simple_String,
	Simple_Error,
	Integer,
	Double,
	Boolean,
	Null,
	Bulk_String,
	Bulk_Error,
	Big_Number,
	Verbatim_String,
	Array,
	Map,
	Set,
	Push,
}

Verbatim_String_Value :: struct {
	encoding: string,
	text:     string,
}

Map_Entry :: struct {
	key: Value,
	val: Value,
}

Value :: struct {
	type: Value_Type,
	variant: struct #raw_union {
		str_val:      string,
		int_val:      i64,
		float_val:    f64,
		bool_val:     bool,
		array_val:    [dynamic]Value,
		map_entries:  [dynamic]Map_Entry,
		set_val:      [dynamic]Value,
		push_val:     [dynamic]Value,
		big_num_val:  string,
		verbatim_val: Verbatim_String_Value,
	},
}

value_simple_string :: proc(s: string) -> Value {
	return Value{type = .Simple_String, variant = {str_val = s}}
}

value_simple_error :: proc(s: string) -> Value {
	return Value{type = .Simple_Error, variant = {str_val = s}}
}

value_integer :: proc(i: i64) -> Value {
	return Value{type = .Integer, variant = {int_val = i}}
}

value_double :: proc(d: f64) -> Value {
	return Value{type = .Double, variant = {float_val = d}}
}

value_boolean :: proc(b: bool) -> Value {
	return Value{type = .Boolean, variant = {bool_val = b}}
}

value_null :: proc() -> Value {
	return Value{type = .Null}
}

value_bulk_string :: proc(s: string) -> Value {
	return Value{type = .Bulk_String, variant = {str_val = s}}
}

value_bulk_error :: proc(s: string) -> Value {
	return Value{type = .Bulk_Error, variant = {str_val = s}}
}

value_big_number :: proc(s: string) -> Value {
	return Value{type = .Big_Number, variant = {big_num_val = s}}
}

value_verbatim_string :: proc(encoding, text: string) -> Value {
	return Value{type = .Verbatim_String, variant = {verbatim_val = {encoding, text}}}
}

value_array_init :: proc(capacity := 0, allocator := context.allocator) -> Value {
	return Value{
		type = .Array,
		variant = {array_val = make([dynamic]Value, 0, capacity, allocator)},
	}
}

value_map_init :: proc(capacity := 0, allocator := context.allocator) -> Value {
	return Value{
		type = .Map,
		variant = {map_entries = make([dynamic]Map_Entry, 0, capacity, allocator)},
	}
}

value_set_init :: proc(capacity := 0, allocator := context.allocator) -> Value {
	return Value{
		type = .Set,
		variant = {set_val = make([dynamic]Value, 0, capacity, allocator)},
	}
}

value_push_init :: proc(capacity := 0, allocator := context.allocator) -> Value {
	return Value{
		type = .Push,
		variant = {push_val = make([dynamic]Value, 0, capacity, allocator)},
	}
}

value_destroy :: proc(v: ^Value) {
	#partial switch v.type {
	case .Array:
		for &elem in v.variant.array_val {
			value_destroy(&elem)
		}
		delete(v.variant.array_val)
	case .Map:
		for &entry in v.variant.map_entries {
			value_destroy(&entry.key)
			value_destroy(&entry.val)
		}
		delete(v.variant.map_entries)
	case .Set:
		for &elem in v.variant.set_val {
			value_destroy(&elem)
		}
		delete(v.variant.set_val)
	case .Push:
		for &elem in v.variant.push_val {
			value_destroy(&elem)
		}
		delete(v.variant.push_val)
	case:
	}

	v.type = .Null
}

value_as_string :: proc(v: Value) -> (string, bool) {
	#partial switch v.type {
	case .Simple_String, .Simple_Error, .Bulk_String, .Bulk_Error, .Big_Number:
		return v.variant.str_val, true
	case .Verbatim_String:
		return v.variant.verbatim_val.text, true
	case:
		return "", false
	}
}

value_as_int :: proc(v: Value) -> (i64, bool) {
	if v.type == .Integer {
		return v.variant.int_val, true
	}
	return 0, false
}

value_as_float :: proc(v: Value) -> (f64, bool) {
	if v.type == .Double {
		return v.variant.float_val, true
	}
	return 0, false
}

value_as_bool :: proc(v: Value) -> (bool, bool) {
	if v.type == .Boolean {
		return v.variant.bool_val, true
	}
	return false, false
}

value_is_null :: proc(v: Value) -> bool {
	return v.type == .Null
}

value_is_error :: proc(v: Value) -> bool {
	return v.type == .Simple_Error || v.type == .Bulk_Error
}

value_as_error :: proc(v: Value) -> (code, message: string, ok: bool) {
	if v.type == .Bulk_Error {
		s := v.variant.str_val
		space := strings.index_byte(s, ' ')
		if space > 0 {
			return s[:space], s[space + 1:], true
		}
		return "", s, true
	}
	if v.type == .Simple_Error {
		s := v.variant.str_val
		space := strings.index_byte(s, ' ')
		if space > 0 {
			return s[:space], s[space + 1:], true
		}
		return "", s, true
	}
	return "", "", false
}

value_as_array :: proc(v: Value) -> ([dynamic]Value, bool) {
	if v.type == .Array {
		return v.variant.array_val, true
	}
	return nil, false
}

value_is_array :: proc(v: Value) -> bool {
	return v.type == .Array
}

value_len :: proc(v: Value) -> int {
	#partial switch v.type {
	case .Array:
		return len(v.variant.array_val)
	case .Map:
		return len(v.variant.map_entries)
	case .Set:
		return len(v.variant.set_val)
	case .Push:
		return len(v.variant.push_val)
	}
	return 0
}

value_clone :: proc(v: Value, allocator := context.allocator) -> Value {
	#partial switch v.type {
	case .Simple_String, .Simple_Error, .Bulk_String, .Bulk_Error:
		return Value{type = v.type, variant = {str_val = strings.clone(v.variant.str_val, allocator)}}
	case .Big_Number:
		return Value{type = .Big_Number, variant = {big_num_val = strings.clone(v.variant.big_num_val, allocator)}}
	case .Integer:
		return Value{type = .Integer, variant = {int_val = v.variant.int_val}}
	case .Double:
		return Value{type = .Double, variant = {float_val = v.variant.float_val}}
	case .Boolean:
		return Value{type = .Boolean, variant = {bool_val = v.variant.bool_val}}
	case .Null:
		return Value{type = .Null}
	case .Verbatim_String:
		return Value{
			type = .Verbatim_String,
			variant = {verbatim_val = {
				encoding = strings.clone(v.variant.verbatim_val.encoding, allocator),
				text     = strings.clone(v.variant.verbatim_val.text, allocator),
			}},
		}
	case .Array:
		result := value_array_init(len(v.variant.array_val), allocator)
		for &elem in v.variant.array_val {
			append(&result.variant.array_val, value_clone(elem, allocator))
		}
		return result
	case .Map:
		result := value_map_init(len(v.variant.map_entries), allocator)
		for &entry in v.variant.map_entries {
			append(&result.variant.map_entries, Map_Entry{
				key = value_clone(entry.key, allocator),
				val = value_clone(entry.val, allocator),
			})
		}
		return result
	case .Set:
		result := value_set_init(len(v.variant.set_val), allocator)
		for &elem in v.variant.set_val {
			append(&result.variant.set_val, value_clone(elem, allocator))
		}
		return result
	case .Push:
		result := value_push_init(len(v.variant.push_val), allocator)
		for &elem in v.variant.push_val {
			append(&result.variant.push_val, value_clone(elem, allocator))
		}
		return result
	}

	return Value{type = .Null}
}
