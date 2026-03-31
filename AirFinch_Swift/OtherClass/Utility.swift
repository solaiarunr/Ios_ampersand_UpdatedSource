//
//  Utility.swift
//  AirFinch_Swift
//
//  Created by BTMani on 22/03/18.
//  Copyright © 2018 BTMani. All rights reserved.
//

import UIKit
import SystemConfiguration
import NVActivityIndicatorView

let FULL_WIDTH = UIScreen.main.bounds.width
let FULL_HEIGHT = UIScreen.main.bounds.height

let AppGreen = UIColor(red: 14.0 / 255.0, green: 188.0 / 255.0, blue: 247.0 / 255.0, alpha: 1)

let CURRENT_LOCATION = "India"

var indicatorView = NVActivityIndicatorView.init(frame: CGRect(x:FULL_WIDTH/2-30,y:FULL_HEIGHT/2-30,width:60,height:60), type: NVActivityIndicatorType.ballPulse, color: AppGreen, padding: 50)
let bottomErrorAlertView = UIView.init(frame: CGRect(x: 0, y: FULL_HEIGHT-100, width: FULL_WIDTH, height: 100))

let ButtonIndicatorView = NVActivityIndicatorView.init(frame: CGRect(x:25,y:0,width:50,height:50), type: NVActivityIndicatorType.ballPulse, color: UIColor.white, padding: 40)

let BoldCondesedFontName = "CircularAirProCondensedBold"
let boldFontName = "CircularAirPro-Bold"
let regularFontName = "CircularAirPro-Book"
let lightFontName = "CircularAirPro-Light"

//semi-bold
let boldLargeFont = UIFont(name: boldFontName, size: 32.0)
let semiBold22 = UIFont(name: boldFontName, size: 22.0)
let titleFont = UIFont(name: boldFontName, size: 27.0)
let fontsemi25 = UIFont(name: boldFontName, size: 25.0)
let tableHeaderFont = UIFont(name: boldFontName, size: 20.0)
let largeFont = UIFont(name: boldFontName, size: 17.0)
let fontsemi16 = UIFont(name: boldFontName, size: 16.0)
let headerFont = UIFont(name: boldFontName, size: 15.0)
let smallFont = UIFont(name: boldFontName, size: 12.0)
//regular
let regular22 = UIFont(name: regularFontName, size: 22.0)
let regularFont = UIFont(name: regularFontName, size: 15.0)
let regular17 = UIFont(name: regularFontName, size: 17.0)
let regularVerySmall = UIFont(name: regularFontName, size: 10.0)
let fontRegular18 = UIFont(name: regularFontName, size: 18.0)
let fontRegular = UIFont(name: regularFontName, size: 20.0)
let fontRegular16 = UIFont(name: regularFontName, size: 16.0)
let regular14 = UIFont(name: regularFontName, size: 14.0)
let fontRegular13 = UIFont(name: regularFontName, size: 13.0)
let fontRegular12 = UIFont(name: regularFontName, size: 12.0)
let fontRegular11 = UIFont(name: regularFontName, size: 9.0)
//medium
let WebViewFont = "CircularAirPro-Book"
//Light
let light12 = UIFont(name: lightFontName, size: 12.0)


class Utility: NSObject {
    
