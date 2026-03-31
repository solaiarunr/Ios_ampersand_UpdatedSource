
import UIKit
import SDWebImage

class TripProfilePage: UIViewController,UITableViewDelegate,UITableViewDataSource {

    @IBOutlet weak var uesrImageview: UIImageView!
    @IBOutlet weak var descLabel: UILabel!
    @IBOutlet weak var userNameLabel: UILabel!
    @IBOutlet weak var profilePageTableView: UITableView!
    @IBOutlet weak var bottomConst: NSLayoutConstraint!
    
    var profileListArray = NSMutableArray()
    var profileImageArray = NSMutableArray()
    
    var loginData = [UserData]()
    let appDelegate = UIApplication.shared.delegate as! AppDelegate
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.loginData = [UserDefaultModule.shared.getLoginData()]
        print("user_image_loginData:\(UserDefaultModule.shared.getLoginData().user_image)")
        
        profileListArray = ["","notifications","setting","list_your_space","switch_host","invite_friends","help"]

        profilePageTableView.register(UINib(nibName: "ProfileFirstCell", bundle: nil), forCellReuseIdentifier: "ProfileFirstCell")
        profilePageTableView.register(UINib(nibName: "ProfileTabelCell", bundle: nil), forCellReuseIdentifier: "profilesecondcell")
        profileImageArray = ["","notification_icon","settings_icon","add_list_icon","switch_mode","invite_icon","help_icon"]

