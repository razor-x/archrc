# shellcheck disable=SC2034

paru_opts+=(--noprovides)

hostname="$(uname --nodename)"
hostname="${hostname,,}"
is_virtualbox=true
has_wifi=false