    static let shared = Utility()
    
    
    func checkEmptyWithString(value:String) -> Bool {
           if  (value == "") || (value == "NULL") || (value == "(null)") || (value == "<null>") || (value == "Json Error")  || (value.isEmpty) ||  value.trimmingCharacters(in: .whitespaces).isEmpty || value.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines).isEmpty  {
               return true
           }
           return false
       }
    

    func configureLanguage(){
        if let Path = Bundle.main.path(forResource: UserDefaultModule.shared.getAppLanguage().capitalized, ofType: "json"){
            do{
                let data = try Data(contentsOf: URL(fileURLWithPath: Path), options: .mappedIfSafe)
                let jsonResult = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves)
                if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
                    UIView.appearance().semanticContentAttribute = .forceRightToLeft
                    UITabBar.appearance().semanticContentAttribute = .forceLeftToRight
                }
                else {
                    UIView.appearance().semanticContentAttribute = .forceLeftToRight
                    UITabBar.appearance().semanticContentAttribute = .forceLeftToRight
                }
                self.setDefaultLanguage(LanguageDict: jsonResult as! NSDictionary)
            }catch{
                // handle error
                print(error)
            }
        }
    }
    //regisert for push services
    func registerPushServices()  {
        var DEVICE_MODE = "0"
        #if DEBUG
        DEVICE_MODE = "0"  //Developement
        #else
        DEVICE_MODE = "1"  //Production
        #endif
        
        let parameter: [String: Any] = ["device_token":UserDefaultModule.shared.getFCMToken()! as String, "device_type":"0", "device_id": UIDevice.current.identifierForVendor!.uuidString, "device_mode":DEVICE_MODE, "user_id": UserDefaultModule().getCurrentUserID()! as String]
        
            ParsingFunction().postDataCall(subURl: API_ADD_DEVICE_ID, params: parameter, onSuccess: { (result) in
                print(result)
            }) { (error) in
                print(error?.localizedDescription ?? "")
            }
    }
    
    func pushLogoutService()  {
        let parameter: [String: Any] = ["device_id": UIDevice.current.identifierForVendor!.uuidString]
        
            ParsingFunction().postDataCall(subURl: API_SIGN_OUT, params: parameter, onSuccess: { (result) in
                print(result)
            }) { (error) in
                print(error?.localizedDescription ?? "")
            }
    }

    func setDefaultLanguage(LanguageDict:NSDictionary){
        print(LanguageDict)
        UserDefaults.standard.set(LanguageDict, forKey: "app_language")
    }
    func language() -> NSDictionary{
        if let language = UserDefaults.standard.value(forKey: "app_language") as? NSDictionary {
            return language
        }
        else {
             
            UserDefaultModule().setAppLanguage(language: DEFAULT_LANGUAGE)
            Utility.shared.configureLanguage()
            return self.language()
        }
    }
    
    //MARK: Network rechability
    func isConnectedToNetwork() -> Bool {
        var zeroAddress = sockaddr_in(sin_len: 0, sin_family: 0, sin_port: 0, sin_addr: in_addr(s_addr: 0), sin_zero: (0, 0, 0, 0, 0, 0, 0, 0))
        zeroAddress.sin_len = UInt8(MemoryLayout.size(ofValue: zeroAddress))
        zeroAddress.sin_family = sa_family_t(AF_INET)
        
        let defaultRouteReachability = withUnsafePointer(to: &zeroAddress) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {zeroSockAddress in
                SCNetworkReachabilityCreateWithAddress(nil, zeroSockAddress)
            }
        }
        var flags: SCNetworkReachabilityFlags = SCNetworkReachabilityFlags(rawValue: 0)
        if SCNetworkReachabilityGetFlags(defaultRouteReachability!, &flags) == false {
            return false
        }
        
        // Working for Cellular and WIFIIIIIIIIIII
        let isReachable = (flags.rawValue & UInt32(kSCNetworkFlagsReachable)) != 0
        let needsConnection = (flags.rawValue & UInt32(kSCNetworkFlagsConnectionRequired)) != 0
        let ret = (isReachable && !needsConnection)
        return ret
        
    }
    
    func unixTimeStamptoDate(timeStamp:String) -> String
    {
//        let timeStampValue = NumberFormatter().number(from: timeStamp)?.doubleValue
        
        let timeStampValue = Double(timeStamp)
        
        //to convert in regular format
        let stampdate = Date(timeIntervalSince1970: timeStampValue!)
        let dateFormatterGet = DateFormatter()
        dateFormatterGet.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        // to convert from regular format to required format
        let dateFormatterPrint = DateFormatter()
        dateFormatterPrint.dateFormat = "MMM dd,yyyy"
        
        let stampDateStr = dateFormatterGet.string(from: stampdate)
        
        let date: NSDate? = dateFormatterGet.date(from: stampDateStr) as NSDate?
        
        //converting the date to string in required format
        let finalDate = dateFormatterPrint.string(from: date! as Date)
        
        return finalDate
    }
    func timeStampWithDateFormat(timeStamp: String, dateFormat: String) -> String {
        /*
        //old before "time_region"
        let timeStampValue = Double(timeStamp)
        //to convert in regular format
        let stampdate = Date(timeIntervalSince1970: timeStampValue!)
        let dateFormatterGet = DateFormatter()
        dateFormatterGet.timeZone = TimeZone(abbreviation: "GMT+0:00")
        dateFormatterGet.dateFormat = dateFormat
        let finalDate = dateFormatterGet.string(from: stampdate)
        return finalDate
        */
        let timeStampValue = Double(timeStamp)
        //to convert in regular format
        let stampdate = Date(timeIntervalSince1970: timeStampValue!)
        let dateFormatterGet = DateFormatter()
        dateFormatterGet.timeZone = TimeZone.current
        dateFormatterGet.dateFormat = dateFormat
        let finalDate = dateFormatterGet.string(from: stampdate)
        return finalDate
    }
    
    func getTimeAgo(millis: Double, currentMills: Double) -> String {
        let utilityLang = Utility().language()
        let diff = currentMills - millis
        var suffix = utilityLang.value(forKey: "time_ago_suffix") as? String ?? ""
        let seconds = abs(diff)
        let minutes = seconds / 60
        let hours = minutes / 60
        let days = hours / 24
        let years = days / 365
        var words = ""
        if(diff<60){
            suffix = ""
            words = utilityLang.value(forKey: "time_ago_seconds") as? String ?? ""
        } else if (diff>60 && diff<3600){
            words = "\(Int(minutes))" + (utilityLang.value(forKey: "time_ago_minutes") as? String ?? "")
        } else if(diff>3600 && diff < 7200) {
            words = utilityLang.value(forKey: "time_ago_hour") as? String ?? ""
        } else if(diff>7200 && diff < 86400){
            words = "\(Int(hours))" + (utilityLang.value(forKey: "time_ago_hours") as? String ?? "")
        }  else if(diff>86400 && diff < 172800){
            words = utilityLang.value(forKey: "time_ago_day") as? String ?? ""
        }  else if(diff>172800 && diff < 2592000){
            words = "\(Int(days))" + (utilityLang.value(forKey: "time_ago_days") as? String ?? "")
        }  else if(diff>2592000 && diff < 5184000){
            words = utilityLang.value(forKey: "time_ago_month") as? String ?? ""
        } else if(diff>5184000 && diff < 31536000){
            words = "\(Int(diff/172800))" + (utilityLang.value(forKey: "time_ago_months") as? String ?? "")
        } else if(diff>31536000 && diff < 63072000){
            words = utilityLang.value(forKey: "time_ago_year") as? String ?? ""
        } else {
            words = "\(Int(years))" + (utilityLang.value(forKey: "time_ago_years") as? String ?? "")
        }
        
        return "\(words) \(suffix)"
    }
    
    @objc func ErrorAlertClose (_ sender: UIButton!)
    {
        UIView.animate(withDuration: 0.2, animations: {
            bottomErrorAlertView.frame = CGRect(x: 0, y: FULL_HEIGHT+100, width: FULL_WIDTH, height: 100)
        })
    }
    
    //MARK: Indicator view
    func setIndicatorView(x: CGFloat, y: CGFloat) -> UIView{
        indicatorView = NVActivityIndicatorView.init(frame: CGRect(x:x,y:y,width:60,height:60), type: NVActivityIndicatorType.ballPulse, color: AppGreen, padding: 50)
        return indicatorView
    }
    
    //MARK: start and stop loader
    func startAnimation(viewController:UIViewController) {
        indicatorView.startAnimating()
        UIApplication.shared.keyWindow?.rootViewController?.view.isUserInteractionEnabled = false
        viewController.view.isUserInteractionEnabled =  false
    }
    func stopAnimation(viewController:UIViewController)
    {
        DispatchQueue.main.async {
            indicatorView.stopAnimating()
            UIApplication.shared.keyWindow?.rootViewController?.view.isUserInteractionEnabled = true
            viewController.view.isUserInteractionEnabled =  true
        }
    }
    
    func startButtonAnimation(viewController:UIViewController) {
        ButtonIndicatorView.startAnimating()
        UIApplication.shared.keyWindow?.rootViewController?.view.isUserInteractionEnabled = false
        viewController.view.isUserInteractionEnabled =  false
    }
    func stopButtonAnimation(viewController:UIViewController)
    {
        ButtonIndicatorView.stopAnimating()
        UIApplication.shared.keyWindow?.rootViewController?.view.isUserInteractionEnabled = true
        viewController.view.isUserInteractionEnabled =  true
    }
    func nullToNil(value : AnyObject?) -> String? {
        if value is NSNull {
            return "nil"
        } else {
            return "\(value!)"
        }
    }
    
    func heightForView(text:String, font:UIFont, width:CGFloat) -> CGFloat{
        let label:UILabel = UILabel(frame: CGRect(x: 0, y: 0, width: width, height: CGFloat.greatestFiniteMagnitude))
        label.numberOfLines = 0
        label.lineBreakMode = NSLineBreakMode.byWordWrapping
        label.font = font
        label.text = text
        label.sizeToFit()
        
        return label.frame.height
    }
    
    func loadImageFromCell(imgStr: String, imgViewNam: UIImageView){
        imgViewNam.sd_setImage(with: URL(string: imgStr), placeholderImage: UIImage(named: ""))
    }
    func getTodayString() -> String{
        
        let date = Date()
        let calender = Calendar.current
        let components = calender.dateComponents([.hour,.minute], from: date)
        let hour = components.hour
        let minute = components.minute
        
        let today_string = String(hour!)  + ":" + String(minute!)
        
        return today_string
        
    }
    func getCurrentMonth() -> String{
        let now = Date()
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "LLLL"
        let nameOfMonth = dateFormatter.string(from: now)
        return nameOfMonth
    }
    
    
    static var calendar: Calendar {
        get {
            var c = Calendar.current
            //before "time_region"
           // c.timeZone = TimeZone(abbreviation: "GMT")!
            c.timeZone = TimeZone.current
            return c
        }
    }
}