        self.userNameLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: semiBold22, align: .left, text: "firstname")
        self.descLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular17, align: .left, text: "firstname")
        
        SDImageCache.shared.removeImage(forKey: loginData.first?.user_image ?? "", withCompletion: nil)
        print("ckabjcdabkbcksdc:\(loginData.first?.user_image ?? "")")
        self.uesrImageview.sd_setImage(with: URL(string: loginData.first?.user_image ?? ""), placeholderImage:#imageLiteral(resourceName: "placeholder"))
        self.view.backgroundColor = UIColor.white
        self.configUI()
        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        print("here called")
        self.loginData = [UserDefaultModule.shared.getLoginData()]
        
        if #available(iOS 11.0, *) {
            let window = UIApplication.shared.windows[0]
            let bottomPadding = window.safeAreaInsets.bottom
            self.bottomConst.constant = UITabBarController().tabBar.frame.height + bottomPadding + 5
        }
        else {
            self.bottomConst.constant = UITabBarController().tabBar.frame.height
        }
        configUI()
    }
    func configUI() {
        if loginData.first != nil {
            let fristNameStr : String = loginData.first?.first_name ?? ""
            let lastName : String = loginData.first?.last_name ?? ""
            self.userNameLabel.text = "\(fristNameStr) \(lastName)"
            self.descLabel.text = "View and edit Profile"
            
            print("userimageview_uesrImageview:\(self.loginData.first?.user_image ?? "")")
            
            self.uesrImageview.sd_setImage(with: URL(string: loginData.first?.user_image ?? ""), placeholderImage:#imageLiteral(resourceName: "placeholder"))
            self.uesrImageview.layer.masksToBounds = true
         
        }

        if self.view.tag == 0 {
            profileListArray = ["","notifications","setting","list_your_space","switch_host","invite_friends" ,"help"]
        }
        else {
            profileListArray = ["","notifications","setting", "list_your_space","switch_traverse","invite_friends","help"]
        }
        
        self.profilePageTableView.reloadData()
    }
    override func viewDidAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = true
        self.profilePageTableView.reloadData()
    }
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    @IBAction func viewButtonAct(_ sender: UIButton) {
//        print("Clicked In TripProfile -> ProfilePage123")
        let pageNaviObj = ProfilePage()
        pageNaviObj.view.tag = self.view.tag
        pageNaviObj.modalPresentationStyle = .fullScreen
        self.navigationController?.pushViewController(pageNaviObj, animated: true)
    }
    // MARK: - UITableViewDataSource
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return profileListArray.count
    }
    func tableView(_ tableView: UITableView,
                   heightForRowAt indexPath: IndexPath) -> CGFloat{
        if indexPath.row == 0 {
            return UITableView.automaticDimension
        }
        return 80
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.row == 0 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "ProfileFirstCell") as! ProfileFirstCell
            cell.selectionStyle = .none
            cell.userImageView.sd_setImage(with: URL(string: loginData.first?.user_image ?? ""), placeholderImage:#imageLiteral(resourceName: "placeholder"))
            let fristNameStr : String = loginData.first?.first_name ?? ""
            let lastName : String = loginData.first?.last_name ?? ""
            if !UserDefaultModule.shared.getprofileVerifyStatus() {
                cell.usernameLabel.text = "\(fristNameStr) \(lastName)"
            }else {
                cell.usernameLabel.setImageWithLabel("true", userName: "\(fristNameStr) \(lastName)")
                /*let imageAttachment = NSTextAttachment()
                imageAttachment.image = UIImage(named:"verification_image")
                let imageOffsetY: CGFloat = -1.0
                imageAttachment.bounds = CGRect(x: 0, y: imageOffsetY, width: imageAttachment.image!.size.width, height: imageAttachment.image!.size.height)
                let attachmentString = NSAttributedString(attachment: imageAttachment)
                let completeText = NSMutableAttributedString(string: "")
                let myString = "\(fristNameStr) \(lastName) "
                let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: myString)

                completeText.append(attributedString)
                completeText.append(attachmentString)
               
                cell.usernameLabel.attributedText = completeText*/
            }
            
            print("ProfileFirstCell should be changed:Clicked")

            return cell
        }
        else {
            let profileTableCell = tableView.dequeueReusableCell(withIdentifier:
                "profilesecondcell", for: indexPath) as! ProfileTabelCell
            
            profileTableCell.configureCellWithDetails(list_name: profileListArray[indexPath.row] as! String)
            profileTableCell.selectionStyle = .none
            let yourImage: UIImage = UIImage(named: profileImageArray.object(at: indexPath.row) as! String)!
            profileTableCell.listIcon?.image = yourImage
            if (indexPath.row == (profileListArray.count - 1)) {
                profileTableCell.lineView.isHidden = true
            }
            else {
                profileTableCell.lineView.isHidden = false
            }
            return profileTableCell
        }
    }
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
            
            if indexPath.row == 0 || indexPath.row == profileListArray.count - 1 {
                // Hide separator for the first and last rows
                cell.separatorInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: tableView.bounds.width)
            } else {
                // Restore default separator
                cell.separatorInset = UIEdgeInsets(top: 0, left: 15, bottom: 0, right: 15)
            }
        }
    // MARK: - UITableViewDelegate
    
    func tableView(_ tableView: UITableView,
                   didSelectRowAt indexPath: IndexPath)
    {
        if indexPath.row == 1
        {
            let pageNaviObj = NotificationPage()
            self.navigationController?.pushViewController(pageNaviObj, animated: true)
        }
            else if indexPath.row == 2
        {
            let pageNaviObj = SettingsPage()
            pageNaviObj.titleLbltext = profileListArray[indexPath.row] as? String
            self.navigationController?.pushViewController(pageNaviObj, animated: true)
        }
        else if indexPath.row == 3
        {
            let pageNaviObj = AddListFirstPage()
            self.navigationController?.pushViewController(pageNaviObj, animated: true)
        }
        else if indexPath.row == 4
        {
            let appDelegate = UIApplication.shared.delegate as! AppDelegate
            if self.view.tag == 0 {
                appDelegate.isGuest = false
                appDelegate.settingHostTabBar()
                appDelegate.hostTabbarSettings()
            }
            else {
                appDelegate.isGuest = true
                appDelegate.addingElementsToObjects()
                appDelegate.settingRootViewControllerFunction()
            }
        }
        else if indexPath.row == 5
        {
            let pageNaviObj = InviteFriends()
            self.navigationController?.pushViewController(pageNaviObj, animated: true)
        }
        else if indexPath.row == 6
        {
            let pageNaviObj = HelpTableViewController()
            self.navigationController?.pushViewController(pageNaviObj, animated: true)
        }
        else
        {
            print("Clicked In TripProfile -> ProfilePage")
            let pageNaviObj = ProfilePage()
            self.navigationController?.pushViewController(pageNaviObj, animated: true)
        }
    }
}
