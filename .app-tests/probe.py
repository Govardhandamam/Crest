import pathlib
def r(p,a,b):
    f=pathlib.Path(p); s=f.read_text(); assert s.count(a)==1,(p,a); f.write_text(s.replace(a,b))
r('CrestShared/Infrastructure/Engines/Engines.swift','            Self.logger.debug("The core opened no page: \\(String(describing: error))")','            print("PROBE refused \\(String(describing: error)) for \\(intent)")')
r('CrestShared/Infrastructure/Engines/Engines.swift','            request.page.release(keepingState: false)\n','            print("PROBE nothing built for \\(intent) state \\(String(describing: request.page.state))")\n            request.page.release(keepingState: false)\n')
r('CrestTests/Support/BrowserStoredLibrary.swift','            throw LibraryError.sqlite(opened)\n','''            let held = FileManager.default.enumerator(atPath: directory.path)?.allObjects ?? []
            print("PROBE cannot open \\(url(of: file).path) extended \\(opened) holds \\(held)")
            throw LibraryError.sqlite(opened)
''')
r('CrestTests/Support/BrowserStoredLibrary.swift','        guard prepared == SQLITE_OK, let statement else { throw LibraryError.sqlite(prepared) }','''        guard prepared == SQLITE_OK, let statement else {
            let path = sqlite3_db_filename(connection, "main").map { String(cString: $0) } ?? ""
            let folder = (path as NSString).deletingLastPathComponent
            print("PROBE cannot read \\(path): \\(String(cString: sqlite3_errmsg(connection))) extended \\(sqlite3_extended_errcode(connection)) holds \\((try? FileManager.default.contentsOfDirectory(atPath: folder)) ?? [])")
            throw LibraryError.sqlite(prepared)
        }''')
# Each line below undoes or answers one suspected cause; the tests it explains must then pass.
r('CrestTests/Support/BrowserStoredLibrary.swift','SQLITE_OPEN_READONLY','SQLITE_OPEN_READWRITE')
r('CrestMac/App/Shell/BrowserMacWindows.swift','    unowned let engineHost: any BrowserMacEngineHost','    let engineHost: any BrowserMacEngineHost')
r('CrestTests/BrowserDurableTabCloseTests.swift','        actions.perform(.clearAllTabs)\n','''        actions.perform(.clearAllTabs)
        print("PROBE cleared at once \\(browser.shownSpace?.archive.contains(tabID: context.tab.id) == true)")
        for _ in 0..<50 where browser.shownSpace?.archive.contains(tabID: context.tab.id) != true {
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        print("PROBE cleared later \\(browser.shownSpace?.archive.contains(tabID: context.tab.id) == true)")
''')
r('CrestCore/src/CrestCore/Application/Device/Intents/Windows/OpenWindow.cs','if (!RestoresTabs || !returns) window','if (!RestoresTabs || (!returns && window.Id == Guid.Empty)) window')
r('CrestShared/Infrastructure/WebKit/ContentBlocking/WebKitContentRules.swift','{ balancedRuleLists == nil && errorDescription == nil }','{ false }')
