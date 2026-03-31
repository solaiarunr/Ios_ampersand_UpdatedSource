//
//  ChatTableViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 12/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class ChatTableViewCell: UITableViewCell {

    @IBOutlet weak var translateButton: UIButton!
    @IBOutlet weak var chatStackView: UIStackView!
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var chatBackgroundImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    var refreshChat: (() -> Void)?
    
    var account_status : String!

    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.translateButton.isHidden = true
        self.profileImageView.contentMode = .scaleAspectFill
        self.profileImageView.cornerViewRadius()
        self.titleLabel.config(color: UIColor(named: "White") ?? .white, font: regularFont, align: .left, text: "")
        self.translateButton.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular12, align: .right, title: "translate")
        self.dateLabel.config(color: UIColor(named: "White") ?? .white, font: fontRegular12, align: .left, text: "")
    }
    func loadData(_ chatData: ChatResultModel) {
        if (UserDefaultModule().getCurrentUserID() != nil) {
            
            let checkID = "\((UserDefaultModule().getCurrentUserID()!))"
            if self.account_status == "deleted"{
                if checkID != "\(chatData.userId ?? 0)"{
                    self.profileImageView.image = #imageLiteral(resourceName: "placeholder_delete")
                }else{
                    self.profileImageView.sd_setImage(with: URL(string: chatData.userImage), placeholderImage:nil)
                }
            }else{
                self.profileImageView.sd_setImage(with: URL(string: chatData.userImage), placeholderImage:nil)
            }
            

            self.titleLabel.text = chatData.message
    //        self.titleLabel.sizeToFit()
            self.dateLabel.text = Utility().getTimeAgo(millis: Double(chatData.date ?? 0) ?? 0, currentMills: Double(chatData.time ?? 0) ?? 0)
            let userID = "\((UserDefaultModule().getCurrentUserID()!))"
            if userID == "\(chatData.userId ?? 0)" {
                
                self.titleLabel.textColor = UIColor(named: "White") ?? .white
                self.dateLabel.textColor = UIColor(named: "White") ?? .white
                self.chatStackView.removeArrangedSubview(profileImageView)
                self.chatStackView.insertArrangedSubview(profileImageView, at: 1)
                // chatreceive_color
                self.chatBackgroundImageView.image = #imageLiteral(resourceName: "chatbg_right.9")
            }
            else {
                
                self.titleLabel.textColor = UIColor(named: "chatreceive_color") ?? .white
                self.dateLabel.textColor = UIColor(named: "chatreceive_color") ?? .white
                self.chatStackView.removeArrangedSubview(profileImageView)
                self.chatStackView.insertArrangedSubview(profileImageView, at: 0)
                self.chatBackgroundImageView.image = #imageLiteral(resourceName: "chatbg_left.9")
            }
        }
    }
    
    @IBAction func translateButtonAct(_ sender: UIButton) {
        /*
        print("ChatTranslationTapped")
        SwiftGoogleTranslate.shared.translate(msg: self.titleLabel.text ?? "", callback: { translatedTxt in
            DispatchQueue.main.async {
                print("instanttranslatedtext \(translatedTxt)")
                self.titleLabel.text = translatedTxt
                self.refreshChat!()
            }
        })
         */
         
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
