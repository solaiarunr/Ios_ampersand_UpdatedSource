//
//  ListCollectionViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 11/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit
import Cosmos

class ListCollectionViewCell: UICollectionViewCell {
    @IBOutlet weak var didButton: UIButton!
    @IBOutlet weak var likeButton: UIButton!
    @IBOutlet weak var imageViewHeight: NSLayoutConstraint!
    @IBOutlet weak var shadowView: UIView!
    @IBOutlet weak var totalReviewView: UIView!
    @IBOutlet weak var ratingCountLabel: UILabel!
    @IBOutlet weak var ratingView: CosmosView!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var DescLabel: UILabel!
    @IBOutlet weak var ListTitleLabel: UILabel!
    @IBOutlet weak var listImageView: UIImageView!
    override func awakeFromNib() {
        super.awakeFromNib()
        self.ListTitleLabel.config(color: UIColor(named: "BrownColor") ?? .white, font: fontRegular12, align: .left, text: "reviews")
        self.listImageView.contentMode = .scaleAspectFill
        self.DescLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: smallFont, align: .left, text: "reviews")
        self.priceLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: light12, align: .left, text: "reviews")
        self.ratingCountLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular12, align: .left, text: "reviews")
        
        self.listImageView.layer.cornerRadius = 5
        self.listImageView.clipsToBounds = true
        self.shadowView.isHidden = true
        self.listImageView.contentMode = .scaleAspectFill
        // Initialization code
    }
    
    
    
    func configData(_ listDict: NSDictionary) {
        print(listDict)
        
        if listDict["city"] as? String ?? "" != "" {
            self.ListTitleLabel.text = "\((listDict["category_name"] as? String ?? ""))".uppercased() + " · " + "\((listDict["city"] as? String ?? ""))".uppercased()
        }else {
            self.ListTitleLabel.text = "\((listDict["category_name"] as? String ?? ""))".uppercased()
        }
        print("price_value_configdata:\(listDict["price"] as? String ?? "")")
        let currencyType = (listDict["currency"] as? String ?? "")
        
        let price = Float("\(listDict["price"] as? String ?? "")")?.removeZerosFromEnd()
        
        self.DescLabel.text = (listDict["list_name"] as? String ?? "")
        self.priceLabel.text = currencyType + " " + (price ?? "") + " " + "per day"
        
        let totalReviewCount = Int(listDict["total_reviews"] as? Double ?? Double(0))
        if totalReviewCount > 0 {
            self.totalReviewView.isHidden = false
            self.ratingView.rating = (listDict["average_rating"] as? Double ?? Double(0))
            self.ratingCountLabel.text = "\(totalReviewCount)"
        }
        else {
            self.totalReviewView.isHidden = true
        }
        
        // Load Image
        if let imageArr = listDict["list_photos"] as? NSArray {
            if imageArr.count > 0 {
                if let imageKey = imageArr[0] as? NSDictionary {
                    let imageName : String = imageKey["image_url"] as? String ?? ""
                    self.listImageView.sd_setImage(with: URL(string: imageName), placeholderImage:nil)
                }
            }
        }
        
        if "\(listDict["host_id"] ?? 0)" == (UserDefaultModule().getCurrentUserID() as String? ?? "") {
            self.likeButton.isHidden = true
        }
        else {
            self.likeButton.isHidden = false
            if listDict["liked"] as! String == "no" {
                self.likeButton.setImage(#imageLiteral(resourceName: "like"), for: .normal)
            }
            else {
                self.likeButton.setImage(#imageLiteral(resourceName: "HomeLike"), for: .normal)
            }
        }
    }
}
extension ListCollectionViewCell {
    func loadInviteData() {
        self.likeButton.isHidden = true
        self.didButton.isHidden = true
        self.ListTitleLabel.isHidden = true
        self.totalReviewView.isHidden = true
        self.listImageView.image = #imageLiteral(resourceName: "invite_friends_home")
        self.DescLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: smallFont, align: .left, text: "share_your_love_travel")
        self.priceLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular12, align: .left, text: "invite_friend_app")
    }

    func loadRecentData(_ result: ExploreListing) {
        if result.city != "" {
            self.ListTitleLabel.text = result.category_name.uppercased() + " · " +  result.city.uppercased()
        }else {
            self.ListTitleLabel.text = result.category_name.uppercased()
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
    }
}

extension Float {
    func removeZerosFromEnd() -> String {
        let formatter = NumberFormatter()
        let number = NSNumber(value: self)
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2 //maximum digits in Double after dot (maximum precision)
        return String(formatter.string(from: number) ?? "")
    }
}

extension Double {
    func removeZerosFromEnd(min minVal: Int = 2,max maxVal: Int = 2) -> String {
        let formatter = NumberFormatter()
        let number = NSNumber(value: self)
        formatter.minimumFractionDigits = minVal
        formatter.maximumFractionDigits = maxVal //maximum digits in Double after dot (maximum precision)
        return String(formatter.string(from: number) ?? "")
    }
}
//extension Double {
//    func removeZerosFromEnd(min minVal: Int = 2, max maxVal: Int = 2) -> String {
//        let formatter = NumberFormatter()
//        let number = NSNumber(value: self)
//        
//        // Set the minimum fraction digits to 0 if the value is a whole number
//        formatter.minimumFractionDigits = (self == floor(self)) ? 0 : minVal
//        
//        // Set the maximum fraction digits
//        formatter.maximumFractionDigits = maxVal
//        
//        return formatter.string(from: number) ?? ""
//    }
//}

