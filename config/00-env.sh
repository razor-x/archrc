# shellcheck disable=SC2034

paru_opts+=(--noprovides)

hostname="$(uname --nodename)"
hostname="${hostname,,}"
is_virtualbox=true
has_wifi=false
has_gui=false

if [[ $hostname == 'minto' ]]; then
  has_gui=true
fi

if [[ $hostname == 'anny' ]]; then
  has_gui=true
fi
