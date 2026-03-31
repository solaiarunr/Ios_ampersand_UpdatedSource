import UIKit

class RoomsAndBedViewController: UIViewController {

    @IBOutlet weak var nextButton: UIButton!
    @IBOutlet weak var tableView: UITableView!
    
    var viewModel: SettingViewModel?
    var createListViewModel = ListViewModel()
    var placeString = ""
    let listArr = ["guests","bedrooms","beds","bathrooms"]
    let Options = ["choose_booking_basis","hourly_basis","nightly_basis"]
    var selectedOption = "choose_booking_basis"
    let child = SpinnerViewController()
    var profileDataDict = NSMutableDictionary ()
    
    override func viewDidLoad() {
        super.viewDidLoad()
                // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        self.getUserProfileData()
        self.configUI()
        self.removeSpinnerView(self.child)
    }
    override func viewWillDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    func configUI() {
        self.navigationController?.isNavigationBarHidden = false
        self.navigationController?.NavigationBarWithBackButtonAndTitle(title: (Utility().language().value(forKey: "rooms_beds") as? String ?? "rooms_beds"), fColor: "TitleColor", fontName: fontRegular18, imageName: "close", isLeft: true, vc: self, transparantView: true)

        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        self.tableView.register(UINib(nibName: "RoomTableViewCell", bundle: nil), forCellReuseIdentifier: "RoomTableViewCell")
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
            nextButton.transform = CGAffineTransform(rotationAngle: CGFloat.pi)
        }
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
    
    @objc func getUserProfileData(){
        // Prepare params
        let requestDict = NSMutableDictionary.init()
        requestDict.setValue(UserDefaultModule().getCurrentUserID(), forKey: "user_id")
        let getsearchData = CallParsingFunction()
        
        getsearchData.getUserProfileDetails(user_id: UserDefaultModule().getCurrentUserID()! as String, host_id: "", onSuccess:
        {
            response in
            print(response)
            self.profileDataDict.removeAllObjects()
            self.profileDataDict.addEntries(from: response.object(forKey: "result") as! [AnyHashable : Any])
            
            print("self.profileDataDict:\(self.profileDataDict)")
            UserDefaultModule.shared.setLoginData(self.profileDataDict)
            
            if self.profileDataDict.object(forKey: "email_verified") as? String ?? "" == "false" {
                UserDefaultModule.shared.setEmailVerifyStatus(isVerified: false)
            }
            else {
                UserDefaultModule.shared.setEmailVerifyStatus(isVerified: true)
            }
        
           if (self.profileDataDict.object(forKey: "account_number") as? String ?? "" == "") || (self.profileDataDict.object(forKey: "account_holder_name") as? String ?? "" == "") || (self.profileDataDict.object(forKey: "bank_code") as? String ?? "" == ""){
               UserDefaultModule.shared.setAccountVerifyStatus(isVerified: false)
           }else {
               UserDefaultModule.shared.setAccountVerifyStatus(isVerified: true)
           }
        
            if (self.profileDataDict.object(forKey: "phone_verified") as? String ?? "" == "false") {
               UserDefaultModule.shared.setphoneVerifyStatus(isVerified: false)
            }else {
               UserDefaultModule.shared.setphoneVerifyStatus(isVerified: true)
            }
        
            if (self.profileDataDict.object(forKey: "profile_verified") as? String ?? "" == "true") {
                if self.profileDataDict.object(forKey: "user_id") as? String ?? "" == UserDefaultModule().getCurrentUserID() as? String ?? ""{
                    UserDefaultModule.shared.setprofileVerifyStatus(isVerified: true)
                }
            }else {
                UserDefaultModule.shared.setprofileVerifyStatus(isVerified: false)
            }
        
            if let adress_status = self.profileDataDict.object(forKey: "shipping_address") as? NSDictionary {
                if adress_status.value(forKey: "address_two") as? String ?? "" == "" {
                    UserDefaultModule.shared.setaddressVerifyStatus(isVerified: false)
                }else {
                    UserDefaultModule.shared.setaddressVerifyStatus(isVerified: true)
                }
            }else {
                UserDefaultModule.shared.setaddressVerifyStatus(isVerified: false)
            }
            
        }, onFailure: {errorResponse in
            //            Utility().stopAnimation(viewController: self)
            print(errorResponse ?? "Error")
        })
    }
    
