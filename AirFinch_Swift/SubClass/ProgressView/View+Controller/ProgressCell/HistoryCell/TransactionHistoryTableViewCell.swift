//
//  TransactionHistoryTableViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 14/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class TransactionHistoryTableViewCell: UITableViewCell {

    @IBOutlet weak var dividerView: UIView!
    @IBOutlet weak var listNameLabel: UILabel!
    @IBOutlet weak var transactionHistoryLabel: UILabel!
    @IBOutlet weak var referenceIdLabel: UILabel!
    @IBOutlet weak var userDetailsLabel: UILabel!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var StatusLbl: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    
    func configUI() {
        self.dateLabel.config(color: UIColor(named: "primary_text") ?? .white, font: fontsemi16, align: .left, text: "")
        self.priceLabel.config(color: UIColor(named: "primary_text") ?? .white, font: fontsemi16, align: .right, text: "")
        self.userDetailsLabel.config(color: UIColor(named: "secondary_text") ?? .white, font: regular14, align: .left, text: "")
        self.transactionHistoryLabel.config(color: UIColor(named: "primary_text") ?? .white, font: fontRegular16, align: .left, text: "")
        self.referenceIdLabel.config(color: UIColor(named: "primary_text") ?? .white, font: fontRegular16, align: .left, text: "")
        self.listNameLabel.config(color: UIColor(named: "secondary_text") ?? .white, font: regular14, align: .left, text: "")
        self.StatusLbl.config(color: UIColor(named: "AppColor") ?? .white, font: fontsemi16, align: .left, text: "")

    }
    
    func loadData(_ transactionData: TransactionResultModel) {
        var dateString = ""

        if transactionData.durationType == "perhour" {
            dateString = "\(Utility().timeStampWithDateFormat(timeStamp: "\(transactionData.checkIn ?? 0)", dateFormat: "MMM dd, yyyy hh:mm aa"))" + " - " + "\(Utility().timeStampWithDateFormat(timeStamp: "\(transactionData.checkOut ?? 0)", dateFormat: "hh:mm aa"))"
        }
        else {
            dateString = "\(Utility().timeStampWithDateFormat(timeStamp: "\(transactionData.checkIn ?? 0)", dateFormat: "MMM dd, yyyy"))" + " - " + "\(Utility().timeStampWithDateFormat(timeStamp: "\(transactionData.checkOut ?? 0)", dateFormat: "MMM dd, yyyy"))"
        }
//        self.userDetailsLabel.text = transactionData.guestName + " " + dateString
        let userName = (transactionData.guest_user_firstname.isEmpty ? transactionData.guestName : transactionData.guest_user_firstname)!
        self.userDetailsLabel.text = userName + " " + dateString
        self.dateLabel.text = "\(Utility().timeStampWithDateFormat(timeStamp: "\(transactionData.orderedDate ?? 0)", dateFormat: "MMM dd, yyyy"))"
        self.transactionHistoryLabel.text = "invoice_id".localized + transactionData.transactionId
        referenceIdLabel.text = "ref_id".localized + transactionData.reference_id
        referenceIdLabel.isHidden = transactionData.reference_id.isEmpty
        self.listNameLabel.text = transactionData.listName
        self.priceLabel.text = "\(transactionData.currency ?? "") \((transactionData.price ?? 0).removeZerosFromEnd())"
        if transactionData.status == "Completed" || transactionData.status == "Accepted"{
            self.StatusLbl.isHidden = true
        }else if transactionData.status == "Claimed"{
            self.StatusLbl.isHidden = false
            self.StatusLbl.text = "\(transactionData.status ?? "")"
        }else{
            self.StatusLbl.isHidden = false
//            self.StatusLbl.text = "/*\((Utility().language().value(forKey: "") as? String ?? "")) -*/ \(transactionData.status ?? "")"
            self.StatusLbl.text = "\(transactionData.status ?? "")"
        }
     }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
