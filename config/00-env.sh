# shellcheck disable=SC2034

paru_opts+=(--noprovides)

hostname="$(uname --nodename)"
hostname="${hostname,,}"
is_kvm=false
has_wifi=false
has_gui=false

if [[ $(systemd-detect-virt --vm) == kvm ]]; then
  is_kvm=true
fi

if [[ $hostname == 'minto' ]]; then
  has_gui=true
fi
