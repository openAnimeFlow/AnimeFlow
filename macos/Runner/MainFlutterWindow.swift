import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private var downloadDirectoryHandler: DownloadDirectoryHandler?

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    downloadDirectoryHandler = DownloadDirectoryHandler(
      messenger: flutterViewController.registrar(forPlugin: "download_directory").messenger,
      window: self
    )

    super.awakeFromNib()
  }
}
