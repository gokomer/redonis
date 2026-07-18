package resp3

import "core:strconv"
import "core:strings"

Parse_Error :: enum {
	None,
	Incomplete,
	Invalid_Type,
	Invalid_Format,
	Invalid_Bulk_Size,
	Invalid_Array_Size,
	Invalid_Map_Size,
	Invalid_Set_Size,
	Invalid_Double,
}

@(private)
find_crlf :: proc(data: []byte) -> int {
	for i := 0; i < len(data) - 1; i += 1 {
		if data[i] == '\r' && data[i + 1] == '\n' {
			return i
		}
	}
	return -1
}

@(private)
read_line :: proc(data: []byte) -> (line: string, n: int, ok: bool) {
	idx := find_crlf(data)
	if idx < 0 {
		return "", 0, false
	}
	return string(data[:idx]), idx + 2, true
}

@(private)
parse_integer_line :: proc(data: []byte) -> (val: i64, n: int, err: Parse_Error) {
	line, c, ok := read_line(data)
	if !ok {
		return 0, 0, .Incomplete
	}
	v, success := strconv.parse_i64_of_base(line, 10)
	if !success {
		return 0, 0, .Invalid_Format
	}
	return v, c, .None
}

@(private)
parse_double_line :: proc(data: []byte) -> (val: f64, n: int, err: Parse_Error) {
	line, c, ok := read_line(data)
	if !ok {
		return 0, 0, .Incomplete
	}
	v, success := strconv.parse_f64(line)
	if !success {
		return 0, 0, .Invalid_Double
	}
	return v, c, .None
}

parse :: proc(data: []byte) -> (Value, int, Parse_Error) {
	if len(data) == 0 {
		return Value{}, 0, .Incomplete
	}

	switch data[0] {
	case '+':
		line, c, ok := read_line(data[1:])
		if !ok {
			return Value{}, 0, .Incomplete
		}
		return Value{
			type = .Simple_String,
			variant = {str_val = string(data[1:][:len(line)])},
		}, c + 1, .None

	case '-':
		line, c, ok := read_line(data[1:])
		if !ok {
			return Value{}, 0, .Incomplete
		}
		return Value{
			type = .Simple_Error,
			variant = {str_val = string(data[1:][:len(line)])},
		}, c + 1, .None

	case ':':
		val, c, err := parse_integer_line(data[1:])
		if err != .None {
			return Value{}, 0, err
		}
		return Value{type = .Integer, variant = {int_val = val}}, c + 1, .None

	case ',':
		val, c, err := parse_double_line(data[1:])
		if err != .None {
			return Value{}, 0, err
		}
		return Value{type = .Double, variant = {float_val = val}}, c + 1, .None

	case '#':
		if len(data) < 4 {
			return Value{}, 0, .Incomplete
		}
		if data[1] != 't' && data[1] != 'f' {
			return Value{}, 0, .Invalid_Format
		}
		if data[2] != '\r' || data[3] != '\n' {
			return Value{}, 0, .Invalid_Format
		}
		return Value{type = .Boolean, variant = {bool_val = data[1] == 't'}}, 4, .None

	case '_':
		if len(data) < 3 {
			return Value{}, 0, .Incomplete
		}
		if data[1] != '\r' || data[2] != '\n' {
			return Value{}, 0, .Invalid_Format
		}
		return Value{type = .Null}, 3, .None

	case '$':
		size, line_c, err := parse_integer_line(data[1:])
		if err != .None {
			return Value{}, 0, err
		}
		pos := 1 + line_c
		if size == -1 {
			return Value{type = .Null}, pos, .None
		}
		if size < 0 {
			return Value{}, 0, .Invalid_Bulk_Size
		}
		total_needed := pos + int(size) + 2
		if len(data) < total_needed {
			return Value{}, 0, .Incomplete
		}
		str := string(data[pos:pos + int(size)])
		return Value{type = .Bulk_String, variant = {str_val = str}}, total_needed, .None

	case '!':
		size, line_c, err := parse_integer_line(data[1:])
		if err != .None {
			return Value{}, 0, err
		}
		pos := 1 + line_c
		if size < 0 {
			return Value{}, 0, .Invalid_Bulk_Size
		}
		total_needed := pos + int(size) + 2
		if len(data) < total_needed {
			return Value{}, 0, .Incomplete
		}
		str := string(data[pos:pos + int(size)])
		return Value{type = .Bulk_Error, variant = {str_val = str}}, total_needed, .None

	case '=':
		size, line_c, err := parse_integer_line(data[1:])
		if err != .None {
			return Value{}, 0, err
		}
		pos := 1 + line_c
		if size < 0 {
			return Value{}, 0, .Invalid_Bulk_Size
		}
		total_needed := pos + int(size) + 2
		if len(data) < total_needed {
			return Value{}, 0, .Incomplete
		}
		raw := string(data[pos:pos + int(size)])
		colon := strings.index_byte(raw, ':')
		if colon < 0 {
			return Value{}, 0, .Invalid_Format
		}
		return Value{
			type = .Verbatim_String,
			variant = {verbatim_val = {raw[:colon], raw[colon + 1:]}},
		}, total_needed, .None

	case '(':
		line, c, ok := read_line(data[1:])
		if !ok {
			return Value{}, 0, .Incomplete
		}
		return Value{
			type = .Big_Number,
			variant = {big_num_val = string(data[1:][:len(line)])},
		}, c + 1, .None

	case '*':
		return parse_aggregate(data[1:], .Array)

	case '%':
		return parse_map(data[1:])

	case '~':
		return parse_aggregate(data[1:], .Set)

	case '>':
		return parse_aggregate(data[1:], .Push)

	case:
		return Value{}, 0, .Invalid_Type
	}
}

