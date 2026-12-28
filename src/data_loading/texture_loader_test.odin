package data_loading

import "core:testing"
import "core:os"
import "core:fmt"

@(private)
Texture_Loader_Testcase :: struct {
	description: string,
	asset_path: string,
	fixture_filename: string,
	fixture_content: string,
	expected_error: Load_Error_Type,
}

@(test)
test_texture_loader_errors :: proc(t: ^testing.T) {
	defer free_all(context.allocator)

	temp_dir, err := os.make_directory_temp(
		"",
		"texture_loader_test_",
		context.allocator,
	)
	if err != nil {
		testing.fail(t)
		return
	}
	defer os.remove_all(temp_dir)

	testcases := []Texture_Loader_Testcase{
		{
			description = "empty asset path",
			asset_path = "",
			expected_error = .INVALID_FILE_PATH,
		},
		{
			description = "asset path outside asset root",
			asset_path = "unsupported.png",
			fixture_filename = "unsupported.png",
			fixture_content = "fixture",
			expected_error = .INVALID_FILE_PATH,
		},
		{
			description = "missing texture file",
			asset_path = "sprites/missing_texture.png",
			expected_error = .FILE_NOT_FOUND,
		},
	}

	loader := create_texture_loader(Path_Resolver{asset_root = temp_dir})

	for testcase in testcases {
		if len(testcase.fixture_filename) > 0 {
			fixture_path := fmt.aprintf(
				"%s/%s",
				temp_dir,
				testcase.fixture_filename,
			)
			write_err := os.write_entire_file(
				fixture_path,
				testcase.fixture_content,
			)
			if write_err != nil {
				testing.fail(t)
				return
			}
		}

		texture, load_error := load_texture(&loader, testcase.asset_path)

		if !testing.expect_value(t, load_error.type, testcase.expected_error) {
			continue
		}

		testing.expect(t, len(load_error.message) > 0, testcase.description)
		testing.expect_value(t, texture.id, 0)
	}
}