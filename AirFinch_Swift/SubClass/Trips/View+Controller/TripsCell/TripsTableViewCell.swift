//
//  TripsTableViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 13/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class TripsTableViewCell: UITableViewCell {

    @IBOutlet weak var claimTitleLabel: UILabel!
    @IBOutlet weak var claimStackView: UIStackView!
    @IBOutlet weak var claimButton: UIButton!
    @IBOutlet weak var dotView: UIImageView!
    @IBOutlet weak var lineView: UIView!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var reviewButton: UIButton!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var userImageView: UIImageView!
    @IBOutlet weak var addressLabel: UILabel!
    @IBOutlet weak var Price_Label: UILabel!
    @IBOutlet weak var listImageView: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
    }
    
    func configUI() {
        self.listImageView.contentMode = .scaleAspectFill
        self.userImageView.contentMode = .scaleAspectFill

        self.dotView.tintColor = UIColor(named: "accent") ?? .white
        self.lineView.backgroundColor = UIColor(named: "accent") ?? .white
        self.dateLabel.config(color: UIColor(named: "secondary_text") ?? .white, font: UIFont(name: regularFontName, size: 10), align: .left, text: "")
        self.priceLabel.config(color: UIColor(named: "primary_text") ?? .white, font: fontRegular18, align: .left, text: "")
        self.statusLabel.config(color: UIColor(named: "primary") ?? .white, font: regularFont, align: .left, text: "")
        self.addressLabel.config(color: UIColor(named: "primary_text") ?? .white, font: fontRegular13, align: .left, text: "")
        self.claimTitleLabel.config(color: UIColor(named: "primary_text") ?? .white, font: fontRegular13, align: .left, text: "claim_title")
        self.claimStackView.isHidden = true
        self.Price_Label.config(color: UIColor(named: "primary_text") ?? .white, font: fontRegular13, align: .right, text: "")

        self.reviewButton.config(color: UIColor(named: "primary") ?? .white, font: regularFont, align: .right, title: "read_review")
        self.claimButton.config(color: UIColor(named: "White") ?? .white, font: fontRegular13, align: .center, title: "claim")
        self.claimButton.backgroundColor = UIColor(named: "accent") ?? .white
        self.listImageView.contentMode = .scaleAspectFill
        self.claimButton.cornerMiniumRadius()
        self.userImageView.cornerViewRadius()
//      self.listImageView.cornerViewMiniumRadius()
    }
    func loadData(_ tripsData: TripsResultModel) {
        self.listImageView.sd_setImage(with: URL(string: tripsData.listImage), placeholderImage:nil)
        self.userImageView.sd_setImage(with: URL(string: tripsData.hostImage), placeholderImage:nil)
        self.addressLabel.text = tripsData.address
            
        print("tripsdatas::\(tripsData.status ?? "")")
        if tripsData.status.lowercased() == "claimed"{
            print("claim status:::\(tripsData.admin_claim_status ?? "")")
            switch tripsData.admin_claim_status{
            case "requested":
                self.statusLabel.text = Utility().language().value(forKey: "claim_request") as? String ?? (tripsData.admin_claim_status.capitalized)
            case "approved":
                self.statusLabel.text = Utility().language().value(forKey: "claim_approved") as? String ?? (tripsData.admin_claim_status.capitalized)
            case "declined":
                self.statusLabel.text = Utility().language().value(forKey: "claim_declined") as? String ?? (tripsData.admin_claim_status.capitalized)
            default:
                self.statusLabel.text = Utility().language().value(forKey: tripsData.status.lowercased()) as? String ?? (tripsData.status.capitalized)
                
            }
        }else{
            self.statusLabel.text = Utility().language().value(forKey: tripsData.status.lowercased()) as? String ?? (tripsData.status.capitalized)
        }
        let grandTotal = (Double(tripsData.grandTotal) ?? 0.0).removeZerosFromEnd()
        self.priceLabel.text = tripsData.currency + " " + grandTotal//tripsData.grandTotal
        var dateString = ""

        if tripsData.durationType == "perhour" {
            dateString = "\(Utility().timeStampWithDateFormat(timeStamp: "\(tripsData.checkIn ?? 0)", dateFormat: "MMM dd, yyyy hh:mm aa"))" + " - " + "\(Utility().timeStampWithDateFormat(timeStamp: "\(tripsData.checkOut ?? 0)", dateFormat: "hh:mm aa"))"
        }
        else {
            dateString = "\(Utility().timeStampWithDateFormat(timeStamp: "\(tripsData.checkIn ?? 0)", dateFormat: "MMM dd, yyyy hh:mm aa"))" + " - " + "\(Utility().timeStampWithDateFormat(timeStamp: "\(tripsData.checkOut ?? 0)", dateFormat: "MMM dd, yyyy hh:mm aa"))"
        }
        self.dateLabel.text = dateString + " · "
        
        /*if tripsData.reviewStatus && (tripsData.status == "Accepted" || tripsData.status == "Refunded") {*/
        if tripsData.reviewStatus && (tripsData.status == "Completed") {
            self.reviewButton.isHidden = false
            if tripsData.review != "" || tripsData.rating != "" {
                self.reviewButton.setTitle((Utility().language().value(forKey: "read_review") as? String ?? "read_review"), for: .normal)
            }else {
                self.reviewButton.setTitle((Utility().language().value(forKey: "write_your_review") as? String ?? "write_your_review"), for: .normal)
            }
        }
        else {
            self.reviewButton.isHidden = true
        }
    }
    func loadReservationData(_ reservationData: ReservationResultModel) {
        self.listImageView.sd_setImage(with: URL(string: reservationData.listImage), placeholderImage:nil)
        self.userImageView.sd_setImage(with: URL(string: reservationData.guestImage), placeholderImage:nil)
        self.addressLabel.text = reservationData.address
        
        print("tripsdatas::\(reservationData.status ?? "")")
        if reservationData.status.lowercased() == "claimed"{
            print("claim status:::\(reservationData.admin_claim_status ?? "")")
            switch reservationData.admin_claim_status{
            case "requested":
                self.statusLabel.text = Utility().language().value(forKey: "claim_request") as? String ?? (reservationData.admin_claim_status.capitalized)
            case "approved":
                self.statusLabel.text = Utility().language().value(forKey: "claim_approved") as? String ?? (reservationData.admin_claim_status.capitalized)
            case "declined":
                self.statusLabel.text = Utility().language().value(forKey: "claim_declined") as? String ?? (reservationData.admin_claim_status.capitalized)
            default:
                self.statusLabel.text = Utility().language().value(forKey: reservationData.status.lowercased()) as? String ?? (reservationData.status.capitalized)
                
            }
            
            
        }else{
            
            self.statusLabel.text = Utility().language().value(forKey: reservationData.status.lowercased()) as? String ?? (reservationData.status.capitalized)
        }
                
        self.priceLabel.text = reservationData.guestName
        self.Price_Label.text = DEFAULT_CURRENCY+"\(reservationData.total_price.removeZerosFromEnd())"
        
        var dateString = ""

        if reservationData.durationType == "perhour" {
            dateString = "\(Utility().timeStampWithDateFormat(timeStamp: "\(reservationData.checkIn ?? 0)", dateFormat: "MMM dd, yyyy hh:mm aa"))" + " - " + "\(Utility().timeStampWithDateFormat(timeStamp: "\(reservationData.checkOut ?? 0)", dateFormat: "hh:mm aa"))"
        }
        else {
            dateString = "\(Utility().timeStampWithDateFormat(timeStamp: "\(reservationData.checkIn ?? 0)", dateFormat: "MMM dd, yyyy hh:mm aa"))" + " - " + "\(Utility().timeStampWithDateFormat(timeStamp: "\(reservationData.checkOut ?? 0)", dateFormat: "MMM dd, yyyy hh:mm aa"))"
        }
        if reservationData.enableClaim && (reservationData.securityDeposit != "" && reservationData.securityDeposit != nil) {
            self.claimStackView.isHidden = false
        }
        else {
            self.claimStackView.isHidden = true
        }
        self.dateLabel.text = dateString
        self.reviewButton.isHidden = true
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
