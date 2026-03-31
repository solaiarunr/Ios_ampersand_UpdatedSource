//
//  ProgressTableViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 14/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class ProgressTableViewCell: UITableViewCell {

    @IBOutlet weak var deviderView: UIView!
    @IBOutlet weak var viewButton: UIButton!
    @IBOutlet weak var descLabel: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    var calendar: Calendar {
        return Utility.calendar
    }
    let dateFormatter = DateFormatter()

    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.titleLabel.config(color: UIColor(named: "primary_text") ?? .white, font: fontsemi25, align: .left, text: "")
        self.descLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regular14, align: .left, text: "")
        self.viewButton.config(color: UIColor(named: "accent") ?? .white, font: regular14, align: .left, title: "view_your_transaction_history")
        self.viewButton.isUserInteractionEnabled = false
    }
    func loadData(_ progressData: ProgressResultModel, index: Int) {
        self.viewButton.isHidden = true
        self.deviderView.isHidden = false
        if index == 0 {
            self.viewButton.isHidden = false
//            self.titleLabel.text = DEFAULT_CURRENCY + " " + progressData.totalEarning
            self.titleLabel.text = DEFAULT_CURRENCY + " " + (Double(progressData.totalEarning) ?? 0.0).removeZerosFromEnd()
            self.descLabel.text = dateFormatter.monthSymbols[calendar.component(.month, from: Date()) - 1] + " " + (Utility().language().value(forKey: "earnings") as? String ?? "earnings")
        }
        else if index == 1 {
            self.titleLabel.text = progressData.totalBooking
            self.descLabel.text = Utility().language().value(forKey: "_30_days_bookings") as? String ?? "_30_days_bookings"
        }
        else {
            self.deviderView.isHidden = true
            self.titleLabel.text = "\(progressData.averageRating ?? 0) ★"
            self.descLabel.text = Utility().language().value(forKey: "overall_rating") as? String ?? "overall_rating"
        }
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
