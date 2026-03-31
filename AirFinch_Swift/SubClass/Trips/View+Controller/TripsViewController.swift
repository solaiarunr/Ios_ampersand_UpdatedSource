
import UIKit
import NVActivityIndicatorView

class TripsViewController: UIViewController {

    @IBOutlet weak var indicatorView: NVActivityIndicatorView!
    @IBOutlet weak var listimage: UIImageView!
    @IBOutlet weak var startButton: UIButton!
    @IBOutlet weak var descLabel: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var noStackView: UIStackView!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var headerLabel: UILabel!
    var viewModel = TripsViewModel()
    var offset = 0
    var limit = 10
    var isFound = true
    var refreshControl = UIRefreshControl()
    var tripsData = [TripsResultModel]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.configUI()
                // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        
    }
    
    func configUI() {
        self.navigationController?.isNavigationBarHidden = true
        self.headerLabel.isHidden = true
        self.headerLabel.config(color: UIColor(named: "primary_text") ?? .white, font: boldLargeFont, align: .left, text: "trips")
        self.tableView.register(UINib(nibName: "TripsTableViewCell", bundle: nil), forCellReuseIdentifier: "TripsTableViewCell")
        self.tableView.register(UINib(nibName: "SavedHeaderTableViewCell", bundle: nil), forHeaderFooterViewReuseIdentifier: "SavedHeaderTableViewCell")
        refreshControl.attributedTitle = NSAttributedString(string: "Pull to refresh")
        refreshControl.addTarget(self, action: #selector(refresh(_:)), for: UIControl.Event.valueChanged)
        tableView.addSubview(refreshControl)
        self.refreshControl.endRefreshing()
        self.indicatorView.startAnimating()
        
        self.noStackView.isHidden = true
        self.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "where_to")
        
        self.descLabel.config(color: UIColor(named: "third_text") ?? .white, font: regularFont, align: .left, text: "trip_desc")
        self.startButton.config(color: UIColor(named: "accent") ?? .white, font: regularFont, align: .center, title: "start_exploring")
        self.startButton.setBorder(color: UIColor(named: "accent") ?? .white)
        self.tableView.estimatedSectionHeaderHeight = 75
        self.tableView.sectionHeaderHeight = UITableView.automaticDimension
        self.tableView.isHidden = true
        self.tripsData.removeAll()
        self.offset = 0
        self.isFound = true
        self.navigationController?.isNavigationBarHidden = true
        self.loadData()

    }
    @objc func refresh(_ sender:AnyObject) {
        self.isFound = true
        self.offset = 0
        self.tripsData.removeAll()
        self.tableView.reloadData()
        self.loadData()
    }
    func loadData() {
        if !self.indicatorView.isAnimating && !self.refreshControl.isRefreshing{
            self.indicatorView.startAnimating()
        }
        self.viewModel.getTripsData(user_id: "\((UserDefaultModule().getCurrentUserID()!))", offset: "\(offset)", limit: "\(limit)", recent: "0", onSuccess: { (success) in
            
            if self.offset == 0 {
                self.tripsData.removeAll()
            }
            if !(self.viewModel.tripsModel?.status ?? false) {
                self.isFound = false
            }
            else {
                if self.viewModel.tripsModel?.result != nil {
                    self.tripsData += self.viewModel.tripsModel!.result
                }
            }
            
            if self.offset == 0 && self.tripsData.count == 0 {
                self.headerLabel.isHidden = false
                self.noStackView.isHidden = false
            }
            else {
                self.headerLabel.isHidden = true
                self.noStackView.isHidden = true
            }
            self.refreshControl.endRefreshing()
            self.indicatorView.stopAnimating()
            self.tableView.isHidden = false
            self.tableView.reloadData()

        }) { (failure) in
            self.indicatorView.stopAnimating()
        }
    }

    @IBAction func startExploreButtonAct(_ sender: UIButton) {
        let delegate = UIApplication.shared.delegate as! AppDelegate
        delegate.settingRootViewControllerFunction()
    }
}
extension TripsViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.tripsData.count
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if self.tripsData.count > 0 {
            return 100
        }
        return 0
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if self.tripsData.count == 0 {
            return nil
        }
        let cell = tableView.dequeueReusableHeaderFooterView(withIdentifier: "SavedHeaderTableViewCell") as! SavedHeaderTableViewCell
        if (self.tripsData.count ) > 0 {
            cell.headerLabel.isHidden = false
            cell.descLabel.isHidden = true
            cell.exploreButton.isHidden = true
        }
        else {
            cell.headerLabel.isHidden = false
            cell.descLabel.isHidden = false
            cell.exploreButton.isHidden = false
        }
        cell.headerLabel.text = (Utility().language().value(forKey: "trips") as? String ?? "trips").capitalized
//        cell.exploreButton.addTarget(self, action: #selector(startExploringButtonAct), for: .touchUpInside)
        return cell
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TripsTableViewCell") as! TripsTableViewCell
        if self.tripsData.count > indexPath.row {
            cell.loadData(self.tripsData[indexPath.row])
        }
        if indexPath.row == (self.tripsData.count - 1) && self.isFound == true && self.tripsData.count >= 10 {
            self.offset = self.tripsData.count
            self.loadData()
        }
        cell.reviewButton.tag = indexPath.row
        cell.reviewButton.addTarget(self, action: #selector(self.reviewButtonAct(_:)), for: .touchUpInside)
        return cell
    }
    @objc func reviewButtonAct(_ sender: UIButton) {
        let pageObj = ReviewViewController()
        pageObj.resModel = self.tripsData[sender.tag]
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let pageObj = ReviewAndPayViewController()
        pageObj.list_id = "\(self.tripsData[indexPath.row].listId ?? 0)"
        pageObj.order_id = "\(self.tripsData[indexPath.row].orderId ?? 0)"
        pageObj.id = "\(self.tripsData[indexPath.row].id ?? 0)"
        pageObj.type = "inquiry"
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
}
extension UIRefreshControl {

    func beginRefreshingManually() {
        if let scrollView = superview as? UITableView {
            beginRefreshing()
            let offsetPoint = CGPoint.init(x: 0, y: -frame.size.height)
            scrollView.setContentOffset(offsetPoint, animated: true)
        }
        sendActions(for: .valueChanged)
    }

}
