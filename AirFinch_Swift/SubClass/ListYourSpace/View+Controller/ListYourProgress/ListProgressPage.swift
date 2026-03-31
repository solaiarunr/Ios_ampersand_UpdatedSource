

import UIKit

class ListProgressPage: UIViewController,UITableViewDelegate,UITableViewDataSource  {
    
    @IBOutlet weak var tableView: UITableView!
    
    var viewModel = SettingViewModel()
    var result: viewResult?
    var titleArray = ["Photos","title","summary","price","address"]
    var moreArray = ["amenities", "cancellation", "booking", "calender"]
    var moreArrayDes = ["", "", "Review each request or use the Instant Booking", "Select availability of the item"]
    var subTitleArray = ["","give_your_listing","summarise_highlights","try_our_suggested","only_confirmed_guest",""]
    var adminData = NSDictionary()
    var appDelegate = UIApplication.shared.delegate as! AppDelegate
    var imageCheck :Bool!
    var editListViewModel = ListViewModel()
    var inBookingStatus = false
    var Model = viewDetailsViewModel()
    var listid = ""
    
    override func viewDidLoad()
    {
        super.viewDidLoad()
        
    }
    func configUI() {
        self.navigationController?.isNavigationBarHidden = false
        self.navigationController?.customRightBarButtonView(title: "", fColor: "TitleColor", fontName: fontRegular16, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)
        self.navigationController?.customRightBarButtonView(title: (Utility().language().value(forKey: "preview") as? String ?? "preview"), fColor: "TitleColor", fontName: fontRegular16, imageName: "", isLeft: false, vc: self, transparantView: false)
        self.navigationController?.customNavigationBarView(title: "", fColor: "TitleColor", fontName: regular22, vc: self)
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        self.tableView.register(UINib(nibName: "ListYourProgressImageTableViewCell", bundle: nil), forCellReuseIdentifier: "ListYourProgressImageTableViewCell")
        self.tableView.register(UINib(nibName: "ListDetailsTableViewCell", bundle: nil), forCellReuseIdentifier: "ListDetailsTableViewCell")
        self.tableView.estimatedRowHeight = 50
        self.tableView.rowHeight = UITableView.automaticDimension
        self.getAdminApi()
        
    }
    func loadListData() {
    
        var param: Parameters = ["user_id": UserDefaultModule().getCurrentUserID()! as String, "list_id":self.result?.listId ?? ""]
        param["weekend_fee"] = self.result?.weekendFee ?? ""
        param["cleaning_fee"] = self.result?.cleaningFee ?? ""
        param["service_fee"] = self.result?.serviceFee ?? ""
        param["video_url"] = self.result?.videoUrl
        
        //Minimum Rental Price
        param["minimum_rental"] = self.result?.minimum_rental ?? ""

        self.editListViewModel.createListData(param: param, onSuccess: { (success) in
            self.result = self.editListViewModel.viewModel?.result
            print(success)
            self.tableView.reloadData()
            
        }) { (failure) in
            print(failure)
        }
    }
    @objc func barButtonAction(_ notification: Notification) {
        print(notification)
        if let isLeft = notification.userInfo?["isLeft"] as? Int {
            print(isLeft)
            if isLeft == 0 {
                backToView()
            }
            else {
               let pageObj = DetailListViewController()
                pageObj.listID = self.result?.listId ?? ""
                self.navigationController?.pushViewController(pageObj, animated: true)
            }
        }
    }
    
    func loadData(){
        self.editListViewModel.createList(status: "incomplete", onSuccess: { (success) in
            Utility().stopAnimation(viewController: self)
            self.tableView.reloadData()
        }) { (failure) in
            Utility().stopAnimation(viewController: self)
            print(failure)
        }

    }
    
