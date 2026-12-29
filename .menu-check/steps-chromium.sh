E=ddkjiahejlhfcafbddmgiahcphecmpfh
launch ext
page "https://chromewebstore.google.com/detail/ublock-origin-lite/$E" 12
click "Site Controls"; click "Install Extension…"; sleep 4; click "Add Extension"; sleep 12; click "Done"; sleep 1
fresh() { page "https://example.com/"; click "Site Controls"; sleep 1; rclick "extension-action-$E"; }
fresh; menu a; shot menu; row "Unpin from Toolbar"; sleep 1; state unpinned; shot unpinned
rclick "extension-action-$E"; menu b; row "Pin to Toolbar"; sleep 1; state pinned; key 'key code 53'
rclick "pinned-extension-action-$E"; menu strip; shot strip; row "Extension Settings…"; sleep 5; state options; shot options
rclick "pinned-extension-action-$E"; row "Manage Extension…"; sleep 5; state details; shot details
fresh; row "Manage Extensions…"; sleep 5; state manage; shot manage
fresh; row "View on Chrome Web Store"; sleep 9; state store
click "Show Spaces"; sleep 1; key 'key code 53'
fresh; click "site-control-extensions"; sleep 2; ./ax "$pid" dump | grep -i ublock | head -4; shot list; key 'key code 53'; key 'key code 53'
key 'keystroke "n" using {command down, option down}'; sleep 3; state quick; key 'keystroke "w" using command down'; sleep 2
fresh; row "Disable Extension"; sleep 3; state disabled; shot disabled
rclick "pinned-extension-action-$E"; menu off; shot off; row "Enable Extension"; sleep 3; state enabled
fresh; row "Remove Extension…"; sleep 3; state ask; shot ask; click "Remove from Work"; sleep 4; state removed; shot removed
