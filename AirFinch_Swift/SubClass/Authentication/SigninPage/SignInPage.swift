//
//  SignInPage.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 18/06/18.
//  Copyright © 2018 BTMani. All rights reserved.
//

import UIKit
import ValidationComponents

class SignInPage: UIViewController,UITextFieldDelegate
{
    
//    @IBOutlet weak var NavigationBtn: UIButton!
    @IBOutlet weak var passwordTxt: UITextField!
    @IBOutlet weak var emailTxt: UITextField!
    @IBOutlet weak var nextBtn: UIButton!
    @IBOutlet weak var showBtn: UIButton!
//    @IBOutlet weak var forgotBtn: UIButton!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var emailLbl: UILabel!
    @IBOutlet weak var passwrdLbl: UILabel!
    
    var userDetailDict = NSMutableDictionary()
    var predicate = EmailValidationPredicate()
    var showBtnFlag = Bool()
    let language : NSDictionary = Utility().language()
    let child = SpinnerViewController()

    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.backgroundColor = AppGreen
        self.titleLbl.text = "\(self.language.value(forKey: "login")!)"
        self.titleLbl.font = boldLargeFont
        self.emailLbl.text = "\(self.language.value(forKey: "emailaddress")!)"
        self.emailLbl.font = fontRegular16
        self.passwrdLbl.text = "\(self.language.value(forKey: "password")!)"
        self.passwrdLbl.font = fontRegular16
        self.showBtn.setTitle("\(self.language.value(forKey: "show")!)", for: .normal)
        self.showBtn.titleLabel?.font = fontRegular16
        emailTxt.delegate = self
        emailTxt.keyboardType = .emailAddress
        #if DEBUG
        emailTxt.text = "hardin@mailinator.com"
        #else
        #endif
        passwordTxt.delegate = self
        passwordTxt.isSecureTextEntry = true
        emailTxt .becomeFirstResponder()
        self.nextBtn.isHidden = true
        self.showBtnFlag = true
        self.showBtn.setTitleColor(UIColor(named: "White") ?? .white, for: .normal)
        self.showBtn.titleLabel?.font = smallFont
        // Do any additional setup after loading the view.
        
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
       // self.nextBtn.isHidden = true
        self.nextBtn.backgroundColor = UIColor(named: "White") ?? .white
        self.emailTxt.resignFirstResponder()
        self.passwordTxt.resignFirstResponder()

//        self.forgotBtn.setTitleColor(UIColor.white, for: .normal)
    }
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return UIStatusBarStyle.lightContent
    }
    override func viewDidAppear(_ animated: Bool) {
        self.navigationController?.customRightBarButtonView(title: "\(self.language.value(forKey: "forgotpasswrd")!)", fColor: "White", fontName: fontRegular16, imageName: nil, isLeft: false, vc: self, transparantView: true)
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
            if isLeft == 1 {
                let pageObj = ForgotPasswordPage()
                pageObj.modalPresentationStyle = .fullScreen
                self.navigationController?.pushViewController(pageObj, animated: true)
            }
            else {
                self.navigationController?.popViewController(animated: true)
            }
        }
    }
    @IBAction func loginBtnTapped(_ sender: Any)
    {
        self.createSpinnerView(child)
        let parsingObj = CallParsingFunction()
        self.navigationItem.leftBarButtonItem?.isEnabled = false
        self.navigationItem.rightBarButtonItem?.isEnabled = false

        parsingObj.userLogin(email: emailTxt.text!, password: passwordTxt.text!, onSuccess: {
            response in
            print(response)
            self.userDetailDict.addEntries(from: response as! [AnyHashable : Any])
            
            if(self.userDetailDict.object(forKey: "status") as! String == "true")
            {
                    let dict: NSDictionary = response.value(forKey: "result") as! NSDictionary
                    UserDefaults.standard.set("\(dict.value(forKey: "user_id")!)", forKey: "user_id")
                UserDefaultModule.shared.setLoginData(dict)
                
            
                let appDelegate = UIApplication.shared.delegate as! AppDelegate
                appDelegate.languageAndCurrency()
                self.removeSpinnerView(self.child)
                Utility.shared.registerPushServices()
            }else{
                self.navigationItem.leftBarButtonItem?.isEnabled = true
                self.navigationItem.rightBarButtonItem?.isEnabled = true
                
                self.removeSpinnerView(self.child)
                let error_msg = "\(self.userDetailDict.object(forKey: "message") as? String ?? "")"
                if error_msg.contains("Account has been deleted"){
                    let alert = UIAlertController(title: Utility().language().value(forKey: "del_title") as? String ?? "", message: Utility().language().value(forKey: "del_content") as? String ?? "", preferredStyle: .actionSheet)
                    let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
                        //                    self.emailTxt.text = ""
                        self.passwordTxt.text = ""
                        self.nextBtn.isHidden = true
                        //                    self.emailTxt.becomeFirstResponder()
                    }
                    alert.addAction(action)
                    self.present(alert, animated: true, completion: nil)
                }else if error_msg.contains("Please enter correct email and password"){
                    let error_msg = "\(self.userDetailDict.object(forKey: "message") as? String ?? "")."
                    let alert = UIAlertController(title: "Login Failed", message: error_msg, preferredStyle: .alert)
                    let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
                        self.emailTxt.text = ""
                        self.passwordTxt.text = ""
                        self.nextBtn.isHidden = true
                        self.emailTxt.becomeFirstResponder()
                    }
                    alert.addAction(action)
                    self.present(alert, animated: true, completion: nil)
                }else{
                    let alert = UIAlertController(title:  Utility().language().value(forKey: "block_title") as? String ?? "", message: error_msg, preferredStyle: .actionSheet)
                    let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
                        //                    self.emailTxt.text = ""
                        self.passwordTxt.text = ""
                        self.nextBtn.isHidden = true
                        //                    self.emailTxt.becomeFirstResponder()
                    }
                    alert.addAction(action)
                    self.present(alert, animated: true, completion: nil)
                }
            }
        
        }, onFailure: {errorResponse in
            self.removeSpinnerView(self.child)
            Utility().stopAnimation(viewController: self)
            print(errorResponse ?? "Error")
            
        })
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool
    {
        if self.predicate.evaluate(with: "\(self.emailTxt.text!)"){
            self.view.endEditing(true)
            textField.resignFirstResponder()
            self.nextBtn.isHidden = false
            return true
        }else if(self.emailTxt.text == "" && self.passwordTxt.text == ""){
            self.view.endEditing(true)
            return true
        }else{
//            self.emailTxt.text = ""
//            self.passwordTxt.text = ""
//            self.emailTxt.becomeFirstResponder()
            textField.resignFirstResponder()
            self.nextBtn.isHidden = false
            return true
        }
    }

    @IBAction func NavigationBackBtnTapped(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func showBtnTapped(_ sender: Any) {
        if (self.showBtnFlag){
            self.passwordTxt.isSecureTextEntry = false
            self.showBtnFlag = false
            self.showBtn.setTitle("Hide", for: .normal)
        }else{
            self.passwordTxt.isSecureTextEntry = true
            self.showBtnFlag = true
            self.showBtn.setTitle("Show", for: .normal)
        }
    }
    
    @IBAction func forgotBtnTapped(_ sender: Any) {
        let pageObj = ForgotPasswordPage()
        pageObj.modalPresentationStyle = .fullScreen
        self.navigationController?.present(pageObj, animated: true, completion: nil)
    }
    
}
