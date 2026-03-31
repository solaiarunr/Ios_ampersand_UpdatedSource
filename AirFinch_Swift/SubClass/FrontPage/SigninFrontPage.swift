//
//  SigninFrontPage.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 09/06/18.
//  Copyright © 2018 BTMani. All rights reserved.
//

import UIKit
import FBSDKCoreKit
import FBSDKLoginKit
import AuthenticationServices
import FirebaseAuthUI
import FirebasePhoneAuthUI
import PhoneNumberKit

class SigninFrontPage: UIViewController {

    @IBOutlet weak var signUpBtn: UIButton!
    @IBOutlet weak var facebookLoginBtn: UIButton!
    @IBOutlet weak var appleLoginButton: UIButton!
    @IBOutlet weak var MoreDetailDescLbl: UILabel!
    @IBOutlet weak var moreOptionBtn: UIButton!
    @IBOutlet weak var titleLbl: UILabel!
    // mobile login start
    @IBOutlet weak var mobileLoginBtn: UIButton!
    let child = SpinnerViewController()
    // mobile login end
    var termsString = ""
    var privacystring = ""
    var flag = String()
    var image = String()
    var signUpType = String()
    var delegate = UIApplication.shared.delegate as! AppDelegate
    let language : NSDictionary = Utility().language()
    var HelpPageData = NSMutableArray()
    var viewControllerType = ""
    
    // mobile login start
    let authUI = FUIAuth.defaultAuthUI()
    // mobile login end
    override func viewDidLoad()
    {
        super.viewDidLoad()
        self.navigationController?.isNavigationBarHidden = false
        
        self.titleLbl.font = UIFont(name: boldFontName, size: 40.0)
        self.titleLbl.text = "\(self.language.value(forKey: "welcome_to_airfinch")!)"
        self.signUpBtn.setTitle("\(self.language.value(forKey: "createAccount")!)", for: .normal)
        self.facebookLoginBtn.setTitle("\(self.language.value(forKey: "continueWithFacebook")!)", for: .normal)
        self.facebookLoginBtn.isHidden = true
        // mobile login start
        self.mobileLoginBtn.setTitle("\(self.language.value(forKey: "continueWithmobile")!)", for: .normal)
        
        
        self.mobileLoginBtn.isHidden = true
         
        
        // mobile login end
        self.appleLoginButton.config(color: UIColor(named: "White") ?? .white, font: fontRegular, align: .center, title: "signin_with_apple")
        
        self.appleLoginButton.backgroundColor = UIColor(named: "transparent") ?? .white
        self.appleLoginButton.cornerRoundRadius()
        if #available(iOS 13.0, *) {
            self.appleLoginButton.isHidden = false
        } else {
            self.appleLoginButton.isHidden = true
        }
        
        self.signUpBtn.layer.cornerRadius = self.signUpBtn.frame.height/2
        self.signUpBtn.layer.borderColor = UIColor.white.cgColor
        self.signUpBtn.layer.borderWidth = 1.0
        self.signUpBtn.titleLabel?.font = fontRegular
        
        self.view.backgroundColor = AppGreen
        
        facebookLoginBtn.layer.cornerRadius = facebookLoginBtn.frame.height/2
        self.facebookLoginBtn.titleLabel?.font = fontRegular
        
