//
//  PayoutPage.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 06/06/18.
//  Copyright © 2018 BTMani. All rights reserved.
//

import UIKit
import FirebaseAuthUI
import FirebasePhoneAuthUI
import PhoneNumberKit
import AVFoundation
import Alamofire

class PayoutPage: UIViewController,UITextFieldDelegate {
    
    @IBOutlet weak var headerNavigationView: UIView!
    @IBOutlet weak var editProfileTable: UITableView!
    
    var profileDict = NSMutableDictionary ()
    var adminDict = NSMutableDictionary()
    let child = SpinnerViewController()
    
    var isFromList = false
    let appDelegate = UIApplication.shared.delegate as! AppDelegate
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.configUI()
        //lanDict.addEntries(from: [self.profileDict.object(forKey: "languages") as AnyObject])
        self.headerNavigationView.elevationEffect()
        editProfileTable.contentInset = UIEdgeInsets(top: -1, left: 0, bottom: 0, right: 0)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        self.configUI()
        self.loadData()
        getUserProfileData()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    
    func configUI() {
        self.navigationController?.NavigationBarWithBackButtonAndTitle(title: Utility().language().value(forKey: "host_acc") as? String ?? "", fColor: "TitleColor", fontName: fontRegular18, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)
        self.registerTableViewCell()
    }
    
    func registerTableViewCell() {
        self.editProfileTable.register(UINib(nibName: "OptionalDetailsCell", bundle: nil), forCellReuseIdentifier: "OptionalDetailsCell")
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
            self.profileDict.removeAllObjects()
            self.profileDict.addEntries(from: response.object(forKey: "result") as! [AnyHashable : Any])
            
            print("self.profileDict:\(self.profileDict)")
            UserDefaultModule.shared.setLoginData(self.profileDict)
            
            if self.profileDict.object(forKey: "email_verified") as? String ?? "" == "false" {
                UserDefaultModule.shared.setEmailVerifyStatus(isVerified: false)
            }
            else {
                UserDefaultModule.shared.setEmailVerifyStatus(isVerified: true)
            }
        
           if (self.profileDict.object(forKey: "account_number") as? String ?? "" == "") || (self.profileDict.object(forKey: "account_holder_name") as? String ?? "" == "") || (self.profileDict.object(forKey: "bank_code") as? String ?? "" == ""){
               UserDefaultModule.shared.setAccountVerifyStatus(isVerified: false)
           }else {
               UserDefaultModule.shared.setAccountVerifyStatus(isVerified: true)
           }
        
            if (self.profileDict.object(forKey: "phone_verified") as? String ?? "" == "false") {
               UserDefaultModule.shared.setphoneVerifyStatus(isVerified: false)
            }else {
               UserDefaultModule.shared.setphoneVerifyStatus(isVerified: true)
            }
        
            if (self.profileDict.object(forKey: "profile_verified") as? String ?? "" == "true") {
                if self.profileDict.object(forKey: "user_id") as? String ?? "" == UserDefaultModule().getCurrentUserID() as? String ?? ""{
                    UserDefaultModule.shared.setprofileVerifyStatus(isVerified: true)
                }
            }else {
                UserDefaultModule.shared.setprofileVerifyStatus(isVerified: false)
            }
        
            if let adress_status = self.profileDict.object(forKey: "shipping_address") as? NSDictionary {
                if adress_status.value(forKey: "address_two") as? String ?? "" == "" {
                    UserDefaultModule.shared.setaddressVerifyStatus(isVerified: false)
                }else {
                    UserDefaultModule.shared.setaddressVerifyStatus(isVerified: true)
                }
            }else {
                UserDefaultModule.shared.setaddressVerifyStatus(isVerified: false)
            }
            
            self.editProfileTable.reloadData()
            Utility().stopAnimation(viewController: self)
        }, onFailure: {errorResponse in
            //            Utility().stopAnimation(viewController: self)
            print(errorResponse ?? "Error")
        })
    }   
    
    func loadData() {
        DispatchQueue.main.async {
            CallParsingFunction().getAdminDatas(onSuccess:{
                response in
                print(response)
                self.adminDict.removeAllObjects()
                self.adminDict.addEntries(from: response.object(forKey: "result") as! [AnyHashable : Any])
            }, onFailure: {errorResponse in
                //            Utility().stopAnimation(viewController: self)
                print(errorResponse ?? "Error")
                Utility().stopAnimation(viewController: self)
            })
        }
    }
    
    @objc func barButtonAction(_ notification: Notification) {
        print(notification)
        if let isLeft = notification.userInfo?["isLeft"] as? Int {
            print(isLeft)
            if isLeft == 0 {
                print("lalalalalala")
                self.navigationController?.popViewController(animated: true)
            }
        }
    }
}

extension PayoutPage : UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        return 1;
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 50
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = UIView.init(frame: CGRect.init(x: 0, y: 0, width: tableView.frame.width, height: 50))
        headerView.backgroundColor = .clear
        let btn = UIButton()
        btn.frame = CGRect.init(x: 15, y: 0, width: tableView.frame.width - 30, height: 50)
        btn.titleLabel?.font = fontRegular18
        btn.isUserInteractionEnabled = false
        btn.contentHorizontalAlignment = .leading
        btn.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular18, align: .leading, title: "bank_details")
        headerView.addSubview(btn)
        return headerView
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat{
        return UITableView.automaticDimension
    }
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell{
        let cell = tableView.dequeueReusableCell(withIdentifier: "OptionalDetailsCell") as! OptionalDetailsCell
        cell.emergencyContactButton.isHidden = true
        cell.payoutPrefer(self.profileDict)
        cell.workButton.addTarget(self, action: #selector(self.optionalButtonAct1(_:)), for: .touchUpInside)
        cell.schoolButton.addTarget(self, action: #selector(self.optionalButtonAct1(_:)), for: .touchUpInside)
        cell.languageButton.addTarget(self, action: #selector(self.optionalButtonAct1(_:)), for: .touchUpInside)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath){
        
    }
    
    @objc func optionalButtonAct1(_ sender: UIButton) {
        if sender.tag == 1 || sender.tag == 2 || sender.tag == 3 {
            let pageObj = About_me()
            if sender.tag == 1 {
                pageObj.viewType = "bank_code"
            }
            else if sender.tag == 2 {
                pageObj.viewType = "account_name"
            }
            else if sender.tag == 3 {
                pageObj.viewType = "account_number"
            }
            pageObj.profileDict = self.profileDict
            pageObj.adminDict = self.adminDict
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
    }
}
