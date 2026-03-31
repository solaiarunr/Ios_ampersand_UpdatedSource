
import UIKit

class AddListFirstPage: UIViewController,UITableViewDelegate,UITableViewDataSource
{

    @IBOutlet weak var tableView: UITableView!
    var viewModel = SettingViewModel()
    var selectedRoomType = ""
    override func viewDidLoad()
    {
        super.viewDidLoad()
        self.view.addSubview(indicatorView)
        
        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        self.configUI()
    }
    override func viewWillDisappear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = true
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)

    }
    func configUI() {
        self.navigationController?.isNavigationBarHidden = false
        self.navigationController?.NavigationBarWithBackButtonAndTitle(title: Utility().language().value(forKey: "list_your_space") as? String ?? "", fColor: "TitleColor", fontName: fontRegular18, imageName: "close", isLeft: true, vc: self, transparantView: false)
       
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        self.tableView.register(UINib(nibName: "AddListTableViewCell", bundle: nil), forCellReuseIdentifier: "AddListTableViewCell")
        self.tableView.register(UINib(nibName: "AddListTopTableViewCell", bundle: nil), forCellReuseIdentifier: "AddListTopTableViewCell")
        self.tableView.register(UINib(nibName: "ListHeaderTableViewCell", bundle: nil), forHeaderFooterViewReuseIdentifier: "ListHeaderTableViewCell")
        self.loadData()
    }
    @objc func barButtonAction(_ notification: Notification) {
        print(notification)
        if let isLeft = notification.userInfo?["isLeft"] as? Int {
            print(isLeft)
            if isLeft == 0 {
                self.navigationController?.popViewController(animated: true)
            }
        }
    }
    func loadData() {
        self.tableView.isHidden = true
        Utility().startAnimation(viewController: self)
        self.viewModel.adminlistingproperties(onSuccess: { (success) in
            Utility().stopAnimation(viewController: self)
            self.tableView.isHidden = false
            self.tableView.reloadData()
        }) { (failiure) in
            
        }
    }
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int
    {
        return (self.viewModel.adminListData?.result.categoryType.count ?? 0) + 1
    }
    func tableView(_ tableView: UITableView,
                   heightForRowAt indexPath: IndexPath) -> CGFloat
    {
        return UITableView.automaticDimension
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 1 {
            return 45
        }
        else {
            return 0
        }
    }
   
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        
        if indexPath.row == 0 && indexPath.section == 0 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "AddListTopTableViewCell") as! AddListTopTableViewCell
           let text =  Utility().language().value(forKey: "whattypeofspace") as? String ?? ""
           cell.loadData(title: text, image: #imageLiteral(resourceName: "no_listing"))
            return cell
        }
        else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "AddListTableViewCell") as! AddListTableViewCell
                if let roomType = self.viewModel.adminListData?.result.categoryType[indexPath.row - 1] {
                    cell.loadRoomTypeData(roomModel: roomType)
                }
                if (self.viewModel.adminListData?.result.categoryType.count ?? 0) + 2 == (indexPath.row + 1) {
                    cell.deviderView.isHidden = true
                }
           
            return cell
        }
    }
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        if (self.viewModel.adminListData?.result.categoryType.count ?? 0) + 2 == (indexPath.row + 1) {
            cell.separatorInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: tableView.bounds.width)
        }
        if indexPath.row == 0 {
            // Hide separator for the first and last rows
            cell.separatorInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: tableView.bounds.width)
        } else {
            // Restore default separator
            cell.separatorInset = UIEdgeInsets(top: 0, left: 15, bottom: 0, right: 15)
        }
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        if indexPath.row > 0 && indexPath.section == 0
        {
                self.selectedRoomType = self.viewModel.adminListData?.result.categoryType[indexPath.row - 1].name ?? ""
                CreateListModel.shared.category_id = "\(self.viewModel.adminListData?.result.categoryType[indexPath.row - 1].id ?? 0)"
                DispatchQueue.main.async {
                    let pageObj = LocationViewController()
                    pageObj.titleTxt = self.selectedRoomType
                    pageObj.viewModel = self.viewModel
                    self.navigationController?.pushViewController(pageObj, animated: true)
                }
            
        }
        
    }
    

    
}
