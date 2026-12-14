#!/usr/bin/env bash
# Makes `daemon.agentProfiles` of the Paseo config equal to paseo-agent-profiles/*.md.
# Dry run by default. `--apply` makes a backup, then writes the config.
set -euo pipefail

case "${1:-}" in
  "" | --apply) ;;
  *) echo "Usage: $0 [--apply]" >&2; exit 1 ;;
esac

source_dir="$(dirname "$0")/paseo-agent-profiles"
config_path="${PASEO_CONFIG:-$HOME/.paseo/config.json}"
# The front matter keys are the Paseo profile fields. The text after it is `systemPrompt`.
front_matter_keys=(name notes provider model modeId thinkingOptionId)

# The new config holds the provider credentials, so it stays in a private directory.
work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT

fail() {
  echo "$1" >&2
  exit 1
}

# Prints one front matter value. A folded value (`key: >-`) becomes one line.
front_matter_value() {
  awk -v key="$2" '
    NR == 1 { next }
    /^---$/ { exit }
    folded { if (/^  /) { sub(/^ +/, ""); value = value separator $0; separator = " "; next } else exit }
    index($0, key ": ") == 1 { value = substr($0, length(key) + 3); if (value != ">-") exit; value = ""; folded = 1 }
    END { print value }
  ' "$1"
}

for file in "$source_dir"/*.md; do
  [ "$(head -n 1 "$file")" = "---" ] || fail "$file: front matter not found"
  fields=()
  for key in "${front_matter_keys[@]}"; do
    value=$(front_matter_value "$file" "$key")
    [ -n "$value" ] || fail "$file: \"$key\" is missing"
    fields+=(--arg "$key" "$value")
  done
  profile=$(jq -n "${fields[@]}" \
    --arg systemPrompt "$(awk 'count >= 2 { print; next } /^---$/ { count++ }' "$file" | sed '/./,$!d')" \
    '$ARGS.named')

  # A wrong model or thinking level shows only when an agent starts, so check both here.
  provider=$(jq -r '.provider' <<<"$profile")
  [ -f "$work_dir/models-$provider.json" ] || paseo provider models "$provider" --json >"$work_dir/models-$provider.json"
  jq -e --argjson profile "$profile" \
    'any(.[]; .id == $profile.model and (.thinkingOptionIds | index($profile.thinkingOptionId) != null))' \
    "$work_dir/models-$provider.json" >/dev/null ||
    fail "$file: provider \"$provider\" has no model \"$(jq -r '.model' <<<"$profile")\" with thinking \"$(jq -r '.thinkingOptionId' <<<"$profile")\""

  # `printf`, not `echo`: under `sh`, echo turns the `\n` inside a JSON string into a real line break.
  printf '%s\n' "$profile" >>"$work_dir/sources.jsonl"
done

# Paseo profile IDs are opaque, so a source file finds its profile by name.
slug='def slug: ascii_downcase | gsub("[^a-z0-9]+"; "-");'

jq -r --slurpfile sources "$work_dir/sources.jsonl" "$slug"'
  (.daemon.agentProfiles // []) as $profiles
  | ($sources[] as $source
      | ($profiles | map(select((.name | slug) == ($source.name | slug))) | first) as $existing
      | [$source | to_entries[] | select($existing == null or .value != $existing[.key]) | .key] as $changed
      | if $existing == null then "\($source.name): new profile"
        elif ($changed | length) > 0 then "\($source.name): \($changed | join(", "))"
        else "\($source.name): no change" end),
    ($profiles[]
      | select(.name | slug | IN($sources[] | .name | slug) | not)
      | "\(.name): no source file, remove")
' "$config_path"

jq --slurpfile sources "$work_dir/sources.jsonl" "$slug"'
  (.daemon.agentProfiles // []) as $profiles
  | .daemon.agentProfiles = [
      $sources[] as $source
      | (($profiles | map(select((.name | slug) == ($source.name | slug))) | first)
          // {id: "agent_profile_\(now | floor)_\($source.name | slug | gsub("-"; ""))"})
        + $source
    ]
' "$config_path" >"$work_dir/config.json"

if cmp -s "$work_dir/config.json" "$config_path"; then
  echo "The config is up to date."
elif [ "${1:-}" != "--apply" ]; then
  echo "Dry run. Use --apply to write the config."
else
  backup_path="$config_path.bak-$(date +%Y%m%d-%H%M%S)"
  cp -p "$config_path" "$backup_path"
  # A redirect keeps the file mode of the config.
  cat "$work_dir/config.json" >"$config_path"
  echo "Backup: $backup_path"
  echo "Run: paseo reload"
fi