extension UINavigationController {
    func customNavigationBarView(title: String, fColor: String, fontName: UIFont?, vc: UIViewController) {
        vc.title = title
        self.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: fontName ?? UIFont.systemFont(ofSize: 17), NSAttributedString.Key.foregroundColor: UIColor(named: fColor) ?? .black]
    }
    func NavigationBarWithBackButtonAndTitle(title: String, fColor: String, fontName: UIFont?, imageName: String?, isLeft: Bool, vc: UIViewController, transparantView: Bool) {
        let barButton = UIButton(frame: CGRect(x: 0, y: 0, width: 20, height: 40))
        barButton.addTarget(self, action: #selector(barButtonAct(_:)), for: .touchUpInside)
        barButton.imageEdgeInsets = UIEdgeInsets(top: 5, left: 0, bottom: 5, right: 0)
        barButton.setImage(UIImage(named: imageName ?? "back"), for: .normal)
        barButton.tintColor = UIColor(named: fColor)
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
            barButton.transform = CGAffineTransform(rotationAngle: CGFloat.pi)
        }
        let barButton1 = UIButton(frame: CGRect(x: 15, y: 0, width: 200, height: 30))
        barButton1.titleEdgeInsets = UIEdgeInsets(top: 0, left: 10, bottom: 0, right: 0)
        barButton1.titleLabel?.lineBreakMode = .byWordWrapping
        barButton1.titleLabel?.font = fontName ?? UIFont.systemFont(ofSize: 14)
        barButton1.contentHorizontalAlignment = .leading
        barButton1.setTitleColor(UIColor(named: fColor) ?? .white, for: .normal)
        barButton1.setTitle(title, for: .normal)

        barButton.tag = 0
        
        vc.navigationItem.leftBarButtonItems = [UIBarButtonItem(customView: barButton), UIBarButtonItem(customView: barButton1)]

        self.updateTransparantBackGround(transparantView, vc: vc)

    }
    func customRightBarButtonView(title: String, fColor: String, fontName: UIFont?, imageName: String?, isLeft: Bool, vc: UIViewController, transparantView: Bool) {
        let barButton = UIButton(frame: CGRect(x: 0, y: 0, width: 30, height: 30))
        barButton.addTarget(self, action: #selector(barButtonAct(_:)), for: .touchUpInside)
        
        if (imageName != "" && imageName != nil){
            barButton.setImage(UIImage(named: imageName ?? "back"), for: .normal)

            barButton.tintColor = UIColor(named: fColor)
        }
        else {
            barButton.titleLabel?.font = fontName ?? UIFont.systemFont(ofSize: 14)
            barButton.contentHorizontalAlignment = .trailing
            barButton.setTitleColor(UIColor(named: fColor) ?? .white, for: .normal)
            barButton.setTitle(title, for: .normal)
        }
        // Mentioned Right Or Left Button
        if isLeft {
            barButton.tag = 0
            vc.navigationItem.leftBarButtonItem = UIBarButtonItem(customView: barButton)
            if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
                barButton.transform = CGAffineTransform(rotationAngle: CGFloat.pi)
                
            }
        }
        else {
            barButton.tag = 1
            vc.navigationItem.rightBarButtonItem = UIBarButtonItem(customView: barButton)
        }
        self.updateTransparantBackGround(transparantView, vc: vc)
    }
    func updateTransparantBackGround(_ transparantView: Bool, vc: UIViewController) {
            // Transparant Background
            if #available(iOS 15, *) {
                if transparantView {
                    let appearance = UINavigationBarAppearance()
                    appearance.configureWithTransparentBackground()
                    UINavigationBar.appearance().isTranslucent = true
                    vc.navigationController?.navigationBar.isTranslucent = true
                    vc.navigationController?.navigationBar.standardAppearance = appearance
                    vc.navigationController?.navigationBar.scrollEdgeAppearance = appearance
                    vc.navigationController?.navigationBar.setBackgroundImage(UIImage(), for: UIBarMetrics.default)
                    vc.navigationController?.navigationBar.shadowImage = UIImage()
                    vc.navigationController?.navigationBar.tintColor = AppGreen
                    vc.navigationController?.navigationBar.backgroundColor = AppGreen
                }
                else {
                    let appearance = UINavigationBarAppearance()
                    appearance.configureWithOpaqueBackground()
                    UINavigationBar.appearance().isTranslucent = true
                    vc.navigationController?.navigationBar.isTranslucent = true
                    vc.navigationController?.navigationBar.standardAppearance = appearance
                    vc.navigationController?.navigationBar.scrollEdgeAppearance = appearance
                    vc.navigationController?.navigationBar.setBackgroundImage(UIImage(), for: UIBarMetrics.default)
                    vc.navigationController?.navigationBar.shadowImage = UIImage()
                    vc.navigationController?.navigationBar.tintColor = .white
                    vc.navigationController?.navigationBar.backgroundColor = .white
                    vc.navigationController?.navigationBar.layer.shadowOffset = CGSize.init(width: 0.5, height: 0.5)
                    vc.navigationController?.navigationBar.layer.shadowRadius = 2.0
                    vc.navigationController?.navigationBar.layer.shadowOpacity = 0.2
                    vc.navigationController?.navigationBar.layer.shadowColor = (UIColor(named: "primary_text") ?? .white).cgColor
                }
                vc.navigationController?.setNeedsStatusBarAppearanceUpdate()
            }
            else {
                if transparantView {
                    vc.navigationController?.navigationBar.setBackgroundImage(UIImage(), for: UIBarMetrics.default)
                    vc.navigationController?.navigationBar.shadowImage = UIImage()
                    vc.navigationController?.navigationBar.tintColor = AppGreen
                    vc.navigationController?.navigationBar.tintColor = AppGreen
                    
                    vc.navigationController?.navigationBar.isTranslucent = true
                }
                else {
                    vc.navigationController?.navigationBar.setBackgroundImage(UIImage(), for: UIBarMetrics.default)
                    vc.navigationController?.navigationBar.shadowImage = UIImage()
                    vc.navigationController?.navigationBar.layer.shadowColor = (UIColor(named: "primary_text") ?? .white).cgColor
                    vc.navigationController?.navigationBar.layer.shadowOffset = CGSize.init(width: 0.5, height: 0.5)
                    vc.navigationController?.navigationBar.layer.shadowRadius = 2.0
                    vc.navigationController?.navigationBar.layer.shadowOpacity = 0.2
                }
            }

        }

    @objc func barButtonAct(_ sender: UIButton) {
        let imageDataDict:[String: Int] = ["isLeft": sender.tag]
        NotificationCenter.default.post(name: Notification.Name("BarButtonAction"), object: nil, userInfo: imageDataDict)
    }
    open override var preferredStatusBarStyle: UIStatusBarStyle {
       return topViewController?.preferredStatusBarStyle ?? .default
    }
    static var calendar: Calendar {
        get {
            var c = Calendar.current
           // c.timeZone = TimeZone(abbreviation: "GMT")!
            c.timeZone = TimeZone.current
            return c
        }
    }
}
