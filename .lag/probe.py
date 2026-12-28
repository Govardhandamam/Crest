import re,shutil,os
L='CrestMac/Features/Layout/'; E=L+'Components/Editor/'; C=E+'Canvas/'
shutil.copy('.lag/LagProbe.swift.txt',L+'Models/LagProbe.swift')
def after(f,anchor,name,code=None,body=False):
    s=open(f).read(); assert s.count(anchor)==1,(f,anchor,s.count(anchor))
    line=code or ('        %sLagProbe.count("%s")\n'%('let _ = ' if body else '',name))
    open(f,'w').write(s.replace(anchor,anchor+line))
B='    var body: some View {\n'
after(E+'BrowserLayoutEditorActionTile.swift',B,'tile.redraw',body=True)
after(E+'BrowserLayoutEditorTileGrip.swift','    func updateNSView(_ grip: Grip, context: Context) {\n','grip.update')
after(C+'BrowserLayoutEditorCanvas+Hover.swift','    func placeChip() {\n','chip.redraw')
after(C+'BrowserLayoutEditorCanvas+Hover.swift','    func placeGrips() {\n','grabbers.redraw')
after(C+'BrowserLayoutEditorCanvas.swift','    override func mouseMoved(with event: NSEvent) {\n','moves')
after(E+'BrowserLayoutEditorView.swift','        .onAppear {\n','',code='            LagProbe.browser = model.browser; LagProbe.start()\n')
f=E+'BrowserLayoutEditorStillPicture.swift'
if os.path.exists(f):
    after(f,'        guard let window, !bounds.isEmpty else { return }\n','',code="""        let lagStart = CACurrentMediaTime()
        defer { let us = Int((CACurrentMediaTime() - lagStart) * 1e6); LagProbe.count("still.draw"); LagProbe.counts["still.us", default: 0] += us; LagProbe.counts["still.max", default: 0] = max(us, LagProbe.counts["still.max", default: 0]) }
""")
    after(f,'        wings.displayIfNeeded()\n','',code='        LagProbe.counts["still.layout.us", default: 0] += Int((CACurrentMediaTime() - lagStart) * 1e6)\n')
    s=open(f).read()
    s=s.replace('            layer?.contents = nil\n','            layer?.contents = nil; LagProbe.mark("clear")\n')
    s=s.replace('            layer?.contents = image\n','            layer?.contents = image; LagProbe.mark("image")\n')
    s=s.replace('            self?.layer?.contents = image\n','            self?.layer?.contents = image; LagProbe.mark("image")\n')
    s=s.replace('self.subject == subject else { return }','self.subject == subject else { LagProbe.mark("dropped"); return }')
    assert 'mark("image")' in s; open(f,'w').write(s)
