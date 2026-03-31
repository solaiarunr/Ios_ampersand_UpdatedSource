

import UIKit

class CompleteListViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    
    var viewModel = SettingViewModel()
    var result: viewResult?

    var titleArray = ["Photos","edit_title","edit_summary","edit_price","edit_address"]
    var nextTitleArray = ["Photos","title","summary","price","address"]

    var moreArray = ["category_list","amenities", "cancellation", "booking", "calender"]
    var nextMoreArray = ["category_list","amenities", "cancellation", "booking", "calender"]

    var adminData = NSDictionary()
    var appDelegate = UIApplication.shared.delegate as! AppDelegate
    var imageCheck :Bool!
    var editListViewModel = ListViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()
        self.getAdminApi()
        // Do any additional setup after loading the view.
    }
    func configUI() {
        self.navigationController?.isNavigationBarHidden = false
        self.navigationController?.customRightBarButtonView(title: "", fColor: "TitleColor", fontName: fontRegular16, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)
        self.navigationController?.customRightBarButtonView(title: (Utility().language().value(forKey: "preview") as? String ?? "preview"), fColor: "TitleColor", fontName: fontRegular16, imageName: "", isLeft: false, vc: self, transparantView: false)
        self.navigationController?.customNavigationBarView(title: "", fColor: "TitleColor", fontName: regular22, vc: self)
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        self.tableView.register(UINib(nibName: "ListYourProgressImageTableViewCell", bundle: nil), forCellReuseIdentifier: "ListYourProgressImageTableViewCell")
        self.tableView.register(UINib(nibName: "ListDetailsTableViewCell", bundle: nil), forCellReuseIdentifier: "ListDetailsTableViewCell")
        self.tableView.register(UINib(nibName: "RoomTableViewCell", bundle: nil), forCellReuseIdentifier: "RoomTableViewCell")

        self.tableView.estimatedRowHeight = 50
        self.tableView.rowHeight = UITableView.automaticDimension
        
        // load Counts
        if let res = self.result {
//            CreateListModel.shared.accomodates = "\(res.accommodates ?? 0)"
//            CreateListModel.shared.bedrooms = "\(res.bedrooms ?? 0)"
//            CreateListModel.shared.bathrooms = "\(res.bathrooms ?? 0)"
//            CreateListModel.shared.beds = "\(res.beds ?? 0)"

        }
    }
    @objc func barButtonAction(_ notification: Notification) {
        print(notification)
        if let isLeft = notification.userInfo?["isLeft"] as? Int {
            print(isLeft)
            if isLeft == 0 {
                self.navigationController?.popViewController(animated: true)
            }
            else {
               let pageObj = DetailListViewController()
                pageObj.listID = self.result?.listId ?? ""
                self.navigationController?.pushViewController(pageObj, animated: true)
            }
        }
    }
    override func viewWillAppear(_ animated: Bool)
    {
        configUI()
    }
    override func viewWillDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
