package parsers

import "../../data_loading"

/*
required_string retrieves a string from a document path or mapping key.
*/
@(private)
required_string :: proc {
    required_string_from_document,
    required_string_from_mapping,
}

@(private="file")
required_string_from_document :: proc(
    document: ^data_loading.Document,
    keys: ..string,
) -> (string, bool) {
    value, exists := data_loading.get_path(document, ..keys)
    if !exists {
        return "", false
    }

    result, ok := value.(string)
    return result, ok
}

@(private="file")
required_string_from_mapping :: proc(
    mapping: map[string]data_loading.DocumentValue,
    key: string,
) -> (string, bool) {
    value, exists := mapping[key]
    if !exists {
        return "", false
    }

    result, ok := value.(string)
    return result, ok
}

/*
required_i64 retrieves an i64 from a document path or mapping key.
*/
@(private)
required_i64 :: proc {
    required_i64_from_document,
    required_i64_from_mapping,
}

@(private="file")
required_i64_from_document :: proc(
    document: ^data_loading.Document,
    keys: ..string,
) -> (i64, bool) {
    value, exists := data_loading.get_path(document, ..keys)
    if !exists {
        return 0, false
    }

    result, ok := value.(i64)
    return result, ok
}

@(private="file")
required_i64_from_mapping :: proc(
    mapping: map[string]data_loading.DocumentValue,
    key: string,
) -> (i64, bool) {
    value, exists := mapping[key]
    if !exists {
        return 0, false
    }

    result, ok := value.(i64)
    return result, ok
}

/*
required_f64 retrieves an f64 from a document path or mapping key.
*/
@(private)
required_f64 :: proc {
    required_f64_from_document,
    required_f64_from_mapping,
}

@(private="file")
required_f64_from_document :: proc(
    document: ^data_loading.Document,
    keys: ..string,
) -> (f64, bool) {
    value, exists := data_loading.get_path(document, ..keys)
    if !exists {
        return 0, false
    }

    result, ok := value.(f64)
    return result, ok
}

@(private="file")
required_f64_from_mapping :: proc(
    mapping: map[string]data_loading.DocumentValue,
    key: string,
) -> (f64, bool) {
    value, exists := mapping[key]
    if !exists {
        return 0, false
    }

    result, ok := value.(f64)
    return result, ok
}

/*
required_bool retrieves a boolean from a document path or mapping key.
*/
@(private)
required_bool :: proc {
    required_bool_from_document,
    required_bool_from_mapping,
}

@(private="file")
required_bool_from_document :: proc(
    document: ^data_loading.Document,
    keys: ..string,
) -> (bool, bool) {
    value, exists := data_loading.get_path(document, ..keys)
    if !exists {
        return false, false
    }

    result, ok := value.(bool)
    return result, ok
}

@(private="file")
required_bool_from_mapping :: proc(
    mapping: map[string]data_loading.DocumentValue,
    key: string,
) -> (bool, bool) {
    value, exists := mapping[key]
    if !exists {
        return false, false
    }

    result, ok := value.(bool)
    return result, ok
}

/*
required_array retrieves an array from a document path or mapping key.
*/
@(private)
required_array :: proc {
    required_array_from_document,
    required_array_from_mapping,
}

@(private="file")
required_array_from_document :: proc(
    document: ^data_loading.Document,
    keys: ..string,
) -> ([]data_loading.DocumentValue, bool) {
    value, exists := data_loading.get_path(document, ..keys)
    if !exists {
        return nil, false
    }

    result, ok := value.([]data_loading.DocumentValue)
    return result, ok
}

@(private="file")
required_array_from_mapping :: proc(
    mapping: map[string]data_loading.DocumentValue,
    key: string,
) -> ([]data_loading.DocumentValue, bool) {
    value, exists := mapping[key]
    if !exists {
        return nil, false
    }

    result, ok := value.([]data_loading.DocumentValue)
    return result, ok
}

/*
required_mapping retrieves a mapping from a document path or mapping key.
*/
@(private)
required_mapping :: proc {
    required_mapping_from_document,
    required_mapping_from_mapping,
}

@(private="file")
required_mapping_from_document :: proc(
    document: ^data_loading.Document,
    keys: ..string,
) -> (map[string]data_loading.DocumentValue, bool) {
    value, exists := data_loading.get_path(document, ..keys)
    if !exists {
        return nil, false
    }

    result, ok := value.(map[string]data_loading.DocumentValue)
    return result, ok
}

@(private="file")
required_mapping_from_mapping :: proc(
    mapping: map[string]data_loading.DocumentValue,
    key: string,
) -> (map[string]data_loading.DocumentValue, bool) {
    value, exists := mapping[key]
    if !exists {
        return nil, false
    }

    result, ok := value.(map[string]data_loading.DocumentValue)
    return result, ok
}

/*
parse_i64_pair extracts a fixed 2-element i64 pair from a DocumentValue slice.
*/
@(private)
parse_i64_pair :: proc(values: []data_loading.DocumentValue) -> ([2]i64, bool) {
    if len(values) != 2 {
        return {}, false
    }

    first, first_is_integer := values[0].(i64)
    second, second_is_integer := values[1].(i64)
    if !first_is_integer || !second_is_integer {
        return {}, false
    }

    return {first, second}, true
}