@(private)
parse_aggregate :: proc(data: []byte, typ: Value_Type) -> (Value, int, Parse_Error) {
	count, line_c, err := parse_integer_line(data)
	if err != .None {
		return Value{}, 0, err
	}
	if count < 0 {
		return Value{type = .Null}, line_c + 1, .None
	}

	total := line_c

	result: Value
	result.type = typ

	capacity := int(count)
	#partial switch typ {
	case .Array:
		result.variant.array_val = make([dynamic]Value, 0, capacity)
	case .Set:
		result.variant.set_val = make([dynamic]Value, 0, capacity)
	case .Push:
		result.variant.push_val = make([dynamic]Value, 0, capacity)
	}

	buf := data[total:]
	for i := i64(0); i < count; i += 1 {
		elem_value, elem_c, elem_err := parse(buf)
		if elem_err != .None {
			value_destroy(&result)
			return Value{}, 0, elem_err
		}
		#partial switch typ {
		case .Array:
			append(&result.variant.array_val, elem_value)
		case .Set:
			append(&result.variant.set_val, elem_value)
		case .Push:
			append(&result.variant.push_val, elem_value)
		}
		buf = buf[elem_c:]
		total += elem_c
	}

	return result, total + 1, .None
}

@(private)
parse_map :: proc(data: []byte) -> (Value, int, Parse_Error) {
	count, line_c, err := parse_integer_line(data)
	if err != .None {
		return Value{}, 0, err
	}
	if count < 0 {
		return Value{type = .Null}, line_c + 1, .None
	}

	result := value_map_init(int(count))
	total := line_c
	buf := data[total:]

	for i := i64(0); i < count; i += 1 {
		key_value, key_c, key_err := parse(buf)
		if key_err != .None {
			value_destroy(&result)
			return Value{}, 0, key_err
		}
		buf = buf[key_c:]
		total += key_c

		val_value, val_c, val_err := parse(buf)
		if val_err != .None {
			value_destroy(&key_value)
			value_destroy(&result)
			return Value{}, 0, val_err
		}
		buf = buf[val_c:]
		total += val_c

		append(&result.variant.map_entries, Map_Entry{key_value, val_value})
	}

	return result, total + 1, .None
}

parse_multi :: proc(data: []byte) -> (values: [dynamic]Value, consumed: int, err: Parse_Error) {
	values = make([dynamic]Value)
	buf := data
	total := 0

	for len(buf) > 0 {
		val, n, val_err := parse(buf)
		if val_err == .Incomplete {
			delete(values)
			return nil, 0, .Incomplete
		}
		if val_err != .None {
			for &v in values {
				value_destroy(&v)
			}
			delete(values)
			return nil, 0, val_err
		}
		append(&values, val)
		buf = buf[n:]
		total += n
	}

	return values, total, .None
}
