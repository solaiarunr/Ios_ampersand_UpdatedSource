//
//  ProfileFirstCell.swift
//  AirFinch_Swift
//
//  Created by BTMani on 26/05/18.
//  Copyright © 2018 BTMani. All rights reserved.
//

import UIKit
import SDWebImage
class ProfileFirstCell: UITableViewCell {

    @IBOutlet weak var userImageView: UIImageView!
    @IBOutlet weak var usernameLabel: UILabel!
//    @IBOutlet weak var lineView: UIView!

    @IBOutlet weak var viewButton: UIButton!
    @IBOutlet weak var viewandeditLbl: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        var loginData = [UserData]()
        loginData = [UserDefaultModule.shared.getLoginData()]

        self.usernameLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: semiBold22, align: .left, text: "firstname")
        self.viewandeditLbl.config(color: UIColor(named: "TitleColor") ?? .white, font: regular17, align: .left, text: "view_edit_profile")
        
        
//        let fristNameStr : String = loginData.first?.first_name ?? ""
//        let lastName : String = loginData.first?.last_name ?? ""
//        
//        self.usernameLabel.text = "\(fristNameStr) \(lastName)"
//           
//        let imageAttachment = NSTextAttachment()
//        imageAttachment.image = UIImage(named:"verification_image")
//        let imageOffsetY: CGFloat = -1.0
//        imageAttachment.bounds = CGRect(x: 0, y: imageOffsetY, width: imageAttachment.image!.size.width, height: imageAttachment.image!.size.height)
//        let attachmentString = NSAttributedString(attachment: imageAttachment)
//        let completeText = NSMutableAttributedString(string: "")
//        let myString = "\(fristNameStr) \(lastName)"
//        let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: myString)
//    
////        attributedString.setColorForText(textForAttribute: "(Optional)", withColor: UIColor(named: "gray_color")!)
//
//        completeText.append(attributedString)
//        completeText.append(attachmentString)
//       
//        self.usernameLabel.attributedText = completeText

        self.userImageView.contentMode = .scaleAspectFill

        print("userImageView:\(loginData.first?.user_image ?? "")")
        self.userImageView.sd_setImage(with: URL(string: loginData.first?.user_image ?? ""), placeholderImage:#imageLiteral(resourceName: "placeholder"))

        userImageView.cornerViewRadius()
        
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        
    }
    
    func configureCellWithDetails(userDict:NSDictionary)  {

        usernameLabel.text = "HTS"
        viewandeditLbl.text = "View and Edit"
        userImageView.backgroundColor = UIColor.red

        userImageView.layer.cornerRadius = userImageView.frame.size.height/2
        userImageView.layer.masksToBounds = true
        self.settingFontAndColor()
    }
    
    func settingFontAndColor()
    {
//        lineView.backgroundColor = lineColor
        usernameLabel.font = largeFont
        viewandeditLbl.font = smallFont
        
        usernameLabel.textColor = UIColor(named: "primary_text") ?? .white
        viewandeditLbl.textColor = UIColor(named: "third_text") ?? .white
    }

    
}
