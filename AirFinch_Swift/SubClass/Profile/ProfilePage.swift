
import UIKit
//import AARatingBar

class ProfilePage: UIViewController,UITableViewDelegate,UITableViewDataSource {
    
    let appDelegate = UIApplication.shared.delegate as! AppDelegate
    //MARK:-Variables
    @IBOutlet var profileTable: UITableView!
    @IBOutlet weak var shadowView: UIImageView!
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var topViewHeightConst: NSLayoutConstraint!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var editButton: UIButton!
    @IBOutlet weak var topView: UIView!
    @IBOutlet weak var EditBtnView: UIView!
    @IBOutlet weak var EditBtnImgView: UIImageView!
    
    //MARK:-Outlets
    var profileDataDict = NSMutableDictionary()
    var languageArray = NSMutableArray ()
    var commonLanguageStr = String()
    var isUser = true
    var listUser = ""
    var UserID = ""
    var listID = ""
    var viewType = ""
    
    override func viewDidLoad()
    {
        super.viewDidLoad()
        self.navigationController?.isNavigationBarHidden = true
        self.view.addSubview(indicatorView)
        
        profileTable.contentInset = UIEdgeInsets(top: 250, left: 0, bottom: 0, right: 0)
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
            self.backButton.transform = CGAffineTransform(rotationAngle: CGFloat.pi)
        }
        profileTable.estimatedRowHeight = 50
        profileTable.rowHeight = UITableView.automaticDimension
        self.registerTableViewNib()
              // Do any additional setup after loading the view.
        profileImageView.contentMode = .scaleAspectFit
    }
    override func viewWillAppear(_ animated: Bool) {
        print("will appear")
        self.navigationController?.isNavigationBarHidden = true
        
        
        
        Utility().startAnimation(viewController: self)
        self.getUserProfileData()
//        performSelector(inBackground: #selector(self.getUserProfileData), with: nil)
    }
    func registerTableViewNib() {
        
        self.profileTable.register(UINib(nibName: "VerifyProfileCell", bundle: nil), forCellReuseIdentifier: "VerifyProfileCell")

        self.profileTable.register(UINib(nibName: "userProfileFirstCell", bundle: nil), forCellReuseIdentifier: "userProfileFirstCell")
        
        self.profileTable.register(UINib(nibName: "ReviewCell", bundle: nil), forCellReuseIdentifier: "ReviewCell")
        
        self.profileTable.register(UINib(nibName: "SimilarListingCell", bundle: nil), forCellReuseIdentifier: "SimilarListingCell")

    }
    override func viewDidAppear(_ animated: Bool) {
        print("did appear")
    }
    @objc func getUserProfileData()
    {
       
        if isUser != true {
            DispatchQueue.main.async {
                self.editButton.setImage(nil, for: .normal)
                self.editButton.isUserInteractionEnabled = false
                self.EditBtnImgView.image = nil
            }
        }
        
        let getsearchData = CallParsingFunction()
        getsearchData.getUserProfileDetails(user_id: (UserDefaultModule().getCurrentUserID() ?? "") as String, host_id: listUser, onSuccess:
            {
                response in
                print(response)
                self.profileDataDict.removeAllObjects()
                self.profileDataDict.addEntries(from: response.object(forKey: "result") as! [AnyHashable : Any])
                print(self.profileDataDict)
               
                if self.isUser == true {
                    UserDefaultModule.shared.setLoginData(self.profileDataDict)
                }
                self.languageArray.removeAllObjects()
                self.languageArray.add([self.profileDataDict.object(forKey: "languages")])
                let dummy = NSMutableArray ()
                dummy.add(self.languageArray.value(forKey: "name"))
                var lanStr = dummy.componentsJoined(by: ",")
                lanStr = lanStr.replacingOccurrences(of: "\n", with: "", options: NSString.CompareOptions.literal, range: nil)
                lanStr = lanStr.replacingOccurrences(of: "\"", with: "", options: NSString.CompareOptions.literal, range: nil)
                lanStr = lanStr.replacingOccurrences(of: "  ", with: "", options: NSString.CompareOptions.literal, range: nil)
                lanStr = lanStr.replacingOccurrences(of: "(", with: "", options: NSString.CompareOptions.literal, range: nil)
                lanStr = lanStr.replacingOccurrences(of: ")", with: "", options: NSString.CompareOptions.literal, range: nil)
                self.commonLanguageStr = (lanStr as NSString) as String
                print(self.commonLanguageStr)
                if self.profileDataDict.object(forKey: "email_verified") as? String ?? "" == "false" {
                    UserDefaultModule.shared.setEmailVerifyStatus(isVerified: false)
                }
                else {
                    UserDefaultModule.shared.setEmailVerifyStatus(isVerified: true)
                }
            
            if (self.profileDataDict.object(forKey: "account_number") as? String ?? "" == "") || (self.profileDataDict.object(forKey: "account_holder_name") as? String ?? "" == "") || (self.profileDataDict.object(forKey: "bank_code") as? String ?? "" == ""){
                UserDefaultModule.shared.setAccountVerifyStatus(isVerified: false)
            }
            else {
                UserDefaultModule.shared.setAccountVerifyStatus(isVerified: true)
            }
            
            if (self.profileDataDict.object(forKey: "phone_verified") as? String ?? "" == "false") {
                UserDefaultModule.shared.setphoneVerifyStatus(isVerified: false)
            }
            else {
                UserDefaultModule.shared.setphoneVerifyStatus(isVerified: true)
            }
            
            if (self.profileDataDict.object(forKey: "profile_verified") as? String ?? "" == "true") {
                if self.profileDataDict.object(forKey: "user_id") as? String ?? "" == UserDefaultModule().getCurrentUserID() as? String ?? ""{
                    UserDefaultModule.shared.setprofileVerifyStatus(isVerified: true)
                }
            }
            else {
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
                let imageName : String = self.profileDataDict.object(forKey: "user_image") as! String
                
                self.profileImageView.sd_setImage(with: URL(string: imageName), placeholderImage:#imageLiteral(resourceName: "placeholder"))
                Utility().stopAnimation(viewController: self)
                print("Host profileImage URL:\(imageName)")
                print("Modified ProfileDataDict:\(self.profileDataDict)")
                self.profileTable.reloadData()
        }, onFailure: {errorResponse in
            //            Utility().stopAnimation(viewController: self)
            print(errorResponse ?? "Error")
        })
    }
    
    
    @IBAction func editProfileBtnTapped(_ sender: Any)
    {
        let pageObj = editProfilePage()
        pageObj.profileDict = self.profileDataDict
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int
    {
        if (self.profileDataDict.object(forKey: "user_image") != nil)
        {
            return isUser == false ? 9 : 8;
        }
        return 0;
    }
    
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat
    {
        /*
        if indexPath.row == 2 && (profileDataDict.object(forKey: "school") as? String == nil || profileDataDict.object(forKey: "school") as? String == "") {
            return 0
        }
        if indexPath.row == 3 && (profileDataDict.object(forKey: "work") as? String == nil || profileDataDict.object(forKey: "work") as? String == ""){
            return 0
        }
         */
        //Hide School & Work
        if indexPath.row == 2 || indexPath.row == 3{
            return 0
        }
        if indexPath.row == 6 && (profileDataDict.value(forKey: "total_reviews") as? Int == nil || (profileDataDict.value(forKey: "total_reviews") as? Int ?? 0 == 0))  {
            return 0
        }
        if indexPath.row == 7 && profileDataDict.object(forKey: "host_listing") as? NSArray == nil {
            return 0
        }
        if indexPath.row == 4 {
            return 0
        }
        if indexPath.row == 7 {
            if !self.isUser {
                return (self.view.frame.width)
            }
            else {
                return (self.view.frame.width - 10)
            }
            
        }
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        if indexPath.row == 5 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "VerifyProfileCell") as! VerifyProfileCell
            cell.configData(profileDataDict)

            return cell
        }
        if indexPath.row == 6 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "ReviewCell") as! ReviewCell
            if (profileDataDict.value(forKey: "total_reviews") as? Int == nil || (profileDataDict.value(forKey: "total_reviews") as? Int ?? 0 == 0)) {
                cell.isHidden = true
            }
            else {
                cell.configData(profileDataDict)
            }
            cell.readallReviewButton.addTarget(self, action: #selector(self.reviewAct(_:)), for: .touchUpInside)
            return cell
        }
        else if indexPath.row == 7
        {
            let cell = tableView.dequeueReusableCell(withIdentifier: "SimilarListingCell") as! SimilarListingCell
            cell.delegate = self
            cell.likedelegate = self
            cell.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: semiBold22, align: .left, text: "\(self.profileDataDict.value(forKey: "full_name") as? String ?? "User's")'s \(Utility().language().value(forKey: "listing") as? String ?? "Listing")")
            if profileDataDict.object(forKey: "host_listing") as? NSArray == nil {
                cell.isHidden = true
            }
            else {
                cell.configData(self.profileDataDict)
            }
            if !self.isUser {
                cell.dividerView.isHidden = false
            }
            return cell
        }
        else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "userProfileFirstCell") as! userProfileFirstCell
            cell.selectionStyle = .none
            if indexPath.row == 4 {
                cell.isHidden = true
                cell.locationLbl.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular16, align: .left, text: "languages_known")

                cell.aboutLbl.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "languages_known")
                cell.userNameLbl.isHidden = true
                cell.aboutLbl.isHidden = false
                cell.locationLbl.isHidden = false
                if profileDataDict.object(forKey: "languages") as? Array<Any> == nil {
                    cell.aboutLbl.text = "English"
                }
                else {
                    cell.aboutLbl.text = self.commonLanguageStr
                }
            }
            else if indexPath.row == 8 {
                cell.configReportView()
                if let report = profileDataDict.object(forKey: "report") as? String, report == "true" {
                    cell.aboutLbl.text = Utility().language().value(forKey: "undo") as? String ?? ""
                }
                else {
                    cell.aboutLbl.text = Utility().language().value(forKey: "report") as? String ?? ""

                }
                cell.aboutLbl.isUserInteractionEnabled = true
                cell.aboutLbl.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.reportAct)))
            }
            else {

                if (indexPath.row == 2 && (self.profileDataDict.object(forKey: "school") as? String == nil || self.profileDataDict.object(forKey: "school") as? String == "")) {
                    cell.isHidden = true
                }
                if (indexPath.row == 3 && (self.profileDataDict.object(forKey: "work") as? String == nil || self.profileDataDict.object(forKey: "work") as? String == "")) {
                    cell.isHidden = true
                }
                else {
                    cell.configData(self.profileDataDict, viewTag: 1, indexTag: indexPath.row)
                }
            }
            cell.userImage.isHidden = true
            return cell
        }
    }

    @objc func reportAct() {
        if UserDefaultModule().getCurrentUserID() != nil {
        let reportModel = ReportViewModel()

        if let report = profileDataDict.object(forKey: "report") as? String, report == "true" {
            Utility().startAnimation(viewController: self)
            reportModel.setReportUser(user_id: "\((UserDefaultModule().getCurrentUserID()!))", reportuser_id: listUser, report_id: "\(profileDataDict.object(forKey: "report_id") as? Int ?? 0)", onSuccess: { (success) in
                self.getUserProfileData()
                self.view.makeToast(reportModel.resultModel?.result ?? "")
                Utility().stopAnimation(viewController: self)
            }) { (failure) in
                
            }
        }
        else {
            let pageObj = ReportViewController()
            pageObj.listID = Int(listUser) ?? 0
            pageObj.isFromUser = true
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
        } else {
            let vc = SigninFrontPage(nibName: "SigninFrontPage", bundle: nil)
            vc.viewControllerType = "push"
            navigationController?.pushViewController(vc, animated: true)
        }
    }
    @objc func reviewAct(_ sender: UIButton) {
        let vc = ReviewPage()
        vc.posted_user_name = self.profileDataDict.value(forKey: "full_name") as? String ?? ""
        vc.reviewCount = "\(self.profileDataDict.value(forKey: "total_reviews") as? Int ?? 0)"
        if isUser != true {
            vc.userID = listUser
        }
        else {
            vc.userID = UserDefaultModule().getCurrentUserID()! as String
        }
        
        vc.ratingVal = (self.profileDataDict.value(forKey: "average_rating") as? Double ?? Double(0))
        self.navigationController?.pushViewController(vc, animated: true)
    }
    //set lable height depends an String value
    func rectForText(text: String, font: UIFont, maxSize: CGSize) -> CGSize
    {
        let attrString = NSAttributedString.init(string: text, attributes: [NSAttributedString.Key.font:font])
        let rect = attrString.boundingRect(with: maxSize, options: NSStringDrawingOptions.usesLineFragmentOrigin, context: nil)
        let size = CGSize(width: rect.size.width, height: rect.size.height)
        return size
    }
    @IBAction func editButtonAct(_ sender: UIButton) {
        print("Clicked In ProfilePage -> editProfilePage")
        
        let pageObj = editProfilePage()
        pageObj.profileDict = self.profileDataDict
        pageObj.modalPresentationStyle = .fullScreen
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
    @IBAction func backButtonAct(_ sender: UIButton) {
        if self.viewType == "profile" {
            self.appDelegate.settingRootViewControllerFunction(0)
        }else {
            self.navigationController?.popViewController(animated: true)
        }
        
    }
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let y = 250 - (scrollView.contentOffset.y + 250)
        let height = min(max(y, 0), 400)
        topViewHeightConst.constant = height
        if topViewHeightConst.constant <= 60 {
            self.profileImageView.isHidden = true
            
            self.backButton.tintColor = UIColor(named: "TitleColor")
 //           self.editButton.tintColor = UIColor(named: "TitleColor")
            
            if topViewHeightConst.constant <= 5 {
                self.topView.isHidden = true
            }
            else {
                self.topView.isHidden = false
            }
        }
        else {
            self.topView.isHidden = false
            self.profileImageView.isHidden = false
            self.backButton.tintColor = UIColor(named: "White")
//            self.editButton.tintColor = UIColor(named: "White")
        }
    }
}
extension ProfilePage: similarListingDelegate {
    func similarCellTapped(_ listID: String)
    {
        let pageObj = DetailListViewController()
        pageObj.listID = listID
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
}

extension ProfilePage : likeListingDelegate {
    func likeCellTapped(_ listID: String) {
        if UserDefaultModule().getCurrentUserID() != nil {
        let pageObj = SavedDetailsViewController()
        pageObj.isEdit = false
        pageObj.listID = "\(listID)"
        self.navigationController?.pushViewController(pageObj, animated: true)
        } else {
            let vc = SigninFrontPage(nibName: "SigninFrontPage", bundle: nil)
            vc.viewControllerType = "push"
            navigationController?.pushViewController(vc, animated: true)
        }
    }
}
