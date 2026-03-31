//
//  DetailsFooterTableViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 02/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit
import Cosmos

class DetailsFooterTableViewCell: UITableViewHeaderFooterView {

    @IBOutlet weak var ratingView: CosmosView!
    @IBOutlet weak var instantButton: UIButton!
    @IBOutlet weak var priceLabel: UILabel!
    
    var detailsModel: ViewDetailsModel?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }

    func configUI() {
        self.contentView.backgroundColor = UIColor(named: "White") ?? .white
        self.ratingView.isHidden = true
        self.instantButton.cornerMiniumRadius()
        self.priceLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "")
        self.ratingView.isUserInteractionEnabled = false
    }
    
    func loadPriceData() {
        if let details = self.detailsModel {
            self.instantButton.backgroundColor = UIColor(named: "chaek_avail") ?? .white
            if details.result.instantBook {
                self.instantButton.config(color: UIColor(named: "White") ?? .white, font: fontRegular16, align: .center, title: "instant_book")
            }
            else {
                self.instantButton.config(color: UIColor(named: "White") ?? .white, font: fontRegular16, align: .center, title: "check_availability")
            }
            var price = ""
            /*
            if details.result.price.truncatingRemainder(dividingBy: 10) > 0 {
                price = String(format: "%.2f", Double(details.result.price ?? 0))
            }
            else {
                price = "\(Int(details.result.price ?? 0))"
            }
            */
            
            price = Double(details.result.price ?? 0).removeZerosFromEnd()
            
            //let priceString = details.result.currency + " " + "\(price)" + " " + details.result.durationType
            let priceString = details.result.currency + " " + "\(price)" + " " + "\("per day")"
            
            print("details.result.durationType:\(details.result.durationType)")
            
            let myAttribute = [ NSAttributedString.Key.foregroundColor: UIColor(named: "fifth_text") ?? .white]
            
            let underlineAttriString = NSMutableAttributedString(string: priceString)
            let text = priceString as NSString
           // let range1 = text.range(of: details.result.durationType)
            let range1 = text.range(of: "per day")
            underlineAttriString.addAttributes(myAttribute as [NSAttributedString.Key : Any], range: range1)
            
            self.priceLabel.attributedText = underlineAttriString
            if "\(details.result.hostId ?? 0)" == (UserDefaultModule().getCurrentUserID() ?? "") as String {
                self.instantButton.isHidden = true
            }
            if (details.result.totalReviews == "0") {
                self.ratingView.isHidden = true
            }
            else {
                self.ratingView.isHidden = false
                self.ratingView.rating = Double(details.result.averageRating) ?? 0
            }
        }
    }
    override func layoutSubviews() {
        super.layoutSubviews()
        self.loadPriceData()
    }
}
