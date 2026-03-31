
import UIKit
import NVActivityIndicatorView

class HostListViewController: UIViewController {
    
    //MARK:-Outlets
    @IBOutlet weak var stackView: UIStackView!
    @IBOutlet weak var titleButton: UIButton!
    @IBOutlet weak var addButton: UIButton!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var noResultStackView: UIStackView!
    @IBOutlet weak var startListingButton: UIButton!
    @IBOutlet weak var noResultLabel: UILabel!
    @IBOutlet weak var indicatorView: NVActivityIndicatorView!
    
    @IBOutlet weak var descLbl: UILabel!
    @IBOutlet weak var descLbl1: UILabel!
    //MARK:-Variables
    var viewModel = ListViewModel()
    var limit = 10
    var offset = 0
    var isFound = true
    var ListData = [viewResult]()
    var refreshControl = UIRefreshControl()

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        self.configUI()
        
    }
    override func viewWillDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    func updateNoResultUI() {
        self.stackView.setCustomSpacing(0, after: self.addButton)
        self.noResultStackView.setCustomSpacing(30, after: self.descLbl)
        self.noResultStackView.isHidden = true
        self.noResultLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular16, align: .center, text: "no_res_yet")
        self.startListingButton.config(color: UIColor(named: "accent") ?? .white, font: fontRegular16, align: .center, title: "list_your_space")
        self.descLbl.config(color: UIColor(named: "gray_color") ?? .white, font: fontRegular16, align: .center, text: "no_listed_act_sep")
        self.descLbl1.config(color: UIColor(named: "gray_color") ?? .white, font: fontRegular16, align: .center, text: "no_listed_act_sep1")
        self.startListingButton.setBorder(color: UIColor(named: "accent") ?? .white)
    }
    func configUI() {
        self.parent?.navigationController?.isNavigationBarHidden = true
        self.navigationController?.isNavigationBarHidden = true
        self.tableView.register(UINib(nibName: "HostListTableViewCell", bundle: nil), forCellReuseIdentifier: "HostListTableViewCell")
        self.offset = 0
        self.indicatorView.startAnimating()
        self.loadData()
        self.titleButton.config(color: UIColor(named: "TitleColor") ?? .white, font: boldLargeFont, align: .left, title: "listings")
        refreshControl.attributedTitle = NSAttributedString(string: "Pull to refresh")
        refreshControl.addTarget(self, action: #selector(refresh(_:)), for: UIControl.Event.valueChanged)
        tableView.addSubview(refreshControl)
        self.updateNoResultUI()
    }
    @IBAction func addButtonAct(_ sender: UIButton) {
        let pageNaviObj = AddListFirstPage()
        CreateListModel.resetCurrentUser()
        self.navigationController?.pushViewController(pageNaviObj, animated: true)
    }
    @objc func refresh(_ sender:AnyObject) {
        self.isFound = true
//        self.ListData.removeAll()
        self.offset = 0
        self.tableView.reloadData()
        self.loadData()
    }
    @objc func barButtonAction(_ notification: Notification) {
        print(notification)
        if let isLeft = notification.userInfo?["isLeft"] as? Int {
            print(isLeft)
            if isLeft == 0 {
                self.navigationController?.popViewController(animated: true)
            }
            else {
                let pageObj = ListProgressPage()
                self.navigationController?.pushViewController(pageObj, animated: true)
            }
        }
    }
    func loadData() {
//        if !indicatorView.isAnimating && !self.refreshControl.isRefreshing{
//            DispatchQueue.main.async {
//                self.refreshControl.beginRefreshingManually()
//            }
//        }
        self.viewModel.viewList(user_id: UserDefaultModule().getCurrentUserID()! as String, offset: "\(offset)", limit: "\(limit)", onSuccess: { (success) in
            print(success)
            self.refreshControl.endRefreshing()
            
            if self.viewModel.collectionListModel?.status == false {
                if self.ListData.count == 0 {
                    self.noResultStackView.isHidden = false
                }
                else {
                   self.noResultStackView.isHidden = true
                }
                self.isFound = false
            }
            else {
                if self.offset == 0 {
                    self.ListData.removeAll()
                }
                self.noResultStackView.isHidden = true
                if self.viewModel.collectionListModel?.result != nil {
                    self.ListData += self.viewModel.collectionListModel!.result
                }
                self.tableView.reloadData()
            }
            self.indicatorView.stopAnimating()
        }) { (failure) in
            self.refreshControl.endRefreshing()
            print(failure)
        }
    }

    func CreateList()
    {
        self.viewModel.createList(status: "incomplete", onSuccess: { (success) in
            self.indicatorView.stopAnimating()
            self.tableView.reloadData()
        }) { (failure) in
            self.indicatorView.stopAnimating()
            print(failure)
        }
    }
    
}
extension HostListViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.ListData.count
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 1
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "HostListTableViewCell") as! HostListTableViewCell
        if self.ListData.count > indexPath.row {
            cell.loadData(self.ListData[indexPath.row])
            if indexPath.row == (self.ListData.count - 1) && self.isFound == true && self.ListData.count >= 10{
                    self.offset = self.ListData.count
                    self.loadData()
            }
        }
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if self.ListData.count > indexPath.row {
            if self.ListData[indexPath.row].status.lowercased() == "completed" {
                let pageObj = CompleteListViewController()
                pageObj.result = self.ListData[indexPath.row]
                self.navigationController?.pushViewController(pageObj, animated: true)

            }
            else {
                let pageObj = ListProgressPage()
                pageObj.result = self.ListData[indexPath.row]
                if self.ListData[indexPath.row].instantBook == "" {
                    pageObj.inBookingStatus = false
                }
                else {
                   pageObj.inBookingStatus = true
                }
                self.navigationController?.pushViewController(pageObj, animated: true)
            }
        }
    }
}
