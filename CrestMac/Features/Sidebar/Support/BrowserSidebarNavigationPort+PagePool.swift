import Foundation

extension BrowserSidebarNavigationPort {
    /// Binds the sidebar's navigation strip to the window's card pool.
    ///
    /// The pool is captured rather than read once: every closure goes back to
    /// it at call time, which is what keeps the strip's disabled states and its
    /// reload glyph inside Observation's tracking.
    init(pages: BrowserPagePool, commands: BrowserCommandActions?, showHistory: @escaping () -> Void) {
        self.init(
            canGoBack: { pages.canGoBack },
            canGoForward: { pages.canGoForward },
            backHistory: { pages.backHistory },
            forwardHistory: { pages.forwardHistory },
            perform: { commands?.perform($0) },
            goBackToHistoryItem: { item in pages.goBack(to: item) },
            goForwardToHistoryItem: { item in pages.goForward(to: item) },
            showHistory: showHistory,
            isLoading: { pages.activePage?.live.isLoading == true },
            hasActivePage: { pages.activePage != nil },
            activeURL: { pages.activePage?.live.displayURL },
            clearCookiesAndReload: { await pages.activePage?.clearSiteData(.siteData) }
        )
    }
}
