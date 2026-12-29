E=ddkjiahejlhfcafbddmgiahcphecmpfh
esc() { key 'key code 53'; key 'key code 53'; sleep 1; }
install() { page "https://chromewebstore.google.com/detail/ublock-origin-lite/$E" 12; click "Site Controls"; click "Install Extension…"; sleep 4; click "Add Extension"; sleep 12; click "Done"; sleep 1; page "https://example.com/"; }
launch strip; install; esc
rclick "pinned-extension-action-$E"; menu strip; shot strip; row "Extension Settings…"; sleep 6; state options; shot options
rclick "pinned-extension-action-$E"; row "Manage Extension…"; sleep 6; state details; shot details
rclick "pinned-extension-action-$E"; row "Remove Extension…"; sleep 3; state ask; shot ask; click "Remove from Work"; sleep 4; state removed; shot removed
launch quick; install
key 'keystroke "n" using {command down, option down}'; sleep 3; key 'keystroke "example.com"'; key 'key code 36'; sleep 8; shot quick; click "Site Controls"; sleep 2; shot quick-controls; rclick "extension-action-$E"; menu quick; shot quick-menu; row "Unpin from Toolbar"; sleep 2; state quick-unpinned; rclick "extension-action-$E"; row "Manage Extension…"; sleep 5; state quick-manage; shot quick-manage
flags="--load-extension=$here/panel --disable-features=DisableLoadExtensionCommandLineSwitch"
launch panel; page "https://example.com/"; click "Site Controls"; ./ax "$pid" dump | grep -i "panel test\|extension-action"; shot panel; id=$(./ax "$pid" dump | grep -o "[^-]extension-action-[a-p]*" | head -1 | cut -c2-); echo "ID $id"; rclick "$id"; menu panel; row "Open Side Panel"; sleep 4; state panel; shot panel-open
