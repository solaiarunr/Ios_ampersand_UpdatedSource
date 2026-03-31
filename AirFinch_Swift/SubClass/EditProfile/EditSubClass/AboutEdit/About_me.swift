//
//  About_me.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 11/06/18.
//  Copyright © 2018 BTMani. All rights reserved.
//

import UIKit
import DropDown


class About_me: UIViewController {
    
    @IBOutlet weak var edit1Button: UIButton!
    @IBOutlet weak var editView: UIView!
    @IBOutlet weak var stackViewBottomConst: NSLayoutConstraint!
    @IBOutlet weak var edit1StackView: UIStackView!
    @IBOutlet weak var edit1TextField: UITextField!
    @IBOutlet weak var edit1TextView: UITextView!
    @IBOutlet weak var edit1Label: UILabel!
    
    @IBOutlet weak var edit2StackView: UIStackView!
    @IBOutlet weak var edit2Label: UILabel!
    @IBOutlet weak var edit2TextField: UITextField!
    @IBOutlet weak var saveButton: UIButton!
    
    @IBOutlet weak var heightConst: NSLayoutConstraint!
    var viewType = ""
    var profileDict = NSMutableDictionary ()
    var selectedTimeZone = ""
    var adminDict = NSMutableDictionary()
    let dropDown = DropDown()

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
        self.configUI()
        
    }
    override func viewWillDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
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
        //        self.bgView.frame.size.height = self.view.frame.size.height + keyboardFrame.height
    }
    func configUI() {
        self.navigationController?.customRightBarButtonView(title: "", fColor: "TitleColor", fontName: fontRegular16, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        
        self.edit1TextField.config(color: UIColor(named: "secondary_text") ?? .white, align: .left, placeHolder: "", Font: fontRegular18)
        self.edit2TextField.config(color: UIColor(named: "secondary_text") ?? .white, align: .left, placeHolder: "", Font: fontRegular18)
        self.edit1TextView.config(color: UIColor(named: "secondary_text") ?? .white, font: fontRegular18, align: .left, text: "")
        
        if viewType == "edit_name" {
            self.edit1TextView.isHidden = true
            self.editView.isHidden = false
            self.edit2StackView.isHidden = false
            self.edit1StackView.isHidden = false
            
            self.edit1Label.config(color: UIColor(named: "primary_text") ?? .white, font: tableHeaderFont, align: .left, text: "firstname")
            self.edit2Label.config(color: UIColor(named: "primary_text") ?? .white, font: tableHeaderFont, align: .left, text: "lastname")
            self.edit1TextField.text = self.profileDict.value(forKey: "full_name") as? String
            self.edit2TextField.text = self.profileDict.value(forKey: "last_name") as? String
        }
        else if viewType == "edit_about" {
            self.edit1Label.config(color: UIColor(named: "primary_text") ?? .white, font: tableHeaderFont, align: .left, text: "about_me")
            self.edit1TextView.isHidden = false
            self.editView.isHidden = true
            self.edit1StackView.isHidden = false
            self.edit2StackView.isHidden = true
            self.edit1TextView.text = self.profileDict.value(forKey: "about_me") as? String
        }
        else if viewType == "time_zone" {
            self.edit1Label.config(color: UIColor(named: "primary_text") ?? .white, font: tableHeaderFont, align: .left, text: "time_zone")
            self.edit1Button.isHidden = false
            self.edit1TextView.isHidden = true
            self.editView.isHidden = false
            configDropDownView()
            self.edit1StackView.isHidden = false
            self.edit2StackView.isHidden = true
            self.edit1TextField.placeholder = Utility().language().value(forKey: "time_zone") as? String ?? ""
            self.edit1TextField.text = self.selectedTimeZone
            self.edit1TextField.textFieldWithShowAct(title: "", image: #imageLiteral(resourceName: "download"))
        }
        else {
            self.edit1Label.config(color: UIColor(named: "primary_text") ?? .white, font: tableHeaderFont, align: .left, text: viewType)
            self.edit1TextView.isHidden = false
            self.editView.isHidden = true
            self.edit1StackView.isHidden = false
            self.edit2StackView.isHidden = true
            if viewType == "location" {
                self.edit1TextView.text = self.profileDict.value(forKey: "live_address") as? String
            }
            else if viewType == "school" {
                self.edit1TextView.text = self.profileDict.value(forKey: "school") as? String
            }
            else if viewType == "work" {
                self.edit1TextView.text = self.profileDict.value(forKey: "work") as? String
            }
            else if viewType == "bank_code" {
                self.edit1TextView.text = self.profileDict.value(forKey: "bank_code") as? String
            }
            else if viewType == "account_name" {
                self.edit1TextView.text = self.profileDict.value(forKey: "account_holder_name") as? String
            }
            else if viewType == "account_number" {
                self.edit1TextView.text = self.profileDict.value(forKey: "account_number") as? String
                self.edit1TextView.keyboardType = .phonePad
            }
        }
        
        self.saveButton.config(color: UIColor(named: "White") ?? .white, font: regularFont, align: .center, title: "save")
        self.saveButton.backgroundColor = UIColor(named: "AppColor") ?? .white
        self.saveButton.layer.cornerRadius = 3
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillShow(sender:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillHide(sender:)), name: UIResponder.keyboardWillHideNotification, object: nil)
        
//        self.view.addGestureRecognizer(UIGestureRecognizer(target: self, action: #selector(self.viewGestureAct)))
    }
    @objc func viewGestureAct() {
        self.view.endEditing(true)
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
    func timeZoneToJson() -> String? {
        let timeZoneArr = (self.adminDict.object(forKey: "time_zone") as! [Any])
        for timeZone in timeZoneArr {
            let zone = timeZone as! Dictionary<String, Any>
            if (zone["zone"] as? String ?? "") == self.selectedTimeZone {
                return "\(zone["id"] as? Int ?? 0)"
            }
        }
        return ""
    }
    func configDropDownView() {
        dropDown.anchorView = self.edit1TextField // UIView or UIBarButtonItem
        dropDown.hide()
        let timeZoneArr = (self.adminDict.object(forKey: "time_zone") as! [Any])
        var timeZoneArray = [String]()
        for timeZone in timeZoneArr {
            let timeZoneDict = timeZone as! Dictionary<String, Any>
            timeZoneArray.append(timeZoneDict["zone"] as? String ?? "")
            
        }
        // The list of items to display. Can be changed dynamically
        dropDown.dataSource = timeZoneArray
        dropDown.selectionAction = { [unowned self] (index: Int, item: String) in
            self.edit1TextField.text = item
            let timeZoneVal = timeZoneArr[index] as! Dictionary<String, Any>
            self.selectedTimeZone = "\(timeZoneVal["zone"] as? String ?? "")"

          print("Selected item: \(item) at index: \(index)")
        }
        
        // Will set a custom width instead of the anchor view width
        dropDown.width = self.edit1TextField.frame.width
        self.edit1TextField.inputView = dropDown
    }
    @IBAction func saveButtonAct(_ sender: UIButton)
    {
        var isValid = false
        var param = Parameters()
        self.view.endEditing(true)
        if viewType == "edit_name" {
            if self.edit1TextField.text == "" || self.edit2TextField.text == "" {
                isValid = false
            }
            else {
                isValid = true
            }
            param["full_name"] = self.edit1TextField.text!
            param["last_name"] = self.edit2TextField.text!
        }
        else if viewType == "edit_about" {
            if self.edit1TextView.text == ""  || self.edit1TextView.text.count > 250{
                isValid = false
            }
            else {
                isValid = true
            }
            param["about_me"] = self.edit1TextView.text!
        }
        else if viewType == "time_zone" {
            isValid = true
            param["timezone_id"] = timeZoneToJson() ?? ""
        }
        else {
            if self.edit1TextView.text == "" {
                if viewType == "school" || viewType == "work"{
                    isValid = true
                }else{
                    isValid = false
                }
            }
            else {
                isValid = true
            }
            
            if viewType == "location" {
                param["live_address"] = self.edit1TextView.text!
            }
            else if viewType == "school" {
                param["school"] = self.edit1TextView.text!
            }
            else if viewType == "work" {
                param["work"] = self.edit1TextView.text!
            }
            if viewType == "bank_code" {
                param["bank_code"] = self.edit1TextView.text!
            }
            else if viewType == "account_name" {
                
                param["account_holder_name"] = self.edit1TextView.text!
            }
            else if viewType == "account_number" {
                param["account_number"] = self.edit1TextView.text!
            }
        }
         
        if isValid == true {
            CallParsingFunction().editProfileData(param: param, onSuccess: { (response) in
                Utility().stopAnimation(viewController: self)
                self.navigationController?.popViewController(animated: true)
                print(response)
            }) { (error) in
                
            }
        }
        else {
            if viewType == "edit_about" &&  self.edit1TextView.text.count > 250 {
                self.view.makeToast(Utility().language().value(forKey: "about_max_char") as? String ?? "about_max_char")
            }
            else {
                let alert = UIAlertController(title: "", message: Utility().language().value(forKey: "fill_fields") as? String ?? "fill_fields", preferredStyle: .alert)
                let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
                }
                alert.addAction(action)
                self.present(alert, animated: true, completion: nil)

            }
        }
    }
    
    @IBAction func edit1ButtonAct(_ sender: UIButton) {
        if dropDown.isHidden {
            dropDown.show()
        }
        else {
            dropDown.hide()
        }
    }
}
extension About_me: UITextFieldDelegate, UITextViewDelegate {
    
