#!/bin/sh

set -e

_print_usage() {
  echo "Usage: ./install.sh [BACKEND]"
  echo ""
  echo "Examples: ./install.sh x11"
  echo "          ./install.sh gnome # GNOME Wayland"
  echo "          ./install.sh kde   # KDE-Plasma Wayland"
  echo ""
}

_backend="$1"
if [ -z "${_backend}" ]; then
  _print_usage
  exit 1
fi

_arch="$(uname -m)"
case "${_arch}" in
    x86_64)
        _target_file="xremap-linux-x86_64-${_backend}.zip"
        ;;
    aarch64|arm64)
        _target_file="xremap-linux-aarch64-${_backend}.zip"
        ;;
    *)
        echo "Unsupported architecture: '${_arch}'. Only x86_64 and aarch64 are supported."
        exit 1
        ;;
esac
_target_url="https://github.com/xremap/xremap/releases/latest/download/${_target_file}"
echo "${_target_url}"

rm -rf ./tmp
mkdir -p ./tmp

curl -L "${_target_url}" -o ./tmp/xremap.zip
echo "Downloaded ./tmp/xremap.zip"
echo ""

unzip ./tmp/xremap.zip -d ./tmp

echo "Rename ./tmp/xremap as ./bin/xremap-${_backend}"
test -d ./bin || mkdir ./bin
mv ./tmp/xremap "./bin/xremap-${_backend}"
rm -r ./tmp

if ! [ -f ./bin/xremap ]; then
  echo "Create symlink ./bin/xremap -> xremap-${_backend}"
  ln -s "xremap-${_backend}" ./bin/xremap
fi

_repo_root_dir="$(pwd)"
_xremap_bin="${_repo_root_dir}/bin/xremap"
_xremap_config="${_repo_root_dir}/config.yml"

_xremap_service="${_repo_root_dir}/systemd/xremap.service"

echo "Create ${_xremap_service}"
mkdir -p ./systemd

echo "-----------------------------------"
cat <<EOF | tee "${_xremap_service}"
[Unit]
Description=xremap service

[Service]
Restart=on-failure
ExecStart=${_xremap_bin} --watch=device ${_xremap_config}

[Install]
WantedBy=default.target
EOF
echo "-----------------------------------"

echo "systemctl link ${_xremap_service}"
systemctl --user link "${_xremap_service}"
echo "systemctl daemon-reload"
systemctl --user daemon-reload
echo "systemctl enable --now xremap.service"
systemctl --user enable --now xremap.service

echo "Done"
