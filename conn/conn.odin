package conn

import "core:net"
import "core:strings"

import "../resp3"

Connection :: struct {
	socket:    net.TCP_Socket,
	read_buf:  [dynamic]byte,
}

conn_dial :: proc(address: string, allocator := context.allocator) -> (conn: ^Connection, err: net.Network_Error) {
	conn = new(Connection, allocator)
	conn.read_buf = make([dynamic]byte, 0, 4096, allocator)

	socket, dial_err := net.dial_tcp(address)
	if dial_err != nil {
		conn_destroy(conn)
		return nil, dial_err
	}
	conn.socket = socket

	no_delay_err := net.set_option(socket, .TCP_Nodelay, true)
	_ = no_delay_err

	return conn, nil
}

conn_close :: proc(conn: ^Connection) {
	net.close(conn.socket)
	delete(conn.read_buf)
	conn.socket = 0
}

conn_destroy :: proc(conn: ^Connection) {
	if conn != nil {
		conn_close(conn)
		free(conn)
	}
}

conn_authenticate :: proc(conn: ^Connection, password: string, username := "") -> Error {
	cmd: [dynamic]string
	if username != "" {
		cmd = make([dynamic]string, 3)
		cmd[0] = "AUTH"
		cmd[1] = username
		cmd[2] = password
	} else {
		cmd = make([dynamic]string, 2)
		cmd[0] = "AUTH"
		cmd[1] = password
	}
	defer delete(cmd)

	val, err := conn_execute(conn, cmd[:])
	if err != nil {
		return err
	}
	defer resp3.value_destroy(&val)

	if resp3.value_is_error(val) {
		return .Auth_Failed
	}

	return nil
}

conn_hello :: proc(conn: ^Connection) -> Error {
	cmd := [2]string{"HELLO", "3"}
	val, err := conn_execute(conn, cmd[:])
	if err != nil {
		return err
	}
	defer resp3.value_destroy(&val)

	if resp3.value_is_error(val) {
		return .Hello_Failed
	}

	return nil
}

conn_execute :: proc(conn: ^Connection, args: []string) -> (resp3.Value, Error) {
	err := conn_send(conn, args)
	if err != nil {
		return resp3.Value{}, err
	}
	return conn_receive(conn)
}

conn_send :: proc(conn: ^Connection, args: []string) -> Error {
	buf := strings.builder_make_len_cap(0, 256, context.temp_allocator)
	defer strings.builder_destroy(&buf)

	resp3.encode_command_to_builder(args, &buf)
	data := transmute([]byte)strings.to_string(buf)

	_, send_err := net.send_tcp(conn.socket, data)
	if send_err != nil {
		return .Connection_Lost
	}

	return nil
}

conn_receive :: proc(conn: ^Connection) -> (resp3.Value, Error) {
	clear(&conn.read_buf)

	recv_buf: [4096]byte

	for {
		n, recv_err := net.recv_tcp(conn.socket, recv_buf[:])
		if recv_err != nil {
			return resp3.Value{}, .Connection_Lost
		}
		if n == 0 {
			return resp3.Value{}, .Connection_Lost
		}

		append(&conn.read_buf, ..recv_buf[:n])

		val, consumed, parse_err := resp3.parse(conn.read_buf[:])
		if parse_err == .None {
			copy(conn.read_buf[:], conn.read_buf[consumed:])
			resize(&conn.read_buf, len(conn.read_buf) - consumed)
			return val, nil
		}

		if parse_err != .Incomplete {
			return resp3.Value{}, .Parse_Failed
		}
	}
}

conn_receive_push :: proc(conn: ^Connection) -> (resp3.Value, Error) {
	recv_buf: [4096]byte

	for {
		n, recv_err := net.recv_tcp(conn.socket, recv_buf[:])
		if recv_err != nil {
			return resp3.Value{}, .Connection_Lost
		}
		if n == 0 {
			return resp3.Value{}, .Connection_Lost
		}

		append(&conn.read_buf, ..recv_buf[:n])

		for len(conn.read_buf) > 0 {
			val, consumed, parse_err := resp3.parse(conn.read_buf[:])
			if parse_err == .None {
				copy(conn.read_buf[:], conn.read_buf[consumed:])
				resize(&conn.read_buf, len(conn.read_buf) - consumed)
				return val, nil
			}

			if parse_err != .Incomplete {
				return resp3.Value{}, .Parse_Failed
			}
			break
		}
	}
}

Error :: enum {
	None,
	Dial_Failed,
	Connection_Lost,
	Parse_Failed,
	Auth_Failed,
	Hello_Failed,
	Pool_Exhausted,
	Pool_Closed,
}
