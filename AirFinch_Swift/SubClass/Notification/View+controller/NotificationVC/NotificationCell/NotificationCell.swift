//
//  NotificationCell.swift
//  AirFinch_Swift
//
//  Created by BTMani on 30/05/18.
//  Copyright © 2018 BTMani. All rights reserved.
//

import UIKit

class NotificationCell: UITableViewCell
{
    @IBOutlet weak var userImgView: UIImageView!
    @IBOutlet weak var notificationLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    var notificationDict: NotificationResultModel?
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.userImgView.cornerViewRadius()
        self.notificationLabel.config(color: UIColor(named: "secondary_text") ?? .white, font: regular14, align: .left, text: "")
        self.userImgView.contentMode = .scaleAspectFill
    }
    func loadData(notificationModel: NotificationResultModel) {
        self.notificationDict = notificationModel
        self.userImgView.sd_setImage(with: URL(string: notificationModel.userImage), placeholderImage:#imageLiteral(resourceName: "placeholder"))
        //        let  startDate = "\(Utility().unixTimeStamptoDate(timeStamp:String(format:"%f", Double(notificationModel.date))))"
        let timestamp = Double(notificationModel.date)
        let date = Date(timeIntervalSince1970: timestamp)
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMM dd, yyyy h.mm a"
        dateFormatter.amSymbol = "AM"
        dateFormatter.pmSymbol = "PM"
        
        let formattedDate = dateFormatter.string(from: date)
        
        self.dateLabel.config(color: UIColor(named: "primary_text") ?? .white, font: fontRegular16, align: .left, text: "")
        self.dateLabel.text = formattedDate
        switch (notificationModel.type) {
            //            "accept_notify_message": "was accepted on",
            //            "accept_notify_message": "has accepted your reservation request",
            
            //            "reservation_made_notify_message": "You made a reservation on",
            //            "reservation_made_notify_message": "You made a reservation request to",
            
            //            "reservation_got_notify_message": "You got reservation from",
            //            "reservation_got_notify_message": "You got a reservation request from",
            
        case "review":
            self.customizeLabel(firstUsername: "\(notificationModel.userName ?? "") ", type: "review_notify_message", username: "", appendText: "", listName: notificationModel.listName, status: notificationModel.block, msgType: notificationModel.type)
        case "accept":
            if notificationModel.userName == "You" {
                self.customizeLabel(firstUsername: "\(notificationModel.userName ?? "") ", type: "accept_notify_message_you", username: "", appendText: "for", listName: notificationModel.listName, status: notificationModel.block, msgType: notificationModel.type)
            }else{
                self.customizeLabel(firstUsername: "\(notificationModel.userName ?? "") ", type: "accept_notify_message", username: "", appendText: "for", listName: notificationModel.listName, status: notificationModel.block, msgType: notificationModel.type)
            }
        case "decline":
            if notificationModel.userName == "You" {
                self.customizeLabel(firstUsername: "\(notificationModel.userName ?? "") ", type: "decline_notify_message_host", username: "", appendText: "", listName: notificationModel.listName, status: notificationModel.block, msgType: notificationModel.type)
            }else{
                self.customizeLabel(firstUsername: "\(notificationModel.userName ?? "") ", type: "decline_notify_message_guest", username: "", appendText: "for", listName: notificationModel.listName, status: notificationModel.block, msgType: notificationModel.type)
            }
        case "reservation":
            self.customizeLabel(firstUsername: "", type: "reservation_got_notify_message", username: notificationModel.userName, appendText: "for"/*"at"*/, listName: notificationModel.listName, status: notificationModel.block, msgType: notificationModel.type)
        case "request":
            self.customizeLabel(firstUsername: "", type:
                                    "reservation_made_notify_message", username: notificationModel.userName, appendText: "for"/*"apostrophe_s"*/, listName: notificationModel.listName, status: notificationModel.block, msgType: notificationModel.type)
        case "message":
            self.customizeLabel(firstUsername: "\(notificationModel.userName ?? "") ", type: "message_notify_message", username: "", appendText: "", listName: notificationModel.message, status: notificationModel.block, msgType: notificationModel.type)
        case "claim":
            self.customizeLabel(firstUsername: "\(notificationModel.userName ?? "") ", type: notificationModel.notifymessage/*"The amount you claimed from security deposit"*/, username: "", appendText: " /* on */", listName: "\(notificationModel.listName ?? "") has been credited to your account.", status: notificationModel.block, msgType: notificationModel.type)
        case "adminmessage":
            self.customizeLabel(firstUsername: "\(notificationModel.userName ?? "") ", type: "message_notify_message", username: "", appendText: "", listName: notificationModel.message, status: "", msgType: notificationModel.type)
        case "cancel":
            if notificationModel.userName == "You" {
                self.customizeLabel(firstUsername: "\(notificationModel.userName ?? "") ", type: "messege_cancel_notify_guest", username: "", appendText: "", listName: notificationModel.listName, status: "", msgType: notificationModel.type)
            }else{
                self.customizeLabel(firstUsername: "\(notificationModel.userName ?? "") ", type: "messege_cancel_notify_host", username: "", appendText: "", listName: notificationModel.listName, status: "", msgType: notificationModel.type)
                
            }
            
        case "adminlog":
            self.customizeLabel(firstUsername: "\(notificationModel.userName ?? "")", type: "", username: notificationModel.message, appendText: "", listName: "", status: "", msgType: notificationModel.type)
        default:
            let notitificationString = notificationModel.userName + " " + notificationModel.notifymessage
            self.notificationLabel.text = notitificationString
        }
    }
    func  customizeColor(string: String, color: UIColor, Font: UIFont?) -> NSMutableAttributedString {
        return NSMutableAttributedString(string: string, attributes:
                                            [NSAttributedString.Key.foregroundColor : color ])
    }
    
    func customizeLabel(firstUsername: String, type: String, username: String, appendText: String, listName: String, status: String, msgType: String) {
        var notitificationString = firstUsername + type + username + (Utility().language().value(forKey: appendText) as? String ?? "") + listName
        if msgType != "claim" {
            notitificationString = firstUsername + (Utility().language().value(forKey: type) as? String ?? type) + " " + username + " "
            notitificationString += (Utility().language().value(forKey: appendText) as? String ?? "") + " " + listName
        }
        let myAttribute = [ NSAttributedString.Key.foregroundColor: UIColor(named: "TitleColor") ?? .black, NSAttributedString.Key.font: UIFont(name: regularFontName, size: 14)]
        let reserveAttribute = [ NSAttributedString.Key.foregroundColor: UIColor(named: "TitleColor") ?? .black, NSAttributedString.Key.font: UIFont(name: boldFontName, size: 14)]
        
        let underlineAttriString = NSMutableAttributedString(string: notitificationString)
        let text = notitificationString as NSString
        let range1 = text.range(of: username)
        underlineAttriString.addAttributes(myAttribute as [NSAttributedString.Key : Any], range: range1)
        
        let range2 = text.range(of: listName)
        underlineAttriString.addAttributes(myAttribute as [NSAttributedString.Key : Any], range: range2)
        
        // Define the range for the word "reservation"
        let reserveRange = (text as NSString).range(of: "reservation")
        
        // Set the bold font attribute for the word "reservation"
        underlineAttriString.addAttributes(reserveAttribute as [NSAttributedString.Key : Any], range: reserveRange)
        //        underlineAttriString.addAttribute(.font, value: UIFont(name: boldFontName, size: 14), range: reserveRange)
        
        if msgType == "accept"{
            let range3 = text.range(of: firstUsername)
            underlineAttriString.addAttributes(myAttribute as [NSAttributedString.Key : Any], range: range3)
        }
        
        self.notificationLabel.attributedText = underlineAttriString
        self.notificationLabel.isUserInteractionEnabled = true
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        if let notify = self.notificationDict {
            self.loadData(notificationModel: notify)
        }
        //        self.shadowView.darkElevationEffect()
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
    func configureCellWithDetails(userDict:NSDictionary)
    {
        dateLabel.text = "29-12-1988"
        userImgView.backgroundColor = UIColor.red
        userImgView.cornerViewRadius()
    }
}
extension UITapGestureRecognizer {
    
    func didTapAttributedTextInLabel(label: UILabel, inRange targetRange: NSRange) -> Bool {
        // Create instances of NSLayoutManager, NSTextContainer and NSTextStorage
        let layoutManager = NSLayoutManager()
        let textContainer = NSTextContainer(size: CGSize.zero)
        let textStorage = NSTextStorage(attributedString: label.attributedText!)
        
        // Configure layoutManager and textStorage
        layoutManager.addTextContainer(textContainer)
        textStorage.addLayoutManager(layoutManager)
        
        // Configure textContainer
        textContainer.lineFragmentPadding = 0.0
        textContainer.lineBreakMode = label.lineBreakMode
        textContainer.maximumNumberOfLines = label.numberOfLines
        let labelSize = label.bounds.size
        textContainer.size = labelSize
        
        // Find the tapped character location and compare it to the specified range
        let locationOfTouchInLabel = self.location(in: label)
        let textBoundingBox = layoutManager.usedRect(for: textContainer)
        let textContainerOffset = CGPoint(x: (labelSize.width - textBoundingBox.size.width) * 0.5 - textBoundingBox.origin.x, y: (labelSize.height - textBoundingBox.size.height) * 0.5 - textBoundingBox.origin.y)
        let locationOfTouchInTextContainer = CGPoint(x: locationOfTouchInLabel.x - textContainerOffset.x, y: locationOfTouchInLabel.y - textContainerOffset.y)
        let indexOfCharacter = layoutManager.characterIndex(for: locationOfTouchInTextContainer, in: textContainer, fractionOfDistanceBetweenInsertionPoints: nil)
        return NSLocationInRange(indexOfCharacter, targetRange)
    }
    
}

extension UILabel {
    func halfTextColorChange (fullText : String , changeText : String, Color: UIColor) {
        let strNumber: NSString = fullText as NSString
        let range = (strNumber).range(of: changeText)
        let attribute = NSMutableAttributedString.init(string: fullText)
        attribute.addAttribute(NSAttributedString.Key.foregroundColor, value: Color , range: range)
        self.attributedText = attribute
    }
}
