site() { echo "$*" > /tmp/menu/site; sleep 1; }
go() { key 'keystroke "l" using command down'; sleep 1; key "keystroke \"http://127.0.0.1:8124/$1\""; sleep 1; key 'key code 36'; sleep 5; }
tab() { key 'keystroke "t" using command down'; sleep 3; key "keystroke \"http://127.0.0.1:8124/$1\""; sleep 1; key 'key code 36'; sleep 5; }
r() { site "mark $VERSION $1"; key "keystroke \"r\" using $2"; sleep 5; }
site down; launch a; tab golf; shot a-error; site up; r "first load failed, Command-R" "command down"; shot a-after
site down; launch b; tab hotel; site up; r "first load failed, Reload from Origin" "{command down, shift down}"
site down; launch c; tab india; site up; site "mark $VERSION first load failed, the Reload button"; click reload-control; sleep 4
site up; launch d; tab alpha; site down; go bravo; shot d-error; site up; r "another site failed over a loaded page, Command-R" "command down"; shot d-after; state d-after
launch e; key 'keystroke "t" using command down'; sleep 3; key 'keystroke "http://127.0.0.1:8124/slow"'; sleep 1; key 'key code 36'; sleep 4; key 'keystroke "." using command down'; sleep 3; shot e-stopped; r "first load stopped, Command-R" "command down"
launch f; tab juliet; site down; r "loaded page, site goes down, Command-R" "command down"; site up; r "loaded page, site is back, Command-R" "command down"; shot f-after; state f-after
key 'keystroke "[" using command down'; sleep 3; state f-back
