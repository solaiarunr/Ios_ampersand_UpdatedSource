//
//  SettingsPage.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 18/06/18.
//  Copyright © 2018 BTMani. All rights reserved.
//

import UIKit

class SettingsPage: UIViewController,UITableViewDelegate,UITableViewDataSource,UIActionSheetDelegate {
    
//    var dataArray  = NSMutableArray()
    @IBOutlet weak var settingsTable: UITableView!
    @IBOutlet weak var AppVersionLbl: UILabel!
    
    var titleLbltext: String!
    var requestdict = NSMutableDictionary()
    var titleDetails: NSDictionary!
    var ChangingArray = NSMutableArray()
//    let settingArr = ["host_acc","notifications", "changePassword", "contactUs", "logout","delete_account"]
    let settingArr = ["notifications", "changePassword", "contactUs", "logout","delete_account"]
    var viewModel = SettingViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        self.settingsTable.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 3, right: 0)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
        self.customUI()
    }
    
    func customUI() {
        self.settingsTable.register(UINib(nibName: "ProfileTabelCell", bundle: nil), forCellReuseIdentifier: "ProfileTabelCell")
        
        self.navigationController?.NavigationBarWithBackButtonAndTitle(title: Utility().language().value(forKey: "setting") as? String ?? "", fColor: "TitleColor", fontName: fontRegular18, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)
        self.AppVersionLbl.config(color: UIColor(named: "primary_text") ?? .black, font: regularFont, align: .center, text: "")
        let AppVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
        let AppVersion_build = "(\(Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? ""))"
    //    print("Check info Direc-->\(AppVersion)")
        self.AppVersionLbl.text = "Version \(AppVersion) \(AppVersion_build)"

        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        
        self.loadCurrencyData()
    }
    func loadCurrencyData() {
        self.viewModel.getCurrencyList(user_id: UserDefaultModule.shared.getCurrentUserID()! as String, onSuccess: { (success) in
            print(success)
            self.settingsTable.reloadData()
        }) { (error) in
            print(error)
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
    
    override func viewWillDisappear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = true
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int
    {
        return settingArr.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat
    {
        return 80
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    
    {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ProfileTabelCell") as! ProfileTabelCell
        cell.listIcon.isHidden = true
        cell.listName.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: self.settingArr[indexPath.row])
        cell.detailLabel.isHidden = true

        if indexPath.row == (self.settingArr.count - 1) {
            cell.lineView.isHidden = true
        }else{
            cell.lineView.isHidden = false
        }
        return cell
    }
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        
        if indexPath.row == self.settingArr.count - 1 {
            // Hide separator for the first and last rows
            cell.separatorInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: tableView.bounds.width)
        } else {
            // Restore default separator
            cell.separatorInset = UIEdgeInsets(top: 0, left: 15, bottom: 0, right: 15)
        }
    }
    
    
    func tableView(_ tableView: UITableView,didSelectRowAt indexPath: IndexPath)
    {
//        if indexPath.row == 0{
//            let pageNaviObj = PayoutPage()
//            self.navigationController?.pushViewController(pageNaviObj, animated: true)
//        }else
        if indexPath.row == 0{
            let pageNaviObj = NotificationsSettingsPage()
            self.navigationController?.pushViewController(pageNaviObj, animated: true)
        }else if indexPath.row == 1{
            let pageNaviObj = ChangePassword()
            pageNaviObj.TitleText = Utility().language().value(forKey: "changePassword") as? String
            self.navigationController?.pushViewController(pageNaviObj, animated: true)
        }else if indexPath.row == 2{
            let pageObj = SettingTableViewController()
            pageObj.titleString = "contactUs"
            pageObj.viewModel = self.viewModel
            self.navigationController?.pushViewController(pageObj, animated: true)
        }else if indexPath.row == 3{
           // let actionSheet = UIActionSheet(title: "Choose Option", delegate: self, cancelButtonTitle: "Cancel", destructiveButtonTitle: nil, otherButtonTitles: "Save", "Delete")
            let actionSheet = UIAlertController(title: nil, message: Utility().language().value(forKey: "logout_title") as? String ?? "logout_title", preferredStyle: .alert)
            let logOut = UIAlertAction(title: (Utility().language().value(forKey: "OK") as? String ?? "OK").capitalized, style: .default, handler: { (action) -> Void in
                UserDefaultModule().userLogout()
            })
            let cancel = UIAlertAction(title: (Utility().language().value(forKey: "cancel") as? String ?? "cancel").capitalized, style: .default, handler: { (action) -> Void in
            })
            actionSheet.addAction(logOut)
            actionSheet.addAction(cancel)
            self.present(actionSheet, animated: true, completion: nil)
        }else{
            let actionSheet = UIAlertController(title: nil, message: Utility().language().value(forKey: "want_to_delete_user") as? String ?? "Are you sure wants to delete the account", preferredStyle: .alert)
            let delete = UIAlertAction(title: (Utility().language().value(forKey: "OK") as? String ?? "OK").capitalized, style: .default, handler: { (action) -> Void in
                self.delete()
            })
            let cancel = UIAlertAction(title: (Utility().language().value(forKey: "cancel") as? String ?? "cancel").capitalized, style: .default, handler: { (action) -> Void in
            })
            actionSheet.addAction(delete)
            actionSheet.addAction(cancel)
            self.present(actionSheet, animated: true, completion: nil)
        }
    }
    
    func delete()  {
  
        if UserDefaultModule.shared.getCurrentUserID() != nil {
            let CallParsObj = CallParsingFunction()
            CallParsObj.deleteAccountService(onSuccess: {response in
                        
            print("Deleteoption_repsonse:\(response)")
            let status: String = response.value(forKey: "status") as! String
            if status == "true"{
                UserDefaultModule().deleteUser()
                
                let actionSheet = UIAlertController(title: nil, message: Utility().language().value(forKey: "account_has_deleted") as? String ?? "Your account has been deleted successfully", preferredStyle: .alert)
                let delete = UIAlertAction(title: (Utility().language().value(forKey: "OK") as? String ?? "OK").capitalized, style: .default, handler: { (action) -> Void in
                    
                    let welcomeObj = SigninFrontPage()
                    welcomeObj.viewControllerType = "root"
                    let appDelegate = UIApplication.shared.delegate as! AppDelegate
                    appDelegate.tabBarController.selectedIndex = 0
            //        appDelegate.setInitialViewController(initialView: welcomeObj)
                    appDelegate.setInitialViewController(initialView: appDelegate.tabBarController)
                    if let aSize = regularVerySmall {
                        UITabBarItem.appearance().setTitleTextAttributes([
                            NSAttributedString.Key.font : aSize,
                            NSAttributedString.Key.foregroundColor : UIColor(named: "AppColor") ?? .blue
                        ], for: .selected)
                    }
                })
                actionSheet.addAction(delete)
                self.present(actionSheet, animated: true, completion: nil)
            }
            else if status == "false"{
                if let type = response.value(forKey: "type") as? String{
                    print("delete_type:\(type)")
                    self.falsealert(msg: type)
                }else{
                    print("delete_type1:Unable to delete account, your have an reservation")
                    self.falsealert(msg: "Unable to delete account, your have an reservation.")
                }
            }
                
            }, onFailure: {errorResponse in
                    print(errorResponse ?? "Error")
            })
                    
        }
    }
    
    func falsealert(msg : String){
        let actionSheet = UIAlertController(title: nil, message: Utility().language().value(forKey: msg) as? String ?? "Unable to delete account, your have an reservation.", preferredStyle: .alert)
        let delete = UIAlertAction(title: (Utility().language().value(forKey: "OK") as? String ?? "OK").capitalized, style: .default, handler: { (action) -> Void in
            
        })
        actionSheet.addAction(delete)
        self.present(actionSheet, animated: true, completion: nil)
    }
    
    
    @IBAction func backBtnTapped(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
}
