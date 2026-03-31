//
//  ResidenceAddressPage.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 13/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit
import DropDown
class ResidenceAddressPage: UIViewController {

    @IBOutlet weak var countryDropDownButton: UIButton!
    @IBOutlet weak var stackViewBottomConst: NSLayoutConstraint!
    @IBOutlet weak var saveButton: UIButton!
    @IBOutlet weak var zipCodeTextField: UITextField!
    @IBOutlet weak var zipCodeLabel: UILabel!
    @IBOutlet weak var stateTextField: UITextField!
    @IBOutlet weak var stateLabel: UILabel!
    @IBOutlet weak var cityTextField: UITextField!
    @IBOutlet weak var cityLabel: UILabel!
    @IBOutlet weak var optionalDetailsLabel: UILabel!
    @IBOutlet weak var optionalDetailsTextField: UITextField!
    @IBOutlet weak var streetTextField: UITextField!
    @IBOutlet weak var streetLabel: UILabel!
    @IBOutlet weak var countryTextField: UITextField!
    @IBOutlet weak var countryTitleLabel: UILabel!
    var profileDict = NSDictionary()
    var adminDict = NSMutableDictionary()
    var countryID = "173"
    let dropDown = DropDown()

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        self.configUI()
        self.loadResidenceData()

    }
    override func viewWillDisappear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = true
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    
    func loadResidenceData() {
        print(profileDict)
        if self.countryTextField.text == "" && self.streetTextField.text == "" && self.cityTextField.text == "" && self.stateTextField.text == "" && self.zipCodeTextField.text == "" {
            self.countryTextField.text = "Philippines"
        }else{
            self.countryTextField.text = self.profileDict.value(forKey: "country_name") as? String ?? ""
        }
        self.streetTextField.text = self.profileDict.value(forKey: "address_one") as? String ?? ""
        self.optionalDetailsTextField.text = self.profileDict.value(forKey: "address_two") as? String ?? ""
        self.cityTextField.text = self.profileDict.value(forKey: "city") as? String ?? ""
        self.stateTextField.text = self.profileDict.value(forKey: "state") as? String ?? ""
        self.zipCodeTextField.text = self.profileDict.value(forKey: "zipcode") as? String ?? ""
        /*
        configDropDownView()
        */
        self.countryTextField.isUserInteractionEnabled = false
    }
    func configDropDownView() {
        dropDown.anchorView = self.countryTextField // UIView or UIBarButtonItem
        dropDown.hide()
        let countryVal = self.adminDict.object(forKey: "country") as! [Any]
        var countryArray = [String]()
        for country in countryVal {
            let countryDict = country as! Dictionary<String, Any>
            countryArray.append(countryDict["name"] as? String ?? "")
        }
        // The list of items to display. Can be changed dynamically
        dropDown.dataSource = countryArray
        dropDown.selectionAction = { [unowned self] (index: Int, item: String) in
            self.countryTextField.text = item
            let countryVal = countryVal[index] as! Dictionary<String, Any>
            self.countryID = "\(countryVal["id"] as? Int ?? 0)"

          print("Selected item: \(item) at index: \(index) self.countryID:\(self.countryID)")
        }
        
        // Will set a custom width instead of the anchor view width
        dropDown.width = self.countryTextField.frame.width
        self.countryTextField.inputView = dropDown
    }
    
    @IBAction func countryDropDownBtnAct(_ sender: UIButton) {
        /*
        if self.dropDown.isHidden == true {
            self.dropDown.show()
        }
        else {
            self.dropDown.hide()
        }
        */
    }
    func configUI() {
        self.navigationController?.isNavigationBarHidden = false
        self.navigationController?.customRightBarButtonView(title: "", fColor: "TitleColor", fontName: fontRegular16, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)

        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)

        self.countryTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "country")
        self.countryTextField.config(color: UIColor(named: "TitleColor") ?? .white, align: .left, placeHolder: "", Font: regularFont)
        self.streetLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "street")
        self.streetTextField.config(color: UIColor(named: "TitleColor") ?? .white, align: .left, placeHolder: "", Font: regularFont)
        
        self.optionalDetailsLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "apt_suite")
        self.optionalDetailsTextField.config(color: UIColor(named: "TitleColor") ?? .white, align: .left, placeHolder: "", Font: regularFont)
        self.cityLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "city")
        self.cityTextField.config(color: UIColor(named: "TitleColor") ?? .white, align: .left, placeHolder: "", Font: regularFont)
        self.stateLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "state")
        self.stateTextField.config(color: UIColor(named: "TitleColor") ?? .white, align: .left, placeHolder: "", Font: regularFont)
        self.zipCodeLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "zip_code")
        self.zipCodeTextField.config(color: UIColor(named: "TitleColor") ?? .white, align: .left, placeHolder: "", Font: regularFont)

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
        self.stackViewBottomConst.constant = 20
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
        self.view.endEditing(true)
        print("ckkkh")
        if self.countryTextField.text == "" || self.streetTextField.text == "" || self.cityTextField.text == "" || self.stateTextField.text == "" {
            let alert = UIAlertController(title: "", message: (Utility().language().value(forKey: "fill_fields") as? String ?? "fill_fields"), preferredStyle: .alert)
            let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
            }
            alert.addAction(action)
            self.present(alert, animated: true, completion: nil)
        }
        else {
            
            var param = Parameters()
            param["zipcode"] = ""
            param["country_id"] = self.countryID
            param["address_one"] = self.streetTextField.text!
            param["address_two"] = self.optionalDetailsTextField.text!
            param["city"] = self.cityTextField.text
            param["state"] = self.stateTextField.text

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
extension ResidenceAddressPage: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool
    {
        if textField == streetTextField {
            self.optionalDetailsTextField.becomeFirstResponder()
        }
        else if textField == optionalDetailsTextField {
            self.cityTextField.becomeFirstResponder()
        }
        else if textField == cityTextField {
            self.stateTextField.becomeFirstResponder()
        }
        else if textField == stateTextField {
            self.zipCodeTextField.becomeFirstResponder()
        }
        else if textField == zipCodeTextField {
            self.zipCodeTextField.resignFirstResponder()
        }
        return true
    }
    @objc func viewGestureAct() {
        self.view.endEditing(true)
    }
    func textFieldDidBeginEditing(_ textField: UITextField) {
        
    }
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        return true
    }
}
