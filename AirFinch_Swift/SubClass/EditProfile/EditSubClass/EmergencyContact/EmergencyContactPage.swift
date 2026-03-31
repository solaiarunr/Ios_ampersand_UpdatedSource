//
//  EmergencyContactPage.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 13/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit
import DropDown

class EmergencyContactPage: UIViewController {
    
    @IBOutlet weak var stackViewBottomConst: NSLayoutConstraint!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var nameTextField: UITextField!
    @IBOutlet weak var phoneLabel: UILabel!
    @IBOutlet weak var phoneTextField: UITextField!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var relationshipLabel: UILabel!
    @IBOutlet weak var relationshipTextField: UITextField!
    @IBOutlet weak var saveButton: UIButton!
    
    var profileDict = NSDictionary()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        self.configUI()
        self.loadContactData()

    }
    override func viewWillDisappear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = true
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)

    }
    @objc func dismissPicker()
    {
        self.view.endEditing(true)
        
    }
    func loadContactData() {
        print(profileDict)
        self.nameTextField.text = self.profileDict.value(forKey: "name") as? String ?? ""
        if let phone = self.profileDict.value(forKey: "phone") as? Int {
            self.phoneTextField.text = "\(phone)"
        }
        else {
            self.phoneTextField.text = self.profileDict.value(forKey: "phone") as? String ?? ""
        }
        let toolBar = UIToolbar().ToolbarPiker(mySelect: #selector(self.dismissPicker))
        self.phoneTextField.inputAccessoryView = toolBar

        self.emailTextField.text = self.profileDict.value(forKey: "email") as? String ?? ""
        self.relationshipTextField.text = self.profileDict.value(forKey: "relationship") as? String ?? ""
    }
    
    func configUI() {
        self.navigationController?.isNavigationBarHidden = false
        self.navigationController?.customRightBarButtonView(title: "", fColor: "TitleColor", fontName: fontRegular16, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)

        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)

        self.nameLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "name")
        self.phoneLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "phone")
        self.emailLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "email")
        self.relationshipLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "relationship")
        
        self.nameTextField.config(color: UIColor(named: "TitleColor") ?? .white, align: .left, placeHolder: "name", Font: regularFont)
        self.phoneTextField.config(color: UIColor(named: "TitleColor") ?? .white, align: .left, placeHolder: "phone", Font: regularFont)
        self.emailTextField.config(color: UIColor(named: "TitleColor") ?? .white, align: .left, placeHolder: "email", Font: regularFont)
        self.relationshipTextField.config(color: UIColor(named: "TitleColor") ?? .white, align: .left, placeHolder: "relationship", Font: regularFont)
        
        self.saveButton.config(color: UIColor(named: "White") ?? .white, font: regularFont, align: .center, title: "save")
        self.saveButton.backgroundColor = UIColor(named: "AppColor") ?? .white
        self.saveButton.layer.cornerRadius = 3
        
//        self.view.addGestureRecognizer(UIGestureRecognizer(target: self, action: #selector(self.viewGestureAct)))
//        self.view.isUserInteractionEnabled = true

        
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillShow(sender:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillHide(sender:)), name: UIResponder.keyboardWillHideNotification, object: nil)

    }

    @objc func keyboardWillShow(sender: NSNotification) {
        let info = sender.userInfo!
        let keyboardFrame: CGRect = (info[UIResponder.keyboardFrameEndUserInfoKey] as! NSValue).cgRectValue
        self.stackViewBottomConst.constant = 20 + keyboardFrame.height
        UIView.animate(withDuration: 0.5, animations: { () -> Void in
            self.view.layoutIfNeeded()
        })
        print(self.stackViewBottomConst.constant)
        self.viewDidLayoutSubviews()
    }
    @objc func keyboardWillHide(sender: NSNotification) {
        self.stackViewBottomConst.constant = 15
        print(self.stackViewBottomConst.constant)
        UIView.animate(withDuration: 0.5, animations: { () -> Void in
            self.view.layoutIfNeeded()
        })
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
    
    @IBAction func saveButtonAct(_ sender: UIButton) {
        if self.relationshipTextField.text == "" || self.emailTextField.text == "" || self.nameTextField.text == "" || self.phoneTextField.text == "" {
            let alert = UIAlertController(title: "", message: (Utility().language().value(forKey: "fill_fields") as? String ?? "fill_fields"), preferredStyle: .alert)
            let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
            }
            alert.addAction(action)
            self.present(alert, animated: true, completion: nil)
        }
        else {
            
            var param = Parameters()
            
            param["emergency_email"] = self.emailTextField.text!
            param["emergency_name"] = self.nameTextField.text!
            param["emergency_phone"] = self.phoneTextField.text!
            param["emergency_relationship"] = self.relationshipTextField.text
            CallParsingFunction().editProfileData(param: param, onSuccess: { (response) in
                print(response)
                DispatchQueue.main.async {
                    self.navigationController?.popViewController(animated: true)
                }
            }) { (error) in

            }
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
extension EmergencyContactPage: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool
    {
        if textField == nameTextField {
            self.phoneTextField.becomeFirstResponder()
        }
        else if textField == phoneTextField {
            self.emailTextField.becomeFirstResponder()
        }
        else if textField == emailTextField {
            self.relationshipTextField.becomeFirstResponder()
        }
        else if textField == relationshipTextField {
            self.relationshipTextField.resignFirstResponder()
        }

        return true
    }
    @objc func viewGestureAct() {
        self.view.endEditing(true)
    }
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        return true
    }
}
