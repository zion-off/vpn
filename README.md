# vpn

Connect to an OpenVPN server from the macOS command line instead of the
OpenVPN Connect GUI. Give it your `.ovpn` file once; your VPN password is kept
in the System keychain.

![vpn status, events, monitor and doctor catching a stalled tunnel](demo/vpn.gif)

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
vpn doctor              # what is wrong with a flaky connection?
sudo vpn disconnect
```

| Command | What it does |
| --- | --- |
| `sudo vpn setup` | Guided setup. Run it again to replace the profile or password. |
| `sudo vpn connect` / `disconnect` | Connect in the background, or disconnect. |
| `vpn status` | Connection state, restarts in the last hour, and whether the tunnel answers a ping. Exits 0 when connected, so `vpn -q status && …` works. |
| `vpn events [-n count]` | What happened to the connection: starts, reconnects and every restart with its reason. The last five connections are kept. |
| `vpn doctor [-n seconds]` | Watches the tunnel and says whether the problem is your network, a stalled tunnel, or nothing. |
| `vpn log [-f]` | The OpenVPN log. |
| `vpn monitor` | Live download/upload graph; turns red and says `STALLED` when the server goes silent. Piped, it prints tab-separated samples. |
| `vpn profile add\|replace\|list\|remove` | Manage profiles (copies of `.ovpn` files in `~/.config/vpn`). |
| `vpn creds set\|show\|clear` | Manage the stored username and password (`set` and `clear` need sudo). |
| `sudo vpn autostart enable\|disable` | Connect when the Mac starts. |

If a command needs root and you didn't use `sudo`, `vpn` prints the exact
command to run instead.

## When the connection keeps dropping

`connected` only means the handshake finished. If the tunnel goes quiet,
openvpn waits two minutes before it restarts, and meanwhile `ssh` and friends
just hang.

```sh
vpn status      # 'restarts:' and 'tunnel:' show it at a glance
vpn events      # when it restarted, and why
vpn doctor      # watch for a while; separates your network from the tunnel
vpn monitor     # live; the header turns red and says STALLED
```

If `vpn doctor` reports a stalled tunnel while your own network is clean, the
problem is on the server side; `vpn events` and the doctor's output are what to
show whoever runs the server.

Stall detection and `doctor`'s byte counts need a connection started by this
version; reconnect once after upgrading (`sudo vpn disconnect && sudo vpn connect`).
If you use `autostart`, run `sudo vpn autostart enable` again to refresh the job.

Quit OpenVPN Connect before connecting with `vpn`, or the two will fight over
routes. See `man vpn` for every option, exit status and file location.
