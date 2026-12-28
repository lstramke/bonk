package registry

import "base:runtime"
import "core:log"
import "../model/utils"
import rl "vendor:raylib"

Texture_Registry :: struct {
	textures: map[utils.Texture_Asset_Path]rl.Texture2D,
}

create_texture_registry :: proc(allocator: runtime.Allocator) -> Texture_Registry {
	return Texture_Registry{
		textures = make(map[utils.Texture_Asset_Path]rl.Texture2D, allocator),
	}
}

register_texture :: proc(
	registry: ^Texture_Registry,
	identifier: utils.Texture_Asset_Path,
	texture: rl.Texture2D,
) -> bool {
	if _, exists := registry.textures[identifier]; exists {
		log.warnf("Texture '%s' is already registered", string(identifier))
		return false
	}

	if texture.id == 0 {
		log.warnf("Texture '%s' has an invalid raylib handle", string(identifier))
		return false
	}

	for registered_id, registered_texture in registry.textures {
		if registered_texture.id == texture.id {
			log.warnf(
				"Texture handle for '%s' is already owned by '%s'",
				string(identifier),
				string(registered_id),
			)
			return false
		}
	}

	registry.textures[identifier] = texture
	log.infof("Registered texture '%s'", string(identifier))
	return true
}

get_texture :: proc(
	registry: ^Texture_Registry,
	identifier: utils.Texture_Asset_Path,
) -> (rl.Texture2D, bool) {
	texture, exists := registry.textures[identifier]
	if !exists {
		log.warnf("Texture '%s' is not registered", string(identifier))
		return {}, false
	}

	return texture, true
}

unload_texture :: proc(
	registry: ^Texture_Registry,
	identifier: utils.Texture_Asset_Path,
) -> bool {
	texture, exists := registry.textures[identifier]
	if !exists {
		log.warnf(
			"Cannot unload texture '%s': it is not registered",
			string(identifier),
		)
		return false
	}

	delete_key(&registry.textures, identifier)
	rl.UnloadTexture(texture)
	return true
}

unload_all_textures :: proc(registry: ^Texture_Registry) {
	for _, texture in registry.textures {
		rl.UnloadTexture(texture)
	}
	clear(&registry.textures)
}
