# Source this file to get a shell where `vpn` talks to a simulated OpenVPN
# session: no server, no sudo, nothing on your network is touched. It is what
# the demo GIF (vpn.tape) is recorded against.
#   source demo/env.sh; demo_start    ...    demo_stop
DEMO_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
export DEMO_ROOT=${DEMO_ROOT:-/tmp/vpn-demo}

demo_stop() {
	local f
	for f in "$DEMO_ROOT/traffic.pid" "$DEMO_ROOT/openvpn.pid"; do
		[ -r "$f" ] && kill "$(cat "$f")" 2>/dev/null
	done
	rm -rf "$DEMO_ROOT"
}

demo_start() {
	local s=$DEMO_ROOT/state
	demo_stop
	mkdir -p "$s" "$DEMO_ROOT/config" "$DEMO_ROOT/fake"
	echo "client" >"$DEMO_ROOT/config/office.ovpn"

	# A log that looks like a connection with two ping-restarts in the last hour.
	ts() { date -v-"$1"M -v+"${2:-0}"S '+%Y-%m-%d %H:%M:%S'; }
	{
		echo "$(ts 52) OpenVPN 2.6.12 arm64-apple-darwin24.0.0 [SSL (OpenSSL)] [LZO] [LZ4] [AEAD]"
		for m in 52 41 17; do
			if [ $m != 52 ]; then
				echo "$(ts $m) SIGUSR1[soft,ping-restart] received, process restarting"
				echo "$(ts $m 1) Restart pause, 1 second(s)"
			fi
			echo "$(ts $m 2) [vpn.example.com] Peer Connection Initiated with [AF_INET]203.0.113.10:1194"
			echo "$(ts $m 3) PUSH: Received control message: 'PUSH_REPLY,route-gateway 10.8.0.1,topology subnet,ping 5,ping-restart 120,ifconfig 10.8.0.6 255.255.255.0,cipher AES-256-GCM'"
			echo "$(ts $m 3) Opened utun device utun4"
			echo "$(ts $m 4) Initialization Sequence Completed"
		done
	} >"$s/office.log"

	# A process whose name ends in "openvpn", so vpn finds it running.
	cp /bin/sleep "$DEMO_ROOT/fake/openvpn"
	codesign --force -s - "$DEMO_ROOT/fake/openvpn" >/dev/null 2>&1 # a copied system binary is killed otherwise
	(
		"$DEMO_ROOT/fake/openvpn" 100000 >/dev/null 2>&1 &
		echo $! >"$DEMO_ROOT/openvpn.pid"
		echo $! >"$s/office.pid"
	)
	(
		awk -v dir="$DEMO_ROOT" -f "$DEMO_DIR/traffic.awk" >/dev/null 2>&1 &
		echo $! >"$DEMO_ROOT/traffic.pid"
	)
	while [ ! -s "$DEMO_ROOT/counters" ]; do sleep 0.1; done

	export PATH="$DEMO_DIR/shims:$PATH"
	export VPN_STATE_DIR=$s VPN_CONFIG_DIR=$DEMO_ROOT/config VPN_ALLOW_NONROOT=1
	export COLORTERM=truecolor
}

# Used while recording: the server goes quiet fourteen seconds into `vpn monitor`.
vpn() {
	if [ "${1:-}" = monitor ]; then
		( (sleep 14; touch "$VPN_STATE_DIR/.stall") >/dev/null 2>&1 & )
	fi
	command vpn "$@"
}

demo_prompt() { PS1=$'\[\e[1;32m\]❯\[\e[0m\] '; }
