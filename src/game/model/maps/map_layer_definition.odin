package maps

Map_Layer_Definition :: struct {
    id: string,
    tiles: [][]i64,
}

map_layer_definition_equals :: proc(a, b: Map_Layer_Definition) -> bool {
    if a.id != b.id || len(a.tiles) != len(b.tiles) {
        return false
    }

    for row in 0 ..< len(a.tiles) {
        if len(a.tiles[row]) != len(b.tiles[row]) {
            return false
        }
        for column in 0 ..< len(a.tiles[row]) {
            if a.tiles[row][column] != b.tiles[row][column] {
                return false
            }
        }
    }

    return true
}
