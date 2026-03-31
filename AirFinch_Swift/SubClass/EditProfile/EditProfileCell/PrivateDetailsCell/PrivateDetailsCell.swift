//
//  PrivateDetailsCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 17/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class PrivateDetailsCell: UITableViewCell {

    @IBOutlet weak var shadowView: UIView!
    @IBOutlet weak var genderTextField: UITextField!
    @IBOutlet weak var genderTitleLabel: UILabel!
    
    @IBOutlet weak var birthDateTitleLabel: UILabel!
    @IBOutlet weak var birthDateTextField: UITextField!
    
    @IBOutlet weak var emailTitleLabel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    
    @IBOutlet weak var phoneTitleLabel: UILabel!
    @IBOutlet weak var phoneLabel: UILabel!
    @IBOutlet weak var phoneTextField: UITextField!
    
    @IBOutlet weak var topStackView: UIStackView!
    @IBOutlet weak var verifyStackView: UIStackView!
    
    
   
    
    @IBOutlet weak var verifyTitleLabel: UILabel!
    @IBOutlet weak var emailVerifyTitleLabel: UILabel!
    @IBOutlet weak var emailVerifyImageView: UIImageView!
    @IBOutlet weak var identityVerifyTitleLabel: UILabel!
    @IBOutlet weak var identityVerifyImageView: UIImageView!
    @IBOutlet weak var mobileVerifyTitleLabel: UILabel!
    @IBOutlet weak var mobileVerifyImageView: UIImageView!
    
    @IBOutlet weak var genderWholeView: UIView!
    @IBOutlet weak var mobileNoWholeView: UIView!
    @IBOutlet weak var birthDateWholeView: UIView!
    
    @IBOutlet weak var resendButton: UIButton!
    
    
    @IBOutlet weak var residenceButton: UIButton!
    @IBOutlet weak var residenceLabel: UILabel!
    
    @IBOutlet weak var separateView: UIView!
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        // Shadow View
        self.shadowView.elevationEffect()

        self.genderTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular16, align: .left, text: "gender")
        self.genderTextField.config(color: UIColor(named: "primary") ?? .white, align: .left, placeHolder: "gender", Font: fontRegular16)
        self.birthDateTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular16, align: .left, text: "birth_date")
        self.birthDateTextField.config(color: UIColor(named: "primary") ?? .white, align: .left, placeHolder: "birth_date", Font: fontRegular16)
        self.resendButton.config(color: UIColor(named: "primary_dark") ?? .white, font: fontRegular12, align: .right, title: "resend_verification_mail")
        self.resendButton.isHidden = true

        self.emailTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular16, align: .left, text: "email")
        self.emailLabel.config(color: UIColor(named: "primary") ?? .white, font: fontRegular16, align: .left, text: "email")
        self.phoneTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular16, align: .left, text: "phone")
//        self.phoneLabel.config(color: UIColor(named: "primary") ?? .white, font: fontRegular16, align: .left, text: "phone")
        self.phoneTextField.config(color: UIColor(named: "primary") ?? .white, align: .left, placeHolder: "enter_phn", Font: fontRegular16)
        self.residenceButton.config(color: UIColor(named: "primary") ?? .white, font: fontRegular16, align: .left, title: "residence_address")
        self.residenceLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular16, align: .left, text: "")
       

        // Verify Details
        self.verifyTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular18, align: .left, text: "verify_info")
        self.emailVerifyTitleLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regular14, align: .left, text: "mail_address")
        self.identityVerifyTitleLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regular14, align: .left, text: "identity")
        self.mobileVerifyTitleLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regular14, align: .left, text: "phone_no")
        self.mobileVerifyImageView.image = #imageLiteral(resourceName: "inactive_image")
        self.emailVerifyImageView.image = #imageLiteral(resourceName: "inactive_image")
        self.identityVerifyImageView.image = #imageLiteral(resourceName: "inactive_image")
        self.genderWholeView.isUserInteractionEnabled = true
        self.mobileNoWholeView.isUserInteractionEnabled = true
        self.birthDateWholeView.isUserInteractionEnabled = true
        
    }
    
    
    func loadData(_ profileDataDict: NSMutableDictionary,isVerify: Bool = false) {
        self.topStackView.isHidden = isVerify
        verifyStackView.isHidden = !isVerify
        self.genderTextField.text = profileDataDict.object(forKey: "gender") as? String ?? ""
        self.birthDateTextField.text = profileDataDict.object(forKey: "date_of_birth") as? String ?? ""
        self.emailLabel.text = profileDataDict.object(forKey: "email") as? String ?? ""
        self.phoneTextField.isUserInteractionEnabled = true
        if !(profileDataDict.object(forKey: "phone") as? String ?? "").contains("+") {
            
            if profileDataDict.object(forKey: "phone") as? String ?? "" != ""{
//                self.phoneLabel.text = "+\(profileDataDict.object(forKey: "phone") as? String ?? "")"
                self.phoneTextField.text = "+\(profileDataDict.object(forKey: "phone") as? String ?? "")"
            }

            
            print("ksbdcbskcbk:\((profileDataDict.object(forKey: "phone") as? String ?? ""))")
        }
        else {
//            self.phoneLabel.text = profileDataDict.object(forKey: "phone") as? String ?? ""
            self.phoneTextField.text = profileDataDict.object(forKey: "phone") as? String ?? ""
        }

        if let phone_verify_status = profileDataDict.value(forKey: "phone_verified") as? String {
            if phone_verify_status == "true" {
                self.mobileVerifyImageView.image = #imageLiteral(resourceName: "active_image")
                self.mobileNoWholeView.isUserInteractionEnabled = true
            }
            else {
                self.mobileVerifyImageView.image = #imageLiteral(resourceName: "inactive_image")
                self.mobileNoWholeView.isUserInteractionEnabled = true
            }
        }
        if let mail_verify_status = profileDataDict.value(forKey: "email_verified") as? String {
            if mail_verify_status == "true" {
                self.emailVerifyImageView.image = #imageLiteral(resourceName: "active_image")
            }
            else {
                self.emailVerifyImageView.image = #imageLiteral(resourceName: "inactive_image")
            }
        }
        
        if let profile_verify_status = profileDataDict.value(forKey: "profile_verified") as? String {
            if profile_verify_status == "true" {
                self.identityVerifyImageView.image = #imageLiteral(resourceName: "active_image")
            }
            else {
                self.identityVerifyImageView.image = #imageLiteral(resourceName: "inactive_image")
            }
        }
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    
}
