//
//  SavedHeaderTableViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 21/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class SavedHeaderTableViewCell: UITableViewHeaderFooterView {

    @IBOutlet weak var exploreButton: UIButton!
    @IBOutlet weak var descLabel: UILabel!
    @IBOutlet weak var headerLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    
    func configUI() {
        self.exploreButton.config(color: UIColor(named: "accent") ?? .white, font: regularFont, align: .left, title: "start_exploring")
        self.headerLabel.config(color: UIColor(named: "primary_text") ?? .white, font: boldLargeFont, align: .left, text: "saved.")
        self.headerLabel.text = self.headerLabel.text?.capitalized
        self.descLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regularFont, align: .left, text: "save_desc")
    }
}
