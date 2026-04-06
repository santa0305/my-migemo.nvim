.PHONY: test test-file



test:

	nvim --headless --noplugin -u tests/minimal_init.lua -c "lua MiniTest.run()" -c "qa"



test-file:

	test -n "$(FILE)" || (echo "FILE=tests/test_query.lua を指定してください" >&2; exit 1)

	nvim --headless --noplugin -u tests/minimal_init.lua -c "lua MiniTest.run_file(\"$(FILE)\")" -c "qa"

