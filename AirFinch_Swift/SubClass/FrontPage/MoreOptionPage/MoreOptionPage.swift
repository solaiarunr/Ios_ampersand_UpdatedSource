//
//  MoreOptionPage.swift
//  AirFinch_Swift
//
//  Created by HTS-SERVICETEAM on 17/01/19.
//  Copyright © 2019 BTMani. All rights reserved.
//

import UIKit
import FBSDKCoreKit
import FBSDKLoginKit
import GoogleSignIn
import AuthenticationServices
import FirebaseAuthUI
import FirebasePhoneAuthUI
import PhoneNumberKit

class MoreOptionPage: UIViewController {

    @IBOutlet weak var appleLoginButton: UIButton!
    @IBOutlet weak var facebookBtn: UIButton!
    @IBOutlet weak var GmailBtn: UIButton!
    @IBOutlet weak var CreateBtn: UIButton!
    
    // mobile login start
    @IBOutlet weak var mobileBtn: UIButton!
    let child = SpinnerViewController()
    // mobile login end
    var delegate = UIApplication.shared.delegate as! AppDelegate
    var signUpType = String()
    var image = String()
    
    // mobile login start
    let authUI = FUIAuth.defaultAuthUI()
    // mobile login end
    override func viewDidLoad() {
        super.viewDidLoad()
                // Do any additional setup after loading the view.
        
        self.view.backgroundColor = AppGreen
                
        facebookBtn.backgroundColor = UIColor.white
        facebookBtn.setTitle("Facebook", for: .normal)
        facebookBtn.contentVerticalAlignment = .center
        facebookBtn.layer.cornerRadius = facebookBtn.frame.height/2
//        facebookBtn.contentHorizontalAlignment = .center
        facebookBtn.setTitleColor(AppGreen, for: .normal)
        facebookBtn.layer.borderColor = AppGreen.cgColor
        facebookBtn.titleLabel?.font = fontRegular
        
        // Mobile login start
        mobileBtn.backgroundColor = UIColor.white
        mobileBtn.setTitle("Mobile", for: .normal)
        mobileBtn.contentVerticalAlignment = .center
        mobileBtn.layer.cornerRadius = facebookBtn.frame.height/2
//        facebookBtn.contentHorizontalAlignment = .center
        mobileBtn.setTitleColor(AppGreen, for: .normal)
        mobileBtn.layer.borderColor = AppGreen.cgColor
        mobileBtn.titleLabel?.font = fontRegular
        // mobile login end
        
        
        self.mobileBtn.isHidden = true
         
        
        GmailBtn.backgroundColor = UIColor.white
        GmailBtn.setTitle("Google", for: .normal)
        GmailBtn.contentVerticalAlignment = .center
        GmailBtn.layer.cornerRadius = GmailBtn.frame.height/2
//        GmailBtn.contentHorizontalAlignment = .center
        GmailBtn.setTitleColor(AppGreen, for: .normal)
        GmailBtn.layer.borderColor = AppGreen.cgColor
        GmailBtn.titleLabel?.font = fontRegular
        
        self.facebookBtn.isHidden = true

        CreateBtn.backgroundColor = UIColor.clear
        CreateBtn.setTitleColor(UIColor(named: "divider") ?? .white, for: .normal)
        CreateBtn.setTitle("Create Account", for: .normal)
        CreateBtn.contentVerticalAlignment = .center
        CreateBtn.layer.cornerRadius = CreateBtn.frame.height/2
        CreateBtn.layer.borderWidth = 1.0
        CreateBtn.layer.borderColor = (UIColor(named: "divider") ?? .white).cgColor
        CreateBtn.titleLabel?.font = fontRegular
        self.appleLoginButton.config(color: UIColor(named: "White") ?? .white, font: fontRegular, align: .center, title: "signin_with_apple")
        self.appleLoginButton.backgroundColor = UIColor(named: "transparent") ?? .white
        self.appleLoginButton.cornerRoundRadius()
        let BackImg = UIImageView()
        BackImg.frame = CGRect(x: 0, y: 0, width: 20, height: 15)
        if #available(iOS 13.0, *) {
            self.appleLoginButton.isHidden = false
        }
        else {
            self.appleLoginButton.isHidden = true
        }
        // Mobile login start
        
