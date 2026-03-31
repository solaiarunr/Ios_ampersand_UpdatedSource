//
//  ExploreListCollectionViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 12/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit
import Cosmos

class ExploreListCollectionViewCell: UICollectionViewCell {
    @IBOutlet weak var likeButton: UIButton!

    @IBOutlet weak var totalReviewView: UIView!
    @IBOutlet weak var ratingCountLabel: UILabel!
    @IBOutlet weak var ratingView: CosmosView!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var DescLabel: UILabel!
    @IBOutlet weak var ListTitleLabel: UILabel!
    @IBOutlet weak var listImageView: UIImageView!
    override func awakeFromNib() {
        super.awakeFromNib()
        self.ListTitleLabel.config(color: UIColor(named: "BrownColor") ?? .white, font: fontRegular11, align: .left, text: "reviews")
        self.DescLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: smallFont, align: .left, text: "reviews")
        self.priceLabel.config(color: UIColor(named: "secondary_text") ?? .white, font: light12, align: .left, text: "reviews")
        self.ratingCountLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular12, align: .left, text: "reviews")
        
        self.listImageView.layer.cornerRadius = 3
        self.listImageView.clipsToBounds = true
        self.listImageView.contentMode = .scaleAspectFill
        // Initialization code
    }

}
extension ExploreListCollectionViewCell {

    func loadRecentData(_ result: ExploreListing) {
        self.ListTitleLabel.isHidden = false
        self.DescLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: smallFont, align: .left, text: "reviews")
       // self.priceLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: light12, align: .left, text: "reviews")
        
        self.priceLabel.config(color: UIColor(named: "secondary_text") ?? .white, font: light12, align: .left, text: "reviews")
        
//        let roomType = result.roomType + " · " + "\(result.beds ?? 0)" + " "
        if result.city != "" {
            self.ListTitleLabel.text = "\(result.category_name.uppercased()) · \(result.city.uppercased())"
        }else {
            self.ListTitleLabel.text = "\(result.category_name.uppercased())"
        }
       
        let currencyType = result.currency
        let price = result.price.removeZerosFromEnd()
        let duration = (result.durationType ?? "")
        
        self.DescLabel.text = result.listName
        self.priceLabel.text = "\(currencyType ?? "") \(price) " + "per day"
                
        let totalReviewCount = Int(result.totalReviews ?? 0)
        if totalReviewCount > 0 {
            self.totalReviewView.isHidden = false
            self.ratingView.rating = Double(result.averageRating ?? 0)
            self.ratingCountLabel.text = "\(totalReviewCount)"
        }
        else {
            self.totalReviewView.isHidden = true
        }
        
        // Load Image
        if result.listPhotos.count > 0 {
            let imageName : String = result.listPhotos.first?.imageUrl ?? ""
            self.listImageView.sd_setImage(with: URL(string: imageName), placeholderImage:nil)
        }
        if "\(result.hostId ?? 0)" == (UserDefaultModule().getCurrentUserID() as String? ?? "") {
            self.likeButton.isHidden = true
        }
        else {
            self.likeButton.isHidden = false
            if result.liked == "no" {
                self.likeButton.setImage(#imageLiteral(resourceName: "like"), for: .normal)
            }
            else {
                self.likeButton.setImage(#imageLiteral(resourceName: "HomeLike"), for: .normal)
            }
        }
        // Updated Liked Status
        
    }

}