        // Mobile login start
        mobileLoginBtn.layer.cornerRadius = mobileLoginBtn.frame.height/2
        self.mobileLoginBtn.titleLabel?.font = fontRegular
        // mobile login end
        self.signUpBtn.addTarget(self, action: #selector(signUpBtnTapped), for: .touchUpInside)

        // Do any additional setup after loading the view.
        self.moreOptionBtn.titleLabel?.font = UIFont(name: lightFontName, size: 20)
        self.moreOptionBtn.titleLabel?.textColor = UIColor.white
        
//        let text = NSMutableAttributedString(string: "By tapping continue, Create Account and More Options, I agree to Airfinch's Terms and condtions ")
//
//        let myRange = NSRange(location: 76, length: 20)
//        text.addAttribute(NSAttributedString.Key.underlineStyle , value: NSUnderlineStyle.single.rawValue, range: myRange)
//
//        self.MoreDetailDescLbl.attributedText = text
        
        /*
        let text = NSMutableAttributedString(string: "By tapping continue, Create Account and More Options, I agree to Ampersand: Rent & Share Terms and condtions and Privacy Policy")
        let myRange = NSRange(location: 89, length: 19)
        let myRange1 = NSRange(location: 113, length: 14)
        text.addAttribute(NSAttributedString.Key.underlineStyle , value: NSUnderlineStyle.single.rawValue, range: myRange)
        text.addAttribute(NSAttributedString.Key.underlineStyle , value: NSUnderlineStyle.single.rawValue, range: myRange1)
        self.MoreDetailDescLbl.attributedText = text
        */
        
        
        let text = NSMutableAttributedString(string: "By creating an account or using our service, you are agreeing to our Privacy Policy & Terms of Serivice.")
                        
        let myRange = NSRange(location: 69, length: 14)
        let myRange1 = NSRange(location: 86, length: 17)
        text.addAttribute(NSAttributedString.Key.underlineStyle , value: NSUnderlineStyle.single.rawValue, range: myRange)
        text.addAttribute(NSAttributedString.Key.underlineStyle , value: NSUnderlineStyle.single.rawValue, range: myRange1)
                                
        self.MoreDetailDescLbl.attributedText = text

        self.MoreDetailDescLbl.tag = 1
        self.MoreDetailDescLbl.font = regular14
//        self.LoginBtn.titleLabel?.font = regular14
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(navigate(gesture:)))
        tap.numberOfTapsRequired = 1
        self.MoreDetailDescLbl.isUserInteractionEnabled = true
        self.MoreDetailDescLbl.addGestureRecognizer(tap)
        self.loadTermsData()
        
