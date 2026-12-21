# shellcheck shell=bash
# Translates the Home Assistant app options into the environment variables NPMplus reads.
#
# The translation table lives in option-env.map. Adding an option therefore means one line in
# config.yaml, one in that map and one in the translations; no shell code changes.

OPTIONS_FILE="${OPTIONS_FILE:-/data/options.json}"
OPTION_ENV_MAP="${OPTION_ENV_MAP:-/usr/local/share/npmplus-app/option-env.map}"
OPTION_ENV_PROGRAM="${OPTION_ENV_PROGRAM:-/usr/local/share/npmplus-app/options-to-environment.jq}"

# Settings where this app deliberately differs from NPMplus. It shares the network of the host, so it
# keeps clear of the ports of the host. Each applies only while neither an option nor an additional
# environment variable sets the same variable.
readonly APP_DEFAULTS=(
  HTTP_PORT=8080 # port 80 stays free; the router forwards 80 to 8080
  NPM_PORT=5594  # the admin interface over TLS; the ingress server shares the port (see ingress.sh)
)

# NPMplus starts as root, prepares its folders and then drops to PUID:PGID. The app lets it drop to
# an unprivileged user, which cannot bind ports below 1024: HTTPS moves to 8443 (the router forwards
# 443 to it). `advanced.run_as_root` keeps the upstream behaviour with the standard port.
readonly UNPRIVILEGED_DEFAULTS=(PUID=1000 PGID=1000 HTTPS_PORT=8443)
readonly ROOT_DEFAULTS=(PUID=0 PGID=0 HTTPS_PORT=443)

# Reads a single option by its dotted path ("migration.source"); prints nothing when it is unset.
options::get() {
  jq --raw-output --arg path "$1" \
    'getpath($path | split(".")) | select(. != null) | tostring' "$OPTIONS_FILE"
}

# Exports every mapped option that has a value and logs how many there were (never the values).
options::export_environment() {
  local name value count=0

  [[ -f $OPTIONS_FILE ]] || log::fatal "Options file ${OPTIONS_FILE} not found"

  while IFS='=' read -r -d '' name value; do
    export "${name}=${value}"
    count=$((count + 1))
  done < <(jq --join-output --rawfile map "$OPTION_ENV_MAP" --from-file "$OPTION_ENV_PROGRAM" "$OPTIONS_FILE")

  options::export_extra_environment
  options::export_app_defaults
  log::info "Applied ${count} configured option(s)"
}

options::export_app_defaults() {
  local entry name value account_defaults
  if [[ $(options::get advanced.run_as_root) == true ]]; then
    account_defaults=("${ROOT_DEFAULTS[@]}")
  else
    account_defaults=("${UNPRIVILEGED_DEFAULTS[@]}")
  fi
  for entry in "${APP_DEFAULTS[@]}" "${account_defaults[@]}"; do
    name=${entry%%=*}
    value=${entry#*=}
    [[ -n ${!name+x} ]] || export "${name}=${value}"
  done
}

# `advanced.extra_environment` is the escape hatch for upstream variables that have no dedicated
# option yet. Entries look like NAME=value and win over the options above.
options::export_extra_environment() {
  local entry name value
  while IFS= read -r entry; do
    [[ -n $entry ]] || continue
    name=${entry%%=*}
    value=${entry#*=}
    export "${name}=${value}"
    log::info "Extra environment variable set: ${name}"
  done < <(jq --raw-output '.advanced.extra_environment // [] | .[]' "$OPTIONS_FILE")
}
