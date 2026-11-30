package canary

import "enact.dev/schema"


pipeline: schema.#Pipeline & {
	name:        "enact-canary"
	description: "Isolated failed-only rerun canary for enact"
	ci: {
		gate:           true
		plan_artifact:  true
		soft_placement: {fallback_seconds: 15}
		scheduler: {makespan_tolerance: 1.05}
		history: {workflow: ".github/workflows/ci.yml"}
		concurrency: max_parallel_jobs: 16
		remote_cache: {
			secrets: {
				bucket:                 "R2_BUCKET"
				access_key_id:          "R2_ACCESS_KEY_ID"
				secret_access_key:      "R2_SECRET_ACCESS_KEY"
				read_access_key_id:     "R2_READ_ACCESS_KEY_ID"
				read_secret_access_key: "R2_READ_SECRET_ACCESS_KEY"
			}
			public_url: "https://canary-cache.tonky.dev"
			public_key: "enve-r2-1:ckHPTeWVef6mba+1AwWHjKYCsUWKPfP9IXPm5YXNoHg="
			repo:       "tonky/enact-canary"
			branch:     "enact"
		}
		binaries: {
			dest:   "job_local"
			inputs: [".enact/ci.cue"]
			fetch: """
				set -euo pipefail
				case "$(uname -m)" in
				  aarch64|arm64)
				    P=linux-aarch64
				    S_enact="924045aa961b11f26dcd5c790a01f4b7ff494ca7196885ce5714365046138378"
				    S_enve="7613bb238763d12cfd0e9c82c91f3c4faa549cae0394307009c08defd7277aaa"
				    S_loader="44c8ad37bbf888e130d43bc135ab731ce3f283ab13aa90f53d46a93f3fff66e3"
				    ;;
				  *)
				    P=linux-x86_64
				    S_enact="7a3cca315296404b8a869e91afbcb767c4d82113f09be765163f85025627d702"
				    S_enve="8adb0629da75b1ff236b0e1147c52e3281577f7351f426d809f54a5546b8ae85"
				    S_loader="ebe7af7effd946b4e379b6b4c36c15fb5d408a7f0dc2fe30bd8fc7ccfd532805"
				    ;;
				esac
				tag="enact-bin-8250d834fca62d0a"
				base="https://github.com/tonky/enact-canary/releases/download/$tag"
				dest="${ENACT_BINARIES_DIR:?}/$P"
				mkdir -p "$dest"
				curl -fsSL "$base/enact-$P"             -o "$dest/enact"
				curl -fsSL "$base/enve-$P"              -o "$dest/enve"
				curl -fsSL "$base/enact-ebpf-loader-$P" -o "$dest/enact-ebpf-loader"
				chmod +x "$dest/enact" "$dest/enve" "$dest/enact-ebpf-loader"
				printf '%s  %s\\n%s  %s\\n%s  %s\\n' "$S_enact" "$dest/enact" "$S_enve" "$dest/enve" "$S_loader" "$dest/enact-ebpf-loader" | sha256sum -c --quiet -
				"""
		}
		workers: {
			github: {
				preset:             "github-public"
				labels:             ["ubuntu-26.04"]
				quota_group:        "github-public"
				tier:               "on_demand"
				available:          20
				cost_per_min:       0
				setup_overhead_sec: 30
				throughput:         1.0
				timeout_minutes:    15
			}
		}
	}
	workflows: {
		ci: {
			layout:   "staged"
			services: "disabled"
			concurrency: {scope: "branch", cancel_in_progress: true}
			triggers: {
				pull_request: branches: ["enact"]
			}
			stages: [{
				name:      "test"
				matrix:    true
				select:    ["test"]
				fail_fast: false
				services:  "disabled"
			}]
		}
		local: {
			services: "disabled"
			stages: [{name: "dev", select: ["test"]}]
		}
	}
}
