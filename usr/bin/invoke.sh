#!/bin/bash

#--------------------------------------------------------------------------------
function main()
{
    local -r longopts='help,kaniko,docker_compose,create_env,update_dependencies'
    local -r shortopts='hkdeu'
    local params="$(getopt --longoptions "${longopts}" --options "${shortopts}" --name "$PROGRAM_NAME" -- "$@")" || usage $?
#    eval set -- "$params"

    while true; do
        [ -z "${1:-}" ] && continue
        case "${1,,}" in
            -h|help)
                usage 0
                shift 1
                ;;
            -k|kaniko)
                [ ! -e "$ENV_FILE" ] && invoke::set_dot_env
                source "$ENV_FILE" 2>/dev/null
                invoke::cmdline 'native' "$ENV_FILE" | tee "$BUILD_ARGS"
                shift 1
                source "$BUILD_ARGS"
                exit
                ;;
            -d|docker_compose)
                [ ! -e "ENV_FILE" ] && invoke::set_dot_env
                invoke::docker_compose 2>&1 | tee "${WORKSPACE}/docker-compose.log"
                shift 1
                exit
                ;;
            -e|create_env)
                invoke::set_dot_env
                shift 1
                exit
                ;;
            -u|update_dependencies)
                invoke::update_dependent_files
                shift 1
                exit
                ;;
            --)
                shift 1
                break
                ;;
            *)
                echo "Not implemented: $1" >&2
                usage 1
                ;;
        esac
    done
    usage 0
    exit 0
}

#--------------------------------------------------------------------------------
function usage()
{
    local status="${1:-0}"

    echo "$0 [-h|-k|-d|-e|-u]"
    echo '    -h|--help                 - display this info'
    echo '    -k|--kaniko               - build the docker image using kaniko'
    echo '    -d|--docker_compose       - build the docker image using docker-compose'
    echo '    -e|--create_env           - update the .env file'
    echo '    -u|--update_dependencies  - update ci files'
    exit "$status"
}

#--------------------------------------------------------------------------------

PGM_DIR="$(dirname "$(which "$0")")"

if [ "${PGM_DIR:-}" ] && [ -e "${PGM_DIR}/invoke.bashlib" ]; then
  source "${PGM_DIR}/invoke.bashlib"
else
  echo 'cannot execute this script from current directory'
  exit
fi
invoke::initialize

main "$@"
