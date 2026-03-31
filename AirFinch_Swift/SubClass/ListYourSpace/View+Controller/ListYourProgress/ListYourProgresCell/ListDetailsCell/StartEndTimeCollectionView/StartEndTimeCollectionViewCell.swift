//
//  StartEndTimeCollectionViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 19/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class StartEndTimeCollectionViewCell: UICollectionViewCell {

    @IBOutlet weak var cancelButton: UIButton!
    @IBOutlet weak var timerLabel: UILabel!
    @IBOutlet weak var shadowView: UIView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.timerLabel.config(color: UIColor(named: "White") ?? .white, font: regular14, align: .left, text: "")
        self.shadowView.cornerViewMiniumRadius()
        self.shadowView.backgroundColor = UIColor(named: "accent") ?? .white
    }

}
