//
//  InboxTableViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 12/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class InboxTableViewCell: UITableViewCell {

    @IBOutlet weak var unReadImageView: UIImageView!
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var userNameLabel: UILabel!
    
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var listNameLabel: UILabel!
    @IBOutlet weak var listDetailsLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.profileImageView.contentMode = .scaleAspectFill
        self.profileImageView.cornerViewRadius()
        self.userNameLabel.config(color: UIColor(named: "primary_text") ?? .white, font: fontsemi16, align: .left, text: "")
        self.dateLabel.config(color: UIColor(named: "third_text") ?? .white, font: fontRegular12, align: .right, text: "")
        self.listDetailsLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regularFont, align: .left, text: "")
        self.listNameLabel.config(color: UIColor(named: "secondary_text") ?? .white, font: UIFont(name: lightFontName, size: 14), align: .left, text: "")
        self.statusLabel.config(color: UIColor(named: "fourth_text") ?? .white, font: regular14, align: .left, text: "")
    }
    func loadData(_ inboxData: InboxResultModel) {
        self.userNameLabel.text = inboxData.userName
       // self.listDetailsLabel.text = inboxData.lastMessage
        if inboxData.chatType == "audio" {
           
            self.listDetailsLabel.text = Utility().language().value(forKey: "send_audio") as? String ?? "send_audio"
        }
        else if inboxData.chatType == "gif" {
            self.listDetailsLabel.text = Utility().language().value(forKey: "send_gif") as? String ?? "send_gif"
            
        }
        else {
            
            self.listDetailsLabel.text = inboxData.lastMessage
        }
        self.listNameLabel.text = inboxData.listName
        
        let dateFormatter = DateFormatter()
        //before "time_region"
        //dateFormatter.timeZone = TimeZone(abbreviation: "GMT+0:00")
        dateFormatter.timeZone = TimeZone.current
        var dateString = ""
        if inboxData.durationType == "perhour" {
            dateString = "\(Utility().timeStampWithDateFormat(timeStamp: "\(inboxData.startDate ?? 0)", dateFormat: "dd MMM hh:mm aa"))" + " - " + "\(Utility().timeStampWithDateFormat(timeStamp: "\(inboxData.endDate ?? 0)", dateFormat: "hh:mm aa"))"
        }
        else {
            dateString = "\(Utility().timeStampWithDateFormat(timeStamp: "\(inboxData.startDate ?? 0)", dateFormat: "dd MMM"))" + " - " + "\(Utility().timeStampWithDateFormat(timeStamp: "\(inboxData.endDate ?? 0)", dateFormat: "dd MMM"))"
        }
        self.statusLabel.text = Utility().language().value(forKey: inboxData.status) as? String ?? (inboxData.status.capitalized) + " " + dateString
        
        // check Read Status
        if inboxData.read {
            self.userNameLabel.textColor = UIColor(named: "primary_text") ?? .white
            self.listDetailsLabel.textColor = UIColor(named: "primary_text") ?? .white
            self.unReadImageView.isHidden = true
        }
        else {
            self.userNameLabel.textColor = UIColor(named: "negative") ?? .white
            self.listDetailsLabel.textColor = UIColor(named: "negative") ?? .white
            self.unReadImageView.isHidden = false
        }
        
        self.dateLabel.text = Utility().getTimeAgo(millis: Double(inboxData.date ?? "0") ?? 0, currentMills: Double(inboxData.time ?? "0") ?? 0)
        
        if inboxData.account_status != "deleted"{
            self.profileImageView.sd_setImage(with: URL(string: inboxData.userImage), placeholderImage:nil)
        }else{
            //self.profileImageView.sd_setImage(with: URL(string: inboxData.userImage), placeholderImage:#imageLiteral(resourceName: "placeholder"))
            
            self.profileImageView.image = #imageLiteral(resourceName: "placeholder_delete")
            
        }
        

    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
