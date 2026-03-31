//
//  DateCollectionViewCell.swift
//  TimeView
//
//  Created by Hitasoft on 26/02/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import UIKit

class DateCollectionViewCell: UICollectionViewCell {
    
    @IBOutlet weak var imageWidthConst: NSLayoutConstraint!
    @IBOutlet weak var calenderImageView: UIImageView!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var shadowView: UIView!
    var type: CellType! = []

    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.calenderImageView.isHidden = true
        self.dateLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .center, text: "")
    }
    func configTimeCell() {
        if type.contains(.Selected) {
            dateLabel.layer.cornerRadius = 0
            dateLabel.layer.backgroundColor = (UIColor(named: "accent") ?? .white).cgColor
            dateLabel.layer.mask = nil
            dateLabel.textColor = UIColor(named: "White") ?? .white
            dateLabel.layer.cornerRadius = 0
        }
        else if type.contains(.AlreadySelected) {
            dateLabel.layer.cornerRadius = 0
            dateLabel.layer.backgroundColor = (UIColor(named: "fifth_text") ?? .white).cgColor
            dateLabel.layer.mask = nil
            dateLabel.textColor = UIColor(named: "TitleColor") ?? .white
        }
        else {
            dateLabel.layer.cornerRadius = 0
            dateLabel.layer.backgroundColor = (UIColor(named: "White") ?? .white).cgColor
            dateLabel.layer.mask = nil
            dateLabel.textColor = UIColor(named: "TitleColor") ?? .white
        }
    }
    func configureCell() {
        if type.contains(.Selected) || type.contains(.SelectedStartDate) || type.contains(.SelectedEndDate) || type.contains(.InBetweenDate) {
            dateLabel.layer.cornerRadius = 0
            dateLabel.layer.borderColor = (UIColor(named: "accent") ?? .white).cgColor
            dateLabel.layer.borderWidth = 1
            dateLabel.layer.backgroundColor = (UIColor(named: "accent") ?? .white).cgColor
            dateLabel.layer.mask = nil
            dateLabel.textColor = UIColor(named: "White") ?? .white
            
            
            print("we know of data")
            
            if type.contains(.SelectedStartDate) {
                let side = frame.size.width / 2
                var maskPath = UIBezierPath(roundedRect: bounds, byRoundingCorners: [.topLeft, .bottomLeft], cornerRadii: CGSize(width: side, height: side))

                if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
                    maskPath = UIBezierPath(roundedRect: bounds, byRoundingCorners: [.topRight, .bottomRight], cornerRadii: CGSize(width: side, height: side))
                }
                let shape = CAShapeLayer()
                shape.path = maskPath.cgPath
                dateLabel.layer.mask = shape
                
            } else if type.contains(.SelectedEndDate) {
                let side = frame.size.width / 2
                var maskPath = UIBezierPath(roundedRect: bounds, byRoundingCorners: [.topRight, .bottomRight], cornerRadii: CGSize(width: side, height: side))
                if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
                    maskPath = UIBezierPath(roundedRect: bounds, byRoundingCorners: [.topLeft, .bottomLeft], cornerRadii: CGSize(width: side, height: side))
                }
                let shape = CAShapeLayer()
                shape.path = maskPath.cgPath
                dateLabel.layer.mask = shape
                
            } else if !type.contains(.InBetweenDate) {
                dateLabel.layer.cornerRadius = frame.size.width / 2
            }
        }
        else if type.contains(.PastDate) || type.contains(.DisableDate) {
            print("we know of data1")
            dateLabel.layer.cornerRadius = 0
            dateLabel.layer.borderColor = UIColor.clear.cgColor
            dateLabel.layer.borderWidth = 0
            dateLabel.layer.backgroundColor = UIColor.clear.cgColor
            dateLabel.layer.mask = nil
            dateLabel.textColor = UIColor(named: "fifth_text") ?? .white
        }
        else if type.contains(.AvailableDate) {
            print("we know of data2")
            dateLabel.layer.cornerRadius = 0
            dateLabel.layer.borderColor = UIColor.clear.cgColor
            dateLabel.layer.borderWidth = 0
            dateLabel.layer.backgroundColor = UIColor.clear.cgColor
            dateLabel.layer.mask = nil
            dateLabel.textColor = UIColor(named: "primary_dark") ?? .white
        }
        else if type.contains(.BlockedDate) {
            print("we know of data3")
            dateLabel.layer.cornerRadius = self.frame.size.width / 2
            dateLabel.layer.borderWidth = 0
            dateLabel.layer.backgroundColor = (UIColor(named: "third_text") ?? .white).cgColor
            dateLabel.layer.mask = nil
            dateLabel.textColor = UIColor(named: "TitleColor") ?? .white
        }
        else if type.contains(.Today) {
            print("we know of data4")
            dateLabel.layer.cornerRadius = self.frame.size.width / 2
            dateLabel.layer.borderColor = (UIColor(named: "fifth_text") ?? .white).cgColor
            dateLabel.layer.borderWidth = 1
            dateLabel.layer.backgroundColor = UIColor.clear.cgColor
            dateLabel.layer.mask = nil
            dateLabel.textColor = UIColor(named: "TitleColor") ?? .white
        }
        else {
            print("we know of data5")
            dateLabel.layer.cornerRadius = 0
            dateLabel.layer.borderColor = UIColor.clear.cgColor
            dateLabel.layer.borderWidth = 0
            dateLabel.layer.backgroundColor = UIColor.clear.cgColor
            dateLabel.layer.mask = nil
            dateLabel.textColor = UIColor(named: "TitleColor") ?? .white
        }
        
        
//        if type.contains(.Highlighted) {
//            shadowView.backgroundColor = UIColor(red: 200 / 255, green: 200 / 255, blue: 200 / 255, alpha: 0.6)
//            shadowView.layer.cornerRadius = frame.size.width / 2
//        } else {
////            shadowView.backgroundColor = UIColor.clear
//        }
    }
}