        let providers: [FUIAuthProvider] = [
            FUIPhoneAuth(authUI:FUIAuth.defaultAuthUI()!),
        ]
        self.authUI?.providers = providers
        self.authUI?.delegate = self
        
        // mobile login end
    }
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return UIStatusBarStyle.lightContent
    }
    override func viewDidAppear(_ animated: Bool) {
        self.navigationController?.customRightBarButtonView(title: "", fColor: "White", fontName: fontRegular16, imageName: "back", isLeft: true, vc: self, transparantView: true)

        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)

    }
    override func viewDidDisappear(_ animated: Bool) {

        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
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
    func getFBUserData() {
//        if((AccessToken.current) != nil){
//            print("enter into the getFBUserData function")
//            GraphRequest(graphPath: "me", parameters: ["fields": "id, name, picture.type(large), email"]).start(completionHandler: { (connection, result, error) -> Void in
//                print("FaceBook Details \(result!)")
//                if (error == nil){
//                    print("FaceBook Details \(result!)")
//                    let dict = result as! NSDictionary
//                    print(dict)
//                    self.delegate.fbUserDetailDict = dict.mutableCopy() as! NSMutableDictionary
//                    //                    self.full_nameTf.text = (dict.value(forKey: "name") as? String)
//                    //                    self.emailTf.text = (dict.value(forKey: "email") as? String)
//                    let FBId = "\(dict.value(forKey: "id")!)"
//                    let IdUrl = ("https://graph.facebook.com/\(FBId))/picture?width=9999")
//                    self.image = (IdUrl.addingPercentEncoding(withAllowedCharacters: NSCharacterSet.urlQueryAllowed))!
//                    print(self.image)
//                    self.signUpType = "facebook"
//                    var name = String()
//                    name = "\(dict.value(forKey: "name")!)"
//                    let nameArray = name.components(separatedBy: " ")
//                    let callParsObj = CallParsingFunction()
//                    callParsObj.socialLogin(id: "\(dict.value(forKey: "id")!)", email: "\(dict.value(forKey: "email")!)", first_name: "\(nameArray[0])", last_name: "\(nameArray.count > 1 ? nameArray[1] : "")", image_url: "\(((dict.value(forKey: "picture") as! NSDictionary).value(forKey: "data") as! NSDictionary).value(forKey: "url")!)", type: "\(self.signUpType)", onSuccess: {response in
//                        print(response)
//                        let status : String = "\(response.value(forKey: "status")!)"
//                        if (status == "true"){
//                            let dict : NSDictionary = response.value(forKey: "result") as! NSDictionary
//                            UserDefaultModule.shared.setLoginData(dict)
//                            UserDefaults.standard.set("\(dict.value(forKey: "user_id")!)", forKey: "user_id")
//                            self.delegate.languageAndCurrency()
//                            Utility.shared.registerPushServices()
//                        }
//                    }, onFailure:{ errorResponse in
//                        print(errorResponse!)
//                    })
//                }else{
//                    print(error!)
//                }
//            })
//        }
    }

    @IBAction func navigationBtnTapped(_ sender: Any) {
        self.navigationController?.dismiss(animated: true, completion: nil)
    }
    
    @IBAction func mobileBtnTapped(_ sender: Any) {
        
        // mobile login start
        UINavigationBar.appearance().tintColor = UIColor(named: "whitecolor")
        let phoneProvider = FUIAuth.defaultAuthUI()?.providers.first as! FUIPhoneAuth
        phoneProvider.signIn(withPresenting: self, phoneNumber: nil)
        // mobile login end
        
    }
    
    @IBAction func facebookBtnTapped(_ sender: Any) {
        let loginManagerobj = LoginManager()
        
        if let accessToken = AccessToken.current {
            print("Access Token: \(accessToken.tokenString)")
            self.getFBUserData()
        } else {
            // Start the login process
            loginManagerobj.logIn(permissions: ["public_profile", "email"], from: self) { result, error in
                if let error = error {
                    print("Login failed with error: \(error.localizedDescription)")
                    return
                }
                
                guard let result = result else {
                    print("Unexpected error: result is nil")
                    return
                }
                
                if result.isCancelled {
                    print("Login was cancelled by the user.")
                } else if let tokenString = result.token?.tokenString {
                    print("Successfully logged in! Token: \(tokenString)")
                    print("Granted permissions: \(result.grantedPermissions)")
                    print("Declined permissions: \(result.declinedPermissions)")
                    
                    if result.declinedPermissions.contains("email") {
                        print("Email permission not granted. Logging out.")
                        DispatchQueue.main.async {
                            loginManagerobj.logOut()
                        }
                    } else {
                        print("Fetching user data...")
                        self.getFBUserData()
                    }
                }
            }
        }
    }
    @IBAction func googleBtnTapped(_ sender: Any) {
        let signInConfig = GIDConfiguration.init(clientID: GOOGLE_CLIENT_KEY)
        GIDSignIn.sharedInstance.signIn(with: signInConfig, presenting: self) { user, error in
            guard error == nil else {
                Utility.shared.stopAnimation(viewController: self)
                return
            }
            guard let user = user else {
                Utility.shared.stopAnimation(viewController: self)
                return
            }
            let name: String = "\(user.profile?.name ?? "")"
            let nameArray = name.components(separatedBy: " ")
            print("User-->\(nameArray.count)")
            var LastName: String? = ""
            if (nameArray.count >= 2){
                LastName = nameArray[1]
            }
            if (user.profile?.hasImage ?? false){
                self.image = user.profile?.imageURL(withDimension: 250)!.absoluteString ?? ""
                print(self.image)
            }else{
                self.image = ""
            }
            _ = user.profile?.imageURL(withDimension: 320)
            let pageObj = CallParsingFunction()
            pageObj.socialLogin(id: "\(user.userID!)", email: user.profile?.email ?? "", first_name: "\(nameArray[0])", last_name: "\(LastName ?? "")", image_url: self.image, type: self.signUpType, onSuccess: {response in
                print(response)
                let status : String = "\(response.value(forKey: "status")!)"
                if (status == "true"){
                    let dict : NSDictionary = response.value(forKey: "result") as! NSDictionary
                    UserDefaultModule.shared.setLoginData(dict)
                    UserDefaults.standard.set("\(dict.value(forKey: "user_id")!)", forKey: "user_id")
                    self.delegate.languageAndCurrency()
                    Utility.shared.registerPushServices()
                }
            }, onFailure: {errorResponse in
                print(errorResponse!)
            })
            // If sign in succeeded, display the app's main content View.
        }
    }

    @IBAction func createAccountBtnTapped(_ sender: Any) {
        let pageObj = NameSignUpPage()
        pageObj.modalPresentationStyle = .fullScreen
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
    

    @IBAction func appleLoginButtonAct(_ sender: UIButton) {
        if #available(iOS 13.0, *) {
            let appleIDProvider = ASAuthorizationAppleIDProvider()
            let request = appleIDProvider.createRequest()

            request.requestedScopes = [.fullName, .email]

            let authorizationController = ASAuthorizationController(authorizationRequests: [request])

            authorizationController.delegate = self

            authorizationController.presentationContextProvider = self

            authorizationController.performRequests()
        } else {
            // Fallback on earlier versions
        }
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
@available(iOS 13.0, *)
extension MoreOptionPage: ASAuthorizationControllerDelegate {

     // ASAuthorizationControllerDelegate function for authorization failed
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {

        print(error.localizedDescription)

    }

       // ASAuthorizationControllerDelegate function for successful authorization

    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        
        if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
            
            // Create an account as per your requirement
            
            let appleId = appleIDCredential.user
            
            
            let appleUserLastName = appleIDCredential.fullName?.familyName
            
            let appleUserEmail = appleIDCredential.email
            var userData = UserDefaultModule.shared.getAppleLoginData()
            if appleUserEmail != "" {
                userData.email = appleUserEmail ?? ""
                userData.first_name = appleIDCredential.fullName?.givenName ?? ""
                userData.last_name = appleIDCredential.fullName?.familyName ?? ""
                userData.user_id = appleId
            }
            else {
                userData.user_id = appleId
            }
            self.signUpType = "apple"
            let pageObj = CallParsingFunction()
            pageObj.socialLogin(id: "\(userData.user_id)", email: "\(userData.email)", first_name: "\(userData.first_name)", last_name: "\(userData.last_name)", image_url: "", type: self.signUpType, onSuccess: {response in
                print(response)
                let status : String = "\(response.value(forKey: "status")!)"
                if (status == "true"){
                    let dict : NSDictionary = response.value(forKey: "result") as! NSDictionary
                    UserDefaultModule.shared.setLoginData(dict)
                    UserDefaults.standard.set("\(dict.value(forKey: "user_id")!)", forKey: "user_id")
                    self.delegate.languageAndCurrency()
                    Utility.shared.registerPushServices()
                }
            }, onFailure: {errorResponse in
                print(errorResponse!)
            })
        }
        else if let passwordCredential = authorization.credential as? ASPasswordCredential {
            
            let appleUsername = passwordCredential.user
            
            let applePassword = passwordCredential.password
            //Write your code
        }
        
    }

}

