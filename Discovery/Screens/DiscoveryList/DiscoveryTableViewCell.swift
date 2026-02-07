import UIKit

class DiscoveryTableViewCell: UITableViewCell {
    
    @IBOutlet weak var deviceNameLabel: UILabel!
    @IBOutlet weak var ipAddressLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var statusIndicator: UIView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        statusIndicator.layer.cornerRadius = 6
    }
    
    func configure(name: String, ipAddress: String, status: String) {
        deviceNameLabel.text = name
        ipAddressLabel.text = ipAddress
        statusLabel.text = status
        
        if status == "Reachable" {
            statusIndicator.backgroundColor = .systemGreen
            statusLabel.textColor = .systemGreen
        } else {
            statusIndicator.backgroundColor = .systemRed
            statusLabel.textColor = .systemRed
        }
    }
}
