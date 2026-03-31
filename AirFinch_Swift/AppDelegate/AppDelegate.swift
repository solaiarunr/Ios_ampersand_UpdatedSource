//
//  AppDelegate.swift
//  AirFinch_Swift
//
//  Created by BTMani on 21/03/18.
//  Copyright © 2018 BTMani. All rights reserved.
//

import UIKit
import GooglePlaces
import GoogleMaps
import FBSDKLoginKit
import FBSDKShareKit
import GoogleSignIn
import Firebase
import FirebaseAuthUI
import FirebasePhoneAuthUI
import Stripe
import SafariServices
import FirebaseMessaging
import SwiftyJSON

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate, UITabBarControllerDelegate {
    
    var window: UIWindow?
    var windowWidth = CGFloat()
    var windowHeight = CGFloat()
    
    var nameArr = [String]()
    var nameArr1 = Set<String>()
    
    var tabNameArray = NSMutableArray()
    var tabImageArray = NSMutableArray()
    var HosttabNameArray = NSMutableArray()
    var HosttabImageArray = NSMutableArray()
    var tempDetailsDict = NSMutableDictionary()
    var fbUserDetailDict = NSMutableDictionary()
    var delegateUserDict  = NSMutableDictionary()
    let tabBarController = UITabBarController()
    var isGuest = true
    //var suggestionListDict = NSMutableArray()
    
    //MARK: - Fetch current location
    var locationManager = CLLocationManager()
    var currentLoc: CLLocation!
    var currentLocation: CLPlacemark?
    lazy var geocoder = CLGeocoder()
    var localLocation = ""
    var address1 = ""
    var address2 = ""
    var district = ""
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        window = UIWindow(frame: UIScreen.main.bounds)

        GMSServices.provideAPIKey(GOOGLE_API_KEY)
        GMSPlacesClient.provideAPIKey(GOOGLE_API_KEY)

        
//        GIDSignIn.sharedInstance().clientID = GOOGLE_CLIENT_KEY
        
        SocketClass.sharedInstance.connect1()
        
        /*
        if #available(iOS 15.0, *) {
            let appearance = UITabBarAppearance()
           
            appearance.configureWithDefaultBackground()
            appearance.backgroundColor = UIColor.white
            self.tabBarController.tabBar.standardAppearance = appearance
            self.tabBarController.tabBar.scrollEdgeAppearance = appearance
            //UITabBar.appearance().isTranslucent = false
        }else{
            UITabBar.appearance().tintColor = AppGreen
            UITabBar.appearance().barTintColor = UIColor.white
        }
         */
        
        
        self.languageAndCurrency()
       // SwiftGoogleTranslate.shared.selectdLanguage.language.lowercased() = "none"
        
        FirebaseApp.configure()
        self.registerForPushNotification(application)
        Messaging.messaging().delegate = self
        
        if UserDefaultModule().getCurrentUserID() == nil{
            UserDefaultModule.shared.setNewSignup(value: "false")
        }
        self.getCurrentLocation()
        return true
    }
    
    func pushToSigninPage() {
        window = UIWindow(frame: UIScreen.main.bounds)
        let homeViewController = SigninFrontPage()
        homeViewController.viewControllerType = "root"
        let nav = UINavigationController(rootViewController: homeViewController)
        window!.rootViewController = nav
        window!.makeKeyAndVisible()
    }
    
    //MARK: Register for push notification
    func registerForPushNotification(_ application: UIApplication)  {
        if #available(iOS 10.0, *) {
            // For iOS 10 display notification (sent via APNS)
            UNUserNotificationCenter.current().delegate = self
            let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
            UNUserNotificationCenter.current().requestAuthorization(
                options: authOptions,
                completionHandler: {_, _ in })
        } else {
            let settings: UIUserNotificationSettings =
                UIUserNotificationSettings(types: [.alert, .badge, .sound], categories: nil)
            application.registerUserNotificationSettings(settings)
        }
        application.registerForRemoteNotifications()
    }
    func languageAndCurrency(){
        
        if (UserDefaultModule().getAppLanguage().isEmpty)
        {
            self.setLanguage(languageName: DEFAULT_LANGUAGE)
        }
        else
        {
            let language = UserDefaultModule().getAppLanguage()
            self.setLanguage(languageName: language)
        }
    }
    
    func setLanguage(languageName: String){
        
        UserDefaultModule().setAppLanguage(language: languageName)
        Utility.shared.configureLanguage()
        
        windowWidth = (window?.frame.size.width)!
        windowHeight = (window?.frame.size.height)!
        
        print(windowWidth)
        
        self.tabNameArray.removeAllObjects()
        self.addingElementsToObjects()
//        if (UserDefaultModule().getCurrentUserID() != nil){
//            self.settingRootViewControllerFunction()
//        }
//        else{
//            setInitialViewController(initialView: SigninFrontPage())
////            setInitialViewController(initialView: BirthdaySignUp())
//        }
        self.settingRootViewControllerFunction()
        
        performSelector(inBackground: #selector(self.getUserProfileData), with: nil)
    }
    //    func sign(_ signIn: GIDSignIn!, didSignInFor user: GIDGoogleUser!,
    //              withError error: Error!) {
    //        if let error = error {
    //            print("google plus error : \(error.localizedDescription)")
    //        }
    //    }
    
    func settingRootViewControllerFunction(_ index: Int = 0){
        tabBarController.delegate = self
        
        /*
        if #available(iOS 15.0, *) {
            let appearance = UITabBarAppearance()
            
            appearance.configureWithDefaultBackground()
            appearance.backgroundColor = UIColor.white
            self.tabBarController.tabBar.standardAppearance = appearance
            self.tabBarController.tabBar.scrollEdgeAppearance = appearance
            //UITabBar.appearance().isTranslucent = false
        }else{
            UITabBar.appearance().tintColor = AppGreen
            UITabBar.appearance().barTintColor = UIColor.white
            
        }
         */
        
        UITabBar.appearance().tintColor = AppGreen
        UITabBar.appearance().barTintColor = UIColor.white
        
        tabBarController.tabBarItem.titlePositionAdjustment =  UIOffset(horizontal: 0, vertical: -4)
        
        let explorePageObj = ExploreCollectionViewController( nibName:"ExploreCollectionViewController", bundle: nil)
        
        let savedPageObj = SavedListViewController(
            nibName:"SavedListViewController",
            bundle: nil)
        
        let tripMainPageObj = TripsViewController(
            nibName:"TripsViewController",
            bundle: nil)
        let messageMainPageObj = InboxViewController(
            nibName:"InboxViewController",
            bundle: nil)
        messageMainPageObj.viewType = "guest"
        
        let tripProfilePageObj = TripProfilePage(
            nibName:"TripProfilePage",
            bundle: nil)
        
        explorePageObj.tabBarItem.tag = 0
        savedPageObj.tabBarItem.tag = 1
        tripMainPageObj.tabBarItem.tag = 2
        messageMainPageObj.tabBarItem.tag = 3
        tripProfilePageObj.tabBarItem.tag = 4
        
        
        let controllers = [explorePageObj,savedPageObj,tripMainPageObj,messageMainPageObj,tripProfilePageObj]
        tabBarController.viewControllers = controllers
        tabBarController.selectedIndex = index

        self.tarbarIconUpdates(tabBarController)
        self.isGuest = true
        setInitialViewController(initialView: tabBarController)
        if let aSize = regularVerySmall {
            UITabBarItem.appearance().setTitleTextAttributes([
                NSAttributedString.Key.font : aSize,
                NSAttributedString.Key.foregroundColor : UIColor(named: "accent") ?? UIColor.blue
            ], for: .selected)
        }
        if let aSize = regularVerySmall {
            UITabBarItem.appearance().setTitleTextAttributes([
                NSAttributedString.Key.font : aSize,
                NSAttributedString.Key.foregroundColor : UIColor(named: "black") ?? .white
            ], for: .normal)
        }
        
    }
    func setInitialViewController(initialView: UIViewController)
    {
        let homeViewController = initialView
        let nav = UINavigationController(rootViewController: homeViewController)
        self.hostTabbarSettings()
        window!.rootViewController = nav
        window!.makeKeyAndVisible()
    }
    
    func addingElementsToObjects(){
        
        tabNameArray.add(Utility().language().value(forKey: "explore") as! String)
        tabNameArray.add(Utility().language().value(forKey: "saved") as! String)
        tabNameArray.add(Utility().language().value(forKey: "trips") as! String)
        tabNameArray.add(Utility().language().value(forKey: "inbox") as! String)
        tabNameArray.add(Utility().language().value(forKey: "profile") as! String)
        
        tabImageArray.add("searchicon")
        tabImageArray.add("heart")
        tabImageArray.add("trip")
        tabImageArray.add("inbox")
        tabImageArray.add("profile_tab")
        
        print(tabNameArray)
        print(tabImageArray)
    }
    
    func settingHostTabBar()
    {
        HosttabNameArray.add("INBOX")
        HosttabNameArray.add("CALENDAR")
        HosttabNameArray.add("LISTING")
        HosttabNameArray.add("PROGRESS")
        HosttabNameArray.add("PROFILE")
        
        HosttabImageArray.add("inbox")
        HosttabImageArray.add("calendar")
        HosttabImageArray.add("listing_icon")
        HosttabImageArray.add("progress_icon")
        HosttabImageArray.add("profile_tab")
    }
    
    func hostTabbarSettings(_ index: Int = 0)
    {
        let tabBarController = UITabBarController()
        
        if let aSize = regularVerySmall {
            UITabBarItem.appearance().setTitleTextAttributes([
                NSAttributedString.Key.font : aSize,
                NSAttributedString.Key.foregroundColor : AppGreen
            ], for: .selected)
        }
        if let aSize = regularVerySmall {
            UITabBarItem.appearance().setTitleTextAttributes([
                NSAttributedString.Key.font : aSize,
                NSAttributedString.Key.foregroundColor : UIColor(named: "black") ?? .white
            ], for: .normal)
        }
        
        /*
        if #available(iOS 15.0, *) {
            let appearance = UITabBarAppearance()
            appearance.configureWithDefaultBackground()
            appearance.backgroundColor = UIColor.white
            self.tabBarController.tabBar.standardAppearance = appearance
            self.tabBarController.tabBar.scrollEdgeAppearance = appearance
            //UITabBar.appearance().isTranslucent = false
        }else{
            UITabBar.appearance().tintColor = AppGreen
            UITabBar.appearance().barTintColor = UIColor.white
        }
*/
        
        UITabBar.appearance().tintColor = AppGreen
        UITabBar.appearance().barTintColor = UIColor.white

      
        
        // [tab.tabBarItem setTitlePositionAdjustment:UIOffsetMake(0, -10)]
        tabBarController.tabBarItem.titlePositionAdjustment =  UIOffset(horizontal: 0, vertical: -4)
        let messageObj = InboxViewController(
            nibName: "InboxViewController",
            bundle: nil)
        messageObj.viewType = "host"
        messageObj.view.tag = 1
        let calendarObj = CalenderViewController(
            nibName:"CalenderViewController",
            bundle: nil)
        let listsObj = HostListViewController(
            nibName:"HostListViewController",
            bundle: nil)
        let progessObj = ProgressViewController(
            nibName:"ProgressViewController",
            bundle: nil)
        //            let hostProfilePageObj = HostFiveTab(
        //                nibName:"HostFiveTab",
        //                bundle: nil)
        let hostProfilePageObj = TripProfilePage(
            nibName:"TripProfilePage",
            bundle: nil)
        hostProfilePageObj.view.tag = 1
            
        messageObj.tabBarItem.tag = 0
        calendarObj.tabBarItem.tag = 1
        listsObj.tabBarItem.tag = 2
        progessObj.tabBarItem.tag = 3
        hostProfilePageObj.tabBarItem.tag = 4
        
        
        //        let controllers = [exploreNavi,savedPageNavi,tripPageNavi,messagePageNavi,profilePageNavi]
        let controllers = [messageObj,calendarObj,listsObj,progessObj,hostProfilePageObj]
        tabBarController.viewControllers = controllers
        tabBarController.selectedIndex = index
        tabBarController.tabBar.tintColor = UIColor(named: "accent")

        self.HosttarbarIconUpdates(tabBarController)
        let homeViewController = tabBarController
        let nav = UINavigationController(rootViewController: homeViewController)
        window!.rootViewController = nav
        window!.makeKeyAndVisible()
                
    }
    
    func tabBarController(_ tabBarController: UITabBarController, shouldSelect viewController: UIViewController) -> Bool {
        print("tabBarController.tabBarItem.tag::\(viewController.tabBarItem.tag)")
        var shouldchange = true
        if UserDefaultModule().getCurrentUserID() == nil && viewController.tabBarItem.tag != 0 {
                print("tabBarController.selectedIndex::\(tabBarController.selectedIndex)")
            window = UIWindow(frame: UIScreen.main.bounds)
            let homeViewController = SigninFrontPage()
            homeViewController.viewControllerType = "root"
            let nav = UINavigationController(rootViewController: homeViewController)
            window!.rootViewController = nav
            window!.makeKeyAndVisible()
            shouldchange = false
        }
        return shouldchange
    }
    
    func HosttarbarIconUpdates(_ tabbarController: UITabBarController?)
    {
        tabbarController?.tabBar.tintColor = UIColor(named: "accent")
        self.settingHostTabBar()
        for item: UITabBarItem in (tabbarController?.tabBar.items)! {
            item.title = (HosttabNameArray[item.tag] as? String ?? "").capitalized
            item.image = UIImage(named: "\(HosttabImageArray[item.tag])")?.withRenderingMode(.alwaysOriginal)
            item.selectedImage = UIImage(named: "\(HosttabImageArray[item.tag])")?.withRenderingMode(.alwaysTemplate)
            item.titlePositionAdjustment = UIOffset(horizontal: 0.0, vertical: -2.0)
        }
    }
    
    func tarbarIconUpdates(_ tabbarController: UITabBarController?)
    {
       // tabbarController?.tabBar.tintColor = UIColor(named: "TabbarSelectedColor")
        tabbarController?.tabBar.tintColor = UIColor(named: "AppColor")
        
        for item: UITabBarItem in (tabbarController?.tabBar.items)! {
            item.title = (tabNameArray[item.tag] as? String ?? "").capitalized
            item.image = UIImage(named: "\(tabImageArray[item.tag])")?.withRenderingMode(.alwaysOriginal)
            item.selectedImage = UIImage(named: "\(tabImageArray[item.tag])")?.withRenderingMode(.alwaysTemplate)

            item.titlePositionAdjustment = UIOffset(horizontal: 0.0, vertical: -2.0)
        }
    }
    
    func application(_ application: UIApplication, open url: URL, sourceApplication: String?, annotation: Any)-> Bool{
        if ApplicationDelegate.shared.application(application, open: url, sourceApplication: sourceApplication, annotation: annotation){
            return true
        }
        else if GIDSignIn.sharedInstance.handle(url) {

            return true
        }
        return false
    }
    
    func applicationWillResignActive(_ application: UIApplication) {
        // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
        // Use this method to pause ongoing tasks, disable timers, and invalidate graphics rendering callbacks. Games should use this method to pause the game.
    }
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        
      //  SocketClass.sharedInstance.disconnect()
        
        // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
        // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
    }
    
    func applicationWillEnterForeground(_ application: UIApplication) {
        SocketClass.sharedInstance.connect1()
        // Called as part of the transition from the background to the active state; here you can undo many of the changes made on entering the background.
    }
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previouslyr in the background, optionally refresh the user interface.
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
    }
    
    @objc func getUserProfileData()
    {
        if (UserDefaultModule().getCurrentUserID() != nil){
            let requestDict = NSMutableDictionary.init()
            requestDict.setValue(UserDefaultModule().getCurrentUserID(), forKey: "user_id")
            
            let getsearchData = CallParsingFunction()
            getsearchData.getUserProfileDetails(user_id: UserDefaultModule().getCurrentUserID()! as String, host_id: "", onSuccess:{
                response in
                print(response)
                self.delegateUserDict.removeAllObjects()
                if response.object(forKey: "result") != nil {
                    self.delegateUserDict.addEntries(from: response.object(forKey: "result") as! [AnyHashable : Any])
                    if self.delegateUserDict.object(forKey: "email_verified") as? String ?? "" == "false" {
                        UserDefaultModule.shared.setEmailVerifyStatus(isVerified: false)
                    }
                    else {
                        UserDefaultModule.shared.setEmailVerifyStatus(isVerified: true)
                    }
                
                if (self.delegateUserDict.object(forKey: "account_number") as? String ?? "" == "") || (self.delegateUserDict.object(forKey: "account_holder_name") as? String ?? "" == "") || (self.delegateUserDict.object(forKey: "bank_code") as? String ?? "" == ""){
                    UserDefaultModule.shared.setAccountVerifyStatus(isVerified: false)
                }
                else {
                    UserDefaultModule.shared.setAccountVerifyStatus(isVerified: true)
                }
                
                if (self.delegateUserDict.object(forKey: "phone_verified") as? String ?? "" == "false") {
                    UserDefaultModule.shared.setphoneVerifyStatus(isVerified: false)
                }
                else {
                    UserDefaultModule.shared.setphoneVerifyStatus(isVerified: true)
                }
                    
                if (self.delegateUserDict.object(forKey: "profile_verified") as? String ?? "" == "true") {
                    if self.delegateUserDict.object(forKey: "user_id") as? String ?? "" == UserDefaultModule().getCurrentUserID() as? String ?? ""{
                            UserDefaultModule.shared.setprofileVerifyStatus(isVerified: true)
                    }
                }
                else {
                    UserDefaultModule.shared.setprofileVerifyStatus(isVerified: false)
                }
                
                if let adress_status = self.delegateUserDict.object(forKey: "shipping_address") as? NSDictionary {
                    if adress_status.value(forKey: "address_two") as? String ?? "" == "" {
                        UserDefaultModule.shared.setaddressVerifyStatus(isVerified: false)
                    }else {
                        UserDefaultModule.shared.setaddressVerifyStatus(isVerified: true)
                    }
                    
                    
                }else {
                    UserDefaultModule.shared.setaddressVerifyStatus(isVerified: false)
                }
                    
                    print(self.delegateUserDict)
                }
                else {
                    let alertController = UIAlertController(title: "Ampersand: Rent & Share", message: response.object(forKey: "message") as? String ?? "", preferredStyle: .actionSheet)
                    let okAction = UIAlertAction(title: "OK", style: UIAlertAction.Style.default) {
                        UIAlertAction in
                        NSLog("OK Pressed")
                        self.setInitialViewController(initialView: SigninFrontPage())
                    }
                    
                    alertController.addAction(okAction)
                    self.window?.rootViewController?.present(alertController, animated: true, completion: nil)
                }
            }, onFailure: {errorResponse in
                //            Utility().stopAnimation(viewController: self)
                print(errorResponse ?? "Error")
            })
        }
    }
    
}
extension SFSafariViewController {
    override open var modalPresentationStyle: UIModalPresentationStyle {
        get { return .fullScreen}
        set { super.modalPresentationStyle = newValue }
    }
}

