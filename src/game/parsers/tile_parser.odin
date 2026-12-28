package parsers

import "base:runtime"
import "core:log"
import "core:strings"
import "../../data_loading"
import "../model/tiles"
import "../model/utils"

parse_tile :: proc(
    document: ^data_loading.Document,
    allocator: runtime.Allocator,
) -> (tiles.Tile_Definition, Parse_Error) {
    if len(document.root) == 0 {
        return {}, empty_document("tile document is empty")
    }

    id, id_is_ok := required_string(document, "id")
    if !id_is_ok {
        return {}, invalid_format("field 'id' is missing or must be a string")
    }

    name, name_is_ok := required_string(document, "name")
    if !name_is_ok {
        return {}, invalid_format("field 'name' is missing or must be a string")
    }

    sprite_path, sprite_is_ok := required_string(document, "sprite")
    if !sprite_is_ok {
        return {}, invalid_format("field 'sprite' is missing or must be a string")
    }

    destructible, destructible_is_ok := required_bool(document, "destructible")
    if !destructible_is_ok {
        return {}, invalid_format("field 'destructible' is missing or must be a boolean")
    }

    walkable, walkable_is_ok := required_bool(document, "walkable")
    if !walkable_is_ok {
        return {}, invalid_format("field 'walkable' is missing or must be a boolean")
    }

    events_value, has_events := document.root["events"]
    if !has_events {
        return {}, invalid_format("field 'events' is missing")
    }

    events: []tiles.Tile_Event
    if _, is_null := events_value.(data_loading.Null); !is_null {
        event_array, is_array := required_array(document, "events")
        if !is_array {
            return {}, invalid_format("field 'events' must be null or a sequence of mappings")
        }

        events = make([]tiles.Tile_Event, len(event_array), allocator)
        for event_entry, index in event_array {
            event_mapping, is_mapping := event_entry.(map[string]data_loading.DocumentValue)
            if !is_mapping {
                return {}, invalid_format("tile events must be mappings")
            }

            event, event_err := parse_tile_event(event_mapping, allocator)
            if event_err.type != .NONE {
                return {}, event_err
            }
            events[index] = event
        }
    }

    tile := tiles.Tile_Definition{
        id = strings.clone(id, allocator),
        name = strings.clone(name, allocator),
        sprite = utils.Sprite{
            path = utils.Texture_Asset_Path(strings.clone(sprite_path, allocator)),
        },
        destructible = destructible,
        walkable = walkable,
        events = events,
    }
    log.debugf("Parsed tile '%s'", id)
    return tile, {}
}

@(private="file")
parse_tile_event :: proc(
    mapping: map[string]data_loading.DocumentValue,
    allocator: runtime.Allocator,
) -> (tiles.Tile_Event, Parse_Error) {
    trigger_name, trigger_is_ok := required_string(mapping, "trigger")
    if !trigger_is_ok {
        return {}, invalid_format("tile event 'trigger' is missing or must be a string")
    }
    trigger, trigger_exists := tiles.tile_event_trigger_from_string(trigger_name)
    if !trigger_exists {
        return {}, invalid_format(strings.concatenate({"unsupported tile event trigger: ", trigger_name}, allocator))
    }

    action_name, action_is_ok := required_string(mapping, "action")
    if !action_is_ok {
        return {}, invalid_format("tile event 'action' is missing or must be a string")
    }
    action, action_exists := tiles.tile_action_from_string(action_name)
    if !action_exists {
        return {}, invalid_format(strings.concatenate({"unsupported tile event action: ", action_name},allocator))
    }

    cooldown, cooldown_is_number := required_f64(mapping, "cooldown")
    if !cooldown_is_number {
        return {}, invalid_format("tile event 'cooldown' is missing or must be an f64")
    }

    event_sprite: utils.Visual = utils.Sprite{}
    if sprite_value, has_sprite := mapping["event_sprite"]; has_sprite {
        if _, is_null := sprite_value.(data_loading.Null); !is_null {
            sprite_path, is_string := required_string(mapping, "event_sprite")
            if !is_string {
                return {}, invalid_format("tile event 'event_sprite' must be a string or null")
            }
            event_sprite = utils.Sprite{
                path = utils.Texture_Asset_Path(strings.clone(sprite_path, allocator)),
            }
        }
    }

    return tiles.Tile_Event{
        trigger = trigger,
        action = action,
        cooldown = cooldown,
        event_sprite = event_sprite,
    }, {}
}
