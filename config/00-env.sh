# shellcheck disable=SC2034

hostname="$(uname --nodename)"
hostname="${hostname,,}"
is_virtualbox=true
has_wifi=false
