import UIKit

class DetailViewController: UIViewController {

    @IBOutlet weak var ipLabel: UILabel!
    @IBOutlet weak var detailsLabel: UILabel!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Details"
        view.backgroundColor = .systemBackground
        fetchPublicIP()
    }

    private func fetchPublicIP() {
        activityIndicator.startAnimating()
        ipLabel.text = "Fetching IP..."
        
        guard let url = URL(string: "https://api.ipify.org?format=json") else { return }
        
        let task = URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    self?.activityIndicator.stopAnimating()
                    self?.ipLabel.text = "Error: \(error.localizedDescription)"
                }
                return
            }
            
            guard let data = data else { return }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let ip = json["ip"] as? String {
                    DispatchQueue.main.async {
                        self?.ipLabel.text = "Public IP: \(ip)"
                        self?.fetchGeoDetails(for: ip)
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self?.activityIndicator.stopAnimating()
                    self?.ipLabel.text = "Failed to parse IP"
                }
            }
        }
        task.resume()
    }
    
    private func fetchGeoDetails(for ip: String) {
        guard let url = URL(string: "https://ipinfo.io/\(ip)/geo") else { return }
        
        let task = URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    self?.activityIndicator.stopAnimating()
                    self?.detailsLabel.text = "Error fetching details: \(error.localizedDescription)"
                }
                return
            }
            
            guard let data = data else { return }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                    let city = json["city"] as? String ?? "N/A"
                    let region = json["region"] as? String ?? "N/A"
                    let country = json["country"] as? String ?? "N/A"
                    let org = json["org"] as? String ?? "N/A"
                    let loc = json["loc"] as? String ?? "N/A"
                    
                    let details = """
                    City: \(city)
                    Region: \(region)
                    Country: \(country)
                    Location: \(loc)
                    ISP/Org: \(org)
                    """
                    
                    DispatchQueue.main.async {
                        self?.activityIndicator.stopAnimating()
                        self?.detailsLabel.text = details
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self?.activityIndicator.stopAnimating()
                    self?.detailsLabel.text = "Failed to parse details"
                }
            }
        }
        task.resume()
    }
}
