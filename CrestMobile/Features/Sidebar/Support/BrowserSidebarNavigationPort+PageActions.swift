import Foundation

extension BrowserSidebarNavigationPort {
    /// Binds the sidebar's navigation strip to the compact shell's page
    /// actions.
    ///
    /// The compact shell's page port serves the whole compact chrome, and the
    /// strip is only one of its readers. This narrows it to what the strip
    /// actually asks, so the shared strip never sees the rest.
    ///
    /// The actions are optional because the compact shell has no page at all
    /// between tabs. Absent, every question answers the way an empty strip
    /// needs it to.
    init(
        pageActions: MobileSelectedPageActionPort?, commands: MobileCommandActions?, showHistory: @escaping () -> Void
    ) {
        self.init(
            canGoBack: { pageActions?.canGoBack == true },
            canGoForward: { pageActions?.canGoForward == true },
            backHistory: { pageActions?.backHistory ?? [] },
            forwardHistory: { pageActions?.forwardHistory ?? [] },
            perform: { commands?.perform($0) },
            goBackToHistoryItem: { item in pageActions?.goBack(to: item) },
            goForwardToHistoryItem: { item in
                pageActions?.goForward(to: item)
            },
            showHistory: showHistory,
            isLoading: { pageActions?.activePage?.live.isLoading == true },
            // A Start Page is a page of its own with nothing to load again.
            hasActivePage: { pageActions?.activeURL != nil || pageActions?.activePage?.live.isLoading == true },
            activeURL: { pageActions?.activeURL },
            clearCookiesAndReload: {
                await pageActions?.clearSiteData(.siteData)
            }
        )
    }
}
