package conn

import "core:sync"
import "core:fmt"

import "../resp3"

Pool_Config :: struct {
	address:     string,
	password:    string,
	username:    string,
	database:    int,
	min_conns:   int,
	max_conns:   int,
}

Pool :: struct {
	config:      Pool_Config,
	conns:       [dynamic]^Connection,
	mu:          sync.Mutex,
	closed:      bool,
}

pool_init :: proc(cfg: Pool_Config, allocator := context.allocator) -> (pool: ^Pool, err: Error) {
	cfg := cfg
	if cfg.max_conns <= 0 {
		cfg.max_conns = 10
	}
	if cfg.min_conns > cfg.max_conns {
		cfg.min_conns = cfg.max_conns
	}

	pool = new(Pool, allocator)
	pool.config = cfg
	pool.conns = make([dynamic]^Connection, 0, cfg.max_conns, allocator)

	for i := 0; i < cfg.min_conns; i += 1 {
		conn, conn_err := pool_create_connection(pool)
		if conn_err != nil {
			pool_destroy(pool)
			return nil, conn_err
		}
		append(&pool.conns, conn)
	}

	return pool, nil
}

@(private)
pool_create_connection :: proc(pool: ^Pool) -> (^Connection, Error) {
	conn, dial_err := conn_dial(pool.config.address)
	if dial_err != nil {
		return nil, .Dial_Failed
	}

	if pool.config.password != "" {
		auth_err := conn_authenticate(conn, pool.config.password, pool.config.username)
		if auth_err != nil {
			conn_destroy(conn)
			return nil, auth_err
		}
	}

	hello_err := conn_hello(conn)
	if hello_err != nil {
		conn_destroy(conn)
		return nil, hello_err
	}

	if pool.config.database > 0 {
		db_str := fmt.tprintf("%d", pool.config.database)
		db_cmd := [2]string{"SELECT", db_str}
		val, exec_err := conn_execute(conn, db_cmd[:])
		if exec_err != nil {
			conn_destroy(conn)
			return nil, exec_err
		}
		resp3.value_destroy(&val)
	}

	return conn, nil
}

pool_acquire :: proc(pool: ^Pool) -> (conn: ^Connection, err: Error) {
	if sync.mutex_guard(&pool.mu) {
		if pool.closed {
			return nil, .Pool_Closed
		}

		if len(pool.conns) > 0 {
			conn = pop(&pool.conns)
			return conn, nil
		}
	}

	conn, err = pool_create_connection(pool)
	if err != nil {
		return nil, err
	}
	return conn, nil
}

pool_release :: proc(pool: ^Pool, conn: ^Connection) {
	if sync.mutex_guard(&pool.mu) {
		if pool.closed {
			conn_destroy(conn)
			return
		}
		append(&pool.conns, conn)
	}
}

pool_destroy :: proc(pool: ^Pool) {
	if pool == nil {
		return
	}

	if sync.mutex_guard(&pool.mu) {
		pool.closed = true
		for conn in pool.conns {
			conn_destroy(conn)
		}
		delete(pool.conns)
	}
	free(pool)
}
