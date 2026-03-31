//
//  ForgotPasswordPage.swift
//  AirFinch_Swift
//
//  Created by HTS-SERVICETEAM on 22/01/19.
//  Copyright © 2019 BTMani. All rights reserved.
//

import UIKit
import ValidationComponents

class ForgotPasswordPage: UIViewController, UITextFieldDelegate {

    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var titleDescLbl: UILabel!
    @IBOutlet weak var emailadrsLbl: UILabel!
    @IBOutlet weak var emailAdrsTextField: UITextField!
    @IBOutlet weak var nextBtn: UIButton!
    let child = SpinnerViewController()

    var prediction = EmailValidationPredicate()
    let language : NSDictionary = Utility().language()
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.view.backgroundColor = AppGreen
        self.emailAdrsTextField.delegate = self
        self.emailAdrsTextField.font = UIFont(name: regularFontName, size: 20)
        self.titleLbl.text = "\(self.language.value(forKey: "forgotYourPasswrd")!)"
        self.titleLbl.font = boldLargeFont
        self.titleDescLbl.text = "\(self.language.value(forKey: "forgotPageDesc")!)"
        self.titleDescLbl.font = fontRegular18
        self.emailadrsLbl.text = "\(self.language.value(forKey: "emailaddress")!)"
        self.emailadrsLbl.font = fontRegular16
        let nextBtnImg = UIImageView()
        nextBtnImg.frame = CGRect(x: (self.nextBtn.frame.width/2)-10, y: (self.nextBtn.frame.height/2)-10, width: 20, height: 20)
        nextBtnImg.tintColor = UIColor(named: "accent") ?? .white
        nextBtnImg.image = #imageLiteral(resourceName: "right_next")
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
            nextBtnImg.transform = CGAffineTransform(rotationAngle: CGFloat.pi)
        }

        nextBtnImg.backgroundColor = UIColor(named: "White") ?? .white
        self.nextBtn.addSubview(nextBtnImg)
        self.nextBtn.layer.cornerRadius = self.nextBtn.frame.width/2
        self.nextBtn.layer.masksToBounds = true
        self.nextBtn.clipsToBounds = true
        self.nextBtn.isHidden = true
        self.nextBtn.backgroundColor = UIColor(named: "White") ?? .white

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
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        return true
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if self.prediction.evaluate(with: "\(self.emailAdrsTextField.text!)"){
            self.view.endEditing(true)
            self.emailAdrsTextField.resignFirstResponder()
            self.nextBtn.isHidden = false
            return true
        }else{
//            self.emailAdrsTextField.text = ""
//            self.emailAdrsTextField.becomeFirstResponder()
//            return false
            self.emailAdrsTextField.resignFirstResponder()
            self.nextBtn.isHidden = false
            return true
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

    @IBAction func nextBtnTapped(_ sender: Any) {
        let pageObj = CallParsingFunction()
        self.createSpinnerView(child)
        pageObj.forgotPassword(email: "\(self.emailAdrsTextField.text!)", onSuccess: {response in
            print(response)
            let status: String = "\(response.value(forKey: "status")!)"
            if (status == "true"){
                self.removeSpinnerView(self.child)
                let alert = UIAlertController(title: "", message: self.language.value(forKey: "forgot_pwd_suc") as? String ?? "Your password details has been sent to your email.", preferredStyle: .alert)
                let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
                    let pagenaviObj = SigninFrontPage()
                    pagenaviObj.modalPresentationStyle = .fullScreen
                    self.navigationController?.pushViewController(pagenaviObj, animated: true)
                }
                alert.addAction(action)
                self.present(alert, animated: true, completion: nil)
                
            }
            else {
                self.removeSpinnerView(self.child)
                let alert = UIAlertController(title: "Login", message: response.value(forKey: "message") as? String, preferredStyle: .alert)
                let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
                    self.emailAdrsTextField.text = ""
                    self.nextBtn.isHidden = true
                    self.emailAdrsTextField.becomeFirstResponder()
                }
                alert.addAction(action)
                self.present(alert, animated: true, completion: nil)
            }
        }, onFailure: { errorResponse in
            self.removeSpinnerView(self.child)
            print(errorResponse!)
        })
    }

}
