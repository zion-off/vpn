# vpn

Connect to an OpenVPN server from the macOS command line instead of the
OpenVPN Connect GUI. Give it your `.ovpn` file once; your VPN password is kept
in the System keychain.

## Install

```sh
brew install openvpn
git clone <this repo> vpn && cd vpn
make install            # use sudo make install if /usr/local isn't writable
```

This installs `vpn` to `/usr/local/bin` and its man page to
`/usr/local/share/man`. Set `PREFIX=...` to install elsewhere, and run
`make uninstall` to remove it. You need to be an admin, because connecting
requires `sudo`.

## Use

```sh
sudo vpn setup          # asks for your .ovpn path, VPN login, and autostart
sudo vpn connect
vpn status
vpn monitor             # live traffic graph
sudo vpn disconnect
```

| Command | What it does |
| --- | --- |
| `sudo vpn setup` | Guided setup. Run it again to replace the profile or password. |
| `sudo vpn connect` / `disconnect` | Connect in the background, or disconnect. |
| `vpn status` | Connection state. Exits 0 when connected, so `vpn -q status && …` works. |
| `vpn log [-f]` | The OpenVPN log. |
| `vpn monitor` | Live download/upload graph. Piped, it prints tab-separated samples. |
| `vpn profile add\|replace\|list\|remove` | Manage profiles (copies of `.ovpn` files in `~/.config/vpn`). |
| `vpn creds set\|show\|clear` | Manage the stored username and password (`set` and `clear` need sudo). |
| `sudo vpn autostart enable\|disable` | Connect when the Mac starts. |

If a command needs root and you didn't use `sudo`, `vpn` prints the exact
command to run instead.

Quit OpenVPN Connect before connecting with `vpn`, or the two will fight over
routes. See `man vpn` for every option, exit status and file location.
