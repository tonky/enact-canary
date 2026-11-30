package canary

import "enact.dev/schema"

pipeline: schema.#Pipeline & {
	workspace_scope: ignore: [".gitignore", "README.md"]
	components: {
		root: {
			name:        "root"
			watch_paths: [".enact/**", "cue.mod/**", ".github/**"]
		}
		scope_a: {
			name:       "scope_a"
			recorder:   "trace"
			root:       "scope_a"
			depends_on: ["root"]
			target_scope: {
				tests:    ["scope_a/test_a.py"]
				fallback: "all"
				rules: [
					{match: ["scope_a/trigger.txt"], action: "full_component"},
					{match: ["scope_a/*.py"], engine: "reach"},
				]
			}
			test: {
				command: "python3 -m unittest {targets}"
				dir:     "."
				timeout: "10m"
			}
		}
		scope_b: {
			name:       "scope_b"
			recorder:   "trace"
			root:       "scope_b"
			depends_on: ["root"]
			target_scope: {
				tests:    ["scope_b/test_b.py"]
				fallback: "all"
				rules: [
					{match: ["scope_b/*.py"], engine: "reach"},
				]
			}
			test: {
				command: "python3 -m unittest {targets}"
				dir:     "."
				timeout: "10m"
			}
		}
		scope_c: {
			name:       "scope_c"
			recorder:   "trace"
			root:       "scope_c"
			depends_on: ["root"]
			target_scope: {
				tests:    ["scope_c/test_c.py"]
				fallback: "all"
				rules: [
					{match: ["scope_c/*.py"], engine: "reach"},
				]
			}
			test: {
				command: "python3 -m unittest {targets}"
				dir:     "."
				timeout: "10m"
			}
		}
	}
}
