package redonis

// Redonis — Redis SDK for Odin
// RESP3-based Redis client with connection pooling.
//
// Usage:
//   import "redonis"
//
//   cfg := redonis.Pool_Config{
//       address = "localhost:6379",
//       max_conns = 10,
//   }
//   client, err := redonis.client_init(cfg)
//   defer redonis.client_destroy(client)
//
//   ok, err := redonis.client_set(client, "mykey", "myvalue")
//   val, err := redonis.client_get(client, "mykey")
