"""Test only: more Spaces in the showcase session, and a fixed size, by environment."""
import pathlib
p = pathlib.Path("CrestShared/Infrastructure/Core/Seeds/Fixtures/SessionShowcaseSeed.swift"); s = p.read_text()
a = "SessionState.Seed(spaces: [makeWorkSpace(), makePersonalSpace()])"
assert s.count(a) == 1
p.write_text(s.replace(a, '''let count = Int(ProcessInfo.processInfo.environment["CREST_TEST_SPACES"] ?? "") ?? 2
        let symbols = ["house.fill", "book.fill", "gamecontroller.fill", "basket.fill", "shield.fill", "airplane", "music.note", "leaf.fill", "flame.fill"]
        let more = count > 2 ? (3...count).map { number in
            SpaceState.Seed(
                name: "Space \\(number)", symbol: symbols[number % symbols.count],
                accent: SpaceAccent.all[number % SpaceAccent.all.count],
                branding: SpaceAccent.all[number % SpaceAccent.all.count].house, tabs: [.startPage()])
        } : []
        return SessionState.Seed(spaces: [makeWorkSpace(), makePersonalSpace()] + more)'''))
for f, n in (("CrestMac/Features/Layout/Components/BrowserLayoutSpaceWell.swift", "sizing: appearance.spaceIconSizing,"),
             ("CrestShared/Features/Sidebar/Components/BrowserSpaceSwitcher/BrowserSpaceSwitcher.swift", "iconSizing: appearance.spaceIconSizing,")):
    p = pathlib.Path(f); s = p.read_text(); assert s.count(n) == 1
    p.write_text(s.replace(n, n.split(":")[0] + ': ProcessInfo.processInfo.environment["CREST_TEST_FIXED"] == nil ? appearance.spaceIconSizing : .manual,'))
