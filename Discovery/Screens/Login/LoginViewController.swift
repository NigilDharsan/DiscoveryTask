import UIKit

class LoginViewController: UIViewController {
    
    @IBOutlet weak var loginButton: UIButton!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
   

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        activityIndicator.isHidden = true
    }

  

    @IBAction func handleLogin(_ sender: Any) {
        activityIndicator.isHidden = false

        activityIndicator.startAnimating()
        loginButton.isEnabled = false

        LoginManager.shared().login { [weak self] success, error in
            DispatchQueue.main.async {
                self?.activityIndicator.stopAnimating()
                self?.loginButton.isEnabled = true
                self?.activityIndicator.isHidden = true

                if success {
                    // Navigate to Discovery
                    self?.navigateToDiscovery()
                } else {
                    let alert = UIAlertController(title: "Error", message: error?.localizedDescription ?? "Login failed", preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: "OK", style: .default))
                    self?.present(alert, animated: true)
                }
            }
        }
    }

    private func navigateToDiscovery() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let discoveryVC = storyboard.instantiateViewController(withIdentifier: "DiscoveryViewController") as? DiscoveryViewController {
            let nav = UINavigationController(rootViewController: discoveryVC)
            nav.modalPresentationStyle = .fullScreen
            present(nav, animated: true)
        }
    }
}