extension CompleteListViewController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return self.titleArray.count
        }
        else {
            return self.moreArray.count
        }
        
    }
    func tableView(_ tableView: UITableView,
                   heightForRowAt indexPath: IndexPath) -> CGFloat
    {
        if(indexPath.row==0 && indexPath.section == 0)
        {
            return UITableView.automaticDimension
        }
        else
        {
            if indexPath.section == 0 {
                return UITableView.automaticDimension
            }
            else {
                return 70
            }
            
        }
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 && indexPath.row == 0{
            let cell = self.tableView.dequeueReusableCell(withIdentifier: "ListYourProgressImageTableViewCell") as! ListYourProgressImageTableViewCell
            if let photo = self.result?.photos {
                cell.loadImage(photo)
            }
            cell.checkBoxImageView.isHidden = true
            
            return cell
        }
//        else if indexPath.section == 1 {
//            let cell = tableView.dequeueReusableCell(withIdentifier: "RoomTableViewCell") as! RoomTableViewCell
//            cell.increaseButton.addTarget(self, action: #selector(self.addButtonAct(_:)), for: .touchUpInside)
//            cell.decreaseButton.addTarget(self, action: #selector(self.minusButtonAct(_:)), for: .touchUpInside)
//            if indexPath.row == 0 {
////                cell.loadData(titleText: listArr[indexPath.row], count: CreateListModel.shared.accomodates, section: 0)
//            }
//            else if indexPath.row == 1 {
////                cell.loadData(titleText: listArr[indexPath.row], count: CreateListModel.shared.bedrooms, section: 0)
//            }
//            else if indexPath.row == 2 {
////                cell.loadData(titleText: listArr[indexPath.row], count: CreateListModel.shared.beds, section: 0)
//            }
//            else {
////                cell.loadData(titleText: listArr[indexPath.row], count: CreateListModel.shared.bathrooms, section: 0)
//            }
//
//            return cell
//        }
        else {
            let cell = self.tableView.dequeueReusableCell(withIdentifier: "ListDetailsTableViewCell") as! ListDetailsTableViewCell
            cell.descLabel.isHidden = false
            cell.descLabel.numberOfLines = 2
            cell.checkBoxButton.tintColor = UIColor(named: "accent") ?? .white
            cell.checkBoxButton.setImage(#imageLiteral(resourceName: "right_next"), for: .normal)
            if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
                cell.checkBoxButton.transform = CGAffineTransform(rotationAngle: CGFloat.pi)
                
            }
            cell.dividerView.isHidden = false
            if indexPath.section == 1 {
                cell.descLabel.isHidden = true
                cell.loadData(title: self.moreArray[indexPath.row], desc: "")
                cell.descLabel.numberOfLines = 2
            }
            else {
                if let res = self.result {
                    if indexPath.row == 1 {
                            cell.loadData(title: self.titleArray[indexPath.row], desc: res.listName)
                    }
                    else if indexPath.row == 2 {
                            cell.loadData(title: self.titleArray[indexPath.row], desc: res.descriptionField)
                    }
//                    else if indexPath.row == 3 {
//                            cell.loadData(title: self.titleArray[indexPath.row], desc: res.durationType)
//                    }
                    else if indexPath.row == 3 {
                        var price = res.currencySymbol + res.price
                        if res.price == "" {
                            price = res.currencySymbol + res.hourPrice
                        }
                        
                            cell.loadData(title: self.titleArray[indexPath.row], desc: price)
                    }
                    else {
                        cell.loadData(title: self.titleArray[indexPath.row], desc: res.country.address)
                    }
                }
                
            }
            return cell
        }
    }
    @objc func addButtonAct(_ sender: UIButton) {
        let tag = sender.tag
        let title = sender.titleLabel?.text ?? ""
        var param: Parameters = ["user_id": UserDefaultModule().getCurrentUserID()! as String, "list_id":self.result?.listId ?? ""]
        var isEnd = false
        var count = 0

        if title == "guests" || title == "guest" {
            if (tag < (self.viewModel.adminListData?.result.accommodates ?? 0))
                {
//                    CreateListModel.shared.accomodates = "\(tag + 1)"
//                    param["accomodates"] = CreateListModel.shared.accomodates
                }
                else {
                    isEnd = true
                    count = self.viewModel.adminListData?.result.accommodates ?? 0
                }
        }
        else if title == "beds" {
            if (tag < (self.viewModel.adminListData?.result.beds ?? 0)) {
//                CreateListModel.shared.beds = "\(tag + 1)"
//                param["beds"] = CreateListModel.shared.beds
            }
            else {
                isEnd = true
                count = self.viewModel.adminListData?.result.beds ?? 0
            }
        }
        else if title == "bedrooms" {
            if (tag < (self.viewModel.adminListData?.result.beds ?? 0)) {
//                CreateListModel.shared.bedrooms = "\(tag + 1)"
//                param["bedrooms"] = CreateListModel.shared.bedrooms
            }
            else {
                isEnd = true
                count = self.viewModel.adminListData?.result.bedrooms ?? 0
            }
        }
        else if title == "bathrooms" {
            if (tag < (self.viewModel.adminListData?.result.beds ?? 0)) {
//                CreateListModel.shared.bathrooms = "\(tag + 1)"
//                param["bathrooms"] = CreateListModel.shared.bathrooms
            }
            else {
                isEnd = true
                count = self.viewModel.adminListData?.result.bathrooms ?? 0
            }
        }
        if isEnd {
            self.view.makeToast("\((Utility().language().value(forKey: "you_can_only_add_upto") as? String ?? "you_can_only_add_upto")) \(count) \((Utility().language().value(forKey: title) as? String ?? title))")
        }
        else {
            self.updateData(param)
            self.tableView.reloadData()
        }
    }
    func updateData(_ param: Parameters) {
        self.editListViewModel.createListData(param: param, onSuccess: { (success) in
            print(success)
        }) { (failure) in
            print(failure)
        }
    }
    @objc func minusButtonAct(_ sender: UIButton) {
        let tag = sender.tag
        let title = sender.titleLabel?.text ?? ""
        var param: Parameters = ["user_id": UserDefaultModule().getCurrentUserID()! as String, "list_id":self.result?.listId ?? ""]
        param["weekend_fee"] = self.result?.weekendFee ?? ""
        param["cleaning_fee"] = self.result?.cleaningFee ?? ""
        param["service_fee"] = self.result?.serviceFee ?? ""
        param["video_url"] = self.result?.videoUrl ?? ""
        
        //Minimum Rental Price
        param["minimum_rental"] = self.result?.minimum_rental ?? ""

        if tag > 1 {
            if title == "guests" || title == "guest" {
//                CreateListModel.shared.accomodates = "\(tag - 1)"
//                param["accomodates"] = CreateListModel.shared.accomodates
            }
            else if title == "beds" {
//                CreateListModel.shared.beds = "\(tag - 1)"
//                param["beds"] = CreateListModel.shared.beds
            }
            else if title == "bedrooms" {
//                CreateListModel.shared.bedrooms = "\(tag - 1)"
//                param["bedrooms"] = CreateListModel.shared.bedrooms
            }
            else if title == "bathrooms" {
//                CreateListModel.shared.bathrooms = "\(tag - 1)"
//                param["bathrooms"] = CreateListModel.shared.bathrooms
            }
            self.updateData(param)
            self.tableView.reloadData()
        }
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 {
            return 1
        }
        return 50
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if section == 0 {
            return nil
        }
        let headerView = UIView.init(frame: CGRect.init(x: 0, y: 0, width: tableView.frame.width, height: 50))
        headerView.backgroundColor = .clear
        let btn = UIButton()
        btn.frame = CGRect.init(x: 15, y: 0, width: tableView.frame.width - 30, height: 50)
        btn.titleLabel?.font = semiBold22
        btn.isUserInteractionEnabled = false
        btn.contentHorizontalAlignment = .left
        btn.contentVerticalAlignment = .center
        btn.titleLabel?.textAlignment = .left
        btn.setTitleColor(UIColor(named: "TitleColor"), for: .normal)
        var titleStr = (Utility().language().value(forKey: "more_details") as? String ?? "")
        btn.setTitle(titleStr, for: .normal)
        headerView.addSubview(btn)
        return headerView
    }
    @objc func getAdminApi() {
        self.viewModel.adminlistingproperties(onSuccess: { (success) in
            self.tableView.reloadData()
        }, onFailure: { (failure) in
        })
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0 && indexPath.row == 0 {
            let pageObj = AddListImageViewController()
            pageObj.delegate = self
            if let photo = self.result?.photos {
                if photo.count > 0 {
                    pageObj.photosURLArr = photo.map({$0.imageOrg})
                }
            }
            pageObj.result = self.result
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
        else if indexPath.section == 1 || indexPath.section == 0 {
            let pageObj = AddListDetailsViewController()
            pageObj.delegate = self
            pageObj.viewModel = self.viewModel
            if indexPath.section == 0 {
                pageObj.isViewtype = self.nextTitleArray[indexPath.row]
            }
            else {
                 pageObj.isViewtype = self.nextMoreArray[indexPath.row]
            }
            pageObj.result = self.result
            self.navigationController?.pushViewController(pageObj, animated: true)

        }
    }
}
extension CompleteListViewController: ListImageDelegate, AddListDelegate {
    func updateResult(_ result: viewResult?) {
        self.result = result
        self.tableView.reloadData()
    }
}
