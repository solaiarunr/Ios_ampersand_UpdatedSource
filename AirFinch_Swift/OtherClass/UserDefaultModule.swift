//
//  UserDefaultModule.swift
//  AirFinch_Swift
//
//  Created by BTMani on 23/03/18.
//  Copyright © 2018 BTMani. All rights reserved.
//

import UIKit

class UserDefaultModule: NSObject {

    static let shared = UserDefaultModule()
    
    
    //MARK: store & get VOIP notification token
    func setlocallat(locallat: Double){
        UserDefaults.standard.set(locallat, forKey: "locallat")
    }
    func getlocallat() -> Double? {
        return UserDefaults.standard.value(forKey: "locallat") as? Double
    }
    
    //MARK: store & get VOIP notification token
    func setlocallon(locallon: Double){
        UserDefaults.standard.set(locallon, forKey: "locallon")
    }
    func getlocallon() -> Double? {
        return UserDefaults.standard.value(forKey: "locallon") as? Double
    }

    
    func getCurrentUserID() -> NSString?
    {
        return UserDefaults.standard.value(forKey: "user_id") as? NSString
    }
    func setUserID(userID: NSString){
        UserDefaults.standard.set(userID, forKey: "user_id")
    }
    //MARK: store & get user details

    func getLocationSearch() -> [listnameModel] {
        if let data = UserDefaults.standard.value(forKey:"location_search") as? Data {
            if let locArr = try? PropertyListDecoder().decode(Array<listnameModel>.self, from: data) {
                return locArr
            }
        }
        return [listnameModel]()
    }
    func setLocationSearch(_ locArray: [listnameModel]) {
        UserDefaults.standard.set(try? PropertyListEncoder().encode(locArray), forKey:"location_search")
    }
    
    func setlocation(location: String)
    {
        UserDefaults.standard.set(location, forKey: "location")
    }
    func getlocation() -> String {
        return UserDefaults.standard.value(forKey: "location") as? String ?? ""
    }
    
    func setPassword(password: NSString)
    {
        UserDefaults.standard.set(password, forKey: "password")
    }
    func getPassword() -> NSString {
        return UserDefaults.standard.value(forKey: "password") as! NSString
    }
    
    func setNewSignup(value: NSString? = "false")
    {
        UserDefaults.standard.set(value, forKey: "new_signup")
    }
    func getNewSignup() -> NSString? {
        return UserDefaults.standard.value(forKey: "new_signup") as? NSString ?? "false"
    }
    