    // TextField Delegate
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if viewType == "edit_name" {
            if textField == edit1TextField {
                edit2TextField.becomeFirstResponder()
            }
            else {
                textField.resignFirstResponder()
            }
        }
        else {
            textField.resignFirstResponder()
        }
        return true
    }
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField.keyboardType != .numberPad {
            for scalar in string.unicodeScalars {
                if scalar.properties.isEmoji {
                    return false
                }
            }
        }
        return true
    }
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        
        if viewType == "account_number" {
            
        }else {
            if textView.keyboardType != .numberPad {
                for scalar in text.unicodeScalars {
                    if scalar.properties.isEmoji {
                        return false
                    }
                }
            }
        }
        
        if viewType == "edit_about" {
            if text == "\n" {
                return false
            }
            
            let newText = (textView.text as NSString).replacingCharacters(in: range, with: text)
            let numberOfChars = newText.count
            if numberOfChars < 250 {
            }
            else {
                self.view.endEditing(true)
                self.view.makeToast(Utility().language().value(forKey: "about_max_char") as? String ?? "about_max_char")
            }
            return numberOfChars < 250    // 10 Limit Value
        }else if viewType == "account_number" {
            textView.keyboardType = .phonePad
            
        }
        return true
    }
    func textViewDidChange(_ textView: UITextView) {

        let size = textView.bounds.size
        let newSize = textView.sizeThatFits(CGSize(width: size.width, height: CGFloat.greatestFiniteMagnitude))
            
        // Resize the cell only when cell's size is changed
        if size.height != newSize.height {
            UIView.setAnimationsEnabled(false)
            UIView.setAnimationsEnabled(true)
            if size.height >= 150 {
                textView.isScrollEnabled = true
            }
            else {
                textView.isScrollEnabled = false
            }
        }
    }
}
