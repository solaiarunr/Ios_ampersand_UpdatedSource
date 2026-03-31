//
//  EditProfileImageCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 17/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit
import SDWebImage

class EditProfileImageCell: UITableViewCell {

    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var editNameButton: UIButton!
    @IBOutlet weak var nameLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    
    func configUI() {
        self.nameLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: UIFont(name: boldFontName, size: 24), align: .center, text: "firstname")
        self.editNameButton.config(color: UIColor(named: "primary_dark") ?? .white, font: fontRegular18, align: .center, title: "edit_name")
//        self.profileImageView.contentMode = .scaleAspectFill
        self.profileImageView.contentMode = .scaleAspectFit

    }
    
    func loadData(_ profileDataDict: NSMutableDictionary) {
        if profileDataDict.count > 0 {
            let fristNameStr : String = (profileDataDict.object(forKey: "full_name") as? String)!
            let lastName : String = (profileDataDict.object(forKey: "last_name") as? String)!
            
            if let profile_verify_status = profileDataDict.value(forKey: "profile_verified") as? String {
                if profile_verify_status == "true" {
                    /*let imageAttachment = NSTextAttachment()
                    imageAttachment.image = UIImage(named:"verification_image")
                    let imageOffsetY: CGFloat = -0.5
                    imageAttachment.bounds = CGRect(x: 0, y: imageOffsetY, width: imageAttachment.image!.size.width, height: imageAttachment.image!.size.height)
                    let attachmentString = NSAttributedString(attachment: imageAttachment)
                    let completeText = NSMutableAttributedString(string: "")
                    let myString = "\(fristNameStr) \(lastName) "
                    let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: myString)

                    completeText.append(attributedString)
                    completeText.append(attachmentString)
                   
                    self.nameLabel.attributedText = completeText*/
                    let myString = "\(fristNameStr) \(lastName)"
                    self.nameLabel.setImageWithLabel(profile_verify_status, userName: myString, isDetailList: false)
                }
                else {
                    self.nameLabel.text = "\(fristNameStr) \(lastName)"
                }
            }
            
            
            
            let imageName : String = profileDataDict.object(forKey: "user_image") as! String
            SDImageCache.shared.removeImage(forKey: imageName, withCompletion: nil)

            self.profileImageView.sd_setImage(with: URL(string: imageName), placeholderImage:nil)

        }
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
