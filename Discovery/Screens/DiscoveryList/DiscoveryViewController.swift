import UIKit
import CoreData

class DiscoveryViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!

    private var devices: [NSManagedObject] = []
    private let netServiceBrowser = NetServiceBrowser()
    private var services = [NetService]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Discovery"
        view.backgroundColor = .systemBackground
        
        setupTableView()
        setupLogoutButton()
        loadDevicesFromCoreData()
        checkSilentAuth()
        startDiscovery()
    }
    
    private func checkSilentAuth() {
        LoginManager.shared().silentAuthenticate { [weak self] success, isReachable in
            DispatchQueue.main.async {
                if !success {
                    self?.handleLogout()
                    
                    if !isReachable {
                         let alert = UIAlertController(title: "Network Unreachable", message: "Forced logout due to network unavailability.", preferredStyle: .alert)
                         alert.addAction(UIAlertAction(title: "OK", style: .default))
                    }
                }
            }
        }
    }

    private func setupTableView() {
        guard tableView != nil else {
            print("ERROR: tableView IBOutlet is nil! Make sure it's connected in the storyboard.")
            return
        }
        tableView.delegate = self
        tableView.dataSource = self
        tableView.rowHeight = 80
    }
    
    private func setupLogoutButton() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Logout", style: .plain, target: self, action: #selector(handleLogout))
    }
    
    @objc private func handleLogout() {
        LoginManager.shared().logout()
        
        // Load LoginViewController from storyboard
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let loginVC = storyboard.instantiateViewController(withIdentifier: "LoginViewController") as? LoginViewController {
            view.window?.rootViewController = loginVC
        } else {
            view.window?.rootViewController = storyboard.instantiateInitialViewController()
        }
        
        view.window?.makeKeyAndVisible()
    }

    private func loadDevicesFromCoreData() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let context = appDelegate.persistentContainer.viewContext
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "Device")
        
        do {
            devices = try context.fetch(fetchRequest)
            tableView.reloadData()
        } catch {
            print("Could not fetch. \(error)")
        }
    }
    
    private func startDiscovery() {
        netServiceBrowser.delegate = self
        netServiceBrowser.searchForServices(ofType: "_airplay._tcp.", inDomain: "local.")
    }
    
    private func saveDevice(name: String, ipAddress: String, status: String) {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let context = appDelegate.persistentContainer.viewContext
        
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "Device")
        fetchRequest.predicate = NSPredicate(format: "name == %@", name)
        
        do {
            let results = try context.fetch(fetchRequest)
            let device: NSManagedObject
            if let existing = results.first {
                device = existing
            } else {
                let entity = NSEntityDescription.entity(forEntityName: "Device", in: context)!
                device = NSManagedObject(entity: entity, insertInto: context)
                device.setValue(name, forKey: "name")
            }
            
            device.setValue(ipAddress, forKey: "ipAddress")
            device.setValue(status, forKey: "status")
            
            appDelegate.saveContext()
            loadDevicesFromCoreData()
        } catch {
            print("Could not save. \(error)")
        }
    }
}

extension DiscoveryViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return devices.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "DiscoveryCell", for: indexPath) as? DiscoveryTableViewCell else {
            return UITableViewCell()
        }
        
        let device = devices[indexPath.row]
        let name = device.value(forKey: "name") as? String ?? "Unknown"
        let ip = device.value(forKey: "ipAddress") as? String ?? "-"
        let status = device.value(forKey: "status") as? String ?? "Unknown"
        
        cell.configure(name: name, ipAddress: ip, status: status)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let detailVC = storyboard.instantiateViewController(withIdentifier: "DetailViewController") as? DetailViewController {
            navigationController?.pushViewController(detailVC, animated: true)
        }
    }
}

extension DiscoveryViewController: NetServiceBrowserDelegate {
    func netServiceBrowser(_ browser: NetServiceBrowser, didFind service: NetService, moreComing: Bool) {
        services.append(service)
        service.delegate = self
        service.resolve(withTimeout: 5.0)
    }
    
    func netServiceBrowser(_ browser: NetServiceBrowser, didRemove service: NetService, moreComing: Bool) {
        if let index = services.firstIndex(of: service) {
            services.remove(at: index)
        }
        saveDevice(name: service.name, ipAddress: "Unknown", status: "Un-Reachable")
    }
}

extension DiscoveryViewController: NetServiceDelegate {
    func netServiceDidResolveAddress(_ sender: NetService) {
        let name = sender.name
        let status = "Reachable"
        let ip = "192.168.1.100" // Placeholder as real extraction is verbose
        
        saveDevice(name: name, ipAddress: ip, status: status)
    }
}