    func setLoginData(_ dict: NSDictionary) {
        let loginDict = self.getLoginData()
        print("hii\(loginDict)")
        let user = UserData(date_of_birth: "\(dict.value(forKey: "date_of_birth")!)", email: "\(dict.value(forKey: "email")!)", first_name: "\(dict.value(forKey: "first_name") ?? dict.value(forKey: "full_name") ?? "")", last_name: "\(dict.value(forKey: "last_name")!)", referal_url: "\(dict.value(forKey: "referal_url") ?? loginDict.referal_url )", user_id: "\(dict.value(forKey: "user_id")!)", user_image: "\(dict.value(forKey: "user_image")!)", token:"\(dict.value(forKey: "token") ?? UserDefaultModule.shared.getLoginData().token)")
        

        let jsonData = try! JSONEncoder().encode(user)
        let jsonString = String(data: jsonData, encoding: .utf8)!
        UserDefaults.standard.set(jsonString, forKey: "LoginData")
    }
    func setAppleLogin(fName: String, lName: String, Id: String, email: String,token: String) {
        let user = UserData(date_of_birth: "", email: email, first_name: fName, last_name: lName, referal_url: "", user_id: Id, user_image: "", token: "")

        let jsonData = try! JSONEncoder().encode(user)
        let jsonString = String(data: jsonData, encoding: .utf8)!
        UserDefaults.standard.set(jsonString, forKey: "AppleLoginData")
    }
    func getAppleLoginData() -> UserData {
        let loginData = UserDefaults.standard.value(forKey: "AppleLoginData") as? String ?? ""
        if loginData != "" {
            let jsonData = loginData.data(using: .utf8)!
            let user = try! JSONDecoder().decode(UserData.self, from: jsonData)
            return user
        }
        else {
            let user = UserData(date_of_birth: "", email: "", first_name: "", last_name: "", referal_url: "", user_id: "", user_image: "",token: "")
            return user
        }
    }
    func getLoginData() -> UserData {
        let loginData = UserDefaults.standard.value(forKey: "LoginData") as? String ?? ""
        if loginData != "" {
            let jsonData = loginData.data(using: .utf8)!
            let user = try! JSONDecoder().decode(UserData.self, from: jsonData)
            return user
        }
        else {
            let user = UserData(date_of_birth: "", email: "", first_name: "", last_name: "", referal_url: "", user_id: "", user_image: "", token: "")
            return user
        }
    }
    func setAppLanguage(language: String) {
        print(language)
        UserDefaults.standard.set(language, forKey: "language")
    }
    func getAppLanguage() -> String {
        if (UserDefaults.standard.value(forKey: "language") != nil){
            return UserDefaults.standard.value(forKey: "language") as! String
        }
        return ""
    }
    func setCurrencyCode(CurrencyCode: String) {
        UserDefaults.standard.set(CurrencyCode, forKey: "currency_code")
    }
    func getCurrencyCode() -> String {
        return UserDefaults.standard.value(forKey: "currency_code") as! String
    }
    func setEmailVerifyStatus(isVerified: Bool) {
        UserDefaults.standard.set(isVerified, forKey: "isVerified")
    }
    func getEmailVerifyStatus() -> Bool {
        return UserDefaults.standard.value(forKey: "isVerified") as? Bool ?? false
    }
    
    func setAccountVerifyStatus(isVerified: Bool) {
        UserDefaults.standard.set(isVerified, forKey: "isaccountVerified")
    }
    func getAccountVerifyStatus() -> Bool {
        return UserDefaults.standard.value(forKey: "isaccountVerified") as? Bool ?? false
    }
    
    func setphoneVerifyStatus(isVerified: Bool) {
        UserDefaults.standard.set(isVerified, forKey: "isphoneVerified")
    }
    func getphoneVerifyStatus() -> Bool {
        return UserDefaults.standard.value(forKey: "isphoneVerified") as? Bool ?? false
    }
    
    func setprofileVerifyStatus(isVerified: Bool) {
        UserDefaults.standard.set(isVerified, forKey: "isprofileVerified")
    }
    func getprofileVerifyStatus() -> Bool {
        return UserDefaults.standard.value(forKey: "isprofileVerified") as? Bool ?? false
    }
    
    func setaddressVerifyStatus(isVerified: Bool) {
        UserDefaults.standard.set(isVerified, forKey: "isaddressVerified")
    }
    func getaddressVerifyStatus() -> Bool {
        return UserDefaults.standard.value(forKey: "isaddressVerified") as? Bool ?? false
    }
    func userLogout()
    {
        Utility.shared.pushLogoutService()
        let registerID = UserDefaultModule.shared.getFCMToken()! as String
        UserDefaults.standard.removePersistentDomain(forName: Bundle.main.bundleIdentifier!)
        UserDefaults.standard.synchronize()
        UserDefaultModule.shared.setFCMToken(fcm_token: registerID as NSString)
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
    }
    
    func deleteUser(){
        Utility.shared.pushLogoutService()
        let registerID = UserDefaultModule.shared.getFCMToken()! as String
        UserDefaults.standard.removePersistentDomain(forName: Bundle.main.bundleIdentifier!)
        UserDefaults.standard.synchronize()
        UserDefaultModule.shared.setFCMToken(fcm_token: registerID as NSString)
    }
    
    //MARK: store & get fcm notification token
    func setFCMToken(fcm_token: NSString){
        UserDefaults.standard.set(fcm_token, forKey: "fcm_token")
    }
    func getFCMToken() -> NSString? {
        return UserDefaults.standard.value(forKey: "fcm_token") as? NSString
    }

}
