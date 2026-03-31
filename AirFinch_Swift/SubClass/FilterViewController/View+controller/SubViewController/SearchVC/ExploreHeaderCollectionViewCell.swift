//
//  ExploreHeaderCollectionViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 13/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class ExploreHeaderCollectionViewCell: UICollectionReusableView {

    @IBOutlet weak var titleLabel: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        self.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: semiBold22, align: .left, text: "titleLabel")

        // Initialization code
    }

}