    @IBAction func nextbuttonAct(_ sender: UIButton) {
        self.createSpinnerView(child)
        if CreateListModel.shared.duration_type != "" {
            self.nextButton.isUserInteractionEnabled = false
            self.createListViewModel.createList(status: "incomplete", onSuccess: { (success) in
                
                if self.createListViewModel.viewModel?.status == true {
                    self.removeSpinnerView(self.child)
                    let pageObj = ListProgressPage()
                    if let vm = self.viewModel {
                        pageObj.viewModel = vm
                    }
                    pageObj.result = self.createListViewModel.viewModel?.result
                    pageObj.result?.instantBook = ""
                    self.navigationController?.pushViewController(pageObj, animated: true)
                }else {
                    
                    print("UserDefaultModule.shared.getEmailVerifyStatus():\(UserDefaultModule.shared.getEmailVerifyStatus())")
                    print("UserDefaultModule.shared.getaddressVerifyStatus():\(UserDefaultModule.shared.getaddressVerifyStatus())")
                    print("UserDefaultModule.shared.getphoneVerifyStatus():\(UserDefaultModule.shared.getphoneVerifyStatus())")
                    print("UserDefaultModule.shared.getprofileVerifyStatus():\(UserDefaultModule.shared.getprofileVerifyStatus())")
                    print("UserDefaultModule.shared.getAccountVerifyStatus():\(UserDefaultModule.shared.getAccountVerifyStatus())")
                    
                    
                    let alert = UIAlertController(title: "Create Listing", message: self.createListViewModel.viewModel?.message, preferredStyle: .alert)
                    let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
                        /*
                        if !UserDefaultModule.shared.getEmailVerifyStatus() {
                            if self.createListViewModel.viewModel?.accountStatus == "0"{
                                let pageObj = editProfilePage()
                                pageObj.profileDict = self.profileDataDict
                               // pageObj.isFromList = true
                                self.navigationController?.pushViewController(pageObj, animated: true)
                            }else {
                                let pageObj = editProfilePage()
                                pageObj.profileDict = self.profileDataDict
                               // pageObj.isFromList = true
                                self.navigationController?.pushViewController(pageObj, animated: true)
                            }
                        }else{
                            let pageObj = PayoutPage()
                            pageObj.profileDict = self.profileDataDict
                           // pageObj.isFromList = true
                            self.navigationController?.pushViewController(pageObj, animated: true)
                        }
                        */
                        // Payout is Seperate page
                        /*
                        if self.createListViewModel.viewModel?.accountStatus == "2"{
                            if UserDefaultModule.shared.getEmailVerifyStatus() == false || UserDefaultModule.shared.getaddressVerifyStatus() == false || UserDefaultModule.shared.getphoneVerifyStatus() == false || UserDefaultModule.shared.getprofileVerifyStatus() == false {
                                let pageObj = editProfilePage()
                                pageObj.profileDict = self.profileDataDict
                                self.navigationController?.pushViewController(pageObj, animated: true)
                            }else{
                                if UserDefaultModule.shared.getAccountVerifyStatus() == false {
                                    let pageObj = PayoutPage()
                                    pageObj.profileDict = self.profileDataDict
                                    self.navigationController?.pushViewController(pageObj, animated: true)
                                }
                            }
                        }else{
       
                        }
                         */
                        
                        //Bank Details in Edit Profile Page
                        let pageObj = editProfilePage()
                        pageObj.profileDict = self.profileDataDict
                        self.navigationController?.pushViewController(pageObj, animated: true)
                    }
                    alert.addAction(action)
                    self.present(alert, animated: true, completion: nil)
                }
                self.nextButton.isUserInteractionEnabled = true
            }, onFailure: { (failiure) in
                self.removeSpinnerView(self.child)
                self.nextButton.isUserInteractionEnabled = true
                print(failiure)
            })
        }
        else {
            self.removeSpinnerView(self.child)
            self.view.makeToast(Utility().language().value(forKey: "choose_booking_basis") as? String ?? "choose_booking_basis")
        }
    }


}
extension RoomsAndBedViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return self.listArr.count
        }
        return 1
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "RoomTableViewCell") as! RoomTableViewCell
        if indexPath.section == 0
        {
            cell.increaseButton.addTarget(self, action: #selector(self.addButtonAct(_:)), for: .touchUpInside)
            cell.decreaseButton.addTarget(self, action: #selector(self.minusButtonAct(_:)), for: .touchUpInside)
            
            if indexPath.row == 0 {
//                cell.loadData(titleText: listArr[indexPath.row], count: CreateListModel.shared.accomodates, section: indexPath.section)
            }
            else if indexPath.row == 1 {
//                cell.loadData(titleText: listArr[indexPath.row], count: CreateListModel.shared.bedrooms, section: indexPath.section)
            }
            else if indexPath.row == 2 {
//                cell.loadData(titleText: listArr[indexPath.row], count: CreateListModel.shared.beds, section: indexPath.section)
            }
            else {
//                cell.loadData(titleText: listArr[indexPath.row], count: CreateListModel.shared.bathrooms, section: indexPath.section)
            }
        }
        else {
            cell.loadData(titleText: selectedOption, count: "0", section: indexPath.section)

            if CreateListModel.shared.duration_type != "" {
//                if CreateListModel.shared.duration_type == "pernight" {
                    cell.loadData(titleText: Options[2], count: "0", section: indexPath.section)
//                }
//                else {
//                    cell.loadData(titleText: Options[1], count: "0", section: indexPath.section)
//
//                }
            }
            else {
                cell.loadData(titleText: selectedOption, count: "0", section: indexPath.section)
            }
        }
        return cell
    }
    @objc func addButtonAct(_ sender: UIButton) {
        let tag = sender.tag
        let title = sender.titleLabel?.text ?? ""
        var isEnd = false
        var count = 0
        if title == "guests" {
            if (tag < (self.viewModel?.adminListData?.result.accommodates ?? 0))
            {
//                CreateListModel.shared.accomodates = "\(tag + 1)"
            }
            else {
                isEnd = true
                count = self.viewModel?.adminListData?.result.accommodates ?? 0
            }
        }
        else if title == "beds" {
            
            
            if (tag < (self.viewModel?.adminListData?.result.beds ?? 0))
            {
//                CreateListModel.shared.beds = "\(tag + 1)"
            }
            else {
                isEnd = true
                count = self.viewModel?.adminListData?.result.beds ?? 0
            }
        }
        else if title == "bedrooms" {
            if (tag < (self.viewModel?.adminListData?.result.bedrooms ?? 0))
            {
//                CreateListModel.shared.bedrooms = "\(tag + 1)"
            }
            else {
                isEnd = true
                count = self.viewModel?.adminListData?.result.bedrooms ?? 0
            }
        }
        else if title == "bathrooms" {
            if (tag < (self.viewModel?.adminListData?.result.bathrooms ?? 0))
            {
//                CreateListModel.shared.bathrooms = "\(tag + 1)"
            }
            else {
                isEnd = true
                count = self.viewModel?.adminListData?.result.bathrooms ?? 0
            }
        }
        if isEnd {
            self.view.makeToast("\((Utility().language().value(forKey: "you_can_only_add_upto") as? String ?? "you_can_only_add_upto")) \(count) \((Utility().language().value(forKey: title) as? String ?? title))")
        }
        self.tableView.reloadData()
    }
    @objc func minusButtonAct(_ sender: UIButton) {
        let tag = sender.tag
        let title = sender.titleLabel?.text ?? ""
        
        if tag > 1 {
            if title == "guests" {
//                CreateListModel.shared.accomodates = "\(tag - 1)"
            }
            else if title == "beds" {
//                CreateListModel.shared.beds = "\(tag - 1)"
            }
            else if title == "bedrooms" {
//                CreateListModel.shared.bedrooms = "\(tag - 1)"
            }
            else if title == "bathrooms" {
//                CreateListModel.shared.bathrooms = "\(tag - 1)"
            }
            self.tableView.reloadData()
        }
    }
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 75
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = UIView.init(frame: CGRect.init(x: 0, y: 0, width: tableView.frame.width, height: 50))
        headerView.backgroundColor = UIColor(named: "White") ?? .white
        let btn = UIButton()
        btn.frame = CGRect.init(x: 15, y: 0, width: tableView.frame.width - 30, height: 50)
        btn.titleLabel?.font = semiBold22
        btn.isUserInteractionEnabled = false
        btn.contentHorizontalAlignment = .leading
//        btn.titleLabel?.textAlignment = .center
        btn.titleLabel?.lineBreakMode = .byWordWrapping
        btn.setTitleColor(UIColor(named: "TitleColor"), for: .normal)
        if section == 0 {
            let titleStr = (Utility().language().value(forKey: "just_little_more") as? String ?? "") + " \(self.placeString)"
            btn.setTitle(titleStr, for: .normal)
        }
        else {
            let titleStr = (Utility().language().value(forKey: "on_what_basis_space_available") as? String ?? "")
            btn.setTitle(titleStr, for: .normal)
        }
        headerView.addSubview(btn)
        return headerView
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cell = tableView.cellForRow(at: indexPath) as! RoomTableViewCell
        if cell.dropDown.isHidden == true {
            cell.dropDown.show()
        }
        else {
            cell.dropDown.hide()
        }
    }
}
