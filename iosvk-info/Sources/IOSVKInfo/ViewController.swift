import Foundation
import IOSVK
import UIKit

final class ViewController: UIViewController {
    private let titleLabel = UILabel()
    private let informationView = UITextView()

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .white

        titleLabel.text = "iOS-VK Info"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 30)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)

        informationView.isEditable = false
        informationView.font = UIFont.monospacedDigitSystemFont(ofSize: 14, weight: .regular)
        informationView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(informationView)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            informationView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            informationView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            informationView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            informationView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
        ])

        informationView.text = ViewController.makeReport()
    }

    private static var appVersion: Version {
        let string = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"
        let parts = string.split(separator: ".").compactMap { UInt32($0) }
        return Version(parts.count > 0 ? parts[0] : 1, parts.count > 1 ? parts[1] : 0, parts.count > 2 ? parts[2] : 0)
    }

    private static func makeReport() -> String {
        guard Driver.isInstalled else {
            return "\(Driver.defaultPath) is not installed.\nInstall the libiosvk package.\n"
        }

        do {
            let instance = try Instance(applicationName: "iOS-VK Info", applicationVersion: appVersion)
            var report = "Loaded \(instance.driver.path)\n\n"

            let devices = try instance.physicalDevices()
            if devices.isEmpty {
                report += "No Vulkan physical devices found.\n"
            }

            for (index, device) in devices.enumerated() {
                let p = device.properties
                report += """
                GPU \(index)
                -------------------------
                Name: \(p.name)
                Type: \(p.deviceType)
                Vendor ID: \(String(format: "0x%04X", p.vendorID))
                Device ID: \(String(format: "0x%04X", p.deviceID))
                Driver Version: \(p.driverVersion)
                Vulkan API: \(p.apiVersion)


                """
            }

            return report
        } catch {
            return "\(error)\n"
        }
    }
}