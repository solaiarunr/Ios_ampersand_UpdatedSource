//
//  HSTextField+UITextField.swift
//  HSTaxiUserApp
//
//  Created by APPLE on 10/03/18.
//  Copyright © 2018 APPLE. All rights reserved.
//

import Foundation
import UIKit

extension UITextField{

//MARK: configure textField
    public func config(color:UIColor, align:NSTextAlignment,placeHolder:String, Font: UIFont?){
    self.textColor = color
    self.textAlignment = align
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
            if align == .left {
                self.textAlignment = .right
            }
            else if align == .right {
                self.textAlignment = .left
            }
        }
    self.placeholder = Utility().language().value(forKey: placeHolder) as? String
        self.font = Font ?? UIFont.systemFont(ofSize: 14)
    }
    func textFieldWithShowAct(title: String, image: UIImage?) {
        let button = UIButton(type: .custom)
        button.frame = CGRect(x: CGFloat(self.frame.size.width - 25), y: CGFloat(5), width: CGFloat(40), height: CGFloat(40))
        button.imageEdgeInsets = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        if title != "" {
            button.setTitle(Utility().language().value(forKey: title) as? String, for: .normal)
        }
        else {
            button.setImage(image, for: .normal)
        }
        button.addTarget(self, action: #selector(showButtonAct), for: .touchUpInside)
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
            button.config(color: UIColor(named: "third_text") ?? .white, font: regularFont, align: .left, title: title)
            self.leftViewMode = .always
            self.leftView = button
        }
        else {
            button.config(color: UIColor(named: "third_text") ?? .white, font: regularFont, align: .right, title: title)
            self.rightViewMode = .always
            self.rightView = button
        }
    }
    @objc func showButtonAct(_ sender: UIButton) {
        if sender.tag == 0 {
            self.isSecureTextEntry = false
            sender.tag = 1
            sender.config(color: UIColor(named: "secondary_text") ?? .white, font: regularFont, align: .right, title: "hide")
        }
        else {
            sender.config(color: UIColor(named: "secondary_text") ?? .white, font: regularFont, align: .right, title: "show")
            self.isSecureTextEntry = true
            sender.tag = 0
        }
    }
    //MARK: Rounded radius
    func cornerRoundRadius() {
        self.layer.cornerRadius = self.frame.size.height/2
        self.clipsToBounds = true
    }
    //minimum radius
    func cornerMiniumRadius() {
        self.layer.cornerRadius = 5
        self.clipsToBounds = true
    }
    // set border
    func setBorder() {
        self.layer.borderWidth = 1
        self.layer.borderColor = UIColor.white.cgColor
    }
    //MARK: email Validation
    func isValidEmail() -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailTest = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailTest.evaluate(with: self.text)
    }
    //MARK: left padding
    func setLeftPadding(){
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: self.frame.size.height))
        self.leftView = paddingView
        self.leftViewMode = .always
    }
  
    //MARK: check textfield is empty
    func isEmpty() -> Bool {
        if  (self.text! == "") || (self.text! == "NULL") || (self.text! == "(null)")  || (self.text! == "<null>") || (self.text! == "Json Error") || (self.text! == "0") || (self.text!.isEmpty) ||  self.text!.trimmingCharacters(in: .whitespaces).isEmpty {
            return true
        }
        return false
    }
    // add Done button to keyboard
    @IBInspectable var doneAccessory: Bool{
        get{
            return self.doneAccessory
        }
        set (hasDone) {
            if hasDone{
                addDoneButtonOnKeyboard()
            }
        }
    }
    
    func addDoneButtonOnKeyboard()
    {
        let doneToolbar: UIToolbar = UIToolbar(frame: CGRect.init(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 50))
        doneToolbar.barStyle = .default
        
        let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let done: UIBarButtonItem = UIBarButtonItem(title: "Done", style: .done, target: self, action: #selector(self.doneButtonAction))
        
        let items = [flexSpace, done]
        doneToolbar.items = items
        doneToolbar.sizeToFit()
        
        self.inputAccessoryView = doneToolbar
    }
    
    @objc func doneButtonAction()
    {
        self.resignFirstResponder()
    }
}
extension UITextView {
    // add Done button to keyboard
    @IBInspectable var doneAccessory: Bool{
        get{
            return self.doneAccessory
        }
        set (hasDone) {
            if hasDone{
                addDoneButtonOnKeyboard()
            }
        }
    }
    
    func addDoneButtonOnKeyboard()
    {
        let doneToolbar: UIToolbar = UIToolbar(frame: CGRect.init(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 50))
        doneToolbar.barStyle = .default
        
        let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let done: UIBarButtonItem = UIBarButtonItem(title: "Done", style: .done, target: self, action: #selector(self.doneButtonAction))
        
        let items = [flexSpace, done]
        doneToolbar.items = items
        doneToolbar.sizeToFit()
        
        self.inputAccessoryView = doneToolbar
    }
    
    @objc func doneButtonAction()
    {
        self.resignFirstResponder()
    }
}
