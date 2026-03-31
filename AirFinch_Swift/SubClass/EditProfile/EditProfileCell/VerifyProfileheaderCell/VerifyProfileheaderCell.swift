//
//  VerifyProfileheaderCell.swift
//  AirFinch_Swift
//
//  Created by Sivakumar's MacBook Pro on 07/09/23.
//  Copyright © 2023 BTMani. All rights reserved.
//

import UIKit

class VerifyProfileheaderCell: UITableViewCell {
    
    
    @IBOutlet weak var headerLbl1: UILabel!
    @IBOutlet weak var headerLbl2: UILabel!
    @IBOutlet weak var headerLbl3: UILabel!
    @IBOutlet weak var statusLbl: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
    }
    
    func configUI() {
        self.headerLbl1.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular16, align: .left, text: "")
        self.headerLbl2.config(color: UIColor(named: "gray_color") ?? .white, font: fontRegular12, align: .left, text: "")
        self.headerLbl3.config(color: UIColor(named: "gray_color") ?? .white, font: fontRegular12, align: .left, text: "")
        self.statusLbl.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular16, align: .left, text: "")
        let imageAttachment = NSTextAttachment()
        imageAttachment.image = UIImage(named:"verification_image")
        let imageOffsetY: CGFloat = -1.0
        imageAttachment.bounds = CGRect(x: 0, y: imageOffsetY, width: imageAttachment.image!.size.width, height: imageAttachment.image!.size.height)
        let attachmentString = NSAttributedString(attachment: imageAttachment)
        let completeText = NSMutableAttributedString(string: "")
        let textAfterIcon = NSAttributedString(string: "Get your own Verification Badge  ")
        completeText.append(textAfterIcon)
        completeText.append(attachmentString)
        self.headerLbl1.attributedText = completeText
        self.headerLbl3.numberOfLines = 0
        self.headerLbl2.numberOfLines = 0
        self.headerLbl2.text = "Verified profiles prevent fraud and foster trust between Borrowers and Lenders."
        self.headerLbl3.text = "As Borrower, this allows the Lenders to approve your reservation faster. As Lender, this allows you to claim for Ampersand Lender Guarantee in case of damaged or lost item."
        
        let myString = "Status : Not Verified"
        let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: myString)
        attributedString.setColorForText(textForAttribute: "Status :", withColor: UIColor(named: "TitleColor") ?? .white)
        attributedString.setColorForText(textForAttribute: "Not Verified", withColor: UIColor.red)
        self.statusLbl.attributedText = attributedString
        
    }

   
    
}

extension NSMutableAttributedString {

    func setColorForText(textForAttribute: String, withColor color: UIColor) {
        let range: NSRange = self.mutableString.range(of: textForAttribute, options: .caseInsensitive)
        self.addAttribute(NSAttributedString.Key.foregroundColor, value: color, range: range)
    }

}
