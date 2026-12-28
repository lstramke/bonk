package parsers

import "base:runtime"
import "core:log"
import "core:strings"
import "../../data_loading"
import "../model/armor"
import "../model/utils"

parse_armor :: proc(
    document: ^data_loading.Document,
    allocator: runtime.Allocator
) -> (armor.Armor_Definition, Parse_Error) {
    if len(document.root) == 0 {
        return {}, empty_document("armor document is empty")
    }

    id, id_is_ok := required_string(document, "id")
    if !id_is_ok {
        return {}, invalid_format("field 'id' is missing or must be a string")
    }

    display_name, display_name_is_ok := required_string(document, "display_name")
    if !display_name_is_ok {
        return {}, invalid_format("field 'display_name' is missing or must be a string")
    }

    description, description_is_ok := required_string(document, "description")
    if !description_is_ok {
        return {}, invalid_format("field 'description' is missing or must be a string")
    }

    armor_type_name, armor_type_is_ok := required_string(document, "type")
    if !armor_type_is_ok {
        return {}, invalid_format("field 'type' is missing or must be a string")
    }

    armor_type, armor_type_is_supported := armor.armor_type_from_string(armor_type_name)
    if !armor_type_is_supported {
        return {}, invalid_format(strings.concatenate({"unsupported armor type: ", armor_type_name}, allocator))
    }

    stats_mapping, stats_is_ok := required_mapping(document, "stats")
    if !stats_is_ok {
        return {}, invalid_format("field 'stats' is missing or must be a mapping")
    }

    stats, stats_err := parse_armor_stats(stats_mapping)
    if stats_err.type != .NONE {
        return {}, stats_err
    }

    assets_mapping, assets_is_ok := required_mapping(document, "assets")
    if !assets_is_ok {
        return {}, invalid_format("field 'assets' is missing or must be a mapping")
    }

    sprite_path, sprite_is_ok := required_string(assets_mapping, "sprite")
    if !sprite_is_ok {
        return {}, invalid_format("'assets.sprite' is missing or must be a string")
    }

    log.debugf("Parsed armor '%s' (type: %s)", id, armor_type_name)
    return armor.Armor_Definition{
        id = strings.clone(id, allocator),
        display_name = strings.clone(display_name, allocator),
        description = strings.clone(description, allocator),
        type = armor_type,
        stats = stats,
        assets = utils.Sprite{
            path = utils.Texture_Asset_Path(strings.clone(sprite_path, allocator)),
        },
    }, {}
}

@(private="file")
parse_armor_stats :: proc(
    stats_mapping: map[string]data_loading.DocumentValue,
) -> (armor.Armor_Stats, Parse_Error) {
    armor_mapping, armor_is_ok := required_mapping(stats_mapping, "armor")
    if !armor_is_ok {
        return {}, invalid_format("field 'stats.armor' is missing or must be a mapping")
    }

    physical, physical_is_ok := required_f64(armor_mapping, "physical")
    if !physical_is_ok {
        return {}, invalid_format("'stats.armor.physical' is missing or must be a floating-point number")
    }

    magic, magic_is_ok := required_f64(armor_mapping, "magic")
    if !magic_is_ok {
        return {}, invalid_format("'stats.armor.magic' is missing or must be a floating-point number")
    }

    return armor.Armor_Stats{
        physical = physical,
        magic = magic,
    }, {}
}
