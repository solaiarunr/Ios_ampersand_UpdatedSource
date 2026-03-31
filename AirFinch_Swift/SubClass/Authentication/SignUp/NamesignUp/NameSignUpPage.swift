//
//  NameSignUpPage.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 09/06/18.
//  Copyright © 2018 BTMani. All rights reserved.
//

import UIKit

class NameSignUpPage: UIViewController,UITextFieldDelegate,UIGestureRecognizerDelegate
{
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var firstNameLbl: UILabel!
    @IBOutlet weak var lastNameLbl: UILabel!
    @IBOutlet weak var firstName: UITextField!
    @IBOutlet weak var lastName: UITextField!
    @IBOutlet weak var nextBtn: UIButton!
    var delegate = UIApplication.shared.delegate as! AppDelegate
    var btnFlag = Bool()
    let language : NSDictionary = Utility().language()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.titleLbl.config(color: UIColor(named: "White") ?? .white, font: boldLargeFont, align: .left, text: "whatsYourName")
        self.firstNameLbl.config(color: UIColor(named: "White") ?? .white, font: fontRegular16, align: .left, text: "firstname")
        self.lastNameLbl.config(color: UIColor(named: "White") ?? .white, font: fontRegular16, align: .left, text: "lastname")
        
        firstName.delegate = self
        lastName.delegate = self
//        firstName .becomeFirstResponder()
        nextBtn.backgroundColor = UIColor.clear
        firstName.tag = 1
        lastName.tag = 2
        
        self.firstName.font = UIFont(name: regularFontName, size: 20)
        self.lastName.font = UIFont(name: regularFontName, size: 20)
        let nextBtnImg = UIImageView()
        nextBtnImg.frame = CGRect(x: (self.nextBtn.frame.width/2)-10, y: (self.nextBtn.frame.height/2)-10, width: 20, height: 20)
        nextBtnImg.image = #imageLiteral(resourceName: "right_next")
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
            nextBtnImg.transform = CGAffineTransform(rotationAngle: CGFloat.pi)
            
        }
        nextBtnImg.tintColor = UIColor(named: "accent") ?? .white
        nextBtnImg.tintColor = UIColor(named: "accent") ?? .white
        nextBtnImg.backgroundColor = UIColor(named: "White") ?? .white
//        nextBtnImg.clipsToBounds = true
        self.nextBtn.addSubview(nextBtnImg)
        self.nextBtn.layer.cornerRadius = self.nextBtn.frame.width/2
        self.nextBtn.layer.masksToBounds = true
        self.nextBtn.clipsToBounds = true
        self.nextBtn.isHidden = true
        self.nextBtn.backgroundColor = UIColor(named: "White") ?? .white
        self.navigationController?.interactivePopGestureRecognizer?.delegate = self
        self.navigationController?.interactivePopGestureRecognizer?.isEnabled = true
        // Do any additional setup after loading the view.
        
        self.view.backgroundColor = AppGreen
        if (self.delegate.tempDetailsDict.count != 0){
//            self.firstName.text = "\(self.delegate.tempDetailsDict.value(forKey: "first_name")!)"
//            self.lastName.text = "\(self.delegate.tempDetailsDict.value(forKey: "last_name")!)"
        }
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
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool
    {
        if ((self.firstName.text?.count)! > 3 && (self.lastName.text?.count)! > 3){
            self.nextBtn.isHidden = false
            self.view.endEditing(true)
            textField.resignFirstResponder()
            return true
        }else{
//            self.firstName.text = ""
//            self.lastName.text = ""
//            self.firstName.becomeFirstResponder()
            self.nextBtn.isHidden = false
            self.view.endEditing(true)
            textField.resignFirstResponder()
            return false
        }
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        
    }
    func textFieldDidEndEditing(_ textField: UITextField) {
        self.view.endEditing(true)
//        if (textField.tag == 1){
//            self.delegate.tempDetailsDict.setValue("\(self.firstName.text!)", forKey: "first_name")
//        }else if (textField.tag == 2){
//            self.delegate.tempDetailsDict.setValue("\(self.lastName.text!)", forKey: "last_name")
//        }
    }
    
//    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool
//    {
//        if (textField.tag == 1){
//            if (textField.text!.count > 2){
//                self.btnFlag = true
//            }
//        }
//        
//        if (textField.tag == 2){
//            if (textField.text!.count > 2){
//                if (self.btnFlag){
//                    self.nextBtn.isHidden = false
//                }else{
//                    self.firstName.text = ""
//                    self.lastName.text = ""
//                    self.view.endEditing(true)
//                    self.firstName.becomeFirstResponder()
//                }
//            }
//        }
//        return true
//    }
    @IBAction func backBtnTapped(_ sender: Any) {
        self.navigationController?.dismiss(animated: true, completion: nil)
    }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldBeRequiredToFailBy otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRequireFailureOf otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return (otherGestureRecognizer is UIScreenEdgePanGestureRecognizer)
    }
    
    @IBAction func nextBtnTapped(_ sender: Any)
    {
        if ((self.firstName.text?.count)! >= 3 && (self.lastName.text?.count)! >= 3){
            self.view.endEditing(true)
            self.delegate.tempDetailsDict.setValue("\(self.firstName.text!)", forKey: "first_name")
            self.delegate.tempDetailsDict.setValue("\(self.lastName.text!)", forKey: "last_name")
            print(self.delegate.tempDetailsDict)
            let pageObj = EmailSignUpPage()
            self.navigationController?.pushViewController(pageObj, animated: true)
        }else{
            var errorText = ""
            if (self.firstName.text?.count)! < 3 {
                errorText = Utility().language().value(forKey: "first_name_err") as? String ?? ""
                self.firstName.text = ""
            }
            else if (self.lastName.text?.count)! < 3{
                self.lastName.text = ""
                errorText = Utility().language().value(forKey: "last_name_err") as? String ?? ""
            }
            let alert = UIAlertController(title: Utility().language().value(forKey: "createAccount") as? String ?? "", message: errorText, preferredStyle: .alert)
            let action = UIAlertAction(title: Utility().language().value(forKey: "OK") as? String ?? "OK", style: .cancel) { (UIAlertAction) in
                self.nextBtn.isHidden = true
            }
            alert.addAction(action)
            self.present(alert, animated: true, completion: nil)

        }
        
    }
}
