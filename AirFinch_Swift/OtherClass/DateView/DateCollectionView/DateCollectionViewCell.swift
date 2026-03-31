//
//  DateCollectionViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 25/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class DateCollectionViewCell: UICollectionViewCell {

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var TypeView: UIView!
    var timeArray = ["12", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11"]
    var viewArray = ["available_time", "checkin_out_available", "current_selection", "selected_time"]
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    func loadData(_ index: IndexPath) {
        if index.section == 0 {
            self.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular25, align: .center, text: "")
            self.TypeView.isHidden = true
            if index.row < 12 {
                self.titleLabel.text = timeArray[index.row] + "\nAM"
            }
            else {
                if self.timeArray.count > (index.row - 12) {}
                self.titleLabel.text = timeArray[index.row - 12] + "\nPM"
            }
        }
        else {
            self.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "")
            self.titleLabel.text = viewArray[index.row]
            self.TypeView.isHidden = false
            if index.row == 0 {
                self.TypeView.setViewBorder(color: UIColor(named: "fifth_text") ?? .white)
                self.TypeView.backgroundColor = UIColor(named: "White") ?? .white
            }
            else if index.row == 1 {
                self.TypeView.setViewBorder(color: UIColor(named: "accent") ?? .white)
                self.TypeView.backgroundColor = UIColor(named: "White") ?? .white
            }
            else if index.row == 2 {
                self.TypeView.layer.borderWidth = 0
                self.TypeView.backgroundColor = UIColor(named: "accent") ?? .white
            }
            else {
                self.TypeView.layer.borderWidth = 0
                self.TypeView.backgroundColor = UIColor(named: "fifth_text") ?? .white
            }
        }
    }

}
