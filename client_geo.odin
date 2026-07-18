package redonis

import "./resp3"

// ---------------------------------------------------------------------------
// Geospatial Commands
// ---------------------------------------------------------------------------

Geo_Point :: struct {
	longitude: f64,
	latitude:  f64,
	member:    string,
}

client_geoadd :: proc(c: ^Client, key: string, points: ..Geo_Point) -> (i64, Error) {
	cmd := command_build("GEOADD", key)
	for p in points {
		command_append_f64(&cmd, p.longitude)
		command_append_f64(&cmd, p.latitude)
		append(&cmd, p.member)
	}
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val)
	n, _ := resp3.value_as_int(val)
	return n, nil
}

client_geodist :: proc(c: ^Client, key, member1, member2, unit: string) -> (string, Error) {
	cmd := command_build("GEODIST", key, member1, member2)
	if unit != "" {
		append(&cmd, unit)
	}
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return "", err
	}
	defer resp3.value_destroy(&val)
	if resp3.value_is_null(val) {
		return "", nil
	}
	s, _ := resp3.value_as_string(val)
	return s, nil
}

client_geohash :: proc(c: ^Client, key: string, members: ..string) -> ([dynamic]string, Error) {
	cmd := command_build("GEOHASH", key)
	command_append_strings(&cmd, ..members)
	val, err := client_execute_cmd(c, cmd)
	if err != nil {
		return nil, err
	}
	defer resp3.value_destroy(&val)

	arr, ok := resp3.value_as_array(val)
	if !ok {
		return nil, Redis_Error{code = "ERR", message = "Expected array response from GEOHASH"}
	}

	result := make([dynamic]string, len(arr))
	for elem, i in arr {
		if !resp3.value_is_null(elem) {
			s, _ := resp3.value_as_string(elem)
			result[i] = s
		}
	}
	return result, nil
}

client_geopos :: proc(c: ^Client, key: string, members: ..string) -> (resp3.Value, Error) {
	cmd := command_build("GEOPOS", key)
	command_append_strings(&cmd, ..members)
	return client_execute_cmd(c, cmd)
}

client_geosearch :: proc(c: ^Client, key: string, by: string, val: f64, unit: string, count := 0, asc := true) -> (resp3.Value, Error) {
	cmd := command_build("GEOSEARCH", key)
	if by == "member" {
		append(&cmd, "FROMMEMBER")
	} else {
		append(&cmd, "FROMLONLAT")
	}
	append(&cmd, "BYRADIUS")
	command_append_f64(&cmd, val)
	append(&cmd, unit)
	if asc {
		append(&cmd, "ASC")
	} else {
		append(&cmd, "DESC")
	}
	if count > 0 {
		append(&cmd, "COUNT")
		command_append_int(&cmd, count)
	}
	return client_execute_cmd(c, cmd)
}

client_geosearchstore :: proc(c: ^Client, dest, source: string, by: string, val: f64, unit: string, count := 0, asc := true, storedist := false) -> (i64, Error) {
	cmd := command_build("GEOSEARCHSTORE", dest, source)
	if by == "member" {
		append(&cmd, "FROMMEMBER")
	} else {
		append(&cmd, "FROMLONLAT")
	}
	append(&cmd, "BYRADIUS")
	command_append_f64(&cmd, val)
	append(&cmd, unit)
	if asc {
		append(&cmd, "ASC")
	} else {
		append(&cmd, "DESC")
	}
	if count > 0 {
		append(&cmd, "COUNT")
		command_append_int(&cmd, count)
	}
	if storedist {
		append(&cmd, "STOREDIST")
	}
	val_resp, err := client_execute_cmd(c, cmd)
	if err != nil {
		return 0, err
	}
	defer resp3.value_destroy(&val_resp)
	n, _ := resp3.value_as_int(val_resp)
	return n, nil
}