    func backToView() {
        if !self.submitAct() {
            let appDelegate = UIApplication.shared.delegate as! AppDelegate
            appDelegate.settingHostTabBar()
            appDelegate.hostTabbarSettings(2)
        }
    }
    @IBAction func noResultButtonAct(_ sender: UIButton) {
    }
    override func viewWillAppear(_ animated: Bool)
    {
        configUI()
        
        print("listID\(self.result?.listId ?? "")")
        self.loadListData()
       // self.loadData()
    }
    override func viewWillDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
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
               
                
            }else if indexPath.section == 1 {
                if indexPath.row == 0 || indexPath.row == 1{
                    return 50
                }else{
                    return UITableView.automaticDimension
                }
            }
            else {
                return 50
            }
        }
    }
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 {
            return 1
        }
        else {
            return 50
        }
    }
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        if section == 0 {
            return 1
        }
        else {
            return 105
        }
    }
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        if section == 0 {
            return nil
        }
        let headerView = UIView.init(frame: CGRect.init(x: 0, y: 0, width: tableView.frame.width, height: 105))
        headerView.backgroundColor = .clear
        let btn = UIButton()
        btn.frame = CGRect.init(x: (self.view.frame.width - 115), y: 30, width: 100, height: 45)
        btn.titleLabel?.font = regularFont
        btn.isUserInteractionEnabled = true
        btn.contentHorizontalAlignment = .center
        btn.titleLabel?.textAlignment = .center
        btn.cornerMiniumRadius()
        btn.addTarget(self, action: #selector(self.submitButtonAct(_:)), for: .touchUpInside)
        btn.backgroundColor = UIColor(named: "accent")
        btn.setTitleColor(UIColor(named: "White"), for: .normal)
        let titleStr = (Utility().language().value(forKey: "submit") as? String ?? "")
        btn.setTitle(titleStr, for: .normal)
        headerView.addSubview(btn)
        return headerView
    }
    func submitAct() -> Bool {
        if updateCheckStatus(IndexPath(row: 4, section: 0)) && updateCheckStatus(IndexPath(row: 1, section: 0)) && updateCheckStatus(IndexPath(row: 2, section: 0)) && updateCheckStatus(IndexPath(row: 3, section: 0)) && updateCheckStatus(IndexPath(row: 0, section: 1)) && updateCheckStatus(IndexPath(row: 1, section: 1)) && updateCheckStatus(IndexPath(row: 2, section: 1)) && updateCheckStatus(IndexPath(row: 3, section: 1)) && ((self.result?.photos.count ?? 0) > 0) {
            var param: Parameters = ["user_id": UserDefaultModule().getCurrentUserID()! as String, "list_id":self.result?.listId ?? "", "status":"completed"]

            self.editListViewModel.createListData(param: param, onSuccess: { (success) in
                print(success)
                let alert = UIAlertController(title: (Utility().language().value(forKey: "Success") as? String ?? "Success") , message: (Utility().language().value(forKey: "listing_completed") as? String ?? "listing_completed"), preferredStyle: .alert)
                let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
                    let pageObj = DetailListViewController()
                    pageObj.isPreview = true
                    pageObj.listID = self.editListViewModel.viewModel?.result.listId ?? "0"
                    self.navigationController?.pushViewController(pageObj, animated: true)
                }
                alert.addAction(action)
                self.present(alert, animated: true, completion: nil)
            }) { (failure) in
                print(failure)
            }
            return true
        }
        else {
            return false
        }
        
    }
    @objc func submitButtonAct(_ sender: UIButton) {
        if !submitAct() {
            self.view.makeToast("\(Utility().language().value(forKey: "fill_fields") as? String ?? "fill_fields")")
        }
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
        btn.contentHorizontalAlignment = .center
        btn.titleLabel?.textAlignment = .center
        btn.setTitleColor(UIColor(named: "TitleColor"), for: .normal)
        let titleStr = (Utility().language().value(forKey: "more_details") as? String ?? "")
        btn.setTitle(titleStr, for: .normal)
        headerView.addSubview(btn)
        return headerView
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 && indexPath.row == 0{
            let cell = self.tableView.dequeueReusableCell(withIdentifier: "ListYourProgressImageTableViewCell") as! ListYourProgressImageTableViewCell
            if let photo = self.result?.photos {
                cell.loadImage(photo)
            }
            else{
                
            }
            return cell
        }
        else {
            let cell = self.tableView.dequeueReusableCell(withIdentifier: "ListDetailsTableViewCell") as! ListDetailsTableViewCell
            cell.descLabel.isHidden = false
            cell.checkBoxButton.setImage(#imageLiteral(resourceName: "blank_checkbox"), for: .normal)
            if indexPath.section == 1 {
                cell.descLabel.isHidden = false
                cell.dividerView.isHidden = true
                //cell.priceTextField.isHidden = true
            cell.loadData(title: self.moreArray[indexPath.row], desc: (Utility().language().value(forKey: self.moreArrayDes[indexPath.row]) as? String ?? ""))
            }
            else {
                cell.dividerView.isHidden = false
                cell.loadData(title: self.titleArray[indexPath.row], desc: (Utility().language().value(forKey: self.subTitleArray[indexPath.row]) as? String ?? ""))
            }
            if updateCheckStatus(indexPath) {
                cell.checkBoxButton.setImage(#imageLiteral(resourceName: "primary_checkbox"), for: .normal)
                cell.checkBoxButton.tintColor = UIColor(named: "primary_dark") ?? .white
            }
            else {
                cell.checkBoxButton.tintColor = UIColor(named: "primary_text") ?? .white

            }
            return cell
        }
    }
    func updateCheckStatus(_ index: IndexPath) -> Bool{
        if let res = self.result {
            if index.section == 1 {
                if index.row == 0 {
                    if res.safetyChecklist.count > 0 {
                        return true
                    }
                }
                else if index.row == 1 && res.cancellationPolicy != "" {
                    return true
                }
                else if index.row == 2 && res.instantBook != nil && res.instantBook != "" && self.inBookingStatus{
                    return true
                }
                else if index.row == 3 && res.availability != "" {
                    return true
                }
            }
            else {
                if index.row == 1 && res.listName != ""{
                    return true
                }
                else if index.row == 2 && res.descriptionField != ""
                {
                    return true
                }
                else if index.row == 3 && (res.price != "" || res.hourPrice != "") {
                    return true
                }
                else if index.row == 4 && (res.country.state != "" && res.country.streetAddress != "" && res.country.aptAddress != "") {
                    return true
                }
            }
        }
        return false
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        if indexPath.section == 0 && indexPath.row == 0 {
            let pageObj = AddListImageViewController()
//            pageObj.listVC = self
            pageObj.delegate = self
            if let photo = self.result?.photos {
                if photo.count > 0 {
                    pageObj.photosURLArr = photo.map({$0.imageOrg})
                }
            }
            pageObj.result = self.result
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
        else{
            let pageObj = AddListDetailsViewController()
            pageObj.listVC = self
            pageObj.delegate = self
            pageObj.viewModel = self.viewModel
            if indexPath.section == 0 {
                pageObj.isViewtype = self.titleArray[indexPath.row]
            }
            else {
                 pageObj.isViewtype = self.moreArray[indexPath.row]
            }
            pageObj.result = self.result
            self.navigationController?.pushViewController(pageObj, animated: true)

        }
    }
    
    @objc func getAdminApi() {
        self.viewModel.adminlistingproperties(onSuccess: { (success) in
            
            self.tableView.reloadData()
            print("LISTTTT ===> \(self.listid)")
        }, onFailure: { (failure) in
        })
    }
}
extension ListProgressPage: ListImageDelegate, AddListDelegate {
    func updateResult(_ result: viewResult?) {
        self.result = result
        print("listId\(self.result?.listId)")
    }
}

