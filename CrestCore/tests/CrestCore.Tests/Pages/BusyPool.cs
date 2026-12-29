using Xunit;

namespace CrestCore.Tests;

/// Temporary: the history test while every shared thread is held.
public sealed class BusyPool {
    [Fact]
    public void Held() {
        for (int held = 0; held < 300; held++) ThreadPool.UnsafeQueueUserWorkItem(_ => Thread.Sleep(3000), null);
        var watch = System.Diagnostics.Stopwatch.StartNew();
        string result = "";
        var thread = new Thread(() => {
            try {
                new TabHistoryFileTests().AHistoryIsWrittenSoonAfterItChanges();
                result = "passed";
            } catch (Exception error) {
                result = "failed: " + error.Message.ReplaceLineEndings(" ");
            }
        });
        thread.Start();
        thread.Join();
        File.AppendAllText(Path.Combine(Path.GetTempPath(), "crest-busy.txt"),
            $"old writer {Environment.GetEnvironmentVariable("CREST_OLD_WRITER")}: {result} after {watch.ElapsedMilliseconds} ms\n");
    }
}