@available(iOS 13.0, *)
extension MoreOptionPage: ASAuthorizationControllerPresentationContextProviding {

    //For present window

    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {

        return self.view.window!

    }

}

// mobile login start
extension MoreOptionPage: FUIAuthDelegate {
    func authUI(_ authUI: FUIAuth, didSignInWith authDataResult: AuthDataResult?, error: Error?) {
        
        
        print(error?.localizedDescription ?? "")
        if authDataResult?.user != nil{
            if authDataResult?.user.phoneNumber != nil{
                let phoneNumberKit = PhoneNumberKit()
                do {
                    let phoneNumbers = try phoneNumberKit.parse(authDataResult?.user.phoneNumber ?? "")
                    print("Phone Number -->\(String(describing: (authDataResult?.user.phoneNumber)))")
                    let pageObj = CallParsingFunction()
//                    pageObj.MobileLogin(phone_no: "\(phoneNumbers.countryCode)\(phoneNumbers.nationalNumber)", onSuccess: { (success) in
                    pageObj.MobileLogin(phone_no: "\(phoneNumbers.countryCode)\(phoneNumbers.nationalNumber)", onSuccess: {response in
                        print(response)
                        let status : String = "\(response.value(forKey: "status")!)"
                        if status == "true" {
                            
                            print(response.value(forKey: "result")!)
                            let dict: NSDictionary = response.value(forKey: "result") as! NSDictionary
                            UserDefaults.standard.set("\(dict.value(forKey: "user_id")!)", forKey: "user_id")
                            UserDefaultModule.shared.setLoginData(dict)
                            self.delegate.languageAndCurrency()
                            Utility.shared.registerPushServices()
                            
                        }
                        else {
                            if status != "error"{
                                let alert = UIAlertController(title: nil, message: "Sorry, No users have registered this number",preferredStyle: .alert)
                                alert.addAction(UIAlertAction(title: "ok", style: .cancel, handler: { (UIAlertAction) in
                                }))
                                self.present(alert, animated: true, completion: nil)
                            }
                        
                        }
                    }, onFailure: {errorResponse in
                        print(errorResponse!)
                        
                    })
                }
                        
                                      
                catch {
                    print("Generic parser error")
                }
                
            }
        }
    }
    
    func authUI(_ authUI: FUIAuth, didFinish operation: FUIAccountSettingsOperationType, error: Error?) {
        print(error?.localizedDescription ?? "")
    }
}
// mobile login end
