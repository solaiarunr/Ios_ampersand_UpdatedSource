//
//  VerifyProfileCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 11/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class VerifyProfileCell: UITableViewCell {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var mailVerifyImageView: UIImageView!
    @IBOutlet weak var mobileNoLabel: UILabel!
    @IBOutlet weak var mobileNoVerifyImageView: UIImageView!
    @IBOutlet weak var resendMailButton: UIButton!
    @IBOutlet weak var identityVerifyTitleLabel: UILabel!
    @IBOutlet weak var identityVerifyImageView: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular17, align: .left, text: "verify_info")
        self.emailLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "mail_address")
        self.mobileNoLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "phone_no")
        self.resendMailButton.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular12, align: .right, title: "resend_verification_mail")
        self.identityVerifyTitleLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regular14, align: .left, text: "identity")
        self.resendMailButton.isHidden = true
        self.mobileNoVerifyImageView.image = #imageLiteral(resourceName: "inactive_image")
        self.mailVerifyImageView.image = #imageLiteral(resourceName: "inactive_image")
        self.identityVerifyImageView.image = #imageLiteral(resourceName: "inactive_image")
        // Initialization code
    }
    func configData(_ profileDataDict: NSMutableDictionary) {
        if let phone_verify_status = profileDataDict.value(forKey: "phone_verified") as? String {
            if phone_verify_status == "true" {
                self.mobileNoVerifyImageView.image = #imageLiteral(resourceName: "active_image")
                
            }
            else {
                self.mobileNoVerifyImageView.image = #imageLiteral(resourceName: "inactive_image")
                
            }
        }
        if let mail_verify_status = profileDataDict.value(forKey: "email_verified") as? String {
            if mail_verify_status == "true" {
                self.mailVerifyImageView.image = #imageLiteral(resourceName: "active_image")
            }
            else {
                self.mailVerifyImageView.image = #imageLiteral(resourceName: "inactive_image")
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
