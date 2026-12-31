# shellcheck disable=SC2034

paru_opts+=(--noprovides)

hostname="$(uname --nodename)"
hostname="${hostname,,}"
is_kvm=false
has_bluetooth=false
has_wifi=false
has_gui=false

if [[ $(systemd-detect-virt --vm) == kvm ]]; then
  is_kvm=true
fi

if compgen -G '/sys/class/bluetooth/hci[0-9]*' >/dev/null; then
  has_bluetooth=true
fi

if compgen -G '/sys/class/ieee80211/*' >/dev/null; then
  has_wifi=true
fi

if [[ $hostname == 'minto' ]]; then
  has_gui=true
fi

if [[ $hostname == 'anny' ]]; then
  has_gui=true
fi
