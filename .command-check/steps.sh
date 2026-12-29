seen start
go t example.com "new tab example.com"
peek() { front; echo "   $(./ax "$pid" press "Learn more" option)"; sleep 6; seen "PEEK $1"; }
peek open; shot peek
key "peek: close keys" 'keystroke "w" using command down' 3; shot peek-closed
peek "open again"
key "peek: reload" 'keystroke "r" using command down' 4
key "peek: find" 'keystroke "f" using command down' 3; shot peek-find
key "peek: type in find" 'keystroke "example"' 2
key "peek: escape find" 'key code 53' 2
key "peek: palette" 'keystroke "k" using command down' 3
key "peek: close keys with palette" 'keystroke "w" using command down' 3
key "peek: close keys after palette" 'keystroke "w" using command down' 3; shot peek-end
key "close keys on the tab" 'keystroke "w" using command down' 3