extension AppDelegate: UNUserNotificationCenterDelegate,MessagingDelegate {
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        print("UserInfo \(userInfo)")
        let notificationData = JSON(userInfo)
        print(" NOTIFICATION \(notificationData)")
    }
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        Messaging.messaging().apnsToken = deviceToken
        print("deviceToken::\(deviceToken)")
//        Messaging.SharedInstance.AutoInitEnabled = true
//        Auth.auth().setAPNSToken(deviceToken, type: AuthAPNSTokenType.prod)
       // Auth.auth().setAPNSToken(deviceToken, type: AuthAPNSTokenType.sandbox)
         #if DEBUG
           Auth.auth().setAPNSToken(deviceToken, type: .sandbox)
         #else
           Auth.auth().setAPNSToken(deviceToken, type: .prod)
         #endif
    }
    
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        print("Firebase Token: \(fcmToken ?? "")")
        UserDefaultModule.shared.setFCMToken(fcm_token: (fcmToken ?? "") as NSString)
        // register token for pushnotification
        if UserDefaultModule.shared.getFCMToken() != nil && (UserDefaultModule().getCurrentUserID() != nil) {
            Utility.shared.registerPushServices()
        }
//        if UserDefaultModule.shared.getFCMToken() != nil {
//            Utility.shared.registerPushServices()
//        }
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        let notificationData = JSON(notification.request.content.userInfo)
        print(" NOTIFICATION \(notificationData)")
        if let jsonData = stringToJSON(jStr: notificationData["message"].stringValue) {
            if (UIApplication.shared.keyWindow?.rootViewController as? UITabBarController) != nil {
                completionHandler(.alert)
            } else if let navigationCtrl = UIApplication.shared.keyWindow?.rootViewController as? UINavigationController {
                if let currentVC = navigationCtrl.visibleViewController as? ChatViewController {
                    if currentVC.id == "\(jsonData["id"].stringValue)" {
                    }
                    else {
                        completionHandler(.alert)
                    }
                }
                else {
                    completionHandler(.alert)
                }
            }
            else {
                completionHandler(.alert)
            }
            
            if jsonData["type"].stringValue == "profile_approved" || jsonData["type"].stringValue == "profile_declined"{
                print("type_profile:\(jsonData["type"].stringValue)")
                self.getUserProfileData()
            }
        }
        else {
            /*
            let scope = notificationData["gcm.notification.scope"].stringValue ?? ""
            print("scope_willpresent:\(scope)")
            if scope == "verification"{
                self.getUserProfileData()
            }
            */
            completionHandler(.alert)
        }
    }
    
    func stringToJSON(jStr: String) -> JSON? {
        let data = Data(jStr.utf8)
        
        do {
            // make sure this JSON is in the format we expect
            if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                // try to read out a string array
                return JSON(json)
            }
        } catch let error as NSError {
            print("Failed to load: \(error.localizedDescription)")
        }
        return nil
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        print("UserInfo \(response)")
        
        let notificationData = JSON(response.notification.request.content.userInfo)
        print("NOTIFICATION \(notificationData)")
        
        let notificationDataString = notificationData["notification_data"].stringValue
        if let notificationJSON = stringToJSON(jStr: notificationDataString) {
            
            if let innerMessageJSON = stringToJSON(jStr: notificationJSON["message"].stringValue) {
                
                let type = innerMessageJSON["type"].stringValue
                if type == "chat" {
                    let pageObj = ChatViewController()
                    pageObj.isFromPushNotification = true
                    pageObj.id = innerMessageJSON["id"].stringValue
                    pageObj.user_type = innerMessageJSON["user_type"].stringValue
                    pageObj.userName = innerMessageJSON["message"].stringValue.components(separatedBy: " sent").first ?? ""
                    pageObj.receiverImage = ""
                    
                    let nav = UINavigationController(rootViewController: pageObj)
                    self.hostTabbarSettings()
                    window!.rootViewController = nav
                    window!.makeKeyAndVisible()
                    
                } else if type == "reservation" || type == "accept" || type == "decline" || type == "cancel"  {
                    let pageObj = ReviewAndPayViewController()
                    pageObj.list_id = innerMessageJSON["list_id"].stringValue
                    pageObj.id = innerMessageJSON["id"].stringValue
                    pageObj.isFromPushNotification = true
                    pageObj.type = "inquiry"
                    
                    let nav = UINavigationController(rootViewController: pageObj)
                    self.hostTabbarSettings()
                    window!.rootViewController = nav
                    window!.makeKeyAndVisible()
                    
                } else if type == "profile_approved" || type == "profile_declined" || type == "notification" {
                    let pageObj = NotificationPage()
                    pageObj.isFromPushNotification = true
                    
                    let nav = UINavigationController(rootViewController: pageObj)
                    self.addingElementsToObjects()
                    self.settingRootViewControllerFunction()
                    window!.rootViewController = nav
                    window!.makeKeyAndVisible()
                    
                } else if type == "admin" {
                    let pageObj = NotificationPage()
                    pageObj.isFromPushNotification = true
                    
                    let nav = UINavigationController(rootViewController: pageObj)
                    self.addingElementsToObjects()
                    self.settingRootViewControllerFunction()
                    window!.rootViewController = nav
                    window!.makeKeyAndVisible()
                }else{
                    let pageObj = NotificationPage()
                    pageObj.isFromPushNotification = true
                    
                    let nav = UINavigationController(rootViewController: pageObj)
                    self.addingElementsToObjects()
                    self.settingRootViewControllerFunction()
                    window!.rootViewController = nav
                    window!.makeKeyAndVisible()
                }
            }
        } else if notificationData["gcm.notification.type"].stringValue == "admin" {
            let pageObj = NotificationPage()
            pageObj.isFromPushNotification = true
            let nav = UINavigationController(rootViewController: pageObj)
            self.addingElementsToObjects()
            self.settingRootViewControllerFunction()
            window!.rootViewController = nav
            window!.makeKeyAndVisible()
        }
    }

}


