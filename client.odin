package redonis

import "./conn"
import "./resp3"

Client :: struct {
	pool: ^conn.Pool,
}

Pool_Config :: conn.Pool_Config

client_init :: proc(cfg: Pool_Config, allocator := context.allocator) -> (c: ^Client, err: Error) {
	pool, pool_err := conn.pool_init(cfg, allocator)

	if pool_err != nil {
		return nil, convert_error(pool_err)
	}

	c = new(Client, allocator)
	c.pool = pool
	return c, nil
}

client_destroy :: proc(c: ^Client) {
	if c == nil {
		return
	}
	conn.pool_destroy(c.pool)
	free(c)
}

@(private)
convert_error :: proc(e: conn.Error) -> Error {
	switch e {
	case .None:
		return nil
	case .Dial_Failed, .Connection_Lost, .Parse_Failed, .Auth_Failed, .Hello_Failed:
		return Connection_Error(e)
	case .Pool_Exhausted, .Pool_Closed:
		return Pool_Error(e)
	}
	return nil
}

@(private)
client_execute_args :: proc(c: ^Client, args: ..string) -> (resp3.Value, Error) {
	cn, pool_err := conn.pool_acquire(c.pool)
	if pool_err != nil {
		return resp3.Value{}, convert_error(pool_err)
	}
	defer conn.pool_release(c.pool, cn)

	val, exec_err := conn.conn_execute(cn, args)
	if exec_err != nil {
		return resp3.Value{}, convert_error(exec_err)
	}

	if resp3.value_is_error(val) {
		code, msg, _ := resp3.value_as_error(val)
		resp3.value_destroy(&val)
		return resp3.Value{}, Redis_Error{code = code, message = msg}
	}

	return val, nil
}

@(private)
client_execute_cmd :: proc(c: ^Client, cmd: [dynamic]string) -> (resp3.Value, Error) {
	defer command_destroy(cmd)
	return client_execute_args(c, ..cmd[:])
}

// ---------------------------------------------------------------------------
// Connection Commands
// ---------------------------------------------------------------------------

client_ping :: proc(c: ^Client, message := "") -> (string, Error) {
	cmd: [dynamic]string
	if message != "" {
		cmd = command_build("PING", message)
	} else {
		cmd = command_build("PING")
	}
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return "", err
	}
	defer resp3.value_destroy(&val)

	s, ok := resp3.value_as_string(val)
	if !ok {
		return "", Redis_Error{code = "ERR", message = "Unexpected response type from PING"}
	}
	return s, nil
}

client_echo :: proc(c: ^Client, message: string) -> (string, Error) {
	cmd := command_build("ECHO", message)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return "", err
	}
	defer resp3.value_destroy(&val)

	s, ok := resp3.value_as_string(val)
	if !ok {
		return "", Redis_Error{code = "ERR", message = "Unexpected response type from ECHO"}
	}
	return s, nil
}

client_select :: proc(c: ^Client, index: int) -> (bool, Error) {
	cmd := command_build("SELECT")
	command_append_int(&cmd, index)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)

	return val.type == .Simple_String, nil
}

client_quit :: proc(c: ^Client) -> (bool, Error) {
	cmd := command_build("QUIT")
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return false, err
	}
	defer resp3.value_destroy(&val)
	return val.type == .Simple_String, nil
}

client_hello :: proc(c: ^Client) -> (resp3.Value, Error) {
	cmd := command_build("HELLO", "3")
	return client_execute_cmd(c, cmd)
}
