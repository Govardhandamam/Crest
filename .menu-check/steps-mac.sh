send() { read -r x y w h <<< "$(osascript -e "tell application \"System Events\" to tell (first process whose unix id is $pid) to get {position, size} of window 1" | tr -d ',')"; echo "window $x $y $w $h"; ./pointer click $((x + w * 65 / 100)) $((y + h * 75 / 100)); sleep 2; }
site() { echo "$*" > /tmp/menu/site; sleep 1; }
go() { key 'keystroke "l" using command down'; sleep 1; key "keystroke \"http://127.0.0.1:8124/$1\""; sleep 1; key 'key code 36'; sleep 5; }
tab() { key 'keystroke "t" using command down'; sleep 3; key "keystroke \"http://127.0.0.1:8124/$1\""; sleep 1; key 'key code 36'; sleep 5; }
r() { site "mark $VERSION $1"; key "keystroke \"r\" using $2"; sleep 5; }
site up; launch g; tab form; send; sleep 3; shot g-sent; r "sent form, Command-R" "command down"; shot g-after; state g-after; r "sent form, Reload from Origin" "{command down, shift down}"; site "mark $VERSION sent form, the Reload button"; click reload-control; sleep 4; shot g-button
site up; launch h; tab form; site down; send; sleep 3; shot h-error; site up; r "form sent while down, Command-R" "command down"; shot h-after
site up; launch i; tab form; site down; send; sleep 3; site up; site "mark $VERSION form sent while down, Try Again"; click "Try Again"; sleep 4; shot i-after
