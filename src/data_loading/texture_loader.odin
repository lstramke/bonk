package data_loading

import "core:os"
import "core:fmt"
import "core:strings"
import rl "vendor:raylib"

Texture_Loader :: struct {
	path_resolver: Path_Resolver,
}

create_texture_loader :: proc(path_resolver: Path_Resolver) -> Texture_Loader {
	return Texture_Loader{path_resolver = path_resolver}
}

load_texture :: proc(
	loader: ^Texture_Loader,
	asset_path: string,
) -> (rl.Texture2D, Load_Error) {
	resolved_path, resolve_err := resolve_asset_path(&loader.path_resolver, asset_path)
	if resolve_err.type != .NONE {
		return {}, resolve_err
	}
	defer delete(resolved_path)

	if !os.is_file(resolved_path) {
		return {}, {
			.FILE_NOT_FOUND,
			fmt.tprintf("Texture file does not exist: %s", resolved_path),
		}
	}

	c_path := strings.clone_to_cstring(resolved_path, context.temp_allocator)
	defer delete(c_path, context.temp_allocator)

	texture := rl.LoadTexture(c_path)
	if texture.id == 0 {
		return {}, {
			.FILE_READ_FAILED,
			fmt.tprintf("raylib failed to load texture: %s", resolved_path),
		}
	}

	return texture, {}
}