//MARK: - Fetch current location Delegate
extension AppDelegate: CLLocationManagerDelegate {
    
    func getCurrentLocation() {
        locationManager.requestWhenInUseAuthorization()
        locationManager.delegate = self
        if(CLLocationManager.authorizationStatus() == .authorizedWhenInUse ||
            CLLocationManager.authorizationStatus() == .authorizedAlways) {
            self.locationManager.startUpdatingLocation()
            currentLoc = locationManager.location
        }else {
            print("location permission not determined")
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location: CLLocation = manager.location else { return }
        fetchCityAndCountry(from: location) { city, country, error in
            guard let city = city, let country = country, error == nil else { return }
            print(city + ", " + country)
            print("self.localLocation:\(self.localLocation)")
            self.locationManager.stopUpdatingLocation()
        }
    }
    func fetchCityAndCountry(from location: CLLocation, completion: @escaping (_ city: String?, _ country:  String?, _ error: Error?) -> ()) {
        CLGeocoder().reverseGeocodeLocation(location) { placemarks, error in
            if let placeMarker = placemarks?.first {
                self.currentLocation = placeMarker
                self.address1 = placeMarker.thoroughfare ?? "unknown"
                self.address2 = placeMarker.subThoroughfare ?? "unknown"
                self.district = placeMarker.locality ?? "unknown"
                
                if self.address2 != "unknown" && self.address1 != "unknown"{
                    self.localLocation = (self.address2 + "," + self.address1 + "," + self.district)
                }else if self.address1 != "unknown"{
                    self.localLocation = (self.address1 + "," + self.district)
                }else if self.district != "unknown"{
                    self.localLocation = self.district
                }else{
                    self.localLocation = ""
                }
                //MARK: - locationTF.text value assigning
               // self.locationTF.text =  self.localLocation
                //self.addressTypeBtn.setTitle("Home", for: .normal)
                //self.addressBtn.setTitle(self.localLocation, for: .normal)
                
                //printing all stuffs here
                print("name:", placeMarker.name ?? "unknown")
                print("address1:", placeMarker.thoroughfare ?? "unknown")
                print("address2:", placeMarker.subThoroughfare ?? "unknown")
                print("neighborhood:", placeMarker.subLocality ?? "unknown")
                print("city:", placeMarker.locality ?? "unknown")
                print("state:", placeMarker.administrativeArea ?? "unknown")
                print("subAdministrativeArea:", placeMarker.subAdministrativeArea ?? "unknown")
                print("zip code:", placeMarker.postalCode ?? "unknown")
                print("country:", placeMarker.country ?? "unknown", terminator: "\n\n")
                print("isoCountryCode:", placeMarker.isoCountryCode ?? "unknown")
                print("region identifier:", placeMarker.region?.identifier ?? "unknown")
                print("timezone:", placeMarker.timeZone ?? "unknown", terminator:"\n\n")
                
                self.currentLoc = location
                if self.currentLoc != nil {
                    print("self.currentLoc lat & lon:\(self.currentLoc.coordinate.latitude) \(self.currentLoc.coordinate.longitude)")
                    print(location.coordinate.longitude)
                    UserDefaultModule().setlocallat(locallat: self.currentLoc.coordinate.latitude)
                    UserDefaultModule().setlocallon(locallon: self.currentLoc.coordinate.longitude)
                }
                else {
                    // MARK: Location based personalization

                }
                
            }else {
                
            }
            completion(placemarks?.first?.locality,
                       placemarks?.first?.country,
                       error)
        }
    }
    // authorization status
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
            switch status {
            case CLAuthorizationStatus.restricted:
                self.showalert()
                break
            case CLAuthorizationStatus.denied:
                self.showalert()
                break
            case CLAuthorizationStatus.notDetermined:
//                self.showalert()
                break
            default:
                locationManager.startUpdatingLocation()
        }
    }
    
    func showalert(){
        let alert = UIAlertController(title: "Ampersand: Rent & Share", message: "Please enble the location permission.", preferredStyle: UIAlertController.Style.alert)
        alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: {_ in
            guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else {
                        return
                    }
            if UIApplication.shared.canOpenURL(settingsUrl) {
                        UIApplication.shared.open(settingsUrl, completionHandler: { (success) in
                            print("Settings opened: \(success)") // Prints true
                        })
                    }
        }))
        self.window?.rootViewController?.present(alert, animated: true)
    }
}
