//
//  PasswordSignupPage.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 09/06/18.
//  Copyright © 2018 BTMani. All rights reserved.
//

import UIKit

class PasswordSignupPage: UIViewController,UITextFieldDelegate {

    
    @IBOutlet weak var passwrdDescLbl: UILabel!
    @IBOutlet weak var nextBtn: UIButton!
    @IBOutlet weak var passwordTF: UITextField!
    @IBOutlet weak var lineView: UIView!
    @IBOutlet weak var passwordLbl: UILabel!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var showBtn: UIButton!
    
    var btnFlag = Bool()
    var delegate = UIApplication.shared.delegate as! AppDelegate
    let language : NSDictionary = Utility().language()
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.backgroundColor = AppGreen
        self.titleLbl.config(color: UIColor(named: "White") ?? .white, font: boldLargeFont, align: .left, text: "createPassword")
        self.passwrdDescLbl.config(color: UIColor(named: "White") ?? .white, font: fontRegular18, align: .left, text: "createPasswordDesc")
        self.passwordLbl.config(color: UIColor(named: "White") ?? .white, font: fontRegular16, align: .left, text: "password")

        self.showBtn.titleLabel?.font = fontRegular16
        self.showBtn.setTitle("\(self.language.value(forKey: "show")!)", for: .normal)
        passwordTF.delegate = self
        passwordTF.isSecureTextEntry = true;
//        passwordTF.becomeFirstResponder()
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
        self.nextBtn.isHidden = true
        self.nextBtn.backgroundColor = UIColor(named: "White") ?? .white
        self.showBtn.titleLabel?.font = smallFont
        
        self.btnFlag = false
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
    @IBAction func passwordShowBtnTapped(_ sender: Any) {
        if self.btnFlag{
            self.showBtn.setTitle("\(self.language.value(forKey: "show")!)", for: .normal)
            self.passwordTF.isSecureTextEntry = true
            self.btnFlag = false
        }
        else{
            self.showBtn.setTitle("\(self.language.value(forKey: "hide")!)", for: .normal)
            self.passwordTF.isSecureTextEntry = false
            self.btnFlag = true
        }
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if ((self.passwordTF.text?.count)! > 5){
            self.view.endEditing(true)
            self.passwordTF.resignFirstResponder()
            self.nextBtn.isHidden = false
            return true
        }else{
            self.view.endEditing(true)
            self.passwordTF.resignFirstResponder()
            self.nextBtn.isHidden = false
            return true
        }
    }
    
    @IBAction func nextBtnTapped(_ sender: Any) {
        self.view.endEditing(true)
        if (self.passwordTF.text != "" && (self.passwordTF.text?.count)! >= 6 && (self.passwordTF.text?.count)! <= 12){
            self.delegate.tempDetailsDict.setValue("\(self.passwordTF.text!)", forKey: "password")
            let pageObj = BirthdaySignUp()
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
        else {
            let alert = UIAlertController(title: Utility().language().value(forKey: "createAccount") as? String ?? "", message: Utility().language().value(forKey: "password_error") as? String ?? "", preferredStyle: .alert)
            let action = UIAlertAction(title: Utility().language().value(forKey: "OK") as? String ?? "OK", style: .cancel) { (UIAlertAction) in
                self.nextBtn.isHidden = true
                self.passwordTF.becomeFirstResponder()
            }
            alert.addAction(action)
            self.present(alert, animated: true, completion: nil)
        }
    }
    
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destinationViewController.
        // Pass the selected object to the new view controller.
    }
    */
    
}