        // Mobile login start
        let providers: [FUIAuthProvider] = [
            FUIPhoneAuth(authUI:FUIAuth.defaultAuthUI()!),
        ]
        self.authUI?.providers = providers
        self.authUI?.delegate = self
        // mobile login end
//        self.view.isUserInteractionEnabled = false
    }
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.customRightBarButtonView(title: "\(self.language.value(forKey: "login")!)", fColor: "White", fontName: fontRegular16, imageName: nil, isLeft: false, vc: self, transparantView: true)
    }
    func loadTermsData() {
        let callParsObj = CallParsingFunction()
        callParsObj.getAdminData(onSuccess: {response in
            print(response)
            let status: String = response.value(forKey: "status") as! String
            if status == "true"{
                let result: NSDictionary = response.value(forKey: "result") as! NSDictionary
                let terms = result.value(forKey: "terms_conditions") as! Dictionary<String, String>
                
                self.termsString = (terms["main_content"] ?? "") + (terms["sub_content"] ?? "")
                
                let privacy = result.value(forKey: "privacy_policy") as! Dictionary<String, String>
                
                self.privacystring = (privacy["main_content"] ?? "") + (privacy["sub_content"] ?? "")
            }
        }, onFailure: {errorResponse in
            print(errorResponse ?? "Error")
            })
    }
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return UIStatusBarStyle.lightContent
    }
    override func viewDidAppear(_ animated: Bool) {
        self.navigationController?.customRightBarButtonView(title: "", fColor: "White", fontName: fontRegular16, imageName: "cancel", isLeft: true, vc: self, transparantView: true)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)

    }
    override func viewDidDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    @objc func barButtonAction(_ notification: Notification) {
        print(notification)
        if let isLeft = notification.userInfo?["isLeft"] as? Int {
            print(isLeft)
            switch isLeft {
            case 0:
                switch viewControllerType {
                case "root":
                    print("\(viewControllerType)")
                    let appDelegate = UIApplication.shared.delegate as! AppDelegate
                    appDelegate.setInitialViewController(initialView: appDelegate.tabBarController)
                    if let aSize = regularVerySmall {
                        UITabBarItem.appearance().setTitleTextAttributes([
                            NSAttributedString.Key.font : aSize,
                            NSAttributedString.Key.foregroundColor : UIColor(named: "AppColor") ?? .blue
                        ], for: .selected)
                    }
                case "push":
                    print("\(viewControllerType)")
                    navigationController?.popViewController(animated: true)
                default:
                    print("something went wrong")
                }
            case 1:
                let pageObj = SignInPage()
                pageObj.modalPresentationStyle = .fullScreen
                self.navigationController?.pushViewController(pageObj, animated: true)
            default:
                print("something went wrong")
            }
        }
    }
    @objc func navigate(gesture:UITapGestureRecognizer){
        /*
        if gesture.didTapAttributedTextInLabel(label: self.MoreDetailDescLbl, inRange: NSRange(location: 89, length: 20)) {
            let pageObj = TermsAndCoditionPage()
            pageObj.termsString = self.termsString
            pageObj.titleString = "terms"
            self.navigationController?.pushViewController(pageObj, animated: true)
        }else if gesture.didTapAttributedTextInLabel(label: self.MoreDetailDescLbl, inRange: NSRange(location: 113, length: 15)) {
            
            let pageObj = TermsAndCoditionPage()
            pageObj.termsString = self.privacystring
            pageObj.titleString = "privacy"
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
        */
        
        if gesture.didTapAttributedTextInLabel(label: self.MoreDetailDescLbl, inRange: NSRange(location: 69, length: 14)) {
            let pageObj = TermsAndCoditionPage()
            pageObj.termsString = self.privacystring
            pageObj.isfrom = "single"
            pageObj.titleString =  "privacy"
            self.navigationController?.pushViewController(pageObj, animated: true)
        }else if gesture.didTapAttributedTextInLabel(label: self.MoreDetailDescLbl, inRange: NSRange(location: 86, length: 17)) {
            let pageObj = TermsAndCoditionPage()
            pageObj.termsString = self.termsString
            pageObj.isfrom = "single"
            pageObj.titleString =  "terms"
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
    }
    
    func getFBUserData() {
        /*
        if((AccessToken.current) != nil){
            print("enter into the getFBUserData function")
            GraphRequest(graphPath: "me", parameters: ["fields": "id, name, picture.type(large), email"]).start(completionHandler: { (connection, result, error) -> Void in
                print("FaceBook Details \(result!)")
                if (error == nil){
                    print("FaceBook Details \(result!)")
                    let dict = result as! NSDictionary
                    print(dict)
                    self.delegate.fbUserDetailDict = dict.mutableCopy() as! NSMutableDictionary
//                    self.full_nameTf.text = (dict.value(forKey: "name") as? String)
//                    self.emailTf.text = (dict.value(forKey: "email") as? String)
                    let FBId = "\(dict.value(forKey: "id")!)"
                    let IdUrl = ("https://graph.facebook.com/\(FBId))/picture?width=9999")
                    self.image = (IdUrl.addingPercentEncoding(withAllowedCharacters: NSCharacterSet.urlQueryAllowed))!
                    print(self.image)
                    self.signUpType = "facebook"
                    var name = String()
                    name = "\(dict.value(forKey: "name")!)"
                    let nameArray = name.components(separatedBy: " ")
                    let callParsObj = CallParsingFunction()
                    callParsObj.socialLogin(id: "\(dict.value(forKey: "id")!)", email: "\(dict.value(forKey: "email")!)", first_name: "\(nameArray[0])", last_name: "\(nameArray.count > 1 ? nameArray[1]: "")", image_url: "\(((dict.value(forKey: "picture") as! NSDictionary).value(forKey: "data") as! NSDictionary).value(forKey: "url")!)", type: "\(self.signUpType)", onSuccess: {response in
                        print(response)
                        let status : String = "\(response.value(forKey: "status")!)"
                        if (status == "true"){
                            let dict : NSDictionary = response.value(forKey: "result") as! NSDictionary
                            UserDefaultModule.shared.setLoginData(dict)
                            UserDefaults.standard.set("\(dict.value(forKey: "user_id")!)", forKey: "user_id")
                            self.delegate.languageAndCurrency()
                        }
                    }, onFailure:{ errorResponse in
                        print(errorResponse!)
                    })
                }else{
                    print(error!)
                }
            })
        }
         */
    }

     @objc func signUpBtnTapped(_ sender: UIButton!)
     {
        let pageObj = NameSignUpPage()
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
    
    @IBAction func mobileLoginBtnTapped(_ sender: Any) {
        
        // mobile login start
        UINavigationBar.appearance().tintColor = UIColor(named: "whitecolor")
        let phoneProvider = FUIAuth.defaultAuthUI()?.providers.first as! FUIPhoneAuth
        phoneProvider.signIn(withPresenting: self, phoneNumber: nil)
        // mobile login end
    }
    
    @IBAction func facebookLoginBtnTapped(_ sender: Any){
        print("facebookLoginBtnTapped triggered")
        
        if let accessToken = AccessToken.current {
            print("Access Token Found: \(accessToken.tokenString)")
            self.getFBUserData()
        } else {
            print("No access token. Initiating login process...")
            
            let loginManager = LoginManager()
            loginManager.logIn(permissions: ["public_profile", "email"], from: self) { result, error in
                if let error = error {
                    print("Login failed with error: \(error.localizedDescription)")
                    return
                }
                
                guard let result = result else {
                    print("Unexpected error: Login result is nil")
                    return
                }
                
                if result.isCancelled {
                    print("Login was cancelled by the user.")
                } else if let tokenString = result.token?.tokenString {
                    print("Login successful! Token: \(tokenString)")
                    print("Granted permissions: \(result.grantedPermissions)")
                    print("Declined permissions: \(result.declinedPermissions)")
                    
                    // Check if the email permission was declined
                    if result.declinedPermissions.contains("email") {
                        print("Email permission not granted. Logging out...")
                        DispatchQueue.main.async {
                            loginManager.logOut()
                        }
                    } else {
                        print("Email permission granted. Proceeding with user data fetch...")
                        self.getFBUserData()
                    }
                }
            }
        }
    }
    
    @IBAction func appleLoginButtonAct(_ sender: Any) {
        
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
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    @IBAction func moreOptionBtnTapped(_ sender: Any) {
        let pageObj = MoreOptionPage()
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
    
}

@available(iOS 13.0, *)
extension SigninFrontPage:ASAuthorizationControllerDelegate {
//    ASAuthorizationControllerDelegate function for authorization failed
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        print(error.localizedDescription)
    }
//    ASAuthorizationControllerDelegate function for successful authorization
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
            // Create an account as per your requirement
            let appleId = appleIDCredential.user
            let appleUserLastName = appleIDCredential.fullName?.familyName
            let appleUserEmail = appleIDCredential.email
            var userData = UserDefaultModule.shared.getAppleLoginData()
            if appleUserEmail != "" {
                userData.email = appleUserEmail ?? ""
                print("AppleUserEmail ===> \(appleUserEmail)")
                userData.first_name = appleIDCredential.fullName?.givenName ?? ""
                print("AppleUserName ===> \(appleIDCredential.fullName?.givenName ?? "")")
                userData.last_name = appleIDCredential.fullName?.familyName ?? ""
                userData.user_id = appleId
            } else {
                userData.user_id = appleId
            }
            self.signUpType = "apple"
            let pageObj = CallParsingFunction()
            pageObj.socialLogin(id: "\(userData.user_id)", email: "\(userData.email)", first_name: "\(userData.first_name)", last_name: "\(userData.last_name)", image_url: "", type: self.signUpType, onSuccess: {response in
                print(response)
                let status : String = "\(response.value(forKey: "status")!)"
                if status == "true" {
                    let dict : NSDictionary = response.value(forKey: "result") as! NSDictionary
                    UserDefaultModule.shared.setLoginData(dict)
                    UserDefaults.standard.set("\(dict.value(forKey: "user_id")!)", forKey: "user_id")
                    self.delegate.languageAndCurrency()
                    Utility.shared.registerPushServices()
                }
            }, onFailure: {errorResponse in
                print(errorResponse!)
                
            })
        } else if let passwordCredential = authorization.credential as? ASPasswordCredential {
            let appleUsername = passwordCredential.user
            let applePassword = passwordCredential.password
//            Write your code
        }

    }
}

@available(iOS 13.0, *)
extension SigninFrontPage: ASAuthorizationControllerPresentationContextProviding {
//    For present window
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        return self.view.window!
    }
}
// mobile login start
extension SigninFrontPage: FUIAuthDelegate {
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
                                //                            alert.message = (self.viewModel.loginModel?.message ?? "")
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
