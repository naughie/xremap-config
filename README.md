My configuration of [`xremap`](https://github.com/xremap/xremap).

# Prerequisites

- [Rust (`cargo`)](https://rust-lang.org/tools/install/)
- [`curl`]
- [`unzip`]

Run the [following commands](https://github.com/xremap/xremap/blob/master/README.md#running-xremap-without-sudo) and reboot:

```
$ sudo gpasswd -a $USER input
$ echo 'KERNEL=="uinput", GROUP="input", TAG+="uaccess"' | sudo tee /etc/udev/rules.d/input.rules
```

# Install

```
$ git clone https://github.com/naughie/xremap-config
$ cd xremap-config
$ ./install.sh x11
# or (GNOME Wayland)
$ ./install.sh gnome
# or (KDE-Plasma Wayland)
$ ./install.sh kde
```

For the full list of the acceptable arguments, see the [documentation](https://github.com/xremap/xremap?tab=readme-ov-file#installation) of `xremap`.
