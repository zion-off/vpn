# Simulated tunnel traffic for the demo. Once a second it writes the interface
# byte counters (read by the netstat shim) and openvpn's status file. If the
# "stall" flag file exists, nothing arrives from the server any more, but the
# Mac keeps sending, as it does when a real tunnel stalls.
BEGIN {
	srand(7); rx = 48213004; tx = 5120331; link = 49660000; t = 0
	ctr = dir "/counters"; st = dir "/state/office.status"; flag = dir "/state/.stall"
	while (1) {
		stalled = ((getline line < flag) >= 0); close(flag)
		t++
		burst = (rand() < 0.10)
		r = 260000 + 190000 * sin(t / 4.3) + 120000 * sin(t / 1.3)
		if (burst) r += 600000 + rand() * 1800000
		if (r < 15000) r = 15000 + rand() * 10000
		u = 40000 + 30000 * sin(t / 3 + 1) + rand() * 25000
		if (burst) u += 90000
		if (stalled) { r = 0; u = 6000 + rand() * 9000 }
		rx += r; tx += u
		if (!stalled) link += r * 1.03 + 90
		printf "%d %d\n", rx, tx > (ctr ".tmp"); close(ctr ".tmp")
		printf "OpenVPN STATISTICS\nTCP/UDP read bytes,%d\n", link > (st ".tmp"); close(st ".tmp")
		system("mv -f '" ctr ".tmp' '" ctr "'; mv -f '" st ".tmp' '" st "'; sleep 1")
	}
}
