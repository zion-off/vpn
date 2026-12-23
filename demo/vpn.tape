# Records demo/vpn.gif. Run from the repository root:  vhs demo/vpn.tape
# It drives the real bin/vpn against a simulated OpenVPN session (demo/env.sh),
# so it needs no VPN server, no sudo and touches nothing on your network.

Output demo/vpn.gif

Set Shell "bash"
Set FontFamily "JetBrainsMono Nerd Font Mono"
Set FontSize 15
Set LineHeight 1.15
Set Width 1420
Set Height 720
Set Padding 20
Set Margin 20
Set MarginFill "#262626"
Set BorderRadius 12
Set WindowBar Colorful
Set Theme "Jellybeans"
Set TypingSpeed 55ms
Set CursorBlink false
Set Framerate 30

# Setup, not recorded.
Hide
Type "source demo/env.sh && demo_prompt && demo_start && clear"
Enter
Sleep 4s
Show

Sleep 700ms
Type "# vpn: OpenVPN from the macOS command line"
Enter
Sleep 900ms

# 1. Is it up, and does traffic actually flow?
Type "vpn status"
Sleep 500ms
Enter
Sleep 4s

# 2. What happened to it?
Type "vpn events"
Sleep 500ms
Enter
Sleep 4500ms

# 3. Live graph. Fourteen seconds in, the server goes quiet (see demo/env.sh).
Ctrl+L
Sleep 400ms
Type "vpn monitor"
Sleep 500ms
Enter
Sleep 32s
Type "q"
Sleep 1s

# 4. The graph says the server went quiet. Is it your network or the server?
Sleep 500ms
Ctrl+L
Sleep 300ms
Type "vpn doctor -n 10"
Sleep 500ms
Enter
Sleep 11s
Sleep 4s

Hide
Type "demo_stop"
Enter
Sleep 500ms
