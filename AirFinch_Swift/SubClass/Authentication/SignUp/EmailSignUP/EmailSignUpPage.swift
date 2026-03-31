//
//  EmailSignUpPage.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 09/06/18.
//  Copyright © 2018 BTMani. All rights reserved.
//

import UIKit
import ValidationComponents
import PhoneNumberKit
import FirebaseAuthUI
import FirebasePhoneAuthUI

class EmailSignUpPage: UIViewController,UITextFieldDelegate {
    
    @IBOutlet weak var nextBtn: UIButton!
    @IBOutlet weak var emailText: UITextField!
    @IBOutlet weak var lineView: UIView!
    @IBOutlet weak var emailLbl: UILabel!
    @IBOutlet weak var titleLbl: UILabel!
    
    @IBOutlet weak var mobileStack: UIStackView!
    @IBOutlet weak var mobileLbl: UILabel!
    @IBOutlet weak var mobiletextfield: UITextField!
    var predicate = EmailValidationPredicate()
    var delegate = UIApplication.shared.delegate as! AppDelegate
    let language : NSDictionary = Utility().language()
    // mobile login start
    let authUI = FUIAuth.defaultAuthUI()
    var mobileNo = ""
    // mobile login end
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.configUI()
        
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return UIStatusBarStyle.lightContent
    }
    
    override func viewWillAppear(_ animated: Bool) {

    }
    
    override func viewDidAppear(_ animated: Bool) {
        self.navigationController?.customRightBarButtonView(title: "", fColor: "White", fontName: fontRegular16, imageName: "back", isLeft: true, vc: self, transparantView: true)

        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    
    func configUI(){
        self.mobileLbl.config(color: UIColor(named: "divider") ?? .white, font: fontRegular16, align: .left, text: "mobilenumber")
        self.titleLbl.config(color: UIColor(named: "White") ?? .white, font: boldLargeFont, align: .left, text: "andyouremail")
        self.emailLbl.config(color: UIColor(named: "White") ?? .white, font: fontRegular16, align: .left, text: "emailaddress")
        
        
        self.mobileStack.isHidden = true
        self.mobiletextfield.isHidden = true
        self.mobileLbl.isHidden = true
        self.mobiletextfield.isUserInteractionEnabled = false
        
        
        self.view.backgroundColor = AppGreen
        self.mobiletextfield.keyboardType = .phonePad
        
        let nextBtnImg = UIImageView()
        nextBtnImg.frame = CGRect(x: (self.nextBtn.frame.width/2)-10, y: (self.nextBtn.frame.height/2)-10, width: 20, height: 20)
        nextBtnImg.image = #imageLiteral(resourceName: "right_next")
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
            nextBtnImg.transform = CGAffineTransform(rotationAngle: CGFloat.pi)
            
        }
        nextBtnImg.tintColor = UIColor(named: "accent") ?? .white
        nextBtnImg.backgroundColor = UIColor(named: "White") ?? .white
        self.nextBtn.addSubview(nextBtnImg)
        self.nextBtn.layer.cornerRadius = self.nextBtn.frame.width/2
        self.nextBtn.layer.masksToBounds = true
        self.nextBtn.clipsToBounds = true
        self.nextBtn.isHidden = false
        self.nextBtn.backgroundColor = UIColor(named: "White") ?? .white
        // mobile login start
        
        let providers: [FUIAuthProvider] = [
            FUIPhoneAuth(authUI:FUIAuth.defaultAuthUI()!),
        ]
        self.authUI?.providers = providers
        self.authUI?.delegate = self
        
        emailText.delegate = self
        mobiletextfield.delegate = self
        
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
    
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.view.endEditing(true)
        self.emailText.resignFirstResponder()
        
        
//        self.mobiletextfield.resignFirstResponder()
        
        
        return true
    }
    
    
    
    // Mobile number login
    func textFieldDidBeginEditing(_ textField: UITextField) {
        if textField == mobiletextfield {
            UINavigationBar.appearance().tintColor = UIColor(named: "whitecolor")
            let phoneProvider = FUIAuth.defaultAuthUI()?.providers.first as! FUIPhoneAuth
            phoneProvider.signIn(withPresenting: self, phoneNumber: nil)
        }
        
    }
    
    @IBAction func nextBtn(_ sender: Any) {
        if self.predicate.evaluate(with: "\(self.emailText.text!)")
        /* if self.predicate.evaluate(with: "\(self.emailText.text!)") && self.mobiletextfield.text != "" */
        {
            self.delegate.tempDetailsDict.setValue("\(self.emailText.text!)", forKey: "email")
//           self.delegate.tempDetailsDict.setValue("\(self.mobiletextfield.text!)", forKey: "mobilenumber")
            let pageObj = PasswordSignupPage()
            self.navigationController?.pushViewController(pageObj, animated: true)
        }else{
            var errorText = ""
    
            if emailText.text == ""{
                errorText = Utility().language().value(forKey: "email_error1") as? String ?? ""
            
                let alert = UIAlertController(title: Utility().language().value(forKey: "createAccount") as? String ?? "", message: errorText, preferredStyle: .alert)
                let action = UIAlertAction(title: Utility().language().value(forKey: "OK") as? String ?? "OK", style: .cancel) { (UIAlertAction) in
                   
                    self.emailText.becomeFirstResponder()
//                    self.mobiletextfield.becomeFirstResponder()
                }
                alert.addAction(action)
                self.present(alert, animated: true, completion: nil)
            }
            else if !self.predicate.evaluate(with: "\(self.emailText.text!)"){
                errorText = Utility().language().value(forKey: "email_error") as? String ?? ""
                let alert = UIAlertController(title: Utility().language().value(forKey: "createAccount") as? String ?? "", message: errorText, preferredStyle: .alert)
                let action = UIAlertAction(title: Utility().language().value(forKey: "OK") as? String ?? "OK", style: .cancel) { (UIAlertAction) in
                  
                    self.emailText.becomeFirstResponder()
//                    self.mobiletextfield.becomeFirstResponder()
                }
                alert.addAction(action)
                self.present(alert, animated: true, completion: nil)
                
            }
            /*
            else if mobiletextfield.text == ""{
                errorText = Utility().language().value(forKey: "mobile_no_error") as? String ?? ""
                let alert = UIAlertController(title: Utility().language().value(forKey: "createAccount") as? String ?? "", message: errorText, preferredStyle: .alert)
                let action = UIAlertAction(title: Utility().language().value(forKey: "OK") as? String ?? "OK", style: .cancel) { (UIAlertAction) in
                   
                    self.emailText.becomeFirstResponder()
                    self.mobiletextfield.becomeFirstResponder()
                }
                alert.addAction(action)
                self.present(alert, animated: true, completion: nil)
            }
             */
        }
    }
}
// mobile login start

extension EmailSignUpPage: FUIAuthDelegate {
    func authUI(_ authUI: FUIAuth, didSignInWith authDataResult: AuthDataResult?, error: Error?) {
        print(error?.localizedDescription ?? "")
        if error == nil {
            print(authDataResult?.user.phoneNumber ?? "")
            let phoneNumberKit = PhoneNumberKit()
            do {
                let phoneNumbers = try phoneNumberKit.parse(authDataResult?.user.phoneNumber ?? "")
                self.mobiletextfield.text = "+\(phoneNumbers.countryCode)\(phoneNumbers.nationalNumber)"
                self.mobileNo = "\(phoneNumbers.countryCode)\(phoneNumbers.nationalNumber)"
            }
            catch {
                print("Generic parser error")
            }
        }
        else {
        }
    }
    
    func authUI(_ authUI: FUIAuth, didFinish operation: FUIAccountSettingsOperationType, error: Error?) {
        print(error?.localizedDescription ?? "")
    }
}
// mobile login end
