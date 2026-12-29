launch peek; page red; shot peek-0-start
for i in 1 2 3; do
  at=$(./ax "$pid" find "peek link" | head -1); echo "link $at"; ./pointer peek $at; sleep 4; ./ax "$pid" dump | grep -i "peek-" | head -6; [ $i = 1 ] && shot peek-1-open
  record "peek-$i" 4; click "peek-open-selected-space"; wait $recorder; [ $i = 1 ] && shot peek-2-kept
  page red
done
launch tabs; page red; page green; page blue; page white
for ms in 60 120 180 230 300 600; do record "tab-$ms" 3; ./keys ctrltab $ms; wait $recorder; sleep 1; done
shot tabs-end
launch side; page white; shot side-0-docked
se 'click (first menu item of menu 1 of menu bar item "View" of menu bar 1 whose name contains "Hide Sidebar")'; sleep 2; ./pointer move 700 420; sleep 1; shot side-1-hidden
for i in 1 2 3; do
  ./pointer move $((X+3)) 420; sleep 0.3; ./pointer move $((X+1)) 424; sleep 2; [ $i = 1 ] && shot side-2-floating
  record "side-$i" 4; ./pointer move 800 430; wait $recorder; sleep 1
done
se 'click (first menu item of menu 1 of menu bar item "View" of menu bar 1 whose name contains "Dock Sidebar")'; sleep 2; shot side-3-redocked
kill $pid; ls -la out; exit 0
