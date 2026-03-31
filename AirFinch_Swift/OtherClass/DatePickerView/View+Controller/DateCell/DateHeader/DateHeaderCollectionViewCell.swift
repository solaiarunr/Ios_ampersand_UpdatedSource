//
//  DateHeaderCollectionViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 01/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class DateHeaderCollectionViewCell: UICollectionReusableView {
    
    @IBOutlet weak var monthLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.monthLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular, align: .left, text: "")
    }
}
struct CellType: OptionSet {
    let rawValue: Int
    static let Date = CellType(rawValue: 1 << 0)                    // has number
    static let Empty = CellType(rawValue: 1 << 1)                   // has no number
    static let PastDate = CellType(rawValue: 1 << 2)                // disabled
    static let Today = CellType(rawValue: 1 << 3)                   // has circle
    static let Selected = CellType(rawValue: 1 << 4)                // has filled circle
    static let SelectedStartDate = CellType(rawValue: 1 << 5)       // has half filled circle on the left
    static let SelectedEndDate = CellType(rawValue: 1 << 6)         // has half filled circle on the right
    static let InBetweenDate = CellType(rawValue: 1 << 7)           // has filled square
    static let Highlighted = CellType(rawValue: 1 << 8)             // has Highlighted
    static let DisableDate = CellType(rawValue: 1 << 9)             // has Disabled
    static let AvailableDate = CellType(rawValue: 1 << 10)             // has Disabled
    static let BlockedDate = CellType(rawValue: 1 << 11)             // has Disabled
    static let AlreadySelected = CellType(rawValue: 1 << 12)             // has Disabled
}
