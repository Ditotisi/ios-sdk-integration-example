import UIKit
import genericApi
import Toast

class MainViewController: UIViewController, VerihubsDelegate {
    var verisdk: VerihubsSDK!

    func onActivityResult(responseResult: [AnyHashable: Any]) {
        let status = responseResult["status"] as! String
        let logs = responseResult["logs"] as! String
        print("SDK Logs: ", logs)
        if(status == "PROCESS_SUCCESS") {
            // let base64_image = responseResult["base64_image"] as! String
            let response = responseResult["response"] as! [AnyHashable : Any]
            let responseDeepfake = responseResult["responseDeepfake"] as! [AnyHashable : Any]
            if let deepfakeResult = responseDeepfake["deepfake"] as? Int {
                if deepfakeResult == 0 {
                    print("Deepfake check passed")
                } else {
                    print("Deepfake check failed")
                }
            }
            if let liveness = response["liveness"] as? [String: Any],
               let resultStatus = liveness["status"] as? Int {
                if resultStatus == 1 {
                    print("Liveness Check Passed")
                    self.view.makeToast("Liveness check passed 🎉", duration: 10.0, position: .bottom)
                } else {
                    print("Liveness Check Failed")
                    self.view.makeToast("Liveness check failed 😕", duration: 10.0, position: .bottom)
                }
            }
        } else if(status == "PROCESS_FAILED") {
            print("PROCESS_FAILED : ")
        } else {
            print("Uknown Process Status")
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .white

        // MARK: - Label setup
        let label = UILabel()
        label.text = "Welcome to Verihubs SDK Integration Demo"
        label.textColor = .systemBlue
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false  // ✅ enable Auto Layout
        view.addSubview(label)

        // MARK: - Button setup
        let button = UIButton(type: .system)
        button.setTitle("Start Liveness", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 20, weight: .medium)
        button.backgroundColor = .systemBlue
        button.tintColor = .white
        button.layer.cornerRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false  // ✅ enable Auto Layout
        button.addTarget(
            self,
            action: #selector(startLiveness),
            for: .touchUpInside
        )
        view.addSubview(button)

        // MARK: - Constraints
        NSLayoutConstraint.activate([
            // Center label horizontally and vertically
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(
                equalTo: view.centerYAnchor,
                constant: -40
            ),

            // Center button below the label
            button.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            button.topAnchor.constraint(
                equalTo: label.bottomAnchor,
                constant: 24
            ),
            button.widthAnchor.constraint(equalToConstant: 180),
            button.heightAnchor.constraint(equalToConstant: 50),
        ])

        // Initialize SDK
        verisdk = VerihubsSDK()
        let licenseID =
            (Bundle.main.object(forInfoDictionaryKey: "LICENSE_ID") as? String
                ?? "")
        let baseproxyURL =
            (Bundle.main.object(forInfoDictionaryKey: "PROXY_URL") as? String
                ?? "")
        let proxyURL = "https://" + baseproxyURL
        let licenseProxy = proxyURL + "/proxy/license/\(licenseID)/check"
        let livenessProxy = proxyURL + "/proxy/face/liveness"
        let secProxy = proxyURL + "/proxy/encryption/generate-key"
        let deepfakeProxy = proxyURL + "/proxy/face/deepfake"

        verisdk.setProxy(
            licenseProxy: licenseProxy,
            livenessProxy: livenessProxy,
            secProxy: secProxy
        )
        verisdk.setDeepfakeProxy(proxy: deepfakeProxy)
        verisdk.deepfakeDetection(isUseDeepfakeDet: true, isDeepfakeOnly: false)

    }

    @objc func startLiveness() {
        let licenseID =
            (Bundle.main.object(forInfoDictionaryKey: "LICENSE_ID") as? String
                ?? "")
        let licenseKey =
            (Bundle.main.object(forInfoDictionaryKey: "LICENSE_KEY") as? String
                ?? "")
        
        print(licenseKey)

        verisdk.licenseCheck(licenseId: licenseID, publicKeyString: licenseKey)
        { licenseCondition in
            DispatchQueue.main.async {
                switch licenseCondition {
                case "LICENSE_CHECK_SUCCESS":
                    print("✅ License is valid.")
                case "LICENSE_CHECK_INTERNET_ERROR":
                    print("⚠️ License internet error.")
                case "LICENSE_CHECK_INVALID":
                    print("❌ License invalid.")
                case "LICENSE_CHECK_NETWORK_ERROR":
                    print("🌐 Network issue detected.")
                case "LICENSE_CHECK_UNDEFINED_ERROR":
                    print("❌ License check undefined error: ", licenseCondition)
                default:
                    print("Unknown license condition:", licenseCondition)
                }
            }
        }
        verisdk.verifyLiveness(viewController: self, delegate: self)
    }
}
