//
//  userProfileFirstCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 02/06/18.
//  Copyright © 2018 BTMani. All rights reserved.
//

import UIKit

class userProfileFirstCell: UITableViewCell
{
    @IBOutlet var locationLbl: UILabel!
    @IBOutlet weak var lineview: UIView!
    @IBOutlet var userNameLbl: UILabel!
    @IBOutlet weak var aboutLbl: UILabel!
    @IBOutlet weak var userImage: UIImageView!
    @IBOutlet weak var userDetailsStackView: UIStackView!
    
    override func awakeFromNib()
    {
        self.userNameLbl.config(color: UIColor(named: "TitleColor") ?? .white, font: titleFont, align: .left, text: "firstname")
        self.locationLbl.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "firstname")
        self.aboutLbl.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "firstname")
        //        userNameLbl.font = boldLargeFont
        //        userNameLbl.textColor = TextDarkColor
        //        locationLbl.font = regularFont
        //        locationLbl.textColor = TextLightColor
        self.lineview.backgroundColor = UIColor(named: "divider")
        super.awakeFromNib()
        // Initialization code
    }
    func configProfileData(_ data: UserData, viewTag: Int) {
        if viewTag == 0 {
            self.lineview.isHidden = false
            self.lineview.backgroundColor = .clear
            self.aboutLbl.isHidden = true
            self.userImage.isHidden = false
            self.userNameLbl.isHidden = false
            self.locationLbl.isHidden = false
            self.locationLbl.textColor = UIColor(named: "primary_text") ?? .white

            let fristNameStr : String = data.first_name
//            let lastName : String = data.last_name
            self.userNameLbl.text = "\(fristNameStr)"
            self.locationLbl.text = "View and edit profile"
            
            self.userImage.sd_setImage(with: URL(string: data.user_image), placeholderImage:nil)
        }
    }
    func configReportView() {
        self.userImage.isHidden = true
        self.userDetailsStackView.axis = .horizontal
        self.userNameLbl.isHidden = true
        self.locationLbl.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "report_user")
        self.aboutLbl.config(color: UIColor(named: "accent") ?? .white, font: regularFont, align: .right, text: "report")
    }
    func configData(_ profileDataDict: NSMutableDictionary, viewTag: Int, indexTag: Int) {
        self.locationLbl.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular16, align: .left, text: "")
         if viewTag == 1 {
            self.lineview.isHidden = false
            if indexTag == 0 {
                self.aboutLbl.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "firstname")

                let fristNameStr : String = (profileDataDict.object(forKey: "full_name") as? String)!
//                let lastName : String = (profileDataDict.object(forKey: "last_name") as? String)!
                
                if let adress_status = profileDataDict.object(forKey: "profile_verified") as? String {
                    self.userNameLbl.setImageWithLabel(adress_status, userName: fristNameStr)
                    /*if adress_status == "true" {
                        let imageAttachment = NSTextAttachment()
                        imageAttachment.image = UIImage(named:"verification_image")
                        let imageOffsetY: CGFloat = -1.0
                        imageAttachment.bounds = CGRect(x: 0, y: imageOffsetY, width: imageAttachment.image!.size.width, height: imageAttachment.image!.size.height)
                        let attachmentString = NSAttributedString(attachment: imageAttachment)
                        let completeText = NSMutableAttributedString(string: "")
                        let myString = "\(fristNameStr) "
                        let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: myString)
                        completeText.append(attributedString)
                        completeText.append(attachmentString)
                       self.userNameLbl.attributedText = completeText
                    }else {
                        self.userNameLbl.text = "\(fristNameStr)"
                    }*/
                }else {
                    self.userNameLbl.text = "\(fristNameStr)"
                }
                
                
                self.userNameLbl.isHidden = false
                self.aboutLbl.isHidden = false
                self.locationLbl.isHidden = false
                if let adress_status = profileDataDict.object(forKey: "shipping_address") as? NSDictionary {
                    
                    if adress_status.value(forKey: "city") as? String ?? "" == ""{
                        self.locationLbl.isHidden = true
                    }else{
                        self.locationLbl.isHidden = false
                        self.locationLbl.text = "\(adress_status.value(forKey: "address_two") as? String ?? "")" + ", " + "\(adress_status.value(forKey: "city") as? String ?? "")"
                    }
                }else {
                    self.locationLbl.isHidden = true
                }
//                if profileDataDict.object(forKey: "live_address") as? String == nil{
//                    self.locationLbl.isHidden = true
//                }
//                else {
//                    self.locationLbl.text = profileDataDict.object(forKey:"live_address") as? String ?? ""
//
//                }
                if let about_me = profileDataDict.object(forKey: "about_me") as? String,about_me.trimmingCharacters(in: .whitespaces).isEmpty{
                    self.aboutLbl.isHidden = true
                }
                else {
                    self.aboutLbl.text = profileDataDict.object(forKey: "about_me") as? String ?? ""
                }
                 
                
            }
            else if indexTag == 1 {
                self.userNameLbl.isHidden = true
                self.aboutLbl.isHidden = true
                self.locationLbl.isHidden = false
                self.locationLbl.text = (Utility().language().value(forKey: "member_since") as? String ?? "") + " " + (profileDataDict.object(forKey: "member_from") as? String ?? "")
            }
            else if indexTag == 2 {
                self.aboutLbl.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "school")
                self.userNameLbl.isHidden = true
                self.aboutLbl.isHidden = false
                self.locationLbl.isHidden = false
                self.locationLbl.text = (Utility().language().value(forKey: "school") as? String ?? "")
                self.aboutLbl.text = profileDataDict.object(forKey: "school") as? String ?? ""
            }
            else if indexTag == 3 {
                self.aboutLbl.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "work")
                self.userNameLbl.isHidden = true
                self.aboutLbl.isHidden = false
                self.locationLbl.isHidden = false
                self.locationLbl.text = (Utility().language().value(forKey: "work") as? String ?? "")
                self.aboutLbl.text = profileDataDict.object(forKey: "work") as? String ?? ""
            }
        }
        
        
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
}
