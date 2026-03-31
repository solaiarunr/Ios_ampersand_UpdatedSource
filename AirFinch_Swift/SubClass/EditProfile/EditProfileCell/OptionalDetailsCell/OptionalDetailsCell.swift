//
//  OptionalDetailsCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 17/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit
import DropDown

class OptionalDetailsCell: UITableViewCell {

    @IBOutlet weak var DropView: UIView!
    @IBOutlet weak var shadowView: UIView!
    @IBOutlet weak var locationTitleLabel: UILabel!
    @IBOutlet weak var locationLabel: UILabel!
    @IBOutlet weak var schollTitleLabel: UILabel!
    @IBOutlet weak var schoolLabel: UILabel!
    @IBOutlet weak var workTitleLabel: UILabel!
    @IBOutlet weak var workLabel: UILabel!
    @IBOutlet weak var languagesTitleLabel: UILabel!
    @IBOutlet weak var languageLabel: UILabel!
    @IBOutlet weak var timezoneTitleLabel: UILabel!
    @IBOutlet weak var timezoneLabel: UILabel!
    @IBOutlet weak var emergencyContactButton: UIButton!
    @IBOutlet weak var residenceButton: UIButton!
    
    @IBOutlet weak var timeZoneButton: UIButton!
    @IBOutlet weak var languageButton: UIButton!
    @IBOutlet weak var schoolButton: UIButton!
    @IBOutlet weak var workButton: UIButton!
    @IBOutlet weak var locationButton: UIButton!
    let dropDown = DropDown()
    var onTapbutton: (() -> Void)?
    @IBOutlet weak var accountView: UIView!
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
    }
    func configUI() {
        // Shadow View
        self.shadowView.elevationEffect()
        self.locationTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular16, align: .left, text: "location")
        self.locationLabel.config(color: UIColor(named: "primary") ?? .white, font: fontRegular16, align: .left, text: "location")
        self.schollTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular16, align: .left, text: "school")
        self.schoolLabel.config(color: UIColor(named: "primary") ?? .white, font: fontRegular16, align: .left, text: "school")
        self.workTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular16, align: .left, text: "work")
        self.workLabel.config(color: UIColor(named: "primary") ?? .white, font: fontRegular16, align: .left, text: "work")
        self.languagesTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular16, align: .left, text: "languages_known")
        self.languageLabel.config(color: UIColor(named: "primary") ?? .white, font: fontRegular16, align: .left, text: "languages_known")
        self.timezoneTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular16, align: .left, text: "time_zone")
        self.timezoneLabel.config(color: UIColor(named: "primary") ?? .white, font: fontRegular16, align: .left, text: "time_zone")

        // Verify Details
        self.emergencyContactButton.config(color: UIColor(named: "primary") ?? .white, font: fontRegular16, align: .left, title: "emergency_contact")
        self.residenceButton.config(color: UIColor(named: "primary") ?? .white, font: fontRegular16, align: .left, title: "residence_address")
        self.DropView.layer.borderColor = UIColor(named: "primary")?.cgColor
        self.DropView.layer.borderWidth = 1.0 // Set border width
        self.DropView.layer.cornerRadius = 5.0 // Optional: Set corner radius
        self.DropView.clipsToBounds = true
        self.locationLabel.isUserInteractionEnabled = true
        self.schoolLabel.isUserInteractionEnabled = true
        self.workLabel.isUserInteractionEnabled = true
        self.schoolButton.addTarget(self, action: #selector(dropDownBtnAct), for: .touchUpInside)
        configDropDownView(self.schoolLabel)

    }
    func loadData(_ profileDataDict: NSMutableDictionary, index: IndexPath) {
        if index.section == 4/*index.section == 3 */{
            self.accountView.isHidden = true
            self.locationLabel.text = profileDataDict.object(forKey: "live_address") as? String ?? ""
            self.schoolLabel.text = profileDataDict.object(forKey: "school") as? String ?? ""
            self.workLabel.text = profileDataDict.object(forKey: "work") as? String ?? ""
            
            var languageArray = NSMutableArray ()
            languageArray.add([profileDataDict.object(forKey: "languages")])
            let dummy = NSMutableArray ()
            dummy.add(languageArray.value(forKey: "name"))
            var lanStr = dummy.componentsJoined(by: ",")
            lanStr = lanStr.replacingOccurrences(of: "\n", with: "", options: NSString.CompareOptions.literal, range: nil)
            lanStr = lanStr.replacingOccurrences(of: "\"", with: "", options: NSString.CompareOptions.literal, range: nil)
            lanStr = lanStr.replacingOccurrences(of: "  ", with: "", options: NSString.CompareOptions.literal, range: nil)
            lanStr = lanStr.replacingOccurrences(of: "(", with: "", options: NSString.CompareOptions.literal, range: nil)
            lanStr = lanStr.replacingOccurrences(of: ")", with: "", options: NSString.CompareOptions.literal, range: nil)
            if profileDataDict.object(forKey: "languages") as? Array<Any> == nil {
                self.languageLabel.text = ""
            }
            else {
                self.languageLabel.text = (lanStr as NSString) as String
            }
            
            if let timeZoneDict = profileDataDict.object(forKey: "timezone") as? Dictionary<String, Any> {
                self.timezoneLabel.text = timeZoneDict["time_zone"] as? String ?? ""
            }
        }else {
            self.accountView.isHidden = false
            self.workLabel.textAlignment = .left
            self.schoolLabel.textAlignment = .left
            self.languageLabel.textAlignment = .left
            self.workLabel.text = profileDataDict.object(forKey: "account_holder_name") as? String ?? ""
            self.schoolLabel.text = profileDataDict.object(forKey: "bank_code") as? String ?? ""
            self.languageLabel.text = profileDataDict.object(forKey: "account_number") as? String ?? ""
            self.workTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular16, align: .left, text: "account_name")
            self.schollTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular16, align: .left, text: "bank_code")
            self.languagesTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular16, align: .left, text: "account_number")
        }
    }
    
    
    func payoutPrefer(_ profileDataDict: NSMutableDictionary){
        self.accountView.isHidden = false
        self.workLabel.textAlignment = .left
        self.schoolLabel.textAlignment = .left
        self.languageLabel.textAlignment = .left
        self.workLabel.text = profileDataDict.object(forKey: "account_holder_name") as? String ?? ""
        let countryArray = ["GCash", "PayMaya", "Banco De Oro Unibank, Inc.", "Bank of the Philippine Islands (BPI)", "Metropolitan Bank and Trust Company (Metrobank)"]
        let countryCodeArray = ["PH_GCASH", "PH_PAYMAYA", "PH_BDO", "PH_BPI", "PH_MET"]

        if let bankCode = profileDataDict.object(forKey: "bank_code") as? String,
           let index = countryCodeArray.firstIndex(of: bankCode) {
            self.schoolLabel.text = countryArray[index]
        }else{
            self.schoolLabel.text = (Utility().language().value(forKey: "Select Bank") as? String ?? "Select Bank")
        }
//        self.schoolLabel.text = profileDataDict.object(forKey: "bank_code") as? String ?? ""
        self.languageLabel.text = profileDataDict.object(forKey: "account_number") as? String ?? ""
        self.workTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular16, align: .left, text: "account_name")
        self.schollTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular16, align: .left, text: "bank_code")
        self.languagesTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular16, align: .left, text: "account_number")
    }
