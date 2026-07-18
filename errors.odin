package redonis

Redis_Error :: struct {
	code:    string,
	message: string,
}

Connection_Error :: enum {
	None,
	Dial_Failed,
	Parse_Failed,
	Connection_Lost,
	Auth_Failed,
	Hello_Failed,
}

Pool_Error :: enum {
	None,
	Exhausted,
	Closed,
}

Error :: union {
	Redis_Error,
	Connection_Error,
	Pool_Error,
}