@objc func dropDownBtnAct() {
//    if dropDown.isHidden == true {
//        self.dropDown.show()
//    }
//    else {
//        dropDown.hide()
//    }
    print("onTapbutton")
    self.onTapbutton?()
}
func configDropDownView(_ label: UILabel) {
    dropDown.anchorView = label
    dropDown.hide()
    let countryArray = ["GCash","PayMaya","Banco De Oro Unibank, Inc.","Bank of the Philippine Islands (BPI)","Metropolitan Bank and Trust Company (Metrobank)"]
    let countryCodeArray = ["PH_GCASH","PH_PAYMAYA","PH_BDO","PH_BPI","PH_MET"]
     
    dropDown.dataSource = countryArray
    dropDown.bottomOffset = CGPoint(x: 0, y:(dropDown.anchorView?.plainView.bounds.height)!)

    dropDown.selectionAction = { [unowned self] (index: Int, item: String) in
//        label.text = item
        label.text = countryArray[index]
        var param = Parameters()
//        param["bank_code"] = item
        param["bank_code"] = countryCodeArray[index]
        CallParsingFunction().editProfileData(param: param, onSuccess: { (response) in
            print(response)
        }) { (error) in

        }
        print("Selected item: \(item) at index: \(index) countryCodeArray[index] : \(countryCodeArray[index])")
        
        // Will set a custom width instead of the anchor view width
//        self.dropDown.width = shadowView.frame.width
    }
}
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
